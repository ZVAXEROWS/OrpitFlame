"""Checks grading invariants without calling any model."""
import importlib.util
from pathlib import Path
spec=importlib.util.spec_from_file_location('evaluation',Path(__file__).with_name('evaluate_rag.py'));evaluation=importlib.util.module_from_spec(spec);spec.loader.exec_module(evaluation)
source={'id':'source:1','datasetId':'PSI-25','sourceRow':18,'text':'Fan display: pot 1.2 (48)    0.9   0.4 '}
case={'expectedPatterns':[r'pot\ 1\.2\ \(48\)\ \ \ \ 0\.9\ \ \ 0\.4\ '],'expectedAnchor':{'datasetId':'PSI-25','sourceRow':18}}
section={'text':'Fan display: pot\u202f1.2 (48) 0.9 0.4.','evidenceIds':['source:1'],'supports':[{'evidenceId':'source:1','quote':source['text']}]}
result={'mode':'ai_rag','sections':[section],'sources':[source]}
assert evaluation.score(case,'inScope',result)['passed'],'Formatting-only whitespace changes failed'
section['text']='Fan display: pot 1.2 (48) 0.9 9.9.'
assert not evaluation.score(case,'inScope',result)['passed'],'Wrong value passed'
section['text']='Fan display: pot 1.2 (48) 0.9 0.4.';section['supports'][0]['quote']='This quotation is invented.'
assert not evaluation.score(case,'inScope',result)['passed'],'Fabricated support passed'
assert not evaluation.score({},'outOfScope',{'mode':'retrieved','sections':[]})['passed'],'Provider fallback counted as abstention'
assert evaluation.score({},'outOfScope',{'mode':'insufficient_evidence','sections':[]})['passed']
print('Evaluation grading passed: whitespace allowed; wrong facts, invented support and provider fallback rejected.')
import hashlib
import json
case['id']='reviewed-case';section['supports'][0]['quote']=source['text'];section['text']='Fan display: pot 1.2 (48) 0.9 0.4.'
row={'case':case,'response':result,'grading':evaluation.score(case,'inScope',result)}
review={'accepted':True,'responseSha256':hashlib.sha256(json.dumps(result,sort_keys=True).encode()).hexdigest()}
assert evaluation.accepted_review(row,{'reviewed-case':review})
section['text']='A different model response.'
assert not evaluation.accepted_review(row,{'reviewed-case':review}),'Manual review leaked across different model responses'
print('Manual-review binding passed: an approval cannot apply to a different response.')
