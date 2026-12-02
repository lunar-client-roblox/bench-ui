#!/usr/bin/env python3
"""Generate the API tables used by tests/mock_roblox.lua.

One generator, one file, because the mock needs all of it together:

  super[Class]     = parent class, so inherited members resolve correctly
  writable[Class]  = properties the class declares as assignable
  readonly[Class]  = properties that are read-only / NotScriptable
  methods[Class]   = member functions
  types[Class]     = property -> value type, to reject wrong-typed writes

Roblox raises hard errors for all three failure modes:
  "X is not a valid member of Y"
  "Unable to assign property X. Y expected, got Z"
  "Unable to assign property X" (read-only)

Usage:
  python3 tools/gen_api_props.py /path/to/apidump.json > tests/api_dump_props.lua
  python3 tools/gen_api_props.py enums /path/to/apidump.json > tests/api_dump_enums.lua

Get the dump from https://setup.rbxcdn.com/versionQTStudio + /API-Dump.json,
or from a mirror such as https://raw.githubusercontent.com/MaximumADHD/Roblox-Client-Tracker/roblox/API-Dump.json
"""
import json
import sys

SEP = ","  # no Roblox member name contains a comma


def lua_string(raw):
    # json.dumps gives a valid Lua short string for everything except that it
    # may emit \uXXXX escapes, which Lua does not understand. Member names are
    # plain ASCII, so reject anything else loudly instead of emitting bad Lua.
    out = json.dumps(raw)
    if "\\u" in out:
        raise SystemExit("unexpected non-ASCII name: %r" % raw)
    return out


def value_type(member):
    v = member.get("ValueType") or {}
    cat, val = v.get("Category"), v.get("Name")
    if cat == "DataType":
        return val
    if cat == "Enum":
        return "Enum"
    if cat == "Class":
        return "Instance"
    if cat == "Primitive":
        if val == "bool":
            return "bool"
        if val == "string":
            return "string"
        if val in ("float", "int", "int64", "double"):
            return "number"
    return None


def main_enums(path):
    api = json.load(open(path))
    out = [
        "-- AUTO-GENERATED from Roblox's official API dump. Do not edit by hand.",
        "-- enum item names, so the mock can reject Enum.X.Y when Y does not exist.",
        "-- Roblox raises \"Y is not a valid member of Enum.X\" at runtime.",
        "return {",
    ]
    for e in sorted(api["Enums"], key=lambda x: x["Name"]):
        items = [i["Name"] for i in e["Items"]]
        if not items:
            continue
        out.append("\t[%s] = %s," % (lua_string(e["Name"]), lua_string(SEP.join(items))))
    out.append("}")
    sys.stdout.write("\n".join(out) + "\n")


def main(path):
    api = json.load(open(path))
    classes = {c["Name"]: c for c in api["Classes"]}

    sup, writable, readonly, methods, types = {}, {}, {}, {}, {}
    for name, c in classes.items():
        sup[name] = c.get("Superclass")
        w, r, fns, ty = [], [], [], {}
        for m in c["Members"]:
            kind = m["MemberType"]
            if kind == "Function":
                fns.append(m["Name"])
                continue
            if kind != "Property":
                continue
            tags = m.get("Tags") or []
            sec = m.get("Security") or {}
            write = sec.get("Write") if isinstance(sec, dict) else sec
            if "ReadOnly" in tags or "NotScriptable" in tags or write not in (None, "None"):
                r.append(m["Name"])
            else:
                w.append(m["Name"])
            t = value_type(m)
            if t:
                ty[m["Name"]] = t
        if w:
            writable[name] = w
        if r:
            readonly[name] = r
        if fns:
            methods[name] = fns
        if ty:
            types[name] = ty

    out = [
        "-- AUTO-GENERATED from Roblox's official API dump. Do not edit by hand.",
        "-- Regenerate: python3 tools/gen_api_props.py apidump.json > tests/api_dump_props.lua",
        "--",
        "-- super[Class]    = parent class; walk this chain to resolve inherited members",
        "-- writable[Class] = properties that class declares as assignable",
        "-- readonly[Class] = properties that class declares read-only / not scriptable",
        "-- methods[Class]  = member functions that class declares",
        "-- types[Class]    = property name -> expected value type",
        "-- Entries are comma separated; no member name in the dump contains a comma.",
        "return {",
        "super = {",
    ]
    for k in sorted(sup):
        out.append("\t[%s] = %s," % (lua_string(k), lua_string(sup[k])))
    out.append("},")
    for key, table in (("writable", writable), ("readonly", readonly), ("methods", methods)):
        out.append("%s = {" % key)
        for k in sorted(table):
            out.append("\t[%s] = %s," % (lua_string(k), lua_string(SEP.join(table[k]))))
        out.append("},")
    out.append("types = {")
    for k in sorted(types):
        out.append("\t[%s] = {" % lua_string(k))
        for prop in sorted(types[k]):
            out.append("\t\t[%s] = %s," % (lua_string(prop), lua_string(types[k][prop])))
        out.append("\t},")
    out.append("},")
    out.append("}")
    sys.stdout.write("\n".join(out) + "\n")


if __name__ == "__main__":
    args = sys.argv[1:]
    if args and args[0] == "enums":
        main_enums(args[1] if len(args) > 1 else "apidump.json")
    else:
        main(args[0] if args else "apidump.json")
