"""Import the six lossless PSI table exports and locally verified SAME documents into the active data root."""
from pathlib import Path
import csv
import hashlib
import json
import os
import re
import shutil

ROOT=Path(__file__).resolve().parents[1]
DATA=ROOT/'data'
RESEARCH=ROOT/'research'

NOTES={
 'flex':['Source CSV test numbers are not report test numbers; use the reviewed crosswalk before linking experiments.','Burning-rate constant K is mm²/s; the source CSV header abbreviates its unit incorrectly as mm.','Only the separate 12-row FLEX sample has visual numeric review.'],
 'bass':['This is a test/sample index, not a measured flame-spread-rate dataset.'],
 'bass_ii':['Fan display is voltage ×10, not air velocity. CO OR means >1000 ppm.','Approximate, censored, missing and negative baseline values remain source strings.'],
 'spice':['Operating conditions are not measured smoke-point outcomes.','34 exact duplicate-excess rows remain flagged and are not independent experiments.'],
 'same':['Eight grouped material/condition summary rows are not the aerosol measurement time series.','Statements such as same conditions as 1-4 remain grouped text; no missing conditions are invented.'],
 'same_r':['109 source rows are not 109 independent experiments; the investigation description reports 66 flight test points.','Dates such as 21-Jul have no source year. Blank durations remain missing.','Aerosol time series are in the original analyzed workbooks, separate from this conditions table.'],
}

def digest(path):return hashlib.sha256(path.read_bytes()).hexdigest()
def materialize(source,target):
    target.parent.mkdir(parents=True,exist_ok=True)
    if target.exists():
        if digest(target)!=digest(source):raise ValueError('Existing active asset differs: '+target.name)
        return
    try:os.link(source,target)
    except OSError:shutil.copyfile(source,target)

def workbook_schema(path):
    sheets=[]
    if path.suffix.lower()=='.xls':
        import xlrd
        book=xlrd.open_workbook(str(path),on_demand=True)
        try:
            for name in book.sheet_names():
                sheet=book.sheet_by_name(name)
                cells=[{'row':r+1,'column':c+1,'text':str(sheet.cell_value(r,c))} for r in range(min(12,sheet.nrows)) for c in range(min(24,sheet.ncols)) if sheet.cell_type(r,c)==xlrd.XL_CELL_TEXT and 0<len(str(sheet.cell_value(r,c)).strip())<=160][:24]
                sheets.append({'name':name,'rows':sheet.nrows,'columns':sheet.ncols,'headerCells':cells})
                book.unload_sheet(name)
        finally:book.release_resources()
    elif path.suffix.lower()=='.xlsx':
        import openpyxl
        import warnings
        with warnings.catch_warnings():
            warnings.simplefilter('ignore')
            book=openpyxl.load_workbook(path,read_only=True,data_only=False,keep_links=False)
        try:
            for sheet in book.worksheets:
                cells=[{'row':cell.row,'column':cell.column,'text':cell.value} for row in sheet.iter_rows(max_row=12,max_col=min(sheet.max_column or 24,24)) for cell in row if cell.data_type!='f' and isinstance(cell.value,str) and 0<len(cell.value.strip())<=160][:24]
                sheets.append({'name':sheet.title,'rows':sheet.max_row,'columns':sheet.max_column,'headerCells':cells})
        finally:book.close()
    return sheets

