"""Build a local 384-dimensional MiniLM index, pinned to the prepared knowledge bytes.
Downloads sentence-transformers/all-MiniLM-L6-v2 only on initial setup. No Gemini API is used.
"""
from pathlib import Path
import argparse
import hashlib
import json
import os
import subprocess
import sys

ROOT=Path(__file__).resolve().parents[1]
MODEL='sentence-transformers/all-MiniLM-L6-v2'
os.environ.setdefault('TOKENIZERS_PARALLELISM','false')

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--offline',action='store_true')
    args=parser.parse_args()
    import torch
    from sentence_transformers import SentenceTransformer
    torch.set_num_threads(2)
    folder=ROOT/'data/indexes';folder.mkdir(parents=True,exist_ok=True)
    model_path=folder/'model'
    model=SentenceTransformer(str(model_path) if model_path.exists() else MODEL,device='cpu',cache_folder=str(folder/'hf-cache'),local_files_only=args.offline)
    if not model_path.exists():model.save(str(model_path))
    # Match chunk sizes to this exact model's tokenizer instead of silently truncating scientific passages.
    subprocess.run([sys.executable,str(ROOT/'scripts/build_knowledge.py'),'--tokenizer-path',str(model_path)],check=True)
    path=ROOT/'data/processed/knowledge.json';knowledge=json.loads(path.read_text())
    passages=knowledge['passages'];texts=[p.get('embeddingContext','')+'\n'+p['text'] for p in passages]
    sizes=[len(model.tokenizer.encode(t,add_special_tokens=True)) for t in texts]
    if max(sizes)>model.max_seq_length:raise ValueError(f'Chunk exceeds model context: {max(sizes)} > {model.max_seq_length}')
    vectors=model.encode(texts,batch_size=32,normalize_embeddings=True,show_progress_bar=True).tolist()
    result={'model':MODEL,'dimensions':384,'normalized':True,'knowledgeSha256':hashlib.sha256(path.read_bytes()).hexdigest(),'vectors':{p['id']:[round(x,8) for x in vector] for p,vector in zip(passages,vectors)}}
    target=folder/'minilm.json';temporary=target.with_suffix('.tmp');temporary.write_text(json.dumps(result,separators=(',',':')));temporary.replace(target)
    print(json.dumps({'status':'ready','model':MODEL,'passages':len(passages),'maxChunkTokens':max(sizes),'dimensions':384}))
if __name__=='__main__':main()
