ARCH=$(uname -m)

cat << EOF | tee /etc/systemd/system/radarr.service > /dev/null
[Unit]
Description=Radarr Daemon
After=syslog.target network.target
[Service]
User=docker
Group=nas_shares
Type=simple

ExecStart=/opt/Radarr/Radarr -nobrowser -data=/var/lib/radarr/
TimeoutStopSec=20
KillMode=process
Restart=on-failure
[Install]
WantedBy=multi-user.target
EOF

cat << EOF | sudo tee /etc/systemd/system/sonarr.service > /dev/null
[Unit]
Description=Sonarr Daemon
After=syslog.target network.target
[Service]
User=docker
Group=nas_shares
Type=simple

ExecStart=/opt/Sonarr/Sonarr -nobrowser -data=/var/lib/sonarr/
TimeoutStopSec=20
KillMode=process
Restart=on-failure
[Install]
WantedBy=multi-user.target
EOF



cat << EOF | sudo tee /etc/systemd/system/lidarr.service > /dev/null
[Unit]
Description=Lidarr Daemon
After=syslog.target network.target
[Service]
User=docker
Group=nas_shares
Type=simple

ExecStart=/opt/Lidarr/Lidarr -nobrowser -data=/var/lib/lidarr/
TimeoutStopSec=20
KillMode=process
Restart=on-failure
[Install]
WantedBy=multi-user.target
EOF




cat << EOF | sudo tee /etc/systemd/system/whisparr.service > /dev/null
[Unit]
Description=Whisparr Daemon
After=syslog.target network.target
[Service]
User=docker
Group=nas_shares
Type=simple

ExecStart=/opt/Whisparr/Whisparr -nobrowser -data=/var/lib/whisparr/
TimeoutStopSec=20
KillMode=process
Restart=on-failure
[Install]
WantedBy=multi-user.target
EOF


cat << EOF | sudo tee /etc/systemd/system/prowlarr.service > /dev/null
[Unit]
Description=Prowlarr Daemon
After=syslog.target network.target
[Service]
User=docker
Group=nas_shares
Type=simple

ExecStart=/opt/Prowlarr/Prowlarr -nobrowser -data=/var/lib/prowlarr/
TimeoutStopSec=20
KillMode=process
Restart=on-failure
[Install]
WantedBy=multi-user.target
EOF

cat << EOF | sudo tee /etc/systemd/system/qbittorrent.service > /dev/null
[Unit]
Description=qBittorrent Command Line Client
After=network.target network-online.target
Requires=network-online.target

[Service]
Type=simple
User=docker
Group=nas_shares
ExecStart=/usr/bin/qbittorrent-nox
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF

#cat <<EOF >/etc/systemd/system/flaresolverr.service
#[Unit]
#Description=FlareSolverr
#After=network.target
#[Service]
#SyslogIdentifier=flaresolverr
#Restart=always
#RestartSec=5
#Type=simple
#Environment="LOG_LEVEL=info"
#Environment="CAPTCHA_SOLVER=none"
#WorkingDirectory=/opt/flaresolverr
#ExecStart=/opt/flaresolverr/flaresolverr
#TimeoutStopSec=30
#[Install]
#WantedBy=multi-user.target
#EOF

#arm64 needs the fork's arm64 firefox engine (see 1-InstallArrs.sh)
case "$(uname -m)" in
	aarch64)
		BYPARR_ENGINE_ENV='Environment="INVISIBLE_SEAL_FILE=/opt/invisible/seal.json"
Environment="INVISIBLE_PLAYWRIGHT_ENGINE_DIR=/opt/invisible/engine"'
		;;
	*)
		BYPARR_ENGINE_ENV=""
		;;
esac

cat <<EOF >/etc/systemd/system/byparr.service
[Unit]
Description=Byparr
After=network.target
[Service]
User=docker
Group=nas_shares
SyslogIdentifier=byparr
Restart=always
RestartSec=5
Type=simple
Environment="LOG_LEVEL=info"
Environment="HOME=/var/lib/byparr"
Environment="XDG_CACHE_HOME=/var/lib/byparr/.cache"
Environment="UV_PYTHON_INSTALL_DIR=/opt/Byparr/.python"
$BYPARR_ENGINE_ENV
WorkingDirectory=/opt/Byparr
ExecStart=/usr/local/bin/uv run main.py
TimeoutStopSec=30
[Install]
WantedBy=multi-user.target
EOF

case "$ARCH" in
	x86_64)

		sudo systemctl -q daemon-reload

		sudo systemctl enable --now -q radarr
		sudo systemctl enable --now -q sonarr
		sudo systemctl enable --now -q lidarr
		sudo systemctl enable --now -q whisparr
		sudo systemctl enable --now -q prowlarr
		sudo systemctl enable --now -q qbittorrent
		#sudo systemctl enable --now -q flaresolverr
		sudo systemctl enable --now -q byparr

		sleep 5
		
		sudo journalctl -u qbittorrent | grep "password"

		;;
	aarch64)
		./4-PROOTDISTRO-start.sh
		;;
	*)
		;;
esac

echo "Open qbittorrent on 8080, set admin password and bypass auth on localhost"
echo "Settings > Downloads > Default Save path: /mnt/media/Downloads and keep incomplete torrents in: /mnt/media/Downloads/temp"

