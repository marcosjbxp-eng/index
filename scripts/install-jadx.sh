#!/usr/bin/env bash
# Installs the JADX provider that REA needs for Android analysis, at the path .mcp.json expects.
set -euo pipefail

version=0.8.0
sha256=4b9a01c23845c123c217840182d2b5f2c26a7ca20dec3d08810b310fc80a2372
name="jadx-headless-mcp-${version}-all.jar"
dir="$HOME/.local/share/rea/android"
url="https://github.com/1013503897/jadx-headless-mcp/releases/download/v${version}/${name}"

matches() { echo "${sha256}  $1" | sha256sum -c --status -; }

mkdir -p "$dir"
if [ -f "$dir/$name" ] && matches "$dir/$name"; then
  echo "Already installed: $dir/$name"
  exit 0
fi

tmp="$(mktemp "$dir/.download.XXXXXX")"
trap 'rm -f "$tmp"' EXIT
curl -fsSL --max-time 300 -o "$tmp" "$url"
matches "$tmp" || { echo "SHA-256 mismatch for $url" >&2; exit 1; }
mv "$tmp" "$dir/$name"
echo "Installed: $dir/$name"
