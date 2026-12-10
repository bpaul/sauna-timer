# ABOUTME: Draws the sauna timer's launcher icon as a PNG, at the size given, with the standard library only.
# ABOUTME: An orange disc with three white steam strokes, drawn at 4x and averaged down for smooth edges.
import math, struct, sys, zlib

# Usage: make_icon.py OUTPUT.png SIZE
SIZE, SCALE = int(sys.argv[2]), 4
BIG = SIZE * SCALE

def inside_steam(x, y):
    for cx in (-0.22, 0.0, 0.22):
        for i in range(40):
            t = i / 39
            sy = 0.32 - t * 0.62
            sx = cx + 0.06 * math.sin(t * 2 * math.pi)
            if (x - sx) ** 2 + (y - sy) ** 2 < 0.055 ** 2:
                return True
    return False

def pixel(px, py):
    x = (px + 0.5) / BIG * 2 - 1
    y = (py + 0.5) / BIG * 2 - 1
    if x * x + y * y > 0.98:
        return (0, 0, 0, 0)
    if inside_steam(x, y):
        return (255, 255, 255, 255)
    return (234, 88, 12, 255)

rows = []
for y in range(SIZE):
    row = bytearray([0])
    for x in range(SIZE):
        acc = [0, 0, 0, 0]
        for sy in range(SCALE):
            for sx in range(SCALE):
                p = pixel(x * SCALE + sx, y * SCALE + sy)
                for c in range(4):
                    acc[c] += p[c]
        row += bytes(v // (SCALE * SCALE) for v in acc)
    rows.append(bytes(row))

def chunk(kind, data):
    return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data) & 0xFFFFFFFF)

png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", SIZE, SIZE, 8, 6, 0, 0, 0))
png += chunk(b"IDAT", zlib.compress(b"".join(rows), 9)) + chunk(b"IEND", b"")
open(sys.argv[1], "wb").write(png)
