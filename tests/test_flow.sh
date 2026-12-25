#!/bin/bash
# test_flow.sh - builds the logic analyzer with tools/flow.tcl from a small repository, then six broken versions of it (Chapter 8):
#   bash tests/test_flow.sh        from the folder of the volume; result in results/project/flow.txt
export LC_ALL=${LC_ALL:-en_US.UTF-8} PATH=${VIVADO:-$HOME/Xilinx/2025.2/Vivado}/bin:$PATH
b=$(pwd); w=$(mktemp -d); r=$b/results/project/flow.txt; : > "$r"
mkdir -p "$w/repo/rtl"; cd "$w/repo" || exit 1
for f in sync_bit.vhd uart_rx.vhd uart_tx.vhd la_core.vhd la_top.vhd la_top.xdc; do cp "$b/rtl/volume1/$f" rtl/; done
cp "$b/tools/flow.tcl" .
git init -q .; git config user.email test@example.com; git config user.name test; git add .; git commit -qm first
build() { # name, arguments
  local n=$1; shift
  ( cd "$w" && nice -n 19 vivado -mode batch -nojournal -log "$n.log" -source "$w/repo/flow.tcl" -tclargs "$@" > "$n.out" 2>&1; e=$?
    echo "$n: exit $e, $(grep -h '^BUILD\|^ERROR' "$n.out" | head -1 | sed "s#$w/##g"), checkpoints: $(cd "$1" && ls ./*.dcp 2>/dev/null | wc -l)" ) | tee -a "$r"
}
broken() { # name, file, sed command
  sed -i "$3" "rtl/$2"; git diff --quiet && echo "$1: nothing changed" | tee -a "$r"; build "$1" "$w/$1"; git checkout -q .
}
build good "$w/good"; build again "$w/again"; cat "$w/good/version.txt" | tee -a "$r"
python3 - "$w/good/la_top.bit" "$w/again/la_top.bit" <<'P' | tee -a "$r"
import sys
a, b = (open(x, "rb").read() for x in sys.argv[1:])
i, j = (x.index(bytes.fromhex("aa995566")) for x in (a, b))
print("bitstreams:", len(a), len(b), "header", i, "data equal:", a[i:] == b[j:], "different bytes:", sum(x != y for x, y in zip(a, b)))
P
rm "$w/good/la_top.bit"; build resume "$w/good" route; ls "$w/good" | tr '\n' ' ' | tee -a "$r"; echo >> "$r"
broken typo la_top.vhd "s/signal rx_valid /signal rx_vaild /"
broken port la_top.xdc "s/get_ports rxd/get_ports rxb/"
broken noclock la_top.xdc "s/^create_clock.*//"
broken period la_top.xdc "s/-period 10.000/-period 3.500/"
broken nopin la_top.xdc "s/.*PACKAGE_PIN T9 .*//"
broken comment uart_tx.vhd '$a -- one more comment'
grep -h "^CRITICAL\|^ERROR" "$w"/*.out | sed "s#$w/##g" | sort | uniq -c >> "$r"
cat "$w/comment/version.txt" >> "$r"
python3 - "$w/good" <<'P' >> "$r"
import os, sys, zipfile
for s in ("synth", "opt", "place", "phys", "route"):
    p = f"{sys.argv[1]}/{s}.dcp"; z = zipfile.ZipFile(p)
    print(f"== {s}.dcp {os.path.getsize(p)}")
    for i in z.infolist(): print(f"  {i.file_size:9} {i.filename}")
print(zipfile.ZipFile(f"{sys.argv[1]}/route.dcp").read("dcp.xml").decode()[:3000])
P
mkdir -p "$b/out/log"; cp "$w"/*.out "$b/out/log/"; cd /; rm -rf "$w"
