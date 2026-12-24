#!/usr/bin/env bash
# Run with a booted device. AAPT2 points at the r34 executable.
set -euo pipefail
stock=${1:?stock APK}
patched=${2:?patched APK}
stock_pkg=${3:?stock package}
patched_pkg=${4:?patched package}
dir=${ARTIFACTS:-measurements}
mkdir -p "$dir"
timeout 60 adb wait-for-device
if [[ -n ${MICROG_APK:-} ]]; then
  adb install -r -g "$MICROG_APK" | grep -x Success
fi
python3 - "$dir" "$stock" "$patched" "$stock_pkg" "$patched_pkg" <<'PY'
import json, os, pathlib, re, subprocess, sys, time
root = pathlib.Path(sys.argv[1])
def run(*args):
    return subprocess.check_output(args, text=True, timeout=120).strip()
def shell(*args):
    return run('adb', 'shell', *args)
def sample(label, file, pkg):
    def save(name, value):
        (root/f'{name}-{label}.txt').write_text(value+'\n')
        return value
    metrics = {'apk_bytes': os.stat(file).st_size}
    tree = save('manifest', run(os.getenv('AAPT2','aapt2'), 'dump','xmltree',
                                '--file','AndroidManifest.xml',file))
    tags = re.findall(r'^\s*E: ([\w-]+)', tree, re.M)
    if 'application' not in tags:
        sys.exit('invalid manifest dump')
    for tag in ('service','receiver','provider'):
        metrics[tag+'s'] = tags.count(tag)
    if 'Success' not in save('install', run('adb','install','-r','-g',file)).splitlines():
        sys.exit('install failed')
    save('package', shell('dumpsys','package',pkg))
    paths = re.findall(r'^package:(.+)$',shell('pm','path',pkg),re.M)
    if not paths:
        sys.exit('no installed package')
    shell('am','force-stop',pkg)
    launch = save('launch',shell('am','start','-W','-a','android.intent.action.MAIN',
                                 '-c','android.intent.category.LAUNCHER','-p',pkg))
    if not re.search(r'^Status: ok$',launch,re.M):
        sys.exit('launch failed')
    metrics['cold_start_ms'] = int(re.search(r'^TotalTime:\s*(\d+)',launch,re.M)[1])
    time.sleep(20)
    mem = save('meminfo',shell('dumpsys','meminfo',pkg))
    pss = re.search(r'TOTAL PSS:\s*(\d+)',mem)
    metrics['pss_kb_20s'] = int(pss[1]) if pss else None
    def ticks():
        pid = int(shell('pidof',pkg))
        fields = shell('cat',f'/proc/{pid}/stat').rsplit(')',1)[1].split()
        return pid, fields[19], int(fields[11])+int(fields[12])
    try:
        before = ticks()
        time.sleep(30)
        after = ticks()
        metrics['idle_ticks_30s'] = after[2]-before[2] if before[:2]==after[:2] else None
    except (subprocess.CalledProcessError, ValueError, IndexError):
        metrics['idle_ticks_30s'] = None
    try:
        metrics['installed_apk_bytes'] = sum(int(shell('stat','-c','%s',p)) for p in paths)
    except (subprocess.CalledProcessError, ValueError):
        metrics['installed_apk_bytes'] = None
    shell('am','force-stop',pkg)
    return metrics

stock = sample('stock',sys.argv[2],sys.argv[4])
patched = sample('patched',sys.argv[3],sys.argv[5])
delta = {k: patched[k]-v if None not in (v,patched[k]) else None for k,v in stock.items()}
data = dict(stock=stock, patched=patched, patched_minus_stock=delta)
(root/'measurements.json').write_text(json.dumps(data,indent=2)+'\n')
lines = ['# Device measurements','','| Metric | Stock | Patched | Patched minus stock |',
         '|---|---:|---:|---:|']
for key in stock:
    cells = ['n/a' if v[key] is None else str(v[key]) for v in data.values()]
    lines.append('| '+' | '.join([key,*cells])+' |')
(root/'numbers.md').write_text('\n'.join(lines)+'\n')
print(*lines,sep='\n')
PY
