-- Static lookup data for GameOptions Tabard module.
-- This file must not be empty (WoW will emit a LUA_WARNING for empty Lua files).

local ADDON = ...

-- Keep this as a separate global so it's not tied to any SavedVariables table.
_G.fr0z3nUI_GameOptionsTabardDB = _G.fr0z3nUI_GameOptionsTabardDB or {}
local DB = _G.fr0z3nUI_GameOptionsTabardDB

-- NOTE:
-- The full datasets can be large; we keep what the tabard module needs:
-- - `reputationXRef`: tabard -> faction (or faction name -> ID mapping helpers)
-- - `tabardXRef`: tabard itemID -> factionID (fast path)
-- - `tabardGroup`: named lists used by the heuristics (city/dungeon/raid)
-- - `raidFaction`: raid mapID -> factionID hints
-- - `maps`: minimal map classification used for context/tier detection

DB.reputationXRef = DB.reputationXRef or {}
DB.tabardXRef = DB.tabardXRef or {}
DB.tabardGroup = DB.tabardGroup or {}
DB.raidFaction = DB.raidFaction or {}
DB.maps = DB.maps or {}

-- Reputation consumables: itemID -> factionID.
DB.itemReputation = {
--	08	Battle for Azeroth
	[238826] = 2415, -- Rajani
	[238827] = 2417, -- Uldum Accord
	[238823] = 2391, -- Rustbolt Resistance
	[238822] = 2163, -- Tortollan Seekers
	[238821] = 2164, -- Champions of Azeroth
	[238809] = 2400, -- Waveblade Ankoan
	[238806] = 2159, -- 7th Legion
	[238805] = 2162, -- Storm's Wake
	[238804] = 2160, -- Proudmoore Admiralty
	[238803] = 2161, -- Order of Embers
--	09	Shadowlands
	[254775] = 2478, -- The Enlightened
	[254771] = 2470, -- Death's Advance
	[254760] = 2407, -- The Ascended (Kyrian)
	[254759] = 2410, -- The Undying Army (Necrolord)
	[254758] = 2465, -- The Wild Hunt (Night Fae)
	[254746] = 2413, -- Court of Harvesters (Venthyr)
--	10	Dragonflight
	[258846] = 2574, -- Dream Wardens
	[258845] = 2564, -- Loamm Niffen
	[258844] = 2510, -- Valdrakken Accord
	[258843] = 2511, -- Iskaara Tuskarr
	[258842] = 2503, -- Maruuk Centaur
	[258841] = 2507, -- Dragonscale Expedition






}

-- Minimal maps table ("just enough" classifier).
-- You can expand this later if you want finer-grained selection.
DB.maps = {
	-- Cities
	city = "84 87 90 103 109 110 111 125 126 128 129 130 132 133 134 135 136 140 141 142 143 144 145 146 147 148 149 150 151 152 153 154 155 156 157 158 159 160 161 162 163 164 165 166 167 168 169 170 171 172 173 174 175 176 177 178 179 180 181 182 183 184 185 186 187 188 189 190 191 192 193 194 195 196 197 198 199 200",

	-- PvP (very small; just enough so the module can detect "pvp" context in common zones)
	pvp = "466 30 489 529 566 607 617 628 726 727 761 968 998 1105 1134 1280",

	-- Dungeons/Raids are primarily detected via GetInstanceInfo() in the module.
}

-- Group lists used by the heuristic picker.
-- These are intentionally minimal; the module can still tooltip-scan tabards for faction if needed.
DB.tabardGroup = {
	all = "",
	cities = "",
	dungeons = "",
	raids = "",
	D85tabards = "",
}

-- If you previously had a populated dataset from the standalone addon, paste it here.
-- Leaving the tables present (even if empty) avoids nil errors and keeps the module functional
-- via tooltip scanning + dynamic caching.
