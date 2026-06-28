#!/bin/sh
# Passwall Safe Offline Updater for OpenWrt
# This script safely upgrades luci-app-passwall2 and its core components 
# by pre-downloading all files before installation to avoid the "Catch-22" network drop.

echo "============================================="
echo "   Passwall Safe Offline Updater"
echo "============================================="

# 1. Update package lists (requires internet, passwall is still running)
echo "[*] Updating package lists..."
if ! opkg update; then
    echo "[!] Error: opkg update failed. Check your connection."
    exit 1
fi

# 2. Find Passwall & related proxy cores that have updates available
echo "[*] Checking for available upgrades..."
UPGRADABLE=$(opkg list-upgradable | awk -F ' - ' '/passwall|xray|sing-box|hysteria|naiveproxy|v2ray|geosite|geoip/ {print $1}')

if [ -z "$UPGRADABLE" ]; then
    echo "[✓] Everything is already up to date. No updates found."
    exit 0
fi

echo "[*] The following packages will be upgraded:"
for pkg in $UPGRADABLE; do
    echo "  - $pkg"
done

# 3. Create a temporary download directory
TEMP_DIR="/tmp/passwall-offline-upgrade"
mkdir -p "$TEMP_DIR"
cd "$TEMP_DIR" || exit 1
rm -f *.ipk

# 4. Pre-download all packages and their dependencies
echo "\n[*] Pre-downloading packages and dependencies (Passwall is still active)..."
for pkg in $UPGRADABLE; do
    if ! opkg install --download-only "$pkg"; then
        echo "[!] Error downloading $pkg. Aborting upgrade to preserve connection."
        exit 1
    fi
done

# Check if any IPKs were downloaded
if [ "$(ls -1 *.ipk 2>/dev/null | wc -l)" -eq 0 ]; then
    echo "[!] No files were downloaded. Aborting."
    exit 1
fi

echo "[✓] All files downloaded successfully to $TEMP_DIR."

# 5. Perform the offline installation
echo "[*] Starting offline installation (Passwall may temporarily drop)..."
# We use nohup just in case the SSH session drops when Passwall restarts
nohup opkg install --force-reinstall *.ipk > "$TEMP_DIR/install.log" 2>&1 &

echo "[*] Installation is running in the background."
echo "[*] Wait ~30 seconds for it to finish and proxy services to restart."
echo "[*] You can check the log with: cat $TEMP_DIR/install.log"

exit 0
