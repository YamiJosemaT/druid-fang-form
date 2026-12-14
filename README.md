# Druid: Fang Form

*[Leer en español](README.es.md)*

An addon for **World of Warcraft: Forever** that lets druids keep the **serpent form** of the
Fang set for the whole game.

In Wailing Caverns, a druid who wears the five pieces of the Druids of the Fang set
(*Embrace of the Viper*) turns into a serpent in Cat Form. Around level 35 better gear comes
along, and taking off a single piece makes the serpent disappear. This addon keeps the pieces
safe in your bags and gives you **one button** to put them on and take serpent form, and to get
your usual gear back afterwards.

> **Download:** [Druid: Fang Form on CurseForge](https://www.curseforge.com/wow/addons/druid-fang-form) (v1.1.0).

![A druid in serpent form](arte/capturas/serpent-form.png)

## Features

- **Serpent button next to your druid forms.** One click puts on the five Fang pieces and shifts
  into Cat Form: you are a serpent. Another click leaves the form and puts your usual gear back
  on. It works from any other form in a single click, and if you are already in Cat Form it only
  puts on the pieces. Like the other forms, it shows its mana cost and turns dark when you can't
  use it: without enough mana it does nothing, so you never end up wearing the pieces without
  the serpent (and if the shift fails anyway, your gear comes straight back). It does nothing in
  combat, since the game doesn't allow changing armor then.
- **Serpent Form for your action bars.** The Sanctum shows it like a spellbook entry, with its
  icon, name and description: drag it to any action bar (it works the same as the button).
- **The Fang Sanctum:** a classic WoW window with five slots, one per piece. Drag a piece into it,
  or right-click it in your bags while the window is open, to mark it. Pieces stay in your bags;
  they are only marked. The pieces you are wearing are marked automatically. Hover over an empty
  slot to see which Wailing Caverns foe guards that piece. With all five marked, the slots glow
  purple and the serpent button appears next to your forms.
- **Protection from selling.** Marked pieces, and the gear waiting to be put back on, can't be
  sold to a vendor by mistake: right-clicking or dropping them on a merchant does nothing. You can
  still equip them as usual. In the bags they show a small fang and a blue glow, and their tooltip
  says they are under the protection of the Fang.
- **Your gear comes back on its own** if you leave the serpent some other way (another form,
  cancelling it, dying), as soon as you are out of combat. Can be turned off.
- **Minimap icon** and an entry in the minimap's addon menu to open the Sanctum.
- English and Spanish texts.

## Screenshots

*The screenshots come from a Spanish game client, so the addon's texts appear in Spanish.*

| The Fang Sanctum, with all five pieces | The serpent button next to the forms | Protected pieces in the bags |
|---|---|---|
| ![The Fang Sanctum](arte/capturas/fang-sanctum.png) | ![Serpent button](arte/capturas/form-button.png) | ![Bag protection](arte/capturas/bag-protection.png) |

## Installation

1. Download the addon and copy the `DruidFangForm` folder into
   `World of Warcraft\_forever_\Interface\AddOns\`.
2. Start the game (or log out to the character screen and back in) and make sure
   *Druid: Fang Form* is enabled in the AddOns list.

## Usage

1. Open the Sanctum with the minimap icon or `/dff`.
2. Mark your five Fang pieces: drag them into the window, or right-click them in your bags.
3. Click the serpent button that appears next to your druid forms. Click it again to get your
   usual gear back. If you'd rather have it on your action bars, drag *Serpent Form* from the
   Sanctum onto one.

Commands (`/dff` or `/fangform`):

| Command | What it does |
|---|---|
| `/dff` | Open or close the Sanctum. |
| `/dff macro` | Put the serpent macro on your cursor, to drop it on an action bar. |
| `/dff status` | Show your Fang pieces and the current state. |
| `/dff auto` | Turn the automatic gear return on or off. |
| `/dff restore` | Put your usual gear back on now. |
| `/dff button` | Show or hide the button next to your druid forms. |
| `/dff help` | List the commands. |

## Requirements and compatibility

- World of Warcraft: Forever, interface 16001 (game version 1.60.1). Druids only: on other
  classes the sanctum appears sealed and you can only hide the minimap icon (per character).
- The fang marks and the selling protection work with Blizzard's default bags. Bag addons such as
  Bagnon or Baganator are not supported yet. The tooltip line works with any bags.

## Safety

The addon only uses the game's official API, and does only what a player could do by hand:

- Changing form always requires your click, on a Blizzard secure button or a regular macro.
- Gear is changed with the same function the game's `/equip` command uses, and only out of combat.
- The selling protection puts a frame of its own over protected items while a vendor is open. It
  doesn't change or replace any Blizzard function.

It follows Blizzard's UI Add-On Development Policy: free, with readable code, and no
advertising or donation requests in the game.

## Development

- `DruidFangForm/`: the addon itself (Lua). This is the folder that gets published.
- `herramientas/enlazar_addon.py` (or `Enlazar addon con WoW.bat`): links the addon folder into
  the game's `AddOns` folder with a directory junction, so changes show up with `/reload`.
- `herramientas/generar_icono.py`: rebuilds the button icon (`DruidFangForm/Media/FangForm.tga`)
  from `arte/`. Needs Python with Pillow.
- `herramientas/generar_logo.py`: draws the CurseForge project logo (`arte/logo.png`, 400x400).
  It's an original drawing, with no Blizzard art. Needs Pillow and numpy.
- `herramientas/empaquetar.py`: builds the release `.zip` (in `.release/`) with the addon folder
  and the license.

## License

[MIT](LICENSE). The embedded libraries keep their own licenses.

## Credits

- Embedded libraries: LibStub, CallbackHandler-1.0 (Ace3), LibDataBroker-1.1 and LibDBIcon-1.0.
  Their licenses are kept in `DruidFangForm/Libs/`.
- Icons and textures come from World of Warcraft. The button icon is a recolored version of the
  druid's *Cure Poison* icon.
- World of Warcraft is a trademark of Blizzard Entertainment. This addon is a fan project, not
  affiliated with or endorsed by Blizzard.

Author: [YamiJosemaT](https://github.com/YamiJosemaT).
