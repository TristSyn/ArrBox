# ArrBox

ArrBox is a collection of shell scripts for installing and configuring a self-hosted media stack on Linux, with support for both x86_64 and arm64 (including Android proot-distro environments). It sets up the *arr suite (Sonarr, Radarr, Lidarr, Whisparr, Prowlarr), qBittorrent, Jellyfin with Seerr, and Byparr as the anti-bot proxy for Prowlarr.

On arm64, Byparr uses a workaround to supply a Firefox engine, since `invisible-core` no longer ships one upstream.

The scripts are meant to be run in order:

| Script | Purpose |
| --- | --- |
| `1-InstallArrs.sh` | Installs the *arr apps and Byparr (with the arm64 engine on aarch64) |
| `1a-InstallQbittorrent.sh` | Installs qBittorrent-nox |
| `1b-InstallJellys.sh` | Installs Seerr and Jellyfin |
| `2a-Perms.sh` | Creates data directories and sets ownership/permissions |
| `2b-Services.sh` | Creates and enables the systemd services |
| `3-Configure.sh` | Configures the apps through their APIs (web UI credentials default to `arr`/`arr`, override with `ARR_USER`/`ARR_PASS`) |
| `4-PROOTDISTRO-start.sh` | Starts the apps manually where systemd isn't available (e.g. proot) |

## General use (x86_64)

On x86_64 Linux with systemd, clone the repo and run the scripts in order as root:

```bash
git clone https://github.com/TristSyn/ArrBox /root/ArrBox
cd /root/ArrBox
sudo bash 1-InstallArrs.sh
sudo bash 1a-InstallQbittorrent.sh
sudo bash 1b-InstallJellys.sh
sudo bash 2a-Perms.sh
sudo bash 2b-Services.sh
sudo bash 3-Configure.sh
```

This installs the apps under `/opt`, creates the systemd services and data directories under `/var/lib`, configures the apps (the *arr web UI login defaults to `arr`/`arr`; export `ARR_USER`/`ARR_PASS` before running `3-Configure.sh` to override), and uses `/mnt/media/{Movies,Shows,Music}` as the *arr root folders. `4-PROOTDISTRO-start.sh` is not needed when systemd is available.

Afterwards, open qBittorrent on port 8080, set the admin password and bypass auth on localhost, and set the download paths as noted by `1a-InstallQbittorrent.sh`.

## Running on Android (arm64)

The arm64 scripts are intended to run inside a Debian `proot-distro` on Android. Rough steps:

1. Install **Termux** and **Termux:Boot** from F-Droid (do not use the Play Store builds).
2. Open Termux once, then disable battery optimisation for Termux and Termux:Boot so Android doesn't kill the background session.
3. Update Termux, set up storage access, and create a Debian instance:

   ```bash
   pkg update && pkg upgrade
   pkg install proot-distro
   termux-setup-storage
   proot-distro install debian
   proot-distro login debian
   ```

4. Inside Debian, install the basics, get the scripts, and run them in order. Skip `2b-Services.sh` — there is no systemd in proot — and use `4-PROOTDISTRO-start.sh` to start the apps instead:

   ```bash
   apt update && apt install -y sudo git curl
   git clone https://github.com/TristSyn/ArrBox /root/ArrBox
   cd /root/ArrBox
   bash 1-InstallArrs.sh
   bash 1a-InstallQbittorrent.sh
   bash 1b-InstallJellys.sh
   bash 2a-Perms.sh
   bash 3-Configure.sh
   bash 4-PROOTDISTRO-start.sh
   ```

   On arm64 the *arr apps use `/mnt/sdcard/arrs/{Movies,Shows,Music}` as their root folders, so make sure `/mnt/sdcard` points to shared storage (e.g. `/sdcard`) inside Debian.

5. To start everything automatically on boot, open Termux:Boot once after installing it, then create `~/.termux/boot/arrbox.sh` in Termux:

   ```bash
   #!/data/data/com.termux/files/usr/bin/sh
   termux-wake-lock
   proot-distro login debian -- bash -c '. /root/ArrBox/4-PROOTDISTRO-start.sh; wait'
   ```

   Make it executable with `chmod +x ~/.termux/boot/arrbox.sh`. Sourcing the start script and ending with `wait` keeps the proot session in the foreground so the backgrounded apps aren't killed when the boot script would otherwise exit.
