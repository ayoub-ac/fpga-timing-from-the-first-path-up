"""Reads a bitstream of the 7 series and prints its header and its packets (UG470, Chapter 5)."""
import struct
import sys

REGISTERS = {0: "CRC", 1: "FAR", 2: "FDRI", 3: "FDRO", 4: "CMD", 5: "CTL0", 6: "MASK", 7: "STAT", 8: "LOUT", 9: "COR0",
             10: "MFWR", 11: "CBC", 12: "IDCODE", 13: "AXSS", 14: "COR1", 16: "WBSTAR", 17: "TIMER", 19: "RBCRC_SW",
             22: "BOOTSTS", 24: "CTL1", 31: "BSPI"}
COMMANDS = {0: "NULL", 1: "WCFG", 2: "MFW", 3: "LFRM", 4: "RCFG", 5: "START", 6: "RCAP", 7: "RCRC", 8: "AGHIGH",
            9: "SWITCH", 10: "GRESTORE", 11: "SHUTDOWN", 12: "GCAPTURE", 13: "DESYNC", 15: "IPROG", 16: "CRCC",
            17: "LTIMER", 18: "BSPI_READ", 19: "FALL_EDGE"}
SYNC = bytes.fromhex("AA995566")


def header(data):
    """The text fields before the configuration data: design, part, date, time and the length."""
    at = 2 + struct.unpack(">H", data[:2])[0] + 2
    fields = {}
    while data[at:at + 1] != b"e":
        key, n = data[at:at + 1].decode(), struct.unpack(">H", data[at + 1:at + 3])[0]
        fields[key] = data[at + 3:at + 3 + n - 1].decode()
        at += 3 + n
    return fields, data[at + 5:at + 5 + struct.unpack(">I", data[at + 1:at + 5])[0]]


# [packets
def packets(body):
    """Yields (register, words) for every write after the sync word."""
    at = body.index(SYNC) + 4
    register = None
    while at < len(body):
        word, = struct.unpack(">I", body[at:at + 4])
        at += 4
        kind, opcode = word >> 29, word >> 27 & 3
        if kind == 1:
            register, count = word >> 13 & 0x1F, word & 0x7FF
        else:
            count = word & 0x7FFFFFF
        if opcode == 2 and count:
            yield register, body[at:at + 4 * count]
            at += 4 * count
# ]packets


def main(path):
    fields, body = header(open(path, "rb").read())
    print(f"design {fields['a'].split(';')[0]}, part {fields['b']}, {len(body):,} bytes")
    for register, words in packets(body):
        name, first = REGISTERS.get(register, f"register {register}"), struct.unpack(">I", words[:4])[0]
        if len(words) > 4:
            print(f"{name:<9}{len(words) // 4:>9,} words = {len(words) / 404:,.0f} frames")
        else:
            print(f"{name:<9}{first:08X}{'  ' + COMMANDS.get(first, '?') if name == 'CMD' else ''}")


if __name__ == "__main__":
    main(sys.argv[1])
