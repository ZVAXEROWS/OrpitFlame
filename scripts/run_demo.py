"""Run OrbitFlame locally using an installed SDK or the optional local runtime."""
import argparse
import os
from pathlib import Path
import shutil
import subprocess

ROOT = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--port', type=int, default=5050)
args = parser.parse_args()
if not 1024 <= args.port <= 65535:
    parser.error('Choose a port between 1024 and 65535.')
dotnet = shutil.which('dotnet')
if dotnet is None:
    local = ROOT / '.runtime/dotnet/dotnet'
    dotnet = str(local) if local.is_file() else None
if dotnet is None:
    parser.error('Install the .NET 10 SDK. See README.md for setup.')
project = ROOT / 'backend/OrbitFlame.Api'
if not (project / 'wwwroot/index.html').exists():
    parser.error('Build the web assets first: python3 scripts/build_web.py')
sdks = subprocess.run([dotnet, '--list-sdks'], capture_output=True, text=True, check=True).stdout.strip()
if sdks:
    command = [dotnet, 'run', '--project', str(project)]
else:
    assembly = project / 'bin/Debug/net10.0/OrbitFlame.Api.dll'
    if not assembly.exists():
        parser.error('A runtime alone cannot build the API. Install the .NET 10 SDK and build first.')
    command = [dotnet, str(assembly)]
env = os.environ.copy()
env['ASPNETCORE_URLS'] = f'http://127.0.0.1:{args.port}'
print(f'OrbitFlame: http://127.0.0.1:{args.port}', flush=True)
try:
    subprocess.run(command, cwd=project, env=env, check=True)
except KeyboardInterrupt:
    pass
