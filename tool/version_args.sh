#!/usr/bin/env bash
# Argumentos de versão para `flutter build`, um por linha.
#
# O número é a quantidade de commits: sobe a cada publicação e é igual no
# site e no APK do mesmo commit. Precisa do histórico completo
# (fetch-depth: 0 no checkout).
set -euo pipefail

if [ "$(git rev-parse --is-shallow-repository)" = "true" ]; then
  echo "Histórico incompleto: use fetch-depth: 0 no checkout." >&2
  exit 1
fi

count=$(git rev-list --count HEAD)
date=$(TZ=America/Sao_Paulo git log -1 --format=%cd \
  --date=format-local:'%d/%m/%Y %H:%M')

printf '%s\n' \
  "--build-name=1.0.$count" \
  "--build-number=$count" \
  "--dart-define=APP_VERSION=1.0.$count" \
  "--dart-define=APP_DATE=$date"
