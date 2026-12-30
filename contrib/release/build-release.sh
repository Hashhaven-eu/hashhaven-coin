#!/usr/bin/env bash
# Build HashHaven full-node binaries for Linux x86_64 or Windows x64.
# Uses the in-tree depends system so release artifacts are self-contained.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
TARGET="${1:-}"
JOBS="${JOBS:-$(nproc)}"
WITH_GUI="${WITH_GUI:-1}"

usage() {
  echo "Usage: $0 <linux|windows>"
  echo "Environment:"
  echo "  JOBS=N          parallel make jobs (default: nproc)"
  echo "  WITH_GUI=0|1    build Qt wallet when dependencies allow (default: 1)"
  echo "  HOST_CC/HOST_CXX  optional compiler override"
  exit 1
}

if [[ "${TARGET}" != "linux" && "${TARGET}" != "windows" ]]; then
  usage
fi

cd "${ROOT}"

if [[ ! -f depends/Makefile ]]; then
  echo "error: depends/Makefile is missing; the depends system cannot run" >&2
  exit 1
fi

# Prefer GCC 11 on modern Ubuntu so the pinned Boost/Qt/OpenSSL stack still builds.
# Export compilers instead of passing CC= on the make command line: command-line
# CC overrides package makefiles (FreeType needs CC="$(LIBTOOL) --mode=compile ...").
if [[ -z "${HOST_CC:-}" ]] && command -v gcc-11 >/dev/null 2>&1; then
  HOST_CC=gcc-11
  HOST_CXX=g++-11
fi

DEPENDS_ARGS=()
if [[ -n "${HOST_CC:-}" && "${TARGET}" == "linux" ]]; then
  export CC="${HOST_CC}"
  export CXX="${HOST_CXX}"
  # Qt's qmake bootstrap looks up gcc/g++ on PATH, not $CXX.
  GCC11_BIN="${ROOT}/.gcc11-bin"
  mkdir -p "${GCC11_BIN}"
  ln -sfn "$(command -v "${HOST_CC}")" "${GCC11_BIN}/gcc"
  ln -sfn "$(command -v "${HOST_CXX}")" "${GCC11_BIN}/g++"
  ln -sfn "$(command -v "${HOST_CC}")" "${GCC11_BIN}/cc"
  ln -sfn "$(command -v "${HOST_CXX}")" "${GCC11_BIN}/c++"
  export PATH="${GCC11_BIN}:${PATH}"
fi

if [[ "${WITH_GUI}" != "1" ]]; then
  DEPENDS_ARGS+=(NO_QT=1)
fi

if [[ "${TARGET}" == "windows" ]]; then
  HOST=x86_64-w64-mingw32
  if command -v x86_64-w64-mingw32-g++-posix >/dev/null 2>&1; then
    sudo -n update-alternatives --set x86_64-w64-mingw32-gcc /usr/bin/x86_64-w64-mingw32-gcc-posix >/dev/null 2>&1 || true
    sudo -n update-alternatives --set x86_64-w64-mingw32-g++ /usr/bin/x86_64-w64-mingw32-g++-posix >/dev/null 2>&1 || true
  fi
else
  HOST=x86_64-linux-gnu
fi

echo "==> Building depends for ${TARGET} (HOST=${HOST}, WITH_GUI=${WITH_GUI}, JOBS=${JOBS})"
make -C depends -j"${JOBS}" HOST="${HOST}" "${DEPENDS_ARGS[@]}"

if [[ ! -f configure ]]; then
  echo "==> Generating configure"
  ./autogen.sh
fi

CONFIG_SITE="${ROOT}/depends/${HOST}/share/config.site"
if [[ ! -f "${CONFIG_SITE}" ]]; then
  echo "error: missing ${CONFIG_SITE}" >&2
  exit 1
fi

CONFIGURE_ARGS=(
  --prefix=/
  --disable-ccache
  --disable-maintainer-mode
  --disable-dependency-tracking
  --disable-bench
  --disable-tests
  --disable-gui-tests
  --enable-reduce-exports
)

if [[ "${TARGET}" == "windows" ]]; then
  CONFIGURE_ARGS+=(--enable-shared=no)
  EXTRA_LDFLAGS="-static-libstdc++ -static-libgcc"
else
  CONFIGURE_ARGS+=(--enable-glibc-back-compat)
  EXTRA_LDFLAGS="-static-libstdc++"
fi

if [[ "${WITH_GUI}" != "1" ]]; then
  CONFIGURE_ARGS+=(--with-gui=no)
fi

echo "==> Configuring ${TARGET}"
make clean >/dev/null 2>&1 || true
CONFIG_SITE="${CONFIG_SITE}" ./configure "${CONFIGURE_ARGS[@]}" \
  CFLAGS="-O2" CXXFLAGS="-O2" LDFLAGS="${EXTRA_LDFLAGS}"

echo "==> Building ${TARGET}"
make -j"${JOBS}"

echo "==> Build finished for ${TARGET}"
ls -lh src/neuraid src/neurai-cli src/neurai-tx 2>/dev/null || true
ls -lh src/neuraid.exe src/neurai-cli.exe src/neurai-tx.exe 2>/dev/null || true
ls -lh src/qt/neurai-qt src/qt/neurai-qt.exe 2>/dev/null || true
