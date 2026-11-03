local _, ns = ...

ns.db = ns.db or {}
ns.db.rules = ns.db.rules or {}

-- XP04 database pack
-- Add rules like:
-- ns.db.rules[123456] = ns.db.rules[123456] or {}
-- ns.db.rules[123456].__meta = { zone = "Zone, Continent", npc = "NPC Name" }
-- ns.db.rules[123456][98765] = { text = [[Option text]] }
--   pcn = "Name-Realm"   -- only if you are this character
--   pcn = {"Name-Realm", "Alt-Realm"} -- only if you are ANY of these characters

local H = ns.TalkDB
local t
local SetZone, NPC, MAP = H.SetZone, H.NPC, H.MAP
local TalkCacheSeen, GetCharacterCacheKey = H.TalkCacheSeen, H.GetCharacterCacheKey
local GetViewGossipState = H.GetViewGossipState


SetZone("Deepholm, The Maelstrom")


	t = NPC("Caretaker Muumwa <Innkeeper>", {45300,})
	t[00000] = { text = "Vendor", prSel = "Opening Vendor, Shift+Click NPC to bind Hearth", }
	t[39199] = { text = "Hearth", xpop = { which = "GOSSIP_CONFIRM", containsAll = { "do you want to make", "your new home" }, within = 3, }, prio = -10, noAuto = true }

	t = NPC("Bordin Steadyfist", {66815,})
	t.__meta.PetBattle = true                                                                              -- First NPCID, hides Zygor + shows Rematch mini on target
	t[41913] = { text = "Think you can take me in a pet battle? Let's fight!", mount = true, xpop = { which = "GOSSIP_CONFIRM", containsAny = { "Let's rumble" }, within = 3, }, close = true,}


SetZone("Mount Hyjal, Kalimdor")


	t = NPC("Sebelia <Innkeeper>", {40843,})
	t[38551] = { text = "Vendor", prSel = "Opening Vendor, Shift+Click NPC to bind Hearth", prio = -5 }
	t[38550] = { text = "Hearth", xpop = { which = "GOSSIP_CONFIRM", containsAll = { "do you want to make", "your new home" }, within = 3, }, prio = -10, noAuto = true }

	t = NPC("Brok", {66819,})
	t.__meta.PetBattle = true                                                                              -- First NPCID, hides Zygor + shows Rematch mini on target
	t[41915] = { text = "Think you can take me in a pet battle? Let's fight!", mount = true, xpop = { which = "GOSSIP_CONFIRM", containsAny = { "Let's do it" }, within = 3, }, close = true,}


SetZone("Twilight Highlands, Eastern Kingdoms")


	t = NPC("Goz Banefury", {66822,})
	t.__meta.PetBattle = true                                                                              -- First NPCID, hides Zygor + shows Rematch mini on target
	t[41917] = { text = "Think you can take me in a pet battle? Let's fight!", mount = true, xpop = { which = "GOSSIP_CONFIRM", containsAny = { "Bring it on" }, within = 3, }, close = true,}


SetZone("Uldum, Kalimdor")


	t = NPC("Kazemde <Innkeeper>", {162938,})
	t[37168] = { text = "Vendor", prSel = "Opening Vendor, Shift+Click NPC to bind Hearth", prio = -5 }
	t[37167] = { text = "Hearth", xpop = { which = "GOSSIP_CONFIRM", containsAll = { "do you want to make", "your new home" }, within = 3, }, prio = -10, noAuto = true }

	t = NPC("Obalis", {66824,})
	t.__meta.PetBattle = true                                                                              -- First NPCID, hides Zygor + shows Rematch mini on target
	t[41919] = { text = "Think you can take me in a pet battle? Let's fight!", mount = true, xpop = { which = "GOSSIP_CONFIRM", containsAny = { "Come at me" }, within = 3, }, close = true,}

