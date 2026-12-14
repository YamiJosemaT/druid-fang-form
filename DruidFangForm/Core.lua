-- Druid: Fang Form: núcleo. Configuración guardada, eventos del juego y comandos de chat.
local nombreAddon, ns = ...
local L = ns.L

-- Configuración de la cuenta (DruidFangFormDB) y de cada personaje (DruidFangFormCharDB).
-- WoW las guarda solas al salir o al hacer /reload.
local PREDETERMINADOS = {
    restaurarAuto = true, -- devolver el equipo al salir de la serpiente por otra vía
    mostrarBoton = true,  -- botón junto a las formas del druida
}
local PREDETERMINADOS_PERSONAJE = {
    -- LibDBIcon: posición del icono y si está oculto (hide). Va por personaje (2026-12-02):
    -- ocultarlo en un personaje que no es druida no debe quitárselo al druida.
    minimapa = {},
    marcadas = {},           -- [hueco] = { id, guid, enlace }: las piezas marcadas en la ventana
    restaurar = {},          -- [hueco] = { id, guid, enlace }: el equipo que hay que devolver
    serpienteActiva = false, -- se ha llegado a la forma de serpiente con equipo que devolver
    macroCreada = false,     -- la macro se crea sola una única vez
}

local leerMetadatos = C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata
ns.version = leerMetadatos(nombreAddon, "Version") or "dev"

---------------------------------------------------------------------------------------------
-- Mensajes
---------------------------------------------------------------------------------------------

function ns.Imprimir(mensaje)
    print("|cff33ff99Druid: Fang Form|r " .. mensaje)
end

-- Error en rojo en el centro de la pantalla, como los del propio juego.
function ns.Error(mensaje)
    UIErrorsFrame:AddMessage(mensaje, 1, 0.1, 0.1)
end

---------------------------------------------------------------------------------------------
-- Estado
---------------------------------------------------------------------------------------------

-- InCombatLockdown() aún es falso mientras se avisa de que empieza el combate; por eso
-- se lleva también la cuenta con los eventos.
ns.enCombate = false
function ns.EnCombate()
    return ns.enCombate or InCombatLockdown()
end

