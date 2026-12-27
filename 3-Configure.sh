
# Web UI credentials for the *arr apps (override by exporting these before running)
ARR_USER="${ARR_USER:-arr}"
ARR_PASS="${ARR_PASS:-arr}"

radarrKey=$(grep -oPm1 "(?<=<ApiKey>)[^<]+" /var/lib/radarr/config.xml)
sonarrKey=$(grep -oPm1 "(?<=<ApiKey>)[^<]+" /var/lib/sonarr/config.xml)
prowlarrKey=$(grep -oPm1 "(?<=<ApiKey>)[^<]+" /var/lib/prowlarr/config.xml)
lidarrKey=$(grep -oPm1 "(?<=<ApiKey>)[^<]+" /var/lib/lidarr/config.xml)
whisparrKey=$(grep -oPm1 "(?<=<ApiKey>)[^<]+" /var/lib/whisparr/config.xml)

ARCH=$(uname -m)

#wait for seerr
until curl -sf http://localhost:5055/api/v1/settings/public > /dev/null; do
  sleep 2
done

curl -sf -X POST "http://localhost:5055/api/v1/settings/jellyfin/sync" \
  -H "X-Api-Key: ${SEERR_API_KEY}"


#configure jellyfin
  
  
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



case "$ARCH" in
	x86_64)
		ARCH="x64"
		
		rootMovies="/mnt/media/Movies/"
		rootShows="/mnt/media/Shows/"
		rootMusic="/mnt/media/Music/"
		;;
	aarch64)
		ARCH="arm64"
		
		mkdir /mnt/sdcard/arrs/Movies/
		mkdir /mnt/sdcard/arrs/Shows/
		mkdir /mnt/sdcard/arrs/Music/
		
		rootMovies="/mnt/sdcard/arrs/Movies/"
		rootShows="/mnt/sdcard/arrs/Shows/"
		rootMusic="/mnt/sdcard/arrs/Music/"
		
		ARCH="arm64"
		;;
	*)
		echo "Unsupported architecture: $ARCH"
		exit 1
		;;
esac


# Setup Radarr host
  
  curl -X PUT "http://localhost:7878/api/v3/config/host" \
     -H "X-Api-Key: ${radarrKey}" \
     -H "Content-Type: application/json" \
     -d '{

	"bindAddress": "*",
	"port": 7878,
	"sslPort": 9898,
	"enableSsl": false,
	"launchBrowser": true,
	"authenticationMethod": "forms",
	"authenticationRequired": "enabled",
	"allowedHosts":"",
	"analyticsEnabled": true,
	"username": "'"${ARR_USER}"'",
	"password": "'"${ARR_PASS}"'",
	"passwordConfirmation": "'"${ARR_PASS}"'", 
	
	"oidcAuthority":"",
	"oidcClientId":"",
	"oidcClientSecret":"",
	"oidcUserIdentifier":"",
	"oidcScopes":"openid profile email",
	
    "logLevel": "debug",
	"logSizeLimit": 1,   
    "consoleLogLevel": "",
	"branch": "master",
	"apiKey": "'"${radarrKey}"'",
    "sslCertPath": "",
	"sslKeyPath":"",
    "sslCertPassword": "",
	"urlBase": "",
	"instanceName": "Radarr",

    "updateScriptPath": "",
	"backupInterval": 7,
	"backupRetention": 28,
    "id": 1
}'


curl --url 'http://localhost:7878/api/v3/rootFolder' \
     -H "X-Api-Key: ${radarrKey}" \
     -H "Content-Type: application/json" \
  -d '{ 
  "path": "'"${rootMovies}"'"
  }' \
  --insecure
  
  
  

