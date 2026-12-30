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
mkdir -p assets/audio/leituras
for f in assets/audio/leituras_b64/*.b64; do [ -e "$f" ] || continue; base64 -d "$f" > "assets/audio/leituras/$(basename "$f" .b64).ogg"; done
mkdir -p assets/fundo && base64 -d "assets/fundo_b64/vitral-vld.jpg.b64" > "assets/fundo/vitral-vld.jpg"
mkdir -p assets/novidades
for f in assets/novidades_b64/*.b64; do [ -e "$f" ] || continue; base64 -d "$f" > "assets/novidades/$(basename "$f" .b64).webp"; done
for d in mdpi hdpi xhdpi xxhdpi xxxhdpi; do mkdir -p "android/app/src/main/res/mipmap-$d"; base64 -d "android/app/icon-b64/ic_launcher-$d.b64" > "android/app/src/main/res/mipmap-$d/ic_launcher.png"; done
mkdir -p android/app/src/main/res/drawable-nodpi
base64 -d android/app/icon-b64/ic_launcher_foreground.b64 > android/app/src/main/res/drawable-nodpi/ic_launcher_foreground.png
base64 -d android/gradle/wrapper/gradle-wrapper.jar.b64 > android/gradle/wrapper/gradle-wrapper.jar
chmod +x android/gradlew
echo "Binarios materializados."
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/capa-2026-12-21-60-anos-do-caminho.webp.b64" > "assets/capas/capa-2026-12-21-60-anos-do-caminho.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/capa-2026-12-21-comeca-o-dia-escutando.webp.b64" > "assets/capas/capa-2026-12-21-comeca-o-dia-escutando.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/capa-2026-12-21-dabar-nao-e-so-palavra.webp.b64" > "assets/capas/capa-2026-12-21-dabar-nao-e-so-palavra.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/capa-2026-12-21-exame-de-consciencia-da-noite.webp.b64" > "assets/capas/capa-2026-12-21-exame-de-consciencia-da-noite.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/capa-2026-12-21-maria-guardava-no-coracao.webp.b64" > "assets/capas/capa-2026-12-21-maria-guardava-no-coracao.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/capa-2026-12-21-no-principio-era-a-palavra.webp.b64" > "assets/capas/capa-2026-12-21-no-principio-era-a-palavra.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/capa-2026-12-21-palomeras-altas-onde-tudo-comecou.webp.b64" > "assets/capas/capa-2026-12-21-palomeras-altas-onde-tudo-comecou.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/capa-2026-12-21-por-que-natal-25-de-dezembro.webp.b64" > "assets/capas/capa-2026-12-21-por-que-natal-25-de-dezembro.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/capa-2026-12-21-primeiros-cristaos.webp.b64" > "assets/capas/capa-2026-12-21-primeiros-cristaos.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/capa-a-luz-brilha-nas-trevas.webp.b64" > "assets/capas/capa-a-luz-brilha-nas-trevas.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/capa-as-armas-sao-simples.webp.b64" > "assets/capas/capa-as-armas-sao-simples.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/capa-de-greccio-para-o-mundo.webp.b64" > "assets/capas/capa-de-greccio-para-o-mundo.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/capa-kalenda-e-urbi-et-orbi-natal-2026.webp.b64" > "assets/capas/capa-kalenda-e-urbi-et-orbi-natal-2026.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/capa-o-tripe-do-caminho.webp.b64" > "assets/capas/capa-o-tripe-do-caminho.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/capa-presepio-nasceu-numa-gruta.webp.b64" > "assets/capas/capa-presepio-nasceu-numa-gruta.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/capa-que-esta-paz-do-natal-cresca.webp.b64" > "assets/capas/capa-que-esta-paz-do-natal-cresca.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/capa-tres-perguntas-exame-de-consciencia.webp.b64" > "assets/capas/capa-tres-perguntas-exame-de-consciencia.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/palavra-clara.webp.b64" > "assets/capas/palavra-clara.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/lamparina-escura.webp.b64" > "assets/capas/lamparina-escura.webp"
mkdir -p assets/livros
for f in assets/livros_b64/*.b64; do [ -e "$f" ] || continue; base64 -d "$f" > "assets/livros/$(basename "$f" .b64)"; done
mkdir -p assets/capitulos
for f in assets/capitulos_b64/*.b64; do [ -e "$f" ] || continue; base64 -d "$f" > "assets/capitulos/$(basename "$f" .b64)"; done
# Fundo HQ proprio de cada capitulo (1024x3072, offline).
mkdir -p assets/fundo_capitulos
for f in assets/fundo_capitulos_b64/*.b64; do [ -e "$f" ] || continue; base64 -d "$f" > "assets/fundo_capitulos/$(basename "$f" .b64)"; done
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/post-60-anos-do-caminho.webp.b64" > "assets/capas/post-60-anos-do-caminho.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/post-a-luz-brilha-nas-trevas.webp.b64" > "assets/capas/post-a-luz-brilha-nas-trevas.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/post-as-armas-sao-simples.webp.b64" > "assets/capas/post-as-armas-sao-simples.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/post-comeca-o-dia-escutando.webp.b64" > "assets/capas/post-comeca-o-dia-escutando.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/post-dabar-nao-e-so-palavra.webp.b64" > "assets/capas/post-dabar-nao-e-so-palavra.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/post-de-greccio-para-o-mundo.webp.b64" > "assets/capas/post-de-greccio-para-o-mundo.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/post-exame-de-consciencia-da-noite.webp.b64" > "assets/capas/post-exame-de-consciencia-da-noite.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/post-kalenda-e-urbi-et-orbi-natal-2026.webp.b64" > "assets/capas/post-kalenda-e-urbi-et-orbi-natal-2026.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/post-maria-guardava-no-coracao.webp.b64" > "assets/capas/post-maria-guardava-no-coracao.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/post-no-principio-era-a-palavra.webp.b64" > "assets/capas/post-no-principio-era-a-palavra.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/post-o-tripe-do-caminho.webp.b64" > "assets/capas/post-o-tripe-do-caminho.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/post-palomeras-altas-onde-tudo-comecou.webp.b64" > "assets/capas/post-palomeras-altas-onde-tudo-comecou.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/post-por-que-natal-25-de-dezembro.webp.b64" > "assets/capas/post-por-que-natal-25-de-dezembro.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/post-presepio-nasceu-numa-gruta.webp.b64" > "assets/capas/post-presepio-nasceu-numa-gruta.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/post-primeiros-cristaos.webp.b64" > "assets/capas/post-primeiros-cristaos.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/post-que-esta-paz-do-natal-cresca.webp.b64" > "assets/capas/post-que-esta-paz-do-natal-cresca.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/post-tres-perguntas-exame-de-consciencia.webp.b64" > "assets/capas/post-tres-perguntas-exame-de-consciencia.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/impasto-clara-1.webp.b64" > "assets/capas/impasto-clara-1.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/impasto-azul-1.webp.b64" > "assets/capas/impasto-azul-1.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/impasto-escura-1.webp.b64" > "assets/capas/impasto-escura-1.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/capela-vela.webp.b64" > "assets/capas/capela-vela.webp"
mkdir -p "assets/fundo" && base64 -d "assets/fundo_b64/impasto-fundo.webp.b64" > "assets/fundo/impasto-fundo.webp"
mkdir -p "assets/fundo" && base64 -d "assets/fundo_b64/impasto-longo-amostra-angelus.webp.b64" > "assets/fundo/impasto-longo-amostra-angelus.webp"
mkdir -p assets/titulos
for f in assets/titulos_b64/*.b64; do [ -e "$f" ] || continue; base64 -d "$f" > "assets/titulos/$(basename "$f" .b64)"; done
mkdir -p "assets/audio" && base64 -d "assets/audio_b64/capela-classica-1.ogg.b64" > "assets/audio/capela-classica-1.ogg"
mkdir -p "assets/audio" && base64 -d "assets/audio_b64/capela-classica-2.ogg.b64" > "assets/audio/capela-classica-2.ogg"
mkdir -p "assets/audio" && base64 -d "assets/audio_b64/capela-classica-3.ogg.b64" > "assets/audio/capela-classica-3.ogg"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/secreta-adoracao.webp.b64" > "assets/capas/secreta-adoracao.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/secreta-getsemani.webp.b64" > "assets/capas/secreta-getsemani.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/secreta-cenaculo.webp.b64" > "assets/capas/secreta-cenaculo.webp"
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/secreta-tumulo-vazio.webp.b64" > "assets/capas/secreta-tumulo-vazio.webp"

# Conteúdo: cards reais dos carrosséis do @dabar.catolico.
for d in assets/conteudo_b64/*/; do
  id="$(basename "$d")"
  mkdir -p "assets/conteudo/$id"
  for f in "$d"*.b64; do [ -e "$f" ] || continue; base64 -d "$f" > "assets/conteudo/$id/$(basename "$f" .b64)"; done
