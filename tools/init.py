"""init.py - what is in a LUT: python init.py 96 3   or   python init.py 64'h6996966996696996 6"""
import sys


# [init
def table(init, n):
    """The cells of a LUT with n inputs, cell 0 first."""
    return [init >> cell & 1 for cell in range(2 ** n)]


def matters(init, n, k):
    """Does input k change the output anywhere?"""
    t = table(init, n)
    return any(t[c] != t[c ^ (1 << k)] for c in range(2 ** n))


def init_of(f, n):
    """The other direction: the INIT of a function with n inputs."""
    return sum((f(*(c >> k & 1 for k in range(n))) & 1) << c
               for c in range(2 ** n))
# ]init


if __name__ == "__main__":
    value, n = int(sys.argv[1].split("h")[-1], 16), int(sys.argv[2])
    print(" ".join(f"I{k}" for k in reversed(range(n))), " O")
    for c, bit in enumerate(table(value, n)):
        print("  ".join(str(c >> k & 1) for k in reversed(range(n))), "  ", bit)
    print("inputs that matter:", *(f"I{k}" for k in range(n) if matters(value, n, k)))
