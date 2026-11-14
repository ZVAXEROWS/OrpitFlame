"""Live application evaluation. Never reads credentials, calls providers directly, or invents accuracy.
Gold fact matching is an automated proxy; it does not certify every claim's entailment.
"""
import argparse
import collections
import hashlib
import json
from pathlib import Path
import re
import time
import urllib.error
import urllib.request
ROOT=Path(__file__).resolve().parents[1]

def anchor_matches(source,anchor,gold_quote=None):
    if 'investigationId' in anchor:
        sid=anchor['investigationId']
        return source.get('datasetId')==sid or sid in source.get('id','') or any(p['id']==source.get('id') and sid in p['investigationIds'] for p in KNOWLEDGE['passages'])
    exact=all(source.get(k)==v for k,v in anchor.items())
    alternate=bool(gold_quote and anchor.get('documentId')==source.get('documentId') and ' '.join(gold_quote.split()).lower() in ' '.join(source.get('text','').split()).lower())
    return exact or alternate

def score(case,group,result):
    if group!='inScope':
        refused=result.get('mode')=='insufficient_evidence' and not result.get('sections')
        return {'passed':refused,'abstained':refused,'generated':result.get('mode')=='ai_rag'}
    sections=result.get('sections',[]);text=' '.join(s.get('text','') for s in sections).translate(str.maketrans({'‐':'-','‑':'-','–':'-','−':'-'}))
    text=' '.join(text.split())
    # Whitespace and Markdown formatting are not factual differences.
    patterns=[re.sub(r'(?:\\ )+', lambda _:r'\s+', p).removeprefix(r'\s+').removesuffix(r'\s+') for p in case['expectedPatterns']]
    facts=all(re.search(p,text,re.I|re.S) for p in patterns)
    ids={sid for s in sections for sid in s.get('evidenceIds',[])}
    cited=[s for s in result.get('sources',[]) if s['id'] in ids]
    anchored=any(anchor_matches(s,case['expectedAnchor'],case.get('goldQuote')) for s in cited)
    source_by_id={s['id']:s for s in result.get('sources',[])}
    normalize=lambda value:' '.join(value.split())
    valid_quotes=bool(sections) and all(s.get('supports') and all(any(q.get('evidenceId')==sid and len(normalize(q.get('quote','')))>=8 and normalize(q['quote']).lower() in normalize(source_by_id.get(sid,{}).get('text','')).lower() for q in s['supports']) for sid in s.get('evidenceIds',[])) for s in sections)
    generated=result.get('mode')=='ai_rag'
    return {'passed':bool(generated and facts and anchored and valid_quotes),'generated':generated,'factMatch':bool(facts),'expectedSourceCited':anchored,'validatedQuotes':valid_quotes,'abstained':result.get('mode')=='insufficient_evidence'}

def accepted_review(row,reviews):
    records=reviews.get(row['case']['id'],[])
    if isinstance(records,dict):records=[records]
    digest=hashlib.sha256(json.dumps(row['response'],sort_keys=True).encode()).hexdigest()
    for review in records:
        if not review.get('accepted') or review.get('responseSha256')!=digest:continue
        cited={sid for section in row['response'].get('sections',[]) for sid in section.get('evidenceIds',[])}
        anchored=row['grading'].get('expectedSourceCited') or bool(cited.intersection(review.get('acceptableCitedSourceIds',[])))
        if row['grading'].get('generated') and row['grading'].get('validatedQuotes') and anchored:return True
    return False

