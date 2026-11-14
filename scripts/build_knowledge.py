"""Prepare page/word-aware evidence and original figure-page previews from data/manifest.json.
Run again after adding PDFs to data/raw. No LLM or paid API is needed here.
"""
from pathlib import Path
import hashlib
import json
import re
import shutil
from urllib.parse import urlparse
import pymupdf as fitz
import argparse

TOKENIZER = None
def token_count(text):
    return len(TOKENIZER.encode(text,add_special_tokens=False)) if TOKENIZER else len(text.split()) * 2

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / 'data'

def normalized_blocks(page):
    groups = {}
    for word in page.get_text('words', sort=False):
        groups.setdefault(word[5], []).append(word)
    result = []
    for block_id, words in groups.items():
        text, mapped = '', []
        for x0, y0, x1, y1, token, _, line, _ in words:
            if text: text += ' '
            start = len(text)
            text += token
            mapped.append(dict(start=start,end=len(text),x=round(x0,2),y=round(y0,2),width=round(x1-x0,2),height=round(y1-y0,2),line=line))
        if not text.strip(): continue
        result.append(dict(id=f'b{block_id}',text=text,x=min(w['x'] for w in mapped),y=min(w['y'] for w in mapped),width=max(w['x']+w['width'] for w in mapped)-min(w['x'] for w in mapped),height=max(w['y']+w['height'] for w in mapped)-min(w['y'] for w in mapped),words=mapped))
    return result

def regions_for(block,start,end):
    lines={}
    for word in block['words']:
        if word['end'] > start and word['start'] < end: lines.setdefault(word['line'],[]).append(word)
    return [dict(x=min(w['x'] for w in ws),y=min(w['y'] for w in ws),width=max(w['x']+w['width'] for w in ws)-min(w['x'] for w in ws),height=max(w['y']+w['height'] for w in ws)-min(w['y'] for w in ws)) for ws in lines.values()]

def sentence_units(block):
    # Preserve sentence boundaries and exact word locations; bound long sentences before adding the document context.
    for match in re.finditer(r'.+?(?:[.!?](?=\s+[A-Z0-9])|$)', block['text']):
        text=match.group().strip()
        if not text: continue
        tokens=list(re.finditer(r'\S+',match.group()))
        offset=0
        while offset<len(tokens):
            end=min(len(tokens),offset+180)
            while end>offset+1 and token_count(match.group()[tokens[offset].start():tokens[end-1].end()])>180:end-=1
            start=match.start()+tokens[offset].start();stop=match.start()+tokens[end-1].end()
            yield dict(text=block['text'][start:stop],regions=regions_for(block,start,stop),words=token_count(block['text'][start:stop]),blockId=block['id'],heading=bool(re.match(r'^\d+(?:\.\d+)*[.]?\s+[A-Z]',block['text'])) and token_count(block['text'])<30)
            offset=end

