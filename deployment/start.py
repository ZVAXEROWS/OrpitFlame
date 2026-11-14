"""Start the single-origin application on the hosting platform's assigned port."""
import os
from pathlib import Path

port = int(os.environ.get('PORT', '8080'))
if not 1 <= port <= 65535:
    raise ValueError('Invalid hosting port')
os.environ['ASPNETCORE_URLS'] = f'http://0.0.0.0:{port}'
root = Path(__file__).resolve().parents[1]
os.chdir(root / 'api')
os.execvp('dotnet', ['dotnet', 'OrbitFlame.Api.dll'])
