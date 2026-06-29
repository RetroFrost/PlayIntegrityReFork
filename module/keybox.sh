#!/system/bin/sh
# keybox.sh: Fetch a valid keybox for Tricky Store to pass STRONG integrity
# by RetroFrost

if [ "$USER" != "root" -a "$(whoami 2>/dev/null)" != "root" ]; then
  echo "keybox: need root permissions"; exit 1;
fi;

case "$0" in
  *.sh) DIR="$0";;
  *) DIR="$(lsof -p $$ 2>/dev/null | grep -o '/.*keybox.sh$')";;
esac;
DIR=$(dirname "$(readlink -f "$DIR")");
cd "$DIR";

find_busybox() {
  [ -n "$BUSYBOX" ] && return 0;
  local path;
  for path in /data/adb/modules/busybox-ndk/system/*/busybox /data/adb/magisk/busybox /data/adb/ksu/bin/busybox /data/adb/ap/bin/busybox; do
    if [ -f "$path" ]; then
      BUSYBOX="$path";
      return 0;
    fi;
  done;
  return 1;
}

if ! which wget >/dev/null || grep -q "wget-curl" $(which wget); then
  if find_busybox; then
    wget() { $BUSYBOX wget "$@"; }
  fi;
fi;

TS_DIR=/data/adb/tricky_store
if [ ! -d "$TS_DIR" ]; then
  echo "Error: Tricky Store not found at $TS_DIR";
  echo "Please install Tricky Store to use this feature.";
  exit 1;
fi;

# Default community source (MeowDump/Integrity-Box)
SOURCE="${1:-https://raw.githubusercontent.com/MeowDump/Integrity-Box/main/files/keybox.xml}"

echo "Fetching keybox.xml from: $SOURCE";
wget -q -O "$TS_DIR/keybox.xml" "$SOURCE" --no-check-certificate;

if [ $? -eq 0 ]; then
  echo "Success! keybox.xml has been updated in $TS_DIR";
  chmod 644 "$TS_DIR/keybox.xml";
  if [ -f "./killpi.sh" ]; then
    echo "Restarting Play Integrity processes...";
    sh ./killpi.sh >/dev/null 2>&1;
  fi;
  echo "Done!";
else
  echo "Error: Failed to download keybox.xml. Check your connection or the source URL.";
  exit 1;
fi;
