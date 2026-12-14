-- Textos en inglés: son la base. Si falta una traducción, se usa el texto en inglés;
-- si falta también aquí, se muestra la propia clave (así se ve enseguida qué falta).
--
-- Tono (decisión del usuario, 2026-12-01): con ambientación, como si hablara el mundo de WoW
-- (los Druidas del Colmillo, el santuario, mudar la piel), pero sin perder claridad en
-- lo que hay que hacer. Los comandos de ayuda (/dff …) se quedan prácticos.
local _, ns = ...

local L = setmetatable({}, {
    __index = function(_, clave)
        return clave
    end,
})
ns.L = L

L["LOADED"] = "v%s. The serpent stirs: type /dff to open the Fang sanctum."
L["NOT_DRUID"] = "Only a druid can hear the serpent's whisper."

L["HELP_TITLE"] = "Commands:"
L["HELP_WINDOW"] = "/dff - open or close the Fang sanctum (also from the minimap)."
L["HELP_MACRO"] = "/dff macro - put the serpent macro on your cursor, for your action bars."
L["HELP_STATUS"] = "/dff status - show your Fang pieces and your current form."
L["HELP_AUTO"] = "/dff auto - turn on/off your gear returning on its own when you leave the serpent."
L["HELP_RESTORE"] = "/dff restore - put your usual gear back on now."
L["HELP_BUTTON"] = "/dff button - show/hide the serpent next to your druid forms."

L["IN_COMBAT"] = "In the heat of battle there's no time to shed your skin."
L["NO_CAT_FORM"] = "You haven't mastered Cat Form yet, and the serpent is born from it."
L["NOT_ALL_MARKED"] = "Fang pieces still missing from the sanctum: %s. Open it with /dff."
L["NOT_CARRIED"] = "You're not carrying: %s"
L["SHIFT_FAILED"] = "The serpent did not awaken, so the Fang returns your usual gear to you."
L["NOT_FOUND"] = "%s was lost along the way: it can't return to you."
L["NOT_A_PIECE"] = "That never belonged to the Druids of the Fang."
L["WRONG_SLOT"] = "That piece doesn't fit this slot."
L["EQUIPPED_ALWAYS_MARKED"] = "The Fang pieces you're wearing already belong to the sanctum."
L["PROTECTED_NO_SELL"] = "The Fang guards this item: no merchant will take it."

L["MACRO_CREATED"] = "The serpent has left its mark: macro \"%s\" in your character macros. Type /dff macro to bring it to your bars."
L["MACRO_FULL"] = "No free character macro slot. Free one up and type /dff macro."

L["AUTO_ON"] = "When you shed your skin, your usual gear will return to you on its own."
L["AUTO_OFF"] = "Your usual gear will only return with the button (or /dff restore)."
L["BUTTON_ON"] = "The serpent returns to your druid forms."
L["BUTTON_OFF"] = "The serpent hides from your forms. The macro is still awake."

L["STATUS_ACTIVE"] = "You slither as the serpent."
L["STATUS_READY"] = "The serpent awaits beside your druid forms."
L["STATUS_NEED_MARKS"] = "Gather the five pieces here and the serpent will awaken beside your forms."
L["STATUS_PIECES"] = "Fang pieces worn: %d/%d"
L["STATUS_PENDING"] = "Your usual gear awaits: it will return when you shed your skin."
L["TOOLTIP_HINT"] = "Click: awaken or lull the serpent. It won't answer in combat."
L["TOOLTIP_DRAG"] = "Shift + drag: move."
L["TOOLTIP_PROTECTED"] = "Under the protection of the Fang"

L["WINDOW_INTRO"] = "Naralex's nightmare turned his disciples into the Druids of the Fang. Offer their pieces here: drag them to their slot or right-click them in your bags. They stay safe from merchants."
L["WINDOW_INTRO_SEALED"] = "The Druids of the Fang open their sanctum only to those who share their gift. For everyone else, the Wailing Caverns stay silent."
L["WINDOW_PLACE"] = "~ Wailing Caverns · The Barrens ~"
L["SOURCE_BOSS"] = "Guarded by %s, in the Wailing Caverns."
L["SOURCE_TRASH"] = "No leader of the Fang guards it: it's carried by the common foes of the Wailing Caverns."
L["SLOT_EMPTY"] = "Awaiting its piece"
L["SLOT_SEALED"] = "Sealed"
L["SLOT_EQUIPPED"] = "Worn"
L["SLOT_IN_BAGS"] = "In your bags · safe"
L["SLOT_NOT_CARRIED"] = "Lost: you're not carrying it"
L["SLOT_HINT_MARK"] = "Drag the Fang piece here, or right-click it in your bags."
L["SLOT_HINT_UNMARK"] = "Right-click: release it to the world (no longer protected)."
L["OPTION_AUTO"] = "Get my gear back when I leave the serpent"
L["OPTION_BUTTON"] = "The serpent beside my druid forms"
L["OPTION_MINIMAP"] = "The fang beside the minimap"
L["SPELL_NAME"] = "Serpent Form"
L["SPELL_SUBTEXT"] = "Form of the Fang"
L["SPELL_DESC"] = "You wrap yourself in the Fang pieces and become a serpent; use it again to shed your skin. Drag it to your action bars."
L["SPELL_TOOLTIP"] = "You wrap yourself in the Fang pieces and take the form of a serpent. Use it again to shed your skin and get your usual gear back. It won't answer in combat."
L["SPELL_DRAG_HINT"] = "Drag it to an action bar, or click to pick it up."
L["MINIMAP_TOOLTIP"] = "Click: open the Fang sanctum."
