#!/usr/bin/env bash
# Package HashHaven release archives using the same names as the v1.0.0 Linux drop.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
TARGET="${1:-}"
OUT_DIR="${2:-${ROOT}/release}"

usage() {
  echo "Usage: $0 <linux|windows> [output-dir]"
  exit 1
}

if [[ "${TARGET}" != "linux" && "${TARGET}" != "windows" ]]; then
  usage
fi

cd "${ROOT}"

VERSION="${RELEASE_VERSION:-}"
if [[ -z "${VERSION}" ]]; then
  if git describe --tags --exact-match >/dev/null 2>&1; then
    VERSION="$(git describe --tags --exact-match)"
  else
    VERSION="v$(sed -n 's/^#define CLIENT_VERSION_MAJOR \([0-9]*\)/\1/p' src/config/neurai-config.h 2>/dev/null || true)"
    if [[ -z "${VERSION}" || "${VERSION}" == "v" ]]; then
      VERSION="v1.0.7"
    else
      MINOR="$(sed -n 's/^#define CLIENT_VERSION_MINOR \([0-9]*\)/\1/p' src/config/neurai-config.h)"
      REV="$(sed -n 's/^#define CLIENT_VERSION_REVISION \([0-9]*\)/\1/p' src/config/neurai-config.h)"
      VERSION="${VERSION}.${MINOR}.${REV}"
    fi
  fi
fi
VERSION="${VERSION#hashhaven-}"

STAGE="${ROOT}/stage/${TARGET}"
rm -rf "${STAGE}"
mkdir -p "${STAGE}" "${OUT_DIR}"

copy_bin() {
  local src="$1"
  local dest="$2"
  if [[ -f "${src}" ]]; then
    cp -f "${src}" "${STAGE}/${dest}"
    chmod +x "${STAGE}/${dest}" || true
    return 0
  fi
  return 1
}

README_TXT="${STAGE}/README.txt"
cat > "${README_TXT}" <<EOF
HashHaven Coin (HHV) ${VERSION}

Full-node binaries:
  hashhavend      daemon
  hashhaven-cli   RPC client
  hashhaven-qt    Qt GUI wallet (if included in this archive)
  hashhaven-tx    transaction utility (if included)

Verify downloads with SHA256SUMS from the same GitHub Release.

Linux:
  tar -xzf hashhaven-${VERSION}-linux-x86_64.tar.gz
  ./hashhavend --version
  ./hashhavend -daemon
  ./hashhaven-cli getblockchaininfo

Windows:
  Extract hashhaven-${VERSION}-win64.zip
  hashhavend.exe --version
  hashhaven-qt.exe

Default P2P port: 18767
Default RPC port: 18766
Public seed: hashhaven.eu:18767
Data directory: ~/.neurai (Linux) or %APPDATA%\\Neurai (Windows)
EOF

if [[ "${TARGET}" == "linux" ]]; then
  strip --strip-unneeded src/neuraid src/neurai-cli src/neurai-tx 2>/dev/null || true
  [[ -f src/qt/neurai-qt ]] && strip --strip-unneeded src/qt/neurai-qt || true

  copy_bin src/neuraid hashhavend
  copy_bin src/neurai-cli hashhaven-cli
  copy_bin src/neurai-tx hashhaven-tx || true
  copy_bin src/qt/neurai-qt hashhaven-qt || true

  ARCHIVE="${OUT_DIR}/hashhaven-${VERSION}-linux-x86_64.tar.gz"
  tar -C "${STAGE}" --owner=0 --group=0 -czf "${ARCHIVE}" .
  echo "Wrote ${ARCHIVE}"
else
  STRIP=x86_64-w64-mingw32-strip
  command -v "${STRIP}" >/dev/null 2>&1 || STRIP=strip
  for f in src/neuraid.exe src/neurai-cli.exe src/neurai-tx.exe src/qt/neurai-qt.exe; do
    [[ -f "${f}" ]] && "${STRIP}" --strip-unneeded "${f}" || true
  done

  copy_bin src/neuraid.exe hashhavend.exe
  copy_bin src/neurai-cli.exe hashhaven-cli.exe
  copy_bin src/neurai-tx.exe hashhaven-tx.exe || true
  copy_bin src/qt/neurai-qt.exe hashhaven-qt.exe || true

  # Static depends builds should not need extra DLLs. Copy any that landed next to the binaries.
  shopt -s nullglob
  for dll in src/*.dll src/qt/*.dll; do
    cp -f "${dll}" "${STAGE}/"
  done
  shopt -u nullglob

  ARCHIVE="${OUT_DIR}/hashhaven-${VERSION}-win64.zip"
  rm -f "${ARCHIVE}"
  (cd "${STAGE}" && zip -X -r "${ARCHIVE}" .)
  echo "Wrote ${ARCHIVE}"
fi

ls -lh "${ARCHIVE}"
