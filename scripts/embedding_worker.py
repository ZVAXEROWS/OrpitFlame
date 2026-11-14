"""Private line-based local embedding worker, started and owned by the .NET API.
Only stdout is a protocol; all model/import diagnostics go to stderr.
"""
import contextlib
import json
import os
import sys
os.environ['TOKENIZERS_PARALLELISM']='false'
os.environ['HF_HUB_OFFLINE']='1'
with contextlib.redirect_stdout(sys.stderr):
    import torch
    from sentence_transformers import SentenceTransformer
    torch.set_num_threads(2)
    model=SentenceTransformer(sys.argv[1],device='cpu',local_files_only=True)
for line in sys.stdin:
    try:
        query=json.loads(line)['text']
        if not isinstance(query,str) or len(query)>4000:raise ValueError('Invalid query')
        with contextlib.redirect_stdout(sys.stderr):vector=model.encode(query,normalize_embeddings=True).tolist()
        print(json.dumps(vector,separators=(',',':')),flush=True)
    except Exception as error:
        print(type(error).__name__,file=sys.stderr,flush=True)
        print('null',flush=True)
