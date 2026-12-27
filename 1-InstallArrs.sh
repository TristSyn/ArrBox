ARCH=$(uname -m)

apt update -qq && apt upgrade -qq -y
apt install adduser sudo curl git sqlite3 wget chromium xvfb git -y
apt install nodejs npm -y

npm install -g pnpm
pnpm self-update
#pnpm add -g @pnpm/exe 
 
#used by byparr
curl -LsSf https://astral.sh/uv/install.sh | sh
#env UV_INSTALL_DIR=/usr/local/bin
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc && source ~/.zshrc


case "$ARCH" in
	x86_64)
		echo "Detected x64 (x86_64)."
		ARCH="x64"
		;;
	aarch64)
		echo "Detected ARM64 (aarch64)."
		#apt install systemctl -y
		apt install libicu-dev ffmpeg iproute2 -y
		export DOTNET_GCHeapHardLimit=100000000
		#Needed otherwise saw error (when running on arm64 android)
		ARCH="arm64"
		;;
	*)
		echo "Unsupported architecture: $ARCH"
		exit 1
		;;
esac


wget -O "sonarr.$ARCH.tar.gz" "https://services.sonarr.tv/v1/download/main/latest?version=4&os=linux&arch=$ARCH"
wget -O "radarr.$ARCH.tar.gz" "https://radarr.servarr.com/v1/update/master/updatefile?os=linux&runtime=netcore&arch=$ARCH"
wget -O "lidarr.$ARCH.tar.gz" "http://lidarr.servarr.com/v1/update/master/updatefile?os=linux&runtime=netcore&arch=$ARCH"
wget -O "prowlarr.$ARCH.tar.gz" "http://prowlarr.servarr.com/v1/update/master/updatefile?os=linux&runtime=netcore&arch=$ARCH"
wget -O "whisparr.$ARCH.tar.gz" "http://whisparr.servarr.com/v1/update/nightly/updatefile?os=linux&runtime=netcore&arch=$ARCH"

#not available for arm64
#wget -O "flaresolverr.$ARCH.tar.gz" "https://github.com/FlareSolverr/FlareSolverr/releases/latest/download/flaresolverr_linux_$ARCH.tar.gz"


# Install Sonarr
tar -xvzf "sonarr.$ARCH.tar.gz" -C /opt/
#/opt/Sonarr/Sonarr -nobrowser &

# Install Radarr
tar -xvzf "radarr.$ARCH.tar.gz" -C /opt/
#/opt/Radarr/Radarr -nobrowser &

# Install lidarr
tar -xvzf "lidarr.$ARCH.tar.gz" -C /opt/
#/opt/Lidarr/Lidarr -nobrowser &

# Install prowlarr
tar -xvzf "prowlarr.$ARCH.tar.gz" -C /opt/

# Install whisparr
tar -xvzf "whisparr.$ARCH.tar.gz" -C /opt/

#not available for arm64
#tar -xvzf "flaresolverr.$ARCH.tar.gz" -C /opt/

rm *.gz

#install byparr (with uv)
mkdir -p /opt/Byparr && cd /opt/Byparr

git clone https://github.com/ThePhaseless/Byparr .
#git checkout main

#keep the uv-managed Python inside /opt/Byparr so the docker user can run it
export UV_PYTHON_INSTALL_DIR=/opt/Byparr/.python

case "$ARCH" in
	x64)
		#nothing extra needed: uv run main.py syncs the venv and
		#invisible-playwright downloads the x64 engine on first start
		;;
	arm64)
		#invisible-core no longer publishes an arm64 engine; use the arm64 engine
		#from https://github.com/ThePhaseless/firefox_antidetect_patch/releases/tag/firefox-73-arm64
		#(same engine/env setup as Byparr's Docker image)
		
		
		# original suggestions
		export INVISIBLE_SEAL_FILE=/opt/invisible/seal.json
		export INVISIBLE_PLAYWRIGHT_ENGINE_DIR=/opt/invisible/engine
		export INVISIBLE_PLAYWRIGHT_CACHE_DIR=/opt/invisible/cache

		mkdir -p /opt/invisible/engine/firefox-73_159.0_20261209161758
		curl -fsSL -o "$INVISIBLE_SEAL_FILE" https://github.com/ThePhaseless/firefox_antidetect_patch/releases/download/firefox-73-arm64/seal.json
		curl -fsSL -o /tmp/engine.tar.gz https://github.com/ThePhaseless/firefox_antidetect_patch/releases/download/firefox-73-arm64/firefox-159.0-stealth-linux-arm64.tar.gz

		echo "4b5ba77749977fe18fb0214fd1e9ea1adcca192f95440bab96cfcc3d4f51ae8c  $INVISIBLE_SEAL_FILE" | sha256sum -c -
		echo "605b760b0e5bb85ad872059456b23548bde041b366e70cef3154690e9f405f66  /tmp/engine.tar.gz" | sha256sum -c -

		tar xzf /tmp/engine.tar.gz --no-same-owner -C /opt/invisible/engine/firefox-73_159.0_20261209161758
		rm /tmp/engine.tar.gz
		
		
		uv run playwright install-deps firefox      # Firefox system libs (needed before fetch launches the engine)
		uv run python -m invisible_playwright fetch   # should adopt the tree, not download
		uv run python -m invisible_playwright version

		
		;;
esac
