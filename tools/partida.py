#!/usr/bin/env python3
"""Un piloto para las ocho plantas. Primero pregunta al propio juego hasta donde se puede andar, con los guardias aturdidos, y calcula lo que
falta hasta la llave mas cercana, la caja o la puerta. Luego juega de verdad, solo con las teclas: ensaya cada paso en una copia de la maquina."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from maquina import Maquina  # noqa: E402

VUELTA, COGIDO, HECHO, EMPIEZA, PLANTA = 0x8763, 0x8709, 0x866A, 0x8D42, 0xA303
LADO = ("arriba", "derecha", "abajo", "izquierda")


class Partida:
    def __init__(self, planta=8, m=None):
        """Si no es la octava, se escribe cual y donde esta su plano antes de empezar."""
        m = self.m = m or Maquina()
        self.ve, self.fin = None, None
        m.cuadros(200)
        m.pulsa("espacio")
        m.hasta(EMPIEZA, tope=900)
        m.pulsa()
        if planta != 8:
            a = PLANTA + 578 * (8 - planta)
            m.mem[0xE029] = planta
            for q in (0xE025, 0xE027):
                m.pw(q, a)
        self.llega()

    def b(self, a):
        return self.m.mem[a]

    def hasta(self, *a, tope=6000):
        for _ in range(tope):
            r = self.m.hasta(*a, tope=1)
            if self.ve:
                self.ve()
            if r is not None:
                return r
        raise AssertionError("no llega a %s: %04X" % ([hex(z) for z in a], self.m.z.pc))

    def llega(self):
        self.hasta(VUELTA)

    def yo(self):
        return self.b(0xE001), self.b(0xE000)

    def puntos(self):
        return self.m.w(0xE01A)

    def cosas(self):
        return self.b(0xE045)

    def vuelta(self, *teclas):
        self.m.pulsa(*teclas)
        r = self.hasta(VUELTA, COGIDO, 0x86AC, tope=900)
        if r != VUELTA:
            self.fin = {COGIDO: "cogido", 0x86AC: "sale"}[r]

    def una(self, *teclas):
        """Un paso del ladron: cuatro puntos."""
        for _ in range(9):
            toca = self.b(0xE017) == 0
            self.vuelta(*teclas)
            if self.fin or toca:
                return

    def sueno(self):
        for a in (0xE047, 0xE048, 0xE049):
            self.m.mem[a] = 200
        self.m.mem[0xE017] = 0

    def plano(self):
        """{sitio: [sitios desde los que se llega]} y que hay en cada sitio."""
        m, ve = self.m, self.ve
        self.ve, e0 = None, m.guarda()
        self.casilla, self.desde, cola = {self.yo(): m.w(0xE008)}, {}, [self.yo()]
        for z in range(0xE100, 0xE3A0):                                     # sin llaves, caja ni puerta: solo pasillos
            if m.mem[z] >= 0x33:
                m.mem[z] = 4
        self.sueno()
        e1, est = m.guarda(), {}
        est[self.yo()] = e1
        for z in cola:
            e = est.pop(z)
            for t in LADO:
                m.recupera(e)
                self.sueno()
                self.fin = None
                self.una(t)
                w = self.yo()
                if w == z:
                    continue
                self.desde.setdefault(w, set()).add(z)
                if w not in self.casilla:
                    self.casilla[w] = m.w(0xE008)
                    est[w] = m.guarda()
                    cola.append(w)
        m.recupera(e0)
        self.ve, self.fin = ve, None

    def lejos(self):
        """Los pasos que faltan hasta lo que toca: una llave, la caja o la puerta."""
        n = self.cosas()
        hay = {z: self.b(a) for z, a in self.casilla.items()}
        cola = [z for z, t in hay.items() if (0x33 <= t < 0x3A if n < 5 else t == 0x3C if n == 5 else t in (0x40, 0x41))]
        d = {z: 0 for z in cola}
        for z in cola:
            for w in self.desde.get(z, ()):
                if w not in d:
                    d[w] = d[z] + 1
                    cola.append(w)
        return d

    def nota(self, n0):
        if self.fin == "cogido":
            return -99999
        if self.fin == "sale":
            return 99999
        if self.cosas() > n0:
            return 5000
        v = -self.d.get(self.yo(), 400)
        x, y = self.yo()
        for k, a in enumerate((0xE002, 0xE004, 0xE006)):
            if not self.b(0xE047 + k) and abs(self.b(a) - y) + abs(self.b(a + 1) - x) < 24:
                v -= 3
        return v

    def juega(self, hondo=8, ancho=12, cuantas=2):
        m, ve = self.m, self.ve
        self.ve, e0, n0 = None, m.guarda(), self.cosas()
        self.d = self.lejos()
        ops = [(t,) for t in LADO] + [(), ("espacio",)]
        haz = [(0, [], e0, None)]
        for _ in range(hondo):
            nuevo, vistos = [], set()
            for v, js, e, fin in haz:
                if fin:
                    nuevo.append((v, js, e, fin))
                    continue
                for o in ops:
                    m.recupera(e)
                    self.fin = None
                    self.una(*o)
                    c = bytes(m.mem[0xE000:0xE013]), bytes(m.mem[0xE045:0xE051]), self.fin
                    if c in vistos:
                        continue
                    vistos.add(c)
                    f = self.fin or ("llave" if self.cosas() > n0 else None)
                    nuevo.append((self.nota(n0) - len(js) / 20, js + [o], m.guarda(), f))
            nuevo.sort(key=lambda z: -z[0])
            haz = nuevo[:ancho]
        m.recupera(e0)
        self.ve, self.fin = ve, None
        for o in haz[0][1][:cuantas]:
            self.una(*o)
            if self.fin:
                m.pulsa()
                return
