-- Ventana del addon: se abre desde el icono del minimapa (o con /dff).
--
-- Ventana clásica de Blizzard (PortraitFrameTemplate, la de la ventana del personaje) con el
-- colmillo azul en el retrato y, de fondo, la pantalla de carga de las Cuevas de los Lamentos
-- oscurecida. Cinco huecos, como los del equipo, donde se «equipan» (se marcan) las piezas
-- del Colmillo: se arrastran aquí, o clic derecho sobre ellas en las bolsas mientras la
-- ventana está abierta. Las piezas siguen en las bolsas; solo quedan marcadas y protegidas.
-- Abajo, las opciones.
local _, ns = ...
local L = ns.L

local ANCHO, ALTO = 384, 648
local INICIO_HUECOS = 124 -- distancia desde arriba al primer hueco (deja sitio a la intro)
local SEPARACION_HUECOS = 54

local LeerInfoObjeto = C_Item.GetItemInfo or GetItemInfo
local ColorDeCalidad = C_Item.GetItemQualityColor or GetItemQualityColor

local ventana
local huecos = {}
local casillas = {}

function ns.VentanaAbierta()
    return ventana ~= nil and ventana:IsShown()
end

local function PonerTitulo(marco, texto)
    if marco.SetTitle then
        marco:SetTitle(texto)
    elseif marco.TitleContainer and marco.TitleContainer.TitleText then
        marco.TitleContainer.TitleText:SetText(texto)
    elseif marco.TitleText then
        marco.TitleText:SetText(texto)
    end
end

local function MarcarDesdeCursor(hueco)
    local ubicacion = C_Cursor.GetCursorItem()
    if ubicacion and ns.MarcarPieza(ubicacion, hueco) then
        ClearCursor() -- la pieza vuelve a su sitio en la bolsa
    end
end

---------------------------------------------------------------------------------------------
-- Huecos
---------------------------------------------------------------------------------------------

