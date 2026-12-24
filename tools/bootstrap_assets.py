from pathlib import Path
import shutil, subprocess, sys

ROOT=Path(__file__).resolve().parents[1]
TOOLS=ROOT/'tools'
NAMES=('hero','hero_female','disciple','rival','elder','female_blue','female_red')

def run(name):
    subprocess.run([sys.executable,str(TOOLS/name)],cwd=ROOT,check=True)

if __name__=='__main__':
    run('generate_assets.py')
    run('visual_upgrade.py')
    (TOOLS/'rig_source').mkdir(exist_ok=True)
    for name in NAMES:
        shutil.copy2(ROOT/'assets'/f'{name}.glb',TOOLS/'rig_source'/f'{name}.glb')
    run('environment_upgrade.py')
    run('rig_upgrade.py')
    run('generate_audio.py')
    run('validate.py')
    run('verify_rigs.py')
    run('validate_release.py')
