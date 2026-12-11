#!/usr/bin/env python3
"""Add a person to the roster as a Citizen.

Run by the Citizenship workflow when someone opens the joining form. It takes
the account name from GitHub's own record of who opened the form (the LOGIN
environment variable), never from anything the person typed.

Prints "added", "already" or "refused", and exits with 0.
"""
import datetime
import json
import os
import re
from pathlib import Path

ROSTER = Path(__file__).resolve().parent.parent / "roster.json"


def main():
    login = os.environ.get("LOGIN", "")
    # GitHub account names: letters, digits and single hyphens, up to 39 characters.
    if not re.fullmatch(r"[A-Za-z0-9](?:[A-Za-z0-9-]{0,37}[A-Za-z0-9])?", login) or login.endswith("[bot]"):
        print("refused")
        return
    data = json.loads(ROSTER.read_text())
    if any(p["github"].lower() == login.lower() for p in data["people"]):
        print("already")
        return
    data["people"].append({"github": login, "rank": "Citizen", "offices": [],
                           "since": datetime.date.today().isoformat()})
    ROSTER.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n")
    print("added")


if __name__ == "__main__":
    main()
