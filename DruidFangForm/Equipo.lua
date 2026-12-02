-- Equipo: las piezas marcadas del conjunto, ponérselas, devolver el equipo anterior y qué
-- objetos están protegidos contra la venta.
--
-- Todo usa C_Item.EquipItemByName, la misma función que llama el comando /equip de Blizzard,
-- y solo fuera de combate (en combate el juego no deja cambiar de armadura).
local _, ns = ...
local L = ns.L

local LeerInfoObjeto = C_Item.GetItemInfo or GetItemInfo
local ULTIMA_BOLSA = NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS or 4
local ULTIMO_HUECO_EQUIPO = 19

---------------------------------------------------------------------------------------------
-- Utilidades
---------------------------------------------------------------------------------------------

function ns.HuecoDe(itemID)
    local _, _, _, tipoEquipo = C_Item.GetItemInfoInstant(itemID)
    return ns.HUECO_POR_TIPO[tipoEquipo]
end

function ns.EsPieza(itemID)
    if not itemID then
        return false
    end
    if ns.PIEZAS[itemID] then
        return true
    end
    local idConjunto = select(16, LeerInfoObjeto(itemID))
    return idConjunto == ns.ID_CONJUNTO
end

-- Pieza del conjunto que corresponde a cada hueco, para nombrar las que faltan.
ns.PIEZA_POR_HUECO = {}
for itemID in pairs(ns.PIEZAS) do
    local hueco = ns.HuecoDe(itemID)
    if hueco then
        ns.PIEZA_POR_HUECO[hueco] = itemID
    end
end

function ns.NombreObjeto(itemID)
    local nombre = C_Item.GetItemNameByID and C_Item.GetItemNameByID(itemID)
    return nombre or ("item:" .. itemID)
end

-- El GUID identifica un objeto concreto (no solo su tipo): distingue dos objetos iguales.
-- Si el cliente no tuviera estas funciones, se compara por id. de objeto.
function ns.UbicacionEquipo(hueco)
    return ItemLocation and ItemLocation:CreateFromEquipmentSlot(hueco)
end

function ns.UbicacionBolsa(bolsa, ranura)
    return ItemLocation and ItemLocation:CreateFromBagAndSlot(bolsa, ranura)
end

function ns.GuidDe(ubicacion)
    if ubicacion and C_Item.GetItemGUID and C_Item.DoesItemExist(ubicacion) then
        return C_Item.GetItemGUID(ubicacion)
    end
end

local function GuidEquipado(hueco)
    return ns.GuidDe(ns.UbicacionEquipo(hueco))
end

local function GuidEnBolsa(bolsa, ranura)
    return ns.GuidDe(ns.UbicacionBolsa(bolsa, ranura))
end

local function Bloqueado(bolsa, ranura)
    local ubicacion = ns.UbicacionBolsa(bolsa, ranura)
    return ubicacion and C_Item.IsLocked and C_Item.IsLocked(ubicacion)
end

-- Recorre las bolsas y devuelve la primera ranura que cumpla la condición.
local function BuscarEnBolsas(condicion)
    for bolsa = 0, ULTIMA_BOLSA do
        for ranura = 1, C_Container.GetContainerNumSlots(bolsa) do
            local itemID = C_Container.GetContainerItemID(bolsa, ranura)
            if itemID and condicion(bolsa, ranura, itemID) then
                return bolsa, ranura
            end
        end
    end
end

-- ¿Es este objeto el que tenemos apuntado (marcado o para devolver)?
local function EsElGuardado(guardado, itemID, guid)
    if guardado.guid and guid then
        return guardado.guid == guid
    end
    return guardado.id == itemID
end

-- Igual, para una ranura de bolsa: compara primero el id. (instantáneo) y solo si coincide
-- calcula el GUID, porque las bolsas se recorren a menudo.
local function EsElGuardadoEnBolsa(guardado, bolsa, ranura, itemID)
    return itemID == guardado.id and EsElGuardado(guardado, itemID, GuidEnBolsa(bolsa, ranura))
end

-- Dónde está un objeto apuntado: "equipada" (y su hueco), "bolsa" (bolsa y ranura) o nada
-- si no lo llevas encima (vendido, en el banco, en el correo…).
function ns.Localizar(guardado)
    for hueco = 1, ULTIMO_HUECO_EQUIPO do
        local itemID = GetInventoryItemID("player", hueco)
        if itemID == guardado.id and EsElGuardado(guardado, itemID, GuidEquipado(hueco)) then
            return "equipada", hueco
        end
    end
    local bolsa, ranura = BuscarEnBolsas(function(b, r, itemID)
        return EsElGuardadoEnBolsa(guardado, b, r, itemID)
    end)
    if bolsa then
        return "bolsa", bolsa, ranura
    end
