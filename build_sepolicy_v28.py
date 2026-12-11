#!/usr/bin/env python3
import hashlib
import os
import re
import struct
import subprocess
import sys

XPERM_RE = re.compile(r"(?ms)^\s*(?:allow|dontaudit|auditallow|neverallow)xperm\b[^;]*;")

def main():
    if len(sys.argv) != 5:
        print(f"Usage: {sys.argv[0]} <checkpolicy_bin> <in_policy.conf> <out_clean.conf> <out_sepolicy_v28>", file=sys.stderr)
        sys.exit(2)

    checkpolicy_bin, in_conf, out_conf, out_bin = sys.argv[1:5]
    raw = open(in_conf, "r", encoding="utf-8", errors="replace").read()
    matches = XPERM_RE.findall(raw)
    cleaned = XPERM_RE.sub("", raw)

    os.makedirs(os.path.dirname(os.path.abspath(out_conf)), exist_ok=True)
    os.makedirs(os.path.dirname(os.path.abspath(out_bin)), exist_ok=True)
    with open(out_conf, "w", encoding="utf-8") as f:
        f.write(cleaned)

    cmd = [checkpolicy_bin, "-M", "-c", "28", "-o", out_bin, out_conf]
    subprocess.run(cmd, check=True)

    blob = open(out_bin, "rb").read()
    magic = struct.unpack("<I", blob[:4])[0]
    if magic != 0xF97CFF8C:
        raise RuntimeError(f"Invalid SELinux magic: {magic:#x}")
    str_len = struct.unpack("<I", blob[4:8])[0]
    vers_off = 8 + str_len
    vers = struct.unpack("<I", blob[vers_off:vers_off + 4])[0]
    if vers != 28:
        raise RuntimeError(f"Expected policyvers=28, got {vers}")

    sha = hashlib.sha256(blob).hexdigest()
    print(f"[SEPOLICY_V28] Stripped {len(matches)} xperm rules -> {out_bin} ({len(blob)} B, policyvers={vers}, sha256={sha[:16]}...)")

if __name__ == "__main__":
    main()
