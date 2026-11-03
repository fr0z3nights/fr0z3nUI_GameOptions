---@diagnostic disable: undefined-global

local _, ns = ...

ns.db = ns.db or {}
ns.db.rules = ns.db.rules or {}

-- XP01KD database pack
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


SetZone("Ashenvale, Kalimdor")


	t = NPC("Duras <Innkeeper>", {43606,})
	t[48135] = { text = "Let me browse your goods.", prio = -5 }
	t[48134] = { text = "HOLD SHIFT TO BIND HEARTHSTONE MANUALLY", xpop = { which = "GOSSIP_CONFIRM", containsAll = { "do you want to make", "your new home" }, within = 3, }, prio = -10, noAuto = true }

	t = NPC("Analynn", {66136,})
	t.__meta.PetBattle = true                                                                              -- First NPCID, hides Zygor + shows Rematch mini on target
	t[40737] = { text = "Think you can take me in a pet battle? Let's fight!", mount = true, xpop = { which = "GOSSIP_CONFIRM", containsAny = { "Let's do it" }, within = 3, }, close = true,}


SetZone("Darkshore, Kalimdor")


	t = NPC("Zidormi", {141489,})
	t[49022] = { text = "Can you show me what Darkshore was like before the battle?" }
	t[49024] = { text = "Can you return me to the present time?" }


SetZone("Desolace, Kalimdor")


	t = NPC("Dessina <Innkeeper>", {43872,})
	t[00000] = { text = "Let me browse your goods.", prio = -5 }
	t[35453] = { text = "HOLD SHIFT TO BIND HEARTHSTONE MANUALLY", xpop = { which = "GOSSIP_CONFIRM", containsAll = { "do you want to make", "your new home" }, within = 3, }, prio = -10, noAuto = true }

	t = NPC("Merda Stronghoof", {66372,})
	t.__meta.PetBattle = true                                                                              -- First NPCID, hides Zygor + shows Rematch mini on target
	t[41022] = { text = "Think you can take me in a pet battle? Let's fight!", mount = true, xpop = { which = "GOSSIP_CONFIRM", containsAny = { "Let's rumble" }, within = 3, }, close = true,}


SetZone("Durotar, Kalimdor")


	t = NPC("Archmage Khadgar", {193450,})
	t[ 55626] = { text = "<Ask Khadgar what happened.>", }

	t = NPC("Boss Magor", {184787,})
	t[ 53883] = { text = "We need artisans for an expedition to the Dragon Isles. Will you join us?", }

	t = NPC("Cataloger Coralie", {184795,})
	t[ 54035] = { text = "We need scholars for an expedition to the Dragon Isles. Will you join us?", }

	t = NPC("General Nazgrim", {55054,})
	t[41023] = { text = "I'm ready to go, General.", }

	t = NPC("Kodethi", {198442,})
	t[107450] = { text = "Scalecommander Cindrethresh would like you to meet her at the zeppelin tower.", }

	t = NPC("Pathfinder Tacha", {184796,})
	t[ 53882] = { text = "We need explorers for an expedition to the Dragon Isles. Will you join us?", }

	t = NPC("Zunta", {66126,})
	t.__meta.PetBattle = true                                                                              -- First NPCID, hides Zygor + shows Rematch mini on target
	t[41403] = { text = "Think you can take me in a pet battle? Let's fight!", mount = true, xpop = { which = "GOSSIP_CONFIRM", containsAny = { "Let's rumble" }, within = 3, }, close = true,}


SetZone("Dustwallow Marsh, Kalimdor")


	t = NPC("Axle <Innkeeper>", {23995,})
	t[ 35878] = { text = "Vendor", prSel = "Open Vendor, Shift+Click to Bind Hearth", prio = -5 }
	t[ 35877] = { text = "HOLD SHIFT TO BIND HEARTHSTONE MANUALLY", xpop = { which = "GOSSIP_CONFIRM", containsAll = { "do you want to make", "your new home" }, within = 3, }, prio = -10, noAuto = true }

	t = NPC("Grazzle the Great", {66436,})
	t.__meta.PetBattle = true                                                                              -- First NPCID, hides Zygor + shows Rematch mini on target
	t[41246] = { text = "Let's rumble!", mount = true, xpop = { which = "GOSSIP_CONFIRM", containsAny = { "Bring it on" }, within = 3, }, close = true,}


