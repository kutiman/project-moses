"""Answer a proposal of concept art (decision record 23).

A proposal is an issue labelled 'concept-art-proposal', made with the form
.github/ISSUE_TEMPLATE/concept-art.yml. Whoever may accept concept art (the Pharaoh, and whoever
holds the office of Art Director, read from community/) answers it with a comment:

    /accept              the picture joins the gallery
    /decline <reason>    the proposal is closed, with the reason

On /accept this saves the picture into art/concept/ as a JPEG no wider than 2,600 pixels and under
2 MB, adds its row to art/concept/README.md under what the form says it is, and pushes that to the
main branch with the proposer as the commit's author, so the credit is theirs. The proposal stays
open as the picture's thread, labelled 'accepted' and 'work', where people go on voting and talking.

    python3 .github/tools/concept_art.py

It is run by .github/workflows/concept-art.yml, from the main branch. It reads the event GitHub
gives the workflow. Nothing from the issue is run: the picture is fetched only from GitHub's own
address for pictures dropped into a form, opened as a picture and saved again, and the words that
go into the README are cut short and stripped of anything that would break its table.

Needs GITHUB_TOKEN (contents, issues and actions: write), GITHUB_REPOSITORY and GITHUB_EVENT_PATH.
"""
import datetime
import io
import json
import os
import re
import subprocess
import sys
import urllib.error
import urllib.request
import warnings
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
REPO = os.environ.get("GITHUB_REPOSITORY", "")
API = "https://api.github.com/repos/" + REPO
TOKEN = os.environ.get("GITHUB_TOKEN", "")
SITE = "https://kutiman.github.io/project-moses/"
NOTES = ROOT / "art" / "concept" / "README.md"
KINDS = {  # the form's answer to "What is it?", and the README's section for it (as in site-src/build.py)
    "A vista or a place": "Vistas and places",
    "A figure or a creature": "Figures and creatures",
    "A building": "Buildings",
    "A thing": "Things",
    "Something else": "Other",
}
ATTACHMENT = re.compile(r"https://(?:github\.com/user-attachments/assets/[0-9a-fA-F-]{36}|user-images\.githubusercontent\.com/\d+/[0-9a-zA-Z-]+\.(?:png|jpe?g|webp))")
MAX_BYTES = 25 * 1024 * 1024
MIN_WIDTH, MAX_SIDE, MAX_FILE = 1600, 2600, int(1.9 * 1024 * 1024)


