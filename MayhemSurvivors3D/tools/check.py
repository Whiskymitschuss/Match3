"""Run actual 3D gameplay tests; reject engine script errors as well as exit codes."""
from pathlib import Path
import argparse,os,re,subprocess
p=argparse.ArgumentParser();p.add_argument('--native-touch',action='store_true');p.add_argument('--all-worlds',action='store_true');args=p.parse_args()
root=Path(__file__).resolve().parents[1];out=root/'tests/results';out.mkdir(exist_ok=True)
names=['impact','beast_poses','rig_motion','content','weapons','systems','campaign']+(['native_touch'] if args.native_touch else [])
if args.all_worlds:names.append('world_campaigns')
for name in names:
 command=['godot']+([] if name=='native_touch' else ['--headless'])+['--path',str(root),'--audio-driver','Dummy','--fixed-fps','60','--script','res://tests/'+name+'.gd']
 result=subprocess.run(command,capture_output=True,text=True,timeout=420)
 log=result.stdout+result.stderr;(out/(name+'.log')).write_text(log)
 if result.returncode or re.search(r'SCRIPT ERROR|\bERROR:|\bFAIL\b',log) or not re.search(r'RESULT|CAMPAIGN PASS',log):raise SystemExit(log[-5000:])
 print('\n'.join(line for line in log.splitlines() if 'RESULT' in line or 'CAMPAIGN PASS' in line),flush=True)
