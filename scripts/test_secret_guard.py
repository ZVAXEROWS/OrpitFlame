"""Exercise the commit guard with synthetic credentials, never the user's real key."""
import contextlib
import importlib.util
import io
from pathlib import Path
import subprocess
import sys
import tempfile

spec=importlib.util.spec_from_file_location('guard',Path(__file__).with_name('check_secrets.py'))
guard=importlib.util.module_from_spec(spec);spec.loader.exec_module(guard)
with tempfile.TemporaryDirectory() as folder:
    root=Path(folder);guard.ROOT=root
    subprocess.run(['git','init','--quiet',folder],check=True)
    def check(name,text,expected):
        for path in root.iterdir():
            if path.is_file():path.unlink()
        subprocess.run(['git','rm','--cached','--ignore-unmatch','-r','.'],cwd=root,stdout=subprocess.DEVNULL,check=True)
        (root/name).write_text(text);subprocess.run(['git','add','-f',name],cwd=root,check=True)
        sys.argv=['check_secrets','--staged'];output=io.StringIO()
        with contextlib.redirect_stdout(output):result=guard.main()
        assert result==expected,(name,result)
        assert text not in output.getvalue(),'Guard printed credential content'
    check('.env','Gemini_API=sensitive-local-value',1)
    check('app.py','credential = "'+'AI'+'za'+'0'*35+'"',1)
    check('app.py','credential = "'+'gsk_'+'0'*48+'"',1)
    check('.env.example','Gemini_API=\n',0)
print('Secret guard tests passed: secret files and synthetic keys rejected; empty example allowed; values hidden.')
