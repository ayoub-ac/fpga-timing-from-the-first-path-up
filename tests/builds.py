"""builds.py - the Vivado builds behind the numbers of the book. Part and tool: XC7A35T-1CSG324C, Vivado 2025.2."""
PART = "xc7a35tcsg324-1"


def v(top, period=0, src=None, xdc=None, part=PART, opts="", **gen):
    return dict(top=top, src=[f"{s}.vhd" for s in src or []] + [f"{top}.vhd"], period=period, gen=gen, xdc=xdc, part=part, opts=opts)


KEEP = "-control_set_opt_threshold 0"
CPU = ["cpu/rv_pkg", "cpu/rv_muldiv", "cpu/rv_csr", "cpu/rv_alu", "cpu/mem_sync", "cpu/rv_core"]
# speed grades and families: name: (part, period)
GRADES = {
    "1": ("xc7a35tcsg324-1", 6.0), "2": ("xc7a35tcsg324-2", 5.1), "3": ("xc7a35tcsg324-3", 4.6), "2l": ("xc7a35tlcsg324-2L", 7.2),
    "au1": ("xcau10p-ffvb676-1-e", 3.6), "au2": ("xcau10p-ffvb676-2-e", 3.0)}
BUILDS = {
    **{f"02-ctrl{g}": v("ctrlset", 5.0, GROUPS=g, opts=KEEP) for g in (1, 2, 4, 8, 16, 32, 64)},
    **{f"02-ctrl{g}-auto": v("ctrlset", 5.0, GROUPS=g) for g in (1, 8, 16, 32, 64)},
    "02-pair": v("pair", 5.0),
    **{f"07-cpu-{g}{s}": dict(top="core_top", src=[f"{s_}.vhd" for s_ in CPU] + ["cpu/core_top.vhd"], period=round(p * k, 2), gen={}, xdc=None, part=part, opts="")
       for g, (part, p) in GRADES.items() for s, k in (("", 1), ("@a", 0.95), ("@b", 1.05))},
    "01-toobig": v("toobig", 10.0),
    "01-toobig-50": v("toobig", 10.0, part="xc7a50tcsg324-1"),
    "03-copies": v("copies", 2.0),
    "03-copies-keep": v("copies", 2.0, KEEP_THEM="true"),
    **{f"06-ram-{'reg' if o else 'raw'}": v("ram", 2.6, AW=10, DW=36, OUTREG=str(o).lower()) for o in (False, True)},
    "06-ram-no": v("ram", 2.6, AW=10, DW=36, OUTREG="true", COLLISION="no"),
    **{f"06-mul{n}": v("mul", 2.2, STAGES=n) for n in range(4)},
    **{f"06-chain{n}-{'near' if near else 'all'}": v("chain", 2.2, N=n, NEIGHBORS=str(near).lower()) for n in (32, 64) for near in (True, False)},
    **{f"06-big-{k}": v("ram", 3.0, AW=15, DW=32, OUTREG="true", **g) for k, g in (("speed", {}), ("power", {"DECOMP": "power"}), ("tall", {"HEIGHT": 2}), ("flat", {"HEIGHT": 1}))},
    **{f"06-au-{k}": v("ram", 2.0, AW=15, DW=32, OUTREG="true", part="xcau10p-sbvb484-1-e", HEIGHT=h) for k, h in (("free", -1), ("1", 1), ("2", 2), ("4", 4), ("8", 8))},
    **{f"06-{k}{2**a}@{p}": v("ram", p, AW=a, DW=32, STYLE=k) for k in ("distributed", "block") for a in range(5, 12) for p in (2.4, 2.5, 2.6)},
}

# Chapter 10: options and attributes of the synthesis
LA = dict(top="la_top", src=[f"volume1/{s}.vhd" for s in ("sync_bit", "uart_rx", "uart_tx", "la_core", "la_top")], period=5.0, gen={}, xdc=None, part=PART, opts="")
BUILDS.update({
    **{f"10-ram-{s}-{a}": v("ramstyle", 5.0, STYLE=s, AW=a) for s in ("auto", "block", "distributed", "registers") for a in (6, 9)},
    **{f"10-dsp-{m}-{a}": v("usedsp", 5.0, MULT=m, ADD=a) for m, a in (("auto", "auto"), ("no", "no"), ("yes", "yes"))},
    **{f"10-delay-{e}-{n}": v("delay", 5.0, EXTRACT=e, N=n) for e in ("yes", "no") for n in (20, 40)},
    **{f"10-fan-{n}{t}": v("fanout", p, LIMIT=n) for n in (10000, 128, 32) for t, p in (("", 2.5), ("@a", 2.4), ("@b", 2.6))},
    **{f"10-fsm-{e}{t}": v("states", p, ENCODING=e) for e in ("auto", "one_hot", "sequential", "gray", "johnson") for t, p in (("", 2.0), ("@a", 1.9), ("@b", 2.1))},
    **{f"10-ret-{r}{t}": v("retime", p, opts=f"-global_retiming {r}") for r in ("off", "auto", "on") for t, p in (("", 3.0), ("@a", 2.9), ("@b", 3.1))},
    **{f"10-share-{x}": v("share", 5.0, opts=f"-resource_sharing {x}") for x in ("on", "off", "auto")},
    **{f"10-share-{x}-fast": v("share", 2.0, opts=f"-resource_sharing {x}") for x in ("on", "off", "auto")},
    **{f"10-flat-{h}": {**LA, "opts": f"-flatten_hierarchy {h}"} for h in ("none", "rebuilt", "full")},
    **{f"10-cset-{n}": {**LA, "opts": f"-control_set_opt_threshold {n}"} for n in ("0", "auto", "8", "16", "64")},
})
