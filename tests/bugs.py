"""bugs.py - mistakes that are put into the logic analyzer, and the stage of Vivado that notices them (Chapter 9): python3 tests/bugs.py [name ...]

Every bug replaces one text in one file. Two stages: elaboration and synthesis. Result: results/bugs.json, only messages that the good version does not have.
Vivado reads the commands from its input (-mode tcl), so that it shows every error and goes on.
"""
import json
import os
import re
import subprocess
import sys
import tempfile

BOOK = os.path.realpath(os.path.join(os.path.dirname(__file__), ".."))
SRC = os.path.join(BOOK, "..", "fpga", "rtl")
FILES = ["sync_bit.vhd", "uart_rx.vhd", "uart_tx.vhd", "la_core.vhd", "la_top.vhd"]
HIT = """  hit <= and (((cur xnor value) and ((cur xor old) or not edges))
              or not mask);
"""
BUGS = {
    "good": ("", "", ""),
    "name": ("la_top.vhd", "entity work.uart_tx generic", "entity work.uart_tz generic"),
    "width": ("la_top.vhd", "tx_data  <= rd_data;", "tx_data  <= rd_data(6 downto 0);"),
    "index": ("uart_rx.vhd", "data <= rx & data(7 downto 1);", "data <= rx & data(8 downto 2);"),
    "generic": ("la_top.vhd", "CLK_HZ : positive := 100_000_000", "CLK_HZ : positive := 100_000"),
    "input": ("la_top.vhd", "probe => probe, arm => arm,", "probe => probe,"),
    "clause": ("sync_bit.vhd", "when rising_edge(clk);", "when rising_edge(clk) else (others => '0');"),
    "undriven": ("la_top.vhd", "valid => rx_valid,", "valid => open,"),
    "two": ("la_top.vhd", "  led <= done", "  rx_data(0) <= rxd;\n  led <= done"),
    "sensitivity": ("la_core.vhd", HIT, "  process (cur, old)\n  begin\n    hit <= and (((cur xnor value) and ((cur xor old) or not edges)) or not mask);\n  end process;\n"),
    "latch": ("la_core.vhd", HIT, "  process (all)\n  begin\n    if state = WAITING then\n      hit <= and (((cur xnor value) and ((cur xor old) or not edges)) or not mask);\n    end if;\n  end process;\n"),
    "loop": ("la_core.vhd", HIT, "  hit <= (and (((cur xnor value) and ((cur xor old) or not edges)) or not mask)) or (hit and not arm);\n"),
    "narrow": ("la_core.vhd", "signal left       : unsigned(AW - 1 downto 0)", "signal left       : unsigned(AW - 3 downto 0)"),
    "dead": ("la_top.vhd", "arm     <= '1';", "arm     <= '0';"),
    "wrong": ("la_core.vhd", "left  <= after_t - 1;", "left  <= after_t - 2;"),
}

if __name__ == "__main__":
    home = os.path.expanduser("~")
    env = {"HOME": home, "PATH": f"{home}/Xilinx/2025.2/Vivado/bin:/usr/bin:/bin", "LC_ALL": "en_US.UTF-8", "LOCPATH": f"{home}/.locale", "LD_LIBRARY_PATH": f"{home}/vivado-libs"}
    path = os.path.join(BOOK, "results", "bugs.json")
    result = json.load(open(path)) if sys.argv[1:] and os.path.exists(path) else {}
    with tempfile.TemporaryDirectory() as d:
        tcl = []
        names = sys.argv[1:] or list(BUGS)
        for n in ["good"] + [x for x in names if x != "good"]:
            f, a, b = BUGS[n]
            os.makedirs(f"{d}/{n}")
            for s in FILES:
                text = open(f"{SRC}/{s}").read()
                if s == f:
                    assert text.count(a) == 1, (n, text.count(a))
                    text = text.replace(a, b)
                open(f"{d}/{n}/{s}", "w").write(text)
            for stage, opts in (("elaboration", "-rtl"), ("synthesis", "")):
                tcl.append(f"""create_project -in_memory -part xc7a35tcsg324-1
puts "@@ {n} {stage}"
read_vhdl -vhdl2008 {{{' '.join(f'{d}/{n}/{x}' for x in FILES)}}}
synth_design -top la_top -part xc7a35tcsg324-1 {opts}
puts "@@C LUT [llength [get_cells -quiet -hier -filter {{REF_NAME =~ LUT*}}]] FF [llength [get_cells -quiet -hier -filter {{REF_NAME =~ FD*}}]] BRAM [llength [get_cells -quiet -hier -filter {{REF_NAME =~ RAMB*}}]]"
puts "@@ end"
close_project""")
        open(f"{d}/run.tcl", "w").write("\n".join(tcl) + "\nexit\n")
        p = subprocess.run(["nice", "-n", "19", "vivado", "-mode", "tcl", "-nojournal", "-log", "v.log"], cwd=d, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, stdin=open(f"{d}/run.tcl"))
        open(os.path.join(BOOK, "build", "tmp", "log", "bugs.log"), "w").write(p.stdout)
        base = {}
        for n, stage, text in re.findall(r"@@ (\w+) (\w+)\n(.*?)@@ end", p.stdout, re.S):
            msgs = []
            for line in text.split("\n"):
                m = re.search(r"(WARNING|CRITICAL WARNING|ERROR): \[([^\]]+)\] (.*)", line)
                if m:
                    msgs.append([m[1], m[2], re.sub(r"\s*\[?/\S*/" + n + r"/(\S+?:\d+)\]?", r" [\1]", m[3])])
            c = re.search(r"@@C LUT (\d+) FF (\d+) BRAM (\d+)", text)
            if stage == "synthesis":
                result.setdefault(n, {})["cells"] = [int(x) for x in c.groups()]
            if n == "good":
                base[stage] = {(a, b, re.sub(r":\d+", "", c)) for a, b, c in msgs}
                result.setdefault(n, {})[stage] = msgs
            else:
                result.setdefault(n, {})[stage] = [x for x in msgs if (x[0], x[1], re.sub(r":\d+", "", x[2])) not in base[stage]]
    json.dump(result, open(path, "w"), indent=1, sort_keys=True)
    for n in result:
        print(n, result[n]["cells"])
        for stage in ("elaboration", "synthesis"):
            for a, b, c in result[n].get(stage, [])[:6]:
                print(f"{n:12}{stage:12}{a:17}{b:14}{c[:150]}")
