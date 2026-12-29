#!/usr/bin/env python3
"""Writes the webOS Homebrew Channel manifest for a release.

usage: hbc-manifest.py APPINFO.json DIST_DIR OWNER/REPO
The manifest points at the .ipk of the release named after the app version.
"""
import hashlib, json, os, sys

appinfo = json.load(open(sys.argv[1]))
dist, repo = sys.argv[2], sys.argv[3]
ipk = f"{appinfo['id']}_{appinfo['version']}_arm.ipk"
sha = hashlib.sha256(open(os.path.join(dist, ipk), "rb").read()).hexdigest()
base = f"https://github.com/{repo}"
print(json.dumps({
    "id": appinfo["id"],
    "version": appinfo["version"],
    "type": appinfo.get("type", "native"),
    "title": appinfo.get("title", "Prince of Persia (SDLPoP)"),
    "appDescription": "Prince of Persia (SDLPoP, from the DOS disassembly) for LG webOS TVs. Bring your own game data.",
    "iconUri": f"https://raw.githubusercontent.com/{repo}/main/webos/icon.png",
    "sourceUrl": base,
    "rootRequired": False,
    "ipkUrl": f"{base}/releases/download/v{appinfo['version']}/{ipk}",
    "ipkHash": {"sha256": sha},
}, indent=2))