SetZone("Felwood, Kalimdor")


	t = NPC("Teenycaugh <Innkeeper>", {48599,})
	t[37168] = { text = "Let me browse your goods.", prio = -5 }
	t[37167] = { text = "HOLD SHIFT TO BIND HEARTHSTONE MANUALLY", xpop = { which = "GOSSIP_CONFIRM", containsAll = { "do you want to make", "your new home" }, within = 3, }, prio = -10, noAuto = true }

	t = NPC("Zoltan", {66442,})
	t.__meta.PetBattle = true                                                                              -- First NPCID, hides Zygor + shows Rematch mini on target
	t[41250] = { text = "Let's rumble!", mount = true, xpop = { which = "GOSSIP_CONFIRM", containsAny = { "Let's do it" }, within = 3, }, close = true,}


SetZone("Feralas, Kalimdor")


	t = MAP("Dungeon: Feralas", {240,})
	t[29281] = { prio = 10, text = "Thank you, Ironbark. We are ready for you to open the door."}

	t = NPC("Chonk <Innkeeper>", {44376,})
	t[35880] = { text = "Let me browse your goods.", prio = -5 }
	t[35879] = { text = "HOLD SHIFT TO BIND HEARTHSTONE MANUALLY", xpop = { which = "GOSSIP_CONFIRM", containsAll = { "do you want to make", "your new home" }, within = 3, }, prio = -10, noAuto = true }

	t = NPC("Irela Moonfeather", {41383,})
	t[38509] = { text = "Show me where I can fly." }

	t = NPC("Traitor Gluk", {66352,})
	t.__meta.PetBattle = true                                                                              -- First NPCID, hides Zygor + shows Rematch mini on target
	t[41017] = { text = "Think you can take me in a pet battle? Let's fight!", mount = true, xpop = { which = "GOSSIP_CONFIRM", containsAny = { "Come at me" }, within = 3, }, close = true,}


SetZone("Moonglade, Kalimdor")


	t = NPC("Elena Flutterfly", {66412,})
	t.__meta.PetBattle = true                                                                              -- First NPCID, hides Zygor + shows Rematch mini on target
	t[41258] = { text = "Let's rumble!", mount = true, xpop = { which = "GOSSIP_CONFIRM", containsAny = { "Let's rumble" }, within = 3, }, close = true,}


SetZone("Northern Barrens, Kalimdor")


	t = NPC("Boorand Plainswind <Innkeeper>", {239630,})
	t[ 28266] = { text = "Vendor", prSel = "Open Vendor, Shift+Click to Bind Hearth", prio = -5 }
	t[ 28265] = { text = "HOLD SHIFT TO BIND HEARTHSTONE MANUALLY", xpop = { which = "GOSSIP_CONFIRM", containsAll = { "do you want to make", "your new home" }, within = 3, }, prio = -10, noAuto = true }

	t = NPC("Crysa", {115286,})
	t.__meta.PetBattle = true                                                                              -- First NPCID, hides Zygor + shows Rematch mini on target
	t[47298] = { text = "Think you can take me in a pet battle? Let's fight!", xpop = { which = "GOSSIP_CONFIRM", containsAny = { "Let's rumble!" }, within = 3, }, }

	t = NPC("Dagra the Fierce", {66135,})
	t.__meta.PetBattle = true                                                                              -- First NPCID, hides Zygor + shows Rematch mini on target
	t[41182] = { text = "Think you can take me in a pet battle? Let's fight!", mount = true, xpop = { which = "GOSSIP_CONFIRM", containsAny = { "Let's rumble" }, within = 3, }, close = true,}


