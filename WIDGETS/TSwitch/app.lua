---------------------------------------------------------------------------
-- TSwitch - Programmteil (wird von main.lua bei Bedarf geladen)         --
--                                                                       --
-- Author:  DerRCModellbauer                                             --
-- Benoetigt EdgeTX 2.11 oder neuer (LVGL-API)                           --
--                                                                       --
-- License GPLv2: http://www.gnu.org/licenses/gpl-2.0.html               --
---------------------------------------------------------------------------

local VERSION = "1.0"
local NUM     = 8      -- Anzahl Buttons
local HOLD    = 50     -- so lange (1/100 s) wird der gewuenschte Zustand
                       -- angezeigt, bis der LS ihn uebernommen hat

local M = {}

---------------------------------------------------------------------------
-- Konfiguration (Beschriftungen aus config.lua)
---------------------------------------------------------------------------

local allConfigs

local function getCfg(wgt)
	if not allConfigs then
		local chunk = loadScript("/WIDGETS/TSwitch/config.lua")
		allConfigs = (chunk and chunk()) or {}
	end
	return allConfigs[wgt.options.Config] or allConfigs[1] or { name = "TSwitch" }
end

local function buttonText(cfg, i)
	return cfg["button" .. i] or tostring(i)
end

-- 0 = Schalter, > 0 = Taster mit Zeit, < 0 = Taster solange gedrueckt
local function tasterTime(cfg, i)
	return tonumber(cfg["taster" .. i]) or 0
end

---------------------------------------------------------------------------
-- Logische Schalter
---------------------------------------------------------------------------

-- Index fuer die EdgeTX-Funktionen (0 = LS1)
local function lsId(wgt, i)
	return wgt.options.Switch1LS - 1 + (i - 1)
end

local function lsValue(wgt, i)
	return getLogicalSwitchValue(lsId(wgt, i)) == true
end

-- Zustand fuer die Anzeige: kurz nach einem Tastendruck der gewuenschte
-- Wert, danach der tatsaechliche Wert des LS (auch wenn er von woanders
-- geschaltet wurde)
local function isOn(wgt, i)
	if wgt.pending[i] ~= nil then
		return wgt.pending[i]
	end
	local t = wgt.wantAt[i]
	if t and (getTime() - t) < HOLD then
		return wgt.want[i]
	end
	return lsValue(wgt, i)
end

-- setStickySwitch hat nur einen Puffer mit 8 Plaetzen. Ist er voll, bleibt
-- der Wunsch stehen und wird beim naechsten Durchlauf erneut gesendet.
local function send(wgt, i)
	local v = wgt.pending[i]
	if v == nil then return end
	local bufferFull = setStickySwitch(lsId(wgt, i), v)
	if not bufferFull then
		wgt.pending[i] = nil
		wgt.wantAt[i]  = getTime()
	end
end

local function request(wgt, i, value)
	wgt.pending[i] = value
	wgt.want[i]    = value
	wgt.wantAt[i]  = getTime()
	send(wgt, i)
end

-- Laeuft immer (Vollbild, Widget und im Hintergrund):
-- Taster-Zeit abarbeiten und ausstehende Befehle senden
local function tick(wgt)
	local now = getTime()
	for i = 1, NUM do
		local off = wgt.offAt[i]
		if off and now >= off then
			wgt.offAt[i] = nil
			request(wgt, i, false)
		end
		send(wgt, i)
	end
end

-- Die 8 LS muessen vom Typ "Sticky" sein, sonst kann Lua sie nicht schalten
local function ensureSticky(wgt)
	for i = 1, NUM do
		local idx = lsId(wgt, i)
		local ls = model.getLogicalSwitch(idx)
		if ls and ls.func ~= LS_FUNC_STICKY then
			model.setLogicalSwitch(idx, { func = LS_FUNC_STICKY })
		end
	end
end

-- Toggle-Button gedrueckt
local function onPress(wgt, cfg, i)
	local new = not isOn(wgt, i)
	request(wgt, i, new)
	local t = tasterTime(cfg, i)
	if new and t > 0 then
		wgt.offAt[i] = getTime() + t
	else
		wgt.offAt[i] = nil
	end
	wgt.shown[i] = new
	return new and 1 or 0
end

---------------------------------------------------------------------------
-- Anzeige im Widget (kein Vollbild)
---------------------------------------------------------------------------

local function buildNormal(wgt)
	lvgl.clear()
	wgt.fs  = false
	wgt.btn = {}

	local cfg  = getCfg(wgt)
	local w, h = wgt.normW, wgt.normH

	-- kleine Zone (z. B. Topbar): nur 8 Kaestchen
	if h < 60 then
		local s = math.min(math.floor((w - 4) / NUM) - 2, h - 4)
		for i = 1, NUM do
			local x = 2 + (i - 1) * (s + 2)
			lvgl.rectangle({ x = x, y = 2, w = s, h = s, color = COLOR_THEME_SECONDARY1, thickness = 1 })
			lvgl.rectangle({ x = x, y = 2, w = s, h = s, color = COLOR_THEME_ACTIVE, filled = true,
				visible = function() return isOn(wgt, i) end })
		end
		return
	end

	local TITLE = 22
	local rowH  = math.floor((h - TITLE - 4) / 4)
	local colW  = math.floor((w - 15) / 2)
	local font  = (rowH >= 24) and 0 or SMLSIZE

	lvgl.rectangle({ x = 0, y = 0, w = w, h = h, color = COLOR_THEME_EDIT, thickness = 1 })
	lvgl.label({ x = 5, y = 1, w = w - 10, text = cfg.name or "", color = COLOR_THEME_SECONDARY1 })

	for i = 1, NUM do
		local col = (i <= 4) and 0 or 1
		local row = (i - 1) % 4
		local x = 5 + col * (colW + 5)
		local y = TITLE + row * rowH
		lvgl.rectangle({ x = x, y = y, w = colW, h = rowH - 1, color = COLOR_THEME_ACTIVE, filled = true,
			visible = function() return isOn(wgt, i) end })
		lvgl.label({ x = x + 2, y = y, w = colW - 4, text = buttonText(cfg, i), font = font,
			color = COLOR_THEME_SECONDARY1 })
	end
