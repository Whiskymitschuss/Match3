"""Run build_store.py with Gradle intermediates in temporary RAM storage.

For disk-limited Linux build machines with /dev/shm and the Android template installed.
All normal signing arguments are forwarded unchanged; no credentials are logged here.
"""
from pathlib import Path
import os, shutil, subprocess, sys, tempfile

root=Path(__file__).resolve().parents[1]
props=root/'android/build/gradle.properties'
gradle=root/'android/build/build.gradle'
if not props.exists() or not gradle.exists():
    raise SystemExit('Install the Godot Android build template before using the RAM wrapper.')
original=props.read_text();original_gradle=gradle.read_text()
with tempfile.TemporaryDirectory(prefix='mayhem-android-',dir='/dev/shm') as temporary, tempfile.TemporaryDirectory(prefix='mayhem-bundle-',dir='/dev/shm') as staging:
    directory=Path(temporary)
    props.write_text(original.replace('org.gradle.jvmargs=-Xmx4536m','org.gradle.jvmargs=-Xmx1536m')+'\norg.gradle.daemon=false\norg.gradle.workers.max=2\n')
    gradle.write_text(original_gradle+f'''
// Temporary output relocation; restored by build_store_ram.py.
layout.buildDirectory.set(file('{directory}'))
gradle.projectsEvaluated {{
 def link = new File(projectDir, 'build/outputs').toPath()
 java.nio.file.Files.createDirectories(link.getParent())
 if (!java.nio.file.Files.exists(link, java.nio.file.LinkOption.NOFOLLOW_LINKS)) {{
  java.nio.file.Files.createSymbolicLink(link, new File('{directory}/outputs').toPath())
 }}
}}
''')
    env=os.environ.copy();env['GRADLE_OPTS']='-Dorg.gradle.daemon=false'
    try:
        result=subprocess.run([sys.executable,str(root/'tools/build_store.py'),'--staging-dir',staging,*sys.argv[1:]],env=env)
    finally:
        props.write_text(original);gradle.write_text(original_gradle)
        shutil.rmtree(root/'android/build/build',ignore_errors=True)
raise SystemExit(result.returncode)