end

local function DatosDe(ubicacion)
    return {
        id = C_Item.GetItemID(ubicacion),
        guid = ns.GuidDe(ubicacion),
        enlace = C_Item.GetItemLink(ubicacion),
    }
end

---------------------------------------------------------------------------------------------
-- Piezas marcadas (DruidFangFormCharDB.marcadas[hueco] = { id, guid, enlace })
---------------------------------------------------------------------------------------------

-- Marca una pieza a partir de su ubicación (bolsa o cursor). Si se indica el hueco de la
-- ventana donde se ha soltado, la pieza tiene que ser de ese hueco.
function ns.MarcarPieza(ubicacion, huecoEsperado)
    if not (ubicacion and C_Item.DoesItemExist(ubicacion)) then
        return false
    end
    local itemID = C_Item.GetItemID(ubicacion)
    if not ns.EsPieza(itemID) then
        ns.Error(L["NOT_A_PIECE"])
        return false
    end
    local hueco = ns.HuecoDe(itemID)
    if not hueco or (huecoEsperado and hueco ~= huecoEsperado) then
        ns.Error(L["WRONG_SLOT"])
        return false
    end
    -- Si llevas puesta otra copia de esa pieza, la marcada es la puesta.
    if ns.EsPieza(GetInventoryItemID("player", hueco)) and GuidEquipado(hueco) ~= ns.GuidDe(ubicacion) then
        ns.Error(L["EQUIPPED_ALWAYS_MARKED"])
        return false
    end
    ns.dbPersonaje.marcadas[hueco] = DatosDe(ubicacion)
    ns.Refrescar()
    return true
end

function ns.Desmarcar(hueco)
    if ns.EsPieza(GetInventoryItemID("player", hueco)) then
        ns.Error(L["EQUIPPED_ALWAYS_MARKED"])
        return
    end
    ns.dbPersonaje.marcadas[hueco] = nil
    ns.Refrescar()
end

-- Las piezas que llevas puestas quedan marcadas solas.
function ns.MarcarEquipadas()
    local marcadas = ns.dbPersonaje.marcadas
    for _, hueco in ipairs(ns.HUECOS) do
        local itemID = GetInventoryItemID("player", hueco)
        if ns.EsPieza(itemID) then
            local marcada = marcadas[hueco]
            if not marcada or not EsElGuardado(marcada, itemID, GuidEquipado(hueco)) then
                marcadas[hueco] = DatosDe(ns.UbicacionEquipo(hueco))
            end
        end
    end
end

function ns.EstaMarcada(guid)
    if not guid then
        return false
    end
    for _, marcada in pairs(ns.dbPersonaje.marcadas) do
        if marcada.guid == guid then
            return true
        end
    end
    return false
end

function ns.ConjuntoMarcado()
    for _, hueco in ipairs(ns.HUECOS) do
        if not ns.dbPersonaje.marcadas[hueco] then
            return false
        end
    end
    return true
end

-- Protegidos contra la venta: las piezas marcadas y el equipo que espera a ser devuelto.
function ns.EstaProtegido(guid)
    if not guid then
        return false
    end
    if ns.EstaMarcada(guid) then
        return true
    end
    for _, guardado in pairs(ns.dbPersonaje.restaurar) do
        if guardado.guid == guid then
            return true
        end
    end
    return false
end

---------------------------------------------------------------------------------------------
-- Estado
---------------------------------------------------------------------------------------------

-- Para cada hueco: si la pieza está marcada, dónde está, y cuántas piezas llevas puestas.
function ns.EstadoConjunto()
    local estado = { equipadas = 0, enBolsas = {}, sinMarcar = {}, noEncontradas = {} }
    for _, hueco in ipairs(ns.HUECOS) do
        if ns.EsPieza(GetInventoryItemID("player", hueco)) then
            estado.equipadas = estado.equipadas + 1
        end
        local marcada = ns.dbPersonaje.marcadas[hueco]
        if not marcada then
            table.insert(estado.sinMarcar, hueco)
        else
            local donde, bolsa, ranura = ns.Localizar(marcada)
            if donde == "bolsa" then
                estado.enBolsas[hueco] = { bolsa = bolsa, ranura = ranura }
            elseif donde ~= "equipada" then
                table.insert(estado.noEncontradas, hueco)
            end
        end
    end
    estado.completo = estado.equipadas == #ns.HUECOS
    estado.marcado = #estado.sinMarcar == 0
    estado.listo = estado.marcado and #estado.noEncontradas == 0
    return estado
