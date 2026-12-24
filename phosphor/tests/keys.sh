#!/bin/bash
# Drives the real program inside tmux with real key presses. Needs tmux.
FAILED=0
ROOT=$(cd "$(dirname "$0")/.." && pwd)
export HOME=$(mktemp -d) LC_ALL=C.UTF-8 EDITOR=/tmp/fakeed; cd "$HOME"
printf '#!/bin/sh\necho "$1" > /tmp/edited\n' > /tmp/fakeed; chmod +x /tmp/fakeed; rm -f /tmp/edited
mkdir -p Downloads Documents projects/null-pkg Music locked "專案筆記" "한국어 폴더" a_really_long_directory_name_that_goes_on_and_on
for i in 00 01 02 03 04 05; do head -c 3000 /dev/zero > Downloads/file$i.zip; done
printf '# nullos\nBuilt from scratch.\n' > README.md; echo hi > .secret; echo x > notes.txt; echo x > zed.log
ln -s projects proj-link; mkfifo pipe; touch "$(printf 'bad\xffname\033[31m')"
tmux -f /dev/null new-session -d -s t -x 110 -y 28 "bash --norc"; sleep .5
k(){ for a in "$@"; do tmux send-keys -t t "$a"; sleep .12; done; sleep .25; }
shot(){ echo "=== $1"; tmux capture-pane -t t -p; }
ok(){ if eval "$2"; then echo "PASS $1"; else echo "FAIL $1"; FAILED=1; shot fail; fi; }
has(){ tmux capture-pane -t t -p | grep -qF -- "$1"; }
export PATH=$ROOT:$PATH
tmux send-keys -t t "export PATH=$PATH HOME=$HOME EDITOR=$EDITOR LC_ALL=C.UTF-8; cd ~; eval \"\$(nf --shell-init)\"; clear; nf" Enter; sleep 1

k '/' ; tmux send-keys -t t -l "down"; sleep .3; k Enter; ok "find narrows, wasd types" 'has "find: down  1 found"'
k Enter; ok "enter folder" 'has "~/Downloads/"'; :
k s s; ok "S moves" 'has " 3/6 "'; k w; ok "W moves" 'has " 2/6 "'; k Down; ok "arrow" 'has " 3/6 "'
k a; ok "A back, focus kept" 'has "- Downloads/"'; k d; ok "D enters, position kept" 'has " 3/6 "'
k Enter; ok "binary without desktop" 'has "no desktop here"'
k Home Space Space c a n; tmux send-keys -t t -l "wasd dir"; k Enter; ok "new folder" '[ -d "$HOME/wasd dir" ]'
k Enter v; sleep .5; ok "copy 2" '[ -f "wasd dir/file00.zip" ] && [ -f "wasd dir/file01.zip" ] && [ -f Downloads/file00.zip ]'
k v; sleep .5; ok "paste again keeps both" '[ -f "wasd dir/file00 (1).zip" ]'
k Home x a v; sleep .5; ok "cut+paste" '[ -f "file00 (1).zip" ] && [ $(ls "wasd dir" | wc -l) = 3 ]'
k r C-u; tmux send-keys -t t -l "ren.zip"; k Enter; ok "rename" '[ -f ren.zip ] && [ ! -e "file00 (1).zip" ]'
k r C-u; tmux send-keys -t t -l "README.md"; k Enter; ok "rename never overwrites" 'has "already exists" && [ -f ren.zip ]'
k DC n; ok "Del n keeps" '[ -f ren.zip ]'; k DC y; sleep .4
ok "trash" '[ ! -e ren.zip ] && [ -f .local/share/Trash/files/ren.zip ] && grep -q "^Path=$HOME/ren.zip" .local/share/Trash/info/ren.zip.trashinfo'
k '/'; tmux send-keys -t t -l README; k Enter Enter; sleep .4; ok "editor opens text" 'grep -q README.md /tmp/edited'; ok "screen back after editor" 'has "Built from scratch."'
k Escape . ; ok "hidden" 'has ".secret"'; k .; k o; ok sort 'has "sort:size"'; k o o
k '/'; tmux send-keys -t t -l pipe; k Enter; ok "fifo doesn't hang" 'has "special file"'; k Escape
k '/'; tmux send-keys -t t -l documents; k Enter c Enter v; sleep .4; ok "folder into itself refused" 'has "inside itself"'; k a
k '/'; tmux send-keys -t t -l bad; k Enter; k Escape
touch newfile_outside; sleep 1.5; ok "auto refresh" 'has newfile_outside'
k '?'; ok "help" 'has "back up one folder"'; k Escape
k End; tmux send-keys -t t -H 1b 5b 31 7e; sleep .4; ok "Home in another terminal style" 'has " 1/1"'
tmux send-keys -t t -H 1b 5b 31 3b 35 44; sleep .4; ok "unknown key codes are ignored" 'has "PHOSPHOR  ~/ "'
tmux resize-window -t t -x 50 -y 12; sleep .5; tmux resize-window -t t -x 20 -y 4; sleep .4; tmux resize-window -t t -x 110 -y 28; sleep .5; ok "resize" 'has "sort:name"'
k '/' ; tmux send-keys -t t -l music; k Enter Enter q; k p w d Enter; ok "Q leaves shell in folder" 'has "$HOME/Music"'
# previews
P=$HOME/pv; mkdir $P; seq -f 'line %g' 1 5000 > $P/a_long.txt; printf 'x%.0s' {1..300} > $P/b_wide.txt; echo END >> $P/b_wide.txt
printf 'print("hi")\n' > $P/c_code.py; cp /bin/true $P/d_prog; : > $P/e_empty; seq 1 400000 > $P/f_big.log
if command -v ffmpeg >/dev/null; then
  ffmpeg -v error -f lavfi -i testsrc2=s=320x180:r=10:d=3 -y $P/g_vid.mp4; ffmpeg -v error -f lavfi -i testsrc=s=200x200 -frames:v 1 -y $P/h_pic.png
  cp $P/h_pic.png "$P/i_50%03d -y.jpg"; printf '\0not a video' > $P/j_bad.mp4; (cat $P/h_pic.png | head -c 40) > $P/k_cut.png
