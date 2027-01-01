#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Midnight Building'
EDITOR = 'ASCII'
ANIO = 1984
REPOSITORIO = 'https://github.com/antxiko/MidnightBuilding-disassembly'
SHA1 = '5460aa3be896ad949bea75444bc6e7e072a859b8'
TAM = 16384
CODIGO = 5886
DATOS = 10498
RUTINAS = 302
INSTRUCCIONES = 2707
COMENTARIOS = 1167


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Midnight Building</em> es un juego de Waylimit para ASCII, de 1984 para MSX. Todos los derechos sobre el juego '
       'siguen siendo de sus titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del '
       'original no se distribuye.',
 'en': '<em>Midnight Building</em> is a 1984 ASCII/Waylimit game for the MSX. All rights in the game remain with their holders. '
       'This is preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'Midnight Building - desensamblado comentado',
        'claim': 'Un edificio a oscuras, cinco llaves, una caja fuerte y tres guardias. Aqu&iacute; est&aacute;n <b>las ocho '
                 'plantas con la luz encendida</b>, c&oacute;mo piensa cada guardia y una forma de <b>andar el doble de '
                 'r&aacute;pido</b>.',
        'ficha': ['<b>ASCII, 1984</b>', 'hecho por <b>Waylimit</b>', '<b>16 KB</b>', '<b>MSX</b>', 'Volcado <b>5460aa3b...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>leer la ROM</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro.'},
 'en': {'titulo': 'Midnight Building - commented disassembly',
        'claim': 'A building in the dark, five keys, a safe and three guards. Here are <b>all eight floors with the lights '
                 'on</b>, how each guard thinks, and a way to <b>walk twice as fast</b>.',
        'ficha': ['<b>ASCII, 1984</b>', 'made by <b>Waylimit</b>', '<b>16 KB</b>', '<b>MSX</b>', 'Dump <b>5460aa3b...</b>'],
        'aviso': '<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>reading the ROM</b> or '
                 '<b>running it</b> on an emulator of ours.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'the light, the keys and the guards',
   'la luz, las llaves y los guardias'),
  ('THE-FLOORS.html',
   'LAS-PLANTAS.html',
   'The floors',
   'Las plantas',
   'all eight, with the way through',
   'las ocho, con el camino'),
  ('THE-SOUND.html',
   'EL-SONIDO.html',
   'The sound',
   'El sonido',
   'three tunes and three effects, in MP3',
   'tres m&uacute;sicas y tres efectos, en MP3')],
 [('SECRETS.html',
   'SECRETOS.html',
   'Secrets',
   'Secretos',
   'twice as fast, and how the guards think',
   'el doble de r&aacute;pido, y c&oacute;mo piensan los guardias')],
 [('UNDER-THE-HOOD.html', 'POR-DENTRO.html', 'Under the hood', 'Por dentro', 'how it is made', 'c&oacute;mo est&aacute; hecho')]]

VIEJAS = {}

LOGOTIPO = 'rotulo.png'