# Setup Sonarr host
curl -X PUT "http://localhost:8989/api/v3/config/host" \
     -H "X-Api-Key: ${sonarrKey}" \
     -H "Content-Type: application/json" \
     -d '{

	"bindAddress": "*",
	"port": 8989,
	"sslPort": 9898,
	"enableSsl": false,
	"launchBrowser": true,
	"authenticationMethod": "forms",
	"authenticationRequired": "enabled",
	"AllowedHosts":"",
	"analyticsEnabled": true,
	"username": "'"${ARR_USER}"'",
	"password": "'"${ARR_PASS}"'",
	"passwordConfirmation": "'"${ARR_PASS}"'", 
	"logSizeLimit": 1,   
	"branch": "master",
	"apiKey": "'"${sonarrKey}"'",
	"urlBase": "",
	"instanceName": "Sonarr",
	

    "logLevel": "debug",
    "consoleLogLevel": "",

    "sslCertPath": "",
    "sslCertPassword": "",

    "updateScriptPath": "",
	"backupInterval": 7,
	"backupRetention": 28,
    "id": 1
}'

curl 'http://localhost:8989/api/v3/rootFolder' \
     -H "X-Api-Key: ${sonarrKey}" \
     -H "Content-Type: application/json" \
  --data-raw '{"path":"'"${rootShows}"'"}' \
  --insecure

	 

# Setup Prowlarr host
curl -X PUT "http://localhost:9696/api/v1/config/host" \
     -H "X-Api-Key: ${prowlarrKey}" \
     -H "Content-Type: application/json" \
     -d '{

	"bindAddress": "*",
	"port": 9696,
	"sslPort": 9898,
	"enableSsl": false,
	"launchBrowser": true,
	"authenticationMethod": "forms",
	"authenticationRequired": "enabled",
	"AllowedHosts":"",
	"analyticsEnabled": true,
	"username": "'"${ARR_USER}"'",
	"password": "'"${ARR_PASS}"'",
	"passwordConfirmation": "'"${ARR_PASS}"'", 
	"logSizeLimit": 1,   
	"branch": "master",
	"apiKey": "'"${prowlarrKey}"'",
	"urlBase": "",
	"instanceName": "Prowlarr",
	

    "logLevel": "debug",
    "consoleLogLevel": "",

    "sslCertPath": "",
    "sslCertPassword": "",

    "updateScriptPath": "",
	"backupInterval": 7,
	"backupRetention": 28,
    "id": 1
}'

#Add byparr to Prowlarr (uses Prowlarr's FlareSolverr-compatible API)
curl 'http://localhost:9696/api/v1/indexerProxy?' \
     -H "X-Api-Key: ${prowlarrKey}" \
     -H "Content-Type: application/json" \
  --data-raw '{"onHealthIssue":false,"supportsOnHealthIssue":false,"includeHealthWarnings":false,"name":"Byparr","fields":[{"name":"host","value":"http://localhost:8191/"},{"name":"requestTimeout","value":60}],"implementationName":"FlareSolverr","implementation":"FlareSolverr","configContract":"FlareSolverrSettings","infoLink":"https://wiki.servarr.com/prowlarr/supported#flaresolverr","tags":[]}' \
  --insecure


# Setup Lidarr host
curl -X PUT "http://localhost:8686/api/v1/config/host" \
     -H "X-Api-Key: ${lidarrKey}" \
     -H "Content-Type: application/json" \
     -d '{

	"bindAddress": "*",
	"port": 8686,
	"sslPort": 6868,
	"enableSsl": false,
	"launchBrowser": true,
	"authenticationMethod": "forms",
	"authenticationRequired": "enabled",
	"AllowedHosts":"",
	"analyticsEnabled": true,
	"username": "'"${ARR_USER}"'",
	"password": "'"${ARR_PASS}"'",
	"passwordConfirmation": "'"${ARR_PASS}"'", 
	"logSizeLimit": 1,   
	"branch": "master",
	"apiKey": "'"${lidarrKey}"'",
	"urlBase": "",
	"instanceName": "Lidarr",
    "logLevel": "debug",
    "consoleLogLevel": "",
    "sslCertPath": "",
    "sslCertPassword": "",
    "updateScriptPath": "",
	"backupInterval": 7,
	"backupRetention": 28,
    "id": 1
}'

curl 'http://localhost:8686/api/v1/rootFolder?' \
  -H 'Content-Type: application/json' \
  -H "X-Api-Key: ${lidarrKey}" \
  --data-raw '{"defaultQualityProfileId":1,
  "defaultMetadataProfileId":1,
  "defaultMonitorOption":"all",
  "defaultNewItemMonitorOption":"all",
  "defaultTags":[],
  "name":"Music","path":"'"${rootMusic}"'"}' \
  --insecure


