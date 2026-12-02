-- Bolsas de Blizzard: marca de colmillo en los objetos protegidos, protección contra la venta
-- y marcar piezas con clic derecho.
--
-- No se cambia ni se envuelve ninguna función de Blizzard. A cada botón de objeto de las
-- bolsas se le añade, como hijo, una textura (el colmillo) y un «escudo»: un botón propio,
-- encima, que solo recoge el clic derecho y solo cuando hace falta:
-- - con un vendedor abierto, sobre los objetos protegidos: en el vendedor, el clic derecho
--   vende, así que el escudo lo recoge y avisa en lugar de vender;
-- - con la ventana del addon abierta, sobre las piezas del Colmillo sin marcar: el clic
--   derecho las marca (en lugar de equiparlas).
-- El clic izquierdo y el arrastre pasan al botón de debajo (SetPassThroughButtons), y el
-- movimiento del ratón también, para que se siga viendo el tooltip.
-- Además, si con el vendedor abierto llevas en el cursor un objeto protegido, otro escudo
-- tapa la ventana del vendedor para que no se pueda soltar allí.
local _, ns = ...
local L = ns.L

local extras = {} -- [botón de la bolsa] = { colmillo, brillo, escudo }
local comercianteAbierto = false
local escudoComerciante

local function ClicEnEscudo(botonBolsa)
    local ubicacion = ns.UbicacionBolsa(botonBolsa:GetBagID(), botonBolsa:GetID())
    local guid = ns.GuidDe(ubicacion)
    if comercianteAbierto and ns.EstaProtegido(guid) then
        ns.Error(L["PROTECTED_NO_SELL"])
    elseif ns.VentanaAbierta() then
        ns.MarcarPieza(ubicacion)
    end
end

-- El escudo se crea fuera de combate: SetPassThroughButtons no se puede usar en combate.
local function CrearEscudo(botonBolsa)
    local escudo = CreateFrame("Button", nil, botonBolsa)
    escudo:SetAllPoints()
    escudo:SetFrameLevel(botonBolsa:GetFrameLevel() + 10)
    escudo:RegisterForClicks("RightButtonUp")
    if escudo.SetPassThroughButtons then
        escudo:SetPassThroughButtons("LeftButton")
    end
    if escudo.SetPropagateMouseMotion then
        escudo:SetPropagateMouseMotion(true)
    end
    escudo:SetScript("OnClick", function()
        ClicEnEscudo(botonBolsa)
    end)
    escudo:Hide()
    return escudo
end

local function Extras(botonBolsa)
    local e = extras[botonBolsa]
    if not e then
        e = {}
        -- Brillo azul alrededor del objeto (el borde de los botones de acción, teñido).
        local brillo = botonBolsa:CreateTexture(nil, "OVERLAY", nil, 6)
        brillo:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
        brillo:SetBlendMode("ADD")
        brillo:SetVertexColor(0.25, 0.6, 1, 0.9)
        brillo:SetPoint("CENTER")
        brillo:Hide()
        e.brillo = brillo
        -- El colmillo pequeño, en la esquina superior derecha.
        local colmillo = botonBolsa:CreateTexture(nil, "OVERLAY", nil, 7)
        colmillo:SetTexture(ns.ICONO_BOTON)
        colmillo:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        colmillo:SetPoint("TOPRIGHT", -1, -1)
        colmillo:Hide()
        e.colmillo = colmillo
        extras[botonBolsa] = e
    end
    if not e.escudo and not InCombatLockdown() then
        e.escudo = CrearEscudo(botonBolsa)
    end
    return e
end

