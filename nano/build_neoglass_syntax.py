#!/usr/bin/env python3
"""Recolor nano's built-in syntax files with the NeoGlass palette (same roles as bat/cat).

Each color rule is classified by what its regex matches (comment, string, number,
keyword list, function call); anything else falls back to a color-name mapping.
Re-run after a nano upgrade:  python3 ~/projects/kde-rice/nano/build_neoglass_syntax.py
"""
import glob, os, re

OUT = os.path.expanduser("~/projects/kde-rice/nano/syntax")
os.makedirs(OUT, exist_ok=True)

ROLE = {
    "comment":  "italic,#678",
    "string":   "#4ea",
    "number":   "#fc6",
    "keyword":  "#a8f",
    "function": "#0ef",
    "special":  "#f8d",
}
FG = {  # fallback by original color name
    "red": "#f58", "brightred": "#f58", "lightred": "#f58", "crimson": "#f58", "brick": "#f58", "rosy": "#f8d",
    "green": "#4ea", "brightgreen": "#4ea", "lightgreen": "#4ea", "lime": "#4ea", "mint": "#4ea", "sage": "#4ea",
    "yellow": "#fc6", "brightyellow": "#fc6", "lightyellow": "#fc6", "orange": "#fc6", "peach": "#fd9", "ocher": "#fc6",
    "sand": "#fd9", "tawny": "#fc6", "latte": "#fd9", "brown": "#fc6",
    "blue": "#cbf", "brightblue": "#cbf", "lightblue": "#cbf", "slate": "#89a",
    "magenta": "#a8f", "brightmagenta": "#a8f", "lightmagenta": "#a8f", "pink": "#f8d", "purple": "#a8f",
    "mauve": "#cbf", "plum": "#a8f", "beet": "#f58",
    "cyan": "#0ef", "brightcyan": "#0ef", "lightcyan": "#0ef", "lagoon": "#0ef", "sky": "#7cf", "teal": "#0ef", "sea": "#0ef",
    "white": "#eef", "brightwhite": "#fff", "lightwhite": "#fff", "black": "#123", "lightblack": "#678",
    "grey": "#678", "gray": "#678",
}
BG = {"red": "#522", "brightred": "#522", "lightred": "#522", "green": "#253", "brightgreen": "#253",
      "lightgreen": "#253", "yellow": "#542", "brightyellow": "#542", "lightyellow": "#542"}
BG_DEFAULT = "#326"

def classify(rx, syntax):
    if syntax in ("markdown", "nanohelp", "changelog", "email", "po", "patch", "default"):
        return None  # structure-based files: keep name mapping
    if re.match(r'"(def|function|fn|func|sub|proc|class|struct|impl|trait|interface) ', rx):
        return "function"
    if re.match(r'"@', rx) or re.match(r'"\\\\', rx):
        return "special"
    if re.search(r'start="(/\\\*|<!--|\\\(\\\*|#|--\[\[)', rx) or re.search(r'(#|//|--|;|%)\.\*"\s*$', rx) \
            or re.search(r'"\(\^\|\[\[:(blank|space):\]\]\)#', rx) or "/\\*" in rx:
        return "comment"
    if re.search(r'\[\^"|\[\^\'|\[\^`|"""|\'\'\'|start="\\?"', rx) or re.search(r'start="\'', rx):
        return "string"
    if re.search(r'\\<\(', rx) and "|" in rx and not re.search(r'\[0-9\]|:digit:', rx):
        return "keyword"
    if re.search(r'\[0-9\]|\[\[:digit:\]\]|:xdigit:|0x', rx) and not re.search(r'[a-z]{4,}\|', rx):
        return "number"
    if re.search(r'(\]\+|\]\*|\w)\s*(\(\[\[:blank:\]\]\*\)\?|\[\[:(blank|space):\]\]\*)?\\\(', rx) \
            or re.search(r'\\<(def|function|fn|func|sub|proc)\>', rx):
        return "function"
    return None

def recolor(spec, rx, syntax):
    attrs = [a for a in spec.split(",") if a in ("bold", "italic")]
    parts = [p for p in spec.split(",") if p not in ("bold", "italic")]
    fg = parts[0] if parts else ""
    bg = parts[1] if len(parts) > 1 else ""
    if spec.startswith(",") or (not fg and bg):
        return "," + BG.get(bg, BG_DEFAULT)
    role = classify(rx, syntax)
    if role:
        new = ROLE[role]
    elif fg in ("normal", ""):
        new = fg or "normal"
    else:
        new = FG.get(fg, fg)
    if attrs and "italic" not in new:
        new = ",".join(a for a in attrs if a not in new.split(",")) + "," + new if attrs else new
    if bg:
        new += "," + BG.get(bg, BG_DEFAULT)
    return new

files = sorted(glob.glob("/usr/share/nano/*.nanorc") + glob.glob("/usr/share/nano/extra/*.nanorc"))
for path in files:
    syntax = os.path.basename(path)[:-7]
    out = []
    for line in open(path, encoding="utf-8", errors="replace"):
        m = re.match(r'^(\s*i?color)\s+(\S+)\s+(.*)$', line.rstrip("\n"))
        if m:
            out.append(f"{m.group(1)} {recolor(m.group(2), m.group(3), syntax)} {m.group(3)}\n")
        else:
            out.append(line)
    open(f"{OUT}/{syntax}.nanorc", "w").write("".join(out))
print(f"{len(files)} syntax files -> {OUT}")
