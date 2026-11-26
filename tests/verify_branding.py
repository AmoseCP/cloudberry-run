"""Verify the shipped Windows PE icon resources, not just export settings."""
from pathlib import Path
import struct

root = Path(__file__).resolve().parents[1]
exe = (root / 'builds/windows/CloudberryRun.exe').read_bytes()
ico = (root / 'assets/branding/cloudberry.ico').read_bytes()

def u16(data, at): return struct.unpack_from('<H', data, at)[0]
def u32(data, at): return struct.unpack_from('<I', data, at)[0]

expected = set()
sizes = []
for i in range(u16(ico, 4)):
    entry = 6 + i * 16
    sizes.append(ico[entry] or 256)
    length, offset = struct.unpack_from('<II', ico, entry + 8)
    expected.add(ico[offset:offset + length])
assert sizes == [16, 32, 48, 64, 128, 256], sizes
pe = u32(exe, 0x3C)
assert exe[pe:pe + 4] == b'PE\0\0'
assert u16(exe, pe + 4) == 0x8664, 'Expected Windows x86_64'
optional = pe + 24
assert u16(exe, optional) == 0x20B
section_table = optional + u16(exe, pe + 20)
sections = []
for i in range(u16(exe, pe + 6)):
    at = section_table + 40 * i
    virtual_size, rva, raw_size, raw = struct.unpack_from('<IIII', exe, at + 8)
    sections.append((rva, max(virtual_size, raw_size), raw))
def file_offset(rva):
    for base, length, raw in sections:
        if base <= rva < base + length:
            return raw + rva - base
    raise AssertionError(f'Unmapped RVA {rva:x}')
resource = file_offset(u32(exe, optional + 112 + 2 * 8))
icons = []
def walk(relative=0, path=()):
    at = resource + relative
    count = u16(exe, at + 12) + u16(exe, at + 14)
    for i in range(count):
        name, target = struct.unpack_from('<II', exe, at + 16 + 8 * i)
        branch = path + (name,)
        if target & 0x80000000:
            walk(target & 0x7fffffff, branch)
        elif branch[0] == 3:  # RT_ICON
            rva, length = struct.unpack_from('<II', exe, resource + target)
            start = file_offset(rva)
            icons.append(exe[start:start + length])
walk()
assert len(icons) == 6, f'Unexpected icon resource count: {len(icons)}'
assert set(icons) == expected, 'Windows EXE contains stale or different icons'
print('PASS: Windows x86_64 EXE contains all six custom icon sizes; no Godot icon frames')