local function ActualizarBotonBolsa(botonBolsa)
    local e = Extras(botonBolsa)
    local ubicacion = ns.UbicacionBolsa(botonBolsa:GetBagID(), botonBolsa:GetID())
    local existe = ubicacion and C_Item.DoesItemExist(ubicacion)
    local guid = existe and ns.GuidDe(ubicacion)
    local protegido = existe and ns.EstaProtegido(guid)

    local ancho = botonBolsa:GetWidth()
    e.brillo:SetSize(ancho * 1.8, ancho * 1.8)
    e.colmillo:SetSize(ancho * 0.42, ancho * 0.42)
    e.brillo:SetShown(protegido)
    e.colmillo:SetShown(protegido)

    if e.escudo then
        local marcable = existe and ns.EsPieza(C_Item.GetItemID(ubicacion)) and not ns.EstaMarcada(guid)
        local mostrar = (comercianteAbierto and protegido)
            or (not comercianteAbierto and ns.VentanaAbierta() and marcable)
        e.escudo:SetShown(mostrar and true or false)
    end
end

local function ActualizarMarcoDeBolsa(marco)
    if not marco:IsShown() then
        return
    end
    for _, botonBolsa in marco:EnumerateValidItems() do
        ActualizarBotonBolsa(botonBolsa)
    end
end

function ns.ActualizarBolsas()
    if not ContainerFrameUtil_EnumerateContainerFrames then
        return
    end
    for _, marco in ContainerFrameUtil_EnumerateContainerFrames() do
        ActualizarMarcoDeBolsa(marco)
    end
end

-- Cada vez que Blizzard repinta una bolsa, se repintan también nuestras marcas.
local enganchados = {}
local function Enganchar(marco)
    if marco and not enganchados[marco] and marco.UpdateItems then
        hooksecurefunc(marco, "UpdateItems", ActualizarMarcoDeBolsa)
        enganchados[marco] = true
    end
end

function ns.EngancharBolsas()
    if ContainerFrameUtil_EnumerateContainerFrames then
        for _, marco in ContainerFrameUtil_EnumerateContainerFrames() do
            Enganchar(marco)
        end
    end
    Enganchar(_G.ContainerFrameCombinedBags)
end

---------------------------------------------------------------------------------------------
-- Vendedor
---------------------------------------------------------------------------------------------

local function CursorConObjetoProtegido()
    local ubicacion = C_Cursor and C_Cursor.GetCursorItem and C_Cursor.GetCursorItem()
    return ubicacion and C_Item.DoesItemExist(ubicacion) and ns.EstaProtegido(ns.GuidDe(ubicacion))
end

function ns.ActualizarEscudoComerciante()
    local mostrar = comercianteAbierto and MerchantFrame and MerchantFrame:IsShown() and CursorConObjetoProtegido()
    if mostrar and not escudoComerciante then
        escudoComerciante = CreateFrame("Button", nil, MerchantFrame)
        escudoComerciante:SetAllPoints()
        escudoComerciante:SetFrameLevel(MerchantFrame:GetFrameLevel() + 50)
        escudoComerciante:RegisterForClicks("AnyUp")
        local function Rechazar()
            ClearCursor()
            ns.Error(L["PROTECTED_NO_SELL"])
        end
        escudoComerciante:SetScript("OnClick", Rechazar)
        escudoComerciante:SetScript("OnReceiveDrag", Rechazar)
    end
    if escudoComerciante then
        escudoComerciante:SetShown(mostrar and true or false)
    end
end

function ns.AlAbrirComerciante()
    comercianteAbierto = true
    ns.ActualizarBolsas()
end

function ns.AlCerrarComerciante()
    comercianteAbierto = false
    ns.ActualizarBolsas()
    ns.ActualizarEscudoComerciante()
end

---------------------------------------------------------------------------------------------
-- Tooltip: «Protegido por Druid: Fang Form» (se ve con cualquier tipo de bolsas)
---------------------------------------------------------------------------------------------

function ns.EngancharTooltip()
    if not (TooltipDataProcessor and Enum.TooltipDataType) then
        return
    end
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip, datos)
        if datos and datos.guid and ns.dbPersonaje and ns.EstaProtegido(datos.guid) then
            tooltip:AddLine(L["TOOLTIP_PROTECTED"], 0.4, 0.75, 1)
        end
    end)
end