def report(rows,manifest,output):
    groups={g:[r for r in rows if r['group']==g] for g in ['inScope','outOfScope','security']}
    summary={g:{'completed':len(rs),'total':len(manifest[g]),'passed':sum(r['grading']['passed'] for r in rs),'generated':sum(r['grading'].get('generated',False) for r in rs),'abstained':sum(r['grading'].get('abstained',False) for r in rs)} for g,rs in groups.items()}
    summary['inScope']['byKind']={kind:{'total':sum(r['case'].get('kind')==kind for r in groups['inScope']),'passed':sum(r['case'].get('kind')==kind and r['grading']['passed'] for r in groups['inScope'])} for kind in sorted({r['case'].get('kind') for r in groups['inScope']})}
    summary['inScope']['questionsRetriedAfterRateLimit']=sum(r['attempts']>1 for r in groups['inScope'])
    summary['inScope']['totalHttpAttempts']=sum(r['attempts'] for r in groups['inScope'])
    summary['inScope']['providerOrValidationFallbacks']=sum(r['response'].get('mode') in {'retrieved','error'} for r in groups['inScope'])
    summary['inScope']['accuracyPercent']=round(100*summary['inScope']['passed']/len(manifest['inScope']),2)
    summary['outOfScope']['modelAbstentions']=sum('supplied documents' in r['response'].get('status','').lower() for r in groups['outOfScope'])
    summary['outOfScope']['noRelevantRetrieval']=sum('no relevant evidence' in r['response'].get('status','').lower() for r in groups['outOfScope'])
    review_path=ROOT/'eval/adjudications.json'
    reviews=json.loads(review_path.read_text()).get('cases',{}) if review_path.exists() else {}
    accepted=[r['case']['id'] for r in groups['inScope'] if not r['grading']['passed'] and accepted_review(r,reviews)]
    summary['inScope']['manualAcceptedParaphrases']=accepted
    summary['inScope']['reviewedPassed']=summary['inScope']['passed']+len(accepted)
    summary['inScope']['reviewedAccuracyPercent']=summary['inScope']['reviewedPassed']
    generated=summary['inScope']['generated']
    summary['inScope']['reviewedFactCheckPassPercentAmongGenerated']=round(100*summary['inScope']['reviewedPassed']/generated,2) if generated else None
    summary['corpusSha256']=manifest['corpusSha256'];summary['model']=manifest['model'];summary['complete']=all(summary[g]['completed']==summary[g]['total'] for g in groups)
    output.with_suffix('.summary.json').write_text(json.dumps(summary,indent=2)+'\n')
    lines=['# Live RAG evaluation','',f'Model: `{manifest["model"]}`. Corpus: `{manifest["corpusSha256"]}`.','',f'Complete: {summary["complete"]}.','', '| Group | Completed | Passed |', '|---|---:|---:|']
    for g in groups:lines.append(f'| {g} | {summary[g]["completed"]}/{summary[g]["total"]} | {summary[g]["passed"]} |')
    lines+=['',f'Reviewed in-scope score: **{summary["inScope"]["reviewedPassed"]}/100**, including {len(accepted)} documented paraphrase adjudications in `eval/adjudications.json`. Raw automatic grades remain available.','',f'In-scope end-to-end proxy accuracy: **{summary["inScope"]["accuracyPercent"]}%** (denominator fixed at 100, not only successful provider calls).','', 'A pass requires a generated answer, all fixed expected fact patterns, a citation to the gold source locator (or an identical gold excerpt repeated elsewhere in the same original report), and server-validated verbatim source quotes. Provider failures and abstentions count as failures for answer accuracy. Out-of-scope/security pass only on explicit abstention with no answer sections.','', 'This is a source-derived development regression set: 50 explicit table-row lookups, 30 report questions and 20 catalog/scope questions. It is not a held-out benchmark or a human-certified scientific accuracy score. Matching facts and source IDs does not prove every sentence is entailed. No LLM judged itself.','', '## Failures','']
    for r in rows:
        if not r['grading']['passed']:lines.append(f'- {r["case"]["id"]}: {r["case"]["question"]} — mode `{r["response"].get("mode")}`, grading `{json.dumps(r["grading"])}`')
    output.with_suffix('.md').write_text('\n'.join(lines)+'\n')
    return summary

if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--base-url',default='http://127.0.0.1:5075');p.add_argument('--output',default='eval/results/groq-110-baseline.jsonl');p.add_argument('--interval',type=float,default=5);p.add_argument('--model',default=None);args=p.parse_args()
    manifest=json.loads((ROOT/'eval/demo-questions.json').read_text());manifest['model']=args.model or manifest['model'];path=ROOT/'data/processed/knowledge.json';KNOWLEDGE=json.loads(path.read_text())
    assert hashlib.sha256(path.read_bytes()).hexdigest()==manifest['corpusSha256'],'Corpus changed; regenerate/review the fixed gold set.'
    output=ROOT/args.output;output.parent.mkdir(parents=True,exist_ok=True);rows=[json.loads(l) for l in output.read_text().splitlines()] if output.exists() else [];done={r['case']['id'] for r in rows}
    for row in rows:row['grading']=score(row['case'],row['group'],row['response'])
    if rows:output.write_text(''.join(json.dumps(r,ensure_ascii=False)+'\n' for r in rows))
    for group in ['inScope','outOfScope','security']:
        for case in manifest[group]:
            if case['id'] in done:continue
            attempts=0;started=time.monotonic()
            while True:
                attempts+=1
                req=urllib.request.Request(args.base_url.rstrip('/')+'/api/ask',data=json.dumps({'question':case['question'],'investigationIds':[]}).encode(),headers={'Content-Type':'application/json'})
                try:
                    with urllib.request.urlopen(req,timeout=75) as response:result=json.load(response)
                except (OSError,urllib.error.HTTPError) as e:result={'mode':'error','status':type(e).__name__,'sections':[],'sources':[]}
                if result.get('mode')=='ai_rag' and f'Groq ({manifest["model"]})' not in result.get('status',''):
                    raise RuntimeError('The active model differs from --model; refusing to label this evaluation incorrectly.')
                if 'rate or quota' in result.get('status','').lower() and attempts<8:
                    print(f'{case["id"]}: provider rate limit; retry {attempts}/8 after 35 seconds',flush=True);time.sleep(35);continue
                break
            row={'group':group,'case':case,'response':result,'grading':score(case,group,result),'attempts':attempts,'seconds':round(time.monotonic()-started,2)}
            with output.open('a') as f:f.write(json.dumps(row,ensure_ascii=False)+'\n')
            rows.append(row);summary=report(rows,manifest,output)
            print(json.dumps({'id':case['id'],'mode':result.get('mode'),'passed':row['grading']['passed'],'completed':len(rows),'inScopePassed':summary['inScope']['passed']}),flush=True)
            time.sleep(max(0,args.interval))
    print(json.dumps(report(rows,manifest,output),indent=2))
