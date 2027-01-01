#!/usr/bin/env python3
"""Static checks for FishingMaster.lua. No Roblox needed.

Catches the bug classes that already bit this script:
- duplicate UI Flag names (two controls overwriting one config key)
- config-guard type spec drifting from the actual UI controls
- version mismatch between line 2 comment and line 3 __FmVersion
- U.* / f.*() used but never defined
- CheckLog.lua reading the old Avenoric log path as its primary source

Run: python3 tools/check_script.py   (exit 1 on any failure)
"""
import collections
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
MAIN = ROOT / "FishingMaster.lua"
CHECKLOG = ROOT / "CheckLog.lua"

errors = []


def fail(msg):
    errors.append(msg)


src = MAIN.read_text(encoding="utf-8", errors="replace")
lines = src.splitlines()

# --- version sync (lines 2-3) ---
m2 = re.search(r"-- Version: (v\d+\.\d+\.\d+)", lines[1]) if len(lines) > 1 else None
m3 = re.search(r'__FmVersion = "(v\d+\.\d+\.\d+)"', lines[2]) if len(lines) > 2 else None
if not m2 or not m3:
    fail("version not found on lines 2-3")
elif m2.group(1) != m3.group(1):
    fail(f"version mismatch: line2={m2.group(1)} line3={m3.group(1)}")

# --- UI controls and their flags ---
controls = []  # (flag, kind, multi, name, lineno)
for i, line in enumerate(lines, 1):
    m = re.search(r':(Toggle|Dropdown|TextBox|Slider|Keybind)\(\{Name = "([^"]+)".*Flag = "(\w+)"', line)
    if m:
        controls.append((m.group(3), m.group(1), "Multi = true" in line, m.group(2), i))

by_flag = collections.defaultdict(list)
for flag, kind, multi, name, lineno in controls:
    by_flag[flag].append((kind, name, lineno))
for flag, uses in sorted(by_flag.items()):
    if len(uses) > 1:
        where = ", ".join(f"{name} ({kind}, line {lineno})" for kind, name, lineno in uses)
        fail(f"duplicate Flag '{flag}': {where}")

# --- config guard spec must match controls ---
def spec_list(kind):
    m = re.search(rf"\b{kind} = \{{([^}}]*)\}}", src)
    if not m:
        fail(f"config guard spec '{kind}' not found")
        return set()
    return set(re.findall(r'"(\w+)"', m.group(1)))


spec = {"table": spec_list("table"), "boolean": spec_list("boolean"), "string": spec_list("string")}
expected = {"table": set(), "boolean": set(), "string": set()}
for flag, kind, multi, name, lineno in controls:
    if kind == "Toggle":
        expected["boolean"].add(flag)
    elif kind == "Dropdown" and multi:
        expected["table"].add(flag)
    else:
        expected["string"].add(flag)
for kind in spec:
    if spec[kind] != expected[kind]:
        fail(
            f"config guard spec '{kind}' out of sync: "
            f"missing={sorted(expected[kind] - spec[kind])} extra={sorted(spec[kind] - expected[kind])}"
        )
overlap = (spec["table"] & spec["boolean"]) | (spec["table"] & spec["string"]) | (spec["boolean"] & spec["string"])
if overlap:
    fail(f"flags in more than one config spec list: {sorted(overlap)}")

# --- U.* and f.*() definitions ---
u_defined = set(re.findall(r"function\s+U\.(\w+)\s*\(", src)) | set(re.findall(r"\bU\.(\w+)\s*=[^=]", src))
u_used = set(re.findall(r"\bU\.(\w+)\b", src))
if u_used - u_defined:
    fail(f"U.* used but never defined: {sorted(u_used - u_defined)}")

f_defined = (
    set(re.findall(r"function\s+f\.(\w+)\s*\(", src))
    | set(re.findall(r"\bf\.(\w+)\s*=\s*function", src))
    | set(re.findall(r"(?m)^\s*f\.(\w+)\s*=[^=]", src))
)
f_called = set(re.findall(r"\bf\.(\w+)\s*\(", src))
if f_called - f_defined:
    fail(f"f.*() called but never defined: {sorted(f_called - f_defined)}")

# --- CheckLog report sections must stay in sync with the embedded copy ---
def report_headings(text):
    heads = set()
    for h in re.findall(r'add\("\\n## ([^"]+)"', text):
        heads.add(re.sub(r"\s*\(.*$", "", h).strip())
    return heads


# --- CheckLog primary path ---
if CHECKLOG.exists():
    cl = CHECKLOG.read_text(encoding="utf-8", errors="replace")
    embedded = report_headings(src)
    standalone = report_headings(cl)
    if embedded != standalone:
        fail(
            "CheckLog report sections out of sync with embedded copy: "
            f"only embedded={sorted(embedded - standalone)} only standalone={sorted(standalone - embedded)}"
        )
    if "Ukoric/Configs/FishingMaster" not in cl:
        fail("CheckLog.lua does not read Ukoric/Configs/FishingMaster")
    first_ukoric = cl.find("Ukoric/Configs/FishingMaster")
    first_avenoric = cl.find("Avenoric/Configs/FishingMaster")
    if first_avenoric != -1 and first_avenoric < first_ukoric:
        fail("CheckLog.lua reads Avenoric before Ukoric (old path must be fallback only)")

if errors:
    print("FAIL")
    for e in errors:
        print(" -", e)
    sys.exit(1)
print(f"OK: {len(controls)} UI flags, no duplicates, config spec in sync, version {m2.group(1)}")
