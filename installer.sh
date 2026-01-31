#!/bin/bash
# SHD Sovereign Node Auto-Installer

echo "🌐 Configuring Sovereign Environment..."
mkdir -p abyss/core projects shd-out/bin

echo "🔧 Compiling Core with SHA-512 & Billing Logic..."
zig build -Doptimize=ReleaseFast

echo "🔒 Freezing Systemic Fingerprint..."
# ბინარული ფაილის დაცვა მოდიფიკაციისგან
sudo chown root:root zig-out/bin/shd
sudo chmod 755 zig-out/bin/shd

echo "🚀 Launching Node for Vault: BJUSER-9NHC8AGT"
# ავტომატური გაშვება ფონურ რეჟიმში
nohup ./zig-out/bin/shd run > node.log 2>&1 &

echo "✅ Node is Online and Shielded."
