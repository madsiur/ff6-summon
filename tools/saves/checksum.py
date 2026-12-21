#!/usr/bin/env python3
"""
Fix saved game checksums in a Final Fantasy III (USA) .srm file.

SRAM layout ($306000-$307FFF, 8 KiB .srm file):
    $0000-$09FF  save slot 1   (maps to RAM $1600-$1FFF)
    $0A00-$13FF  save slot 2
    $1400-$1DFF  save slot 3

Checksum (C3/19D1): 16-bit sum of slot bytes $000-$9FD, carries discarded,
stored little-endian at slot offset $9FE-$9FF (RAM $1FFE).

Usage:
    srm_checksum.py save.srm                 fix every non-empty slot
    srm_checksum.py save.srm -s 1 2          fix only slots 1 and 2
    srm_checksum.py save.srm --check         report only, write nothing
    srm_checksum.py save.srm --backup        keep save.srm.bak before writing
"""

import argparse
import shutil
import sys

SRM_SIZE = 0x2000
SLOT_SIZE = 0xA00
SLOT_COUNT = 3
CHECKSUM_OFFSET = 0x9FE  # within a slot


def slot_base(slot: int) -> int:
    return (slot - 1) * SLOT_SIZE


def calc_checksum(data: bytes, slot: int) -> int:
    base = slot_base(slot)
    return sum(data[base:base + CHECKSUM_OFFSET]) & 0xFFFF


def stored_checksum(data: bytes, slot: int) -> int:
    off = slot_base(slot) + CHECKSUM_OFFSET
    return int.from_bytes(data[off:off + 2], "little")


def is_empty(data: bytes, slot: int) -> bool:
    # an unused slot is filled with one repeated byte (usually $FF or $00);
    # giving it a valid checksum would make the game load garbage
    base = slot_base(slot)
    body = data[base:base + CHECKSUM_OFFSET]
    return body.count(body[0]) == len(body)


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Fix FF3 (USA) .srm saved game checksums.")
    parser.add_argument("srm", help="path to the .srm file")
    parser.add_argument("-s", "--slot", type=int, nargs="+",
                        choices=range(1, SLOT_COUNT + 1), metavar="N",
                        help="slot(s) to fix, 1-3 (default: all non-empty)")
    parser.add_argument("--check", action="store_true",
                        help="only report checksums, do not write")
    parser.add_argument("--backup", action="store_true",
                        help="copy the file to <srm>.bak before writing")
    args = parser.parse_args()

    try:
        with open(args.srm, "rb") as f:
            data = bytearray(f.read())
    except OSError as e:
        print(f"error: {e}", file=sys.stderr)
        return 1

    if len(data) != SRM_SIZE:
        print(f"error: expected {SRM_SIZE} bytes, got {len(data)}",
              file=sys.stderr)
        return 1

    explicit = args.slot is not None
    slots = sorted(set(args.slot)) if explicit else range(1, SLOT_COUNT + 1)

    changed = False
    bad = False
    for slot in slots:
        old = stored_checksum(data, slot)
        new = calc_checksum(data, slot)
        status = "ok" if old == new else "BAD"

        if not explicit and is_empty(data, slot):
            print(f"slot {slot}: empty, skipped")
            continue

        print(f"slot {slot}: stored {old:04X}, calculated {new:04X} [{status}]",
              end="")
        if old == new:
            print()
            continue

        bad = True
        if args.check:
            print()
            continue

        off = slot_base(slot) + CHECKSUM_OFFSET
        data[off:off + 2] = new.to_bytes(2, "little")
        changed = True
        print(" -> fixed")

    if changed:
        if args.backup:
            shutil.copyfile(args.srm, args.srm + ".bak")
        with open(args.srm, "wb") as f:
            f.write(data)
        print(f"wrote {args.srm}")

    return 2 if (args.check and bad) else 0


if __name__ == "__main__":
    sys.exit(main())