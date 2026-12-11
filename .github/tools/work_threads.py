"""Open a thread on GitHub for each piece of work on the Hub that has none yet (decision record 18),
and keep the opening words of each thread in step with the Hub (decision record 20).

A thread is an issue labelled 'work', opened by the publishing workflow, that names its piece in
a line the Hub looks for. People vote on the piece with the thumbs on it and talk in its comments,
on GitHub or from the piece's page on the Hub.

    python3 .github/tools/work_threads.py site/work/index.json site/concept-art/index.json

It reads the pieces from the Work room's data and the pictures from the concept art room's data
(decision record 23), which the build has just written, and asks GitHub
which threads already exist. If GitHub cannot be read, it opens nothing, so that no piece gets two.
Concept art that was proposed keeps its proposal as its thread, and gets no other.
A thread the workflow opened whose opening words differ from what they would be now (what the piece
is, the question a vote answers, whether it is still the work to judge) has them rewritten. Only the
workflow's own opening post is touched, never a comment.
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
    """The pieces that already have a thread opened by the workflow: their thread's number and opening words."""
    have, page = {}, 1
    while True:
        items = call("GET", "/issues?labels=work&state=all&per_page=100&page=%d" % page)
        for x in items:
            m = MARK.search(x.get("body") or "")
            if m and (x.get("user") or {}).get("login") == OPENER and "pull_request" not in x:
                have.setdefault(m.group(1), (x["number"], x.get("body") or ""))
        if len(items) < 100:
            return have
        page += 1


def opening(x, site):
    """A thread's opening words, for someone who has never seen the project."""
    url = site + x["page"]
    if x["kind"] == "Concept art":
        what = ("**Concept art: the look we are going for, not a map.** A picture of how the game should look and feel, "
                "its light, colour, mood and style. It does not fix where things stand in the world.")
    else:
        what = ("**A step in building the game, not concept art.** The pictures are screenshots from the game, "
                "and on the Hub they are set beside the painting the game is built towards.")
    q = x.get("question") or {"ask": "Should this work stay as it is?", "for": "Yes.", "against": "No: redo it or take it out."}
    status = x.get("status") or ""
    if status:
        status = "\n\n**No longer the work to judge** (%s). You can still vote, but the newer work is the one to look at." % (status[0].lower() + status[1:])
    return ("**%s**\n\n%s\n\n%s\n\nSee it on the Hub, with its pictures labelled and where it sits among the other steps: %s%s\n\n"
            "**The question: %s**\n\n- 👍 **For**: %s\n- 👎 **Against**: %s\n\n"
            "A vote does not change anything by itself. The votes and comments are shown on the piece's page on the Hub; "
            "the creative director reads them, decides, and answers here.\n\n"
            "This thread was opened by the Hub's publishing workflow ([decision record 18](%s/decisions/0018-a-voice-on-the-work/)), "
            "which keeps these opening words in step with the Hub.\n\n"
            "<!-- hub-work: %s -->\n") % (x["title"], what, x["summary"], url, status, q["ask"], q["for"], q["against"], site, x["slug"])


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
    data = {"pieces": []}
    for path in sys.argv[1:]:
        if os.path.exists(path):
            d = json.load(open(path))
            data["pieces"] += [x for x in d.get("pieces", []) + d.get("pictures", []) if not x.get("own_thread")]
    site = json.load(open(os.path.join(os.path.dirname(os.path.dirname(sys.argv[1])), "site.json")))["address"].rstrip("/")
    try:
        have = existing()
    except Exception as e:
        print("could not read the threads from GitHub, so none were opened: %s" % e)
        return say(0)
    for label in ({"name": "work", "color": "ff8f33", "description": "A piece of work on the Hub: vote on it with the thumbs, and comment"},
                  {"name": "concept-art-proposal", "color": "f6c87a", "description": "Concept art proposed for the gallery on the Hub (decision record 23)"},
                  {"name": "declined", "color": "6e6259", "description": "Turned down, with the reason given"}):
        try:
            call("POST", "/labels", label)
        except urllib.error.HTTPError as e:
            if e.code != 422:  # 422: the label is there already
                raise
    opened = 0
    for x in data.get("pieces", []):
        if not re.fullmatch(r"[a-z0-9-]+", x["slug"]):
            continue
        body = opening(x, site)
        if x["slug"] in have:
            number, now = have[x["slug"]]
            if now.replace("\r\n", "\n").strip() != body.strip():
                try:
                    call("PATCH", "/issues/%d" % number, {"body": body})
                    print("brought the opening words of #%d in step" % number)
                except urllib.error.HTTPError as e:
                    print("could not rewrite the opening words of #%d: %s" % (number, e))
            continue
        call("POST", "/issues", {"title": "Work: " + x["title"], "body": body, "labels": ["work"]})
        opened += 1
        print("opened the thread for %s" % x["slug"])
    say(opened)


if __name__ == "__main__":
    main()
