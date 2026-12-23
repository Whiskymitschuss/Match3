"""Verify the standalone test APK and unpack its actual game resources for smoke tests."""
from pathlib import Path
import hashlib,json,os,struct,subprocess,zipfile
R=Path(__file__).resolve().parents[1];apk=R/'builds/MayhemSurvivors-3D-Beta-v0.7.0.apk';out=R/'tests/results';out.mkdir(exist_ok=True)
sdk=Path(os.environ.get('ANDROID_SDK_ROOT','/workspace/toolchain/android'))/'build-tools/36.1.0'
def command(name,args):
 r=subprocess.run([str(x) for x in args],capture_output=True,text=True,timeout=90);(out/(name+'.log')).write_text(r.stdout+r.stderr);assert r.returncode==0,(name,r.stderr[-600:]);return r.stdout+r.stderr
signature=command('apk-signature',[sdk/'apksigner','verify','--verbose','--print-certs',apk]);assert 'Verified using v2 scheme (APK Signature Scheme v2): true' in signature
command('apk-zipalignment',[sdk/'zipalign','-c','-P','16','4',apk])
manifest=command('apk-manifest',[sdk/'aapt2','dump','badging',apk]);assert "name='com.rfworlds.mayhemsurvivors.prototype3d'" in manifest and "versionCode='7'" in manifest and "application-label:'Mayhem 3D Test'" in manifest and 'android.permission.INTERNET' not in manifest
with zipfile.ZipFile(apk) as z:
 assert z.testzip() is None
 names=z.namelist();native=[n for n in names if n.startswith('lib/') and n.endswith('.so')];assert len(native)==2 and all('/arm64-v8a/' in n for n in native)
 for name in native:
  b=z.read(name);offset=struct.unpack_from('<Q',b,32)[0];size,count=struct.unpack_from('<HH',b,54)
  alignments=[struct.unpack_from('<Q',b,offset+i*size+48)[0] for i in range(count) if struct.unpack_from('<I',b,offset+i*size)[0]==1];assert all(n>=16384 for n in alignments)
 assert all(any(name in p for p in names) for name in ['scripts/motion_clips','scripts/ground_response','scripts/beast_motion','scripts/beast','scripts/rig','scripts/sculpt','scripts/game','scripts/mesh_factory','scripts/model','scripts/actor','scripts/arena','scripts/effects','scripts/hud'])
 assert not any('/tests/' in n or n.endswith(('.jks','.password','prototype3d.json')) or '/MayhemSurvivors/' in n for n in names)
 with zipfile.ZipFile(os.environ.get('MAYHEM_PACK','/tmp/mayhem-3d-runtime.zip'),'w',zipfile.ZIP_DEFLATED) as pack:
  for name in names:
   if name.startswith('assets/'):pack.writestr(name[len('assets/'):],z.read(name))
  for name in ['impact.gd','beast_poses.gd','rig_motion.gd','content.gd','campaign.gd','weapons.gd','systems.gd','world_campaigns.gd']:pack.writestr('tests/'+name,(R/'tests'/name).read_text())
report={'package':'com.rfworlds.mayhemsurvivors.prototype3d','version':'0.7.0-3d-beta','bytes':apk.stat().st_size,'sha256':hashlib.sha256(apk.read_bytes()).hexdigest(),'signature_v2':True,'native_abi':'arm64-v8a','elf_and_zip_alignment_16kb':True,'internet_permission':False,'separate_from_2d_app':True,'physical_android_test':'not performed'}
(R.parent/'Downloads').mkdir(exist_ok=True)
(R.parent/'Downloads/MAYHEM_3D_MOTION_APK_QA.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2))
