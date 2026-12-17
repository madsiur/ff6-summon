#!/usr/bin/env python3

import binascii
import struct
import sys

# from snes9x and NSRT
def mirror_sum(data: bytearray, mask=0x800000) -> int:
    while (len(data) & mask) == 0 and mask != 0:
        mask = mask >> 1

    part1 = sum(data[0:mask]) & 0xFFFF
    part2 = 0

    next_length = len(data) - mask
    if next_length != 0:
        part2 = mirror_sum(data[mask:], mask >> 1)

        while next_length < mask:
            next_length = next_length * 2
            part2 = part2 * 2

    return (part1 + part2) & 0xFFFF

# from https://github.com/everything8215/ff6/blob/main/tools/fix_checksum.py
def update_checksum(rom_path):
    with open(rom_path, 'rb') as rom_file:
        rom_bytes = bytearray(rom_file.read())

    checksum_offset = 0xFFDC

    if len(rom_bytes) < checksum_offset + 4:
        raise ValueError("ROM is too small for the SNES header.")

    struct.pack_into('<HH', rom_bytes, checksum_offset, 0xAAAA, 0x5555)

    checksum = mirror_sum(rom_bytes)
    complement = checksum ^ 0xFFFF

    struct.pack_into('<HH', rom_bytes, checksum_offset,
                     complement, checksum)

    crc32 = binascii.crc32(rom_bytes) & 0xFFFFFFFF

    with open(rom_path, 'wb') as rom_file:
        rom_file.write(rom_bytes)

    print(f'SNES Checksum: 0x{checksum:04X}')
    print(f'SNES Complement: 0x{complement:04X}')
    print(f'ROM CRC32: 0x{crc32:08X}')


if __name__ == "__main__":
    if len(sys.argv) != 2:
        print(f'Usage: {sys.argv[0]} ROM')
        sys.exit(1)

    try:
        update_checksum(sys.argv[1])
    except Exception as error:
        print(f'Checksum error: {error}', file=sys.stderr)
        sys.exit(1)