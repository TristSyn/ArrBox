ARCH=$(uname -m)

# Install seer
apt install git -y
curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
#Maybe arm64 needs 20
#curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
apt install nodejs -y
apt install npm -y
npm install -g pnpm

sudo mkdir -p /opt/seerr && cd /opt/seerr
git clone https://github.com/seerr-team/seerr.git .
git checkout main



case "$ARCH" in
	x86_64)
		;;
	aarch64)
#for arm64 symlink node_modules don't seem to work. need this to force copy.
cat << 'EOF' >> .npmrc
node-linker=hoisted
package-import-method=copy
EOF
		;;
	*)
		;;
esac

CYPRESS_INSTALL_BINARY=0 pnpm install --frozen-lockfile
#pnpm install

pnpm build

#pnpm start &


#install JellyFin

curl -s https://repo.jellyfin.org/install-debuntu.sh -O && \
curl -s https://repo.jellyfin.org/install-debuntu.sh.sha256sum -O && \
sha256sum -c install-debuntu.sh.sha256sum
export SKIP_CONFIRM=1 # skips the enter prompt
bash install-debuntu.sh

#For arm64:
# just showed select server screen rather than the welcome setup
# UPDATE: seems it just takes a minute or two before it shows "Startup complete"
# this doesn't seem to work/appear with the '&' on the end
#jellyfin --nonetchange --cachedir /opt/var/jellyfin --webdir /usr/share/jellyfin/web

#things to try
##sudo ln -s /usr/share/jellyfin/web /usr/lib/jellyfin/web
#sudo chown -R root:root /usr/share/jellyfin
#sudo chmod -R 755 /usr/share/jellyfin
#sudo chown -R root:root /etc/jellyfin
#sudo chown -R root:root /opt/var/jellyfin

   
  
  
curl --url 'http://localhost:8096/Startup/Configuration' \
  -H 'Content-Type: application/json' \
  --data-raw '{"ServerName":"localhost","UICulture":"en-US","MetadataCountryCode":"US","PreferredMetadataLanguage":"en"}' \
  --insecure
  
  
curl --url 'http://localhost:8096/Startup/User'
curl --url 'http://localhost:8096/Startup/User' \
  -H 'Content-Type: application/json' \
  --data-raw '{"Name":"jellyfin","Password":"jellyfin"}' \
  --insecure
  
curl --url 'http://localhost:8096/Startup/Configuration' \
  -H 'Content-Type: application/json' \
  --data-raw '{"ServerName":"localhost","UICulture":"en-US","MetadataCountryCode":"US","PreferredMetadataLanguage":"en"}' \
  --insecure
  
curl -X POST "http://localhost:8096/Startup/RemoteAccess" \
  -H "Content-Type: application/json" \
  -d '{
    "EnableRemoteAccess": true,
    "EnableAutomaticPortMapping": false
  }'

curl -X POST "http://localhost:8096/Startup/Complete"
