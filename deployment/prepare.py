"""Prepare the evaluated corpus inside a build image. No credentials or LLM calls."""
from collections import defaultdict
import hashlib
import json
from pathlib import Path
import shutil
import tarfile
import time
import urllib.request

ROOT = Path(__file__).resolve().parents[1]


def unpack(archive, destination):
    destination.mkdir(parents=True, exist_ok=True)
    with tarfile.open(archive, 'r:gz') as bundle:
        bundle.extractall(destination, filter='data')


def prepare(root=ROOT, *, download_model=True):
    data = root / 'data'
    knowledge_path = data / 'processed/knowledge.json'
    original_knowledge = knowledge_path.read_bytes()
    knowledge = json.loads(original_knowledge)
    documents = {d['id']: d for d in knowledge['documents']}
    specs = json.loads((data / 'manifest.json').read_text())['documents']
    raw = data / 'raw'
    raw.mkdir(parents=True, exist_ok=True)
    for spec in specs:
        destination = raw / spec['fileName']
        bootstrap = root / spec.get('bootstrapSource', 'no-bootstrap')
        if not destination.exists() and bootstrap.is_file():
            shutil.copyfile(bootstrap, destination)
        expected = documents[spec['id']]['sha256']
        if not destination.exists():
            for attempt in range(4):
                temporary = destination.with_suffix('.download')
                try:
                    request = urllib.request.Request(spec['sourceUrl'], headers={'User-Agent': 'OrbitFlame/1.0'})
                    with urllib.request.urlopen(request, timeout=90) as response, temporary.open('wb') as out:
                        shutil.copyfileobj(response, out)
                    if hashlib.sha256(temporary.read_bytes()).hexdigest() != expected:
                        raise ValueError('Original PDF checksum mismatch: ' + spec['id'])
                    temporary.replace(destination)
                    break
                except Exception:
                    temporary.unlink(missing_ok=True)
                    if attempt == 3:
                        raise
                    time.sleep(2 ** attempt)
        if hashlib.sha256(destination.read_bytes()).hexdigest() != expected:
            raise ValueError('Original PDF checksum mismatch: ' + spec['id'])
    unpack(root / 'deployment/assets/index-pages.tar.gz', data)
    unpack(root / 'deployment/assets/web.tar.gz', root / 'api/wwwroot')
    index = json.loads((data / 'indexes/minilm.json').read_text())
    if index['knowledgeSha256'] != hashlib.sha256(original_knowledge).hexdigest():
        raise ValueError('Index does not match the evaluated knowledge base')
    if set(index['vectors']) != {p['id'] for p in knowledge['passages']}:
        raise ValueError('Index passage coverage mismatch')
    import pymupdf
    grouped = defaultdict(list)
    for figure in knowledge['figures']:
        grouped[figure['documentId']].append(figure)
    figures = data / 'processed/figures'
    figures.mkdir(parents=True, exist_ok=True)
    for document_id, items in grouped.items():
        with pymupdf.open(raw / documents[document_id]['fileName']) as pdf:
            rendered = {}
            for figure in items:
                number = figure['pdfPage']
                if number not in rendered:
                    rendered[number] = pdf[number-1].get_pixmap(matrix=pymupdf.Matrix(1.2, 1.2), alpha=False).tobytes('png')
                (figures / figure['fileName']).write_bytes(rendered[number])
    if download_model:
        from sentence_transformers import SentenceTransformer
        model = SentenceTransformer('sentence-transformers/all-MiniLM-L6-v2', device='cpu')
        model.save(str(data / 'indexes/model'))
    print('Prepared evaluated corpus:', len(knowledge['passages']), 'passages;', len(specs), 'original PDFs')


if __name__ == '__main__':
    prepare()
