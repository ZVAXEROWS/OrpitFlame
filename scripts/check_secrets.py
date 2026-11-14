"""Reject tracked/staged secrets without printing their values. No third-party dependency."""
import argparse
from pathlib import Path
import re
import subprocess
import sys

ROOT=Path(__file__).resolve().parents[1]
PATTERNS=[re.compile(rb'gsk_' + rb'[0-9A-Za-z]{20,}'),re.compile(rb'AI' + rb'za[0-9A-Za-z_-]{35}'),re.compile(rb'-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----')]

def git(*args):return subprocess.check_output(['git',*args],cwd=ROOT)
def forbidden(path):
    name=Path(path).name
    return (name=='.env' or name.startswith('.env.') and name!='.env.example' or name=='appsettings.Local.json')

def main():
    parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('--staged',action='store_true');parser.add_argument('--history',action='store_true');args=parser.parse_args()
    known=[]
    env=ROOT/'.env'
    if env.exists():
        for line in env.read_text().splitlines():
            if '=' in line:
                key,value=line.split('=',1);value=value.strip().strip('\"\'')
                if re.search(r'key|secret|token|password',key,re.I) or key.strip() in {'Gemini_API','groq'}:
                    if len(value)>12:known.append(value.encode())
    findings=[]
    paths=git('diff','--cached','--name-only','--diff-filter=ACMR','-z').split(b'\0') if args.staged else git('ls-files','-z').split(b'\0')
    for raw in paths:
        if not raw:continue
        path=raw.decode()
        if forbidden(path):findings.append(path+' (secret file is tracked)');continue
        data=git('show',':'+path) if args.staged else (ROOT/path).read_bytes() if (ROOT/path).is_file() else b''
        if any(s in data for s in known) or any(p.search(data) for p in PATTERNS):findings.append(path+' (credential pattern/value)')
    if args.history:
        entries=git('rev-list','--objects','--all').splitlines()
        process=subprocess.Popen(['git','cat-file','--batch'],cwd=ROOT,stdin=subprocess.PIPE,stdout=subprocess.PIPE)
        for entry in entries:
            oid,_,path=entry.partition(b' ')
            process.stdin.write(oid+b'\n');process.stdin.flush()
            header=process.stdout.readline().split()
            if len(header)<3:continue
            data=process.stdout.read(int(header[2]));process.stdout.read(1)
            if header[1]==b'blob' and (any(s in data for s in known) or any(p.search(data) for p in PATTERNS)):
                findings.append(path.decode(errors='replace')+' (credential in Git history)')
        process.stdin.close();process.wait()
    if findings:
        print('Secret guard rejected these files (values hidden):\n'+'\n'.join(sorted(set(findings))))
        return 1
    print('Secret guard passed: no tracked credentials'+(' or historical credentials' if args.history else '')+'.')
    return 0
if __name__=='__main__':sys.exit(main())