fi
sum=$(cat $P/* | sha256sum)
tmux send-keys -t t "clear; COLORTERM=truecolor nf $P" Enter; sleep .8
ok "text: line numbers and count" 'has "lines 1-21 of 5000" && has " 21 line 21"'
k j; ok "J scrolls from the list" 'has "lines 4-24 of 5000" && has " 1/"'
k Tab s s; ok "Tab reads, S scrolls the file" 'has "lines 6-26" && has "reading:"'; k NPage; ok "PgDn" 'has "lines 26-46"'
k End; ok "End" 'has "lines 4980-5000 of 5000"'; k s s; ok "stops at the end" 'has "lines 4980-5000"'; k Home; ok "Home" 'has "lines 1-21"'
k x r DC n; ok "read only: edit keys do nothing" 'has "reading:" && [ -f $P/a_long.txt ]'
k s s s; echo more >> $P/a_long.txt; sleep 1.3; k s; ok "stays put when the file grows" 'has "reading:" && has "-25 of 5001"'; truncate -s -5 $P/a_long.txt; sleep 1.2
k a s; ok "A goes back to the list" 'has " 2/"'; ok "long lines wrap" 'has "xxxxEND" || has "xEND"'
k s; ok "code" 'has "print(\"hi\")"'; k s; ok "program: raw view" 'has "compiled program, raw view" && has "000000 7f 45 4c 46"'
k Tab End; ok "raw view scrolls" '! has "000000 7f 45"'; k a s; ok "empty file" 'has "0B  empty"'
k s; ok "big file opens fast" 'has "of many"'; k Tab End; ok "big file to the end" 'has "of 400000" && has "400000 400000"'; k a
pic(){ tmux capture-pane -t t -p | grep -qE '[▀▄█▌▐▖▗▘▝▙▛▜▟▚▞]'; }
vid(){ tmux capture-pane -t t -p -e | grep -aE '[▀▄█▌▐▖▗▘▝▙▛▜▟▚▞]' | md5sum; }
if command -v ffmpeg >/dev/null; then
  k s; sleep 1.2; A=$(vid); ok "video shows" 'pic && has "320x180  0:03" && has "playing"'; sleep .7; B=$(vid); ok "video moves" '[ "$A" != "$B" ]'
  sleep 3.2; A=$(vid); sleep .5; ok "video loops" '[ "$A" != "$(vid)" ]'
  k '?'; ok "help covers the video" '! pic'; k Escape; sleep .8; ok "video comes back" 'pic'
  k s; sleep .8; ok "picture shows" 'pic && has "200x200"'; ok "video stopped" '! pgrep -f "[f]fmpeg.*stream_loop" >/dev/null'
  k s; sleep .8; ok "odd picture name" 'pic && has "200x200"'; k s; sleep .8; ok "broken video" 'has "be shown" && ! pic'
  k s; sleep .8; ok "cut-off picture" '! pic'; k w w; sleep .7; k p; ok "P turns pictures off" 'has "pictures and video are off" && ! pic'; k p
  tmux resize-window -t t -x 90 -y 24; sleep 1; ok "picture after resize" 'pic'; tmux resize-window -t t -x 110 -y 28; sleep .5
  k w w w; sleep .7; k q; sleep .5; ok "nothing left running" '! pgrep -f "[f]fmpeg.*protocol_whitelist" >/dev/null'
else k q; fi
ok "previews never change files" '[ "$sum" = "$(cat $P/* | sha256sum)" ]'
# big copy: cancel leaves nothing behind
head -c 3000000000 /dev/zero > $HOME/big.bin; tmux send-keys -t t "clear; nf ~" Enter; sleep .7
k '/'; tmux send-keys -t t -l big; k Enter; tmux send-keys -t t c v; sleep .25; tmux send-keys -t t Escape; sleep 1.5
ok "cancel copy cleans up" 'has stopped && [ -z "$(ls -A | grep nf-part)" ] && [ ! -e "big (1).bin" ]'; rm big.bin
k q; tmux send-keys -t t "clear; TERM=linux nf /" Enter; sleep .7; ok "linux console, root folder" 'has "etc/"'; k a q; tmux kill-session -t t; rm -rf "$HOME"; exit $FAILED
