ARCH=$(uname -m)

#add-apt-repository ppa:qbittorrent-team/qbittorrent-stable -y
apt update
apt install qbittorrent-nox -y
#qbittorrent-nox 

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

case "$ARCH" in
	x86_64)

		sudo systemctl -q daemon-reload
		sudo systemctl enable --now -q qbittorrent
		sleep 5
		sudo journalctl -u qbittorrent | grep "password"
		;;
	aarch64)
		/usr/bin/qbittorrent-nox &
		;;
	*)
		exit 1
		;;
esac


echo "Open qbittorrent on 8080, set admin password and bypass auth on localhost"
echo "Settings > Downloads > Default Save path: /mnt/media/Downloads and keep incomplete torrents in: /mnt/media/Downloads/temp"
