"""Dibuja el logo del proyecto para CurseForge (400x400, PNG).

CurseForge pide un logo de 400x400 y no admite imágenes con copyright, así que es un dibujo
original hecho con código, sin arte de Blizzard. Estética de los logos de CurseForge (marco
dorado ornamentado, volumen, brillos y el nombre en una placa):

- marco dorado con relieve, sobre un fondo de cueva turquesa (las Cuevas de los Lamentos);
- un medallón dorado con un remolino mágico morado y turquesa dentro;
- encima, la cabeza de la serpiente (media luna de metal violeta con escamas) y sus dos
  colmillos de marfil;
- abajo, una placa dorada con «DRUID» pequeño y «FANG FORM» en Castellar (fuente de Windows).

Historia: 2026-12-04, primera versión plana (colmillos azules); al usuario no le convenció y
pasó capturas de los logos de CurseForge para copiar su estética. Después pidió: sin gotas de
veneno ni ojos, medallón más grande, cabeza violeta y «DRUID» sobre «FANG FORM».

Se dibuja a 4 veces el tamaño y se reduce al final, para que los bordes salgan suaves.

Resultado: arte/logo.png
Uso (con el .venv del proyecto: Pillow y numpy):
  .venv\\Scripts\\python herramientas\\generar_logo.py
"""

from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

PROYECTO = Path(__file__).resolve().parent.parent
DESTINO = PROYECTO / "arte" / "logo.png"
FUENTE = Path("C:/Windows/Fonts/CASTELAR.TTF")
TAMANO = 400
E = 4  # escala de trabajo
S = TAMANO * E

rng = np.random.default_rng(162)  # el conjunto del Colmillo es el 162: siempre sale igual

YY, XX = np.mgrid[0:S, 0:S].astype(np.float32) / E  # coordenadas de diseño (0-400)


# ------------------------------------------------------------------------------------------
# Utilidades
# ------------------------------------------------------------------------------------------

def p(x, y):
    return (x * E, y * E)


def mascara(dibujar) -> np.ndarray:
    """Máscara 0-1 a partir de una función que dibuja en blanco sobre un ImageDraw."""
    imagen = Image.new("L", (S, S), 0)
    dibujar(ImageDraw.Draw(imagen))
    return np.asarray(imagen, dtype=np.float32) / 255


def desenfocar(a: np.ndarray, sigma: float) -> np.ndarray:
    """Desenfoque gaussiano aproximado (tres pasadas de caja), sigma en unidades de diseño."""
    sigma *= E
    if sigma < 0.5:
        return a
    r = max(1, int(round(((4 * sigma * sigma + 1) ** 0.5 - 1) / 2)))
    for eje in (0, 1):
        a = np.moveaxis(a, eje, 0)
        for _ in range(3):
            relleno = [(r + 1, r)] + [(0, 0)] * (a.ndim - 1)
            c = np.cumsum(np.pad(a, relleno, mode="edge"), axis=0)
            a = (c[2 * r + 1:] - c[:-2 * r - 1]) / (2 * r + 1)
        a = np.moveaxis(a, 0, eje)
    return a


def mapa(valores: np.ndarray, paradas, colores) -> np.ndarray:
    """Pasa valores 0-1 a colores RGB interpolando entre paradas."""
    colores = np.asarray(colores, dtype=np.float32) / 255
    return np.stack([np.interp(valores, paradas, colores[:, c]) for c in range(3)], axis=-1)


def pintar(lienzo, m, color):
    m = m[..., None]
    return lienzo * (1 - m) + np.asarray(color, dtype=np.float32) * m


def sumar_luz(lienzo, luz):
    """Mezcla «screen»: aclara sin quemar."""
    return 1 - (1 - lienzo) * (1 - np.clip(luz, 0, 1))


def relieve(m: np.ndarray, radio: float, fuerza: float = 1.0) -> np.ndarray:
    """Sombreado de relieve (luz desde arriba a la izquierda), de -1 a 1 aprox."""
    altura = desenfocar(m, radio)
    gy, gx = np.gradient(altura)
    luz = (-gx - gy) * (E * radio * 2.2) * fuerza
    return np.clip(luz, -1, 1)