done

# Conteúdo: reels reais de 26/12/2026 (vídeo offline + capa 9:16).
# O b64 de cada vídeo passa de 16 MiB (limite do push em lotes),
# então vai partido em video.mp4.b64.parteNN* (pedaços menores,
# bytes idênticos, sem recomprimir); aqui as partes se juntam
# em ordem alfabética e decodam.
for id in 2026-12-26-reel-palavra-do-dia 2026-12-26-reel-santo-estevao 2026-12-26-reel-o-que-e-o-caminho; do
  mkdir -p "assets/conteudo/$id"
  cat "assets/conteudo_b64/$id"/video.mp4.b64.parte* | base64 -d > "assets/conteudo/$id/video.mp4"
  base64 -d "assets/conteudo_b64/$id/capa.webp.b64" > "assets/conteudo/$id/capa.webp"
done

# Conteúdo: pintura interna própria de cada publicação
# (720×900, cena fundindo na própria textura impasto).
mkdir -p assets/conteudo_interna
for f in assets/conteudo_interna_b64/*.b64; do [ -e "$f" ] || continue; base64 -d "$f" > "assets/conteudo_interna/$(basename "$f" .b64)"; done

# CI 1.10.0: nova rodada de verificacao apos falha isolada de teste.
mkdir -p "assets/capas" && base64 -d "assets/capas_b64/fitilho-tecido.webp.b64" > "assets/capas/fitilho-tecido.webp"
