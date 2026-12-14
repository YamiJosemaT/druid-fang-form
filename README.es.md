# Druid: Fang Form

*[Read in English](README.md)*

Un addon para **World of Warcraft: Forever** que permite a los druidas seguir usando la
**forma de serpiente** del conjunto del Colmillo durante todo el juego.

En las Cuevas de los Lamentos, un druida que lleva las cinco piezas del conjunto de los Druidas
del Colmillo (*Abrazo de la víbora*) se convierte en serpiente en forma felina. Hacia el nivel 35
aparece equipo mejor, y basta con quitarse una pieza para perder la serpiente. Este addon guarda
las piezas a salvo en tus bolsas y te da **un botón** para ponértelas y adoptar la forma de
serpiente, y para recuperar después tu equipo de siempre.

> **Descarga:** [Druid: Fang Form en CurseForge](https://www.curseforge.com/wow/addons/druid-fang-form) (v1.1.0).

![Un druida en forma de serpiente](arte/capturas/serpent-form.png)

## Funciones

- **Botón de la serpiente junto a tus formas de druida.** Un clic se pone las cinco piezas del
  Colmillo y adopta la forma felina: eres una serpiente. Otro clic sale de la forma y te vuelve a
  poner tu equipo de siempre. Funciona desde cualquier otra forma con un solo clic, y si ya estás
  en forma felina solo se pone las piezas. Como las demás formas, muestra el maná que cuesta y se
  apaga cuando no se puede usar: sin maná suficiente no hace nada, así que nunca te quedas con las
  piezas puestas sin la serpiente (y si aun así la transformación falla, tu equipo vuelve en el
  acto). En combate no hace nada, porque el juego no deja cambiar de armadura.
- **Forma de serpiente para tus barras de acción.** El santuario la muestra como una entrada del
  libro de hechizos, con su icono, nombre y descripción: arrástrala a cualquier barra de acción
  (funciona igual que el botón).
- **El santuario del Colmillo:** una ventana clásica de WoW con cinco huecos, uno por pieza. Para
  marcar una pieza, arrástrala a la ventana o haz clic derecho sobre ella en las bolsas con la
  ventana abierta. Las piezas siguen en tus bolsas; solo quedan marcadas. Las que llevas puestas se
  marcan solas. Si pasas el ratón por un hueco vacío, verás qué enemigo de las Cuevas de los
  Lamentos guarda esa pieza. Con las cinco marcadas, los huecos brillan en morado y aparece el
  botón de la serpiente junto a tus formas.
- **Protección contra la venta.** Las piezas marcadas, y el equipo que espera a volver a ponerse,
  no se pueden vender por error: el clic derecho o soltarlas en el vendedor no hace nada. Se pueden
  equipar como siempre. En las bolsas llevan un pequeño colmillo y un brillo azul, y su
  descripción indica que están bajo la protección del Colmillo.
- **Tu equipo vuelve solo** si sales de la serpiente de otra manera (otra forma, quitarla,
  morir), en cuanto estés fuera de combate. Se puede desactivar.
- **Icono en el minimapa** y entrada en el menú de addons del minimapa para abrir el santuario.
- Textos en español e inglés.

## Capturas

| El santuario del Colmillo, con las cinco piezas | El botón de la serpiente junto a las formas | Piezas protegidas en las bolsas |
|---|---|---|
| ![El santuario del Colmillo](arte/capturas/fang-sanctum.png) | ![Botón de la serpiente](arte/capturas/form-button.png) | ![Protección en las bolsas](arte/capturas/bag-protection.png) |

## Instalación

1. Descarga el addon y copia la carpeta `DruidFangForm` en
   `World of Warcraft\_forever_\Interface\AddOns\`.
2. Entra en el juego (o sal a la pantalla de personajes y vuelve a entrar) y comprueba que
   *Druid: Fang Form* está activado en la lista de AddOns.

## Uso

1. Abre el santuario con el icono del minimapa o con `/dff`.
2. Marca tus cinco piezas del Colmillo: arrástralas a la ventana o haz clic derecho sobre ellas
   en las bolsas.
3. Pulsa el botón de la serpiente que aparece junto a tus formas de druida. Púlsalo otra vez para
   recuperar tu equipo de siempre. Si prefieres tenerla en tus barras de acción, arrastra
   *Forma de serpiente* desde el santuario a una de ellas.

Comandos (`/dff` o `/fangform`):

| Comando | Qué hace |
|---|---|
| `/dff` | Abre o cierra el santuario. |
| `/dff macro` | Te da la macro de la serpiente en el cursor, para soltarla en una barra de acción. |
| `/dff status` | Muestra tus piezas del Colmillo y el estado actual. |
| `/dff auto` | Activa o desactiva la vuelta automática del equipo. |
| `/dff restore` | Te vuelve a poner ahora tu equipo de siempre. |
| `/dff button` | Muestra u oculta el botón junto a tus formas de druida. |
| `/dff help` | Lista los comandos. |

## Requisitos y compatibilidad

- World of Warcraft: Forever, interfaz 16001 (versión 1.60.1). Solo druidas: en otras clases
  el santuario se ve sellado y solo se puede ocultar el icono del minimapa (por personaje).
- Las marcas de colmillo y la protección contra la venta funcionan con las bolsas de Blizzard.
  Los addons de bolsas como Bagnon o Baganator todavía no son compatibles. La línea del tooltip
  funciona con cualquier tipo de bolsas.

## Seguridad

El addon solo usa la API oficial del juego, y solo hace lo que un jugador podría hacer a mano:

- Cambiar de forma siempre necesita tu clic, en un botón seguro de Blizzard o en una macro normal.
- El equipo se cambia con la misma función que usa el comando `/equip` del juego, y solo fuera de
  combate.
- La protección contra la venta pone un marco propio encima de los objetos protegidos mientras
  hay un vendedor abierto. No cambia ni sustituye ninguna función de Blizzard.

Cumple la política de desarrollo de addons de Blizzard: es gratuito, su código es legible y no
tiene publicidad ni pide donativos dentro del juego.

## Desarrollo

- `DruidFangForm/`: el addon (Lua). Es la carpeta que se publica.
- `herramientas/enlazar_addon.py` (o `Enlazar addon con WoW.bat`): enlaza la carpeta del addon con
  la carpeta `AddOns` del juego mediante una unión de directorio, para ver los cambios con
  `/reload`.
- `herramientas/generar_icono.py`: vuelve a generar el icono del botón
  (`DruidFangForm/Media/FangForm.tga`) a partir de `arte/`. Necesita Python con Pillow.
- `herramientas/generar_logo.py`: dibuja el logo del proyecto para CurseForge
  (`arte/logo.png`, 400x400). Es un dibujo original, sin arte de Blizzard. Necesita Pillow y numpy.
- `herramientas/empaquetar.py`: crea el `.zip` para publicar (`.release/`), con la carpeta del
  addon y la licencia.

## Licencia

[MIT](LICENSE). Las librerías incluidas conservan sus propias licencias.

## Créditos

- Librerías incluidas: LibStub, CallbackHandler-1.0 (Ace3), LibDataBroker-1.1 y LibDBIcon-1.0.
  Sus licencias están en `DruidFangForm/Libs/`.
- Los iconos y texturas son de World of Warcraft. El icono del botón es una versión recoloreada
  del icono de *Curar veneno* del druida.
- World of Warcraft es una marca de Blizzard Entertainment. Este addon es un proyecto de fan, sin
  relación con Blizzard ni respaldado por ella.

Autor: [YamiJosemaT](https://github.com/YamiJosemaT).
