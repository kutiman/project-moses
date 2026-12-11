#!/usr/bin/env python3
"""Add a person to the roster as a Citizen.

Run by the Citizenship workflow when someone opens the joining form. It takes
the account name from GitHub's own record of who opened the form (the LOGIN
environment variable), never from anything the person typed.

The one thing it reads from the form (the BODY environment variable) is
whether the box accepting the contributor agreement is ticked, and for which
version. The form's text is only searched for that line. It is never run and
never written to a file.

Prints one word and exits with 0:
    added      the person is now on the roster
    already    they were on the roster, with the current agreement
    signed     they were on the roster and have now accepted the current agreement
    unsigned   the agreement box was not ticked, or names another version
    refused    the account name is not one this tool will add
"""
import datetime
import json
import os
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROSTER = HERE.parent / "roster.json"
AGREEMENT = HERE.parent.parent / "CONTRIBUTOR-AGREEMENT.md"


def agreement_version():
    return re.search(r"^Version (\d+\.\d+)", AGREEMENT.read_text(), re.M).group(1)


def main():
    login = os.environ.get("LOGIN", "")
    # GitHub account names: letters, digits and single hyphens, up to 39 characters.
    if not re.fullmatch(r"[A-Za-z0-9](?:[A-Za-z0-9-]{0,37}[A-Za-z0-9])?", login) or login.endswith("[bot]"):
        print("refused")
        return
    version = agreement_version()
    ticked = re.search(r"^- \[[xX]\] I accept the contributor agreement, version (\d+\.\d+)\b", os.environ.get("BODY", ""), re.M)
    accepted = bool(ticked) and ticked.group(1) == version
    data = json.loads(ROSTER.read_text())
    person = next((p for p in data["people"] if p["github"].lower() == login.lower()), None)
    today = datetime.date.today().isoformat()
    if person is not None:
        if person.get("agreement") in (version, "founder"):
            print("already")
        elif accepted:
            person["agreement"], person["agreed_on"] = version, today
            ROSTER.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n")
            print("signed")
        else:
            print("unsigned")
        return
    if not accepted:
        print("unsigned")
        return
    data["people"].append({"github": login, "rank": "Citizen", "offices": [], "since": today,
                           "agreement": version, "agreed_on": today})
    ROSTER.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n")
    print("added")


if __name__ == "__main__":
    main()
