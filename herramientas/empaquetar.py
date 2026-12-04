"""Crea el .zip del addon para publicarlo (CurseForge, Wago…).

Dentro del .zip va solo la carpeta DruidFangForm/ (lo que el jugador copia en AddOns) más la
licencia (LICENSE de la raíz, como DruidFangForm/LICENSE.txt). Nada de arte/, herramientas/,
README ni notas. La versión se lee del .toc (## Version).

Resultado: .release/DruidFangForm-<versión>.zip (la carpeta .release/ está en .gitignore).

Uso (no necesita librerías; vale el .venv del proyecto o el Python del sistema):
  .venv\\Scripts\\python herramientas\\empaquetar.py
"""

import re
import sys
import zipfile
from pathlib import Path

PROYECTO = Path(__file__).resolve().parent.parent
ADDON = PROYECTO / "DruidFangForm"
TOC = ADDON / "DruidFangForm.toc"
LICENCIA = PROYECTO / "LICENSE"
DESTINO = PROYECTO / ".release"

# Archivos que Windows u otros sistemas dejan en las carpetas y no deben publicarse.
IGNORAR = {"thumbs.db", "desktop.ini", ".ds_store"}


def leer_version() -> str:
    texto = TOC.read_text(encoding="utf-8")
    encontrado = re.search(r"^## Version:\s*(\S+)", texto, re.MULTILINE)
    if not encontrado:
        sys.exit(f"No encuentro '## Version:' en {TOC.relative_to(PROYECTO)}")
    return encontrado.group(1)


def main() -> None:
    version = leer_version()
    DESTINO.mkdir(exist_ok=True)
    zip_ruta = DESTINO / f"DruidFangForm-{version}.zip"

    archivos = sorted(
        p for p in ADDON.rglob("*") if p.is_file() and p.name.lower() not in IGNORAR
    )
    with zipfile.ZipFile(zip_ruta, "w", compression=zipfile.ZIP_DEFLATED) as z:
        for archivo in archivos:
            # Rutas con «/», como manda el formato zip (no «\» de Windows).
            z.write(archivo, archivo.relative_to(PROYECTO).as_posix())
        z.write(LICENCIA, "DruidFangForm/LICENSE.txt")

    print(f"Paquete: {zip_ruta.relative_to(PROYECTO)} ({len(archivos) + 1} archivos, versión {version})")


if __name__ == "__main__":
    main()