end

-- Nombres de las piezas de una lista de huecos: la marcada si la hay, o la del conjunto.
function ns.NombresDePiezas(huecos)
    local nombres = {}
    for _, hueco in ipairs(huecos) do
        local marcada = ns.dbPersonaje.marcadas[hueco]
        local itemID = (marcada and marcada.id) or ns.PIEZA_POR_HUECO[hueco]
        table.insert(nombres, (marcada and marcada.enlace) or (itemID and ns.NombreObjeto(itemID)) or tostring(hueco))
    end
    return table.concat(nombres, ", ")
end

function ns.EnFormaFelina()
    return GetShapeshiftFormID() == ns.FORMA_FELINA
end

-- Forma de serpiente = forma felina con las cinco piezas puestas.
function ns.EnSerpiente()
    return ns.EnFormaFelina() and ns.EstadoConjunto().completo
end

function ns.HayEquipoQueDevolver()
    return next(ns.dbPersonaje.restaurar) ~= nil
end

---------------------------------------------------------------------------------------------
-- Acciones (solo fuera de combate)
---------------------------------------------------------------------------------------------

-- Se pone las piezas marcadas que estén en las bolsas. Antes apunta lo que había en cada
-- hueco para devolverlo después. Si falta alguna (sin marcar o no la llevas encima), no toca
-- nada y avisa. Devuelve el estado del conjunto.
function ns.EquiparConjunto()
    local estado = ns.EstadoConjunto()
    if not estado.marcado then
        ns.Error(L["NOT_ALL_MARKED"]:format(ns.NombresDePiezas(estado.sinMarcar)))
        return estado
    end
    if #estado.noEncontradas > 0 then
        ns.Error(L["NOT_CARRIED"]:format(ns.NombresDePiezas(estado.noEncontradas)))
        return estado
    end
    local restaurar = ns.dbPersonaje.restaurar
    for hueco, posicion in pairs(estado.enBolsas) do
        local idActual = GetInventoryItemID("player", hueco)
        -- Si ya había algo apuntado de un cambio anterior sin terminar, se conserva: es el
        -- equipo «de verdad» del jugador.
        if idActual and not ns.EsPieza(idActual) and not restaurar[hueco] then
            restaurar[hueco] = DatosDe(ns.UbicacionEquipo(hueco))
        end
        C_Item.EquipItemByName(C_Container.GetContainerItemLink(posicion.bolsa, posicion.ranura), hueco)
    end
    return estado
end

-- Devuelve el equipo apuntado. Lo que ya no esté en las bolsas (en el banco, en el correo…)
-- se olvida y se avisa.
function ns.RestaurarEquipo()
    if InCombatLockdown() or UnitIsDeadOrGhost("player") then
        return
    end
    local restaurar = ns.dbPersonaje.restaurar
    for hueco, guardado in pairs(restaurar) do
        if EsElGuardado(guardado, GetInventoryItemID("player", hueco), GuidEquipado(hueco)) then
            restaurar[hueco] = nil
        else
            local bolsa, ranura = BuscarEnBolsas(function(b, r, itemID)
                return EsElGuardadoEnBolsa(guardado, b, r, itemID)
            end)
            if not bolsa then
                ns.Imprimir(L["NOT_FOUND"]:format(guardado.enlace or ns.NombreObjeto(guardado.id)))
                restaurar[hueco] = nil
            elseif not Bloqueado(bolsa, ranura) then
                C_Item.EquipItemByName(C_Container.GetContainerItemLink(bolsa, ranura), hueco)
            end
        end
    end
end

-- Tras cada cambio de equipo: borra de la lista lo que ya se ha devuelto.
function ns.LimpiarDevueltos()
    local restaurar = ns.dbPersonaje.restaurar
    for hueco, guardado in pairs(restaurar) do
        if EsElGuardado(guardado, GetInventoryItemID("player", hueco), GuidEquipado(hueco)) then
            restaurar[hueco] = nil
        end
    end
    if not ns.HayEquipoQueDevolver() then
        ns.dbPersonaje.serpienteActiva = false
    end
end
