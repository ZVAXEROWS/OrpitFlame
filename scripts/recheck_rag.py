"""Recheck baseline failures after changes; this is explicitly NOT a new full 100-question score."""
import argparse
import importlib.util
import json
from pathlib import Path
import time
import urllib.request
import urllib.error
ROOT=Path(__file__).resolve().parents[1]
spec=importlib.util.spec_from_file_location('evaluation',Path(__file__).with_name('evaluate_rag.py'));e=importlib.util.module_from_spec(spec);spec.loader.exec_module(e);e.KNOWLEDGE=json.loads((ROOT/'data/processed/knowledge.json').read_text())
baseline=[json.loads(l) for l in (ROOT/'eval/results/groq-110-baseline.jsonl').read_text().splitlines()]
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument('--plan',default='eval/recheck-plan.json');parser.add_argument('--output',default='eval/results/groq-targeted-recheck.jsonl');args=parser.parse_args()
plan=json.loads((ROOT/args.plan).read_text());target_ids=plan['ids'];targets=[r for r in baseline if r['case']['id'] in target_ids]
output=ROOT/args.output;rows=[json.loads(l) for l in output.read_text().splitlines()] if output.exists() else [];done={r['case']['id'] for r in rows}
for row in rows:row['grading']=e.score(row['case'],'inScope',row['response'])
if rows:output.write_text(''.join(json.dumps(r,ensure_ascii=False)+'\n' for r in rows))
for old in targets:
 case=old['case']
 if case['id'] in done:continue
 for attempt in range(8):
  req=urllib.request.Request('http://127.0.0.1:5076/api/ask',data=json.dumps({'question':case['question'],'investigationIds':[]}).encode(),headers={'Content-Type':'application/json'})
  try:
   with urllib.request.urlopen(req,timeout=75) as response:result=json.load(response)
  except OSError as error:result={'mode':'error','status':type(error).__name__,'sections':[],'sources':[]}
  if 'rate or quota' in result.get('status','').lower() and attempt<7:
   print(case['id']+': rate limit; waiting 35 seconds',flush=True);time.sleep(35);continue
  break
 row={'case':case,'response':result,'grading':e.score(case,'inScope',result),'attempts':attempt+1}
 rows.append(row)
 with output.open('a') as f:f.write(json.dumps(row,ensure_ascii=False)+'\n')
 summary={'kind':'targeted_regression_only','notFullRerun':True,'planned':len(targets),'completed':len(rows),'passed':sum(r['grading']['passed'] for r in rows),'failures':[r['case']['id'] for r in rows if not r['grading']['passed']],'changes':plan.get('changes',['named-study source scope','reviewed metadata expansion','deduplicated figure context','larger bounded output budget','complete recorded-field qualifiers'])}
 output.with_suffix('.summary.json').write_text(json.dumps(summary,indent=2)+'\n')
 print(json.dumps({'id':case['id'],'passed':row['grading']['passed'],'mode':result['mode'],'completed':len(rows),'planned':len(targets)}),flush=True)
 time.sleep(7)
print(json.dumps(summary,indent=2))
