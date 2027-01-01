# Por dentro

| | |
|---|---|
| Bytes explicados | 16.384, el 100 % |
| Código | 5.886 bytes |
| Datos | 10.498 bytes |
| Instrucciones | 2.707 |
| Comentadas | 1.167, el 43,1 % |
| Rutinas y etiquetas | 302 |
| sha1 del volcado | `5460aa3be896ad949bea75444bc6e7e072a859b8` |

El listado reensambla en **el mismo cartucho, byte a byte**. De los comentarios, 111 están escritos a mano, además de los nombres de las rutinas; el resto dicen qué variable, qué dato o qué rutina es cada cosa.

## La luz es un trozo de plano

La planta entera está siempre en la memoria, en una tabla de 32 por 21 casillas. En la pantalla no hay nada. Al dar un paso, `pinta_lo_iluminado` (0x89E9) copia las nueve por nueve de alrededor, y otra rutina **borra la fila que se queda atrás**. Apagar la luz es no copiar.

## Las paredes son caracteres

Para saber si cabes, el juego mira el carácter de la casilla de al lado: del 0 al 3, pared; del 4 en adelante, suelo. Las llaves, la caja y la puerta son suelo con otro dibujo.

Cuando el ladrón choca con medio cuerpo contra una esquina, **el juego lo aparta solo** para que entre en el pasillo. A los guardias no les hace ese favor: no lo necesitan, porque siempre van cuadrados.

## Ocho plantas en 4,5 KB

Cada una son 30 por 19 bytes, sin comprimir, y ocho más: dónde empiezan el ladrón y los tres guardias.

![las figuras](../imagenes/figuras.png)

*Todas las figuras del juego son de 8 por 8 puntos: el ladrón y los guardias, el disparo y el guardia tumbado.*

## Lo que sobra

- Dos maneras de borrar la pantalla a las que no se llega nunca.
- El trozo repetido del motor de música, 302 bytes.
- Los últimos 2.800 bytes, vacíos.

## Qué se ha comprobado

- Las ocho plantas, cada una entera y solo con las teclas. No las hemos jugado seguidas.
- El programa pregunta antes al juego hasta dónde se puede andar y ensaya cada paso en una copia de la máquina, cosa que un jugador no puede hacer.
- Lo de andar el doble con teclado y joystick a la vez: comprobado en el emulador, 32 puntos en vez de 16 en el mismo rato.
- No está probado en un MSX de verdad.