def call(method, path, body=None):
    req = urllib.request.Request(API + path, method=method, data=json.dumps(body).encode() if body is not None else None,
                                 headers={"Accept": "application/vnd.github+json", "Authorization": "Bearer " + TOKEN,
                                          "User-Agent": "hub-concept-art", "Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=30) as r:
        return json.loads(r.read().decode() or "null")


def say(number, text):
    call("POST", "/issues/%d/comments" % number, {"body": text})


def deciders():
    """The Pharaoh, and whoever holds the office of Art Director."""
    ranks = json.loads((ROOT / "community" / "ranks.json").read_text())
    people = json.loads((ROOT / "community" / "roster.json").read_text())["people"]
    office = next((o for o in ranks.get("offices", []) if o["name"] == "Art Director"), {})
    out = {x["github"].lower() for x in people if x["rank"] == "Pharaoh" or "Art Director" in (x.get("offices") or [])}
    out |= {(h if isinstance(h, str) else (h.get("github") or "")).lower() for h in office.get("holders", [])}
    return out - {""}


def citizens():
    return {x["github"].lower() for x in json.loads((ROOT / "community" / "roster.json").read_text())["people"]}


def sections(body):
    """The text a GitHub form writes ('### Label' and the answer below it), as a dict."""
    out = {}
    for m in re.finditer(r"(?ms)^### (.+?)\s*\n(.*?)(?=^### |\Z)", body or ""):
        v = m.group(2).strip()
        out[m.group(1).strip()] = "" if v == "_No response_" else v
    return out


def cell(text, limit):
    """Words made safe for a cell of the README's table: one line, no bars, no code marks, cut short."""
    t = re.sub(r"\s+", " ", re.sub(r"[|`<>]", " ", text or "")).strip()
    t = re.sub(r"!?\[([^\]]*)\]\([^)]*\)", r"\1", t)  # no pictures or links of the proposer's own
    return t if len(t) <= limit else t[:limit - 1].rstrip() + "…"


def fetch(url):
    req = urllib.request.Request(url, headers={"User-Agent": "hub-concept-art", "Accept": "image/*"})
    with urllib.request.urlopen(req, timeout=60) as r:
        data = r.read(MAX_BYTES + 1)
    if len(data) > MAX_BYTES:
        raise ValueError("the picture is over 25 MB")
    return data


def picture(data):
    """The picture opened, turned upright, made plain colour, no wider or taller than MAX_SIDE, as a JPEG under MAX_FILE."""
    from PIL import Image, ImageOps
    Image.MAX_IMAGE_PIXELS = 80_000_000
    with warnings.catch_warnings():
        warnings.simplefilter("error", Image.DecompressionBombWarning)
        Image.open(io.BytesIO(data)).verify()
        im = Image.open(io.BytesIO(data))
        if im.format not in ("JPEG", "PNG", "WEBP"):
            raise ValueError("it is not a JPEG or a PNG")
        im = ImageOps.exif_transpose(im)
    if im.width < MIN_WIDTH:
        raise ValueError("it is %d pixels wide, and the least is %d" % (im.width, MIN_WIDTH))
    if im.mode in ("RGBA", "LA", "P"):
        im = im.convert("RGBA")
        ground = Image.new("RGB", im.size, (8, 6, 12))
        ground.paste(im, mask=im.split()[-1])
        im = ground
    im = im.convert("RGB")
    im.thumbnail((MAX_SIDE, MAX_SIDE), Image.LANCZOS)
    quality = 90
    while True:
        out = io.BytesIO()
        im.save(out, "JPEG", quality=quality, optimize=True, progressive=True)
        if out.tell() <= MAX_FILE or quality <= 60:
            return out.getvalue(), im.size
        quality -= 6


def add_row(section, row):
    text = NOTES.read_text()
    m = re.search(r"(?ms)^## %s\n.*?(?=^## |\Z)" % re.escape(section), text)
    if not m:
        text = text.rstrip("\n") + "\n\n## %s\n\n| Picture | File | Made by | With | State |\n|---|---|---|---|---|\n" % section
        m = re.search(r"(?ms)^## %s\n.*?(?=^## |\Z)" % re.escape(section), text)
    block = m.group(0)
    lines = block.rstrip("\n").split("\n")
    last = max(i for i, l in enumerate(lines) if l.startswith("|"))
    lines.insert(last + 1, row)
    new = "\n".join(lines) + "\n" + ("\n" if block.endswith("\n\n") else "")
    NOTES.write_text(text[:m.start()] + new + text[m.end():])


def git(*args):
    subprocess.run(["git", "-C", str(ROOT), *args], check=True)


def accept(issue, decider):
    n, login = issue["number"], issue["user"]["login"]
    if login.lower() not in citizens():
        say(n, "Not accepted yet: %s has not joined the project, and work is taken only from citizens, who have accepted "
               "the contributor agreement. Once they [join](%scommunity/#join), answer `/accept` again." % (login, SITE))
        return False
    form = sections(issue.get("body"))
    m = ATTACHMENT.search(form.get("The picture", ""))
    if not m:
        say(n, "Not accepted: no picture was found under **The picture**. Drag the picture into that box by editing the "
               "proposal, then answer `/accept` again.")
        return False
    try:
        jpeg, (w, h) = picture(fetch(m.group(0)))
    except (ValueError, urllib.error.URLError) as e:
        say(n, "Not accepted: the picture could not be taken, because %s. The proposal stays open." % str(e)[:200])
        return False
    except Exception:
        say(n, "Not accepted: the file under **The picture** could not be opened as a picture. The proposal stays open.")
        return False
    title = cell(re.sub(r"^\s*(?:Proposed )?concept art:\s*", "", issue["title"], flags=re.I), 90) or "Untitled"
    slug = (re.sub(r"[^a-z0-9]+", "-", title.lower()).strip("-")[:50].strip("-") or "picture") + "-%d" % n
    path = NOTES.parent / (slug + ".jpg")
    path.write_bytes(jpeg)
    take = cell(form.get("What should the game take from it?", ""), 240).rstrip(".")
    today = datetime.date.today().isoformat()
    state = "%sProposed in [#%d](https://github.com/%s/issues/%d), and accepted by %s on %s" % (
        (take + ". ") if take else "", n, REPO, n, decider, today)
    row = "| %s | `%s` | %s | %s | %s |" % (title, path.name, login, cell(form.get("How it was made", ""), 120) or "Not said", state)
    add_row(KINDS.get(form.get("What is it?", ""), "Other"), row)

    git("config", "user.name", "github-actions[bot]")
    git("config", "user.email", "41898282+github-actions[bot]@users.noreply.github.com")
    git("add", str(path), str(NOTES))
    author = "%s <%d+%s@users.noreply.github.com>" % (login, issue["user"]["id"], login)
    git("commit", "--author", author, "-m", "Concept art: %s (#%d)\n\nProposed by %s and accepted by %s." % (title, n, login, decider))
    for attempt in range(4):
        try:
            git("push", "origin", "HEAD:main")
            break
        except subprocess.CalledProcessError:
            if attempt == 3:
                raise
            git("pull", "--rebase", "origin", "main")

    call("POST", "/issues/%d/labels" % n, {"labels": ["accepted", "work"]})
    say(n, "**Accepted** by %s. The picture is in the concept art gallery, credited to %s: %sconcept-art/%s/ "
           "(it shows within a few minutes). It is kept as `art/concept/%s`, %d by %d pixels.\n\n"
           "This proposal stays open as the picture's thread: the thumbs on it are its votes, and the talk goes on here."
           % (decider, login, SITE, slug, path.name, w, h))
    return True


def decline(issue, decider, reason):
    n = issue["number"]
    say(n, "**Turned down** by %s.%s\n\nThank you for proposing it. A new take is always welcome." % (
        decider, (" " + reason) if reason else " No reason was given."))
    call("POST", "/issues/%d/labels" % n, {"labels": ["declined"]})
    call("PATCH", "/issues/%d" % n, {"state": "closed", "state_reason": "not_planned"})


def main():
    event = json.load(open(os.environ["GITHUB_EVENT_PATH"]))
    issue, comment = event["issue"], event["comment"]
    labels = {l["name"] for l in issue.get("labels", [])}
    if "pull_request" in issue or "concept-art-proposal" not in labels or issue["state"] != "open" or "accepted" in labels:
        return print("not an open proposal of concept art")
    first = (comment.get("body") or "").strip().split("\n", 1)[0].strip()
    m = re.match(r"^/(accept|decline)\b\s*(.*)$", first, re.I)
    if not m:
        return print("no answer in the comment")
    who = comment["user"]["login"]
    if who.lower() not in deciders():
        say(issue["number"], "Only the Pharaoh or the Art Director can answer a proposal of concept art, so `/%s` from %s "
                             "was not acted on. Vote with the thumbs on the proposal instead." % (m.group(1).lower(), who))
        return
    done = accept(issue, who) if m.group(1).lower() == "accept" else (decline(issue, who, cell(m.group(2), 400)) or True)
    out = os.environ.get("GITHUB_OUTPUT")
    if out:
        with open(out, "a") as f:
            f.write("changed=%d\n" % (1 if done else 0))


if __name__ == "__main__":
    sys.exit(main())
