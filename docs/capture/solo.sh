#!/usr/bin/env bash
# solo.sh <pid> <out.png> [margin_px] [width height]   (optional size in logical px: window is resized and centered)
# Screenshot ONE window on the real desktop, with the real glass blur, while every other window
# is minimized (so only the wallpaper is behind it), then restore the windows that were hidden.
# Writes the full-screen shot cropped to the window (+ margin) to <out.png>.
set -euo pipefail
pid=$1 out=$2 margin=${3:-0} rw=${4:-0} rh=${5:-0}
tag="ngsolo$$"; tmp=$(mktemp -d)
run_js() {  # run_js <file> : load, run, unload a KWin script
  local id; id=$(qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.loadScript "$1" "$tag-$(basename "$1")")
  qdbus6 org.kde.KWin "/Scripting/Script$id" org.kde.kwin.Script.run >/dev/null
  sleep 0.3; qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.unloadScript "$tag-$(basename "$1")" >/dev/null
}
since=$(date '+%Y-%m-%d %H:%M:%S')
cat > "$tmp/hide.js" <<JS
const hidden = []; let geo = "";
for (const w of workspace.windowList()) {
  if (w.pid === $pid && w.normalWindow) {
    w.minimized = false; workspace.activeWindow = w;
    if ($rw > 0) { if (w.setMaximize) w.setMaximize(false, false); const s0 = workspace.virtualScreenSize;
      w.frameGeometry = {x: Math.round((s0.width - $rw) / 2), y: Math.round((s0.height - $rh) / 2), width: $rw, height: $rh}; }
    const g = w.frameGeometry; geo = g.x + " " + g.y + " " + g.width + " " + g.height;
  } else if (w.normalWindow && !w.minimized) { hidden.push(w.internalId.toString()); w.minimized = true; }
}
const s = workspace.virtualScreenSize;
print("$tag GEO " + geo + " SCREEN " + s.width + " " + s.height);
print("$tag HIDDEN " + hidden.join(","));
JS
run_js "$tmp/hide.js"
sleep "${SOLO_WAIT:-1.2}"   # let minimize animations, the resize and the app redraw finish
cat > "$tmp/geo.js" <<JS
for (const w of workspace.windowList()) if (w.pid === $pid && w.normalWindow) {
  const g = w.frameGeometry, s = workspace.virtualScreenSize;
  print("$tag GEO " + g.x + " " + g.y + " " + g.width + " " + g.height + " SCREEN " + s.width + " " + s.height);
}
JS
run_js "$tmp/geo.js"
spectacle -b -n -f -o "$tmp/full.png" >/dev/null 2>&1
log=$(journalctl --user --since "$since" -o cat 2>/dev/null | grep "$tag" || true)
ids=$(sed -n "s/.*$tag HIDDEN //p" <<<"$log" | tail -1)
cat > "$tmp/restore.js" <<JS
const ids = "$ids".split(",");
for (const w of workspace.windowList()) if (ids.includes(w.internalId.toString())) w.minimized = false;
JS
run_js "$tmp/restore.js"
read -r gx gy gw gh sw sh < <(sed -n "s/.*$tag GEO \([-0-9.]*\) \([-0-9.]*\) \([0-9.]*\) \([0-9.]*\) SCREEN \([0-9.]*\) \([0-9.]*\)/\1 \2 \3 \4 \5 \6/p" <<<"$log" | tail -1)
[[ -n ${gw:-} ]] || { echo "solo.sh: window $pid not found (journal: $log)" >&2; exit 1; }
python3 - "$tmp/full.png" "$out" "$gx" "$gy" "$gw" "$gh" "$sw" "$margin" <<'PY'
import sys
from PIL import Image
src,out,gx,gy,gw,gh,sw,m=sys.argv[1:]; im=Image.open(src)
k=im.width/float(sw); m=int(m)
box=[int(float(gx)*k)-m,int(float(gy)*k)-m,int((float(gx)+float(gw))*k)+m,int((float(gy)+float(gh))*k)+m]
box=[max(0,box[0]),max(0,box[1]),min(im.width,box[2]),min(im.height,box[3])]
im.crop(box).save(out)
PY
rm -rf "$tmp"
echo "$out"