end

---------------------------------------------------------------------------
-- Vollbild mit Touch-Buttons
---------------------------------------------------------------------------

local function buildFull(wgt)
	lvgl.clear()
	wgt.fs    = true
	wgt.btn   = {}
	wgt.shown = {}

	local cfg    = getCfg(wgt)
	local W, H   = LCD_W, LCD_H
	local HEADER = 40

	-- Kopfzeile
	lvgl.rectangle({ x = 0, y = 0, w = W, h = HEADER, color = COLOR_THEME_SECONDARY1, filled = true })
	lvgl.label({ x = 10, y = 2, w = W - 170, text = cfg.name or "", font = DBLSIZE, color = COLOR_THEME_PRIMARY2 })
	lvgl.label({ x = W - 160, y = 12, w = 100, text = "Version: " .. VERSION, font = SMLSIZE,
		color = COLOR_THEME_PRIMARY2, align = RIGHT })
	lvgl.button({ x = W - 48, y = 4, w = 42, h = 32, text = "X",
		press = function() lvgl.exitFullScreen() return 0 end })

	-- 8 Buttons, 2 Spalten x 4 Reihen
	local MARGIN, GAP = 8, 12
	local top  = HEADER + 6
	local bw   = math.floor((W - 2 * MARGIN - GAP) / 2)
	local rowH = math.floor((H - top - 4) / 4)
	local bh   = rowH - 8

	for i = 1, NUM do
		local col  = (i <= 4) and 0 or 1
		local row  = (i - 1) % 4
		local x    = MARGIN + col * (bw + GAP)
		local y    = top + row * rowH
		local text = buttonText(cfg, i)

		if tasterTime(cfg, i) < 0 then
			-- Taster: an solange gedrueckt
			lvgl.momentaryButton({ x = x, y = y, w = bw, h = bh, text = text, font = MIDSIZE,
				press   = function() wgt.offAt[i] = nil; request(wgt, i, true) end,
				release = function() request(wgt, i, false) end })
		else
			-- Schalter bzw. Taster mit Zeit
			local on = isOn(wgt, i)
			wgt.shown[i] = on
			wgt.btn[i] = lvgl.button({ x = x, y = y, w = bw, h = bh, text = text, font = MIDSIZE,
				checked = on,
				press = function() return onPress(wgt, cfg, i) end })
		end
	end
end

-- Buttons an den echten LS-Zustand anpassen (z. B. Taster-Zeit abgelaufen
-- oder LS von woanders geschaltet)
local function syncButtons(wgt)
	for i = 1, NUM do
		local b = wgt.btn[i]
		if b then
			local on = isOn(wgt, i)
			if on ~= wgt.shown[i] then
				wgt.shown[i] = on
				b:set({ checked = on })
			end
		end
	end
end

---------------------------------------------------------------------------
-- Widget-Funktionen
---------------------------------------------------------------------------

function M.create(zone, options)
	return {
		zone    = zone,
		options = options,
		normW   = zone.w,
		normH   = zone.h,
		pending = {},
		want    = {},
		wantAt  = {},
		offAt   = {},
		shown   = {},
		btn     = {},
		fs      = false,
	}
end

function M.update(wgt, options)
	wgt.options = options
	if lvgl == nil then return end

	-- Einstellungen geaendert: LS pruefen, alte Taster-Zeiten verwerfen
	local key = options.Switch1LS .. "/" .. options.Config
	if key ~= wgt.optKey then
		wgt.optKey = key
		wgt.offAt, wgt.pending, wgt.want, wgt.wantAt = {}, {}, {}, {}
		ensureSticky(wgt)
	end

	if lvgl.isFullScreen() then
		buildFull(wgt)
	else
		-- Beim Verlassen des Vollbilds meldet EdgeTX die alte Zonengroesse
		-- nicht neu, deshalb wird sie hier gemerkt
		wgt.normW, wgt.normH = wgt.zone.w, wgt.zone.h
		buildNormal(wgt)
	end
end

function M.background(wgt)
	if lvgl == nil then return end
	tick(wgt)
end

function M.refresh(wgt, event, touchState)
	if lvgl == nil then
		lcd.drawText(5, 5, "TSwitch braucht EdgeTX 2.11+", SMLSIZE + COLOR_THEME_WARNING)
		return
	end

	tick(wgt)

	local fs = lvgl.isFullScreen()
	if fs ~= wgt.fs then
		if fs then buildFull(wgt) else buildNormal(wgt) end
	end

	if fs then
		syncButtons(wgt)
	end
end

return M
