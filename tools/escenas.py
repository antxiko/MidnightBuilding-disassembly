#!/usr/bin/env python3
"""Todas las imagenes y los sonidos, de una pasada. Los planos salen de las tablas de la ROM; las partidas van con el
teclado, con el piloto de partida.py. Para empezar en una planta que no es la octava se escribe cual en la memoria.
Uso: escenas.py <imagenes> <sonidos> [cuales]"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import numpy as np  # noqa: E402
import partida as J  # noqa: E402
import psg_sintesis as ps  # noqa: E402
import vdp  # noqa: E402
from maquina import ROM, Maquina, imagen  # noqa: E402
from PIL import Image, ImageDraw  # noqa: E402

CAR = sys.argv[1] if len(sys.argv) > 1 else "work/web/img"
SON = sys.argv[2] if len(sys.argv) > 2 else "work/web/audio"
CPU = 3579545.0


def gif(t, nombre, corte=None, escala=1, pausa=0):
    ims, cu = [], []
    for c, ix in t:
        im = imagen(ix)
        im = im.crop(corte) if corte else im
        im = im.resize((im.width * escala, im.height * escala), Image.NEAREST) if escala > 1 else im
        if ims and ims[-1].tobytes() == im.tobytes():
            continue
        ims.append(im)
        cu.append(c)
    cu.append(t[-1][0] + 2)
    ms = [10 * max(2, round(b * 100 / 60) - round(a * 100 / 60)) for a, b in zip(cu, cu[1:])]
    ms[-1] += pausa
    p = os.path.join(CAR, nombre + ".gif")
    ims[0].save(p, save_all=True, append_images=ims[1:], duration=ms, loop=0, optimize=False, disposal=1)
    print("%-16s %4d imagenes %5.1f s %5d KB" % (nombre, len(ims), sum(ms) / 1000, os.path.getsize(p) // 1024), flush=True)


def png(m, nombre, corte=None, escala=2):
    im = imagen(m.indices())
    im = im.crop(corte) if corte else im
    im.convert("RGB").resize((im.width * escala, im.height * escala), Image.NEAREST).save(os.path.join(CAR, nombre + ".png"))


def onda(ev, ini, fin):
    """Los registros del PSG, escritos cada uno en su momento, a sonido."""
    reg, cuadros, k = [0] * 16, [], 0
    reg[7] = 0xBF
    paso = CPU / 240
    for q in range(int((fin - ini) / paso) + 1):
        c = {}
        while k < len(ev) and ev[k][0] < ini + (q + 1) * paso:
            if ev[k][1] < 16:
                c[ev[k][1]] = ev[k][2]
            k += 1
        cuadros.append(sorted(c.items()))
    return ps.sintetiza(cuadros, 240, {7: 0xB8})


def graba(m, nombre, corre):
    m.sonidos()
    a, antes = m.reloj, [(m.reloj, r, m.psg[r]) for r in range(14) if r != 13]      # como estaban los registros
    corre()
    o = onda(antes + m.sonidos(), a, m.reloj)
    ps.a_mp3(o, os.path.join(SON, nombre + ".mp3"))
    print("%-16s %5.1f s  maximo %.2f" % (nombre, len(o) / ps.MUESTREO, float(np.abs(o).max())), flush=True)


class Cinta:
    """Lo que se va viendo, de dos en dos cuadros, para un GIF."""
    def __init__(self, m=None, cada=3):
        self.m, self.t, self.cada = m, [], cada

    def __call__(self):
        if self.m and (not self.t or self.m.cuadro - self.t[-1][0] >= self.cada):
            self.t.append((self.m.cuadro, self.m.indices()))




def portada():
    m = Maquina()
    m.cuadros(60)
    c = Cinta(m, 4)
    for _ in range(60 * 30):
        m.cuadros(1)
        c()
    gif(c.t, "portada")
    png(m, "portada")


def plano(v, n):
    """La planta N, de 8 a 1, con su marco: lo que el juego monta en E100."""
    a = J.PLANTA - 0x8000 + 578 * (8 - n)
    im = Image.new("RGB", (256, 168))
    px = im.load()
    for f in range(21):
        for c in range(32):
            t = ROM[a + 30 * (f - 1) + c - 1] if 0 < f < 20 and 0 < c < 31 else 3
            for r in range(8):
                p, q = v[8 * t + r], v[0x2000 + 8 * t + r]
                for b in range(8):
                    px[8 * c + b, 8 * f + r] = tuple(vdp.PALETA[(q >> 4 if p >> (7 - b) & 1 else q & 15) or 1])
    return im.resize((768, 504), Image.NEAREST)


def planta(n):
    """Una planta, entera, y su plano con el camino."""
    p = J.Partida(n)
    m = p.m
    p.plano()
    c = p.ve = Cinta(m, 3)
    sitios, mu, ini, dis = [p.yo()], 0, m.cuadro, None
    while True:
        a = [p.b(0xE047 + k) for k in range(3)]
        p.juega()
        sitios.append(p.yo())
        if not dis and any(p.b(0xE047 + k) > a[k] for k in range(3)):
            dis = m.cuadro
        if p.fin == "cogido":
            mu += 1
            p.fin = None
            p.llega()
            c.t, sitios, ini, dis = [], [p.yo()], m.cuadro, None
        if p.fin == "sale":
            break
    fin = m.cuadro
    for _ in range(90):
        m.cuadros(1)
        c()
    print("planta", n, "cogido", mu, "segundos %.1f" % ((fin - ini) / 60), "puntos", 10 * p.puntos(), "disparo", dis and (dis - ini) / 60, flush=True)
    gif(c.t, "planta_%d" % n)
    if dis:
        gif([z for z in c.t if dis - 120 < z[0] < dis + 120], "disparo_%d" % n)
    im = plano(bytes(m.vram), n)
    d = ImageDraw.Draw(im)
    r = [(3 * (x + 8), 3 * (y + 8)) for x, y in sitios]
    d.line(r, fill=(0, 0, 0), width=9)
    d.line(r, fill=(255, 230, 60), width=4)
    guarda_plano(im, "camino_%d" % n)


def guarda_plano(im, nombre):
    im.save(os.path.join(CAR, nombre + ".png"), optimize=True)
    im.resize((384, 252), Image.LANCZOS).save(os.path.join(CAR, nombre + "_peq.png"), optimize=True)


def planos():
    p = J.Partida()
    for n in range(8, 0, -1):
        plano(bytes(p.m.vram), n).save(os.path.join(CAR, "plano_%d.png" % n), optimize=True)


def empieza():
    """El rombo que ensena la planta y la cortinilla que la tapa."""
    m = Maquina()
    m.cuadros(200)
    m.pulsa("espacio")
    m.hasta(J.EMPIEZA, tope=900)
    m.pulsa()
    c = Cinta(m, 3)
    while m.hasta(J.VUELTA, tope=1) is None:
        c()
    for _ in range(60):
        m.cuadros(1)
        c()
    gif(c.t, "empieza")


def cogido():
    """El ladron, quieto, con la ultima vida: lo encuentran y se acaba la partida."""
    p = J.Partida()
    m = p.m
    m.mem[0xE02B] = 1
    c = p.ve = Cinta(m, 3)
    while not p.fin:
        p.vuelta()
    f = m.cuadro
    for _ in range(330):
        m.cuadros(1)
        c()
    gif([z for z in c.t if z[0] > f - 300], "cogido")


def figuras():
    """El ladron, los guardias y el disparo; y las cosas."""
    w = Image.new("RGB", (9 * 40 + 8, 48), (70, 70, 70))
    px = w.load()
    for n in range(9):
        for y in range(32):
            for x in range(32):
                v = ROM[0x21E3 + 8 * n + y // 4] >> (7 - x // 4) & 1
                px[8 + 40 * n + x, 8 + y] = (255, 255, 255) if v else (0, 0, 0)
    w.save(os.path.join(CAR, "figuras.png"))


def plantas():
    for n in range(8, 0, -1):
        planta(n)


def sonidos():
    """Cada rutina que pone un sonido, llamada a solas; despues la maquina se queda en un bucle y solo corre la interrupcion."""
    p = J.Partida()
    m = p.m
    m.mem[0xD800], m.mem[0xD801] = 0x18, 0xFE
    e = m.guarda()
    for n, a, s in (("portada", 0x926D, 12), ("planta", 0x9293, 12), ("juego", 0x9248, 24), ("llave", 0x92B9, 2), ("cogido", 0x92C8, 4), ("puerta", 0x92D7, 1)):
        m.recupera(e)
        m.mem[0xE408] = 0
        for r in (8, 9, 10):
            m.psg[r] = 0
        m.z.sp = 0xF300
        m.mem[0xF300], m.mem[0xF301] = 0x00, 0xD8
        m.z.pc = a

        def corre(t=s):
            for k in range(60 * t):
                m.cuadros(1)
                if k > 3 and not m.mem[0xE408]:
                    break
        graba(m, n, corre)


if __name__ == "__main__":
    for d in (CAR, SON):
        os.makedirs(d, exist_ok=True)
    for q in sys.argv[3:] or ["portada", "empieza", "planos", "plantas", "cogido", "figuras", "sonidos"]:
        planta(int(q)) if q.isdigit() else globals()[q]()
