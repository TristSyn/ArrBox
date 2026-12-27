

mkdir -p /var/lib/radarr
mkdir -p /var/lib/sonarr
mkdir -p /var/lib/lidarr
mkdir -p /var/lib/whisparr
mkdir -p /var/lib/prowlarr
#will fail for arm64
#mkdir -p /var/lib/flaresolverr
mkdir -p /var/lib/byparr

groupadd nas_shares
id -u docker >/dev/null 2>&1 || adduser --system --no-create-home --ingroup nas_shares docker


chown docker:nas_shares -R /opt/Radarr
chown -R docker:nas_shares /var/lib/radarr
chmod 775 /var/lib/radarr

chown docker:nas_shares -R /opt/Sonarr
chown -R docker:nas_shares /var/lib/sonarr
chmod 775 /var/lib/sonarr

chown docker:nas_shares -R /opt/Lidarr
chown -R docker:nas_shares /var/lib/lidarr
chmod 775 /var/lib/lidarr

chown docker:nas_shares -R /opt/Whisparr
chown -R docker:nas_shares /var/lib/whisparr
chmod 775 /var/lib/whisparr

chown docker:nas_shares -R /opt/Prowlarr
chown -R docker:nas_shares /var/lib/prowlarr
chmod 775 /var/lib/prowlarr

#will fail for arm64
#chown docker:nas_shares -R /opt/flaresolverr
#chown -R docker:nas_shares /var/lib/flaresolverr
#chmod 775 /var/lib/flaresolverr


chown docker:nas_shares -R /opt/Byparr
chown -R docker:nas_shares /var/lib/byparr
chmod 775 /var/lib/byparr

#byparr arm64 firefox engine (created by 1-InstallArrs.sh on arm64)
if [ -d /opt/invisible ]; then
	chown -R docker:nas_shares /opt/invisible
fi
