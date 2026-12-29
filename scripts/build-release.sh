#!/usr/bin/env bash
# Build client + server release zips from this Prism instance folder.
# Usage: scripts/build-release.sh [version]   (default: latest git tag, else 'dev')
# Output: dist/aeronautic-<version>-client.zip
#         dist/aeronautic-<version>-server.zip
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="${1:-$(git -C "$ROOT" describe --tags --abbrev=0 2>/dev/null || echo dev)}"
DIST="$ROOT/dist"
MC="$ROOT/minecraft"

NEOFORGE_VERSION="$(jq -r '.components[] | select(.uid=="net.neoforged") | .version' "$ROOT/mmc-pack.json")"
MC_VERSION="$(jq -r '.components[] | select(.uid=="net.minecraft") | .version' "$ROOT/mmc-pack.json")"
echo "Building aeronautic $VERSION (MC $MC_VERSION, NeoForge $NEOFORGE_VERSION)"

CLIENT_DIR="$DIST/client"
SERVER_DIR="$DIST/server"
rm -rf "$DIST"
mkdir -p "$CLIENT_DIR/minecraft" "$SERVER_DIR/minecraft"

# ---- shared content (client + server) ----
for dest in "$CLIENT_DIR" "$SERVER_DIR"; do
  cp "$ROOT/instance.cfg" "$ROOT/mmc-pack.json" "$dest/"
  for d in config kubejs data defaultconfigs coremods server-resource-packs resourcepacks tacz; do
    [ -d "$MC/$d" ] && cp -a "$MC/$d" "$dest/minecraft/"
  done
done
cp "$ROOT"/exec-*.png "$CLIENT_DIR/" 2>/dev/null || true

# ---- client mods: everything ----
mkdir -p "$CLIENT_DIR/minecraft/mods"
find "$MC/mods" -maxdepth 1 -name '*.jar' ! -name '*.original' \
  -exec cp {} "$CLIENT_DIR/minecraft/mods/" \;

# ---- server mods: everything minus client-only ----
mkdir -p "$SERVER_DIR/minecraft/mods"
EXCLUDE="$ROOT/scripts/server-exclude.txt"
total=0; kept=0
while IFS= read -r jar; do
  total=$((total+1))
  base="$(basename "$jar")"
  grep -qxF "$base" "$EXCLUDE" && continue
  cp "$jar" "$SERVER_DIR/minecraft/mods/"
  kept=$((kept+1))
done < <(find "$MC/mods" -maxdepth 1 -name '*.jar' ! -name '*.original')
echo "server mods: $kept kept, $((total-kept)) client-only excluded (of $total)"

# ---- server extras ----
printf 'eula=true\n' > "$SERVER_DIR/eula.txt"
cat > "$SERVER_DIR/server.properties" <<EOF
# aeronautic $MC_VERSION dedicated server defaults
online-mode=true
view-distance=10
simulation-distance=10
EOF

cat > "$SERVER_DIR/start-server.sh" <<EOF
#!/usr/bin/env bash
# aeronautic $MC_VERSION dedicated server launcher (NeoForge $NEOFORGE_VERSION)
set -euo pipefail
cd "\$(dirname "\$0")"

NEOFORGE_VER="$NEOFORGE_VERSION"
INSTALLER="neoforge-\${NEOFORGE_VER}-installer.jar"

if [ ! -d libraries ]; then
  echo "First run: installing NeoForge server files (needs network)..."
  java -jar "\$INSTALLER" --installServer
fi

echo "eula=true" > eula.txt

SERVER_JAR="\$(find . -maxdepth 1 -name 'neoforge-*-server.jar' | head -n1)"
if [ -z "\$SERVER_JAR" ]; then
  SERVER_JAR="\$(find libraries -name 'neoforge-*-server.jar' | head -n1)"
fi

JVM_ARGS="-Xms4G -Xmx8G -XX:+UseZGC -XX:+ZGenerational"
exec java \$JVM_ARGS -jar "\$SERVER_JAR" nogui
EOF
chmod +x "$SERVER_DIR/start-server.sh"

# Self-contained server: ship the NeoForge installer.
curl -fL --retry 3 -o "$SERVER_DIR/neoforge-${NEOFORGE_VERSION}-installer.jar" \
  "https://maven.neoforged.net/releases/net/neoforged/neoforge/${NEOFORGE_VERSION}/neoforge-${NEOFORGE_VERSION}-installer.jar"

# ---- zip ----
( cd "$CLIENT_DIR" && zip -qr9 "../aeronautic-${VERSION}-client.zip" . )
( cd "$SERVER_DIR" && zip -qr9 "../aeronautic-${VERSION}-server.zip" . )

echo "Built:"
ls -lh "$DIST"/*.zip
