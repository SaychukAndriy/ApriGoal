#!/usr/bin/env python3
"""Merge localization strings into app_uk.arb / app_en.arb."""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
UK_PATH = ROOT / "lib/l10n/app_uk.arb"
EN_PATH = ROOT / "lib/l10n/app_en.arb"
DATA_DIR = ROOT / "tooling/l10n"


def add_placeholders(obj: dict, key: str, val: str) -> None:
    ph = re.findall(r"\{(\w+)\}", val)
    if not ph:
        return
    meta = {"placeholders": {p: {"type": "String"} for p in ph}}
    obj[f"@{key}"] = meta


def main() -> None:
    uk: dict = json.loads(UK_PATH.read_text(encoding="utf-8"))
    en_fallback: dict = json.loads(EN_PATH.read_text(encoding="utf-8"))
    pairs: list[dict] = []
    for path in sorted(DATA_DIR.glob("*.json")):
        pairs.extend(json.loads(path.read_text(encoding="utf-8")))
    # later files override earlier keys
    merged: dict[str, dict] = {}
    for p in pairs:
        merged[p["key"]] = p
    pairs = list(merged.values())
    en_map = {p["key"]: p["en"] for p in pairs}

    for p in pairs:
        uk[p["key"]] = p["uk"]

    for k, v in list(uk.items()):
        if k.startswith("@") or k == "@@locale":
            continue
        add_placeholders(uk, k, v)

    en_out: dict = {"@@locale": "en"}
    for k, v in uk.items():
        if k.startswith("@") or k == "@@locale":
            continue
        en_out[k] = en_map.get(k, en_fallback.get(k, v))
        add_placeholders(en_out, k, en_out[k])

    for k, v in uk.items():
        if k.startswith("@") and not k.startswith("@@"):
            en_out[k] = v

    UK_PATH.write_text(
        json.dumps(uk, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    EN_PATH.write_text(
        json.dumps(en_out, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    n = len([k for k in uk if not k.startswith("@") and k != "@@locale"])
    print(f"Wrote {n} keys")


if __name__ == "__main__":
    main()
