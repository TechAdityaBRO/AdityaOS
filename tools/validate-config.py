#!/usr/bin/env python3
"""Portable JSON and safety-invariant check for AdityaOS configuration."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FILES = ("adityaos.json", "security.json", "privacy.json", "gaming.json")
CONFIG = ROOT / "config"

def load(name):
    with (CONFIG / name).open(encoding="utf-8") as stream:
        return json.load(stream)

def main():
    for name in FILES:
        load(name)
    gaming = load("gaming.json")
    if gaming.get("preserveGameMode") is not True or gaming.get("preserveGraphicsDriverServices") is not True or gaming.get("allTweaksMustBeReversible") is not True:
        raise SystemExit("Gaming profile must preserve Game Mode, graphics driver services, and reversibility.")
    forbidden_gaming = ("disableVbs", "disableHvcI", "disableExploitProtection")
    if any(gaming.get(key) is True for key in forbidden_gaming):
        raise SystemExit("Gaming profile must not disable Windows security mitigations.")
    security = load("security.json")
    required_true = ("preserveSecureBootCompatibility", "preserveTpmRequirements")
    if not all(security.get(key) is True for key in required_true):
        raise SystemExit("Required Windows security compatibility setting is missing.")
    forbidden = ("disableSecurityMitigations", "removeDefender", "removeFirewall", "bypassActivation")
    if any(security.get(key) is True for key in forbidden):
        raise SystemExit("Unsafe security configuration detected.")
    print("AdityaOS configuration is valid.")

if __name__ == "__main__":
    main()
