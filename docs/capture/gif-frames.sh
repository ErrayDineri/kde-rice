#!/usr/bin/env bash
# gif-frames.sh <konsole_pid> <outdir> <width> <height> <steps-file>
# Like solo.sh, but keeps every other window minimized while it types the steps into the Konsole
# session (one per line: "text:<chars>" types, "key:enter" presses Enter, "up" sends Up, then
# "shot:<ms>" saves a frame shown for <ms>). Frames are cropped to the window: <outdir>/NNN-<ms>.png
set -euo pipefail
pid=$1 out=$2 rw=$3 rh=$4 steps=$5
tag="nggif$$"; tmp=$(mktemp -d); mkdir -p "$out"
run_js() { local id; id=$(qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.loadScript "$1" "$tag-$(basename "$1")")
  qdbus6 org.kde.KWin "/Scripting/Script$id" org.kde.kwin.Script.run >/dev/null
  sleep 0.3; qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.unloadScript "$tag-$(basename "$1")" >/dev/null; }
since=$(date '+%Y-%m-%d %H:%M:%S')
cat > "$tmp/hide.js" <<JS
const hidden = [];
for (const w of workspace.windowList()) {
  if (w.pid === $pid && w.normalWindow) { w.minimized = false; workspace.activeWindow = w;
    if (w.setMaximize) w.setMaximize(false, false); const s = workspace.virtualScreenSize;
    w.frameGeometry = {x: Math.round((s.width - $rw) / 2), y: Math.round((s.height - $rh) / 2), width: $rw, height: $rh};
  } else if (w.normalWindow && !w.minimized) { hidden.push(w.internalId.toString()); w.minimized = true; }
}
print("$tag HIDDEN " + hidden.join(","));
JS
restore() {  # always runs, even on failure: un-minimize what hide.js minimized
  local ids; ids=$(journalctl --user --since "$since" -o cat | grep "$tag HIDDEN" | tail -1 | sed "s/.*$tag HIDDEN //")
  printf 'const ids = "%s".split(",");\nfor (const w of workspace.windowList()) if (ids.includes(w.internalId.toString())) w.minimized = false;\n' "$ids" > "$tmp/restore.js"
  run_js "$tmp/restore.js"; rm -rf "$tmp"
}
trap restore EXIT
run_js "$tmp/hide.js"; sleep 2
cat > "$tmp/geo.js" <<JS
for (const w of workspace.windowList()) if (w.pid === $pid && w.normalWindow) {
  const g = w.frameGeometry, s = workspace.virtualScreenSize;
  print("$tag GEO " + g.x + " " + g.y + " " + g.width + " " + g.height + " SCREEN " + s.width); }
JS
run_js "$tmp/geo.js"; sleep 0.3
log=$(journalctl --user --since "$since" -o cat | grep "$tag")
read -r gx gy gw gh sw < <(sed -n "s/.*$tag GEO \(.*\) \(.*\) \(.*\) \(.*\) SCREEN \(.*\)/\1 \2 \3 \4 \5/p" <<<"$log" | tail -1)
svc=org.kde.konsole-$pid; n=0
send() { qdbus6 "$svc" /Sessions/1 org.kde.konsole.Session.sendText "$1" >/dev/null; }
while IFS= read -r st; do
  case $st in
    text:*) t=${st#text:}; for ((i=0; i<${#t}; i+=3)); do send "${t:i:3}"; sleep 0.04; done ;;
    key:enter) send $'\r' ;;
    up) send $'\e[A' ;;
    sleep:*) sleep "${st#sleep:}" ;;
    next) k=$((${k:-0}+1)); touch "$GIF_SIG/$k"; sleep "${GIF_SETTLE:-0.6}" ;;
    shot:*) n=$((n+1)); spectacle -b -n -f -o "$tmp/f.png" >/dev/null 2>&1
      python3 - "$tmp/f.png" "$out/$(printf %03d $n)-${st#shot:}.png" "$gx" "$gy" "$gw" "$gh" "$sw" <<'PY'
import sys
from PIL import Image
src,o,gx,gy,gw,gh,sw=sys.argv[1:]; im=Image.open(src); k=im.width/float(sw)
im.crop((int(float(gx)*k),int(float(gy)*k),int((float(gx)+float(gw))*k),int((float(gy)+float(gh))*k))).save(o)
PY
      ;;
  esac
done < "$steps"
echo "$n frames in $out"
