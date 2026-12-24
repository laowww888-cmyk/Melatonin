#!/bin/bash
set -euo pipefail
export HOMEBREW_NO_AUTO_UPDATE=1
export HOMEBREW_NO_INSTALLED_DEPENDENTS_CHECK=1
export THEOS="$PWD/.ci-tools/theos"
for formula in make automake gnu-sed libmd gpatch libplist dpkg libarchive openssl@3 zstd gnu-tar; do
  if ! brew list --versions "$formula" >/dev/null 2>&1; then
    brew install --ignore-dependencies "$formula"
  fi
done
export PATH="$(brew --prefix make)/libexec/gnubin:$PATH"
mkdir -p .ci-tools
git clone --depth 1 --branch v2.1.5-procursus8 https://github.com/ProcursusTeam/ldid .ci-tools/ldid
make -C .ci-tools/ldid LIBCRYPTO_INCLUDES="-I$(brew --prefix openssl@3)/include" LIBCRYPTO_LIBS="-L$(brew --prefix openssl@3)/lib -lcrypto"
export PATH="$PWD/.ci-tools/ldid:$PATH"
xcodebuild -version
uname -m
bash .github/scripts/dependencies.sh
git clone --depth 1 https://github.com/CRKatri/trustcache .ci-tools/trustcache
CFLAGS="-I$(brew --prefix openssl@3)/include" LDFLAGS="-L$(brew --prefix openssl@3)/lib" make -C .ci-tools/trustcache OPENSSL=1
export PATH="$PWD/.ci-tools/trustcache:$PATH"
if [ "$(uname -m)" = x86_64 ]; then cp "$(brew --prefix gnu-tar)/bin/gtar" BaseBin/tar; fi
chmod +x BaseBin/tar
make -C BaseBin -j$(sysctl -n hw.logicalcpu) NIGHTLY=1
make -C Packages -j$(sysctl -n hw.logicalcpu)
make -C RootHideManagerApp package FINALPACKAGE=1
cp RootHideManagerApp/packages/*.deb Application/Dopamine/Resources/roothideapp.deb
make -C Application NIGHTLY=1 COMMIT_HASH="$(git rev-parse HEAD)"
python3 .github/scripts/verify_tipa.py
mv Application/Dopamine-roothide-*.tipa Application/Melatonin.tipa
