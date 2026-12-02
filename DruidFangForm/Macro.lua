-- La macro «Fang Form»: lo que se arrastra a las barras de acción.
--
-- Es una macro normal, de las que cualquier jugador puede escribir, y su texto no cambia:
--   /dff toggle                          el addon se pone el conjunto o devuelve tu equipo
--   /cast [nocombat,noform] Forma felina  si no estás transformado, adopta la forma felina
--   /cancelform [nocombat,form]          si lo estás, vuelve a la forma normal
-- [nocombat] hace que en combate no haga nada. El /cast va antes que el /cancelform para que,
-- al salir de la serpiente, no se vuelva a transformar en el mismo clic.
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

function ns.TextoMacro()
    return ns.COMANDO_ALTERNAR .. "\n"
        .. "/cast [nocombat,noform] " .. ns.NombreFormaFelina() .. "\n"
        .. "/cancelform [nocombat,form]"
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
