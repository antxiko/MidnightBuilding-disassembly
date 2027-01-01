"""Lo que el reensamblado no puede cazar. Sin numpy ni PIL ni BIOS: solo la ROM y el listado."""
import collections
import hashlib
import json
import os
import re
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def lee(*r):
    with open(os.path.join(RAIZ, *r), encoding="utf-8") as f:
        return f.read()


with open(os.path.join(RAIZ, "midnightbuilding.rom"), "rb") as _f:
    ROM = _f.read()
ASM, NOTAS = lee("src", "midnightbuilding.asm"), lee("src", "midnightbuilding.notes")
INS = [(int(m.group(2), 16), ";" in m.group(3)) for m in re.finditer(r"^\t(?!def[bwms])([^;\n]+?)\s*;([0-9a-f]{4})(.*)$", ASM, re.M)]
DATOS = [(int(a, 16), int(b, 16)) for a, b in re.findall(r"^D 0x([0-9A-F]{4}) 0x([0-9A-F]{4})", NOTAS, re.M)]


class Listado(unittest.TestCase):
    def test_la_rom(self):
        self.assertEqual(hashlib.sha1(ROM).hexdigest(), "5460aa3be896ad949bea75444bc6e7e072a859b8")

    def test_cuarenta_por_ciento_comentado(self):
        self.assertGreaterEqual(100 * sum(c for _, c in INS), 40 * len(INS))

    def test_las_llamadas_tienen_nombre(self):
        self.assertLessEqual(set(re.findall(r"call (?:n?[zc],|p[oe]?,|m,)?(L_[0-9A-F]{4})", ASM)), set())

    def test_notas_en_su_sitio(self):
        donde, hay = [int(x, 16) for x in re.findall(r"^C 0x([0-9A-F]{4})", NOTAS, re.M)], {a for a, _ in INS}
        self.assertEqual([hex(d) for d in donde if d not in hay], [])
        self.assertEqual([hex(d) for d, n in collections.Counter(donde).items() if n > 1], [])

    def test_ni_un_byte_sin_explicar(self):
        dueno = bytearray(0x4000)
        for k, a, b in json.loads(lee("work", "midnightbuilding.trace.json"))["blocks"]:
            if k == "c":
                dueno[a - 0x8000:b - 0x8000] = b"\x01" * (b - a)
        for a, b in DATOS:
            self.assertFalse(any(dueno[a - 0x8000:b - 0x8000]), hex(a))
            dueno[a - 0x8000:b - 0x8000] = b"\x02" * (b - a)
        self.assertEqual(dueno.count(0), 0)

    def test_las_ocho_plantas(self):
        """Cinco llaves, una caja y una puerta en cada una, y el ladron empieza en la puerta."""
        for n in range(8):
            z = ROM[0x2303 + 578 * n:0x2303 + 578 * (n + 1)]
            p, q = z[:570], z[570:]
            self.assertEqual((sum(0x33 <= t < 0x3A for t in p), p.count(0x3C), p.count(0x40) + p.count(0x41) > 0), (5, 1, True), n)
            self.assertEqual(tuple(q[:2]), (0x80, 0x50))

    def test_el_letrero_que_no_sale(self):
        t = "".join(" " if x == 12 else chr(x + 39 + (x > 0x29)) if 0x1A <= x < 0x32 else "." for x in ROM[0xEEF:0xF1E])
        self.assertIn("SELECT", t)


if __name__ == "__main__":
    unittest.main()