# Setup Whisparr host

curl 'http://localhost:6969/api/v3/config/host' \
     -H "X-Api-Key: ${whisparrKey}" \
     -H "Content-Type: application/json" \
  -X 'PUT' \
  -d '{
    "bindAddress": "*",
    "port": 6969,
    "sslPort": 8008,
    "enableSsl": false,
    "launchBrowser": true,
    "authenticationMethod": "forms",
    "authenticationRequired": "enabled",
    "analyticsEnabled": true,
    "username": "'"${ARR_USER}"'",
    "password": "'"${ARR_PASS}"'",
    "passwordConfirmation": "'"${ARR_PASS}"'",
    "logLevel": "info",
    "consoleLogLevel": "",
    "branch": "nightly",
    "apiKey": "'"${whisparrKey}"'",
    "sslCertPath": "",
    "sslCertPassword": "",
    "urlBase": "",
    "instanceName": "Whisparr",
    "applicationUrl": "",
    "updateAutomatically": false,
    "updateMechanism": "builtIn",
    "updateScriptPath": "",
    "proxyEnabled": false,
    "proxyType": "http",
    "proxyHostname": "",
    "proxyPort": 8080,
    "proxyUsername": "",
    "proxyPassword": "",
    "proxyBypassFilter": "",
    "proxyBypassLocalAddresses": true,
    "certificateValidation": "enabled",
    "backupFolder": "Backups",
    "backupInterval": 7,
    "backupRetention": 28,
    "id": 1
}'


#Setup Prowlarr apps

#Add Sonarr to Prowlarr
curl -X POST "http://localhost:9696/api/v1/applications" \
     -H "X-Api-Key: ${prowlarrKey}" \
     -H "Content-Type: application/json" \
     -d '{
           "name": "Sonarr",
           "implementation": "Sonarr",
           "configContract": "SonarrSettings",
		   "syncLevel": "fullSync",
           "fields": [
             {"name": "baseUrl", "value": "http://localhost:8989"},
             {"name": "apiKey", "value": "'"${sonarrKey}"'"}
           ],
           "tags": []
         }'

#Add Radarr to Prowlarr
curl -X POST "http://localhost:9696/api/v1/applications" \
     -H "X-Api-Key: ${prowlarrKey}" \
     -H "Content-Type: application/json" \
     -d '{
           "name": "Radarr",
           "implementation": "Radarr",
           "configContract": "RadarrSettings",
		   "syncLevel": "fullSync",
           "fields": [
             {"name": "baseUrl", "value": "http://localhost:7878"},
             {"name": "apiKey", "value": "'"${radarrKey}"'"}
           ],
           "tags": []
         }'

#Add Lidarr to Prowlarr
curl -X POST "http://localhost:9696/api/v1/applications" \
     -H "X-Api-Key: ${prowlarrKey}" \
     -H "Content-Type: application/json" \
     -d '{
           "name": "Lidarr",
           "implementation": "Lidarr",
           "configContract": "LidarrSettings",
		   "syncLevel": "fullSync",
           "fields": [
             {"name": "baseUrl", "value": "http://localhost:8686"},
             {"name": "apiKey", "value": "'"${lidarrKey}"'"}
           ],
           "tags": []
         }'

#Add qbittorrent to Radarr

curl "http://localhost:7878/api/v3/downloadclient?" \
     -H "X-Api-Key: ${radarrKey}" \
     -H "Content-Type: application/json" \
     -d '{
    "enable": true,
    "protocol": "torrent",
    "priority": 1,
    "removeCompletedDownloads": true,
    "removeFailedDownloads": true,
    "name": "qBittorrent",
    "fields": [
        {
            "name": "host",
            "value": "localhost"
        },
        {
            "name": "port",
            "value": 8080
        },
        {
            "name": "useSsl",
            "value": false
        },
        {
            "name": "urlBase"
        },
        {
            "name": "apiKey"
        },
        {
            "name": "username"
        },
        {
            "name": "password"
        },
        {
            "name": "movieCategory",
            "value": "radarr"
        },
        {
            "name": "movieImportedCategory"
        },
        {
            "name": "recentMoviePriority",
            "value": 0
        },
        {
            "name": "olderMoviePriority",
            "value": 0
        },
        {
            "name": "initialState",
            "value": 0
        },
        {
            "name": "sequentialOrder",
            "value": false
        },
        {
            "name": "firstAndLast",
            "value": false
        },
        {
            "name": "contentLayout",
            "value": 0
        }
    ],
    "implementationName": "qBittorrent",
    "implementation": "QBittorrent",
    "configContract": "QBittorrentSettings",
    "infoLink": "https://wiki.servarr.com/radarr/supported#qbittorrent",
    "tags": []
}'
	 
