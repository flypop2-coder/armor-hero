"""Small lossless SWF container reader/writer for the combat resource patch."""
from pathlib import Path
import struct
import zlib

DEFINITIONS = {2,6,7,10,11,14,20,21,22,32,33,34,35,36,37,39,46,48,60,75,83,84,87,90,91}

def tags(data):
    pos = 0
    while pos + 2 <= len(data):
        h = struct.unpack_from('<H', data, pos)[0]; pos += 2
        code, size = h >> 6, h & 63
        if size == 63:
            size = struct.unpack_from('<I', data, pos)[0]; pos += 4
        assert pos + size <= len(data), 'truncated SWF tag'
        yield code, data[pos:pos + size]
        pos += size
        if code == 0: break

def tag(code, body):
    return (struct.pack('<H', (code << 6) | len(body)) if len(body) < 63 else struct.pack('<HI', (code << 6) | 63, len(body))) + body

class SWF:
    def __init__(self, path):
        packed = Path(path).read_bytes()
        self.raw = packed[:8] + zlib.decompress(packed[8:]) if packed[:3] == b'CWS' else packed
        assert len(self.raw) == struct.unpack_from('<I', self.raw, 4)[0]
        start = 8 + (5 + 4 * (self.raw[8] >> 3) + 7) // 8 + 4
        self.header = self.raw[:start]
        self.tags = list(tags(self.raw[start:]))
        self.defs = {struct.unpack_from('<H', b)[0]: (c,b) for c,b in self.tags if c in DEFINITIONS}
        self.symbols = {}
        for c,b in self.tags:
            if c not in (56,76): continue
            pos = 2
            for _ in range(struct.unpack_from('<H', b)[0]):
                sid = struct.unpack_from('<H', b, pos)[0]; pos += 2
                end = b.index(b'\0', pos)
                self.symbols[b[pos:end].decode('utf8')] = sid; pos = end + 1

    def save(self, path):
        body = self.header[8:] + b''.join(tag(c,b) for c,b in self.tags)
        Path(path).write_bytes(b'CWS' + self.header[3:4] + struct.pack('<I', len(body)+8) + zlib.compress(body,9))

class Bits:
    def __init__(self): self.bits = ''
    def put(self, value, n):
        self.bits += format(int(value) & ((1 << n)-1), f'0{n}b') if n else ''
    def bytes(self):
        s = self.bits + '0' * (-len(self.bits) % 8)
        return int(s,2).to_bytes(len(s)//8,'big') if s else b''

def signed_size(*values): return max(1, max(abs(int(x)).bit_length()+1 for x in values))

def rect(x0,x1,y0,y1):
    b=Bits(); n=signed_size(x0,x1,y0,y1); b.put(n,5)
    for v in (x0,x1,y0,y1): b.put(v,n)
    return b.bytes()

def matrix(tx=0,ty=0,scale=1):
    b=Bits(); s=round(scale*65536)
    b.put(scale!=1,1)
    if scale!=1:
        n=signed_size(s); b.put(n,5); b.put(s,n); b.put(s,n)
    b.put(0,1);n=signed_size(tx,ty);b.put(n,5);b.put(tx,n);b.put(ty,n)
    return b.bytes()

def bitmap_shape(sid,bid,width,height):
    w,h=width*20,height*20
    body=struct.pack('<H',sid)+rect(0,w,0,h)
    body+=b'\x01\x41'+struct.pack('<H',bid)+matrix(scale=20)+b'\x00'
    b=Bits();b.put(1,4);b.put(0,4)
    b.put(0,1);b.put(5,5);b.put(1,5);b.put(0,1);b.put(0,1);b.put(1,1)
    for delta,vertical in [(w,False),(h,True),(-w,False),(-h,True)]:
        n=max(2,signed_size(delta));b.put(1,1);b.put(1,1);b.put(n-2,4);b.put(0,1);b.put(vertical,1);b.put(delta,n)
    b.put(0,6)
    return body+b.bytes()

def placement(sid, depth=400, first=False, tx=-70*20,ty=-138*20):
    return bytes([6 if first else 7])+struct.pack('<HH',depth,sid)+matrix(tx,ty)
