-- Textos en español (España y México). Solo se cargan si el cliente está en español.
--
-- Tono (decisión del usuario, 2026-12-01): con ambientación, como si hablara el mundo de WoW
-- (los Druidas del Colmillo, el santuario, mudar la piel), pero sin perder claridad en
-- lo que hay que hacer. Los comandos de ayuda (/dff …) se quedan prácticos.
local _, ns = ...

local idioma = GetLocale()
if idioma ~= "esES" and idioma ~= "esMX" then
    return
end

local L = ns.L

L["LOADED"] = "v%s. La serpiente despierta: escribe /dff para abrir el santuario del Colmillo."
L["NOT_DRUID"] = "Solo un druida puede oír el susurro de la serpiente."

L["HELP_TITLE"] = "Comandos:"
L["HELP_WINDOW"] = "/dff - abre o cierra el santuario del Colmillo (también desde el minimapa)."
L["HELP_MACRO"] = "/dff macro - te da la macro de la serpiente en el cursor, para tus barras de acción."
L["HELP_STATUS"] = "/dff status - muestra tus piezas del Colmillo y en qué forma estás."
L["HELP_AUTO"] = "/dff auto - activa o desactiva que tu equipo vuelva solo al abandonar la serpiente."
L["HELP_RESTORE"] = "/dff restore - vuelve a ponerte ahora tu equipo de siempre."
L["HELP_BUTTON"] = "/dff button - muestra u oculta la serpiente junto a tus formas de druida."

L["IN_COMBAT"] = "En pleno combate no hay tiempo para mudar la piel."
L["NO_CAT_FORM"] = "Aún no dominas la forma felina, y la serpiente nace de ella."
L["NOT_ALL_MARKED"] = "Faltan piezas del Colmillo por ofrecer al santuario: %s. Ábrelo con /dff."
L["NOT_CARRIED"] = "No llevas contigo: %s"
L["CLICK_AGAIN"] = "Las piezas del Colmillo ya te cubren. Pulsa otra vez para despertar a la serpiente."
L["NOT_FOUND"] = "%s se ha perdido por el camino: ya no puede volver a ti."
L["NOT_A_PIECE"] = "Eso no perteneció nunca a los Druidas del Colmillo."
L["WRONG_SLOT"] = "Esa pieza no encaja en este hueco."
L["EQUIPPED_ALWAYS_MARKED"] = "Las piezas del Colmillo que llevas puestas ya pertenecen al santuario."
L["PROTECTED_NO_SELL"] = "El Colmillo guarda este objeto: ningún mercader se lo llevará."

L["MACRO_CREATED"] = "La serpiente ha dejado su marca: macro «%s» en tus macros de personaje. Escribe /dff macro para llevarla a tus barras."
L["MACRO_FULL"] = "No queda hueco en tus macros de personaje. Libera uno y escribe /dff macro."

L["AUTO_ON"] = "Al mudar la piel, tu equipo de siempre volverá a ti solo."
L["AUTO_OFF"] = "Tu equipo de siempre solo volverá a ti con el botón (o con /dff restore)."
L["BUTTON_ON"] = "La serpiente vuelve a tus formas de druida."
L["BUTTON_OFF"] = "La serpiente se oculta de tus formas. La macro sigue despierta."

L["STATUS_ACTIVE"] = "Te deslizas como la serpiente."
L["STATUS_READY"] = "La serpiente aguarda junto a tus formas de druida."
L["STATUS_NEED_MARKS"] = "Reúne aquí las cinco piezas y la serpiente despertará junto a tus formas."
L["STATUS_PIECES"] = "Piezas del Colmillo puestas: %d/%d"
L["STATUS_PENDING"] = "Tu equipo de siempre te espera: volverá a ti cuando mudes la piel."
L["TOOLTIP_HINT"] = "Clic: despertar o dormir a la serpiente. En combate no responde."
L["TOOLTIP_DRAG"] = "Mayús + arrastrar: mover."
L["TOOLTIP_PROTECTED"] = "Bajo la protección del Colmillo"

L["WINDOW_INTRO"] = "La pesadilla de Naralex hizo de sus discípulos los Druidas del Colmillo. Ofrece aquí sus piezas: arrástralas a su hueco o pulsa con el botón derecho sobre ellas en tus bolsas. Seguirán a salvo de los mercaderes."
L["WINDOW_INTRO_SEALED"] = "Los Druidas del Colmillo solo abren su santuario a quien comparte su don. Para los demás, las Cuevas de los Lamentos guardan silencio."
L["WINDOW_PLACE"] = "~ Cuevas de los Lamentos · Los Baldíos ~"
L["SOURCE_BOSS"] = "La custodia %s, en las Cuevas de los Lamentos."
L["SOURCE_TRASH"] = "Ningún líder del Colmillo la custodia: la llevan los enemigos comunes de las Cuevas de los Lamentos."
L["SLOT_EMPTY"] = "Espera su pieza"
L["SLOT_SEALED"] = "Sellado"
L["SLOT_EQUIPPED"] = "La llevas puesta"
L["SLOT_IN_BAGS"] = "En tus bolsas · a salvo"
L["SLOT_NOT_CARRIED"] = "Perdida: no la llevas contigo"
L["SLOT_HINT_MARK"] = "Arrastra aquí la pieza del Colmillo, o pulsa con el botón derecho sobre ella en tus bolsas."
L["SLOT_HINT_UNMARK"] = "Botón derecho: devolverla al mundo (deja de estar protegida)."
L["OPTION_AUTO"] = "Recuperar mi equipo al abandonar la serpiente"
L["OPTION_BUTTON"] = "La serpiente junto a mis formas de druida"
L["OPTION_MINIMAP"] = "El colmillo junto al minimapa"
L["SPELL_NAME"] = "Forma de serpiente"
L["SPELL_SUBTEXT"] = "Forma del Colmillo"
L["SPELL_DESC"] = "Te cubres con las piezas del Colmillo y te conviertes en serpiente; úsala otra vez para mudar la piel. Arrástrala a tus barras de acción."
L["SPELL_TOOLTIP"] = "Te cubres con las piezas del Colmillo y adoptas la forma de serpiente. Úsala otra vez para mudar la piel y recuperar tu equipo de siempre. En combate no responde."
L["SPELL_DRAG_HINT"] = "Arrástrala a una barra de acción, o haz clic para cogerla."
L["MINIMAP_TOOLTIP"] = "Clic: abrir el santuario del Colmillo."