#Add qbittorrent to Sonarr

curl "http://localhost:8989/api/v3/downloadclient" \
     -H "X-Api-Key: ${sonarrKey}" \
     -H "Content-Type: application/json" \
     -d '{
    "enable": true,
    "protocol": "torrent",
    "priority": 1,
    "removeCompletedDownloads": true,
    "removeFailedDownloads": true,
    "name": "qBittorrent",
    "fields": [
        {
            "name": "host",
            "value": "localhost"
        },
        {
            "name": "port",
            "value": 8080
        },
        {
            "name": "useSsl",
            "value": false
        },
        {
            "name": "urlBase"
        },
        {
            "name": "username"
        },
        {
            "name": "password"
        },
        {
            "name": "tvCategory",
            "value": "tv-sonarr"
        },
        {
            "name": "tvImportedCategory"
        },
        {
            "name": "recentTvPriority",
            "value": 0
        },
        {
            "name": "olderTvPriority",
            "value": 0
        },
        {
            "name": "initialState",
            "value": 0
        },
        {
            "name": "sequentialOrder",
            "value": false
        },
        {
            "name": "firstAndLast",
            "value": false
        },
        {
            "name": "contentLayout",
            "value": 0
        }
    ],
    "implementationName": "qBittorrent",
    "implementation": "QBittorrent",
    "configContract": "QBittorrentSettings",
    "infoLink": "https://wiki.servarr.com/sonarr/supported#qbittorrent",
    "tags": []
}'

# Add qBittorrent to Lidarr
curl -X POST "http://localhost:8686/api/v1/downloadclient" \
     -H "X-Api-Key: ${lidarrKey}" \
     -H "Content-Type: application/json" \
     -d '{
    "enable": true,
    "protocol": "torrent",
    "priority": 1,
    "removeCompletedDownloads": true,
    "removeFailedDownloads": true,
    "name": "qBittorrent",
    "fields": [
        {
            "name": "host",
            "value": "localhost"
        },
        {
            "name": "port",
            "value": "8080"
        },
        {
            "name": "useSsl",
            "value": false
        },
        {
            "name": "urlBase"
        },
        {
            "name": "username"
        },
        {
            "name": "password"
        },
        {
            "name": "musicCategory",
            "value": "lidarr"
        },
        {
            "name": "musicImportedCategory"
        },
        {
            "name": "recentMusicPriority",
            "value": 0
        },
        {
            "name": "olderMusicPriority",
            "value": 0
        },
        {
            "name": "initialState",
            "value": 0
        },
        {
            "name": "sequentialOrder",
            "value": false
        },
        {
            "name": "firstAndLast",
            "value": false
        },
        {
            "name": "contentLayout",
            "value": 0
        }
    ],
    "implementationName": "qBittorrent",
    "implementation": "QBittorrent",
    "configContract": "QBittorrentSettings",
    "infoLink": "https://wiki.servarr.com/lidarr/supported#qbittorrent",
    "tags": []
}'




#Setup prowlarr indexers



#curl -X POST   'http://localhost:9696/api/v1/indexer'  \
#	-H "X-Api-Key: ${prowlarrKey}" \
#	 -H "Content-Type: application/json" \
#	-d "@knaben.json"


