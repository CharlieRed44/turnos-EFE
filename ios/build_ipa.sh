#!/bin/bash
# Genera Turnos.ipa firmada con tu certificado de desarrollador.
# Uso:  ./build_ipa.sh TU_TEAM_ID
# Requiere: macOS con Xcode, sesión iniciada con tu Apple ID en Xcode > Settings > Accounts,
#           y XcodeGen (brew install xcodegen).
set -euo pipefail
TEAM="${1:?Indica tu Team ID (10 caracteres, lo ves en developer.apple.com > Membership)}"
cd "$(dirname "$0")"

command -v xcodegen >/dev/null || { echo "Instala XcodeGen: brew install xcodegen"; exit 1; }
xcodegen generate

rm -rf build
xcodebuild -project TurnosEFE.xcodeproj -scheme Turnos -configuration Release \
  -destination 'generic/platform=iOS' -archivePath build/Turnos.xcarchive \
  DEVELOPMENT_TEAM="$TEAM" -allowProvisioningUpdates archive

sed "s/TU_TEAM_ID/$TEAM/" ExportOptions.plist > build/ExportOptions.plist
xcodebuild -exportArchive -archivePath build/Turnos.xcarchive -exportPath build \
  -exportOptionsPlist build/ExportOptions.plist -allowProvisioningUpdates

echo ""
echo "Listo: $(pwd)/build/Turnos.ipa"
echo "Instálala con Xcode > Window > Devices and Simulators (botón +) o con Apple Configurator."