def main():
    inputs=json.loads((RESEARCH/'datasets/manifest.json').read_text())
    datasets=[]
    for meta in inputs:
        source=RESEARCH/'datasets'/meta['local_json'];records=json.loads(source.read_text())
        with (RESEARCH/'datasets'/meta['local_csv']).open(newline='',encoding='utf-8') as stream:csv_records=list(csv.DictReader(stream))
        assert [{k:str(v) for k,v in r.items()} for r in records]==csv_records,(meta['study'],'JSON/CSV mismatch')
        assert len(records)==meta['rows'] and len({r['record_id'] for r in records})==len(records)
        original=(RESEARCH/meta['source_file'].replace('\\','/')).resolve()
        assert original.is_relative_to(RESEARCH)
        if original.exists():assert digest(original)==meta['source_sha256'],original.name
        table={**meta,'id':meta['accession'],'columns':list(records[0]),'records':records,'notes':NOTES[meta['study']], 'exportSha256':digest(source),'originalAvailable':original.exists()}
        datasets.append(table)
    assets=[];documents=[];by_hash={}
    for row in json.loads((RESEARCH/'sources/same/download_manifest.json').read_text()):
        if not row.get('selected') or row.get('expected_bytes',0)<=0:continue
        if row['accession'] not in {'PSI-101','PSI-102'} or Path(row['file_name']).name!=row['file_name']:raise ValueError('Unsafe source asset name')
        source=RESEARCH/'sources/same'/row['accession']/row['file_name']
        asset={k:row[k] for k in ['accession','file_name','category','expected_bytes','version']}
        asset['id']=hashlib.sha256((row['accession']+row['file_name']+str(row['version'])).encode()).hexdigest()[:20]
        asset['url']=row.get('resolver','');asset['available']=source.exists();asset['sha256']=row.get('sha256');asset['localFile']=str(Path('raw/same')/row['accession']/row['file_name'])
        if source.exists():
            assert source.stat().st_size==row['expected_bytes'],source.name
            actual=digest(source)
            if row.get('sha256'):assert actual==row['sha256'],source.name
            target=DATA/'raw/same'/row['accession']/row['file_name'];materialize(source,target)
            asset.update(sha256=actual,localFile=str(target.relative_to(DATA)))
            if source.suffix.lower() in {'.xls','.xlsx'}:
                try:asset['worksheets']=workbook_schema(source)
                except Exception as error:asset['schemaStatus']=type(error).__name__

            if source.suffix.lower()=='.pdf':
                if actual in by_hash:
                    by_hash[actual]['investigationIds'].append(row['accession'])
                else:
                    name='same-'+asset['id']
                    pdf_target=DATA/'raw'/f'{name}.pdf';materialize(source,pdf_target)
                    document={'id':name,'title':row['file_name'].removeprefix(row['accession']+'_').replace('_',' '),'investigationIds':[row['accession']],'sourceUrl':asset['url'],'fileName':pdf_target.name}
                    documents.append(document);by_hash[actual]=document
        assets.append(asset)
    (DATA/'processed').mkdir(exist_ok=True)
    (DATA/'processed/datasets.json').write_text(json.dumps({'version':1,'datasets':datasets,'assets':assets},indent=2))
    manifest_path=DATA/'manifest.json';manifest=json.loads(manifest_path.read_text());base=[d for d in manifest['documents'] if not d['id'].startswith('same-')];manifest['documents']=base+documents;manifest_path.write_text(json.dumps(manifest,indent=2)+'\n')
    path=DATA/'investigations.json';catalog=json.loads(path.read_text());catalog['investigations']=[s for s in catalog['investigations'] if s['id'] not in {'PSI-101','PSI-102'}]
    for accession,name,slug in [('PSI-102','SAME','same'),('PSI-101','SAME-R','same_r')]:
        meta=json.loads((RESEARCH/'sources'/f'psi_{accession.split("-")[1]}.json').read_text());table=next(t for t in datasets if t['id']==accession)
        url=f'https://psi.nasa.gov/physci/repo/data/investigations/{accession}'
        summary=('Characterizes smoke aerosol particle size, aging and diagnostic/detector response in microgravity using overheated spacecraft materials.' if name=='SAME' else 'Extends SAME aerosol research with additional materials and conditions, including Pyrell foam and M-PASS diagnostics.')
        evidence=[{'id':accession+':objective','title':name+' — investigation objective','url':url,'location':'NASA PSI · Objective','text':meta['objective']},{'id':accession+':approach','title':name+' — experimental approach','url':url,'location':'NASA PSI · Approach','text':meta['approach']}]
        study={'id':accession,'shortName':name,'title':meta['title'],'doi':meta['doi'],'fuelFamily':'heated_materials','researchTopics':['smoke_formation','detection'],'summary':summary,'materials':['Teflon','Kapton','Silicone rubber','Lampwick']+(['Dibutyl phthalate'] if name=='SAME' else ['Pyrell foam']),'variables':['Sample material','Heating conditions','Airflow','Particle aging time'],'measurementTypes':['Smoke particle size','Aerosol diagnostic response']+(['Smoke detector response'] if name=='SAME' else ['M-PASS diagnostics']),'csvFields':list(table['column_mapping'].values()),'csvRowCount':len(table['records']),'dataAvailability':'conditions_table_and_analyzed_workbooks','relevanceReasons':{t:{'text':('Studies smoke aerosol size, aging and diagnostic response relevant to spacecraft fire detection.'),'evidenceIds':[accession+':objective',accession+':approach']} for t in ['smoke_formation','detection']},'limitations':NOTES[slug]+['Metadata hypotheses are not automatically measured findings; consult the report and original diagnostic workbooks.'],'evidence':evidence,'localCsv':'research/datasets/'+slug+'.csv','localMetadata':'research/sources/psi_'+accession.split('-')[1]+'.json','localCsvSha256':table['source_sha256']}
        catalog['investigations'].append(study)
    catalog.update(version=2,updatedOn='2026-11-13',coverageGaps=[])
    path.write_text(json.dumps(catalog,indent=2)+'\n')
    summary={'studies':len(datasets),'sourceRows':sum(len(t['records']) for t in datasets),'uniqueRows':sum(not r['duplicate_of_source_row'] for t in datasets for r in t['records']),'verifiedAssets':sum(a['available'] for a in assets),'pendingAssets':sum(not a['available'] for a in assets),'samePdfDocuments':len(documents)}
    (DATA/'processed/import-verification.json').write_text(json.dumps(summary,indent=2));print(json.dumps(summary))
if __name__=='__main__':main()