def main():
    global TOKENIZER
    parser=argparse.ArgumentParser()
    parser.add_argument('--tokenizer-path')
    args=parser.parse_args()
    if args.tokenizer_path:
        from transformers import AutoTokenizer
        TOKENIZER=AutoTokenizer.from_pretrained(args.tokenizer_path,local_files_only=True)
    manifest=json.loads((DATA/'manifest.json').read_text())
    documents,passages,figures=[],[],[]
    out=DATA/'processed';(out/'pages').mkdir(parents=True,exist_ok=True)
    (out/'figures').mkdir(exist_ok=True)
    seen=set()
    for spec in manifest['documents']:
        if not re.fullmatch(r'[a-z0-9][a-z0-9-]{0,63}',spec['id']) or spec['id'] in seen:
            raise ValueError('Document IDs must be unique URL-safe names')
        if Path(spec['fileName']).name!=spec['fileName'] or not spec['fileName'].endswith('.pdf'):
            raise ValueError('Use a plain PDF filename in data/raw')
        if urlparse(spec['sourceUrl']).scheme!='https':raise ValueError('Source citations must use HTTPS')
        seen.add(spec['id'])
        target=DATA/'raw'/spec['fileName'];target.parent.mkdir(exist_ok=True)
        if not target.exists() and spec.get('bootstrapSource'):
            bootstrap=(ROOT/spec['bootstrapSource']).resolve()
            if not bootstrap.is_relative_to(ROOT) or bootstrap.suffix.lower()!='.pdf':raise ValueError('Bootstrap sources must be repository PDFs')
            shutil.copyfile(bootstrap,target)
        if not target.is_file(): raise FileNotFoundError(f'Add source PDF: {target}')
        pdf=fitz.open(target)
        documents.append({k:spec[k] for k in ['id','title','investigationIds','sourceUrl','fileName']} | {'sha256':hashlib.sha256(target.read_bytes()).hexdigest(),'pageCount':len(pdf)})
        page_dir=out/'pages'/spec['id'];page_dir.mkdir(exist_ok=True)
        reference_mode = False
        for number,page in enumerate(pdf,1):
            blocks=normalized_blocks(page)
            page_figures=[]
            # Caption-backed original page images also preserve vector diagrams and surrounding context.
            # A preview can include multiple panels; never claim an automatically detected crop is a reviewed standalone figure.
            for block in blocks:
                caption=block['text']
                if re.match(r'^(?:Figure|Fig\.)\s*\d+[.:\s—–-]',caption,re.I):
                    figure_id=f"{spec['id']}-p{number}-{block['id']}"
                    figure=dict(id=figure_id,documentId=spec['id'],pdfPage=number,caption=caption,region=dict(x=0,y=0,width=page.rect.width,height=page.rect.height),fileName=f'{figure_id}.png',kind='original_page_with_figure',reviewStatus='caption_detected; inspect_original_page')
                    page_figures.append(figure);figures.append(figure)
                    path=out/'figures'/figure['fileName']
                    if not path.exists():page.get_pixmap(matrix=fitz.Matrix(1.2,1.2),alpha=False).save(path)
            page_data=dict(documentId=spec['id'],pdfPage=number,pageCount=len(pdf),width=page.rect.width,height=page.rect.height,blocks=blocks,figures=page_figures)
            (page_dir/f'{number}.json').write_text(json.dumps(page_data,separators=(',',':')))
            units=[]
            for block in blocks:
                if re.match(r'^(?:(?:\d+|[IVX]+)[.]?\s+)?(?:References|Bibliography|Publication list|Refereed Publications)\b', block['text'], re.I):
                    reference_mode=True
                elif reference_mode and re.match(r'^(?:Abstract|Appendix|(?:(?:\d+|[IVX]+)[.]?\s+)?(?:Introduction|Conclusions|Results|Discussion))\b',block['text'],re.I):
                    reference_mode=False
                for unit in sentence_units(block):
                    unit['contentKind']='references' if reference_mode else 'body'
                    units.append(unit)
            chunks=[];current=[];count=0
            for unit in units:
                if current and (unit['heading'] or unit['contentKind'] != current[-1]['contentKind']):
                    chunks.append(current);current=[];count=0
                if token_count(' '.join(u['text'] for u in current+[unit]))>200 and current:
                    chunks.append(current)
                    overlap=[];overlap_count=0
                    for old in reversed(current):
                        if overlap_count+old['words']>35:break
                        overlap.insert(0,old);overlap_count+=old['words']
                    current=overlap;count=overlap_count
                current.append(unit);count+=unit['words']
            if current:chunks.append(current)
            for i,chunk in enumerate(chunks,1):
                text=' '.join(u['text'] for u in chunk)
                if len(text.split())<8:continue
                offset=spec.get('printedPageOffset')
                passages.append(dict(id=f"{spec['id']}:p{number}:c{i}",documentId=spec['id'],title=spec['title'],investigationIds=spec['investigationIds'],pdfPage=number,printedPage=str(number-offset) if offset is not None and number>offset else None,url=spec['sourceUrl'],text=text,regions=[r for u in chunk for r in u['regions']],figureIds=[f['id'] for f in page_figures],contentKind=chunk[0]['contentKind'],extractionStatus='sentence_and_word_aware; original_page_authoritative'))
        pdf.close()
    # Resolve narrative figure references across pages, not only captions on the same page.
    figure_lookup={}
    for figure in figures:
        label=re.search(r'(?:Figure|Fig\.)\s*(\d+[a-z]?)',figure['caption'],re.I)
        if label:figure_lookup.setdefault((figure['documentId'],label.group(1).lower()),[]).append(figure['id'])
    for passage in passages:
        refs=re.findall(r'(?:Figures?|Figs?\.)\s*(\d+[a-z]?)',passage['text'],re.I)
        passage['figureIds']=list(dict.fromkeys(passage['figureIds']+[fid for ref in refs for fid in figure_lookup.get((passage['documentId'],ref.lower()),[])]))
    catalog=json.loads((DATA/'investigations.json').read_text())
    for study in catalog['investigations']:
        for i,section in enumerate([study['title']+' ('+study['shortName']+'). '+study['summary'],'Materials: '+', '.join(study['materials'])+'. Variables: '+', '.join(study['variables'])+'. Measurements: '+', '.join(study['measurementTypes'])],1):
            passages.append(dict(id=f"catalog:{study['id']}:{i}",documentId='catalog',title=study['title'],investigationIds=[study['id']],pdfPage=0,printedPage=None,url=study['evidence'][0]['url'],text=section,regions=[],figureIds=[],extractionStatus='reviewed_catalog_metadata'))
    tables_path=DATA/'processed/datasets.json'
    if tables_path.exists():
        tables=json.loads(tables_path.read_text())
        for table in tables['datasets']:
            for record in table['records']:
                if record.get('duplicate_of_source_row'):continue
                pairs=[]
                for field,label in table['column_mapping'].items():
                    if field=='burning_rate_mm':label='Burning-rate constant K (mm²/s; original CSV header abbreviates incorrectly as mm)'
                    pairs.append(label+': '+(str(record.get(field,'')) or 'Not listed'))
                groups=[];group=[]
                for pair in pairs:
                    if group and token_count('; '.join(group+[pair]))>155:
                        groups.append(group);group=[]
                    group.append(pair)
                if group:groups.append(group)
                for i,group in enumerate(groups,1):
                    passages.append(dict(id=f"dataset:{record['record_id']}:c{i}",documentId='dataset',datasetId=table['id'],sourceRow=int(record['source_row']),title=table['study'].replace('_','-').upper()+' — PSI source table',investigationIds=[table['id']],pdfPage=0,printedPage=None,url=table['source_url'],text='Source CSV row '+str(record['source_row'])+'. '+'; '.join(group)+'.',regions=[],figureIds=[],contentKind='table_row',extractionStatus='lossless_source_strings; conditions_or_measurements_as_labeled'))
        for asset in tables['assets']:
            base='Original dataset file catalog entry (not extracted measurements): '+asset['file_name']+'. Category: '+asset['category']+'.'
            fragments=[base]
            for sheet in asset.get('worksheets',[]):
                parts=[f"Workbook schema only. Sheet {sheet['name']}: {sheet['rows']} rows, {sheet['columns']} columns."]
                for cell in sheet['headerCells']:
                    label=f"Header cell row {cell['row']}, column {cell['column']}: {cell['text']}."
                    if token_count(' '.join(parts+[label]))>140:
                        fragments.append(' '.join(parts));parts=[f"Workbook schema only. Sheet {sheet['name']}."]
                    parts.append(label)
                if parts:fragments.append(' '.join(parts))
            for i,text in enumerate(fragments):
                passages.append(dict(id='asset:'+asset['id']+f':c{i}',documentId='dataset',datasetId=asset['accession'],assetId=asset['id'],title=asset['file_name'],investigationIds=[asset['accession']],pdfPage=0,printedPage=None,url=asset['url'],text=text,regions=[],figureIds=[],contentKind='asset_metadata'))
    studies={s['id']:s for s in catalog['investigations']}
    for passage in passages:
        linked=[studies[i] for i in passage['investigationIds'] if i in studies]
        passage['embeddingContext']='; '.join(s['title']+'. '+{'solid':'Solid fuels','droplet':'Liquid fuel droplets','gas_jet':'Gas jet flames'}.get(s['fuelFamily'],s['fuelFamily']) for s in linked)
    knowledge=dict(version=3,method='Sentence-aware chunks with word coordinates; BM25 + all-MiniLM-L6-v2 embeddings fused by RRF',documents=documents,passages=passages,figures=figures)
    path=out/'knowledge.json';path.write_text(json.dumps(knowledge,indent=2)+'\n')
    print(json.dumps({'documents':len(documents),'passages':len(passages),'figurePagePreviews':len(figures),'knowledge':str(path)}))

if __name__=='__main__':main()
