-- La macro «Fang Form»: lo que se arrastra a las barras de acción.
--
-- Es una macro normal, de las que cualquier jugador puede escribir. Su texto depende de en qué
-- estado estás, y el addon lo pone al día (solo fuera de combate) cada vez que cambia:
--   - Sin forma o en otra forma (oso, viaje…):
--       #showtooltip Forma felina   en la barra, el coste de maná y el aspecto de la felina
--       /dff toggle                 el addon se pone el conjunto, si la felina va a salir
--       /cast [nocombat] Forma felina
--   - En forma felina sin el conjunto: solo /dff toggle (ponerse las piezas, sin cambiar de forma).
--   - En forma de serpiente:
--       /dff toggle                 el addon te devuelve tu equipo
--       /cancelform [nocombat]
-- [nocombat] hace que en combate no haga nada. El botón junto a las formas ejecuta el mismo texto.
-- (Hasta la v1.0.0 el texto era fijo y, desde otra forma, hacían falta dos clics.)
local _, ns = ...
local L = ns.L

function ns.NombreFormaFelina()
    local nombre = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(ns.HECHIZO_FORMA_FELINA)
    return nombre or GetSpellInfo(ns.HECHIZO_FORMA_FELINA)
end

-- C_SpellBook.IsSpellKnown es la función actual; IsPlayerSpell, la antigua, por si acaso.
function ns.ConoceFormaFelina()
    if C_SpellBook and C_SpellBook.IsSpellKnown then
        return C_SpellBook.IsSpellKnown(ns.HECHIZO_FORMA_FELINA)
    end
    return IsPlayerSpell(ns.HECHIZO_FORMA_FELINA)
end

-- ¿Toca mudar la piel? En forma felina con el conjunto puesto (la serpiente) o con equipo que
-- devolver. Lo usan el texto de la macro y /dff toggle: tienen que decidir lo mismo.
function ns.DebeMudar()
    return ns.EnFormaFelina() and (ns.EstadoConjunto().completo or ns.HayEquipoQueDevolver())
end

function ns.TextoMacro()
    if ns.DebeMudar() then
        return ns.COMANDO_ALTERNAR .. "\n/cancelform [nocombat]"
    elseif ns.EnFormaFelina() then
        return ns.COMANDO_ALTERNAR
    end
    local felina = ns.NombreFormaFelina()
    return "#showtooltip " .. felina .. "\n"
        .. ns.COMANDO_ALTERNAR .. "\n"
        .. "/cast [nocombat] " .. felina
end

-- Icono de la macro: el ojo de serpiente. Si el cliente no lo tuviera, el de la coraza del
-- conjunto (y, en último caso, el signo de interrogación).
function ns.IconoMacro()
    if not GetFileIDFromPath then
        return ns.ID_ICONO_MACRO
    end
    return GetFileIDFromPath(ns.RUTA_ICONO_MACRO) or C_Item.GetItemIconByID(6473) or 134400
end

-- Crea la macro (de personaje) si no existe y corrige su texto o su icono si han cambiado
-- (por ejemplo, al cambiar el idioma del cliente o en una versión nueva del addon). Con
-- recoger = true, además la deja en el cursor para soltarla en una barra de acción.
function ns.AsegurarMacro(recoger)
    if InCombatLockdown() then
        ns.Error(L["IN_COMBAT"])
        return
    end
    local texto = ns.TextoMacro()
    local icono = ns.IconoMacro()
    local indice = GetMacroIndexByName(ns.NOMBRE_MACRO)
    if indice == 0 then
        local ok, nuevo = pcall(CreateMacro, ns.NOMBRE_MACRO, icono, texto, true)
        if not ok or not nuevo or nuevo == 0 then
            ns.Error(L["MACRO_FULL"])
            return
        end
        indice = nuevo
        ns.dbPersonaje.macroCreada = true
        ns.Imprimir(L["MACRO_CREATED"]:format(ns.NOMBRE_MACRO))
    else
        local nombre, iconoActual, textoActual = GetMacroInfo(indice)
        if strtrim(textoActual or "") ~= texto or iconoActual ~= icono then
            EditMacro(indice, nombre, icono, texto)
        end
    end
    if recoger then
        PickupMacro(indice)
    end
end

-- Pone al día el texto de la macro, si existe, sin avisos (se llama sola en cada refresco).
-- No la crea: si el jugador la ha borrado, se respeta. EditMacro no se puede usar en combate:
-- al salir, el refresco la deja al día.
function ns.ActualizarMacro()
    if InCombatLockdown() then
        return
    end
    local indice = GetMacroIndexByName(ns.NOMBRE_MACRO)
    if indice == 0 then
        return
    end
    local texto = ns.TextoMacro()
    local nombre, icono, textoActual = GetMacroInfo(indice)
    if strtrim(textoActual or "") ~= texto then
        EditMacro(indice, nombre, icono, texto)
    end
end

-- El coste de la forma felina (maná y lanzamiento), copiado de su tooltip, como el que muestran
-- las demás formas. Del tooltip del juego se toman las líneas entre el nombre y la descripción;
-- así sale en el idioma del cliente y con el color que le dé el juego. Si algo falla (otro
-- formato en una versión futura), el tooltip queda sin ellas.
local MAX_LINEAS_COSTE = 3
function ns.AnadirCosteFelina(tooltip)
    local datos = C_TooltipInfo and C_TooltipInfo.GetSpellByID
        and C_TooltipInfo.GetSpellByID(ns.HECHIZO_FORMA_FELINA)
    if not (datos and datos.lines and Enum.TooltipDataLineType) then
        return
    end
    local tipos = Enum.TooltipDataLineType
    pcall(function()
        local anadidas = 0
        for i, linea in ipairs(datos.lines) do
            if linea.type == tipos.SpellDescription or linea.wrapText or anadidas >= MAX_LINEAS_COSTE then
                break
            end
            if i > 1 and linea.type ~= tipos.SpellName and linea.type ~= tipos.Blank then
                local cl = linea.leftColor or NORMAL_FONT_COLOR
                if linea.rightText then
                    local cr = linea.rightColor or NORMAL_FONT_COLOR
                    tooltip:AddDoubleLine(linea.leftText or " ", linea.rightText, cl.r, cl.g, cl.b, cr.r, cr.g, cr.b)
                    anadidas = anadidas + 1
                elseif linea.leftText then
                    tooltip:AddLine(linea.leftText, cl.r, cl.g, cl.b)
                    anadidas = anadidas + 1
                end
            end
        end
    end)
end
