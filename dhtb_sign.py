#!/usr/bin/env python3
import sys
import struct
import hashlib

SAMSUNG_SIG_SIZE = 660

def main():
    if len(sys.argv) != 5:
        print(f"Usage: {sys.argv[0]} <raw_boot.img> <dhtb_header_512.bin> <out_dhtb.img> <max_size>", file=sys.stderr)
        sys.exit(2)

    raw_path, tmpl_path, out_path, max_size_str = sys.argv[1:5]
    max_size = int(max_size_str, 0)

    raw = open(raw_path, "rb").read()
    assert raw[:8] == b"ANDROID!", f"Input is not ANDROID! boot image: {raw[:8]!r}"

    body = raw + b"SEANDROIDENFORCE\xff\xff\xff\xff"

    dhtb = bytearray(open(tmpl_path, "rb").read())
    assert len(dhtb) == 0x200 and dhtb[:4] == b"DHTB", "Invalid 512-byte DHTB template"

    sha = hashlib.sha256(body).digest()
    dhtb[0x08:0x28] = sha
    dhtb[0x30:0x34] = struct.pack("<I", len(body))

    # Trailing 660 zero bytes ensure U-Boot pit_check_signature never reads stale partition tail bytes
    final_img = bytes(dhtb) + body + (b"\x00" * SAMSUNG_SIG_SIZE)
    assert len(final_img) == 0x200 + len(body) + SAMSUNG_SIG_SIZE
    if len(final_img) > max_size:
        raise RuntimeError(f"DHTB image {len(final_img)} bytes exceeds partition limit {max_size} bytes!")

    open(out_path, "wb").write(final_img)
    print(f"[DHTB] Signed {out_path}: total={len(final_img)} B ({len(final_img)/1048576:.2f} MiB), body={len(body)} B (+{SAMSUNG_SIG_SIZE}B zero sig slot), sha256={sha.hex()[:16]}...")

if __name__ == "__main__":
    main()
