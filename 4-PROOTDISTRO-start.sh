
export DOTNET_GCHeapHardLimit=100000000

/opt/Radarr/Radarr -nobrowser -data=/var/lib/radarr/ &
/opt/Sonarr/Sonarr -nobrowser -data=/var/lib/sonarr/ &
/opt/Lidarr/Lidarr -nobrowser -data=/var/lib/lidarr/ &
/opt/Whisparr/Whisparr -nobrowser -data=/var/lib/whisparr/ &
/opt/Prowlarr/Prowlarr -nobrowser -data=/var/lib/prowlarr/ &

#arm64 needs the fork's arm64 firefox engine (see 1-InstallArrs.sh)
if [ "$(uname -m)" = "aarch64" ]; then
	export INVISIBLE_SEAL_FILE=/opt/invisible/seal.json
	export INVISIBLE_PLAYWRIGHT_ENGINE_DIR=/opt/invisible/engine
fi
#(cd /opt/Byparr && /usr/local/bin/uv run main.py) &
/usr/local/bin/uv run /opt/Byparr/main.py &


/usr/bin/qbittorrent-nox &

pnpm --dir /opt/seerr start &

jellyfin --nonetchange --cachedir /opt/var/jellyfin --webdir /usr/share/jellyfin/web &