SetZone("Orgrimmar, Kalimdor")


	t = NPC("Doras", {3310,})
	t[30402] = { prio = 10, text = "I need a flight to Hellscream's Fist", qil = 31853, }
	t[30395] = { prio = 05, text = "I need a ride.", }

	t = NPC("Ebyssian", {190239,})
	t.__meta.stopIfQuestAvailable = {65435,65437,}														-- Waits for Quest Accepted (First NPCID Only)
	t.__meta.stopIfQuestTurnIn = {65435,65437,}																-- First NPCID, Stops Gossip when turn in available
	t[55582] = { text = "<Listen to Ebonhorn>", }

	t = NPC("Nathanos Blightcaller", {135205,})
	t[ 49081] = { text = "I have heard this story before. <Skip>", xpop = { which = "GOSSIP_CONFIRM", containsAny = { "Are you sure?" }, within = 3, },  }					-- Shadowlands: A Chilling Summons (61874) Nathanos Blightcaller (135205)

	t = NPC("Nazgrim", {171791,})
	t[ 52728] = { text = "I have heard this tale before. <Skip>", xpop = { which = "GOSSIP_CONFIRM", containsAny = { "Are you sure?" }, within = 3, },  }					-- Shadowlands: A Chilling Summons (61874) Nazgrim (171791)

	t = NPC("Suspicious Citizen", {246157,248174,})
	t[134631] = { text = "Are you talking about the Twilight's Blade?" }
	t[134634] = { text = "Are you talking about the Twilight's Blade?" }

	t = NPC("Thrallmar Mage", {150131,})
	t[50005] = { text = "I must report to the Dark Portal" }

	t = NPC("Trading Post", {185473, 185472})
	t[107825] = { text = "I'd like to see what you have to offer this month." }		-- Zen'kala (185473)
	t[107826] = { text = "I'd like to see what you have to offer this month." }		-- Shiri (185472)

	t = NPC("Vanguard Battlemage", {149626,})
	t[ 51034] = { text = "I must help Khadgar. Send me to the Blasted Lands!",  }					-- Warlords of Draenor: The Dark Portal (34398) Vanguard Battlemage (149626)