ORO = ([0, 0.3, 0.55, 0.8, 1], [(40, 22, 6), (122, 74, 20), (205, 150, 52), (250, 214, 120), (255, 246, 210)])
METAL_SERPIENTE = ([0, 0.35, 0.65, 1], [(16, 6, 34), (66, 30, 118), (138, 84, 206), (236, 212, 255)])
MARFIL = ([0, 0.4, 0.75, 1], [(70, 58, 42), (170, 152, 118), (236, 228, 204), (255, 255, 248)])


def material(m, paleta, radio, base=0.5, fuerza=1.0, brillo_vertical=0.0, y0=0, y1=400):
    """Relleno con volumen: tono base + relieve (+ un degradado de arriba abajo)."""
    t = base + 0.42 * relieve(m, radio, fuerza)
    if brillo_vertical:
        t = t + brillo_vertical * (0.5 - np.clip((YY - y0) / (y1 - y0), 0, 1))
    return mapa(np.clip(t, 0, 1), *paleta)


def borde(m: np.ndarray, grosor: float) -> np.ndarray:
    """Anillo exterior de una máscara (para marcos y contornos)."""
    # Se erosiona con un desenfoque y un umbral (más rápido que MinFilter); fuera de la imagen
    # cuenta como vacío, para que también haya borde junto a los límites del lienzo.
    g = int(grosor * E) + 4
    ampliada = np.pad(m, g)
    dentro = desenfocar(ampliada, grosor / 2)[g:-g, g:-g]
    dentro = np.clip((dentro - 0.97) * 40, 0, 1)
    return np.clip(m - dentro, 0, 1)


def bezier(p0, p1, p2, pasos=120):
    t = np.linspace(0, 1, pasos)[:, None]
    return (1 - t) ** 2 * np.array(p0) + 2 * (1 - t) * t * np.array(p1) + t ** 2 * np.array(p2)


def colmillo(base, control, punta, ancho):
    centro = bezier(base, control, punta)
    d = np.gradient(centro, axis=0)
    n = np.stack([-d[:, 1], d[:, 0]], axis=1) / np.linalg.norm(d, axis=1, keepdims=True)
    w = ancho / 2 * (1 - np.linspace(0, 1, len(centro))) ** 0.75
    izq = centro + n * w[:, None]
    der = centro - n * w[:, None]
    return [p(*q) for q in np.concatenate([izq, der[::-1]])]


# ------------------------------------------------------------------------------------------
# Dibujo
# ------------------------------------------------------------------------------------------

