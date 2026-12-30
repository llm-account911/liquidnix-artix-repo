#!/usr/bin/env python3
"""Extract Apple macOS assets from a local InstallAssistant.pkg."""

import os
import sys
import subprocess

def extract_pkg(pkg_path, dest_dir):
    """Extract pkg using 7z."""
    print(f"Extracting {pkg_path}...")
    os.makedirs(dest_dir, exist_ok=True)
    result = subprocess.run(
        ["7z", "x", pkg_path, f"-o{dest_dir}"],
        capture_output=True, text=True
    )
    if result.returncode != 0:
        print(f"7z error: {result.stderr}")
        return False
    return True

def find_assets(extract_dir):
    """Find icons, fonts, wallpapers."""
    assets = {"icons": [], "fonts": [], "wallpapers": []}
    for root, dirs, files in os.walk(extract_dir):
        for f in files:
            path = os.path.join(root, f)
            if f.endswith(".icns"):
                assets["icons"].append(path)
            elif f.endswith((".ttf", ".otf")):
                assets["fonts"].append(path)
            elif f.endswith((".jpg", ".png")) and "wallpaper" in f.lower():
                assets["wallpapers"].append(path)
    return assets

def main():
    if len(sys.argv) < 2:
        print("Usage: import.py /path/to/InstallAssistant.pkg")
        print("Download macOS installer from Apple and provide the path.")
        sys.exit(1)
    
    pkg_path = sys.argv[1]
    if not os.path.exists(pkg_path):
        print(f"File not found: {pkg_path}")
        sys.exit(1)
    
    cache_dir = os.path.expanduser("~/.cache/liquidnix")
    extract_dir = os.path.join(cache_dir, "pkg_extract")
    
    if not extract_pkg(pkg_path, extract_dir):
        print("Extraction failed. Is 7z installed?")
        sys.exit(1)
    
    print("Finding assets...")
    assets = find_assets(extract_dir)
    print(f"Found: {len(assets['icons'])} icons, {len(assets['fonts'])} fonts, {len(assets['wallpapers'])} wallpapers")
    
    # Copy to liquidnix directory
    apple_dir = "/var/lib/liquidnix/apple/current"
    subprocess.run(["sudo", "mkdir", "-p", apple_dir])
    for category, files in assets.items():
        cat_dir = os.path.join(apple_dir, category)
        subprocess.run(["sudo", "mkdir", "-p", cat_dir])
        for f in files[:10]:
            subprocess.run(["sudo", "cp", f, cat_dir])
    print(f"Done. Assets copied to {apple_dir}")

if __name__ == "__main__":
    main()
