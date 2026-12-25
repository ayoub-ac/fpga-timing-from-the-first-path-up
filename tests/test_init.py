import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
from init import init_of, matters, table  # noqa: E402

XOR6 = 0x6996966996696996
assert init_of(lambda *x: sum(x) % 2, 6) == XOR6
assert init_of(lambda a, b, c: a ^ b ^ c, 3) == 0x96
assert init_of(lambda a, b, c: a & b | a & c | b & c, 3) == 0xE8
assert init_of(lambda a, b, s: b if s else a, 3) == 0xCA
assert table(0xCA, 3) == [0, 1, 0, 1, 0, 0, 1, 1]
assert [matters(0xAA, 3, k) for k in range(3)] == [True, False, False]
print("init.py: 6 checks passed")
