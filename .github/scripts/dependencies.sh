#!/bin/bash
set -euo pipefail
mkdir -p .ci-tools

git submodule update --init --recursive

git clone --recursive https://github.com/roothide/theos "$THEOS"
git -C "$THEOS" checkout 9325ccb3cdfe955297d9a6b2c0f3a98752a06aa8
git -C "$THEOS" submodule update --init --recursive
mkdir -p "$THEOS/sdks"
curl --fail --location --retry 3 https://github.com/theos/sdks/releases/latest/download/iPhoneOS16.5.sdk.tar.xz -o .ci-tools/sdk.tar.xz
tar -xJf .ci-tools/sdk.tar.xz -C "$THEOS/sdks"
