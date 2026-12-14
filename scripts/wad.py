"""Lecture seule d'un fichier .wad (v3) de Riot : retrouve une entrée par son chemin (xxhash64) et la décompresse."""
import struct, sys
from compression import zstd

P1, P2, P3, P4, P5 = 11400714785074694791, 14029467366897019727, 1609587929392839161, 9650029242287828579, 2870177450012600261
M = (1 << 64) - 1
rotl = lambda x, r: ((x << r) | (x >> (64 - r))) & M

def xxh64(data, seed=0):
    n = len(data); i = 0
    if n >= 32:
        v = [(seed + P1 + P2) & M, (seed + P2) & M, seed, (seed - P1) & M]
        while i <= n - 32:
            for k in range(4):
                lane = struct.unpack_from('<Q', data, i); i += 8
                v[k] = (rotl((v[k] + lane[0] * P2) & M, 31) * P1) & M
        h = (rotl(v[0], 1) + rotl(v[1], 7) + rotl(v[2], 12) + rotl(v[3], 18)) & M
        for k in range(4):
            h = ((h ^ (rotl((v[k] * P2) & M, 31) * P1 & M)) * P1 + P4) & M
    else:
        h = (seed + P5) & M
    h = (h + n) & M
    while i + 8 <= n:
        k1 = (rotl((struct.unpack_from('<Q', data, i)[0] * P2) & M, 31) * P1) & M
        h = (rotl(h ^ k1, 27) * P1 + P4) & M; i += 8
    if i + 4 <= n:
        h = (rotl(h ^ ((struct.unpack_from('<I', data, i)[0] * P1) & M), 23) * P2 + P3) & M; i += 4
    while i < n:
        h = (rotl(h ^ ((data[i] * P5) & M), 11) * P1) & M; i += 1
    h ^= h >> 33; h = (h * P2) & M; h ^= h >> 29; h = (h * P3) & M; h ^= h >> 32
    return h

def find(wad_path, entry_path):
    target = xxh64(entry_path.lower().encode())
    with open(wad_path, 'rb') as f:
        head = f.read(272)
        assert head[:2] == b'RW', 'pas un wad'
        count = struct.unpack_from('<I', head, 268)[0]
        table = f.read(count * 32)
        for j in range(count):
            h, off, csize, size, typ = struct.unpack_from('<QIIIB', table, j * 32)
            if h == target:
                f.seek(off); raw = f.read(csize)
                kind = typ & 0x0F
                if kind == 0: return raw
                if kind in (3, 4): return zstd.decompress(raw)
                raise SystemExit(f'type {kind} non géré')
    return None

if __name__ == '__main__':
    assert xxh64(b'') == 0xEF46DB3751D8E999, 'xxh64 incorrect'
    out = None
    for w in sys.argv[2:]:
        out = find(w, sys.argv[1])
        if out: break
    if out is None: raise SystemExit('introuvable')
    sys.stdout.buffer.write(out)
