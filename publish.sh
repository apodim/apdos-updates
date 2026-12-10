#!/bin/bash
set -e
cd "$(dirname "$0")"

mkdir -p pool/main dists/stable/main/binary-all dists/stable/main/binary-amd64

dpkg-scanpackages --arch all pool/ > dists/stable/main/binary-all/Packages
gzip -9c dists/stable/main/binary-all/Packages > dists/stable/main/binary-all/Packages.gz
dpkg-scanpackages --arch amd64 pool/ > dists/stable/main/binary-amd64/Packages
gzip -9c dists/stable/main/binary-amd64/Packages > dists/stable/main/binary-amd64/Packages.gz

cd dists/stable
cat << RELEASE > Release
Origin: apdOS
Label: apdOS
Suite: stable
Codename: stable
Architectures: amd64 all
Components: main
Description: apdOS Official Update Repository
Date: $(date -Ru)
RELEASE
apt-ftparchive release . >> Release
rm -f Release.gpg InRelease
gpg --default-key "apdOS Archive Signing Key" -abs -o Release.gpg Release
gpg --default-key "apdOS Archive Signing Key" --clearsign -o InRelease Release

cd ../..
git add .
git commit -m "Publish apdOS repository update"
git push origin main
