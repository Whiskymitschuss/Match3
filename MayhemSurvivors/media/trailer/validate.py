"""Validate deliverable media; run after both encodes have completed."""
from pathlib import Path
import subprocess,json,re,hashlib,struct
repo=Path(__file__).resolve().parents[3];project=repo/'MayhemSurvivors';downloads=repo/'Downloads';proof={}
run=json.loads((project/'tests/trailer_run_report.json').read_text())[-1]
assert run['victory'] and [r['wave'] for r in run['waves']]==list(range(1,11))
assert run['waves'][0]['hp']==90 and run['waves'][0]['coins']==0 and run['waves'][0]['weapons'][0]['level']==1
assert abs(run['simulation_steps']/60-run['time'])<.0001 and run['timing_status'].startswith('fixed')
for quality,width,height in [('1080p',1920,1080),('720p',1280,720)]:
 p=downloads/('MayhemSurvivors-Gameplay-Trailer-'+quality+'.mp4')
 data=json.loads(subprocess.check_output(['ffprobe','-v','error','-show_streams','-show_format','-of','json',str(p)],text=True))
 video=next(s for s in data['streams'] if s['codec_type']=='video');audio=next(s for s in data['streams'] if s['codec_type']=='audio')
 assert (video['width'],video['height'])==(width,height)
 assert video['codec_name']=='h264' and video['pix_fmt']=='yuv420p' and video['r_frame_rate']=='24/1' and int(video['nb_frames'])==672
 assert video['color_range']=='tv' and video['color_space']=='bt709'
 assert audio['codec_name']=='aac' and int(audio['sample_rate'])==48000 and audio['channels']==2
 assert abs(float(data['format']['duration'])-28)<.03
 decoded=subprocess.run(['ffmpeg','-v','error','-i',str(p),'-f','null','-'],capture_output=True,text=True);assert decoded.returncode==0 and not decoded.stderr.strip(),decoded.stderr
 boxes={};offset=0
 with p.open('rb') as f:
  while offset<p.stat().st_size:
   f.seek(offset);head=f.read(8);size,tag=struct.unpack('>I4s',head)
   if size==1:size=struct.unpack('>Q',f.read(8))[0]
   if size==0:size=p.stat().st_size-offset
   boxes[tag.decode('ascii')]=offset;offset+=size
 assert boxes['moov']<boxes['mdat']
 if quality=='720p':assert p.stat().st_size<16*1024*1024
 proof[quality]={'bytes':p.stat().st_size,'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'width':width,'height':height,'fps':24,'frames':672,'duration':28,'decoder':'PASS','streaming_fast_start':'PASS'}
r=subprocess.run(['ffmpeg','-hide_banner','-nostats','-i',str(downloads/'MayhemSurvivors-Gameplay-Trailer-1080p.mp4'),'-vn','-af','loudnorm=I=-15:TP=-1.5:LRA=8:print_format=json','-f','null','-'],capture_output=True,text=True)
metrics=json.loads(re.search(r'\{[^{}]+"input_i"[^{}]+\}',r.stderr,re.S)[0])
assert -19<float(metrics['input_i'])<-12 and float(metrics['input_tp'])<-.1,metrics
proof['audio']={'integrated_lufs':float(metrics['input_i']),'true_peak_dbtp':float(metrics['input_tp']),'stereo':True,'clipping_check':'PASS'}
proof['verified_run']={k:run[k] for k in ['seed','victory','wave','time','kills','level','earned','simulation_steps','timing_status']}
(downloads/'TRAILER_QA.json').write_text(json.dumps(proof,indent=2));print(json.dumps(proof,indent=2))
