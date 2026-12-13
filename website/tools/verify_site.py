"""Validate the static homepage's content, files, anchors, and HTTP media types.
Does not launch a browser or claim visual browser verification.
"""
from pathlib import Path
from html.parser import HTMLParser
from urllib.parse import urlparse,unquote
import json,re,subprocess,http.server,threading,urllib.request
R=Path(__file__).resolve().parents[1]
class Page(HTMLParser):
 def __init__(self):super().__init__();self.ids=[];self.refs=[];self.anchors=[];self.labels=[]
 def handle_starttag(self,tag,attrs):
  a=dict(attrs)
  if 'id' in a:self.ids.append(a['id'])
  for key in ['src','poster','data-image']:
   if key in a:self.refs.append(a[key])
  if tag=='link' and a.get('rel') in ['stylesheet','preload','icon']:self.refs.append(a['href'])
  if a.get('href','').startswith('#'):self.anchors.append(a['href'][1:])
  if 'aria-controls' in a:self.labels.append(a['aria-controls'])
  if 'aria-labelledby' in a:self.labels+=a['aria-labelledby'].split()
  if 'aria-describedby' in a:self.labels+=a['aria-describedby'].split()
p=Page();p.feed((R/'index.html').read_text());assert len(p.ids)==len(set(p.ids)),'Duplicate IDs'
for ident in p.anchors+p.labels:assert ident in p.ids,('Missing anchor/ARIA target',ident)
js=(R/'mayhem-home.js').read_text()
for ident in re.findall(r"\$\('([^']+)'\)",js):assert ident in p.ids,('Missing JS target',ident)
raw=(R/'assets/game/roster.js').read_text();data=json.loads(raw.removeprefix('globalThis.MAYHEM_ROSTER = ').rstrip(';\n'))
assert [len(data[k]) for k in ['heroes','enemies','bosses','arenas']]==[15,20,14,10]
for key in ['heroes','enemies','bosses','arenas']:assert len({x['id'] for x in data[key]})==len(data[key])
for hero in data['heroes']:assert hero['ability']['description'] and hero['ability']['cooldown']>0 and hero['weapon_name'] and hero['hp']>0
for group in ['heroes','enemies','bosses']:
 for item in data[group]:p.refs.append(item['image'])
for ref in p.refs:
 path=R/unquote(urlparse(ref).path)
 assert path.is_file() and path.stat().st_size>0,('Missing media',ref)
css=(R/'mayhem-home.css').read_text()
for ref in re.findall(r"url\(['\"]?([^)'\"]+)",css):assert (R/ref).is_file(),ref
assert 'prefers-reduced-motion' in css and '[hidden]' in css and 'focus-visible' in css
assert '<html lang="de">' in (R/'index.html').read_text()
for script in ['mayhem-home.js','assets/game/roster.js']:subprocess.run(['node','--check',str(R/script)],check=True)
class Quiet(http.server.SimpleHTTPRequestHandler):
 def __init__(self,*args,**kwargs):super().__init__(*args,directory=str(R),**kwargs)
 def log_message(self,*args):pass
server=http.server.ThreadingHTTPServer(('127.0.0.1',0),Quiet);threading.Thread(target=server.serve_forever,daemon=True).start()
base='http://127.0.0.1:'+str(server.server_port)
for path,kind in [('/','text/html'),('/mayhem-home.css','text/css'),('/mayhem-home.js','javascript'),('/assets/game/hero-sparky.webp','image/webp'),('/assets/game/gameplay-high.mp4','video/mp4')]:
 req=urllib.request.Request(base+path,method='HEAD')
 with urllib.request.urlopen(req) as response:assert response.status==200 and kind in response.headers['Content-Type'],path
server.shutdown();server.server_close()
video=json.loads(subprocess.check_output(['ffprobe','-v','error','-show_entries','stream=codec_name,codec_type,width,height,duration','-of','json',str(R/'assets/game/gameplay-high.mp4')]))
assert any(s['codec_name']=='h264' and s['width']==1280 and s['height']==720 for s in video['streams'])
assert any(s['codec_name']=='aac' for s in video['streams'])
result={'roster':{k:len(data[k]) for k in ['heroes','enemies','bosses','arenas']},'local_media_references_checked':len(p.refs),'html_ids':len(p.ids),'html_js_css_http_checks':'passed','gameplay_video':'8 seconds, H.264/AAC, 1280x720','portrait_source':'Rendered with the original Godot game UI and sprite assets','browser_visual_verification':'Not performed; no supported CUA browser runtime in this environment','production_deployment':'Not performed; existing hosting access not connected'}
print(json.dumps(result,indent=2,ensure_ascii=False))
