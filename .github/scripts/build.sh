#!/bin/bash
set -euo pipefail
export HOMEBREW_NO_AUTO_UPDATE=1
export HOMEBREW_NO_INSTALL_UPGRADE=1
export HOMEBREW_NO_INSTALLED_DEPENDENTS_CHECK=1
export THEOS="$PWD/.ci-tools/theos"
brew install make ldid-procursus dpkg gnu-sed libarchive openssl@3 zstd gnu-tar
export PATH="$(brew --prefix make)/libexec/gnubin:$PATH"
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
