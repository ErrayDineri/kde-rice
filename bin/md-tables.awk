# md-tables.awk -v W=<width>: prepare Markdown for glow in a terminal (used by bin/mdcat).
# - Tables that fit the window go to glow unchanged.
# - Wider tables (glow would cut their cells with "…") are drawn here instead, as a real table
#   whose long cells wrap onto extra lines. They're emitted between "\002RAW" / "\002END" marker
#   lines so mdcat prints them directly instead of feeding them to glow.
# - <img> inside tables becomes its alt text; GitHub alerts ([!NOTE]...) and LaTeX-coloured text
#   ($\color{..}\textsf{..}$) become plain Markdown. Code fences are left untouched.
BEGIN {
  E = "\033["; RST = E "0m"
  BORDER = E "38;2;61;74;102m"; HEAD = E "1;38;2;92;200;224m"; TXT = E "38;2;226;240;250m"
  BOLD = E "1;38;2;255;200;90m"; CODE = E "38;2;64;230;170;48;2;21;26;40m"; EM = E "3;38;2;196;181;253m"
}
function vislen(s,   t, n) {        # terminal columns: markup dropped, emoji = 2, VS16 = 0
  t = s; gsub(/\*\*|`|<[^>]*>/, "", t)
  n = gsub(/[\300-\377][\200-\277]*\357\270\217/, "XX", t)   # any char + VS16 (emoji style) -> 2 cols
  n = gsub(/\342[\214-\217\230-\236\254\255][\200-\277]/, "XX", t)  # ⌚⚡✅❌⭐… (U+2300-23FF, 2600-27BF, 2B00-2BFF) -> 2
  n = gsub(/\360[\200-\277][\200-\277][\200-\277]/, "XX", t)   # 4-byte (emoji) -> 2 cols
  gsub(/[\300-\377][\200-\277]*/, "X", t)          # any other multibyte char -> 1 col
  return length(t)
}
function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t]+$/, "", s); return s }
function imgalt(s,   out, tag, a) {  # <img ... alt="x" ...> -> x
  out = ""
  while (match(s, /<img[^>]*>/)) {
    tag = substr(s, RSTART, RLENGTH); a = ""
    if (match(tag, /alt="[^"]*"/)) a = substr(tag, RSTART + 5, RLENGTH - 6)
    match(s, /<img[^>]*>/); out = out substr(s, 1, RSTART - 1) a; s = substr(s, RSTART + RLENGTH)
  }
  return out s
}
function split_row(line, cells,   n, i, parts) {
  line = trim(line); sub(/^\|/, "", line); sub(/\|$/, "", line)
  gsub(/\\\|/, "\001", line)                   # escaped pipes are content
  n = split(line, parts, /\|/)
  for (i = 1; i <= n; i++) { cells[i] = trim(parts[i]); gsub(/\001/, "|", cells[i]) }
  return n
}
# style one word, carrying **bold** / `code` / *em* state across words of a cell
function styleword(w, base,   out, ch, i, n, cur, want) {
  out = ""; n = length(w); i = 1; cur = ""
  while (i <= n) {
    if (substr(w, i, 2) == "**" && !incode) { inbold = !inbold; i += 2; continue }
    ch = substr(w, i, 1)
    if (ch == "`") { incode = !incode; i++; continue }
    if (ch == "*" && !incode && !inbold) { inem = !inem; i++; continue }
    want = incode ? CODE : inbold ? BOLD : inem ? EM : base
    if (want != cur) { out = out RST want; cur = want }   # codes only on style change: keeps UTF-8 bytes together
    out = out ch; i++
  }
  return out RST
}
# wrap cell text to width cw into L[1..k] (styled) / LW[1..k] (visible widths); returns k
function wrapcell(text, cw, base,   words, nw, i, k, cur, curw, ww, sw) {
  inbold = incode = inem = 0
  nw = split(text, words, / +/); k = 0; cur = ""; curw = 0
  for (i = 1; i <= nw; i++) {
    if (words[i] == "") continue
    ww = vislen(words[i]); sw = styleword(words[i], base)
    if (curw > 0 && curw + 1 + ww > cw) { L[++k] = cur; LW[k] = curw; cur = ""; curw = 0 }
    if (curw > 0) { cur = cur base " "; curw++ }
    cur = cur sw; curw += ww
  }
  if (curw > 0 || k == 0) { L[++k] = cur; LW[k] = curw }
  return k
}
function hline(l, m, r, n,   c, s) {
  s = BORDER l
  for (c = 1; c <= n; c++) s = s rep("─", cw[c] + 2) (c < n ? m : r)
  return s RST
}
function rep(ch, n,   s) { s = ""; while (n-- > 0) s = s ch; return s }
function drawrow(cells, n, base,   c, k, maxk, j, line, cl, cwid) {
  maxk = 0
  for (c = 1; c <= n; c++) {
    k = wrapcell(cells[c], cw[c], base)
    for (j = 1; j <= k; j++) { cl[c, j] = L[j]; cwid[c, j] = LW[j] }
    ck[c] = k; if (k > maxk) maxk = k
  }
  for (j = 1; j <= maxk; j++) {
    line = "  " BORDER "│" RST
    for (c = 1; c <= n; c++) {
      if (j <= ck[c]) line = line " " cl[c, j] rep(" ", cw[c] - cwid[c, j]) " "
      else line = line rep(" ", cw[c] + 2)
      line = line BORDER "│" RST
    }
    print line
  }
}
function draw_table(   r, c, n, nat, avail, total, big, hdr_empty, cell) {
  nc = split_row(imgalt(rows[1]), head)
  for (c = 1; c <= nc; c++) nat[c] = vislen(head[c])
  for (r = 3; r <= nrows; r++) {
    n = split_row(imgalt(rows[r]), cell)
    for (c = 1; c <= nc; c++) if (vislen(cell[c]) > nat[c]) nat[c] = vislen(cell[c])
  }
  avail = W - 2 - (3 * nc + 1); total = 0
  for (c = 1; c <= nc; c++) { cw[c] = nat[c]; total += cw[c] }
  while (total > avail) {                      # shrink the widest column, one column at a time
    big = 1; for (c = 2; c <= nc; c++) if (cw[c] > cw[big]) big = c
    if (cw[big] <= 8) break
    cw[big]--; total--
  }
  hdr_empty = 1; for (c = 1; c <= nc; c++) if (head[c] != "") hdr_empty = 0
  print "\002RAW"
  print "  " hline("╭", "┬", "╮", nc)
  if (!hdr_empty) { drawrow(head, nc, HEAD); print "  " hline("├", "┼", "┤", nc) }
  for (r = 3; r <= nrows; r++) {
    n = split_row(imgalt(rows[r]), cell)
    drawrow(cell, nc, TXT)
    if (r < nrows) print "  " hline("├", "┼", "┤", nc)
  }
  print "  " hline("╰", "┴", "╯", nc)
  print ""
  print "\002END"
}
function flush_table(   r, c, n, wid, maxw, cell) {
  if (nrows == 0) return
  if (nrows < 2 || rows[2] !~ /^[ \t]*\|?[ \t:|-]+$/) {   # not a real table
    for (r = 1; r <= nrows; r++) print rows[r]; nrows = 0; return
  }
  maxw = 0
  for (r = 1; r <= nrows; r++) {
    if (r == 2) continue
    n = split_row(imgalt(rows[r]), cell); wid = 1
    for (c = 1; c <= n; c++) wid += vislen(cell[c]) + 3
    if (wid > maxw) maxw = wid
  }
  if (maxw <= W - 4) { for (r = 1; r <= nrows; r++) print imgalt(rows[r]) }
  else draw_table()
  nrows = 0
}
/^[ \t]*(```|~~~)/ { flush_table(); fence = !fence; print; next }
fence { print; next }
/^[ \t]*\|/ { rows[++nrows] = $0; next }
/^[ \t]*>[ \t]*\[!(NOTE|TIP|IMPORTANT|WARNING|CAUTION)\]/ {
  flush_table(); t = $0; sub(/.*\[!/, "", t); sub(/\].*/, "", t)
  icon["NOTE"] = "ℹ️  Note"; icon["TIP"] = "💡 Tip"; icon["IMPORTANT"] = "❗ Important"
  icon["WARNING"] = "⚠️  Warning"; icon["CAUTION"] = "🛑 Caution"
  print "> **" icon[t] "**"; print ">"; next
}
/\$\{?\\(color|text)/ {
  flush_table(); t = $0
  gsub(/\\color\{[^}]*\}/, "", t); gsub(/\\text(sf|bf|rm|tt|it)?\{/, "", t); gsub(/[${}]/, "", t)
  print t; next
}
{ flush_table(); print }
END { flush_table() }
