"""Build the Flutter release and stage it for ASP.NET Core single-origin hosting."""
import argparse
import hashlib
from pathlib import Path
import shutil
import subprocess

ROOT = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--flutter', default='flutter', help='Flutter executable path')
args = parser.parse_args()
flutter = str(Path(shutil.which(args.flutter) or args.flutter).expanduser().resolve())
if not Path(flutter).is_file():
    parser.error('Flutter was not found. Install it or pass --flutter /path/to/flutter.')
subprocess.run([flutter, '--suppress-analytics', '--no-version-check', 'pub', 'get'], cwd=ROOT / 'frontend', check=True)
subprocess.run([flutter, '--suppress-analytics', '--no-version-check', 'build', 'web', '--release', '--no-pub', '--no-wasm-dry-run', '--no-web-resources-cdn'],
               cwd=ROOT / 'frontend', check=True)
target = ROOT / 'backend/OrbitFlame.Api/wwwroot'
# Replace only this generated asset directory, after the build succeeds.
if target.exists():
    shutil.rmtree(target)
shutil.copytree(ROOT / 'frontend/build/web', target)
# Give changed executable assets new URLs so an open demo cannot reuse an old bundle.
main = target / 'main.dart.js'
main_name = f'main.{hashlib.sha256(main.read_bytes()).hexdigest()[:12]}.dart.js'
shutil.copyfile(main, target / main_name)
bootstrap = (target / 'flutter_bootstrap.js').read_text().replace('main.dart.js', main_name)
bootstrap_name = f'flutter_bootstrap.{hashlib.sha256(bootstrap.encode()).hexdigest()[:12]}.js'
(target / bootstrap_name).write_text(bootstrap)
index = target / 'index.html'
index.write_text(index.read_text().replace('flutter_bootstrap.js', bootstrap_name))
print(f'Staged web release in {target}. Start the backend to open the app.')
