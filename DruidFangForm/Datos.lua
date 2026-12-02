-- Datos fijos: las piezas del conjunto, los huecos de equipo y la forma felina.
local _, ns = ...

-- Conjunto «Abrazo de la víbora» (Embrace of the Viper), de los Druidas del Colmillo de las
-- Cuevas de los Lamentos. Id. de conjunto 162. Ids. de objeto comprobados en la base de datos
-- de Wowhead para Forever el 2026-12-01. Si Blizzard añade o cambia piezas, EsPieza() también
-- reconoce cualquier objeto cuyo conjunto sea el 162.
ns.PIEZAS = {
    [6473] = true,  -- Armor of the Fang (pecho)
    [10410] = true, -- Leggings of the Fang (piernas)
    [10411] = true, -- Footpads of the Fang (pies)
    [10412] = true, -- Belt of the Fang (cintura)
    [10413] = true, -- Gloves of the Fang (manos)
}
ns.ID_CONJUNTO = 162

-- Quién guarda cada pieza en las Cuevas de los Lamentos (por hueco). Fuentes, 2026-12-02: el
-- botín por jefe del addon DungeonNav (Forever) y guías de Forever (foreverchanges.pro,
-- conquestcapped.com), que coinciden. Los nombres son iguales en inglés y en español.
-- Los guantes no los suelta ningún jefe: caen de los enemigos comunes de la cueva (las
-- fuentes no se ponen de acuerdo en si de cualquiera o solo de los Druidas del Colmillo).
-- Sin probabilidades: las publicadas son de Classic y pueden no valer en Forever.
ns.ORIGEN_PIEZA = {
    [5] = "Lord Pythas",     -- Armor of the Fang (PNJ 3670)
    [6] = "Lady Anacondra",  -- Belt of the Fang (PNJ 3671)
    [7] = "Lord Cobrahn",    -- Leggings of the Fang (PNJ 3669)
    [8] = "Lord Serpentis",  -- Footpads of the Fang (PNJ 3673)
    [10] = nil,              -- Gloves of the Fang: enemigos comunes
}

-- Huecos de equipo que ocupa el conjunto: pecho, cintura, piernas, pies y manos.
ns.HUECOS = { 5, 6, 7, 8, 10 }
-- Orden en la ventana, como en la del personaje: pecho, manos, cintura, piernas, pies.
ns.HUECOS_VENTANA = { 5, 10, 6, 7, 8 }
ns.TIPO_POR_HUECO = {
    [5] = "INVTYPE_CHEST",
    [6] = "INVTYPE_WAIST",
    [7] = "INVTYPE_LEGS",
    [8] = "INVTYPE_FEET",
    [10] = "INVTYPE_HAND",
}
-- Fondo de cada hueco vacío: el mismo de la ventana del personaje.
ns.TEXTURA_HUECO = {
    [5] = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Chest",
    [6] = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Waist",
    [7] = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Legs",
    [8] = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Feet",
    [10] = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Hands",
}
-- Fondo de la ventana: la pantalla de carga de las Cuevas de los Lamentos, del propio juego.
ns.FONDO_VENTANA = "Interface\\Glues\\LoadingScreens\\LoadScreenWailingCaverns"
ns.HUECO_POR_TIPO = {
    INVTYPE_CHEST = 5,
    INVTYPE_ROBE = 5,
    INVTYPE_WAIST = 6,
    INVTYPE_LEGS = 7,
    INVTYPE_FEET = 8,
    INVTYPE_HAND = 10,
}

ns.HECHIZO_FORMA_FELINA = 768
ns.FORMA_FELINA = 1 -- lo que devuelve GetShapeshiftFormID() en forma felina

ns.NOMBRE_MACRO = "Fang Form"

-- Iconos (elegidos por el usuario el 2026-12-01):
-- - Botón de la barra de formas: el de Curar veneno del druida pasado a la paleta azul de las
--   formas. Archivo propio, generado con herramientas/generar_icono.py.
-- - Macro de las barras de acción: el ojo de serpiente (Aspect of the Viper). Las macros solo
--   admiten iconos del propio juego, no archivos de un addon.
ns.ICONO_BOTON = "Interface\\AddOns\\DruidFangForm\\Media\\FangForm"
ns.RUTA_ICONO_MACRO = "Interface\\Icons\\Ability_Hunter_AspectOfTheViper"
ns.ID_ICONO_MACRO = 132160
ns.COMANDO_ALTERNAR = "/dff toggle"
