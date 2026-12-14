-- Botón de la forma de serpiente, junto a los botones de forma del druida. Solo aparece
-- cuando las 5 piezas están marcadas en la ventana.
--
-- Usa la misma plantilla visual que los botones de forma de Blizzard (StanceButtonTemplate
-- hereda de SmallActionButtonTemplate): mismo marco, máscara del icono, tamaño y resaltado de
-- «forma activa». El comportamiento es el de un botón seguro de Blizzard
-- (SecureActionButtonTemplate) que ejecuta el mismo texto que la macro: no hace nada que no
-- haga una macro pulsada por el jugador. Al ser seguro, el juego no deja moverlo ni cambiarlo
-- en combate: todo lo que lo coloca espera a salir de combate.
local _, ns = ...
local L = ns.L

local TAMANO_POR_DEFECTO = 30
local SEPARACION_POR_DEFECTO = 6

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
    -- El orden importa: en «inherits» manda la última plantilla. SmallActionButtonTemplate trae
    -- (vía FlyoutButtonTemplate) su propio OnClick de menú desplegable, que pisaba el clic seguro
    -- y dejaba el botón sin hacer nada (2026-12-02). Por eso va primero lo visual y al final
    -- SecureActionButtonTemplate, igual que hace Blizzard con sus botones de acción
    -- (ActionBarButtonTemplate = "ActionButtonTemplate, ActionBarButtonCodeTemplate").
    -- No se arregla con SetScript("OnClick", SecureActionButton_OnClick): un script puesto
    -- desde un addon se ejecuta como no seguro y el juego bloquearía el cambio de forma.
    boton = CreateFrame("CheckButton", "DruidFangFormButton", UIParent,
        "SmallActionButtonTemplate, SecureActionButtonTemplate")
    -- Fuera los scripts de «botón de acción» de la plantilla: este botón no tiene una acción de
    -- la barra; ejecuta su propio texto de macro.
    boton:SetScript("OnAttributeChanged", nil)
    boton:SetScript("OnDragStart", nil)
    boton:RegisterForClicks("AnyUp", "AnyDown") -- el botón seguro solo actúa en uno de los dos
    boton:SetAttribute("type", "macro")
    boton:SetAttribute("macrotext", ns.TextoMacro())
    boton.icon:SetTexture(ns.ICONO_BOTON)

    -- Al pulsarlo, el juego marca o desmarca la casilla solo; el estado real lo pone
    -- ActualizarBoton (marcada = en forma de serpiente).
    boton:HookScript("PostClick", function()
        ns.ActualizarBoton()
    end)

    boton:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(L["SPELL_NAME"], 1, 1, 1)
        ns.AnadirCosteFelina(GameTooltip) -- el maná que cuesta, como en las demás formas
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
    local ultimo = UltimoBotonDeFormas()
    if ultimo then
        boton:SetScale(ultimo:GetEffectiveScale() / UIParent:GetEffectiveScale())
        boton:SetSize(ultimo:GetSize())
        boton:SetPoint("LEFT", ultimo, "RIGHT", Separacion(), 0)
        boton.pegado = true
    else
        boton:SetScale(1)
        boton:SetSize(TAMANO_POR_DEFECTO, TAMANO_POR_DEFECTO)
        local p = ns.db.posicion
        if p then
            boton:SetPoint(p[1], UIParent, p[2], p[3], p[4])
        else
            boton:SetPoint("CENTER", UIParent, "CENTER", 0, -150)
        end
        boton.pegado = false
    end
    boton:Show()
    ns.ActualizarBoton()
end

-- Lo que el juego dice ahora mismo de la forma felina en la barra de formas: su textura (que,
-- con la forma activa, es la imagen de «forma activa», el halo de luz), si se puede usar y su
-- posición en la barra (para su tiempo de espera).
local function InfoFormaFelina()
    for i = 1, GetNumShapeshiftForms() do
        local textura, activa, utilizable, idHechizo = GetShapeshiftFormInfo(i)
        if idHechizo == ns.HECHIZO_FORMA_FELINA then
            return textura, activa, utilizable, i
        end
    end
