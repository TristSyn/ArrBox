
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



#for arm64 symlink node_modules don't seem to work. need this to force copy.
cat << 'EOF' >> .npmrc
node-linker=hoisted
package-import-method=copy
EOF

CYPRESS_INSTALL_BINARY=0 pnpm install --frozen-lockfile
#pnpm install

pnpm build

pnpm start &

  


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

# untested...
curl --url 'http://localhost:8096/Startup/Configuration' \
  -H 'Accept: */*' \
  -H 'Accept-Language: en-AU,en-US;q=0.9,en;q=0.8,es;q=0.7' \
  -H 'Authorization: MediaBrowser Client="Jellyfin%20Web", Device="Chrome", DeviceId="TW96aWxsYS81LjAgKFdpbmRvd3MgTlQgMTAuMDsgV2luNjQ7IHg2NCkgQXBwbGVXZWJLaXQvNTM3LjM2IChLSFRNTCwgbGlrZSBHZWNrbykgQ2hyb21lLzE1OS4wLjAuMCBTYWZhcmkvNTM3LjM2fDE3OTgxODA3NDQ3NjY1", Version="12.4.0"' \
  -H 'Connection: keep-alive' \
  -H 'Content-Type: application/json' \
  -b 'RadarrAuth=CfDJ8BQwEid8hQ9KsTpfUXxsar95WO7hWhtTpvlH_upC0h1ibJCvOHTQ16C1EbSOcn_244wmCeioieUNkbeLTKFvRCt8_Mz-qgz__fTWivcoJmic6PjxR_n-BNQzpmkPcSGHnNhmgODwLa05XPjwQmhouwKbfMcgmprBmC_hnhgmsRjfxQyhibqapJHgfJ4HP9VBhfqcDTE5nBILosvcuTiV5T8bryzysFpqVJA9Pc5fWdQsRcd4r8F954UTGH-86Ix7uSlDiAlm0Ps5_Yv5083JpkNItyKaJ9qHbrLh8p79nx7KP7epNcStRYRKhQJG49wpbpUjd1lUaIxIGjNbcveNfU1HLQB_hdfMbzF4S8UF9Q1oFJghOJ3djGFBFq2zfLYP6rjhricLehCJAIBQDer38H3oY7tn7E1OKri8jiuwySVL2AMEKmM8CpDJD-JWC4S4vQ; SonarrAuth=CfDJ8AVg3zwJVexOvilR_7UVRSdSwMWN6jAp0-VdhUYrgwUNpRBFlMuIuUhX0JFilV1zmPCyKUqnBINK_EZBkJz3Q-4Et69mmkS1Np7lqJ2oWP511bmT44RfrHuBbab4DtIGbx1wp22o8oXYaj7tFKsQAqcx6n_60ZWCeAwCBWZahY16U4f8JtmCGiuV0Sz-j7-s3BeclMIt_tBEsMp47PgBebpQgYPuY6HqIYj301uOlJZ0wbze1sUX-lVH1voPgVp3_KGs9XmsbsgSTQzqzHErk2eDmclbCbcX2gN-WYIkVwtqMA_ZJdpBaB1dX9_Ens3ZTPwcvGqi2Ia5gd_T0-Y3TnxBIkHkbpZpKYXpHGWnqpOwtplPI0Vc0vFgltMh2ER0EHQrsPEr40fNHOYRPBeNUeUP_MAVi7khrIy1RZEwgXGB56TGfckvPYHPXMAZsg4mKA; LidarrAuth=CfDJ8J2XwG9AAi9Fl5armzDjCibcfM39krrIXUAfUNpzvLudDGonGNncVds31TRdcmtaq3mXXco2fgJscjrhxHFcY5rzDMDIc32aEbcCKwZ7ToxlMMJ5wgkVda8CjmymR6HdAxH1UUAW6ig144biQZ585RV5hfddipx0a1JlH50582dk8vjYkZla4KS5QD8FGPJxs5gJ6eUNU0r32R21-zoygUnmfnnAxKg9TyOMKcj7JT-inLGxW2WGXqgWJc4o98YB6VL4dgRC-N4pm4ltBD0AZPH8-HdR4V6YrMkMvkMH52EfWMlyggIpQUTRyBn8hpn0UMyJlI4g6tSOUR87JDQCCi4Zxy1eQLldOx6uD-AUQtdKRkpBpdYk4no6LQ0kB0dmwZyiF590uSoUMw1HAZDVwdFQmtAl4LYTSjJDujAzkFBe3ya09R2dFFPnw2W7bgCc8g; ProwlarrAuth=CfDJ8GfoA3QImtVFgUmndY0kENHu0EfHMkTa8xPbo8i3gelJ_d7FUb5X4yTFqDMCt-ND47j1mWOpdbBideCxbZIpiwlsJDPrS0z2h4m1K-6ROofNCXK8AjRu3TnDIV5jOPqopAC_26ZCyUGbCQiVHgxdiuRox7dlNBegxTFncsmBTQtKrOyHLGJ4CwPPxo8FDEBbh9knUnIfxmhhwpG-hkFA6JLbeBdRvQNApggtnl1JKs5K2tUmJoqmr0x3iP4Pwex49P6eDCZC4iQcOrXXQHi5Asjr6eJAhTe4sjcZSFjUrdvrnWpuo2SbJACDBkNu3VclRSvFA_iP1Obs-5VY9UQpBog8Og5PLM8c31hPjutsjgeYADQf3oCUOPaxUD3HNYiH5pOfmgavh-Ssp_YZe-t8vCwn0HZN31-hjiVlo-2L9u8pL2CEmDCus86rKFcUyKs5sg' \
  -H 'Origin: http://192.168.24.207:8096' \
  -H 'User-Agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36' \
  --data-raw '{"ServerName":"localhost","UICulture":"en-US","MetadataCountryCode":"US","PreferredMetadataLanguage":"en"}' \
  --insecure
  
  curl --url 'http://localhost:8096/Startup/User' \
  -H 'Accept: */*' \
  -H 'Accept-Language: en-AU,en-US;q=0.9,en;q=0.8,es;q=0.7' \
  -H 'Authorization: MediaBrowser Client="Jellyfin%20Web", Device="Chrome", DeviceId="TW96aWxsYS81LjAgKFdpbmRvd3MgTlQgMTAuMDsgV2luNjQ7IHg2NCkgQXBwbGVXZWJLaXQvNTM3LjM2IChLSFRNTCwgbGlrZSBHZWNrbykgQ2hyb21lLzE1OS4wLjAuMCBTYWZhcmkvNTM3LjM2fDE3OTgxODA3NDQ3NjY1", Version="12.4.0"' \
  -H 'Connection: keep-alive' \
  -H 'Content-Type: application/json' \
  -b 'RadarrAuth=CfDJ8BQwEid8hQ9KsTpfUXxsar95WO7hWhtTpvlH_upC0h1ibJCvOHTQ16C1EbSOcn_244wmCeioieUNkbeLTKFvRCt8_Mz-qgz__fTWivcoJmic6PjxR_n-BNQzpmkPcSGHnNhmgODwLa05XPjwQmhouwKbfMcgmprBmC_hnhgmsRjfxQyhibqapJHgfJ4HP9VBhfqcDTE5nBILosvcuTiV5T8bryzysFpqVJA9Pc5fWdQsRcd4r8F954UTGH-86Ix7uSlDiAlm0Ps5_Yv5083JpkNItyKaJ9qHbrLh8p79nx7KP7epNcStRYRKhQJG49wpbpUjd1lUaIxIGjNbcveNfU1HLQB_hdfMbzF4S8UF9Q1oFJghOJ3djGFBFq2zfLYP6rjhricLehCJAIBQDer38H3oY7tn7E1OKri8jiuwySVL2AMEKmM8CpDJD-JWC4S4vQ; SonarrAuth=CfDJ8AVg3zwJVexOvilR_7UVRSdSwMWN6jAp0-VdhUYrgwUNpRBFlMuIuUhX0JFilV1zmPCyKUqnBINK_EZBkJz3Q-4Et69mmkS1Np7lqJ2oWP511bmT44RfrHuBbab4DtIGbx1wp22o8oXYaj7tFKsQAqcx6n_60ZWCeAwCBWZahY16U4f8JtmCGiuV0Sz-j7-s3BeclMIt_tBEsMp47PgBebpQgYPuY6HqIYj301uOlJZ0wbze1sUX-lVH1voPgVp3_KGs9XmsbsgSTQzqzHErk2eDmclbCbcX2gN-WYIkVwtqMA_ZJdpBaB1dX9_Ens3ZTPwcvGqi2Ia5gd_T0-Y3TnxBIkHkbpZpKYXpHGWnqpOwtplPI0Vc0vFgltMh2ER0EHQrsPEr40fNHOYRPBeNUeUP_MAVi7khrIy1RZEwgXGB56TGfckvPYHPXMAZsg4mKA; LidarrAuth=CfDJ8J2XwG9AAi9Fl5armzDjCibcfM39krrIXUAfUNpzvLudDGonGNncVds31TRdcmtaq3mXXco2fgJscjrhxHFcY5rzDMDIc32aEbcCKwZ7ToxlMMJ5wgkVda8CjmymR6HdAxH1UUAW6ig144biQZ585RV5hfddipx0a1JlH50582dk8vjYkZla4KS5QD8FGPJxs5gJ6eUNU0r32R21-zoygUnmfnnAxKg9TyOMKcj7JT-inLGxW2WGXqgWJc4o98YB6VL4dgRC-N4pm4ltBD0AZPH8-HdR4V6YrMkMvkMH52EfWMlyggIpQUTRyBn8hpn0UMyJlI4g6tSOUR87JDQCCi4Zxy1eQLldOx6uD-AUQtdKRkpBpdYk4no6LQ0kB0dmwZyiF590uSoUMw1HAZDVwdFQmtAl4LYTSjJDujAzkFBe3ya09R2dFFPnw2W7bgCc8g; ProwlarrAuth=CfDJ8GfoA3QImtVFgUmndY0kENHu0EfHMkTa8xPbo8i3gelJ_d7FUb5X4yTFqDMCt-ND47j1mWOpdbBideCxbZIpiwlsJDPrS0z2h4m1K-6ROofNCXK8AjRu3TnDIV5jOPqopAC_26ZCyUGbCQiVHgxdiuRox7dlNBegxTFncsmBTQtKrOyHLGJ4CwPPxo8FDEBbh9knUnIfxmhhwpG-hkFA6JLbeBdRvQNApggtnl1JKs5K2tUmJoqmr0x3iP4Pwex49P6eDCZC4iQcOrXXQHi5Asjr6eJAhTe4sjcZSFjUrdvrnWpuo2SbJACDBkNu3VclRSvFA_iP1Obs-5VY9UQpBog8Og5PLM8c31hPjutsjgeYADQf3oCUOPaxUD3HNYiH5pOfmgavh-Ssp_YZe-t8vCwn0HZN31-hjiVlo-2L9u8pL2CEmDCus86rKFcUyKs5sg' \
  -H 'Origin: http://192.168.24.207:8096' \
  -H 'User-Agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36' \
  --data-raw '{"Name":"jellyfin","Password":"jellyfin"}' \
  --insecure