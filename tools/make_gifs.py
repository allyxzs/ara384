#!/usr/bin/env python3
"""Gera assets/demo.gif e assets/print.png (820x460) da demo real.

Estilo: oficina de precisão — papel milimetrado discreto, régua de aço
gravada no topo, tinta grafite e um toque de vermelho de marcação.
Sem gradientes, vidro ou brilho.
"""
import subprocess
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

RAIZ = Path(__file__).resolve().parent.parent
LARG, ALT = 820, 460
PAPEL = (244, 241, 232)
GRADE = (222, 216, 198)
TINTA = (43, 43, 38)
CINZA = (85, 83, 74)
VERMELHO = (163, 59, 46)
ACO = (216, 210, 191)
ACO_ESCURO = (138, 133, 112)
AZUL = (61, 90, 115)


def fonte(tamanho, negrito=False):
    nomes = [
        "/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf" if negrito
        else "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
    ]
    for nome in nomes:
        try:
            return ImageFont.truetype(nome, tamanho)
        except OSError:
            continue
    return ImageFont.load_default()


def regua(d):
    d.rectangle([0, 0, LARG, 46], fill=ACO)
    d.line([0, 46, LARG, 46], fill=ACO_ESCURO, width=2)
    for i in range(0, 83):
        x = 10 + i * 10
        h = 22 if i % 10 == 0 else 14 if i % 5 == 0 else 8
        d.line([x, 46, x, 46 - h], fill=TINTA, width=1)
        if i % 10 == 0 and i > 0:
            d.text((x, 8), str(i // 10), font=fonte(11), fill=CINZA,
                   anchor="ma")
    # garras do paquímetro
    d.line([300, 46, 300, 66], fill=AZUL, width=6)
    d.line([300, 66, 338, 66], fill=AZUL, width=6)
    d.line([470, 46, 470, 66], fill=VERMELHO, width=6)
    d.line([470, 66, 432, 66], fill=VERMELHO, width=6)


def quadro(linhas, pagina, total_paginas):
    img = Image.new("RGB", (LARG, ALT), PAPEL)
    d = ImageDraw.Draw(img)
    for x in range(0, LARG, 20):
        d.line([x, 48, x, ALT], fill=GRADE, width=1)
    for y in range(48, ALT, 20):
        d.line([0, y, LARG, y], fill=GRADE, width=1)
    regua(d)
    d.text((36, 78), "ARA 384 — OFICINA DE PRECISÃO", font=fonte(16, True),
           fill=TINTA)
    d.text((LARG - 36, 78), "355/113", font=fonte(16, True),
           fill=VERMELHO, anchor="ra")
    y = 112
    for linha in linhas:
        cor = VERMELHO if linha.startswith("[") else TINTA
        d.text((36, y), linha[:78], font=fonte(14, linha.startswith("[")),
               fill=cor)
        y += 23
    d.line([36, ALT - 40, LARG - 36, ALT - 40], fill=ACO_ESCURO, width=1)
    d.text((36, ALT - 30), "a medida exata do quase · Koka",
           font=fonte(12), fill=CINZA)
    d.text((LARG - 36, ALT - 30), f"folha {pagina}/{total_paginas}",
           font=fonte(12), fill=CINZA, anchor="ra")
    return img


def main():
    demo = subprocess.run([str(RAIZ / "bin" / "ara384"), "demo"],
                          capture_output=True, text=True, check=True).stdout
    linhas = [l for l in demo.splitlines() if l.strip()]
    por_pagina = 13
    paginas = [linhas[i:i + por_pagina]
               for i in range(0, len(linhas), por_pagina)]
    quadros = [quadro(p, i + 1, len(paginas)) for i, p in enumerate(paginas)]
    quadros[0].save(RAIZ / "assets" / "print.png")
    # ~15 s no total
    duracao = max(800, 15000 // len(quadros))
    quadros[0].save(RAIZ / "assets" / "demo.gif", save_all=True,
                    append_images=quadros[1:], duration=duracao, loop=0)
    print(f"{len(quadros)} quadros, {duracao} ms cada, "
          f"total {duracao * len(quadros) / 1000:.1f} s")


if __name__ == "__main__":
    main()
