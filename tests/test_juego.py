"""El cartucho ejecutado. Hace falta la BIOS de un MSX1 japones (variable MSX_BIOS)."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import partida as J  # noqa: E402


class Juego(unittest.TestCase):
    def test_teclado_y_mando_a_la_vez_el_doble(self):
        p = J.Partida()
        m = p.m
        p.sueno()
        e, x = m.guarda(), p.yo()[0]
        for mando, anda in ((False, 16), (True, 32)):
            m.recupera(e)
            m.mando(*(("derecha",) if mando else ()))
            for _ in range(4):
                p.una("derecha")
            self.assertEqual(p.yo()[0] - x, anda)
        m.mando()

    def test_la_octava_planta_con_las_teclas(self):
        p = J.Partida()
        p.plano()
        for _ in range(250):
            p.juega()
            if p.fin:
                break
        self.assertEqual((p.fin, p.puntos()), ("sale", 520))


if __name__ == "__main__":
    unittest.main()
