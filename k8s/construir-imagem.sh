#!/usr/bin/env bash
# Baixa o CadernoCC na versão fixada e constrói a imagem cadernocc:lab dentro do minikube.
set -euo pipefail

CADERNOCC_REPO="${CADERNOCC_REPO:-https://github.com/bielrodrigues2406/enade-cs-platform.git}"
# Versão usada no trabalho. Troque para testar outra.
CADERNOCC_REF="${CADERNOCC_REF:-3ed57a1f642a22928c44838f63d11f7f1fdffe95}"

pasta="$(mktemp -d)"
trap 'rm -rf "$pasta"' EXIT

git clone --quiet "$CADERNOCC_REPO" "$pasta"
git -C "$pasta" checkout --quiet "$CADERNOCC_REF"
minikube image build -t cadernocc:lab "$pasta"