local function TooltipHueco(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    local marcada = ns.dbPersonaje.marcadas[self.hueco]
    if marcada then
        local donde, a, b = ns.Localizar(marcada)
        if donde == "equipada" then
            GameTooltip:SetInventoryItem("player", a)
        elseif donde == "bolsa" then
            GameTooltip:SetBagItem(a, b)
        elseif marcada.enlace then
            GameTooltip:SetHyperlink(marcada.enlace)
        end
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(L["SLOT_HINT_UNMARK"], 0.6, 0.6, 0.6, true)
    else
        -- Hueco vacío: la pieza que falta (con sus características) y quién la guarda.
        local itemID = ns.PIEZA_POR_HUECO[self.hueco]
        if itemID and GameTooltip.SetItemByID then
            GameTooltip:SetItemByID(itemID)
        else
            GameTooltip:SetText(_G[ns.TIPO_POR_HUECO[self.hueco]] or "")
        end
        GameTooltip:AddLine(" ")
        local guardian = ns.ORIGEN_PIEZA[self.hueco]
        if guardian then
            GameTooltip:AddLine(L["SOURCE_BOSS"]:format(guardian), 0.4, 0.75, 1, true)
        else
            GameTooltip:AddLine(L["SOURCE_TRASH"], 0.4, 0.75, 1, true)
        end
        GameTooltip:AddLine(L["SLOT_HINT_MARK"], 0.6, 0.6, 0.6, true)
    end
    GameTooltip:Show()
end

local function CrearHueco(padre, indice, hueco)
    local b = CreateFrame("Button", nil, padre)
    b.hueco = hueco
    b:SetSize(40, 40)
    b:SetPoint("TOPLEFT", 28, -INICIO_HUECOS - (indice - 1) * SEPARACION_HUECOS)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")

    local vacio = b:CreateTexture(nil, "BACKGROUND")
    vacio:SetAllPoints()
    vacio:SetTexture(ns.TEXTURA_HUECO[hueco])
    b.vacio = vacio

    local icono = b:CreateTexture(nil, "ARTWORK")
    icono:SetAllPoints()
    b.icono = icono

    local borde = b:CreateTexture(nil, "OVERLAY")
    borde:SetTexture("Interface\\Common\\WhiteIconFrame")
    borde:SetAllPoints()
    b.borde = borde

    b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")

    -- Brillo morado con latido: se enciende cuando las 5 piezas están marcadas (las puestas
    -- cuentan como marcadas), para mostrar que la serpiente ya está despierta. Dos capas: un
    -- borde intenso pegado al hueco y un halo más amplio que, además, crece y encoge.
    -- (2026-12-02: la primera versión, de una sola capa, le pareció al usuario demasiado sutil.)
    local function CrearBrillo(escala, alfaMinimo, crece)
        local brillo = b:CreateTexture(nil, "OVERLAY", nil, 7)
        brillo:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
        brillo:SetBlendMode("ADD")
        brillo:SetVertexColor(0.8, 0.3, 1)
        brillo:SetSize(40 * escala, 40 * escala)
        brillo:SetPoint("CENTER")
        brillo:Hide()
        local latido = brillo:CreateAnimationGroup()
        latido:SetLooping("BOUNCE")
        local alfa = latido:CreateAnimation("Alpha")
        alfa:SetFromAlpha(alfaMinimo)
        alfa:SetToAlpha(1)
        alfa:SetDuration(0.9)
        alfa:SetSmoothing("IN_OUT")
        if crece then
            local tamano = latido:CreateAnimation("Scale")
            if tamano.SetScaleFrom then
                tamano:SetScaleFrom(0.92, 0.92)
                tamano:SetScaleTo(1.08, 1.08)
            end
            tamano:SetDuration(0.9)
            tamano:SetSmoothing("IN_OUT")
        end
        brillo.latido = latido
        return brillo
    end
    b.brillos = {
        CrearBrillo(1.8, 0.7, false), -- borde intenso
        CrearBrillo(2.35, 0.35, true), -- halo amplio
    }

    local nombre = b:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    nombre:SetPoint("TOPLEFT", b, "TOPRIGHT", 12, -4)
    nombre:SetPoint("RIGHT", padre, "RIGHT", -24, 0)
    nombre:SetJustifyH("LEFT")
    nombre:SetWordWrap(false)
    b.nombre = nombre

    local detalle = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    detalle:SetPoint("TOPLEFT", nombre, "BOTTOMLEFT", 0, -4)
    detalle:SetPoint("RIGHT", padre, "RIGHT", -24, 0)
    detalle:SetJustifyH("LEFT")
    b.detalle = detalle

    b:SetScript("OnReceiveDrag", function(self)
        MarcarDesdeCursor(self.hueco)
    end)
    b:SetScript("OnClick", function(self, boton)
        if GetCursorInfo() == "item" then
            MarcarDesdeCursor(self.hueco)
        elseif boton == "RightButton" then
            ns.Desmarcar(self.hueco)
        end
    end)
    b:SetScript("OnEnter", TooltipHueco)
    b:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    return b
end

local function ActualizarHueco(b)
    local marcada = ns.dbPersonaje.marcadas[b.hueco]
    if not marcada then
        b.icono:Hide()
        b.borde:Hide()
        b.vacio:Show()
        b.nombre:SetText(_G[ns.TIPO_POR_HUECO[b.hueco]] or "")
        b.nombre:SetTextColor(0.6, 0.6, 0.6)
        b.detalle:SetText(L["SLOT_EMPTY"])
        b.detalle:SetTextColor(0.7, 0.7, 0.7)
        return
    end

    local nombreObjeto, _, calidad = LeerInfoObjeto(marcada.enlace or marcada.id)
    local r, g, bl = 0.12, 1, 0 -- verde (poco común), mientras el juego carga los datos
    if calidad then
        r, g, bl = ColorDeCalidad(calidad)
    end
    b.vacio:Hide()
    b.icono:SetTexture(C_Item.GetItemIconByID(marcada.id))
    b.icono:Show()
    b.borde:SetVertexColor(r, g, bl)
    b.borde:Show()
    b.nombre:SetText(nombreObjeto or ns.NombreObjeto(marcada.id))
    b.nombre:SetTextColor(r, g, bl)

    local donde = ns.Localizar(marcada)
    b.icono:SetDesaturated(donde == nil)
    if donde == "equipada" then
        b.detalle:SetText(L["SLOT_EQUIPPED"])
        b.detalle:SetTextColor(0.8, 0.8, 0.8)
    elseif donde == "bolsa" then
        b.detalle:SetText(L["SLOT_IN_BAGS"])
        b.detalle:SetTextColor(0.4, 0.75, 1)
    else
        b.detalle:SetText(L["SLOT_NOT_CARRIED"])
        b.detalle:SetTextColor(1, 0.3, 0.3)
    end
end

---------------------------------------------------------------------------------------------
-- La forma de serpiente, como en el libro de hechizos
---------------------------------------------------------------------------------------------

-- Una entrada como las del libro de hechizos: el icono (el mismo que tendrá en la barra de
-- acción), el nombre y la descripción. Se arrastra a una barra de acción, o se coge con un
-- clic. Lo que se coge es la macro «Fang Form» (se crea o se corrige antes, si hace falta).
local function CrearEntradaHechizo(padre)
    local entrada = CreateFrame("Button", nil, padre)
    entrada:SetSize(37, 37)
    entrada:SetPoint("TOPLEFT", 30, -INICIO_HUECOS - #ns.HUECOS_VENTANA * SEPARACION_HUECOS - 30)
    entrada:RegisterForClicks("LeftButtonUp")
    entrada:RegisterForDrag("LeftButton")

    -- El hueco del libro de hechizos clásico, detrás del icono.
    local fondo = entrada:CreateTexture(nil, "BACKGROUND")
    fondo:SetTexture("Interface\\Spellbook\\UI-Spellbook-SpellBackground")
    fondo:SetSize(64, 64)
    fondo:SetPoint("TOPLEFT", -3, 3)

    local icono = entrada:CreateTexture(nil, "ARTWORK")
    icono:SetAllPoints()
    icono:SetTexture(ns.IconoMacro())
    entrada.icono = icono

    entrada:SetPushedTexture("Interface\\Buttons\\UI-Quickslot-Depress")
    entrada:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")

    local nombre = entrada:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    nombre:SetPoint("TOPLEFT", entrada, "TOPRIGHT", 12, 0)
    nombre:SetText(L["SPELL_NAME"])

    local tipo = entrada:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    tipo:SetPoint("TOPLEFT", nombre, "BOTTOMLEFT", 0, -2)
    tipo:SetText(L["SPELL_SUBTEXT"])
    tipo:SetTextColor(0.75, 0.65, 0.45)

    local descripcion = entrada:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    descripcion:SetPoint("TOPLEFT", tipo, "BOTTOMLEFT", 0, -4)
    descripcion:SetPoint("RIGHT", padre, "RIGHT", -24, 0)
    descripcion:SetJustifyH("LEFT")
    descripcion:SetText(L["SPELL_DESC"])

    local function Coger()
        ns.AsegurarMacro(true)
    end
    entrada:SetScript("OnDragStart", Coger)
    entrada:SetScript("OnClick", Coger)
    -- Tooltip al estilo de un hechizo: nombre en blanco y descripción en dorado.
    entrada:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(L["SPELL_NAME"], 1, 1, 1)
        GameTooltip:AddLine(L["SPELL_SUBTEXT"], 0.75, 0.65, 0.45)
        ns.AnadirCosteFelina(GameTooltip)
        GameTooltip:AddLine(L["SPELL_TOOLTIP"], 1, 0.82, 0, true)
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(L["SPELL_DRAG_HINT"], 0.6, 0.6, 0.6, true)
        GameTooltip:Show()
    end)
    entrada:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    return entrada
end

---------------------------------------------------------------------------------------------
-- Opciones
---------------------------------------------------------------------------------------------

local function CrearCasilla(padre, texto, y, leer, escribir)
    local c = CreateFrame("CheckButton", nil, padre, "UICheckButtonTemplate")
    c:SetSize(26, 26)
    c:SetPoint("BOTTOMLEFT", 20, y)
    c.Text:SetText(texto)
    c.Text:SetFontObject("GameFontHighlight")
    c:SetScript("OnClick", function(self)
        escribir(self:GetChecked())
    end)
    c.Actualizar = function()
        c:SetChecked(leer())
    end
    table.insert(casillas, c)
    return c
end

---------------------------------------------------------------------------------------------
-- La ventana
---------------------------------------------------------------------------------------------

local function CrearVentana()
    local f = CreateFrame("Frame", "DruidFangFormFrame", UIParent, "PortraitFrameTemplate")
    f:SetSize(ANCHO, ALTO)
    f:SetPoint("CENTER")
    f:SetFrameStrata("HIGH")
    f:SetToplevel(true)
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    table.insert(UISpecialFrames, "DruidFangFormFrame") -- se cierra con Escape
    PonerTitulo(f, "Druid: Fang Form")
    if f.SetPortraitToAsset then
        f:SetPortraitToAsset(ns.ICONO_BOTON)
    end

    -- Fondo: pantalla de carga de las Cuevas de los Lamentos, oscurecida. Se recorta la franja
    -- de arriba (lleva el logo de Warcraft) y los lados, manteniendo la proporción de la ventana.
    local fondo = f:CreateTexture(nil, "BACKGROUND", nil, 2)
    fondo:SetPoint("TOPLEFT", 3, -22)
    fondo:SetPoint("BOTTOMRIGHT", -3, 3)
    fondo:SetTexture(ns.FONDO_VENTANA)
    fondo:SetTexCoord(0.27, 0.73, 0.24, 1)
    fondo:SetVertexColor(0.32, 0.32, 0.32)
    f.fondo = fondo

    local intro = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    intro:SetPoint("TOPLEFT", 66, -36)
    intro:SetPoint("RIGHT", -20, 0)
    intro:SetJustifyH("LEFT")
    intro:SetText(L["WINDOW_INTRO"])
    f.intro = intro

    for i, hueco in ipairs(ns.HUECOS_VENTANA) do
        huecos[i] = CrearHueco(f, i, hueco)
    end

    -- Bajo los huecos, el lugar de donde vienen: las Cuevas de los Lamentos.
    local lugar = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    lugar:SetPoint("TOP", 0, -INICIO_HUECOS - #ns.HUECOS_VENTANA * SEPARACION_HUECOS + 4)
    lugar:SetText(L["WINDOW_PLACE"])
    lugar:SetTextColor(0.75, 0.65, 0.45)

    f.entrada = CrearEntradaHechizo(f)

    local primeraCasilla = CrearCasilla(f, L["OPTION_AUTO"], 68,
        function() return ns.db.restaurarAuto end,
        function(v) ns.db.restaurarAuto = v end)

    -- El estado va anclado justo encima de las casillas: si ocupa dos líneas, crece hacia
    -- arriba (hacia el hueco libre bajo las piezas) y nunca se monta sobre ellas.
    local estado = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    estado:SetPoint("BOTTOMLEFT", primeraCasilla, "TOPLEFT", 4, 10)
    estado:SetPoint("RIGHT", -20, 0)
    estado:SetJustifyH("LEFT")
    estado:SetJustifyV("BOTTOM")
    f.estado = estado
    f.casillaAuto = primeraCasilla
    f.casillaBoton = CrearCasilla(f, L["OPTION_BUTTON"], 42,
        function() return ns.db.mostrarBoton end,
        function(v) ns.db.mostrarBoton = v; ns.ColocarBoton() end)
    CrearCasilla(f, L["OPTION_MINIMAP"], 16,
        function() return not ns.dbPersonaje.minimapa.hide end,
        function(v) ns.MostrarIconoMinimapa(v) end)

    -- Soltar una pieza en cualquier parte de la ventana la marca en su hueco.
    f:SetScript("OnReceiveDrag", function()
        MarcarDesdeCursor(nil)
    end)
    f:SetScript("OnMouseUp", function()
        if GetCursorInfo() == "item" then
            MarcarDesdeCursor(nil)
        end
    end)
    f:SetScript("OnShow", function()
        PlaySound(SOUNDKIT.IG_CHARACTER_INFO_OPEN)
        ns.ActualizarVentana()
        if ns.esDruida then
            ns.ActualizarBolsas()
        end
    end)
    f:SetScript("OnHide", function()
        PlaySound(SOUNDKIT.IG_CHARACTER_INFO_CLOSE)
        if ns.esDruida then
            ns.ActualizarBolsas()
        end
    end)
    f:Hide()
    return f
end

-- Personaje que no es druida: el santuario se ve, pero sellado. Huecos, entrada de la forma y
-- opciones del druida, apagados y sin respuesta al ratón; solo funciona la casilla del icono
-- del minimapa (petición del usuario, 2026-12-02).
local function SellarSantuario(f)
    f.fondo:SetVertexColor(0.2, 0.2, 0.2)
    f.intro:SetText(L["WINDOW_INTRO_SEALED"])
    for _, b in ipairs(huecos) do
        b:EnableMouse(false)
        b:SetAlpha(0.5)
        b.icono:Hide()
        b.borde:Hide()
        b.vacio:SetDesaturated(true)
        b.nombre:SetText(_G[ns.TIPO_POR_HUECO[b.hueco]] or "")
        b.nombre:SetTextColor(0.5, 0.5, 0.5)
        b.detalle:SetText(L["SLOT_SEALED"])
        b.detalle:SetTextColor(0.5, 0.5, 0.5)
    end
    f.entrada:EnableMouse(false)
    f.entrada:SetAlpha(0.5)
    f.entrada.icono:SetDesaturated(true)
    for _, c in ipairs({ f.casillaAuto, f.casillaBoton }) do
        c:Disable()
        c.Text:SetTextColor(0.5, 0.5, 0.5)
    end
    f.estado:SetText(L["NOT_DRUID"])
    f.estado:SetTextColor(1, 0.3, 0.3)
    f:SetScript("OnReceiveDrag", nil)
    f:SetScript("OnMouseUp", nil)
end

function ns.ActualizarVentana()
    if not ns.VentanaAbierta() then
        return
    end
    if not ns.esDruida then
        for _, c in ipairs(casillas) do
            c.Actualizar()
        end
        return
    end
    local conjuntoCompleto = ns.ConjuntoMarcado()
    for _, b in ipairs(huecos) do
        ActualizarHueco(b)
        for _, brillo in ipairs(b.brillos) do
            brillo:SetShown(conjuntoCompleto)
            if conjuntoCompleto and not brillo.latido:IsPlaying() then
                brillo.latido:Play()
            elseif not conjuntoCompleto then
                brillo.latido:Stop()
            end
        end
    end
    for _, c in ipairs(casillas) do
        c.Actualizar()
    end
    local estado = ns.EstadoConjunto()
    if ns.EnSerpiente() then
        ventana.estado:SetText(L["STATUS_ACTIVE"])
        ventana.estado:SetTextColor(0.3, 1, 0.3)
    elseif not estado.marcado then
        ventana.estado:SetText(L["STATUS_NEED_MARKS"])
        ventana.estado:SetTextColor(1, 0.82, 0)
    elseif #estado.noEncontradas > 0 then
        ventana.estado:SetText(L["NOT_CARRIED"]:format(ns.NombresDePiezas(estado.noEncontradas)))
        ventana.estado:SetTextColor(1, 0.3, 0.3)
    else
        ventana.estado:SetText(L["STATUS_READY"])
        ventana.estado:SetTextColor(0.4, 0.75, 1)
    end
end

function ns.AlternarVentana()
    if not ventana then
        ventana = CrearVentana()
        if not ns.esDruida then
            SellarSantuario(ventana)
        end
    end
    ventana:SetShown(not ventana:IsShown())
end
