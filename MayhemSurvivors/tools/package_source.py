"""Package the complete runnable 0.36.2-beta12b project, excluding generated cache and old capture galleries."""
from pathlib import Path
import argparse, zipfile
p=argparse.ArgumentParser();p.add_argument('--out',type=Path);args=p.parse_args()
root=Path(__file__).resolve().parents[1]
out=args.out or root.parent/'Downloads/MayhemSurvivors-v0.36.2-beta12b-source.zip'
out.parent.mkdir(parents=True,exist_ok=True)
captures={'art_menu','art_world_route','art_beast_scrapyard','art_beast_reactor','art_beast_foundry','art_beast_boss'}
with zipfile.ZipFile(out,'w',zipfile.ZIP_DEFLATED,compresslevel=6) as z:
 for f in sorted(root.rglob('*')):
  rel=f.relative_to(root)
  if any(v in {'.godot','.git','builds','android','__pycache__','.gradle','build'} for v in rel.parts):continue
  if rel.parts[0]=='tests' and '.png' in f.name and f.name.split('.png')[0] not in captures:continue
  if f.name=='local.properties':continue
  if rel.parts[0]=='tests' and f.suffix in {'.gif','.mp4','.webm'}:continue
  if rel.parts[:2]==('tests','results') and not f.name.startswith('v0.36.2-beta12b-'):continue
  if f.is_file() and f.suffix not in {'.apk','.aab','.idsig','.keystore','.jks','.p12','.pem','.key','.pyc'}:z.write(f,'MayhemSurvivors/'+rel.as_posix())
 z.writestr('MayhemSurvivors/builds/android/','')
 assert z.testzip() is None
assert out.stat().st_size<100*1024*1024,'GitHub single-file size limit exceeded'
print(out, out.stat().st_size,'bytes; archive CRC passed')
