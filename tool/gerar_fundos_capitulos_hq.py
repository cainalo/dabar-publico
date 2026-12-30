#!/usr/bin/env python3
"""Fundo HQ unico por capitulo (VLD, 2026-12-28).

Derivacao honesta (NAO e geracao IA um a um): relevo impasto
nitido dos 3 paineis HQ gerados/aprovados (1024x3072, amostra
dabar-publico-amostra-fundo-hq), em 4 orientacoes (espelhos),
recolorido pela paleta da textura da pintura do proprio
capitulo (assets/capitulos/<codigo>-NN.webp, zona de textura
abaixo/ao lado do titulo) + mancha cromatica de baixa
frequencia da propria pintura. Sem upscale: o painel entra
na resolucao nativa; a pintura do capitulo so fornece cor
(paleta + mancha suave), nunca relevo borrado.
"""
import hashlib
import os
import sys
from multiprocessing import Pool

import numpy as np
from PIL import Image, ImageFilter

RAIZ = os.path.expanduser('~/workspace/dabar-publico')
AMOSTRA = os.path.expanduser('~/workspace/dabar-publico-amostra-fundo-hq')
SAIDA = os.path.join(RAIZ, 'assets/fundo_capitulos')
SAIDA_B64 = os.path.join(RAIZ, 'assets/fundo_capitulos_b64')
LARG, ALT = 1024, 3072
QUALIDADE = 82

_paineis = None


def paineis():
    global _paineis
    if _paineis is None:
        import glob
        arquivos = sorted(glob.glob(os.path.join(AMOSTRA, '*.webp')))
        assert len(arquivos) == 3, arquivos
        _paineis = [np.asarray(Image.open(a).convert('RGB')) for a in arquivos]
        for p in _paineis:
            assert p.shape == (ALT, LARG, 3), p.shape
        # Painel do meio e a pagina do Exodo 1 (cena + titulo no
        # topo): so a textura abaixo do titulo entra, completada
        # no topo pelo espelho dela mesma (eixo atras da pintura
        # do capitulo). Cena/titulo nunca vazam para outro fundo.
        exo = _paineis[1]
        textura = exo[640:]
        _paineis[1] = np.concatenate([textura[640:0:-1], textura])
    return _paineis


def _clamp_luminancia(cor, minimo, maximo):
    cor = np.asarray(cor, dtype=float)
    lum = cor @ [0.299, 0.587, 0.114]
    if lum < minimo:
        cor = cor + (minimo - lum)
    elif lum > maximo:
        cor = cor - (lum - maximo)
    return np.clip(cor, 0, 255)


def paleta_do_capitulo(caminho_pintura):
    """Cores sombra/meio/luz da textura da pintura do capitulo.

    Zona: faixa inferior direita (textura onde a cena dissolve,
    fora do titulo pintado a esquerda) + base inteira.
    """
    im = Image.open(caminho_pintura).convert('RGB')
    zona = np.concatenate([
        np.asarray(im.crop((360, 680, 720, 900))).reshape(-1, 3),
        np.asarray(im.crop((0, 852, 720, 900))).reshape(-1, 3),
    ]).astype(float)
    lum = zona @ [0.299, 0.587, 0.114]
    bandas = []
    for lo, hi in [(2, 18), (38, 62), (82, 98)]:
        a, b = np.percentile(lum, [lo, hi])
        sel = zona[(lum >= a) & (lum <= b)]
        bandas.append(sel.mean(axis=0))
    sombra, meio, luz = bandas
    # Fundo atras dos versiculos: sempre claro (texto escuro),
    # mesmo se a textura do capitulo puxar para o dourado fundo.
    sombra = _clamp_luminancia(sombra, 138, 205)
    meio = _clamp_luminancia(meio, 188, 232)
    luz = _clamp_luminancia(luz, 228, 252)
    return sombra, meio, luz


