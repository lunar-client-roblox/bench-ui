#!/usr/bin/env python3
"""Wrap bench_ui.lua as a Luau module that returns its source as a string.

The Luau CLI has no io/loadfile/readfile, and modules loaded with require()
do not share the caller's globals. Returning the source as a long-bracket
string is the only reliable way to hand the pristine bytes to a harness, so
the script can still be compiled and run with setfenv in a sandbox.

The delimiter is grown until it cannot occur in the source, so no content can
terminate the string early.

Usage: python3 tools/make_luau_fixture.py bench_ui.lua tests/_bench_src.lua
"""
import sys


def main(src_path, out_path):
    src = open(src_path, "rb").read()
    if b"\r" in src:
        raise SystemExit("source contains CR; normalise to LF first")
    # Long brackets in Lua: [==[ ... ]==]; pick a level not present in the text.
    level = 0
    while True:
        close = b"]" + b"=" * level + b"]"
        opening = b"[" + b"=" * level + b"["
        if close not in src and opening not in src:
            break
        level += 1
    text = b"return " + opening + b"\n" + src + b"\n" + close + b"\n"
    open(out_path, "wb").write(text)
    print("wrote %s (%d bytes, bracket level %d)" % (out_path, len(text), level))


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "bench_ui.lua",
         sys.argv[2] if len(sys.argv) > 2 else "tests/_bench_src.lua")
