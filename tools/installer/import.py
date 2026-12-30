#!/usr/bin/env python3
"""Extract Apple macOS assets from InstallAssistant.pkg."""

import os
import sys
import subprocess

APPLE_URL = "https://swcdn.apple.com/content/downloads/41/14/142-74223-A_H5G5MXYK6W/pda2h5x998ukm40i2pciefgiko6caf3llw/InstallAssistant.pkg"

def download_pkg(dest):
    print(f"Downloading macOS installer (~18 GB, this will take a while)...")
    print(f"URL: {APPLE_URL}")
    subprocess.run(["curl", "-fL", "--retry", "3", "-o", dest, APPLE_URL], check=True)

def extract_pkg(pkg_path, dest_dir):
    print(f"Extracting {pkg_path}...")
    os.makedirs(dest_dir, exist_ok=True)
    result = subprocess.run(["7z", "x", pkg_path, f"-o{dest_dir}"], capture_output=True, text=True)
    if result.returncode != 0:
        print(f"7z error: {result.stderr}")
        return False
    return True

def find_assets(extract_dir):
    assets = {"icons": [], "fonts": [], "wallpapers": []}
    for root, dirs, files in os.walk(extract_dir):
        for f in files:
            path = os.path.join(root, f)
            if f.endswith(".icns"):
                assets["icons"].append(path)
            elif f.endswith((".ttf", ".otf", ".ttc")):
                assets["fonts"].append(path)
            elif f.endswith((".jpg", ".png", ".heic")) and ("wallpaper" in f.lower() or "desktop" in f.lower() or "mac" in f.lower()):
                assets["wallpapers"].append(path)
    return assets

def main():
    cache_dir = os.path.expanduser("~/.cache/liquidnix")
    os.makedirs(cache_dir, exist_ok=True)
    pkg_path = os.path.join(cache_dir, "InstallAssistant.pkg")
    extract_dir = os.path.join(cache_dir, "pkg_extract")
    
    if len(sys.argv) > 1:
        pkg_path = sys.argv[1]
    
    if not os.path.exists(pkg_path):
        print("Downloading installer...")
        download_pkg(pkg_path)
    
    if not os.path.exists(extract_dir):
        if not extract_pkg(pkg_path, extract_dir):
            print("Extraction failed. Is 7z installed?")
            sys.exit(1)
    
    print("Finding assets...")
    assets = find_assets(extract_dir)
    print(f"Found: {len(assets['icons'])} icons, {len(assets['fonts'])} fonts, {len(assets['wallpapers'])} wallpapers")
    
    apple_dir = "/var/lib/liquidnix/apple/current"
    subprocess.run(["sudo", "mkdir", "-p", apple_dir])
    for category, files in assets.items():
        cat_dir = os.path.join(apple_dir, category)
        subprocess.run(["sudo", "mkdir", "-p", cat_dir])
        for f in files[:20]:
            subprocess.run(["sudo", "cp", f, cat_dir])
    print(f"Done. Assets copied to {apple_dir}")

if __name__ == "__main__":
    main()
