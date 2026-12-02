"""Genera el icono del botón de la forma de serpiente.

Toma el icono de Curar veneno del druida (arte/spell_nature_nullifypoison.jpg, 56x56, de
Wowhead) y lo pasa por un «degradado azul»: cada píxel se convierte a gris (luminancia) y el
gris se cambia por un color de la paleta de las formas del druida, de azul casi negro a
cian casi blanco. Es el mismo filtro de la propuesta elegida el 2026-12-01.

Resultado: DruidFangForm/Media/FangForm.tga (64x64, TGA sin comprimir, lo que lee WoW).

Uso (con el .venv del proyecto, que tiene Pillow):
  .venv\\Scripts\\python herramientas\\generar_icono.py
  .venv\\Scripts\\python herramientas\\generar_icono.py --muestra vista.png   (además, un PNG grande para ver)
"""

import argparse
from pathlib import Path

from PIL import Image

PROYECTO = Path(__file__).resolve().parent.parent
ORIGEN = PROYECTO / "arte" / "spell_nature_nullifypoison.jpg"
DESTINO = PROYECTO / "DruidFangForm" / "Media" / "FangForm.tga"
TAMANO = 64  # WoW quiere texturas con lados potencia de 2

# Paleta: valores de rojo, verde y azul (0-1) para grises 0, 0.25, 0.5, 0.75 y 1.
PALETA = {
    "r": [0.01, 0.03, 0.10, 0.22, 0.90],
    "g": [0.02, 0.14, 0.45, 0.85, 0.99],
    "b": [0.05, 0.50, 1.00, 1.00, 1.00],
}


def tabla(valores: list[float]) -> list[int]:
    """Tabla de 256 entradas que interpola linealmente entre los valores de la paleta."""
    tramos = len(valores) - 1
    resultado = []
    for gris in range(256):
        x = gris / 255 * tramos
        i = min(int(x), tramos - 1)
        t = x - i
        resultado.append(round((valores[i] + (valores[i + 1] - valores[i]) * t) * 255))
    return resultado


def degradado_azul(imagen: Image.Image) -> Image.Image:
    rgb = imagen.convert("RGB")
    # Luminancia con los mismos coeficientes que el filtro de la propuesta (sRGB, Rec. 709).
    gris = rgb.convert("L", (0.2126, 0.7152, 0.0722, 0))
    canales = [gris.point(tabla(PALETA[c])) for c in ("r", "g", "b")]
    return Image.merge("RGB", canales)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--muestra", type=Path, help="guarda además una vista ampliada en PNG")
    args = parser.parse_args()

    icono = degradado_azul(Image.open(ORIGEN)).resize((TAMANO, TAMANO), Image.Resampling.LANCZOS)
    DESTINO.parent.mkdir(parents=True, exist_ok=True)
    icono.convert("RGBA").save(DESTINO, format="TGA", compression=None)
    print(f"Icono guardado: {DESTINO.relative_to(PROYECTO)} ({TAMANO}x{TAMANO})")

    if args.muestra:
        icono.resize((TAMANO * 4, TAMANO * 4), Image.Resampling.NEAREST).save(args.muestra)
        print(f"Vista ampliada: {args.muestra}")


if __name__ == "__main__":
    main()
