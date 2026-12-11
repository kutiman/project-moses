#!/usr/bin/env python3
"""Look up a person on the roster, or raise a Citizen to Builder.

    LOGIN=name python3 community/tools/rank.py check     prints the rank, or "none"
    LOGIN=name python3 community/tools/rank.py promote   prints "promoted", "kept" or "none"
    LOGIN=name python3 community/tools/rank.py agreed    prints "yes" or "no": have they accepted
                                                         the current contributor agreement?

Run by the Ranks workflow. The account name comes from GitHub's own record of
who sent a pull request (the LOGIN environment variable), never from typed text.
A person is raised to Builder when a first piece of their work is accepted.
Nobody is ever lowered by this script.
"""
import json
import os
import re
import sys
from pathlib import Path

ROSTER = Path(__file__).resolve().parent.parent / "roster.json"
AGREEMENT = Path(__file__).resolve().parent.parent.parent / "CONTRIBUTOR-AGREEMENT.md"


def main():
    command = sys.argv[1] if len(sys.argv) > 1 else "check"
    login = os.environ.get("LOGIN", "")
    if not re.fullmatch(r"[A-Za-z0-9](?:[A-Za-z0-9-]{0,37}[A-Za-z0-9])?", login):
        print("no" if command == "agreed" else "none")
        return
    data = json.loads(ROSTER.read_text())
    person = next((p for p in data["people"] if p["github"].lower() == login.lower()), None)
    if command == "agreed":
        version = re.search(r"^Version (\d+\.\d+)", AGREEMENT.read_text(), re.M).group(1)
        print("yes" if person is not None and person.get("agreement") in (version, "founder") else "no")
    elif person is None:
        print("none")
    elif command == "promote":
        if person["rank"] == "Citizen":
            person["rank"] = "Builder"
            ROSTER.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n")
            print("promoted")
        else:
            print("kept")
    else:
        print(person["rank"])


if __name__ == "__main__":
    main()
