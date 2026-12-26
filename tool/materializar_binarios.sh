#!/usr/bin/env bash
# Materializa os binários do app a partir dos .b64 versionados.
#
# O repositório público só recebe arquivos UTF-8 (limite do envio),
# então todo binário (áudio, Bíblia, capas, fundo, fontes, ícones do
# launcher e o gradle-wrapper.jar) vai em base64, no molde dos
# prints das novidades (assets/novidades_b64/). Este script é a
# única fonte da materialização: o CI roda ele antes do
# `flutter pub get`, e localmente é só rodar uma vez após clonar:
#
#   bash tool/materializar_binarios.sh
#
# Os arquivos gerados ficam fora do git (ver .gitignore) e o app
# continua lendo os mesmos caminhos de sempre (pubspec.yaml não
# muda). Os .b64 que o app decodifica em tempo de execução
# (oracoes_b64, santos_b64, misterios_b64, novidades_b64) seguem
# embutidos como assets; só os prints das novidades também viram
# .webp em assets/novidades/, como já era.
set -euo pipefail
cd "$(dirname "$0")/.."

# assets/<nome>_b64/<arquivo>.b64 -> assets/<nome>/<arquivo>
for par in audio biblia capas fundo fontes marca; do
  mkdir -p "assets/$par"
  for f in "assets/${par}_b64"/*.b64; do
    [ -e "$f" ] || continue
    base64 -d "$f" > "assets/$par/$(basename "$f" .b64)"
  done
done

# Prints das novidades: assets/novidades_b64/<nome>.b64 ->
# assets/novidades/<nome>.webp (convenção existente).
mkdir -p assets/novidades
for f in assets/novidades_b64/*.b64; do
  [ -e "$f" ] || continue
  base64 -d "$f" > "assets/novidades/$(basename "$f" .b64).webp"
done

# Ícones do launcher: android/app/icon-b64/ -> res/.
for d in mdpi hdpi xhdpi xxhdpi xxxhdpi; do
  mkdir -p "android/app/src/main/res/mipmap-$d"
  base64 -d "android/app/icon-b64/ic_launcher-$d.b64" \
    > "android/app/src/main/res/mipmap-$d/ic_launcher.png"
done
mkdir -p android/app/src/main/res/drawable-nodpi
base64 -d android/app/icon-b64/ic_launcher_foreground.b64 \
  > android/app/src/main/res/drawable-nodpi/ic_launcher_foreground.png

# Gradle wrapper (o .jar é binário; o envio só aceita UTF-8).
base64 -d android/gradle/wrapper/gradle-wrapper.jar.b64 \
  > android/gradle/wrapper/gradle-wrapper.jar
chmod +x android/gradlew

echo "Binários materializados:"
ls -l assets/audio/*.ogg assets/biblia/bpm.json.gz assets/capas/*.webp \
  assets/fundo/* assets/fontes/*.ttf assets/novidades/*.webp \
  android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png \
  android/gradle/wrapper/gradle-wrapper.jar