SetZone("Razorwind Shores, Kalimdor")


	t = NPC("Rotha", {254687,})
	t[137153] = { text = "Let's do this!" }
	t[137154] = { text = "I'll be back." }
	local VIEW_GOSSIP_STATE = GetCharacterCacheKey("254687:137155:139906") -- only use Companion/Goods state for this.
	t[137155] = { text = "I'd like to upgrade my house.", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2" }
	t[137156] = { text = "I'd like to upgrade my house.", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2" }
	t[139906] = { text = "<View goods and repair gear.>", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt2" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt1" }

	t = NPC("Spirit Healer", {6491,})
	t[29005] = { text = "Return me to life.", xpop = { which = "GOSSIP_CONFIRM", containsAny = { "If you find your corpse", "If you return to your corpse", "return to your corpse", "lose experience", "resurrection sickness" }, within = 3, } }


SetZone("Silithus, Kalimdor")


	t = NPC("Magni Bronzebeard", {136907,})
	t[48175] = { text = "What does Azeroth want of me, Magni?" }        -- The Heart of Azeroth (51211) Magni Bronzebeard (136907)

	t = NPC("MOTHER", {152194,})
	t[51120] = { text = "What have you discovered?", qil = 55533 }                      -- MOTHER Knows Best (55533) MOTHER (152194)
	t[51119] = { text = "I am ready to travel to Highmountain", qil = 55374 }           -- A Disturbance Beneath the Earth (55374) MOTHER (152194)
	t[51123] = { text = "Begin the activation sequence.", qil = 55618 }                 -- The Heart Forge (55618) MOTHER (152194)

	t = NPC("Spiritwalker Ebonhorn", {151964,})
	t[49616] = { text = "Let's go meet Magni." }                                     -- A Friendly Face (55497) Spiritwalker Ebonhorn (151964)

	t = NPC("Zidormi", {128607,})
	t[47635] = { text = "Can you return me to the present time?" }
	t[47634] = { text = "Can you show me what Silithus was like before the Wound in the World?" }


SetZone("Southern Barrens, Kalimdor")


	t = NPC("Lhakadd <Innkeeper>", {44276,})
	t[28148] = { text = "Vendor", prSel = "Opening Vendor, Shift+Click NPC to bind Hearth", prio = -5 }
	t[28147] = { text = "Hearth", xpop = { which = "GOSSIP_CONFIRM", containsAll = { "do you want to make", "your new home" }, within = 3, }, prio = -10, noAuto = true }

	t = NPC("Kela Grimtotem", {66422,})
	t.__meta.PetBattle = true                                                                              -- First NPCID, hides Zygor + shows Rematch mini on target
	t[41260] = { text = "Let's Rumble!", mount = true, xpop = { which = "GOSSIP_CONFIRM", containsAny = { "Let's do it" }, within = 3, }, close = true,}


SetZone("Stonetalon Mountains, Kalimdor")


	t = NPC("Felonius Stark <Innkeeper>", {41892,})
	t[38925] = { text = "Vendor", prSel = "Opening Vendor, Shift+Click NPC to bind Hearth", prio = -5 }
	t[38924] = { text = "Hearth", xpop = { which = "GOSSIP_CONFIRM", containsAll = { "do you want to make", "your new home" }, within = 3, }, prio = -10, noAuto = true }

	t = NPC("Zonya the Sadist", {66137,})
	t.__meta.PetBattle = true                                                                              -- First NPCID, hides Zygor + shows Rematch mini on target
	t[40812] = { text = "Think you can take me in a pet battle? Let's fight!", mount = true, xpop = { which = "GOSSIP_CONFIRM", containsAny = { "Bring it on" }, within = 3, }, close = true,}


SetZone("Tanaris, Kalimdor")


	t = MAP("DGN: Dire Maul", 219)
	t[31883] = {"Will you blow up that door now?"}

	t = MAP("DGN: End Time", { 401, })
	t[40865] = { prio = 10, text = "Bronze Dragonshrine" }
	t[40863] = { prio = 04, text = "Azure Dragonshrine" }
	t[40862] = { prio = 06, text = "Emerald Dragonshrine" }
	t[40860] = { prio = 08, text = "Obsidian Dragonshrine" }
	t[40857] = { prio = 02, text = "Ruby Dragonshrine" }
	t[40856] = { prio = 00, text = "Entryway of Time" }



SetZone("Thousand Needles, Kalimdor")


	t = NPC("Daisy <Innkeeper>", {40832,})
	t[38546] = { text = "Vendor", prSel = "Opening Vendor, Shift+Click NPC to bind Hearth", }
	t[38547] = { text = "Hearth", xpop = { which = "GOSSIP_CONFIRM", containsAll = { "do you want to make", "your new home" }, within = 3, }, prio = -10, noAuto = true }

	t = NPC("Kela Grimtotem", {66452,})
	t.__meta.PetBattle = true                                                                              -- First NPCID, hides Zygor + shows Rematch mini on target
	t[41248] = { text = "Let's Rumble!", mount = true, xpop = { which = "GOSSIP_CONFIRM", containsAny = { "Let's rumble" }, within = 3, }, close = true,}


SetZone("Uldum, Kalimdor")


	t = NPC("Zidormi", 162419)
	t[51282] = { text = "Can you show me what Uldum was like during the time of the Cataclysm?" }


SetZone("Winterspring, Kalimdor")


	t = NPC("Vizzie <Innkeeper>", {11118,})
	t[39133] = { text = "Vendor", prSel = "Opening Vendor, Shift+Click NPC to bind Hearth", prio = -5 }
	t[39132] = { text = "Hearth", xpop = { which = "GOSSIP_CONFIRM", containsAll = { "do you want to make", "your new home" }, within = 3, }, prio = -10, noAuto = true }

	t = NPC("Zoltan", {66466,})
	t.__meta.PetBattle = true                                                                              -- First NPCID, hides Zygor + shows Rematch mini on target
	t[41411] = { text = "Let's rumble!", mount = true, xpop = { which = "GOSSIP_CONFIRM", containsAny = { "Let's do it" }, within = 3, }, close = true,}





