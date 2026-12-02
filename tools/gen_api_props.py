#!/usr/bin/env python3
"""Generate tests/api_dump_props.lua from Roblox's official API dump.

The generated table lets tests/mock_roblox.lua reject assignments to members
that do not exist, or that a script cannot write, exactly like the real engine.

Usage: python3 tests/gen_api_props.py /path/to/apidump.json > tests/api_dump_props.lua
"""
import json, sys

SEP = ","  # no Roblox member name contains a comma


def main(path):
    api = json.load(open(path))
    classes = {c["Name"]: c for c in api["Classes"]}

    sup, writable, readonly, methods = {}, {}, {}, {}
    for name, c in classes.items():
        sup[name] = c.get("Superclass")
        w, r, fns = [], [], []
        for m in c["Members"]:
            if m["MemberType"] == "Function":
                fns.append(m["Name"])
                continue
            if m["MemberType"] != "Property":
                continue
            tags = m.get("Tags") or []
            sec = m.get("Security") or {}
            write = sec.get("Write") if isinstance(sec, dict) else sec
            if "ReadOnly" in tags or "NotScriptable" in tags or write not in (None, "None"):
                r.append(m["Name"])
            else:
                w.append(m["Name"])
        if w:
            writable[name] = w
        if r:
            readonly[name] = r
        if fns:
            methods[name] = fns

    out = [
        "-- AUTO-GENERATED from Roblox's official API dump. Do not edit by hand.",
        "-- Regenerate: python3 tests/gen_api_props.py /path/to/apidump.json > tests/api_dump_props.lua",
        "--",
        "-- super[Class]    = parent class; walk this chain to resolve inherited members",
        "-- writable[Class] = properties that class declares as assignable",
        "-- readonly[Class] = properties that class declares read-only / not scriptable",
        "-- methods[Class]  = member functions that class declares",
        "-- Entries are comma separated; no member name in the dump contains a comma.",
        "return {",
        "super = {",
    ]
    for k in sorted(sup):
        out.append("\t[%s] = %s," % (json.dumps(k), json.dumps(sup[k])))
    out.append("},")
    for key, table in (("writable", writable), ("readonly", readonly), ("methods", methods)):
        out.append("%s = {" % key)
        for k in sorted(table):
            out.append("\t[%s] = %s," % (json.dumps(k), json.dumps(SEP.join(table[k]))))
        out.append("},")
    out.append("}")
    sys.stdout.write("\n".join(out) + "\n")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "apidump.json")
