"""Fetch the selected public SAME assets listed in the imported research package.
Historical download claims are never treated as proof of local availability.
"""
from pathlib import Path
import concurrent.futures
import urllib.request
import hashlib
import json
import subprocess
import urllib.parse

ROOT=Path(__file__).resolve().parents[1]
SOURCE=ROOT/'research/sources/same'

def download_ranges(endpoint,target,size):
    chunk=512*1024
    with urllib.request.urlopen(urllib.request.Request(endpoint,headers={'Range':'bytes=0-0'}),timeout=60) as response:
        if response.status!=206:raise ValueError('range_unavailable')
        direct=response.geturl();response.read()
    temporary=target.with_suffix(target.suffix+'.ranges.part')
    previous=target.with_suffix(target.suffix+'.part')
    already=0
    if previous.exists():
        already=min(previous.stat().st_size//chunk*chunk,size)
    def part(start):
        stop=min(start+chunk,size)-1
        for attempt in range(3):
            try:
                with urllib.request.urlopen(urllib.request.Request(direct,headers={'Range':f'bytes={start}-{stop}'}),timeout=60) as r:
                    if r.status!=206:raise ValueError('range_unavailable')
                    data=r.read()
                if len(data)!=stop-start+1:raise ValueError('short_range')
                return start,data
            except Exception:
                if attempt==2:raise
    with temporary.open('wb') as output:
        if already:
            with previous.open('rb') as source:output.write(source.read(already))
        output.truncate(size)
        with concurrent.futures.ThreadPoolExecutor(max_workers=8) as parts:
            for start,data in parts.map(part,range(already,size,chunk)):
                output.seek(start);output.write(data)
    temporary.replace(previous)

def fetch(item):
    row=dict(item)
    if not row.get('selected') or not row.get('expected_bytes'):
        return {**row,'localStatus':'not_selected' if not row.get('selected') else 'unavailable_zero_bytes'}
    target=SOURCE/row['accession']/row['file_name']
    target.parent.mkdir(parents=True,exist_ok=True)
    endpoint='https://psi.nasa.gov/geode-py/ws/studies/'+row['accession']+'/download?'+urllib.parse.urlencode({'file':row['file_name'],'version':row['version']})
    partial=target.with_suffix(target.suffix+'.part')
    try:
        if not target.exists():
            try:
                download_ranges(endpoint,target,row['expected_bytes'])
                process=None
            except Exception:
                process=subprocess.run(['curl','--fail','--silent','--location','--max-time','240','--max-filesize','40000000','--retry','2',endpoint,'--output',str(partial)],capture_output=True)
            if process is not None and process.returncode:raise OSError(f'download_exit_{process.returncode}')
            if partial.stat().st_size!=row['expected_bytes']:raise ValueError('byte_count_mismatch')
            partial.replace(target)
        data=target.read_bytes();digest=hashlib.sha256(data).hexdigest()
        if len(data)!=row['expected_bytes']:raise ValueError('byte_count_mismatch')
        if row.get('sha256') and digest!=row['sha256']:raise ValueError('checksum_mismatch')
        active=ROOT/'data/raw/same'/row['accession']/row['file_name']
        active.parent.mkdir(parents=True,exist_ok=True)
        if not active.exists():
            import os
            try:os.link(target,active)
            except OSError:
                import shutil
                shutil.copyfile(target,active)
        row.update(localStatus='verified',localPath=str(target.relative_to(ROOT)),localSha256=digest)
        print('Verified',row['accession'],row['category'],row['file_name'],flush=True)
    except Exception as error:
        partial.unlink(missing_ok=True)
        row.update(localStatus='unavailable',localError=type(error).__name__)
        print('Unavailable',row['accession'],row['file_name'],type(error).__name__,flush=True)
    return row

if __name__=='__main__':
    records=json.loads((SOURCE/'download_manifest.json').read_text())
    selected=[r for r in records if r.get('selected')]
    # Fetch research reports before measurement workbooks so text indexing can begin immediately.
    selected.sort(key=lambda r:r['category']=='Analyzed Data')
    results=[]
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
        futures=[pool.submit(fetch,row) for row in selected]
        for future in concurrent.futures.as_completed(futures):
            results.append(future.result())
            (ROOT/'data/same-local-assets.json').write_text(json.dumps(results,indent=2))
    print(json.dumps({'verified':sum(r['localStatus']=='verified' for r in results),'unavailable':sum(r['localStatus']=='unavailable' for r in results),'zeroByte':sum(r['localStatus']=='unavailable_zero_bytes' for r in results)}))
