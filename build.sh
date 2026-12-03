#!/usr/bin/env bash
# Gera build/HordaRPG.apk a partir de game/ (Linux, macOS, WSL ou Termux).
#
#   ./build.sh                          -> build/HordaRPG.apk
#   COPY_APK_TO=/algum/lugar ./build.sh -> também copia o APK para essa pasta
#   KEYSTORE=minha.jks KS_PASS=senha KS_ALIAS=alias ./build.sh -> assina com sua chave
#
# Requisitos: python3, java (keytool), apksigner e zipalign (Android SDK build-tools),
# curl ou wget (para baixar o LÖVE 11.5 na primeira vez).
set -euo pipefail
cd "$(dirname "$0")"

LOVE_APK=tools/love-11.5-android.apk
LOVE_URL=https://github.com/love2d/love/releases/download/11.5/love-11.5-android.apk
LOVE_SHA256=10a804f84da2cbe1b9c65736bcae0572accc1c7ded46b132c2de73d7e35b1f00
KEYSTORE=${KEYSTORE:-hordarpg.keystore}
KS_PASS=${KS_PASS:-hordarpg}
KS_ALIAS=${KS_ALIAS:-hordarpg}

die() { echo "ERRO: $*" >&2; exit 1; }

# procura uma ferramenta no PATH ou nas build-tools do Android SDK
find_tool() {
  local name=$1
  if command -v "$name" >/dev/null 2>&1; then command -v "$name"; return; fi
  for sdk in "${ANDROID_HOME:-}" "${ANDROID_SDK_ROOT:-}" "$HOME/Android/Sdk" "$HOME/Library/Android/sdk" /usr/lib/android-sdk; do
    [ -n "$sdk" ] && [ -d "$sdk/build-tools" ] || continue
    local f
    f=$(ls -d "$sdk"/build-tools/*/"$name" 2>/dev/null | sort -V | tail -1)
    [ -n "$f" ] && { echo "$f"; return; }
  done
  return 1
}

sha256() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | cut -d' ' -f1
  else shasum -a 256 "$1" | cut -d' ' -f1; fi
}

command -v python3 >/dev/null || die "python3 não encontrado"
command -v keytool >/dev/null || die "keytool não encontrado (instale um JDK)"
ZIPALIGN=$(find_tool zipalign) || die "zipalign não encontrado (instale Android SDK build-tools ou defina ANDROID_HOME)"
APKSIGNER=$(find_tool apksigner) || die "apksigner não encontrado (instale Android SDK build-tools ou defina ANDROID_HOME)"

# 1. LÖVE 11.5 para Android (baixado uma vez)
if [ ! -f "$LOVE_APK" ]; then
  echo "Baixando LÖVE 11.5 para Android..."
  if command -v curl >/dev/null; then curl -fL -o "$LOVE_APK" "$LOVE_URL"
  else wget -O "$LOVE_APK" "$LOVE_URL"; fi
fi
[ "$(sha256 "$LOVE_APK")" = "$LOVE_SHA256" ] || die "checksum do $LOVE_APK não confere (apague-o e rode de novo)"

# 2. empacota o jogo e gera o APK
mkdir -p build
rm -f build/HordaRPG.apk build/unsigned.apk build/aligned.apk
python3 - <<'PY'
import os, zipfile
with zipfile.ZipFile("build/game.love", "w", zipfile.ZIP_DEFLATED) as z:
    for root, _, files in os.walk("game"):
        for f in sorted(files):
            if f.endswith(".lua"):
                p = os.path.join(root, f)
                z.write(p, os.path.relpath(p, "game"))
PY
python3 tools/patch_apk.py "$LOVE_APK" build/game.love tools/icons build/unsigned.apk
"$ZIPALIGN" -f -p 4 build/unsigned.apk build/aligned.apk

# 3. assina (cria uma chave local na primeira vez)
if [ ! -f "$KEYSTORE" ]; then
  echo "Criando chave de assinatura $KEYSTORE (guarde-a para poder atualizar o app)..."
  keytool -genkeypair -keystore "$KEYSTORE" -alias "$KS_ALIAS" -keyalg RSA -keysize 2048 \
    -validity 10000 -storepass "$KS_PASS" -keypass "$KS_PASS" -dname "CN=HordaRPG" </dev/null
fi
"$APKSIGNER" sign --ks "$KEYSTORE" --ks-key-alias "$KS_ALIAS" --ks-pass "pass:$KS_PASS" --key-pass "pass:$KS_PASS" \
  --out build/HordaRPG.apk build/aligned.apk 2>&1 | grep -v "not protected by signature" || true
"$APKSIGNER" verify build/HordaRPG.apk 2>&1 | grep -v "not protected by signature" || true
[ -f build/HordaRPG.apk ] || die "falha ao assinar o APK"
rm -f build/unsigned.apk build/aligned.apk build/HordaRPG.apk.idsig build/game.love
echo "APK pronto: build/HordaRPG.apk"

if [ -n "${COPY_APK_TO:-}" ]; then
  cp build/HordaRPG.apk "$COPY_APK_TO/HordaRPG.apk" && echo "Copiado para $COPY_APK_TO/HordaRPG.apk"
fi