function ns.LineasEstado()
    local lineas = {}
    local function Linea(texto, r, g, b)
        table.insert(lineas, { texto = texto, r = r or 1, g = g or 1, b = b or 1 })
    end
    local estado = ns.EstadoConjunto()
    if ns.EnSerpiente() then
        Linea(L["STATUS_ACTIVE"], 0.2, 1, 0.2)
    elseif not estado.marcado then
        Linea(L["STATUS_NEED_MARKS"], 1, 0.82, 0)
    elseif #estado.noEncontradas > 0 then
        Linea(L["NOT_CARRIED"]:format(ns.NombresDePiezas(estado.noEncontradas)), 1, 0.3, 0.3)
    else
        Linea(L["STATUS_READY"])
    end
    Linea(L["STATUS_PIECES"]:format(estado.equipadas, #ns.HUECOS), 0.8, 0.8, 0.8)
    if ns.HayEquipoQueDevolver() then
        Linea(L["STATUS_PENDING"], 0.8, 0.8, 0.8)
    end
    if not ns.ConoceFormaFelina() then
        Linea(L["NO_CAT_FORM"], 1, 0.3, 0.3)
    end
    if ns.EnCombate() then
        Linea(L["IN_COMBAT"], 1, 0.3, 0.3)
    end
    Linea(L["TOOLTIP_HINT"], 0.6, 0.6, 0.6)
    return lineas
end

-- Refresca todo lo que se ve (ventana, marcas de las bolsas, botón) una sola vez por
-- fotograma, aunque lo pidan varios eventos seguidos.
local refrescoPendiente = false
function ns.Refrescar()
    if refrescoPendiente then
        return
    end
    refrescoPendiente = true
    C_Timer.After(0, function()
        refrescoPendiente = false
        ns.ActualizarVentana()
        ns.ActualizarBolsas()
        ns.ColocarBoton() -- también pone al día el texto que ejecuta el botón
        ns.ActualizarBoton()
        ns.ActualizarMacro()
    end)
end

---------------------------------------------------------------------------------------------
-- Acciones
---------------------------------------------------------------------------------------------

-- Red de seguridad: si tras ponerse las piezas la forma felina no llega (el servidor la rechaza
-- aunque el juego la diera por buena, o no se puede pasar a ella desde la forma en que estabas),
-- se devuelve el equipo. Así nunca te quedas con el conjunto puesto sin la serpiente.
local ESPERA_TRANSFORMACION = 2 -- segundos

function ns.ComprobarTransformacion()
    local desde = ns.esperandoSerpiente
    if not desde then
        return
    end
    if ns.EnFormaFelina() then
        ns.esperandoSerpiente = nil
        return
    end
    -- Un clic posterior ha vuelto a empezar la espera: ya la comprobará su propio aviso.
    if GetTime() - desde < ESPERA_TRANSFORMACION - 0.1 then
        return
    end
    -- En combate o muerto no se puede cambiar de equipo: se vuelve a mirar al salir de
    -- combate o al revivir.
    if ns.EnCombate() or UnitIsDeadOrGhost("player") then
        return
    end
    ns.esperandoSerpiente = nil
    if ns.HayEquipoQueDevolver() then
        ns.RestaurarEquipo()
        ns.Imprimir(L["SHIFT_FAILED"])
    end
end

local function VigilarTransformacion()
    ns.esperandoSerpiente = GetTime()
    C_Timer.After(ESPERA_TRANSFORMACION, ns.ComprobarTransformacion)
end

-- Lo que hace cada pulsación del botón o de la macro: la parte del equipo. La forma la cambian
-- las líneas /cast y /cancelform de la macro, que se ejecutan justo después, en el mismo clic.
function ns.Alternar()
    ns.ultimoAlternar = GetTime()
    if ns.EnCombate() then
        ns.Error(L["IN_COMBAT"])
        return
    end
    if ns.DebeMudar() then
        -- En la serpiente: tu equipo vuelve y la macro quita la forma.
        ns.RestaurarEquipo()
    elseif not ns.ConoceFormaFelina() then
        ns.Error(L["NO_CAT_FORM"])
    elseif ns.EnFormaFelina() then
        -- Ya en forma felina, sin el conjunto: basta con ponerse las piezas. La macro no
        -- cambia de forma.
        ns.EquiparConjunto()
    elseif ns.FelinaLista() then
        -- Sin forma o en otra forma: la macro lanza la forma felina justo después (desde otra
        -- forma se pasa directamente). Las piezas solo se ponen si el juego va a aceptar la
        -- forma: con maná, sin tiempo de espera y donde se puede usar.
        local estado = ns.EquiparConjunto()
        if estado.listo then
            VigilarTransformacion()
        end
    end
    -- Si la forma felina no está lista, no se toca nada: el /cast de la macro falla y el
    -- propio juego dice por qué (falta de maná, no está lista…).
end

-- Si se sale de la serpiente sin el botón (otra forma, quitar el aura, morir…), se devuelve
-- el equipo en cuanto se pueda: fuera de combate y vivo.
local function ComprobarRestauracion()
    local db = ns.dbPersonaje
    if not (ns.db.restaurarAuto and db.serpienteActiva and ns.HayEquipoQueDevolver()) then
        return
    end
    if ns.EnFormaFelina() or ns.EnCombate() or UnitIsDeadOrGhost("player") then
        return
    end
    -- Si lo acaba de hacer el botón, no se repite.
    if GetTime() - (ns.ultimoAlternar or 0) < 2 then
        return
    end
    C_Timer.After(0.5, function()
        if not ns.EnFormaFelina() and not ns.EnCombate() then
            ns.RestaurarEquipo()
        end
    end)
end

local function MarcarSerpiente()
    if ns.EnSerpiente() and ns.HayEquipoQueDevolver() then
        ns.dbPersonaje.serpienteActiva = true
    end
end

---------------------------------------------------------------------------------------------
-- Arranque y eventos
---------------------------------------------------------------------------------------------

local function CopiarPredeterminados(destino, origen)
    for clave, valor in pairs(origen) do
        if destino[clave] == nil then
            destino[clave] = type(valor) == "table" and {} or valor
        end
    end
end

local inicializado = false

-- Lo que toca marcos seguros y macros, que no se puede hacer en combate.
local function Inicializar()
    if inicializado or InCombatLockdown() then
        return
    end
    inicializado = true
    ns.CrearBoton()
    ns.ColocarBoton()
    if not ns.dbPersonaje.macroCreada or GetMacroIndexByName(ns.NOMBRE_MACRO) ~= 0 then
        ns.AsegurarMacro(false)
    end
    if EventRegistry and EventRegistry.RegisterCallback then
        EventRegistry:RegisterCallback("EditMode.Exit", ns.ColocarBoton, ns)
    end
end

local marco = CreateFrame("Frame")
local eventos = {}

function eventos.ADDON_LOADED(addonCargado)
    if addonCargado ~= nombreAddon then
        return
    end
    marco:UnregisterEvent("ADDON_LOADED")
    DruidFangFormDB = DruidFangFormDB or {}
    DruidFangFormCharDB = DruidFangFormCharDB or {}
    -- Hasta la v0.2.0 el icono del minimapa se guardaba para toda la cuenta: cada personaje
    -- empieza con lo que hubiera ahí (posición y si estaba oculto).
    if DruidFangFormCharDB.minimapa == nil and type(DruidFangFormDB.minimapa) == "table" then
        DruidFangFormCharDB.minimapa = CopyTable(DruidFangFormDB.minimapa)
    end
    CopiarPredeterminados(DruidFangFormDB, PREDETERMINADOS)
    CopiarPredeterminados(DruidFangFormCharDB, PREDETERMINADOS_PERSONAJE)
    ns.db = DruidFangFormDB
    ns.dbPersonaje = DruidFangFormCharDB
end

function eventos.PLAYER_LOGIN()
    ns.esDruida = select(2, UnitClass("player")) == "DRUID"
    if not ns.esDruida then
        -- Otra clase: solo el icono del minimapa y el santuario sellado (Ventana.lua), donde
        -- únicamente funciona la casilla del icono. Sin botón, macro, bolsas, tooltips ni
        -- eventos: nada más del addon se pone en marcha.
        marco:UnregisterAllEvents()
        ns.CrearIconoMinimapa()
        return
    end
    for itemID in pairs(ns.PIEZAS) do
        C_Item.RequestLoadItemDataByID(itemID) -- para tener sus nombres en los mensajes
    end
    ns.MarcarEquipadas()
    ns.CrearIconoMinimapa()
    ns.EngancharBolsas()
    ns.EngancharTooltip()
    ns.EngancharBarraDeFormas()
    Inicializar()
    ns.Imprimir(L["LOADED"]:format(ns.version))
end

function eventos.PLAYER_ENTERING_WORLD()
    ns.ColocarBoton()
    -- Al entrar, la barra de formas puede tardar un poco en aparecer.
    C_Timer.After(2, ns.ColocarBoton)
    ComprobarRestauracion()
end

function eventos.UPDATE_SHAPESHIFT_FORM()
    if ns.EnFormaFelina() then
        ns.esperandoSerpiente = nil -- la forma ha llegado: no hay que deshacer nada
    end
    MarcarSerpiente()
    ns.Refrescar()
    ComprobarRestauracion()
end

function eventos.UPDATE_SHAPESHIFT_FORMS()
    ns.ColocarBoton()
end

function eventos.PLAYER_EQUIPMENT_CHANGED()
    MarcarSerpiente()
    ns.LimpiarDevueltos()
    ns.MarcarEquipadas()
    ns.Refrescar()
end

function eventos.BAG_UPDATE_DELAYED()
    ns.Refrescar()
end

function eventos.GET_ITEM_INFO_RECEIVED()
    ns.ActualizarVentana()
end

function eventos.SPELLS_CHANGED()
    ns.ActualizarBoton()
end

-- Cuándo cambia si la forma felina se puede usar (además del enganche a la barra de formas,
-- por si la barra está oculta): montar, vuelos en grifo o hipogrifo, enfriamientos…
eventos.UPDATE_SHAPESHIFT_USABLE = ns.ActualizarBoton
eventos.UPDATE_SHAPESHIFT_COOLDOWN = ns.ActualizarBoton
eventos.PLAYER_CONTROL_LOST = ns.ActualizarBoton
eventos.PLAYER_CONTROL_GAINED = ns.ActualizarBoton
-- Cuando cambia si un hechizo se puede usar, por ejemplo al quedarte sin maná o recuperarlo
-- (el mismo evento con el que Blizzard repinta sus menús de hechizos).
eventos.SPELL_UPDATE_USABLE = ns.ActualizarBoton

function eventos.MERCHANT_SHOW()
    ns.AlAbrirComerciante()
end

function eventos.MERCHANT_CLOSED()
    ns.AlCerrarComerciante()
end

function eventos.CURSOR_CHANGED()
    ns.ActualizarEscudoComerciante()
end

function eventos.PLAYER_REGEN_DISABLED()
    ns.enCombate = true
    ns.ActualizarBoton()
end

function eventos.PLAYER_REGEN_ENABLED()
    ns.enCombate = false
    Inicializar()
    if ns.colocarPendiente then
        ns.ColocarBoton()
    end
    ns.Refrescar()
    ns.ComprobarTransformacion()
    ComprobarRestauracion()
end

local function AlRevivir()
    ns.ComprobarTransformacion()
    ComprobarRestauracion()
end
eventos.PLAYER_ALIVE = AlRevivir
eventos.PLAYER_UNGHOST = AlRevivir

for evento in pairs(eventos) do
    marco:RegisterEvent(evento)
end
marco:SetScript("OnEvent", function(_, evento, ...)
    eventos[evento](...)
end)

---------------------------------------------------------------------------------------------
-- Comandos de chat: /dff y /fangform
---------------------------------------------------------------------------------------------

local function MostrarAyuda()
    ns.Imprimir(L["HELP_TITLE"])
    for _, clave in ipairs({ "HELP_WINDOW", "HELP_MACRO", "HELP_STATUS", "HELP_AUTO", "HELP_RESTORE", "HELP_BUTTON" }) do
        print("  " .. L[clave])
    end
end

local ordenes = {}

ordenes[""] = ns.AlternarVentana
ordenes.help = MostrarAyuda
ordenes.toggle = ns.Alternar

function ordenes.macro()
    ns.AsegurarMacro(true)
end

function ordenes.status()
    for _, linea in ipairs(ns.LineasEstado()) do
        ns.Imprimir(linea.texto)
    end
end

function ordenes.auto()
    ns.db.restaurarAuto = not ns.db.restaurarAuto
    ns.Imprimir(ns.db.restaurarAuto and L["AUTO_ON"] or L["AUTO_OFF"])
    ns.ActualizarVentana()
end

function ordenes.restore()
    if ns.EnCombate() then
        ns.Error(L["IN_COMBAT"])
        return
    end
    ns.RestaurarEquipo()
end

function ordenes.button()
    ns.db.mostrarBoton = not ns.db.mostrarBoton
    ns.Imprimir(ns.db.mostrarBoton and L["BUTTON_ON"] or L["BUTTON_OFF"])
    ns.ColocarBoton()
    ns.ActualizarVentana()
end

SLASH_DRUIDFANGFORM1 = "/dff"
SLASH_DRUIDFANGFORM2 = "/fangform"
SlashCmdList.DRUIDFANGFORM = function(texto)
    texto = strlower(strtrim(texto or ""))
    if not ns.esDruida then
        -- Otra clase: /dff solo abre el santuario sellado (para poder volver a mostrar el
        -- icono del minimapa si se ocultó).
        if texto == "" then
            ns.AlternarVentana()
        else
            ns.Imprimir(L["NOT_DRUID"])
        end
        return
    end
    local orden = ordenes[texto]
    if orden then
        orden()
    else
        MostrarAyuda()
    end
end
