#!/usr/bin/env python3
"""Extract Apple macOS assets from InstallAssistant.pkg."""

import os
import sys
import subprocess
import tempfile
import shutil

APPLE_URL = "https://devimages-cdn.apple.com/design/resources/macOS14/InstallAssistant.pkg"

def download_pkg(dest):
    """Download the macOS installer package."""
    print(f"Downloading {APPLE_URL}...")
    subprocess.run(["curl", "-fL", "--retry", "3", "-o", dest, APPLE_URL], check=True)
    print(f"Downloaded to {dest}")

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
    """Find icons, fonts, wallpapers in extracted contents."""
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
    cache_dir = os.path.expanduser("~/.cache/liquidnix")
    os.makedirs(cache_dir, exist_ok=True)
    
    pkg_path = os.path.join(cache_dir, "InstallAssistant.pkg")
    extract_dir = os.path.join(cache_dir, "pkg_extract")
    
    # Download if needed
    if not os.path.exists(pkg_path):
        download_pkg(pkg_path)
    
    # Extract
    if not os.path.exists(extract_dir):
        if not extract_pkg(pkg_path, extract_dir):
            print("Extraction failed. Is 7z installed?")
            sys.exit(1)
    
    # Find assets
    print("Finding assets...")
    assets = find_assets(extract_dir)
    
    print(f"Found:")
    print(f"  Icons: {len(assets['icons'])}")
    print(f"  Fonts: {len(assets['fonts'])}")
    print(f"  Wallpapers: {len(assets['wallpapers'])}")
    
    # Copy to liquidnix directory
    apple_dir = "/var/lib/liquidnix/apple/current"
    print(f"Copying to {apple_dir}...")
    # Note: requires root
    subprocess.run(["sudo", "mkdir", "-p", apple_dir])
    
    for category, files in assets.items():
        cat_dir = os.path.join(apple_dir, category)
        subprocess.run(["sudo", "mkdir", "-p", cat_dir])
        for f in files[:10]:  # Limit to first 10 for now
            subprocess.run(["sudo", "cp", f, cat_dir])
    
    print("Done. Assets copied to /var/lib/liquidnix/apple/current/")

if __name__ == "__main__":
    main()
