#!/usr/bin/env bash
# Baut eine Test-APK und legt sie unter einem eindeutigen Namen ab
# (Freigabe S3, Punkt 4). Paket-ID und Build-Konfiguration bleiben unverändert.
#
# Aufruf im Projektverzeichnis:   bash tool/release/build_test_apk.sh <Stand>
# Beispiel:                       bash tool/release/build_test_apk.sh S3
#
# Ergebnis: dist/apk/mein-lebensplan_<Version>_<Stand>_<Datum>_<Commit>.apk
#           plus .sha256 mit der Prüfsumme. dist/ ist nicht versioniert.
set -euo pipefail

label="${1:?Bitte den Stand angeben, z. B. S3}"
version="$(sed -n 's/^version: *//p' pubspec.yaml | tr -d '\r')"
commit="$(git rev-parse --short HEAD)"
dirty=""
if [ -n "$(git status --porcelain)" ]; then
  dirty="-dirty"
  echo "Hinweis: Arbeitsstand enthält nicht committete Änderungen (${dirty})." >&2
fi
date="$(date +%Y-%m-%d)"

flutter build apk --release

mkdir -p dist/apk
name="mein-lebensplan_${version}_${label}_${date}_${commit}${dirty}.apk"
cp build/app/outputs/flutter-apk/app-release.apk "dist/apk/${name}"
(cd dist/apk && sha256sum "${name}" > "${name}.sha256")
echo "Abgelegt: dist/apk/${name}"
cat "dist/apk/${name}.sha256"