end

-- ¿Está la forma felina en tiempo de espera (el de entre hechizos o el suyo propio)? Es el
-- mismo dato con el que Blizzard dibuja el círculo gris en los botones de forma.
function ns.FelinaEnEspera()
    local _, _, _, indice = InfoFormaFelina()
    if not indice then
        return false
    end
    local inicio, duracion = GetShapeshiftFormCooldown(indice)
    return inicio and duracion and inicio > 0 and duracion > 0 and (inicio + duracion) > GetTime()
end

-- ¿Falta maná para la forma felina? Lo dice el propio juego (C_Spell.IsSpellUsable, la misma
-- función con la que Blizzard pinta sin maná los botones de sus menús de hechizos).
function ns.FelinaSinMana()
    if not (C_Spell and C_Spell.IsSpellUsable) then
        return false
    end
    local _, sinMana = C_Spell.IsSpellUsable(ns.HECHIZO_FORMA_FELINA)
    return sinMana and true or false
end

-- ¿Va a salir la forma felina si se lanza ahora? Con maná, sin tiempo de espera y donde se
-- puede usar (no en un hipogrifo, por ejemplo). Es lo que el juego comprueba antes de enviar el
-- hechizo: si no se cumple, /dff toggle no se pone las piezas.
function ns.FelinaLista()
    local _, _, utilizable, indice = InfoFormaFelina()
    return indice ~= nil and utilizable and not ns.FelinaSinMana() and not ns.FelinaEnEspera()
end

-- Aspecto, copiando el del botón de la forma felina de Blizzard (StanceBarMixin:UpdateState):
-- - en serpiente: el icono de «forma activa» que muestra la felina y la casilla marcada;
-- - apagado (icono a 0.4, como Blizzard) cuando la forma felina no se puede usar (en un
--   hipogrifo, por ejemplo), en combate, si aún no se conoce o si falta maná para ella. Lo del
--   maná solo cuenta fuera de la forma felina: en ella, el clic (ponerse las piezas o mudar la
--   piel) no gasta maná.
-- La casilla solo se toca fuera de combate, por prudencia con un botón seguro.
function ns.ActualizarBoton()
    if not boton then
        return
    end
    local texturaFelina, _, felinaUtilizable, indiceFelina = InfoFormaFelina()
    local enSerpiente = ns.EnSerpiente()
    -- El círculo gris del tiempo de espera, copiado del botón de la forma felina (Blizzard lo
    -- pone igual: GetShapeshiftFormCooldown + CooldownFrame_Set).
    if boton.cooldown and indiceFelina and CooldownFrame_Set then
        local inicio, duracion, activo = GetShapeshiftFormCooldown(indiceFelina)
        CooldownFrame_Set(boton.cooldown, inicio, duracion, activo)
    end
    if enSerpiente and texturaFelina then
        boton.icon:SetTexture(texturaFelina)
    else
        boton.icon:SetTexture(ns.ICONO_BOTON)
    end
    local apagado = ns.EnCombate() or not ns.ConoceFormaFelina() or not felinaUtilizable
        or (not ns.EnFormaFelina() and ns.FelinaSinMana())
    boton.icon:SetDesaturated(false)
    boton.icon:SetVertexColor(apagado and 0.4 or 1, apagado and 0.4 or 1, apagado and 0.4 or 1)
    if not InCombatLockdown() then
        boton:SetChecked(enSerpiente)
    end
end

-- Cada vez que Blizzard repinta la barra de formas, se repinta también este botón: así van
-- siempre a la par (montar, vuelos, cambiar de forma, enfriamientos…).
function ns.EngancharBarraDeFormas()
    local barra = _G.StanceBar
    if barra and barra.UpdateState and not ns.barraEnganchada then
        hooksecurefunc(barra, "UpdateState", ns.ActualizarBoton)
        ns.barraEnganchada = true
    end
end
