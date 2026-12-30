#!/usr/bin/env python3
"""Gera as gravações Serena/Forte de leitura corrida.

Entrada: `.tmp-voz/textos.json` (de `tool/dump_textos_voz_test.dart`).
Saída: Opus mono em `assets/audio/leituras/<perfil>-<idioma>-<chave>.ogg`,
base64 em `assets/audio/leituras_b64/...b64` e catálogo regenerado em
`lib/leituras_gravadas_catalogo.dart` (preserva registros antigos cujos
arquivos ainda existem, para a janela da Liturgia poder rolar).

Vozes do perfil (as mesmas das orações, conferidas em 2026-12-28 por
altura mediana e duração contra `assets/audio/oracoes/*-ave-maria.ogg`):
Serena = feminina profunda e calorosa; Forte = masculina profunda e
calorosa. Nunca voz padrão do aparelho.

Resumível: item com .ogg e .b64 existentes é pulado. Uso:
    python3 tool/gerar_voz_leituras.py [--trabalhadores 3] [--limite N]
"""

import argparse
import base64
import concurrent.futures
import json
import os
import pathlib
import re
import subprocess
import sys
import unicodedata

RAIZ = pathlib.Path(__file__).resolve().parent.parent
VOZES = {
    "serena": "avocado_v2:vdc_6534_pt_br_5851170f",
    "forte": "avocado_v2:vdc_2561_pt_br",
}
IDIOMAS_TTS = {"pt": "pt_BR", "es": "es"}


def chave_arquivo(chave: str) -> str:
    """Mesmo saneamento de chaveArquivoLeitura (Dart)."""
    texto = unicodedata.normalize("NFKD", chave.lower())
    texto = "".join(c for c in texto if not unicodedata.combining(c))
    return re.sub(r"[^a-z0-9]+", "-", texto).strip("-")


def gerar(item: dict, perfil: str) -> str:
    chave, idioma, texto = item["chave"], item["idioma"], item["texto"]
    nome = f"{perfil}-{idioma}-{chave_arquivo(chave)}"
    ogg = RAIZ / "assets/audio/leituras" / f"{nome}.ogg"
    b64 = RAIZ / "assets/audio/leituras_b64" / f"{nome}.b64"
    registro = f"{perfil}:{idioma}:{chave}"
    if ogg.exists() and ogg.stat().st_size > 3000 and b64.exists():
        return f"pula {registro}"
    ogg.parent.mkdir(parents=True, exist_ok=True)
    b64.parent.mkdir(parents=True, exist_ok=True)
    mp3 = RAIZ / ".tmp-voz" / "mp3" / f"{nome}.mp3"
    mp3.parent.mkdir(parents=True, exist_ok=True)
    # tts resolve caminho relativo a partir do workspace; absoluto é seguro.
    proc = subprocess.run(
        [
            "/opt/hatch/bin/tts", "speak",
            "--voice", VOZES[perfil],
            "--language", IDIOMAS_TTS[idioma],
            "--output", str(mp3),
            "--text-stdin",
        ],
        input=texto.encode(),
        capture_output=True,
        env={**os.environ, "TMPDIR": str(RAIZ / ".tmp-voz")},
        timeout=600,
    )
    if proc.returncode != 0 or not mp3.exists():
        raise RuntimeError(
            f"{registro}: tts falhou rc={proc.returncode} "
            f"{proc.stdout.decode(errors='replace')[-300:]} "
            f"{proc.stderr.decode(errors='replace')[-300:]}"
        )
    # Opus mono 24k: fala longa legível e pacote rolante viável
    # (orações curtas ficam em 36k, como já estavam).
    subprocess.run(
        [
            "ffmpeg", "-v", "error", "-y", "-i", str(mp3),
            "-ac", "1", "-c:a", "libopus", "-b:a", "24k",
            "-application", "voip", str(ogg),
        ],
        check=True,
    )
    b64.write_text(base64.b64encode(ogg.read_bytes()).decode())
    return f"ok {registro} {ogg.stat().st_size}B"


def regenerar_catalogo(itens: list[dict]) -> int:
    registros = set()
    # Preserva registros antigos com arquivo presente (janela rolante).
    catalogo = RAIZ / "lib/leituras_gravadas_catalogo.dart"
    if catalogo.exists():
        for registro in re.findall(r"'([^']+:[^']+)'", catalogo.read_text()):
            perfil, idioma, chave = registro.split(":", 2)
            nome = f"{perfil}-{idioma}-{chave_arquivo(chave)}"
            if (RAIZ / "assets/audio/leituras_b64" / f"{nome}.b64").exists():
                registros.add(registro)
    for item in itens:
        for perfil in VOZES:
            nome = f"{perfil}-{item['idioma']}-{chave_arquivo(item['chave'])}"
            if (RAIZ / "assets/audio/leituras_b64" / f"{nome}.b64").exists():
                registros.add(f"{perfil}:{item['idioma']}:{item['chave']}")
    linhas = "\n".join(f"  '{r}'," for r in sorted(registros))
    catalogo.write_text(
        "/// Catálogo gerado das gravações de leitura corrida\n"
        "/// (Serena/Forte) — NÃO editar à mão: quem gera é\n"
        "/// `tool/gerar_voz_leituras.py`, a partir dos textos de\n"
        "/// `tool/dump_textos_voz_test.dart`.\n"
        "///\n"
        "/// Formato de cada registro: `<perfil>:<pt|es>:<chave>`, com o\n"
        "/// áudio em `assets/audio/leituras_b64/` (Opus em base64) e o\n"
        "/// espelho `.ogg` em `assets/audio/leituras/`.\n"
        "library;\n\n"
        "const leiturasComVozGravada = <String>{\n"
        f"{linhas}\n"
        "};\n"
    )
    return len(registros)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--trabalhadores", type=int, default=3)
    parser.add_argument("--limite", type=int, default=0)
    args = parser.parse_args()

    itens = json.loads((RAIZ / ".tmp-voz/textos.json").read_text())
    tarefas = [(item, perfil) for item in itens for perfil in VOZES]
    if args.limite:
        tarefas = tarefas[: args.limite]
    print(f"{len(itens)} textos, {len(tarefas)} gravações", flush=True)

    falhas = []
    feitos = 0
    with concurrent.futures.ThreadPoolExecutor(args.trabalhadores) as pool:
        futuros = {pool.submit(gerar, item, perfil): (item, perfil)
                   for item, perfil in tarefas}
        for futuro in concurrent.futures.as_completed(futuros):
            feitos += 1
            try:
                print(f"[{feitos}/{len(tarefas)}] {futuro.result()}", flush=True)
            except Exception as erro:  # noqa: BLE001 - relata e segue
                falhas.append(str(erro))
                print(f"[{feitos}/{len(tarefas)}] FALHA {erro}", flush=True)

    total = regenerar_catalogo(itens)
    print(f"catálogo: {total} registros; falhas: {len(falhas)}")
    return 1 if falhas else 0


if __name__ == "__main__":
    sys.exit(main())
