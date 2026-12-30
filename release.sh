#!/bin/sh
# Puts a new version here: sh release.sh 0.9.6 path/to/zapwave-tv.apk "What changed"
# Commit and push afterwards. The app reads latest.json, then downloads from app/<version>/.
set -e
echo "$1" | grep -Eq '^[0-9]+(\.[0-9]+){1,3}$' || { echo "Give a version such as 0.9.6"; exit 1; }
cd "$(dirname "$0")"; old=$(sed -n 's/.*"version": *"\([0-9.]*\)".*/\1/p' latest.json 2>/dev/null || true)
mkdir -p "app/$1"; cp "$2" "app/$1/zapwave-tv.apk"; cp "$2" zapwave-tv.apk
# The previous version stays for people who are downloading it right now. Older ones go.
for d in app/*/; do v=$(basename "$d"); [ "$v" = "$1" ] || [ "$v" = "$old" ] || rm -r "$d"; done
python3 - "$1" "$3" <<'P'
import hashlib,json,os,sys
b=open('zapwave-tv.apk','rb').read()
json.dump({'version':sys.argv[1],'notes':sys.argv[2],'size':len(b),'sha256':hashlib.sha256(b).hexdigest()},open('latest.json','w'),indent=2)
P
cat latest.json
