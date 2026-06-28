# Passwall Safe Offline Updater

A foolproof, one-command auto-updater for **luci-app-passwall2** and its proxy cores on OpenWrt routers.

## ⚠️ The Problem: The "Catch-22" Upgrade SSL Error

When upgrading Passwall or its proxy cores (Xray, Sing-box, etc.) normally via `opkg upgrade`, you often run into this error:

```
SSL error: NET - Sending information through the socket failed
Collected errors:
 * opkg_download: Failed to download ...
```

**Why does this happen?** 
When `opkg` starts upgrading `passwall`, it removes the old version first. This **immediately stops your proxy services**. Because your router relies on that proxy to reach the internet (or bypass local firewalls), the router suddenly loses its working internet connection. When `opkg` then tries to fetch missing dependencies for the *new* version, the connection times out. 

## 🛠️ The Solution

This script solves the problem by separating the download and installation phases:

1. **Phase 1 (Online):** While Passwall is running and your internet is fully functional, it uses `opkg --download-only` to pre-download all upgrades and their missing dependencies to a temporary folder (`/tmp/passwall-offline-upgrade`).
2. **Phase 2 (Offline):** Once all files are safely downloaded to the router, it executes the installation from the local files. Passwall will stop and restart, but because no internet is needed to fetch files anymore, the upgrade will complete flawlessly.

It also wraps the final installation step in `nohup`, meaning that if your SSH session gets disconnected when the proxy drops, the installation will still securely finish in the background!

## 🚀 How to Use

Simply run this one-liner via SSH on your OpenWrt router to execute the updater directly:

```sh
sh -c "$(wget -qO- https://raw.githubusercontent.com/aliafshany/passwall-offline-updater/main/update_passwall.sh)"
```

Or, if you want to copy it to the router manually:

1. Download `update_passwall.sh` to your router (e.g., to `/root/`).
2. Make it executable: `chmod +x /root/update_passwall.sh`
3. Run it: `/root/update_passwall.sh`

## 📦 What gets updated?

The script automatically searches for updates to:
- `luci-app-passwall2`
- `xray-core`, `sing-box`, `hysteria`, `naiveproxy`
- `v2ray-geosite`, `v2ray-geoip`

*(And any other dependencies they pull in!)*
