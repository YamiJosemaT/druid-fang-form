"""Enlaza los addons de este proyecto con la carpeta AddOns de WoW Forever.

Crea, para cada addon del proyecto, una unión de directorio (junction) en
  <WoW>\\_forever_\\Interface\\AddOns\\<NombreAddon>
que apunta a la carpeta del addon dentro del proyecto. Así WoW carga
directamente lo que se edita aquí: basta con /reload en el juego.

Una junction no necesita permisos de administrador. Al borrarla solo se borra
el enlace, nunca el contenido del proyecto.

Uso:
  py herramientas\\enlazar_addon.py            enlaza (o comprueba) los addons
  py herramientas\\enlazar_addon.py --quitar   quita los enlaces
  py herramientas\\enlazar_addon.py --wow "D:\\Juegos\\World of Warcraft"
"""

import argparse
import os
import string
import subprocess
import sys
from pathlib import Path

PROYECTO = Path(__file__).resolve().parent.parent
CARPETA_CLIENTE = "_forever_"
UBICACIONES_HABITUALES = [
    r"Program Files (x86)\World of Warcraft",
    r"Program Files\World of Warcraft",
    r"World of Warcraft",
    r"Games\World of Warcraft",
    r"Juegos\World of Warcraft",
]


def buscar_wow() -> Path | None:
    """Busca la instalación de WoW: registro de Windows y rutas habituales."""
    try:
        import winreg

        clave = r"SOFTWARE\WOW6432Node\Blizzard Entertainment\World of Warcraft"
        with winreg.OpenKey(winreg.HKEY_LOCAL_MACHINE, clave) as k:
            ruta = Path(winreg.QueryValueEx(k, "InstallPath")[0])
            # InstallPath puede apuntar a una subcarpeta de cliente (_retail_...).
            for candidata in (ruta, ruta.parent):
                if (candidata / CARPETA_CLIENTE).is_dir():
                    return candidata
    except OSError:
        pass
    for letra in string.ascii_uppercase:
        for relativa in UBICACIONES_HABITUALES:
            ruta = Path(f"{letra}:\\") / relativa
            if (ruta / CARPETA_CLIENTE).is_dir():
                return ruta
    return None


def addons_del_proyecto() -> list[Path]:
    """Subcarpetas del proyecto que son un addon: contienen <Nombre>.toc o <Nombre>_*.toc."""
    addons = []
    for carpeta in sorted(PROYECTO.iterdir()):
        if not carpeta.is_dir() or carpeta.name.startswith((".", "_")):
            continue
        nombre = carpeta.name
        if any(
            toc.stem == nombre or toc.stem.startswith(nombre + "_")
            for toc in carpeta.glob("*.toc")
        ):
            addons.append(carpeta)
    return addons


def es_enlace(ruta: Path) -> bool:
    return ruta.is_junction() or ruta.is_symlink()


def destino_del_enlace(ruta: Path) -> Path:
    return Path(os.path.realpath(ruta))


def enlazar(addon: Path, carpeta_addons: Path) -> bool:
    enlace = carpeta_addons / addon.name
    if es_enlace(enlace):
        if destino_del_enlace(enlace) == addon.resolve():
            print(f"  OK   {addon.name}: ya estaba enlazado.")
            return True
        print(f"  !!   {addon.name}: ya hay un enlace que apunta a otro sitio "
              f"({destino_del_enlace(enlace)}). No lo toco.")
        return False
    if enlace.exists():
        print(f"  !!   {addon.name}: ya existe una carpeta real con ese nombre en AddOns "
              f"(¿una versión instalada desde CurseForge?). Desinstálala o muévela y "
              f"vuelve a ejecutar esto. No la toco.")
        return False
    resultado = subprocess.run(
        ["cmd", "/c", "mklink", "/J", str(enlace), str(addon.resolve())],
        capture_output=True, text=True,
    )
    if resultado.returncode != 0:
        print(f"  !!   {addon.name}: no se pudo crear el enlace: "
              f"{(resultado.stderr or resultado.stdout).strip()}")
        return False
    print(f"  NEW  {addon.name}: enlazado.")
    return True


def quitar(addon: Path, carpeta_addons: Path) -> bool:
    enlace = carpeta_addons / addon.name
    if not enlace.exists() and not es_enlace(enlace):
        print(f"  --   {addon.name}: no había enlace.")
        return True
    if not es_enlace(enlace):
        print(f"  !!   {addon.name}: en AddOns hay una carpeta real, no un enlace. No la toco.")
        return False
    os.rmdir(enlace)  # en una junction borra solo el enlace, no el contenido
    print(f"  DEL  {addon.name}: enlace quitado.")
    return True


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--wow", type=Path, help="carpeta de World of Warcraft (si no se encuentra sola)")
    parser.add_argument("--quitar", action="store_true", help="quita los enlaces en vez de crearlos")
    args = parser.parse_args()

    wow = args.wow or buscar_wow()
    if wow is None or not (wow / CARPETA_CLIENTE).is_dir():
        print("No encuentro World of Warcraft con la carpeta _forever_. "
              'Indícala con --wow "ruta\\World of Warcraft".')
        return 1
    carpeta_addons = wow / CARPETA_CLIENTE / "Interface" / "AddOns"
    carpeta_addons.mkdir(parents=True, exist_ok=True)

    addons = addons_del_proyecto()
    if not addons:
        print("Todavía no hay ningún addon en el proyecto (una carpeta con su .toc dentro).")
        return 0

    print(f"AddOns de WoW Forever: {carpeta_addons}")
    accion = quitar if args.quitar else enlazar
    todo_bien = all([accion(addon, carpeta_addons) for addon in addons])
    return 0 if todo_bien else 1


if __name__ == "__main__":
    sys.exit(main())