curl 'http://localhost:9696/api/v1/indexer?' \
  -H "X-Api-Key: ${prowlarrKey}" \
  -H 'Content-Type: application/json' \
  --data-raw '{"indexerUrls":["https://thepiratebay.org/","https://thepiratebay.unblockninja.com/","https://thepiratebay.ninjaproxy1.com/","https://tpb.proxyninja.org/","https://thepiratebay.proxyninja.net/","https://thepiratebay.torrentbay.st/","https://tpb.skynetcloud.site/","https://piratehaven.xyz/","https://mirrorbay.top/","https://thepiratebay0.org/","https://thepiratebay10.xyz/","https://pirateproxylive.org/","https://thehiddenbay.com/","https://thepiratebay.zone/","https://tpb.party/","https://piratebayproxy.live/","https://piratebay.live/","https://piratebay.party/","https://thepiratebay.party/","https://thepiratebaye.org/","https://thepiratebay.cloud/","https://tpb-proxy.xyz/","https://tpb.re/","https://tpirbay.site/","https://tpirbay.top/","https://tpirbay.xyz/"],"legacyUrls":["https://pirate-proxy.page/","https://5mins.shop/","https://tpb.surf/","https://tpb.monster/","https://thepiratebay.host/","https://piratetoday.xyz/","https://tpb.wtf/","https://piratebayo3klnzokct3wt5yyxb2vpebbuyjl7m623iaxmqhsd52coid.onion.ly/","https://piratebayo3klnzokct3wt5yyxb2vpebbuyjl7m623iaxmqhsd52coid.tor2web.to/","https://piratebayo3klnzokct3wt5yyxb2vpebbuyjl7m623iaxmqhsd52coid.tor2web.link/","https://tpb25.ukpass.co/","https://tpb29.ukpass.co/","https://piratenow.xyz/","https://pirate-proxy.ink/","https://proxifiedpiratebay.org/","https://unlockedpiratebay.com/","https://tpb.one/","https://piratebayorg.net/","https://tpbproxy.click/","https://pirateproxy.live/","https://ukpiratebay.org/","https://piratebay.by/","https://pirate-proxy.date/","https://thepirateproxy.net/","https://thepiratebay.abcproxy.org/","https://tpb.proxyninja.net/","https://tpb31.ukpass.co/","https://thepiratebay10.org/","https://pirate-proxy.africa/","https://5mins.eu/","https://piratebay.army/","https://tpb-visit.me/","https://pirate-proxy.ong/"],"definitionName":"thepiratebay","description":"The Pirate Bay (TPB) is the galaxy’s most resilient Public BitTorrent site","language":"en-US","enable":true,"redirect":false,"supportsRss":true,"supportsSearch":true,"supportsRedirect":false,"supportsPagination":false,"appProfileId":1,"protocol":"torrent","privacy":"public","capabilities":{"limitsMax":100,"limitsDefault":100,"categories":[{"id":3000,"name":"Audio","subCategories":[{"id":3030,"name":"Audio/Audiobook","subCategories":[]},{"id":3040,"name":"Audio/Lossless","subCategories":[]},{"id":3050,"name":"Audio/Other","subCategories":[]},{"id":3020,"name":"Audio/Video","subCategories":[]}]},{"id":2000,"name":"Movies","subCategories":[{"id":2020,"name":"Movies/Other","subCategories":[]},{"id":2040,"name":"Movies/HD","subCategories":[]},{"id":2060,"name":"Movies/3D","subCategories":[]},{"id":2030,"name":"Movies/SD","subCategories":[]},{"id":2045,"name":"Movies/UHD","subCategories":[]}]},{"id":5000,"name":"TV","subCategories":[{"id":5050,"name":"TV/Other","subCategories":[]},{"id":5040,"name":"TV/HD","subCategories":[]},{"id":5045,"name":"TV/UHD","subCategories":[]}]},{"id":4000,"name":"PC","subCategories":[{"id":4030,"name":"PC/Mac","subCategories":[]},{"id":4040,"name":"PC/Mobile-Other","subCategories":[]},{"id":4060,"name":"PC/Mobile-iOS","subCategories":[]},{"id":4070,"name":"PC/Mobile-Android","subCategories":[]},{"id":4050,"name":"PC/Games","subCategories":[]}]},{"id":1000,"name":"Console","subCategories":[{"id":1180,"name":"Console/PS4","subCategories":[]},{"id":1040,"name":"Console/XBox","subCategories":[]},{"id":1030,"name":"Console/Wii","subCategories":[]},{"id":1090,"name":"Console/Other","subCategories":[]}]},{"id":6000,"name":"XXX","subCategories":[{"id":6010,"name":"XXX/DVD","subCategories":[]},{"id":6060,"name":"XXX/ImageSet","subCategories":[]},{"id":6040,"name":"XXX/x264","subCategories":[]},{"id":6045,"name":"XXX/UHD","subCategories":[]},{"id":6070,"name":"XXX/Other","subCategories":[]}]},{"id":8000,"name":"Other","subCategories":[]},{"id":7000,"name":"Books","subCategories":[{"id":7020,"name":"Books/EBook","subCategories":[]},{"id":7030,"name":"Books/Comics","subCategories":[]},{"id":7050,"name":"Books/Other","subCategories":[]}]}],"supportsRawSearch":false,"searchParams":["q","q"],"tvSearchParams":["q","season","ep"],"movieSearchParams":["q"],"musicSearchParams":["q"],"bookSearchParams":["q"]},"priority":25,"downloadClientId":0,"added":"0001-01-01T00:00:00Z","sortName":"pirate bay","name":"The Pirate Bay","fields":[{"name":"definitionFile","value":"thepiratebay"},{"name":"baseUrl","value":"https://thepiratebay.org/"},{"name":"baseSettings.queryLimit"},{"name":"baseSettings.grabLimit"},{"name":"baseSettings.limitsUnit","value":0},{"name":"torrentBaseSettings.appMinimumSeeders"},{"name":"torrentBaseSettings.seedRatio"},{"name":"torrentBaseSettings.seedTime"},{"name":"torrentBaseSettings.packSeedTime"},{"name":"torrentBaseSettings.preferMagnetUrl","value":false},{"name":"apiurl","value":"apibay.org"},{"name":"uploader"},{"name":"info_uploader","value":"You can filter by Uploader by entering a Case Sensitive username, or leave empty to get all results.<br>Note: this is the username of the Uploader and not the Groupname that often show up at the end of TPB titles, eg -MeGusta."}],"implementationName":"Cardigann","implementation":"Cardigann","configContract":"CardigannSettings","infoLink":"https://wiki.servarr.com/prowlarr/supported-indexers#thepiratebay","tags":[]}' \
  --insecure
  
  
