"""tools/bitread.py against the numbers of UG470 and against a small file made by hand."""
import os
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "tools"))
from bitread import header, packets  # noqa: E402


def words(*w):
    return b"".join(struct.pack(">I", x) for x in w)


body = words(0xFFFFFFFF, 0xAA995566, 0x20000000, 0x30022001, 0x40050000, 0x30004000, 0x50000003, 1, 2, 3, 0x30008001, 0xD)
name, part = b"top\0", b"7a35tcsg324\0"
data = struct.pack(">H", 9) + bytes(9) + struct.pack(">H", 1) + b"a" + struct.pack(">H", 4) + name + b"b" + struct.pack(">H", 12) + part + b"e" + struct.pack(">I", len(body)) + body
fields, found = header(data)
assert fields == {"a": "top", "b": "7a35tcsg324"} and found == body
assert [(r, len(w) // 4) for r, w in packets(body)] == [(17, 1), (2, 3), (4, 1)]

plain = open(os.path.join(HERE, "..", "results", "bits", "plain.txt"), encoding="utf-8").read()
assert "2,192,012 bytes" in plain and 2192012 * 8 == 17536096      # UG470, Table 1-1
assert "547,420 words = 5,420 frames" in plain and "IDCODE   0362D093" in plain
print("bitread: 5 checks passed")