def main() -> None:
    # --- Fondo: cueva turquesa, oscura en los bordes, con manchas como de pintura ---
    distancia = np.hypot(XX - 200, (YY - 175) * 1.1) / 260
    base = mapa(np.clip(distancia, 0, 1), [0, 0.45, 1], [(26, 92, 88), (10, 44, 46), (3, 12, 14)])
    ruido = desenfocar(rng.standard_normal((S, S)).astype(np.float32), 18)
    ruido = ruido / (np.abs(ruido).max() + 1e-6)
    detalle = desenfocar(rng.standard_normal((S, S)).astype(np.float32), 4)
    detalle = detalle / (np.abs(detalle).max() + 1e-6)
    lienzo = np.clip(base * (1 + 0.35 * ruido + 0.12 * detalle)[..., None], 0, 1)
    # Niebla clara abajo, como agua de la cueva.
    niebla = np.exp(-(((YY - 300) / 60) ** 2)) * np.exp(-(((XX - 200) / 170) ** 2))
    lienzo = sumar_luz(lienzo, niebla[..., None] * np.array([0.05, 0.22, 0.2]))

    # --- Medallón con remolino mágico ---
    cx, cy, radio = 200, 172, 130
    rho = np.hypot(XX - cx, YY - cy)
    theta = np.arctan2(YY - cy, XX - cx)
    dentro = np.clip(radio - rho + 0.5, 0, 1)
    espiral = 0.5 + 0.5 * np.cos(5 * theta + 7.5 * np.log(rho / radio + 0.05))
    espiral = espiral ** 2.2 * np.clip(1.1 - rho / radio, 0, 1)
    morado = np.array([0.62, 0.18, 0.95])
    turquesa = np.array([0.1, 0.85, 0.8])
    mezcla = np.clip(rho / radio, 0, 1)[..., None]
    remolino = espiral[..., None] * (morado * mezcla + turquesa * (1 - mezcla)) * 1.4
    nucleo = np.exp(-((rho / 30) ** 2))[..., None] * np.array([0.75, 1.0, 1.0])
    fondo_medallon = mapa(np.clip(rho / radio, 0, 1), [0, 1], [(30, 12, 50), (6, 4, 18)])
    interior = sumar_luz(sumar_luz(fondo_medallon, remolino), nucleo)
    lienzo = lienzo * (1 - dentro[..., None]) + interior * dentro[..., None]
    # Luz del remolino que se escapa fuera del medallón.
    halo = desenfocar(espiral * dentro, 14)[..., None] * morado * 1.2
    lienzo = sumar_luz(lienzo, halo * (1 - dentro[..., None]))

    anillo = np.clip(radio + 13 - rho, 0, 1) * np.clip(rho - radio + 0.5, 0, 1)
    lienzo = pintar(lienzo, desenfocar(anillo, 4) * 0.8, (0, 0, 0))  # sombra
    lienzo = pintar(lienzo, anillo, 0) + anillo[..., None] * material(anillo, ORO, 3, base=0.62)

    # --- Colmillos de marfil (debajo de la cabeza) ---
    colmillos = mascara(lambda d: (
        d.polygon(colmillo((150, 58), (122, 200), (172, 284), 46), fill=255),
        d.polygon(colmillo((250, 58), (278, 200), (228, 284), 46), fill=255),
    ))
    lienzo = sumar_luz(lienzo, desenfocar(colmillos, 9)[..., None] * turquesa * 0.9)
    lienzo = pintar(lienzo, desenfocar(colmillos, 3) * 0.7, (0, 0, 0))
    marfil = material(colmillos, MARFIL, 7, base=0.62, fuerza=1.3, brillo_vertical=0.25, y0=58, y1=284)
    lienzo = lienzo * (1 - colmillos[..., None]) + marfil * colmillos[..., None]

    # --- Cabeza de la serpiente: media luna de metal violeta, con escamas y borde dorado ---
    cabeza = mascara(lambda d: d.ellipse([*p(50, 24), *p(350, 196)], fill=255))
    hueco = mascara(lambda d: d.ellipse([*p(76, 78), *p(324, 246)], fill=255))
    corte = mascara(lambda d: d.rectangle([*p(0, 140), *p(400, 400)], fill=255))
    cabeza = np.clip(cabeza - hueco - corte, 0, 1)
    cabeza = np.asarray(Image.fromarray((cabeza * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.2 * E)),
                        dtype=np.float32) / 255
    cabeza = np.clip((cabeza - 0.5) * 4 + 0.5, 0, 1)  # bordes suaves pero nítidos
    lienzo = pintar(lienzo, desenfocar(cabeza, 5) * 0.85, (0, 0, 0))
    # Escamas: filas de semicírculos al tresbolillo; cada escama, clara arriba y oscura en su
    # borde de abajo.
    tam = 9.0
    fila = np.floor(YY / (tam * 0.62))
    u = (XX + (fila % 2) * tam / 2) % tam / tam - 0.5
    v = (YY % (tam * 0.62)) / (tam * 0.62)
    escamas = np.clip(1 - np.hypot(u * 2, v * 1.6), 0, 1) ** 0.6
    metal = material(cabeza, METAL_SERPIENTE, 6, base=0.5, fuerza=1.2)
    metal *= (0.62 + 0.5 * escamas)[..., None]
    lienzo = lienzo * (1 - cabeza[..., None]) + metal * cabeza[..., None]
    filo = borde(cabeza, 3.2)
    lienzo = lienzo * (1 - filo[..., None]) + material(filo, ORO, 1.5, base=0.66) * filo[..., None]

    # --- Placa con el nombre: «DRUID» pequeño encima de «FANG FORM» ---
    placa = mascara(lambda d: d.polygon([p(30, 337), p(58, 300), p(342, 300), p(370, 337), p(342, 374), p(58, 374)], fill=255))
    lienzo = pintar(lienzo, desenfocar(placa, 5) * 0.9, (0, 0, 0))
    fondo_placa = mapa(np.clip((YY - 300) / 74, 0, 1), [0, 1], [(18, 52, 52), (4, 16, 18)])
    lienzo = lienzo * (1 - placa[..., None]) + fondo_placa * placa[..., None]
    marco_placa = borde(placa, 5)
    lienzo = lienzo * (1 - marco_placa[..., None]) + material(marco_placa, ORO, 2.5, base=0.6) * marco_placa[..., None]

    def rotulo(lienzo, texto, y, tamano, grosor_contorno):
        fuente = ImageFont.truetype(str(FUENTE), int(tamano * E))
        caja = ImageDraw.Draw(Image.new("L", (1, 1))).textbbox((0, 0), texto, font=fuente, anchor="mm")
        letras = mascara(lambda d: d.text(p(200, y), texto, font=fuente, anchor="mm", fill=255))
        contorno = mascara(lambda d: d.text(p(200, y), texto, font=fuente, anchor="mm", fill=255,
                                             stroke_width=int(grosor_contorno * E), stroke_fill=255))
        lienzo = pintar(lienzo, desenfocar(contorno, 2.5) * 0.9, (0, 0, 0))
        lienzo = pintar(lienzo, contorno, (0.06, 0.03, 0.0))
        alto = (caja[3] - caja[1]) / E / 2
        oro = material(letras, ORO, 1.2, base=0.66, brillo_vertical=0.5, y0=y - alto, y1=y + alto)
        return lienzo * (1 - letras[..., None]) + oro * letras[..., None], (caja[2] - caja[0]) / E

    lienzo, ancho = rotulo(lienzo, "DRUID", 318, 15, 1.4)
    # Dos rayas doradas a los lados de «DRUID».
    rayas = mascara(lambda d: (
        d.rectangle([*p(200 - ancho / 2 - 40, 317), *p(200 - ancho / 2 - 9, 319.5)], fill=255),
        d.rectangle([*p(200 + ancho / 2 + 9, 317), *p(200 + ancho / 2 + 40, 319.5)], fill=255),
    ))
    lienzo = lienzo * (1 - rayas[..., None]) + material(rayas, ORO, 0.6, base=0.62) * rayas[..., None]
    lienzo, _ = rotulo(lienzo, "FANG FORM", 349, 31, 2.2)

    # --- Marco exterior dorado con tachones en las esquinas ---
    exterior = mascara(lambda d: d.rounded_rectangle([*p(0, 0), *p(399.75, 399.75)], radius=22 * E, fill=255))
    marco = borde(exterior, 13)
    lienzo = pintar(lienzo, desenfocar(borde(exterior, 20), 4) * 0.8, (0, 0, 0))
    lienzo = lienzo * (1 - marco[..., None]) + material(marco, ORO, 4, base=0.58) * marco[..., None]
    for tx, ty in ((24, 24), (376, 24), (24, 376), (376, 376)):
        tachon = mascara(lambda d, tx=tx, ty=ty: d.ellipse([*p(tx - 9, ty - 9), *p(tx + 9, ty + 9)], fill=255))
        lienzo = pintar(lienzo, desenfocar(tachon, 2.5) * 0.8, (0, 0, 0))
        joya = material(tachon, ([0, 0.5, 1], [(30, 8, 60), (150, 60, 230), (240, 210, 255)]), 3, base=0.55, fuerza=1.4)
        lienzo = lienzo * (1 - tachon[..., None]) + joya * tachon[..., None]
        aro = borde(tachon, 2.2)
        lienzo = lienzo * (1 - aro[..., None]) + material(aro, ORO, 1, base=0.65) * aro[..., None]

    # Fuera de las esquinas redondeadas: transparente.
    rgba = np.dstack([np.clip(lienzo, 0, 1), exterior])
    imagen = Image.fromarray((rgba * 255).round().astype(np.uint8), "RGBA")
    imagen = imagen.resize((TAMANO, TAMANO), Image.Resampling.LANCZOS)
    imagen = imagen.filter(ImageFilter.UnsharpMask(radius=1.2, percent=60, threshold=2))
    DESTINO.parent.mkdir(parents=True, exist_ok=True)
    imagen.save(DESTINO, format="PNG")
    print(f"Logo guardado: {DESTINO.relative_to(PROYECTO)} ({TAMANO}x{TAMANO})")


if __name__ == "__main__":
    main()
