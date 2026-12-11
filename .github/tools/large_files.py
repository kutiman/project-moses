#!/usr/bin/env python3
"""The gate's check on large files (decision record 15).

Two rules, over every file in the commit being checked:

1. A file that .gitattributes sends to Git LFS must be stored as an LFS pointer.
   If it is not, it was added without Git LFS installed, and its whole weight
   went into the repository's history.
2. Any other file may be at most 2 MB. A bigger one belongs in Git LFS: add its
   kind to .gitattributes, or make it smaller.

It reads git's own objects, so it works whether or not the large files
themselves were fetched. Run it from the root of the repository:

    python3 .github/tools/large_files.py [commit]
"""
import subprocess
import sys

LIMIT = 2 * 1024 * 1024
POINTER = b"version https://git-lfs.github.com/spec/v1"


def git(*args, data=None):
    return subprocess.run(["git", *args], input=data, capture_output=True, check=True).stdout


def main():
    commit = sys.argv[1] if len(sys.argv) > 1 else "HEAD"
    files = []  # (path, object id, size)
    for line in git("ls-tree", "-r", "-l", "-z", commit).split(b"\0"):
        if not line:
            continue
        meta, path = line.split(b"\t", 1)
        mode, kind, oid, size = meta.split()
        if kind == b"blob":
            files.append((path.decode(), oid.decode(), int(size)))

    # Which files .gitattributes sends to LFS, asked of git in one go.
    names = "".join(p + "\0" for p, _, _ in files).encode()
    out = git("check-attr", "-z", "--stdin", "filter", data=names).split(b"\0")
    lfs = {out[i].decode() for i in range(0, len(out) - 2, 3) if out[i + 2] == b"lfs"}

    wrong = []
    for path, oid, size in files:
        if path in lfs:
            head = git("cat-file", "blob", oid)[:len(POINTER)] if size < 1024 else b""
            if head != POINTER:
                wrong.append("%s (%s) should be in Git LFS and is not. Install Git LFS (git lfs install), "
                             "then remove the file from the commit and add it again." % (path, mb(size)))
        elif size > LIMIT:
            wrong.append("%s is %s, over the limit of 2 MB for files outside Git LFS. "
                         "Make it smaller, or add its kind to .gitattributes." % (path, mb(size)))

    for w in wrong:
        print("::error::" + w)
    if wrong:
        return 1
    print("Large files: %d files checked, %d in Git LFS, none too big outside it." % (len(files), len(lfs)))
    return 0


def mb(n):
    return "%.1f MB" % (n / 1024 / 1024)


if __name__ == "__main__":
    sys.exit(main())