def mancha_do_capitulo(semente, meio):
    """Mancha suave semeada pelo capitulo (ruido de baixa
    frequencia em duas oitavas, tingido pela paleta da
    pintura): distribuicao de tinta propria sem fantasma da
    cena/titulo e sem listras. Amplitude pequena: quem manda
    no relevo e o painel HQ."""
    rng = np.random.default_rng(semente ^ 0x5EED)
    total = None
    for gw, gh, amp in [(8, 24, 1.0), (24, 72, 0.45)]:
        grade = Image.fromarray(
            (rng.normal(0, 1, (gh, gw)) * 40 + 128).clip(0, 255).astype(np.uint8))
        suave = np.asarray(grade.resize((LARG, ALT), Image.BILINEAR),
                           dtype=np.float32) - 128
        total = suave * amp if total is None else total + suave * amp
    total /= (total.std() + 1e-6)
    lum_meio = float(meio @ [0.299, 0.587, 0.114])
    direcao_cor = (meio - lum_meio) / 40.0  # hue da paleta
    mancha = total[:, :, None] * (6.5 + 3.0 * direcao_cor[None, None, :])
    # Gradiente vertical semeado (topo/fim levemente distintos).
    inclinacao = rng.uniform(-7, 7)
    mancha = mancha + np.linspace(0, inclinacao, ALT, dtype=np.float32)[:, None, None]
    return mancha.astype(np.float32)


def gerar(args):
    indice, nome = args  # nome ex. gen-01.webp
    codigo = nome[:-5]
    destino = os.path.join(SAIDA, nome)
    pintura = os.path.join(RAIZ, 'assets/capitulos', nome)
    semente = int(hashlib.sha256(codigo.encode()).hexdigest()[:8], 16)
    # Variante de relevo: 3 paineis x 4 orientacoes; passo 7 no
    # indice (ordem alfabetica) garante vizinhos diferentes.
    variante = (indice * 7 + semente % 5) % 12
    painel = paineis()[variante % 3]
    orientacao = variante // 3
    if orientacao & 1:
        painel = painel[:, ::-1]
    if orientacao & 2:
        painel = painel[::-1]
    painel = np.ascontiguousarray(painel)

    sombra, meio, luz = paleta_do_capitulo(pintura)
    # Rampa por luminancia do painel (LUT 256x3): percentis do
    # painel ancoram sombra/meio/luz do capitulo.
    lum = ((painel[:, :, 0].astype(np.int32) * 77 +
            painel[:, :, 1].astype(np.int32) * 150 +
            painel[:, :, 2].astype(np.int32) * 29) >> 8).astype(np.float32)
    p2, p50, p98 = np.percentile(lum[::4, ::4], [2, 50, 98])
    xs = np.arange(256, dtype=float)
    t = np.clip((xs - p2) / max(p98 - p2, 1), 0, 1)
    tm = np.clip((p50 - p2) / max(p98 - p2, 1), 0.05, 0.95)
    lut = np.empty((256, 3))
    baixo = t <= tm
    lut[baixo] = sombra + (meio - sombra) * (t[baixo] / tm)[:, None]
    lut[~baixo] = meio + (luz - meio) * ((t[~baixo] - tm) / (1 - tm))[:, None]
    graduado = lut[np.clip(lum, 0, 255).astype(np.uint8)].astype(np.float32)

    # Mistura com o painel original (cor natural da tinta) +
    # mancha do capitulo + jitter cromatico semeado.
    rng = np.random.default_rng(semente)
    jitter = 1.0 + rng.uniform(-0.018, 0.018, size=3).astype(np.float32)
    mancha = mancha_do_capitulo(semente, meio)
    saida = (0.52 * graduado + 0.48 * painel.astype(np.float32)) * jitter + mancha
    # Sem unsharp/upscale: o relevo e o nativo do painel HQ.
    imagem = Image.fromarray(np.clip(saida, 0, 255).astype(np.uint8))
    imagem.save(destino, 'WEBP', quality=QUALIDADE, method=1)
    return nome, os.path.getsize(destino)


def main():
    os.makedirs(SAIDA, exist_ok=True)
    nomes = sorted(os.listdir(os.path.join(RAIZ, 'assets/capitulos')))
    nomes = [n for n in nomes if n.endswith('.webp')]
    if len(sys.argv) > 1:  # prototipo: nomes passados
        escolhidos = sys.argv[1:]
        tarefas = [(nomes.index(n), n) for n in escolhidos]
    else:
        tarefas = list(enumerate(nomes))
    print(f'{len(tarefas)} fundos -> {SAIDA}', flush=True)
    total = 0
    with Pool(4) as pool:
        for i, (nome, tamanho) in enumerate(pool.imap_unordered(gerar, tarefas, chunksize=4)):
            total += tamanho
            if (i + 1) % 100 == 0 or i + 1 == len(tarefas):
                print(f'{i + 1}/{len(tarefas)} total={total / 1e6:.1f} MB', flush=True)
    print(f'PRONTO {len(tarefas)} arquivos, {total} bytes ({total / 1e6:.1f} MB)')


if __name__ == '__main__':
    main()
