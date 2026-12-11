"""Open a thread on GitHub for each piece of work on the Hub that has none yet (decision record 18).

A thread is an issue labelled 'work', opened by the publishing workflow, that names its piece in
a line the Hub looks for. People vote on the piece with the thumbs on it and talk in its comments,
on GitHub or from the piece's page on the Hub.

    python3 .github/tools/work_threads.py site/work/index.json

It reads the pieces from the Work room's data, which the build has just written, and asks GitHub
which threads already exist. If GitHub cannot be read, it opens nothing, so that no piece gets two.
It writes 'opened=<n>' to GITHUB_OUTPUT, so the workflow knows to build the Hub again.

Needs GITHUB_TOKEN with leave to write issues, and GITHUB_REPOSITORY.
"""
import json
import os
import re
import sys
import urllib.error
import urllib.request

API = "https://api.github.com/repos/" + os.environ.get("GITHUB_REPOSITORY", "")
TOKEN = os.environ.get("GITHUB_TOKEN", "")
OPENER = "github-actions[bot]"
MARK = re.compile(r"<!-- hub-work: ([a-z0-9-]+) -->")


def call(method, path, body=None):
    req = urllib.request.Request(API + path, method=method, data=json.dumps(body).encode() if body is not None else None,
                                 headers={"Accept": "application/vnd.github+json", "Authorization": "Bearer " + TOKEN,
                                          "User-Agent": "hub-work-threads", "Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=20) as r:
        return json.loads(r.read().decode() or "null")


def existing():
    """The pieces that already have a thread opened by the workflow."""
    have, page = set(), 1
    while True:
        items = call("GET", "/issues?labels=work&state=all&per_page=100&page=%d" % page)
        for x in items:
            m = MARK.search(x.get("body") or "")
            if m and (x.get("user") or {}).get("login") == OPENER:
                have.add(m.group(1))
        if len(items) < 100:
            return have
        page += 1


def say(opened):
    out = os.environ.get("GITHUB_OUTPUT")
    if out:
        with open(out, "a") as f:
            f.write("opened=%d\n" % opened)
    print("opened %d thread%s" % (opened, "" if opened == 1 else "s"))


def main():
    if not TOKEN or not os.environ.get("GITHUB_REPOSITORY"):
        print("no token or repository: no threads opened")
        return say(0)
    data = json.load(open(sys.argv[1]))
    site = json.load(open(os.path.join(os.path.dirname(os.path.dirname(sys.argv[1])), "site.json")))["address"].rstrip("/")
    try:
        have = existing()
    except Exception as e:
        print("could not read the threads from GitHub, so none were opened: %s" % e)
        return say(0)
    try:
        call("POST", "/labels", {"name": "work", "color": "ff8f33", "description": "A piece of work on the Hub: vote on it with the thumbs, and comment"})
    except urllib.error.HTTPError as e:
        if e.code != 422:  # 422: the label is there already
            raise
    opened = 0
    for x in data.get("pieces", []):
        if x["slug"] in have or not re.fullmatch(r"[a-z0-9-]+", x["slug"]):
            continue
        url = site + x["page"]
        body = ("**%s**\n\n%s\n\n%s\n\nSee it, vote and comment on the Hub: %s\n\n"
                "A thumbs-up on this thread is a vote **for** the work as it is, a thumbs-down a vote **against** it, "
                "meaning it should be redone or taken out. Say why in a comment. The votes and comments are shown on "
                "the piece's page on the Hub. The creative director reads them, decides, and answers here.\n\n"
                "This thread was opened by the Hub's publishing workflow ([decision record 18](%s/decisions/0018-a-voice-on-the-work/)).\n\n"
                "<!-- hub-work: %s -->\n") % (x["title"], x["kind"], x["summary"], url, site, x["slug"])
        call("POST", "/issues", {"title": "Work: " + x["title"], "body": body, "labels": ["work"]})
        opened += 1
        print("opened the thread for %s" % x["slug"])
    say(opened)


if __name__ == "__main__":
    main()
