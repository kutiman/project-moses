"""Fetch the one file Godot needs to export the game for a browser.

Godot's official export templates come as one pack of about 1.3 GB that holds
the templates for every platform. The Hub needs one file from it, of about
10 MB: the template for the web, without threads. A zip pack keeps its list of
contents at the end, so this reads the list and then that one file by asking
the server for ranges of bytes, and never downloads the rest.

    python3 site-src/tools/web_template.py 4.7.2 /some/folder/web_nothreads_release.zip

It reads only from the Godot project's own releases on GitHub.
"""
import io
import sys
import urllib.request
import zipfile

WANTED = "web_nothreads_release.zip"


class Remote(io.RawIOBase):
    """A file on a web server, read a range at a time."""

    def __init__(self, url):
        req = urllib.request.Request(url, method="HEAD", headers={"User-Agent": "project-moses-site-build"})
        with urllib.request.urlopen(req) as r:
            self.url = r.geturl()
            self.size = int(r.headers["Content-Length"])
        self.pos = 0
        self.fetched = 0

    def seekable(self):
        return True

    def readable(self):
        return True

    def tell(self):
        return self.pos

    def seek(self, offset, whence=0):
        self.pos = offset if whence == 0 else self.pos + offset if whence == 1 else self.size + offset
        return self.pos

    def readinto(self, buf):
        if self.pos >= self.size or len(buf) == 0:
            return 0
        end = min(self.pos + len(buf), self.size) - 1
        req = urllib.request.Request(self.url, headers={"Range": "bytes=%d-%d" % (self.pos, end), "User-Agent": "project-moses-site-build"})
        with urllib.request.urlopen(req) as r:
            data = r.read()
        buf[:len(data)] = data
        self.pos += len(data)
        self.fetched += len(data)
        return len(data)


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    version, out = sys.argv[1], sys.argv[2]
    url = "https://github.com/godotengine/godot/releases/download/%s-stable/Godot_v%s-stable_export_templates.tpz" % (version, version)
    remote = Remote(url)
    pack = zipfile.ZipFile(io.BufferedReader(remote, buffer_size=4 * 1024 * 1024))
    for info in pack.infolist():
        if info.filename.split("/")[-1] == WANTED:
            with pack.open(info) as src, open(out, "wb") as dst:
                dst.write(src.read())  # zipfile checks the file against its checksum as it reads
            print("%s: %d bytes written, %d of %d bytes fetched" % (WANTED, info.file_size, remote.fetched, remote.size))
            return
    sys.exit("%s is not in %s" % (WANTED, url))


if __name__ == "__main__":
    main()
