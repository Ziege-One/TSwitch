---------------------------------------------------------------------------
-- TSwitch - Touch-Buttons fuer EdgeTX                                   --
--                                                                       --
-- Author:  DerRCModellbauer                                             --
-- Benoetigt EdgeTX 2.11 oder neuer (LVGL-API), Farbdisplay mit Touch    --
--                                                                       --
-- Copyright (C) EdgeTX                                                  --
--                                                                       --
-- License GPLv2: http://www.gnu.org/licenses/gpl-2.0.html               --
--                                                                       --
-- This program is free software; you can redistribute it and/or modify  --
-- it under the terms of the GNU General Public License version 2 as     --
-- published by the Free Software Foundation.                            --
--                                                                       --
-- See the GNU General Public License for more details.                  --
---------------------------------------------------------------------------

local name = "TSwitch"

local options = {
	{ "Switch1LS", VALUE, 30, 1, 57 },   -- erster von 8 LS (LS1 ... LS57)
	{ "Config",    VALUE, 1, 1, 10 },    -- Konfiguration aus config.lua
}

local function translate(opt)
	local t = {
		Switch1LS = "Erster LS",
		Config    = "Konfig",
	}
	return t[opt]
end

local function create(zone, options)
	-- Programmteil nur bei Bedarf laden, spart Speicher
	local app = loadScript("/WIDGETS/" .. name .. "/app.lua")()
	local wgt = app.create(zone, options)
	wgt._app = app
	return wgt
end

local function update(wgt, options)  return wgt._app.update(wgt, options) end
local function background(wgt)       return wgt._app.background(wgt)      end
local function refresh(wgt, event, touchState) return wgt._app.refresh(wgt, event, touchState) end

return {
	name       = name,
	options    = options,
	translate  = translate,
	create     = create,
	update     = update,
	refresh    = refresh,
	background = background,
	useLvgl    = true,
}
