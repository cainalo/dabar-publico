#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p "assets/audio" && base64 -d "assets/audio_b64/abrir_area.ogg.b64" > "assets/audio/abrir_area.ogg"
mkdir -p "assets/audio" && base64 -d "assets/audio_b64/confirmar.ogg.b64" > "assets/audio/confirmar.ogg"
mkdir -p "assets/audio" && base64 -d "assets/audio_b64/recolhimento.ogg.b64" > "assets/audio/recolhimento.ogg"
mkdir -p "assets/audio" && base64 -d "assets/audio_b64/trilha_home.ogg.b64" > "assets/audio/trilha_home.ogg"
mkdir -p "assets/audio" && base64 -d "assets/audio_b64/vitoria.ogg.b64" > "assets/audio/vitoria.ogg"
mkdir -p "assets/audio" && base64 -d "assets/audio_b64/votar.ogg.b64" > "assets/audio/votar.ogg"
mkdir -p "assets/biblia" && base64 -d "assets/biblia_b64/bpm.json.gz.b64" > "assets/biblia/bpm.json.gz"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/advento.webp.b64" > "assets/capas/advento.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/album.webp.b64" > "assets/capas/album.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/desafio.webp.b64" > "assets/capas/desafio.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/festival.webp.b64" > "assets/capas/festival.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/home.webp.b64" > "assets/capas/home.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/mural.webp.b64" > "assets/capas/mural.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/natal.webp.b64" > "assets/capas/natal.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/pascoa.webp.b64" > "assets/capas/pascoa.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/pentecostes.webp.b64" > "assets/capas/pentecostes.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/preparacao.webp.b64" > "assets/capas/preparacao.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/quaresma.webp.b64" > "assets/capas/quaresma.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/sala.webp.b64" > "assets/capas/sala.webp"
mkdir -p "assets/fundo" && base64 -d "assets/fundo_b64/aparecida.png.b64" > "assets/fundo/aparecida.png"
mkdir -p "assets/fundo" && base64 -d "assets/fundo_b64/caverna.webp.b64" > "assets/fundo/caverna.webp"
mkdir -p "assets/intencoes" && base64 -d "assets/intencoes_b64/almas.webp.b64" > "assets/intencoes/almas.webp"
mkdir -p "assets/intencoes" && base64 -d "assets/intencoes_b64/comunidade.webp.b64" > "assets/intencoes/comunidade.webp"
mkdir -p "assets/intencoes" && base64 -d "assets/intencoes_b64/familia.webp.b64" > "assets/intencoes/familia.webp"
mkdir -p "assets/intencoes" && base64 -d "assets/intencoes_b64/fe.webp.b64" > "assets/intencoes/fe.webp"
mkdir -p "assets/intencoes" && base64 -d "assets/intencoes_b64/gratidao.webp.b64" > "assets/intencoes/gratidao.webp"
mkdir -p "assets/intencoes" && base64 -d "assets/intencoes_b64/paz-protecao.webp.b64" > "assets/intencoes/paz-protecao.webp"
mkdir -p "assets/intencoes" && base64 -d "assets/intencoes_b64/saude.webp.b64" > "assets/intencoes/saude.webp"
mkdir -p "assets/intencoes" && base64 -d "assets/intencoes_b64/trabalho-estudos.webp.b64" > "assets/intencoes/trabalho-estudos.webp"
mkdir -p "assets/marca" && base64 -d "assets/marca_b64/logo-vld.png.b64" > "assets/marca/logo-vld.png"
mkdir -p "assets/fontes" && base64 -d "assets/fontes_b64/NotoSerif-Bold.ttf.b64" > "assets/fontes/NotoSerif-Bold.ttf"
mkdir -p "assets/fontes" && base64 -d "assets/fontes_b64/NotoSerif-BoldItalic.ttf.b64" > "assets/fontes/NotoSerif-BoldItalic.ttf"
mkdir -p assets/avatares
for f in assets/avatares_b64/*.b64; do [ -e "$f" ] || continue; base64 -d "$f" > "assets/avatares/$(basename "$f" .b64)"; done
mkdir -p assets/audio/oracoes
for f in assets/audio/oracoes_b64/*.b64; do [ -e "$f" ] || continue; base64 -d "$f" > "assets/audio/oracoes/$(basename "$f" .b64)"; done
mkdir -p assets/fundo && base64 -d "assets/fundo_b64/vitral-vld.jpg.b64" > "assets/fundo/vitral-vld.jpg"
mkdir -p assets/novidades
for f in assets/novidades_b64/*.b64; do [ -e "$f" ] || continue; base64 -d "$f" > "assets/novidades/$(basename "$f" .b64).webp"; done
for d in mdpi hdpi xhdpi xxhdpi xxxhdpi; do mkdir -p "android/app/src/main/res/mipmap-$d"; base64 -d "android/app/icon-b64/ic_launcher-$d.b64" > "android/app/src/main/res/mipmap-$d/ic_launcher.png"; done
mkdir -p android/app/src/main/res/drawable-nodpi
base64 -d android/app/icon-b64/ic_launcher_foreground.b64 > android/app/src/main/res/drawable-nodpi/ic_launcher_foreground.png
base64 -d android/gradle/wrapper/gradle-wrapper.jar.b64 > android/gradle/wrapper/gradle-wrapper.jar
chmod +x android/gradlew
echo "Binarios materializados."