curl 'http://localhost:9696/api/v1/indexer?' \
  -H "X-Api-Key: ${prowlarrKey}" \
  -H 'Content-Type: application/json' \
  --data-raw '{"indexerUrls":["https://knaben.org/"],"legacyUrls":["https://knaben.eu/"],"definitionName":"Knaben","description":"Knaben is a Public torrent meta-search engine","language":"en-US","encoding":"Unicode (UTF-8)","enable":true,"redirect":false,"supportsRss":true,"supportsSearch":true,"supportsRedirect":false,"supportsPagination":false,"appProfileId":1,"protocol":"torrent","privacy":"public","capabilities":{"limitsMax":100,"limitsDefault":100,"categories":[{"id":3000,"name":"Audio","subCategories":[{"id":3010,"name":"Audio/MP3","subCategories":[]},{"id":3040,"name":"Audio/Lossless","subCategories":[]},{"id":3030,"name":"Audio/Audiobook","subCategories":[]},{"id":3020,"name":"Audio/Video","subCategories":[]},{"id":3050,"name":"Audio/Other","subCategories":[]}]},{"id":1100000,"name":"Audio","subCategories":[]},{"id":1101000,"name":"MP3","subCategories":[]},{"id":1102000,"name":"Lossless","subCategories":[]},{"id":1103000,"name":"Audiobook","subCategories":[]},{"id":1104000,"name":"Audio Video","subCategories":[]},{"id":1105000,"name":"Radio","subCategories":[]},{"id":1106000,"name":"Audio Other","subCategories":[]},{"id":5000,"name":"TV","subCategories":[{"id":5040,"name":"TV/HD","subCategories":[]},{"id":5030,"name":"TV/SD","subCategories":[]},{"id":5045,"name":"TV/UHD","subCategories":[]},{"id":5080,"name":"TV/Documentary","subCategories":[]},{"id":5020,"name":"TV/Foreign","subCategories":[]},{"id":5060,"name":"TV/Sport","subCategories":[]},{"id":5050,"name":"TV/Other","subCategories":[]},{"id":5070,"name":"TV/Anime","subCategories":[]}]},{"id":2100000,"name":"TV","subCategories":[]},{"id":2101000,"name":"TV HD","subCategories":[]},{"id":2102000,"name":"TV SD","subCategories":[]},{"id":2103000,"name":"TV UHD","subCategories":[]},{"id":2104000,"name":"Documentary","subCategories":[]},{"id":2105000,"name":"TV Foreign","subCategories":[]},{"id":2106000,"name":"Sport","subCategories":[]},{"id":2107000,"name":"Cartoon","subCategories":[]},{"id":2108000,"name":"TV Other","subCategories":[]},{"id":2000,"name":"Movies","subCategories":[{"id":2040,"name":"Movies/HD","subCategories":[]},{"id":2030,"name":"Movies/SD","subCategories":[]},{"id":2045,"name":"Movies/UHD","subCategories":[]},{"id":2070,"name":"Movies/DVD","subCategories":[]},{"id":2010,"name":"Movies/Foreign","subCategories":[]},{"id":2060,"name":"Movies/3D","subCategories":[]},{"id":2020,"name":"Movies/Other","subCategories":[]}]},{"id":3100000,"name":"Movies","subCategories":[]},{"id":3101000,"name":"Movies HD","subCategories":[]},{"id":3102000,"name":"Movies SD","subCategories":[]},{"id":3103000,"name":"Movies UHD","subCategories":[]},{"id":3104000,"name":"Movies DVD","subCategories":[]},{"id":3105000,"name":"Movies Foreign","subCategories":[]},{"id":3106000,"name":"Movies Bollywood","subCategories":[]},{"id":3107000,"name":"Movies 3D","subCategories":[]},{"id":3108000,"name":"Movies Other","subCategories":[]},{"id":4000,"name":"PC","subCategories":[{"id":4050,"name":"PC/Games","subCategories":[]},{"id":4010,"name":"PC/0day","subCategories":[]},{"id":4030,"name":"PC/Mac","subCategories":[]},{"id":4020,"name":"PC/ISO","subCategories":[]},{"id":4040,"name":"PC/Mobile-Other","subCategories":[]},{"id":4070,"name":"PC/Mobile-Android","subCategories":[]},{"id":4060,"name":"PC/Mobile-iOS","subCategories":[]}]},{"id":4100000,"name":"PC","subCategories":[]},{"id":4101000,"name":"Games","subCategories":[]},{"id":4102000,"name":"Software","subCategories":[]},{"id":4103000,"name":"Mac","subCategories":[]},{"id":4104000,"name":"Unix","subCategories":[]},{"id":6000,"name":"XXX","subCategories":[{"id":6040,"name":"XXX/x264","subCategories":[]},{"id":6060,"name":"XXX/ImageSet","subCategories":[]},{"id":6070,"name":"XXX/Other","subCategories":[]}]},{"id":5100000,"name":"XXX","subCategories":[]},{"id":5101000,"name":"XXX Video","subCategories":[]},{"id":5102000,"name":"XXX ImageSet","subCategories":[]},{"id":5103000,"name":"XXX Games","subCategories":[]},{"id":5104000,"name":"XXX Hentai","subCategories":[]},{"id":5105000,"name":"XXX Other","subCategories":[]},{"id":6100000,"name":"Anime","subCategories":[]},{"id":6101000,"name":"Anime Subbed","subCategories":[]},{"id":6102000,"name":"Anime Dubbed","subCategories":[]},{"id":6103000,"name":"Anime Dual audio","subCategories":[]},{"id":6104000,"name":"Anime Raw","subCategories":[]},{"id":6105000,"name":"Music Video","subCategories":[]},{"id":7000,"name":"Books","subCategories":[{"id":7050,"name":"Books/Other","subCategories":[]},{"id":7020,"name":"Books/EBook","subCategories":[]},{"id":7030,"name":"Books/Comics","subCategories":[]},{"id":7010,"name":"Books/Mags","subCategories":[]},{"id":7040,"name":"Books/Technical","subCategories":[]}]},{"id":6106000,"name":"Literature","subCategories":[]},{"id":6107000,"name":"Music","subCategories":[]},{"id":6108000,"name":"Anime non-english translated","subCategories":[]},{"id":1000,"name":"Console","subCategories":[{"id":1180,"name":"Console/PS4","subCategories":[]},{"id":1080,"name":"Console/PS3","subCategories":[]},{"id":1120,"name":"Console/PS Vita","subCategories":[]},{"id":1020,"name":"Console/PSP","subCategories":[]},{"id":1050,"name":"Console/XBox 360","subCategories":[]},{"id":1040,"name":"Console/XBox","subCategories":[]},{"id":1010,"name":"Console/NDS","subCategories":[]},{"id":1030,"name":"Console/Wii","subCategories":[]},{"id":1130,"name":"Console/WiiU","subCategories":[]},{"id":1110,"name":"Console/3DS","subCategories":[]},{"id":1090,"name":"Console/Other","subCategories":[]}]},{"id":7100000,"name":"Console","subCategories":[]},{"id":7101000,"name":"PS4","subCategories":[]},{"id":7102000,"name":"PS3","subCategories":[]},{"id":7103000,"name":"PS2","subCategories":[]},{"id":7104000,"name":"PS1","subCategories":[]},{"id":7105000,"name":"PS Vita","subCategories":[]},{"id":7106000,"name":"PSP","subCategories":[]},{"id":7107000,"name":"Xbox 360","subCategories":[]},{"id":7108000,"name":"Xbox","subCategories":[]},{"id":7109000,"name":"Switch","subCategories":[]},{"id":7110000,"name":"NDS","subCategories":[]},{"id":7111000,"name":"Wii","subCategories":[]},{"id":7112000,"name":"WiiU","subCategories":[]},{"id":7113000,"name":"3DS","subCategories":[]},{"id":7114000,"name":"GameCube","subCategories":[]},{"id":7115000,"name":"Other","subCategories":[]},{"id":8100000,"name":"Mobile","subCategories":[]},{"id":8101000,"name":"Android","subCategories":[]},{"id":8102000,"name":"IOS","subCategories":[]},{"id":8103000,"name":"PC Other","subCategories":[]},{"id":9100000,"name":"Books","subCategories":[]},{"id":9101000,"name":"EBooks","subCategories":[]},{"id":9102000,"name":"Comics","subCategories":[]},{"id":9103000,"name":"Magazines","subCategories":[]},{"id":9104000,"name":"Technical","subCategories":[]},{"id":9105000,"name":"Books Other","subCategories":[]},{"id":8000,"name":"Other","subCategories":[{"id":8010,"name":"Other/Misc","subCategories":[]}]},{"id":10100000,"name":"Other","subCategories":[]},{"id":10101000,"name":"Other Misc","subCategories":[]}],"supportsRawSearch":false,"searchParams":["q"],"tvSearchParams":["q","season","ep"],"movieSearchParams":["q"],"musicSearchParams":["q"],"bookSearchParams":["q"]},"priority":25,"downloadClientId":0,"added":"0001-01-01T00:00:00Z","sortName":"knaben","name":"Knaben","fields":[{"name":"baseUrl","value":"https://knaben.org/"},{"name":"baseSettings.queryLimit"},{"name":"baseSettings.grabLimit"},{"name":"baseSettings.limitsUnit","value":0},{"name":"torrentBaseSettings.appMinimumSeeders"},{"name":"torrentBaseSettings.seedRatio"},{"name":"torrentBaseSettings.seedTime"},{"name":"torrentBaseSettings.packSeedTime"},{"name":"torrentBaseSettings.preferMagnetUrl","value":false}],"implementationName":"Knaben","implementation":"Knaben","configContract":"NoAuthTorrentBaseSettings","infoLink":"https://wiki.servarr.com/prowlarr/supported-indexers#knaben","tags":[]}' \
  --insecure
  