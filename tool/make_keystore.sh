#!/usr/bin/env bash
# Creates the Play Store upload keystore and android/key.properties.
set -euo pipefail
KS="$HOME/snakes-ladders-release.jks"
ALIAS="snakes"
KT="${JAVA_HOME:-$HOME/Library/Java/JavaVirtualMachines/jdk-17.0.19+10/Contents/Home}/bin/keytool"
[ -x "$KT" ] || KT=keytool
if [ ! -f "$KS" ]; then
  read -r -s -p "Choose a keystore password: " PW; echo
  "$KT" -genkeypair -v -keystore "$KS" -keyalg RSA -keysize 2048 -validity 10000 -alias "$ALIAS" \
    -storepass "$PW" -keypass "$PW" -dname "CN=Snakes and Ladders, OU=Games, O=NextAqua, L=Hyderabad, ST=Telangana, C=IN"
  cat > "$(dirname "$0")/../android/key.properties" <<PROPS
storeFile=$KS
storePassword=$PW
keyAlias=$ALIAS
keyPassword=$PW
PROPS
  echo "Wrote android/key.properties (git-ignored)."
else
  echo "Keystore already exists at $KS"
  read -r -s -p "Keystore password: " PW; echo
fi
echo "Register these fingerprints in Firebase (Project settings → Android app):"
"$KT" -list -v -keystore "$KS" -alias "$ALIAS" -storepass "$PW" | grep -E "SHA1:|SHA256:"
