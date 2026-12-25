#!/usr/bin/env python3
"""Hash-gated Tetragon decoder and ILBM asset extraction for Megademo Intro."""
import argparse, hashlib, struct, json
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
ORIGINAL_SHA = "d1dff311c075c584859fb836af694639420e2e12f04ede0681c3070d455eb68c"
STAGE1_SHA = "1de33f7fa6126a1561d11bebbecd7c6216f2e36ecc156a30df8ebeed57efff76"
PAYLOAD_SHA = "acc423179e743c2adb150929e404f2074d26f8676ce9063741db437560b2aebd"
def sha(data):
    return hashlib.sha256(data).hexdigest()

def unpack_backwards(data, size):
    if not 0 < size <= 0x60000 or len(data) % 4:
        raise ValueError("invalid input or output size")
    cursor = len(data)
    pos = size
    result = bytearray(size)

    def word():
        nonlocal cursor
        cursor -= 4
        if cursor < 0:
            raise ValueError("truncated bitstream")
        return struct.unpack_from(">I", data, cursor)[0]

    buffer = word()

    def bit():
        nonlocal buffer
        carry = buffer & 1
        buffer >>= 1
        if not buffer:
            value = word()
            carry = value & 1
            buffer = (value >> 1) | 0x80000000
        return carry

    def bits(count):
        value = 0
        for _ in range(count):
            value = (value << 1) | bit()
        return value

    while pos:
        distance = None
        if not bit():
            if not bit():
                count = bits(3) + 1
            else:
                count, distance = 2, bits(8)
        else:
            kind = bits(2)
            if kind == 3:
                count = bits(7) + 9
            elif kind == 2:
                count, distance = bits(8) + 5, bits(12)
            else:
                count, distance = kind + 3, bits(9+kind)
        if count > pos:
            raise ValueError("output underflow")
        for _ in range(count):
            pos -= 1
            if distance is None:
                result[pos] = bits(8)
            elif not 0 < distance < size-pos:
                raise ValueError("invalid back-reference")
            else:
                result[pos] = result[pos+distance]
    if cursor:
        raise ValueError("unused input words")
    return bytes(result)

def unpack_rle(data, size):
    if not 0 <= size <= 0x60000:
        raise ValueError("invalid output size")
    pos = 0
    result = bytearray()
    while pos < len(data):
        value = data[pos]
        pos += 1
        count = 1
        if value == 0x89:
            if pos == len(data):
                raise ValueError("truncated RLE escape")
            n = data[pos]
            pos += 1
            if n:
                if pos == len(data):
                    raise ValueError("truncated RLE run")
                value = data[pos]
                pos += 1
                count = n + 3
        if len(result) + count > size:
            raise ValueError("RLE output overflow")
        result.extend(bytes([value])*count)
    if len(result) != size:
        raise ValueError("unexpected RLE output length")
    return bytes(result)


def decode(original):
    if sha(original) != ORIGINAL_SHA:
        raise ValueError("unsupported original SHA-256")
    end = 0x108+0xcfb0
    size = struct.unpack_from(">I",original,end-4)[0]
    if size != 69361:
        raise ValueError("unexpected Tetragon intermediate length")
    first = unpack_backwards(original[0x108:end-4],size)
    if sha(first)!=STAGE1_SHA:
        raise ValueError("unexpected first layer")
    payload = unpack_rle(first,0x3f100)
    if sha(payload)!=PAYLOAD_SHA:
        raise ValueError("unexpected second layer")
    return first,payload

def decode_ilbm(data):
    if data[:4]!=b"FORM" or data[8:12]!=b"ILBM":
        raise ValueError("invalid ILBM header")
    size=struct.unpack_from(">I",data,4)[0]+8
    if size!=len(data):
        raise ValueError("invalid FORM length")
    chunks={}
    pos=12
    while pos<len(data):
        kind,length=struct.unpack_from(">4sI",data,pos)
        pos+=8
        if pos+length>size:
            raise ValueError("truncated ILBM chunk")
        chunks[kind]=data[pos:pos+length]
        pos+=length+(length&1)
    head=chunks[b"BMHD"]
    if struct.unpack_from(">HH",head)!=(320,256) or head[8:11]!=bytes([3,2,1]):
        raise ValueError("unexpected ILBM layout")
    body=chunks[b"BODY"]
    planes=[bytearray() for _ in range(3)]
    p=0
    for _ in range(256):
        for plane in planes:
            line=bytearray()
            while len(line)<40:
                if p>=len(body):
                    raise ValueError("truncated ByteRun1")
                n=body[p];p+=1
                if n<128:
                    if p+n+1>len(body):
                        raise ValueError("truncated literal")
                    line.extend(body[p:p+n+1]);p+=n+1
                elif n>128:
                    if p>=len(body):
                        raise ValueError("truncated repeat")
                    line.extend(bytes([body[p]])*(257-n));p+=1
                if len(line)>40:
                    raise ValueError("row overflow")
            plane.extend(line)
    if p!=len(body):
        raise ValueError("unused body bytes")
    return b"".join(planes),chunks[b"CMAP"]

def assets_from(payload):
    def region(start,end):
        return payload[start-0x40000:end-0x40000]
    result={}
    for i,addr in enumerate((0x78000,0x7a400,0x7b900),1):
        size=struct.unpack_from(">I",region(addr,addr+8),4)[0]+8
        ilbm=region(addr,addr+size)
        planes,palette=decode_ilbm(ilbm)
        result[f"display/picture-{i}.ilbm"]=ilbm
        result[f"display/picture-{i}.planes"]=planes
    result.update({
        "display/orbit-x.bin":region(0x77c00,0x77d00),
        "display/orbit-y.bin":region(0x77d00,0x77e00),
        "music/score-sequence.bin":region(0x6e7ea,0x6eb88),
        "music/volume-envelopes.bin":region(0x6f23c,0x6f35c),
        "music/replay-samples.bin":region(0x6f35c,0x77a00),
    })
    return result

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--extract",action="store_true",help="write only missing assets; refuse mismatches")
    args=parser.parse_args()
    first,payload=decode((ROOT/"original/Defjam_RSI-MegademoIntro").read_bytes())
    directory=ROOT/"analysis/generated"
    directory.mkdir(parents=True,exist_ok=True)
    (directory/"stage1.raw").write_bytes(first)
    (directory/"payload.raw").write_bytes(payload)
    report={"original_sha256":ORIGINAL_SHA,"stage1_sha256":STAGE1_SHA,"payload_sha256":PAYLOAD_SHA,
        "load_address":"0x40000","payload_bytes":len(payload),"assets":{}}
    for path,data in assets_from(payload).items():
        target=ROOT/"assets"/path
        if target.exists() and target.read_bytes()!=data:
            raise ValueError("asset differs: "+path)
        if not target.exists():
            if not args.extract:
                raise ValueError("missing asset: "+path)
            target.parent.mkdir(parents=True,exist_ok=True)
            target.write_bytes(data)
        report["assets"][path]={"bytes":len(data),"sha256":sha(data)}
    (directory/"intro-report.json").write_text(json.dumps(report,indent=2)+"\n")
    print("Verified original, two Tetragon layers and all recovered assets.")
if __name__=="__main__":
    main()
