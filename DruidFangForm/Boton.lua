-- Botón de la forma de serpiente, junto a los botones de forma del druida. Solo aparece
-- cuando las 5 piezas están marcadas en la ventana.
--
-- Es un botón seguro de Blizzard (SecureActionButtonTemplate) que ejecuta el mismo texto que
-- la macro: no hace nada que no haga una macro pulsada por el jugador. Al ser seguro, el juego
-- no deja moverlo ni cambiarlo en combate: todo lo que lo coloca espera a salir de combate.
local _, ns = ...
local L = ns.L

local TAMANO_POR_DEFECTO = 30
local SEPARACION_POR_DEFECTO = 6
local PROPORCION_MARCO = 66 / 36 -- el marco de los botones clásicos es mayor que el icono

local boton

local function UltimoBotonDeFormas()
    local ultimo
    for i = 1, 10 do
        local b = _G["StanceButton" .. i]
        if b and b:IsVisible() then -- IsVisible: también la barra entera debe verse
            ultimo = b
        end
    end
    return ultimo
end

-- La misma separación que hay entre los dos primeros botones de forma.
local function Separacion()
    local b1, b2 = _G.StanceButton1, _G.StanceButton2
    if b1 and b2 and b1:IsVisible() and b2:IsVisible() and b1:GetRight() and b2:GetLeft() then
        local separacion = b2:GetLeft() - b1:GetRight()
        if separacion >= 0 and separacion < 20 then
            return separacion
        end
    end
    return SEPARACION_POR_DEFECTO
end

local function GuardarPosicion(self)
    local punto, _, puntoRelativo, x, y = self:GetPoint()
    ns.db.posicion = { punto, puntoRelativo, x, y }
end

function ns.CrearBoton()
    if boton then
        return
    end
    boton = CreateFrame("Button", "DruidFangFormButton", UIParent, "SecureActionButtonTemplate")
    boton:RegisterForClicks("AnyUp", "AnyDown") -- el botón seguro solo actúa en uno de los dos
    boton:SetAttribute("type", "macro")
    boton:SetAttribute("macrotext", ns.TextoMacro())

    local icono = boton:CreateTexture(nil, "BACKGROUND")
    icono:SetAllPoints()
    icono:SetTexture(ns.ICONO_BOTON)
    icono:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    boton.icono = icono

    boton:SetNormalTexture("Interface\\Buttons\\UI-Quickslot2")
    local marco = boton:GetNormalTexture()
    marco:ClearAllPoints()
    marco:SetPoint("CENTER")
    boton:SetPushedTexture("Interface\\Buttons\\UI-Quickslot-Depress")
    boton:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")

    local activo = boton:CreateTexture(nil, "OVERLAY")
    activo:SetTexture("Interface\\Buttons\\CheckButtonHilight")
    activo:SetBlendMode("ADD")
    activo:SetAllPoints()
    activo:Hide()
    boton.activo = activo

    boton:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Druid: Fang Form")
        for _, linea in ipairs(ns.LineasEstado()) do
            GameTooltip:AddLine(linea.texto, linea.r, linea.g, linea.b, true)
        end
        if not self.pegado then
            GameTooltip:AddLine(L["TOOLTIP_DRAG"], 0.6, 0.6, 0.6, true)
        end
        GameTooltip:Show()
    end)
    boton:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    -- Si no hay barra de formas a la que pegarse, se puede mover con Mayús + arrastrar.
    boton:SetMovable(true)
    boton:SetClampedToScreen(true)
    boton:RegisterForDrag("LeftButton")
    boton:SetScript("OnDragStart", function(self)
        if not self.pegado and IsShiftKeyDown() and not InCombatLockdown() then
            self:StartMoving()
        end
    end)
    boton:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        if not self.pegado then
            GuardarPosicion(self)
        end
    end)
end

-- Coloca el botón a la derecha del último botón de forma, con su mismo tamaño y escala.
function ns.ColocarBoton()
    if not boton then
        return
    end
    if InCombatLockdown() then
        ns.colocarPendiente = true
        return
    end
    ns.colocarPendiente = false
    boton:SetAttribute("macrotext", ns.TextoMacro())
    -- Solo aparece con las 5 piezas marcadas en la ventana (y si la opción está activada).
    if not ns.db.mostrarBoton or not ns.ConjuntoMarcado() then
        boton:Hide()
        return
    end

    boton:ClearAllPoints()
    local tamano = TAMANO_POR_DEFECTO
    local ultimo = UltimoBotonDeFormas()
    if ultimo then
        tamano = ultimo:GetWidth()
        boton:SetScale(ultimo:GetEffectiveScale() / UIParent:GetEffectiveScale())
        boton:SetPoint("LEFT", ultimo, "RIGHT", Separacion(), 0)
        boton.pegado = true
    else
        boton:SetScale(1)
        local p = ns.db.posicion
        if p then
            boton:SetPoint(p[1], UIParent, p[2], p[3], p[4])
        else
            boton:SetPoint("CENTER", UIParent, "CENTER", 0, -150)
        end
        boton.pegado = false
    end
    boton:SetSize(tamano, tamano)
    boton:GetNormalTexture():SetSize(tamano * PROPORCION_MARCO, tamano * PROPORCION_MARCO)
    boton:Show()
    ns.ActualizarBoton()
end

-- Solo aspecto (esto sí se puede en combate): apagado en combate, iluminado en serpiente.
function ns.ActualizarBoton()
    if not boton then
        return
    end
    local apagado = ns.EnCombate() or not ns.ConoceFormaFelina()
    boton.icono:SetDesaturated(apagado)
    boton.icono:SetVertexColor(apagado and 0.6 or 1, apagado and 0.6 or 1, apagado and 0.6 or 1)
    boton.activo:SetShown(ns.EnSerpiente())
end
