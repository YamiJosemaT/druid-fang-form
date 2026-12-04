-- Icono del minimapa (LibDBIcon, el que usan Questie y casi todos los addons) y entrada en el
-- menú de addons del minimapa de Blizzard (el «compartimento»). Los dos abren la ventana.
local _, ns = ...
local L = ns.L

local NOMBRE = "DruidFangForm"
local iconos -- LibDBIcon-1.0, si se ha cargado

local function RellenarTooltip(tooltip)
    tooltip:AddLine("Druid: Fang Form")
    tooltip:AddLine(L["MINIMAP_TOOLTIP"], 1, 1, 1)
end

function ns.CrearIconoMinimapa()
    local LDB = LibStub and LibStub("LibDataBroker-1.1", true)
    iconos = LibStub and LibStub("LibDBIcon-1.0", true)
    if not (LDB and iconos) then
        return
    end
    local objeto = LDB:NewDataObject(NOMBRE, {
        type = "launcher",
        text = "Druid: Fang Form",
        icon = ns.ICONO_BOTON,
        OnClick = function()
            ns.AlternarVentana()
        end,
        OnTooltipShow = RellenarTooltip,
    })
    -- LibDBIcon guarda aquí la posición alrededor del minimapa y si está oculto.
    iconos:Register(NOMBRE, objeto, ns.dbPersonaje.minimapa)
end

function ns.MostrarIconoMinimapa(mostrar)
    ns.dbPersonaje.minimapa.hide = not mostrar
    if iconos then
        if mostrar then
            iconos:Show(NOMBRE)
        else
            iconos:Hide(NOMBRE)
        end
    end
end

-- Funciones globales que nombra el .toc (## AddonCompartmentFunc…).
function DruidFangForm_AlPulsarCompartimento()
    ns.AlternarVentana()
end

function DruidFangForm_AlEntrarCompartimento(_, boton)
    GameTooltip:SetOwner(boton, "ANCHOR_LEFT")
    RellenarTooltip(GameTooltip)
    GameTooltip:Show()
end

function DruidFangForm_AlSalirCompartimento()
    GameTooltip:Hide()
end
