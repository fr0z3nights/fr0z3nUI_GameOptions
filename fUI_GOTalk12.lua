local _, ns = ...

ns.db = ns.db or {}
ns.db.rules = ns.db.rules or {}

--   pcn = "Name-Realm"   -- only if you are this character
--   pcn = {"Name-Realm", "Alt-Realm"} -- only if you are ANY of these characters
local H = ns.TalkDB
local t
local SetZone, NPC, MAP = H.SetZone, H.NPC, H.MAP
local TalkCacheSeen, GetCharacterCacheKey = H.TalkCacheSeen, H.GetCharacterCacheKey
local GetViewGossipState = H.GetViewGossipState
local PlayerHasQuestInLog, PlayerIsCharacter = H.PlayerHasQuestInLog, H.PlayerIsCharacter



SetZone("Midnight Intro")



	t = NPC("Image of Lady Liadrin", 241677)
	t.__meta.stopIfQuestAvailable = { 91281, 88719, }                                                         -- First NPCID, Stops Gossip until quest is accepted
	t.__meta.stopIfQuestTurnIn = { 91281, }                                                            -- First NPCID, Stops Gossip until quest is accepted
	t[138201] = { prio = 10, text = "I have heard this tale before. <Skip>", xpop = { which = "GOSSIP_CONFIRM", containsAny = { "Are you sure" }, within = 3, }  }
	t[133523] = { prio = 05, text = "Please summon me to the Isle of Quel'Danas." }



SetZone("Coiled Isle, Quel'Thalas")



	t = MAP("DNGN: Altar of Fangs", { 2590, })
   	local INTRO_SEEN = "GOTalk:136564:136565"
	t[139918] = { prio = 10, text = "<Recover the Fang of Ula'tek.>", qil = 93417, when = function() return not TalkCacheSeen(INTRO_SEEN) end, cacheKey = INTRO_SEEN }
	t[139919] = { prio = 05, text = "I'm ready to leave", when = function() return TalkCacheSeen(INTRO_SEEN) end }
	t[139919] = { prio = 01, text = "I'm ready to leave", }												-- Dungeon Exit Altar of Fangs (2590)

	t = MAP("DELV: Gnarldor Isle", {2635,})
	t[139462] = { text = "Delve Story", prSel = "Olds end Ends." }										-- Story: Olds and Ends
	t[139585] = { text = "Delve Story", prSel = "Minchi's Osseous Adventure." }							-- Story: Minchi's Osseous Adventure
	t[139635] = { text = "Delve Story", prSel = "Speaking Their Language: Dundun active? Get him first." }		-- Story: Speaking Their Language
	t[135012] = { text = "Open Vendor" } 																-- Zah'Ran
	t[140123] = { text = "Abundantly Bountiful!", prSel = "Dundun Grants Abundance", }					-- Dundun's Abundance 
	local VIEW_GOSSIP_STATE = GetCharacterCacheKey("DundunsAbundancex")									-- Dundun's Abundance Cooldown
	t[140513] = { text = "Grant me some Decor", 	prSel = "Dundun Grants Decor",		when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2", replvl = {2744, "=",80,} }
	t[140495] = { text = "Grant me some Valeera", 	prSel = "Dundun Grants Val Rep",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2", replvl = {2744,"<=",79,} }
	t[140126] = { text = "Grant me some Undercoin",	prSel = "Dundun Grants Undercoin",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt2" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt3" }
	t[140496] = { text = "Grant me some Voidlight",	prSel = "Dundun Grants Voidlight",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt3" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt1" }
	local VIEW_GOSSIP_STATE = GetCharacterCacheKey("Delve:2635")											-- Gear Repair/Companion Supplies
	t[140227] = { prio = 08, text = "<View companion supplies.>", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2" }
	t[122661] = { prio = 08, text = "<View goods and repair gear.>", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt2" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt1" }
	t[141839] = { text = "<Recite from the Corrosive Codex.>" } 										-- Corrosive Codex								-- Zah'Ran

	t = MAP("DELV: The Ring of Glory", {2633,})
	t[136446] = { text = "Delve Story", prSel = "1: " }													-- Story: 
	t[135012] = { text = "Open Vendor" } 																-- Zah'Ran
	t[140123] = { text = "Abundantly Bountiful!", prSel = "Dundun Grants Abundance", }					-- Dundun's Abundance 
	local VIEW_GOSSIP_STATE = GetCharacterCacheKey("DundunsAbundancex")									-- Dundun's Abundance Cooldown
	t[140513] = { text = "Grant me some Decor", 	prSel = "Dundun Grants Decor",		when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2", replvl = {2744, "=",80,} }
	t[140495] = { text = "Grant me some Valeera", 	prSel = "Dundun Grants Val Rep",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2", replvl = {2744,"<=",79,} }
	t[140126] = { text = "Grant me some Undercoin",	prSel = "Dundun Grants Undercoin",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt2" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt3" }
	t[140496] = { text = "Grant me some Voidlight",	prSel = "Dundun Grants Voidlight",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt3" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt1" }
	local VIEW_GOSSIP_STATE = GetCharacterCacheKey("Delve:2633")											-- Gear Repair/Companion Supplies
	t[140227] = { prio = 08, text = "<View companion supplies.>", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2" }
	t[122661] = { prio = 08, text = "<View goods and repair gear.>", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt2" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt1" }
	t[141839] = { text = "<Recite from the Corrosive Codex.>" } 										-- Corrosive Codex								-- Zah'Ran

	t = NPC("Abaano", { 254446, })
	t[136933] = { text = "Zawadi sent me. It's safe to go now." }

	t = NPC("Altar of Corrosion", { 269485, })
	local VIEW_GOSSIP_STATE = GetCharacterCacheKey("AltarCorrosion")											-- Gear Repair/Companion Supplies
	t[141206] = { prio = 10, text = "<Commune with the altar.>", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2",  }
	t[141779] = { prio = 10, text = "<Recite from the Corrosive Codex>", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt2" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt1",   }
	t[141208] = { prio = 05, text = "<Commune with the altar.>", }

	t = NPC("Angry Raider", { 265482, })
	t[140655] = { text = "Soaking the ground with troll blood?" }										-- Strong Voice (96545) Angry Raider (265482)

	t = NPC("Apothecary Dezi", { 253837, })
	t[139837] = { text = "<Tell the apothecary what you know about Medic La'una's condition.>" }

	t = NPC("Ata'leki", { 256688, })
	t[138049] = { prio = 10, text = "<Explain why Ja'bonu sent you.>" }									-- Communing with Ghosts (93851) Ata'leki (256688)
	t[138024] = { prio = 01, text = "Let me browse your goods." }										-- Vendor Ata'leki (256688)

	t = NPC("Captain Tokka", { 261870, 253515, })
	t[139505] = { text = "What did you see?" }															-- The Children of Ula'tek (95804) Captain Tokka (261870)
	t[138256] = { text = "<Ask what the tortollans know about the island.>" }							-- Words to Hear (93454) Captain Tokka (261870)
	t[137235] = { text = "<Listen to the Captain.>" }													-- Delay the Venom (92931) Captain Tokka (261870)

	t = NPC("Er'inye", { 262880, })
	t.__meta.stopIfQuestAvailable = { 98428, 97616 }													-- Waits for Quest Accepted (First NPCID Only)
	t.__meta.stopIfQuestTurnIn = { 97640, 98428, 97616, }												-- Waits for Quest Hand-Ins (First NPCID Only)
	t[141688] = { prio = 10, text = "<Corrode Spirit [ 1000]>", currency = { 3448, 1000 } }				-- The Altar of Corrosion (98428) Altar of Corrosion (269485)
	t[139674] = { prio = 10, text = "<Corrode Spirit [ 1500]>", currency = { 3448, 1500 } }				-- The Altar of Corrosion (98428) Altar of Corrosion (269485)
	t[139673] = { prio = 10, text = "<Corrode Spirit [ 1500]>", currency = { 3448, 1500 } }				-- The Altar of Corrosion (98428) Altar of Corrosion (269485)
	t[139672] = { prio = 10, text = "<Corrode Spirit [ 2000]>", currency = { 3448, 2000 } }				-- The Altar of Corrosion (98428) Altar of Corrosion (269485)
	t[139699] = { prio = 10, text = "<Corrode Spirit [ 2500]>", currency = { 3448, 2500 } }				-- The Altar of Corrosion (98428) Altar of Corrosion (269485)
	t[139697] = { prio = 10, text = "<Corrode Spirit [ 3000]>", currency = { 3448, 3000 } }				-- The Altar of Corrosion (98428) Altar of Corrosion (269485)
	t[139695] = { prio = 10, text = "<Corrode Spirit [ 4000]>", currency = { 3448, 4000 } }				-- The Altar of Corrosion (98428) Altar of Corrosion (269485)
	t[139693] = { prio = 10, text = "<Corrode Spirit [ 5000]>", currency = { 3448, 5000 } }				-- The Altar of Corrosion (98428) Altar of Corrosion (269485)
	t[139691] = { prio = 10, text = "<Corrode Spirit [ 6000]>", currency = { 3448, 6000 } }				-- The Altar of Corrosion (98428) Altar of Corrosion (269485)
	t[139689] = { prio = 10, text = "<Corrode Spirit [ 7000]>", currency = { 3448, 7000 } }				-- The Altar of Corrosion (98428) Altar of Corrosion (269485)
	t[139687] = { prio = 10, text = "<Corrode Spirit [ 8000]>", currency = { 3448, 8000 } }				-- The Altar of Corrosion (98428) Altar of Corrosion (269485)
	t[139685] = { prio = 10, text = "<Corrode Spirit [10000]>", currency = { 3448,10000 } }				-- The Altar of Corrosion (98428) Altar of Corrosion (269485)
	t[139683] = { prio = 10, text = "<Corrode Spirit [12500]>", currency = { 3448,12500 } }				-- The Altar of Corrosion (98428) Altar of Corrosion (269485)
	t[140085] = { prio = 01, text = "Let me browse your goods." }										-- Vendor Er'inye (262880)

	t = NPC("Eshaye", { 256677, 258793, })
	t[137427] = { text = "Ja'bonu asked me to give these to you." }										-- Ectoplasmic Emporium (93849) Eshaye (256677)
	t[138057] = { text = "Let's do this!" }																-- Untethering the Two (93906) Eshaye (258793)

	t = NPC("Firetender Zab'ni", { 270399, })
	t[141395] = { text = "What do you have for sale?" }													-- Decor Specialist Firetender Zab'ni (270399)

	t = NPC("First Mate Nama", { 256074, })
	t[137305] = { text = "Are you okay? You should get back to camp." }									-- Haunted Shore (92933) First Mate Nama (256074)

	t = NPC("Halduron Brightwing", { 263103, })
	t[143024] = { text = "<Share Halduron's findings with the group.>" }								-- In the Mouth of Madness (95210) Halduron Brightwing (263103)

	t = NPC("Hungry Villager", { 269367, })
	t[140621] = { text = "Gladly, I will go." }															-- Last Resort (96539) Hungry Villager (269367)
	t[140651] = { text = "Why would we starve when there are roots in de ground?" }						-- Root of Survival (96543) Hungry Villager (269367)

	t = NPC("Jan'sari the Watchful", { 268228, })
	t.__meta.stopIfQuestAvailable = { 97141,97382,97383,97384,97670,97672,97673, }						-- Waits for Quest Accepted (First NPCID Only)
	t.__meta.stopIfQuestTurnIn = { 97141,97382,97383,97384,97670,97672,97673, }							-- Waits for Quest Hand-Ins (First NPCID Only)
	t[141342] = { text = "Can I see the Renown items you have for sale?" }								-- Renown Quartermaster Jan'sari the Watchful (268228)

	t = NPC("Jaz'di Wiseman", { 255843, })
	t[137615] = { text = "You are too weak to make use of." }											-- Fuel the Calling (92934) Jaz'di Wiseman (255843)

	t = NPC("Je'lana", { 256929, })
	t[138191] = { text = "<Explain why Ja'bonu sent you.>" }											-- Communing with Ghosts (93851) Je'lana (256929)

	t = NPC("Jelvik", { 260710, })
	t[138826] = { text = "What would you like me to tell her?" }
	t[138829] = { text = "Why do you think?" }
	t[138831] = { text = "Ofi requests you no longer bother her." }

	t = NPC("Kehiah", { 265476, 265668, })
	t[140619] = { text = "I'm ready to hear your story." }												-- Living Legend (96523) Kehiah (265476)
	t[141523] = { text = "Thank you for the story, Kehiah." }											-- Strong Heart (96546) Kehiah (265476)

	t = NPC("Kir'bo", { 256939, })
	t[138034] = { text = "<Explain why Ja'bonu sent you.>" }											-- Communing with Ghosts (93851) Kir'bo (256939)

	t = NPC("Lady Liadrin", { 258860, 259375, 276376, 275672, })
	t[138257] = { text = "<Ask for Liadrin's perspective.>" }											-- Words to Hear (93454) Lady Liadrin (258860)
	t[141601] = { text = "<Tell Liadrin you'd like to enter" }											-- The Vaults of Atal'Utek: Altar if Fabgs (93417) Lady Liadrin (259375)
	t[139370] = { text = "<Proceed.>" }																	-- In the Belly of the Beast (96707) Lady Liadrin (276376)
	t[142969] = { text = "<Enter Story Mode RAID.>" }													-- The Unbinding of Kith'ix (95211) Lady Liadrin (275672)

	t = NPC("Lost Spirit", { 261867, })
	t[139164] = { text = "<Hand the loa trinket to the spirit.>" }										-- Treasures of the Coiled Isle () Lost Spirit (261867)

	t = NPC("Mab'jul", { 256686, })
	t[138038] = { prio = 10, text = "<Explain why Ja'bonu sent you.>" }									-- Communing with Ghosts (93851) Mab'jul (256686)
	t[138019] = { prio = 01, text = "Let me browse your goods." }										-- Vendor Mab'jul (256686)

	t = NPC("Medic La'una", { 263621, })
	t[139834] = { text = "<Examine Medic La'una.>", close = true, }
	t[140267] = { text = "<Examine Medic La'una again.>", close = true, }

	t = NPC("Orweyna", { 253514, 256436, })
	t[138330] = { text = "<Ask Orweyna to share what happened in the Den of Echoes.>" }					-- Words to Hear (93454) Orweyna (253514)
	t[138956] = { text = "Go on." }																		-- The Glint of History (92925) Orweyna (253514)
	t[136552] = { text = "<Witness the Worldsoul Terror.>" }											-- Awe of She (93064) Orweyna (253514)
	t[137388] = { text = "Orweyna? What are you talking about?" }										-- Awakened Evil (92937) Orweyna (253514)

	t = NPC("Raz'taka", { 259374, })
	t[138362] = { text = "<Take the cure.>" }															-- Delay the Venom (92931) Raz'taka (259374)

	t = NPC("Scout Oma'ema", { 263618, })
	t[140217] = { text = "<Let Oma'ema know what your examination revealed.>", close = true, }
	t[140269] = { text = "<Let Oma'ema know that it did not work and that you'll continue looking for a cure.>", close = true, }

	t = NPC("Skull of Er'inye", { 272751, })
	t[141823] = { text = "Let me browse your goods." }													-- Vendor Skull of Er'inye (272751)

	t = NPC("Sly Fox", { 265483, 265667, })
	t[140622] = { text = "My village is in danger of starving..." }										-- Strong Mind (96541) Sly Fox (265483)
	t[140649] = { text = "I... I wish to return to de beginning of de day." }							-- Strong Mind (96541) Sly Fox (265483)
	t[140650] = { text = "Dat's where I want to go. My thanks." }										-- Strong Mind (96541) Sly Fox (265483)
	t[140657] = { text = "I never needed it. Keep it for yourself." }									-- Strong Heart (96546) Sly Fox (265667)
	t[140656] = { text = "Why didn't you say so? Let me think of a third boon." }						-- Strong Heart (96546) Sly Fox (265667)

	t = NPC("Sprinter Jahka", { 265014, })
	t[139845] = { text = "<Begin the obstacle course.>" }

	t = NPC("Tak'lejo", { 257803, })
	t[138258] = { text = "<Invite the Shadowpine elder to be heard.>" }									-- Words to Hear (93454) Tak'lejo (257803)
	t[138366] = { text = "What do you advise?" }														-- Delay the Venom (92931) Tak'lejo (257803)

	t = NPC("Teho", { 265485, })
	t[140652] = { text = "Hurry now, little one--to safety!" }											-- Bravely Burning (96544) Teho (265485)

	t = NPC("Ven'ek", { 265147, })
	t[139853] = { prio = -6, text = "Vendor", prSel = "Opening Vendor, Shift+Click NPC to bind Hearth", }
	t[139852] = { prio = -9, text = "HOLD SHIFT TO BIND HEARTHSTONE MANUALLY", xpop = { which = "GOSSIP_CONFIRM", containsAll = { "do you want to make", "your new home" }, within = 3, }, noAuto = true }

	t = NPC("Warleader Abdumati", { 262798, })
	t[141865] = { text = "What's the situation?" }														-- The Vaults of Atal'Utek: Altar if Fabgs (93417) Warleader Abdumati (262798)

	t = NPC("Wa'kani", { 254447,255978, })
	t[136934] = { text = "Zawadi sent me. It's safe to go now." }
	t[137271] = { text = "Let's return to Zawadi." }

	t = NPC("Ya'lami", { 258904, })
	t[138134] = { text = "Let me browse your goods." }													-- Vendor Ya'lami (258904)

	t = NPC("Zul'jarra", { 253528, 255716, 253528, 258859, })
	t[137413] = { text = "<Confront Zul'jan.>" }
	t[139126] = { text = "Are you okay?" }
	t[138170] = { text = "<Signal the others to follow Zul'jarra.>" }	-- 138169						-- Words to Hear (93454) Zul'jarra (253528)
	t[138259] = { text = "<We don't know enough about Ula'tek.>" }										-- Words to Hear (93454) Zul'jarra (258859)

	SetZone("Voidspire, Eastern Kingdoms")

	t = NPC("Arator", { 244297, })
	t.__meta.stopIfQuestAvailable = { 90724, }															-- First NPCID, Stops Gossip until quest is accepted
	t.__meta.stopIfQuestTurnIn = { 88709, }																-- First NPCID, Stops Gossip until quest is accepted
	t[139331] = { text = "I am rady to return to Silvermoon" }											-- The Broken Sky (90724) Arator (244297)



SetZone("Eversong Woods, Eastern Kingdoms")



	t = MAP("DELV: The Labyrinth of Kindo'jan", { 2647, 2648, })
	t.__meta.stopIfQuestTurnIn = { 98951,98959,98960,98961,98962,98963, }								-- First NPCID, Stops Gossip until quest is accepted
	t.__meta.stopIfQuestAvailable = { 98951,98959,98960,98961,98962,98963, }							-- First NPCID, Stops Gossip until quest is accepted
	t[139659] = { text = "Labyrinth Story", }															-- Restless Dead
	t[141655] = { text = "Labyrinth Story", }															-- Reins of the Warlord
	t[141931] = { text = "Leave Labyrinth", prSel = "Are you sure you want to leave?" }					-- Leave, not confirmed in case of accidental click.
	t[135012] = { text = "Open Vendor" } 																-- Zah'Ran
	t[140123] = { text = "Abundantly Bountiful!",	prSel = "Dundun Grants Abundance", }				-- Dundun's Abundance 
	local VIEW_GOSSIP_STATE = GetCharacterCacheKey("DundunsAbundancex")									-- Dundun's Abundance Cooldown
	t[140513] = { text = "Grant me some Decor", 	prSel = "Dundun Grants Decor",		when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2", replvl = {2744, "=",80,} }
	t[140495] = { text = "Grant me some Valeera", 	prSel = "Dundun Grants Val Rep",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2", replvl = {2744,"<=",79,} }
	t[140126] = { text = "Grant me some Undercoin",	prSel = "Dundun Grants Undercoin",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt2" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt3" }
	t[140496] = { text = "Grant me some Voidlight",	prSel = "Dundun Grants Voidlight",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt3" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt1" }
	local VIEW_GOSSIP_STATE = GetCharacterCacheKey("Delve:2525")										-- Gear Repair/Companion Supplies
	t[140227] = { text = "<View companion supplies.>", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2" }
	t[122661] = { text = "<View goods and repair gear.>", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt2" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt1" }
	t[141839] = { text = "<Recite from the Corrosive Codex.>" } 										-- Corrosive Codex								-- Zah'Ran
	t[143652] = { text = "Wah'du Vendor" } 																-- Wah'du

	t = MAP("DELV: The Shadow Enclave", {2502,})
	t[137580] = { text = "Delve Story", prSel = "1: " }													-- Story: 
	t[137619] = { text = "Delve Story", prSel = "2: " }													-- Story: 
	t[135012] = { text = "Open Vendor" } 																-- Zah'Ran
	t[140123] = { text = "Abundantly Bountiful!", prSel = "Dundun Grants Abundance", }					-- Dundun's Abundance 
	local VIEW_GOSSIP_STATE = GetCharacterCacheKey("DundunsAbundancex")									-- Dundun's Abundance Cooldown
	t[140513] = { text = "Grant me some Decor", 	prSel = "Dundun Grants Decor",		when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2", replvl = {2744, "=",80,} }
	t[140495] = { text = "Grant me some Valeera", 	prSel = "Dundun Grants Val Rep",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2", replvl = {2744,"<=",79,} }
	t[140126] = { text = "Grant me some Undercoin",	prSel = "Dundun Grants Undercoin",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt2" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt3" }
	t[140496] = { text = "Grant me some Voidlight",	prSel = "Dundun Grants Voidlight",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt3" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt1" }
	local VIEW_GOSSIP_STATE = GetCharacterCacheKey("Delve:2502")										-- Gear Repair/Companion Supplies
	t[140227] = { prio = 10, text = "<View companion supplies.>", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2" }
	t[122661] = { prio = 10, text = "<View goods and repair gear.>", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt2" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt1" }
	t[141839] = { text = "<Recite from the Corrosive Codex.>" } 										-- Corrosive Codex								-- Zah'Ran

	t = NPC("Alesil Dawnblood", {252599, })
	t[136288] = { text = "I'll defend the runestone" }      -- And Then They Came (92398) Alesil Dawnblood (252599)

	t = NPC("Apprentice Erilla", {251540, })
	t[132652] = { text = " - <Instruct the defender to go to the Runestone Shan'dor...>" }      -- What's Left (86639)                Apprentice Erilla (251540)

	t = NPC("Arator", {236716,242433,236610,260163, })
	t[136284] = { text = "<Skip conversation> What now?" }    --                               Arator (236716)
	t[133785] = { text = "<Skip conversation> What now?" }    --                               Arator (242433)
	t[132886] = { text = "<Stay silent.>" }                   -- Following the Root (86643)    Arator (236610)
	t[139157] = { text = "<Relay Lor'themar's marching orders.>" }                   -- Double-Edged Swords (95190) Arator (260163)

	t = NPC("Arcanist Taemin", {249398, })
	t[135184] = { text = "What's on your mind?" }                               -- A Ranger's Spirit (91385)     Arcanist Taemin (249398)

	t = NPC("Archmage Aethas Sunreaver", {240285, })
	local INTRO_SEEN = "NPC:240285"
	t[133788] = { prio = 10, text = "We have come to negotiate in peace.", when = function() return not TalkCacheSeen(INTRO_SEEN) end, cacheKey = INTRO_SEEN }
	t[136655] = { prio = 10, text = "We don't have time for this <Skip>", when = function() return TalkCacheSeen(INTRO_SEEN) end }

	t = NPC("Areyn (Innkeeper)", {249879,})
	t[136148] = { text = "Magister Rommath is looking for a new wine.", prio = 10}						-- SA The Grand Magister's Drink (92145) Nara Fadebranch (249437)
	t[137857] = { text = "Make this inn your home.", xpop = { which = "GOSSIP_CONFIRM", containsAll = { "do you want to make", "your new home" }, within = 3, }, prio = -10, noAuto = true }

	t = NPC("Chel the Chip", { 257633, })
	t.__meta.stopIfQuestAvailable = { 91932, 89507, }													-- First NPCID, Stops Gossip until quest is accepted
	t.__meta.stopIfQuestTurnIn = { 91932, 89507, 94361, }																-- First NPCID, Stops Gossip until quest is accepted
	t[134905] = { text = "Let me browse your goods." }													-- Vendor Chel the Chip (241928)

	t = NPC("Crusader Whitney", {242818, })
	t[134237] = { text = "<Close the paladin's eyes.>" }

	t = NPC("Grand Magister Rommath", {240532, })
	t[132750] = { text = "Begin the ritual." }

	t = NPC("Guard Captain Leonic", {239457, })
	t[132706] = { text = " - Have you seen anything suspicious lately?" }								-- Rational Explanation (86624)       Guard Captain Leonic (239457) KILLED

	t = NPC("Halduron Brightwing", {262944,261088,})
	t[139393] = { text = "Understood. We'll see how Liadrin is faring nearby.", }						-- The Aqir Swarm (95533) Halduron Brightwing (262944)
	t[139159] = { text = "<Relay Lor'themar's marching orders.>", }										-- Double-Edged Swords (95190) Halduron Brightwing (261088)

	t = NPC("Heron Skygaze", {249861,})
	t[136150] = { text = "Magister Rommath is looking for a new wine.", prio = 10 }                     -- SA The Grand Magister's Drink (92145) Heron Skygaze (249861)
	t[137772] = { text = "Open Vendor.", prio = 01 }                           							-- Vendor

	t = NPC("High Exarch Turalyon", {241654, })
	t[132931] = { text = "I'm Ready." }

	t = NPC("Innkeeper Kalarin", 236149)
	t[132744] = { text = "Have you seen anything strange recently?", prio = 10 }                          -- Rational Explanation (86624)
	t[137854] = { text = "Vendor", prSel = "Opening Vendor, Shift+Click NPC to bind Hearth", prio = -5 }
	t[137856] = { text = "HOLD SHIFT TO BIND HEARTHSTONE MANUALLY", xpop = { which = "GOSSIP_CONFIRM", containsAll = { "do you want to make", "your new home" }, within = 3, }, prio = -10, noAuto = true }

	t = NPC("Instructor Thalendir", {245285, })
	t[134484] = { text = "<Give Recommendation.>" }                                                       -- How to Train Your Protege (91301) Instructor Thalendir (245285)

	t = NPC("Jesthenis Sunstriker", {247085, })
	t[134482] = { text = "I am ready to fight." }                                                         -- A Test of Blood (91291) Jesthenis Sunstriker (247085)

	t = NPC("Kyltus Bloodburn", {246557, })
	t[134090] = { text = "<Pick the one that showed the most courage.>" }                                 -- How to Train Your Protege (91301) Kyltus Bloodburn (246557)

	t = NPC("Kyrenna", {251409,})
	t[136155] = { text = "Magister Rommath is looking for a new wine.", prio = 10 }                     -- SA The Grand Magister's Drink (92145) Kyrenna (251409)
	t[137755] = { text = "Open Vendor.", prio = 01 }                           							-- Vendor

	t = NPC("Lady Liadrin", {262969,})
	t[139397] = { text = "The swarm Halduron was fighting escaped. He is tracking them now." }			-- The Aqir Swarm (95533) Lady Liadrin (262969)

	t = NPC("Lady Marilin", {252649,})
	t[136158] = { text = "Magister Rommath is looking for a new wine." }                           		-- SA The Grand Magister's Drink (92145) Lady Marilin (252649)

	t = NPC("Landraelanis", {251406,})
	t[136153] = { text = "Magister Rommath is looking for a new wine.", prio = 10 }                     -- SA The Grand Magister's Drink (92145) Landraelanis (251406)
	t[137773] = { text = "Open Vendor.", prio = 01 }                           							-- Vendor

	t = NPC("Limien Bountcask", {249426, })
	t[136161] = { text = "Magister Rommath is looking for a new wine." }                           		-- SA The Grand Magister's Drink (92145) Limien Bountcask (249426)

	t = NPC("Lor'themar Theron", {260160, })
	t[138981] = { text = "<Signal the advance.>", prio = 01, }											-- The Amani Impasse (95193) Lor'themar Theron (260160)

	t = NPC("Lord Antenorian", {245004, })
	t[134001] = { text = " - Lie to Lord Antenorian about how much you know." }                           -- The First to Know (90907) Lord Antenorian (245004)      DELVE BOSS

	t = NPC("Luna", {242688, })
	t[133262] = { text = "<Pet Luma.>" }                                                                  -- Thief at Bark (90544) Luna (242688)
	t[137322] = { text = "<Pet Luma.>" }                                                                  -- Thief at Bark (90544) Luna (242688)

	t = NPC("Mage Follower", {237890, 238112, 238113 })
	t[132313] = { text = "<Explain situation and ask to spar.>" }                                         -- Training Arc (86998) Mage Follower (237890)

	t = NPC("Magister Duskwither", {249862,})
	t[136151] = { text = "Magister Rommath is looking for a new wine." }                           		-- SA The Grand Magister's Drink (92145) Magister Duskwither (249862)

	t = NPC("Magistrix Silanna", {251539, })
	t[132680] = { text = " - I'll cover your escape." }                                                   -- What's Left (86639) Magistrix Silanna (251539)

	t = NPC("Magistrix Umbric", {264067, })
	t[139725] = { text = "Seems easy enough." }                                                           -- The Shadowed Spire (96228) Magistrix Umbric (264067)

	t = NPC("Matildeux Osril", {266905, })
	t[142947] = { text = "Show me your offerings." }              						                  -- Matildeux Osril (266905)

	t = NPC("Matron Narsilla", {242568, })
	t[133913] = { text = "What problems ail the people of Tranquillien?" }                                -- Rational Explanation (86624) Matron Narsilla (242568)      KILLED

	t = NPC("Melandria", {247800, })
	t[38266] = { text = "Train Me.", prio = 0 }  -- Fishing Trainer  Melandria (247800)
	t[38267] = { text = "Show Me Your Goods", prio = 5, print = "MidnightFishing" }                       -- Fishing Trainer  Melandria (247800)

	t = NPC("Nara Fadebranch", {249437,})
	t[136159] = { text = "Magister Rommath is looking for a new wine." }                           		-- SA The Grand Magister's Drink (92145) Nara Fadebranch (249437)

	t = NPC("Orweyna", { 236743,236903,236704,260161, })
	t[133725] = { text = "Let's follow the trail you found." }
	t[132833] = { text = "I'm ready when you are." }
	t[135559] = { text = "I'm ready, Lets go!" }															-- The Root Cause (86899) Orweyna (236704)
	t[139158] = { text = "<Relay Lor'themar's marching orders.>" }											-- Double-Edged Swords (95190) Orweyna (260161)

	t = NPC("Outrunner Alarion", {251542, })
	t[135781] = { text = " - <Instruct the defender to go to the Runestone Shan'dor...>" }                -- What's Left (86639)                Outrunner Alarion (251542)

	t = NPC("Quartermaster Lymel", {244840, })
	t[133888] = { text = "Have there been any issues around town lately?" }                               -- Rational Explanation (86624)       Quartermaster Lymel (244840)

	t = NPC("Quarelestra", {251408,})
	t[136154] = { prio = 10, text = "Magister Rommath is looking for a new wine." }                           		-- SA The Grand Magister's Drink (92145) Quarelestra (251408)
	local VIEW_GOSSIP_STATE = GetCharacterCacheKey("NPC:251408")
	t[137046] = { prio = 01, text = "Train Cooking", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2" }
	t[138857] = { prio = 01, text = "Open Vendor", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt2" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt1" }

	t = NPC("Ranger Belonis", {239406, })
	t[132894] = { text = "You've had scouts go missing?" }                                                -- Rational Explanation (86624)       Ranger Belonis (239406)

	t = NPC("Ranger Captain Lilatha", {264268, })
	t[139609] = { text = "Let's begin preparing our defense." }                                           

	t = NPC("Ranger Valsarin", {248307, })
	t[134809] = { text = "Saddle me up!" }                                                                -- Strider Stampede (91347)           Ranger Valsarin (248307)

	t = NPC("Razia", {252656,})
	t[136245] = { prio = 01, text = "Vehn's Shimmerveil Blanc." }
	t[136247] = { prio = 02, text = "Quarelestra's Sanguine Affair." }
	t[136249] = { prio = 03, text = "Duskwither's Dancing Merlot." }
	t[136250] = { prio = 04, text = "Limien's Arcane Infusion." }
	t[136251] = { prio = 05, text = "Landraelanis' Muskmelon Draught." }
	t[136254] = { prio = 06, text = "Areyn's Elrendar Red." }

	t = NPC("Salandria", {242893, })
	t[135497] = { text = "I am ready to begin." }                              							-- Interrogation (90552) Salandria (242893)

	t = NPC("Secretary Faloria", {239405, })
	t[132741] = { text = " - We need to speak to Lord Antenorian" }                                       -- The First to Know (90907)          Secretary Faloria (239405)    KILLED

	t = NPC("Sheri", {251405, })
	t[136683] = { text = "I would like to see your wares", prio = 10, }                                   -- Sheri (251405)

	t = NPC("Skymaster Sunwing", {238480, })
	t[34101] = { text = "I'd like to fly back to Silvermoon City", prio = 5, }                            -- Skymaster Sunwing (238480)

	t = NPC("Solwin Brightstitch", {252156, })
	t[135911] = { text = "I'm ready for anything!" }                                                      -- Clothes Make the Man (91389)       Solwin Brightstitch (252156)

	t = NPC("Stone Vat", {587307, })
	t[136681] = { text = "<Deposit 10 Bunches of Ripe Grapes into the vat." }                             -- () Stone Vat (587307)
	t[136684] = { text = "<Deposit Packet of Instant Yeast into the vat." }                               -- () Stone Vat (587307)

	t = NPC("Talandra Dawnsprite", {249337, })
	t[136372] = { text = " - Very well." }                                                                -- Flowers for Amalthea (92025)       Talandra Dawnsprite (249337)

	t = NPC("Trainee Solamine", {251543, })
	t[132684] = { text = " - <Instruct the defender to go to the Runestone Shan'dor...>" }                -- What's Left (86639)                Trainee Solamine (251543)

	t = NPC("Vael'thas Dawnsoar", {242913, })
	t[133306] = { text = "Show me where I can fly." }

	t = NPC("Valeera Sanguinar", {242099, })
	t[136049] = { text = "I'm Ready." }

	t = NPC("Valdekar Solaar", {245745, })
	t[134361] = { text = "<Hand over the fish.>" }                                                        -- A Fish! (91271) Valdekar Solaar (245745)   
	t[134506] = { text = "<Hand over the fish.>" }                                                        -- A Fish! (91271) Valdekar Solaar (245745)   
	t[134505] = { text = "<Hand over the fish.>" }                                                        -- A Fish! (91271) Valdekar Solaar (245745)   

	t = NPC("Vehn Sorrelstride", {249436, })
	t[136160] = { text = "Magister Rommath is looking for a new wine." }                           		-- SA The Grand Magister's Drink (92145) Vehn Sorrelstride (249436)

	t = NPC("Zalene Firstlight", {249882,})
	t[136149] = { text = "Magister Rommath is looking for a new wine.", prio = 10 }                     -- SA The Grand Magister's Drink (92145) Zalene Firstlight (249882)
	t[137756] = { text = "Open Vendor.", prio = 01 }                           							-- Vendor

	t = NPC("Zul'jan", 249211)
	t[135099] = { text = "Return to Zul'Aman", }                                                          -- The Line Must be Drawn Here (86710) Zul'jan (249211)

	t = NPC("Quest: House Call", {253050, 253054, 254710, })
	t[136353] = { text = "Something is watching you." }                                                   -- House Call (92024)    Stained Tool Rack (253050)
	t[136354] = { text = "Something is watching you." }                                                   -- House Call (92024)    Suspicious Urn (253054)
	t[136355] = { text = "Something is watching you." }                                                   -- House Call (92024)    Well-Loved Tome (254710)

	t = NPC("Quest: Suspicious Sundries", {249436, 249437, 249426, })
	t[136321] = { text = "I would like to see your wares", prio = 10, }                                   -- Suspicious Sundries (92023) Vehn Sorrelstride (249439)
	t[136322] = { text = "I would like to see your wares", prio = 10, }                                   -- Suspicious Sundries (92023) Nara Fadebranch (249437)
	t[136323] = { text = "I would like to see your wares", prio = 10, }                                   -- Suspicious Sundries (92023) Limien Bountcask (249426)

	t = NPC("Quest: Familiar Faces in Peril", { 248060, 248058, 248059, })
	t[134652] = { text = "Get to safety." }                                                               -- Familiar Faces in Peril (91495)     Apothecary Enith (248060)
	t[134653] = { text = "Get to safety." }                                                               -- Familiar Faces in Peril (91495)     Ranger Vedoran (248058)
	t[134654] = { text = "Get to safety." }                                                               -- Familiar Faces in Peril (91495)     Apprentice Varnis (248059)

	t = NPC("Quest: Gods Before Us", {542849, 542850, })
	t[133889] = { text = "<Place Bonecarapace Fangs into the vase.>", close = true }                      -- Gods Before Us (86644)             Ritual Vase (542849)
	t[133890] = { text = "<Place Bloodvein Clot into the vase.>", close = true }                          -- Gods Before Us (86644)             Ritual Vase (542850)

	t = NPC("Quest: Light Guide Us", {258559, 258560, 258561, 258562, 258563, 258564, 258565, 258566, })
	t[137985] = { text = "Stop! The Amani are not the real threat here" }                                 -- Light Guide Us (86648)             Eversong Farstrider (258559)
	t[137986] = { text = "Stop! The Amani are not the real threat here" }                                 -- Light Guide Us (86648)             Eversong Spellbreaker (258560)
	t[137987] = { text = "Stop! The Amani are not the real threat here" }                                 -- Light Guide Us (86648)             Eversong Arch Magister (258561)
	t[137988] = { text = "Stop! The Amani are not the real threat here" }                                 -- Light Guide Us (86648)             Blessed Lightbringer (258562)
	t[137989] = { text = "Stop! The Amani are not the real threat here" }                                 -- Light Guide Us (86648)             Veteran Blood Knight (258563)
	t[137990] = { text = "Stop! The Amani are not the real threat here" }                                 -- Light Guide Us (86648)             Blessed Lightbringer (258564)
	t[137991] = { text = "Stop! The Amani are not the real threat here" }                                 -- Light Guide Us (86648)             Eversong Magister (258565)
	t[137992] = { text = "Stop! The Amani are not the real threat here" }                                 -- Light Guide Us (86648)             Veteran Blood Knight (258566)



SetZone("Harandar, Eastern Kingdoms")



	t = MAP("DELV: The Grudge Pit", {2510,})
	t[134668] = { text = "Delve Story", prSel = "1: " }													-- Story: 
	t[138234] = { text = "Delve Story", prSel = "Pickup Shrooms around Delve to Cleanse Pillars" }		-- Story: Fungal Pharmacon
	t[135012] = { text = "Open Vendor" } 																-- Zah'Ran
	t[140123] = { text = "Abundantly Bountiful!", prSel = "Dundun Grants Abundance", }					-- Dundun's Abundance 
	local VIEW_GOSSIP_STATE = GetCharacterCacheKey("DundunsAbundancex")									-- Dundun's Abundance Cooldown
	t[140513] = { text = "Grant me some Decor", 	prSel = "Dundun Grants Decor",		when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2", replvl = {2744, "=",80,} }
	t[140495] = { text = "Grant me some Valeera", 	prSel = "Dundun Grants Val Rep",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2", replvl = {2744,"<=",79,} }
	t[140126] = { text = "Grant me some Undercoin",	prSel = "Dundun Grants Undercoin",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt2" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt3" }
	t[140496] = { text = "Grant me some Voidlight",	prSel = "Dundun Grants Voidlight",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt3" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt1" }
	local VIEW_GOSSIP_STATE = GetCharacterCacheKey("Delve:2510")											-- Gear Repair/Companion Supplies
	t[140227] = { prio = 08, text = "<View companion supplies.>", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2" }
	t[122661] = { prio = 08, text = "<View goods and repair gear.>", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt2" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt1" }
	t[141839] = { text = "<Recite from the Corrosive Codex.>" } 										-- Corrosive Codex								-- Zah'Ran

	t = MAP("DELV: Gulf of Memory", {2505,})
	t[137389] = { text = "Delve Story", prSel = "Sporasaur Special" }									-- Story: Sporasaur Special
	t[137248] = { text = "Delve Story", prSel = "Alnmoth Munchies" }									-- Story: Alnmoth Munchies
	t[135012] = { text = "Open Vendor" } 																-- Zah'Ran
	t[140123] = { text = "Abundantly Bountiful!", prSel = "Dundun Grants Abundance", }					-- Dundun's Abundance 
	local VIEW_GOSSIP_STATE = GetCharacterCacheKey("DundunsAbundancex")									-- Dundun's Abundance Cooldown
	t[140513] = { text = "Grant me some Decor", 	prSel = "Dundun Grants Decor",		when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2", replvl = {2744, "=",80,} }
	t[140495] = { text = "Grant me some Valeera", 	prSel = "Dundun Grants Val Rep",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2", replvl = {2744,"<=",79,} }
	t[140126] = { text = "Grant me some Undercoin",	prSel = "Dundun Grants Undercoin",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt2" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt3" }
	t[140496] = { text = "Grant me some Voidlight",	prSel = "Dundun Grants Voidlight",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt3" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt1" }
	local VIEW_GOSSIP_STATE = GetCharacterCacheKey("Delve:2505")											-- Gear Repair/Companion Supplies
	t[140227] = { prio = 08, text = "<View companion supplies.>", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2" }
	t[122661] = { prio = 08, text = "<View goods and repair gear.>", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt2" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt1" }
	t[141839] = { text = "<Recite from the Corrosive Codex.>" } 										-- Corrosive Codex								-- Zah'Ran

	t = NPC("Akazi", { 253392, 253392, })
	t[136773] = { text = "<Ask about mentoring Ketan.>" }												-- A Hunter's Plight (92882) Akazi (253392)
	t[136774] = { text = "<Accept the task.>" }															-- A Hunter's Plight (92882) Akazi (253392)
	t[136842] = { text = "<Present the Ka'dani spear.>" }												-- A Hunter's Weapon (92884) Akazi (253392)

	t = NPC("Altar of Innocence", { 588929, })
	t[136716] = { prio = 05, text = "<Meditate here for a moment.>" }									-- Toy () Altar of Innocence (588929)

	t = NPC("Altar of Wisdom", { 590789, 254116, })
	t[136764] = { prio = 05, text = "<Meditate here for a moment.>" }									-- Toy () Altar of Wisdom (590789)
	t[136767] = { prio = 10, text = "<Offer the old rolled up pillow...>", close = true }				-- Toy () Elder Spirit (254116)

	t = NPC("Alton Parsons", {245104,})
	t[134366] = { text = "<Tell Alton to head to the Den of Remembrance for help.>" }					-- Traditional Duties (90959) Alton Parsons (245104)

	t = NPC("Ashayo", { 256441, 255763, })
	t[137389] = { text = "Deal with the big ones. Got it." }											-- Down the Rootways (86912) Ashayo (256441)
	t[137248] = { text = "Release the moths near Lightbloom patches." }									-- Down the Rootways (86912) Ashayo (255763)

	t = NPC("Brakko", { 243178, 246208, 257287, })
	t[135601] = { text = "<Ask if they want to join your new team.>", close = true }					-- A Few Fun Guys (90617) Brakko (243178)
	t[135664] = { text = "<Ask your new teammate to spar.>" }											-- What Doesn't Kill Them (90619) Brakko (246208)
	t[136986] = { text = "Do you have any good ideas we could use for a team name?", close = true }		-- The Most Important Thing (91270) Brakko (257287)

	t = NPC("Child-Like Spirit", { 254030, })
	t[136724] = { text = "Who are you?" }                                          

	t = NPC("Danul", { 237865, })
	t[133726] = { text = "It's safe to return to the village." }										-- To Har'athir (86900)          Danul (237865)

	t = NPC("Doecha", { 255056, })
	t[133777] = { text = "What can you tell me about the Rift of Aln?" }								-- Watch the Den (86864) Doecha (255056)

	t = NPC("Eager Volunteer", { 241690, })
	t[132939] = { text = "This Alndust will protect you from the Lightbloom so we can fight them.", }	-- Alndust in Right Hands (86882) Eager Volunteer (241690)

	t = NPC("En'liahn", { 244394, 244456, 244465,})
	t[133898] = { text = "Let's go find your ritual site.", }											-- The Path Will Reveal Iteself (90830) En'liahn (244394)
	t[133930] = { text = "The wards are placed. Let's begin.", }										-- As Her Voice Goes Silent (90832) En'liahn (244456)
	t[134053] = { text = "Grim. I'm ready when you are.", }												-- The Final Rite (90833) En'liahn (244465)

	t = NPC("Eonka", { 240225, 244126, })
	t[132714] = { text = "<Ask if they have Lightbloom in their village.>" }							-- The Traveling Flowers (86956) Eonka (240225)
	t[133712] = { text = "Are you still feeling well?" }												-- Seeds of the Rift (86944) Eonka (244126)

	t = NPC("F'liks", { 254620, })
	t[137324] = { text = "<Pick up the budling.>" }														-- Re-Hydra-ted (92866) F'liks (254620)

	t = NPC("First Arcanist Thalyssra", { 253658, })
	t[137842] = { text = "Thank you for your insight." }                                           		-- History Lesson (92899) First Arcanist Thalyssra (253658)

	t = NPC("Forgotten Song", { 246456, })
	t[134378] = { text = "<Reach out and touch the song.>" }											-- Traditional Duties (90959) Forgotten Song (246456)

	t = NPC("Galtra Bloodcleave", { 246353, })
	t[134367] = { text = "<Tell Galtra to head to the Den of Remembrance for help.>" }					-- Traditional Duties (90959) Galtra Bloodcleave (246353)

	t = NPC("Grumpy", { 253313, })
	t[137323] = { text = "<Pick up the budling.>" }														-- Re-Hydra-ted (92866) Grumpy (253313)

	t = NPC("Hagar", { 245097, })
	t[134388] = { text = "<Tell Hagar of the visions.>" }												-- My Story, My Legacy (90960) Hagar (245097)
	t[134394] = { text = "My journey is my own." }														-- Stranger in a New Land (90961) Hagar (245097)

	t = NPC("Halduron Brightwing", { 237343, 237345, 237787, 250363, })
	t[133774] = { text = "Let's head down." }															-- To Har'athir (86900)    Halduron Brightwing (237343)
	t[133792] = { text = "Let's go." }																	-- The Council Assembles (86929) Halduron Brightwing (237345)
	t[138702] = { text = "<Hand Halduron the glimmering bag of seeds.>" }								-- Seeds of the Rift (86944) Halduron Brightwing (237787)
	t[135501] = { text = "I am ready." }																-- Tell the People What You Have Seen (86890) Halduron Brightwing (250363)

	t = NPC("Hannan", { 241655, })
	t[132933] = { text = "What happened here?", }														-- Alndust in Right Hands (86882) Hannan (241655)

	t = NPC("Hoshena", { 273832, })
	local VIEW_GOSSIP_STATE = GetCharacterCacheKey("NPC:273832")
	t[142132] = { prio = 10, text = "L Change", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2", close = true, }
	t[142103] = { prio = 09, text = "L Postie", prSel = "Postie gets into Fungal Strider Left Seat", }
--	t[142102] = { prio = 08, text = "L Vendor", prSel = "Vendor gets into Fungal Strider Left Seat ", }
--	t[142262] = { prio = 07, text = "L Unseat", prSel = "Fungal Strider Left Seat Gets Ejected", }
	t[142131] = { prio = 10, text = "R Change", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt2" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt1", close = true, }
--	t[142129] = { prio = 06, text = "R Postie", prSel = "Postie gets into Fungal Strider Right Seat", }
	t[142128] = { prio = 05, text = "R Vendor", prSel = "Vendor gets into Fungal Strider Right Seat ", }
--	t[142263] = { prio = 04, text = "R Unseat", prSel = "Fungal Strider Right Seat Gets Ejected", }

	t = NPC("Imhayo", { 242596, })
	t[138674] = { text = "Let me browse your goods.", }													-- Go Get Orweyna (90533) Imhayo (242596)

	t = NPC("Innkeeper Yinaa", 240404)
	t[132851] = { text = "What can you tell me about the Rift of Aln", prio = 10 }						-- Watch the Den (86864) Innkeeper Yinaa (240404)
	t[132728] = { text = "I'd like to browse your goods.", prio = -5 }
	t[132729] = { text = "Make this inn your home.", xpop = { which = "GOSSIP_CONFIRM", containsAll = { "do you want to make", "your new home" }, within = 3, }, prio = -10, noAuto = true }

	t = NPC("Keem", { 243930, })
	t[133684] = { text = "<Ask if they have Lightbloom in their village.>" }							-- The Traveling Flowers (86956) Keem (243930) DEAD

	t = NPC("Ketan", { 254252, 255809, 253443, })
	t[137250] = { text = "<Ask about Ketan's progress.>" }
	t[137251] = { text = "<Ask about Ketan's progress.>" }
	t[136855] = { text = "I am ready." }																-- A Hunter's Prey (92885) Ketan (254252)

	t = NPC("Ku'paal", { 237209, 241045, })
	t[132537] = { text = "We are froemds of Orweyna and we are here to help." }							-- To Har'athir (86900) Ku'paal (237209)
	t[132858] = { text = "What can you tell me about the Rift of Aln", }								-- Watch the Den (86864) Ku'paal (241045)

	t = NPC("Magister Umbric", { 253657, })
	t[137855] = { text = "Thank you for your insight." }                           						-- History Lesson (92899) Magister Umbric (253657)

	t = NPC("Mothkeeper Wew'tam", { 251259, })
	t.__meta.stopIfQuestAvailable = { 92448, }															-- First NPCID, Stops Gossip until quest is accepted
	t.__meta.stopIfQuestTurnIn = { 92448, }																-- First NPCID, Stops Gossip when turn in available
	t[136981] = { text = "I have some Luminous Dust for trade." }										-- Vendor Mothkeeper Wew'tam (251259)

	t = NPC("N'ala", { 254622, })
	t[137321] = { text = "<Pick up the budling.>" }														-- Re-Hydra-ted (92866) N'ala (254622)

	t = NPC("Naynar", 240407)
	t[132852] = { text = "What can you tell me about the Rift of Aln", prio = 10 }						-- Watch the Den (86864) Naynar (240407)
	t[132730] = { text = "Can I see the Renown items you have for sale?", prio = -5 }

	t = NPC("Ney'leia", { 242684, })
	t[133929] = { text = "I'm ready. Let's go." }														-- Late Bloomers (90537) Ney'leia (242684)

	t = NPC("Nu'lan", { 251172, })
	t[135646] = { text = "<Offer your aid as a witness and a guide.>" }

	t = NPC("Oorla", { 237866, })
	t[133721] = { text = "It's safe to return to the village." }										-- To Har'athir (86900)          Oorla (237866)

	t = NPC("Orweyna", { 237210, 253343, 242592, 253654, })
	t[131842] = { text = "<Take in the view.>" }														-- To Har'athir (86900) Orweyna (237210)
	t[136444] = { text = "<Hand Orweyna the Fragment of Revelation.>" }									-- Down the Rootways (86912) Orweyna (253343)
	t[133239] = { text = "<Explain Gazlowe's predicament to Orweyna.>" }								-- Go Get Orweyna (90533) Orweyna (242592)
	t[138840] = { text = "I have finished speaking with the delegates." }								-- History Lesson (92899) Orweyna (253654)

	t = NPC("Queen Talanji", { 253660, })
	t[137814] = { text = "Thank you for your insight." }												-- History Lesson (92899) Queen Talanji (253660)

	t = NPC("Rizam", { 240239, })
	t[132927] = { text = "<Ask if they have Lightbloom in their village.>" }							-- The Traveling Flowers (86956) Rizam (240239) DEAD

	t = NPC("Rokhan", { 253661, })
	t[137843] = { text = "Thank you for your insight." }												-- History Lesson (92899) Rokhan (253661)

	t = NPC("Shandris Feathermoon", { 253659, })
	t[137861] = { text = "Thank you for your insight." }												-- History Lesson (92899) Shandris Feathermoon (253659)

	t = NPC("Shao'mal", { 247640, })
	t[134812] = { text = "<Begin the game.>" }															-- Re-Hydra-ted (92866) Shao'mal (247640)

	t = NPC("T'omm", { 254621, })
	t[137325] = { text = "<Pick up the budling.>" }														-- Re-Hydra-ted (92866) T'omm (254621)

	t = NPC("Teetem", { 240238, })
	t[132713] = { text = "<Ask if they have Lightbloom in their village.>" }							-- The Traveling Flowers (86956) Teetem (240238) DEAD

	t = NPC("Tuktuk", { 243181, 246210, 251715, 247252, })
	t[135600] = { text = "<Ask if they want to join your new team.>", close = true }					-- A Few Fun Guys (90617) Tuktuk (243181)
	t[135663] = { text = "<Ask your new teammate to spar.>" }											-- What Doesn't Kill Them (90619) Tuktuk (246210)
	t[136991] = { text = "Do you have any good ideas we could use for a team name?", close = true }		-- The Most Important Thing (91270) Tuktuk (251715)
	t[136990] = { text = "I'm ready to choose a team name, Tuktuk." }									-- The Most Important Thing (91270) Tuktuk (251715)
	t[135670] = { text = "The Fungal Fellowship.", close = true }										-- The Most Important Thing (91270) Tuktuk (251715)
	t[136164] = { text = "No one starts ready. That's why we train" }									-- Mushrooming Confidence (92618) Tuktuk (247252)
	t[136163] = { text = "You're right, Tuktuk won't be good enough..." }								-- Mushrooming Confidence (92618) Tuktuk (247252)
	t[136162] = { text = "If you stay, you'll get soggy..." }											-- Mushrooming Confidence (92618) Tuktuk (247252)

	t = NPC("Vereesa Windrunner", { 258035, })
	t[137922] = { text = "Thank you for your insight." }												-- History Lesson (92899) Vereesa Windrunner (258035)

	t = NPC("Ziny", { 243180, 246211, 251723, })
	t[135599] = { text = "<Ask if they want to join your new team.>", close = true }					-- A Few Fun Guys (90617) Ziny (243180)
	t[135666] = { text = "<Ask your new teammate to spar.>" }											-- What Doesn't Kill Them (90619) Ziny (246211)
	t[136989] = { text = "Do you have any good ideas we could use for a team name?", close = true }		-- The Most Important Thing (91270) Ziny (251723)

	t = NPC("Zul'jan", { 253653, })
	t[137073] = { text = "I will join you." }															-- A Favor for Kinduru (92900) Zul'jan (253653)

	t = NPC("Zur'ashar Kassameh", { 237837, })
	t[131932] = { text = "I am ready to begin the trials." }											-- Echoes and Memories (86911)   Zur'ashar Kassameh (237837)



SetZone("Quel'Danas, Eastern Kingdoms")



	t = MAP("DELV: Parhelion Plaza", {2545,})
	t[136446] = { text = "Delve Story", prSel = "Holding Line: Pickup Optional Artifact Weapon" }		-- Story: Holding the Line
	t[136477] = { text = "Delve Story", prSel = "March of the Arcane Brigade" }							-- Story: March of the Arcane Brigade
	t[138439] = { text = "Delve Story", prSel = "3: " }													-- Story: 
	t[135012] = { text = "Open Vendor" } 																-- Zah'Ran
	t[140123] = { text = "Abundantly Bountiful!", prSel = "Dundun Grants Abundance", }					-- Dundun's Abundance 
	local VIEW_GOSSIP_STATE = GetCharacterCacheKey("DundunsAbundancex")									-- Dundun's Abundance Cooldown
	t[140513] = { text = "Grant me some Decor", 	prSel = "Dundun Grants Decor",		when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2", replvl = {2744, "=",80,} }
	t[140495] = { text = "Grant me some Valeera", 	prSel = "Dundun Grants Val Rep",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2", replvl = {2744,"<=",79,} }
	t[140126] = { text = "Grant me some Undercoin",	prSel = "Dundun Grants Undercoin",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt2" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt3" }
	t[140496] = { text = "Grant me some Voidlight",	prSel = "Dundun Grants Voidlight",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt3" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt1" }
	local VIEW_GOSSIP_STATE = GetCharacterCacheKey("Delve:2545")											-- Gear Repair/Companion Supplies
	t[140227] = { prio = 10, text = "<View companion supplies.>", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2" }
	t[122661] = { prio = 10, text = "<View goods and repair gear.>", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt2" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt1" }
	t[141839] = { text = "<Recite from the Corrosive Codex.>" } 										-- Corrosive Codex								-- Zah'Ran

	t = MAP("RAID: March on Quel'Danas", {2534,})
	t[138564] = { text = "I am ready to return to Silvermoon." }										-- March on Quel'Danas (92618)

	t = NPC("Alonsus Faol", { 236789, 240240, 251355, })
	t[132515] = { text = "The Vanguard rallies at Sunstrider Rise." }									-- Champions of Quel'Danas (68770)  Alonsus Faol (236789)
	t[138693] = { text = "<Tell Alonsus you are ready to go to Light's Hope.>" }						-- Relic's of Light's Hope (86839) Alonsus Faol (240240)
	t[135480] = { text = "<Tell Alonsus you are ready to go to Hammerfall.>" }							-- The Sunwalker Path (86845) Alonsus Faol (251355)

	t = NPC("Arator", { 236959, 237502, })
	t[132388] = { text = "Your father sent me to find you." }											-- My Son (89271) Arator (236959)
	t[135012] = { text = "Zah'ran - Show me." }
	local INTRO_SEEN = "GOTalk:136469:134861"
	t[134861] = { prio = 10, text = "What are you going to do with the shield?", when = function() return not TalkCacheSeen(INTRO_SEEN) end, cacheKey = INTRO_SEEN }
	t[136469] = { prio = 10, text = "Let's get back to Silvermoon.", when = function() return TalkCacheSeen(INTRO_SEEN) end }

	t = NPC("Belo'vir's Security Ward", { 651990, 651991, 651992, })
	t[140404] = { text = "<Unravel the wards>" }														-- Unravelling the Wards (96230) Belo'vir's Security Ward (651990)
	t[140408] = { text = "<Unravel the wards>" }														-- Unravelling the Wards (96230) Belo'vir's Security Ward (651991)
	t[140406] = { text = "<Unravel the wards>" }														-- Unravelling the Wards (96230) Belo'vir's Security Ward (651992)

  	t = NPC("Commander Koruth Mountainfist", { 247304, })
	t[134577] = { text = "Are the warframes prepared, Commander?" }										-- Feeding the Flame (90777) Commander Koruth Mountainfist (247304)

	t = NPC("Commander Venel Lightblood", { 247305, })
	t[134511] = { text = "Let's give these recruits something to aspire to." }							-- Feeding the Flame (90777) Commander Venel Lightblood (247305)

	t = NPC("Faerin Lothar", { 237211, })
	t[132513] = { text = "The Vanguard rallies at Sunstrider Rise." }									-- Champions of Quel'Danas (68770)  Faerin Lothar (237211)

	t = NPC("First Arcanist Thalyssra", { 244582, })
	t[133843] = { text = "Liadrin awaits you at the Darkwell." }										-- In Times of Need (90862)  First Arcanist Thalyssra (244582)

	t = NPC("Grand Magister Rommath", { 264068, 264066, 264070, })
	t[139813] = { text = "I can do that." }																-- Unravelling the Wards (96230)  Grand Magister Rommath (264068)
	t[139847] = { text = "I am ready." }																-- The Omnium Reawakens (96233)  Grand Magister Rommath (264068)
	t[139871] = { text = "Powerful runic enchantments? Count me in." }									-- Seeking Knowledge (96410)  Grand Magister Rommath (264070)
	t[139890] = { text = "<Take the Omnium Folio from Rommath.>" }										-- Seeking Knowledge (96410)  Grand Magister Rommath (264070)

	t = NPC("High Exarch Turalyon", 237255)
	t[133285] = { text = "Let's drive this threat back!" }

	t = NPC("Lady Liadrin", {237278, 247414, 244576, })
	t[132924] = { text = "Nothing will get past me!" }
	t[133700] = { text = "How does the Sunwell fare, Liadrin?" }										-- Feeding the Flame (90777) Lady Liadrin (247414)
	t[134464] = { text = "Begin the ritual to cleanse the Darkwell." }									-- From Darkness, Light (90867)  Lady Liadrin (244576)

	t = NPC("Lathraxion", { 236657, })
	t[132514] = { text = "The Vanguard rallies at Sunstrider Rise." }									-- Champions of Quel'Danas (68770)  Lathraxion (236657)

	t = NPC("Magister Umbric", { 235395,234148,244579,262269, })
	t[131939] = { text = "<Tell Umbric you'd like to enter Magiers' Terrace.>" }						-- Magisters' Terrace: Homecoming (86543) Magister Umbric (235395)
	t[135804] = { text = "<Tell Umbric you'd like to enter Magiers' Terrace.>" }						-- Magisters' Terrace: Homecoming (86543) Magister Umbric (234148)
	t[133846] = { text = "Liadrin awaits you at the Darkwell." }										-- In Times of Need (90862)  Magister Umbric (244579)
	t[138179] = { text = "<Check on Arator.>" }

	t = NPC("Mehlar Dawnblade", { 248321, })
	t[134854] = { text = "This is Uther's kit from his work as a healer...", close = true }				-- Relinquishing Relics (86902)  Mehlar Dawnblade (248321)

	t = NPC("Prophet Velen", { 239623, })
	t[136038] = { text = "<Give Velen the remaining relics to distribute.>", close = true }				-- Relinquishing Relics (86902)  Prophet Velen (239623)

	t = NPC("Salandria", { 248322, })
	t[134853] = { text = "Take this sword. It has a great deal of Light within it...", close = true }	-- Relinquishing Relics (86902)  Salandria (248322)

	t = NPC("Scared Civilian", { 240156, 240125, 240075, 240074, 240152, 240073, 240068, })
	t[132686] = { text = "Arator and I will see you safely to the boats." }								-- The Hour of Need (86805)   Scared Civilian (240156)
	t[132670] = { text = "Arator and I will see you safely to the boats." }								-- The Hour of Need (86805)   Scared Civilian (240125)
	t[132655] = { text = "Arator and I will see you safely to the boats." }								-- The Hour of Need (86805)   Scared Civilian (240075)
	t[132654] = { text = "Arator and I will see you safely to the boats." }								-- The Hour of Need (86805)   Scared Civilian (240074)
	t[132685] = { text = "Arator and I will see you safely to the boats." }								-- The Hour of Need (86805)   Scared Civilian (240152)
	t[132656] = { text = "Arator and I will see you safely to the boats." }								-- The Hour of Need (86805)   Scared Civilian (240073)
	t[132653] = { text = "Arator and I will see you safely to the boats." }								-- The Hour of Need (86805)   Scared Civilian (240068)

	t = NPC("Shandris Feathermoon", { 244583, })
	t[133840] = { text = "Liadrin awaits you at the Darkwell.", close = true }							-- In Times of Need (90862)  Shandris Feathermoon (244583)

	t = NPC("Tactical Telemancer Seralia", { 255011, })
	t[137768] = { text = "<Enter March on Quel'Danas in Story Mode.>", close = true }					-- March on Quel'Danas (88710)  Tactical Telemancer Seralia (255011)

	t = NPC("Taelia Fordragon", { 248323, })
	t[134818] = { text = "I have a relic to sustain you. It's Mara Fordragon's ...", close = true }		-- Relinquishing Relics (86902)  Taelia Fordragon (248323)

	t = NPC("Valunei", { 248326, })
	t[134855] = { text = "Vindicator Maraad found peace and strength from this...", close = true }		-- Relinquishing Relics (86902)  Valunei (248326)

	t = NPC("Vereesa Windrunner", { 244585, })
	t[133852] = { text = "Liadrin awaits you at the Darkwell.", close = true }							-- In Times of Need (90862)  Vereesa Windrunner (244585)

	t = NPC("War Chaplain Senn", { 247306, })
	t[134509] = { text = "Will you bless me, Chaplain?" }												-- Feeding the Flame (90777) War Chaplain Senn (247306)



SetZone("Naigtal, Eastern Kingdoms")



	t = NPC("Archmage Y'mera", { 266034, })
	t.__meta.stopIfQuestAvailable = { 96570, }                                           				-- Waits for Quest Accepted (First NPCID Only)
	t.__meta.stopIfQuestTurnIn = { 96567, }                                   							-- Waits for Quest Hand-Ins (First NPCID Only)
	t[140098] = { text = "I found these crystals on ethereal devices ...", close = true }           	-- Conductive Crystals (96569)  Archmage Y'mera (266034)
	t[140110] = { text = "What's the plan?", close = true }           									-- Soul Lattice Revealed (96573)  Archmage Y'mera (266034)

	t = NPC("Coorina Brightblade", { 268804, })
	t[140860] = { text = "I want to browse your goods."}  												-- Vendor  Coorina Brightblade (268804)

	t = NPC("Commander Tala'saan", { 265950, })
	t.__meta.stopIfQuestAvailable = { 96570, }                                           				-- Waits for Quest Accepted (First NPCID Only)
	t.__meta.stopIfQuestTurnIn = { 96568, }                                   							-- Waits for Quest Hand-Ins (First NPCID Only)
	t[140849] = { text = "How do you know who I am?", manual = true }  	-- not real						-- Vendor  Commander Tala'saan (265950)

	t = NPC("Kifaan", { 265559, })
	t.__meta.stopIfQuestAvailable = { 96569, 96744, 96745, }                                           	-- Waits for Quest Accepted (First NPCID Only)
	t.__meta.stopIfQuestTurnIn = { 96569, 96744, 96745, 96809, }                                   		-- Waits for Quest Hand-Ins (First NPCID Only)
	t[139928] = { text = "May I browse your wares?"}  													-- Vendor  Kifaan (265559)

	t = NPC("Encrypted Data Collator", { 266038, 266038, })
	t[139982] = { text = "<Activate manual decryption.>"}												-- Data Decryption Disaster (96567) Encrypted Data Collator (266038)
	t[140070] = { text = "<Smack the console with your weapon.>"}										-- Data Decryption Disaster (96567) Encrypted Data Collator (266038)



SetZone("Silvermoon City, Eastern Kingdoms")



	t = MAP("DELV: Collegiate Calamity", { 2547, 2577, })
	t[138592] = { text = "Delve Story", prSel = "An Elementary Antidote" }								-- Story: An Elementary Antidote
	t[135708] = { text = "Delve Story", prSel = "Invasive Glow: Pickup Grimgrow \"Deweeder\"" }			-- Story: Invasive Glow
	t[135798] = { text = "Delve Story", prSel = "3: " }													-- Story: 
	t[135865] = { text = "Delve Story", prSel = "4: " }													-- Story: 
	t[135012] = { text = "Open Vendor" } 																-- Zah'Ran
	t[140123] = { text = "Abundantly Bountiful!",	prSel = "Dundun Grants Abundance", }				-- Dundun's Abundance 
	local VIEW_GOSSIP_STATE = GetCharacterCacheKey("DundunsAbundancex")									-- Dundun's Abundance Cooldown
	t[140513] = { text = "Grant me some Decor", 	prSel = "Dundun Grants Decor",		when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2", replvl = {2744, "=",80,} }
	t[140495] = { text = "Grant me some Valeera", 	prSel = "Dundun Grants Val Rep",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2", replvl = {2744,"<=",79,} }
	t[140126] = { text = "Grant me some Undercoin",	prSel = "Dundun Grants Undercoin",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt2" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt3" }
	t[140496] = { text = "Grant me some Voidlight",	prSel = "Dundun Grants Voidlight",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt3" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt1" }
	local VIEW_GOSSIP_STATE = GetCharacterCacheKey("Delve:2547")										-- Gear Repair/Companion Supplies
	t[140227] = { text = "<View companion supplies.>", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2" }
	t[122661] = { text = "<View goods and repair gear.>", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt2" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt1" }
	t[141839] = { text = "<Recite from the Corrosive Codex.>" } 										-- Corrosive Codex								-- Zah'Ran

	t = MAP("DELV: The Darkway", { 2525, })
	t[141485] = { text = "Delve Story", prSel = "Eggsplosive Growth" }									-- Story: Eggsplosive Growth
	t[136141] = { text = "Delve Story", prSel = "2: " }													-- Story: 
	t[138317] = { text = "Delve Story", prSel = "3: " }													-- Story: 
	t[135012] = { text = "Open Vendor" } 																-- Zah'Ran
	t[140123] = { text = "Abundantly Bountiful!",	prSel = "Dundun Grants Abundance", }				-- Dundun's Abundance 
	local VIEW_GOSSIP_STATE = GetCharacterCacheKey("DundunsAbundancex")									-- Dundun's Abundance Cooldown
	t[140513] = { text = "Grant me some Decor", 	prSel = "Dundun Grants Decor",		when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2", replvl = {2744, "=",80,} }
	t[140495] = { text = "Grant me some Valeera", 	prSel = "Dundun Grants Val Rep",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2", replvl = {2744,"<=",79,} }
	t[140126] = { text = "Grant me some Undercoin",	prSel = "Dundun Grants Undercoin",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt2" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt3" }
	t[140496] = { text = "Grant me some Voidlight",	prSel = "Dundun Grants Voidlight",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt3" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt1" }
	local VIEW_GOSSIP_STATE = GetCharacterCacheKey("Delve:2525")										-- Gear Repair/Companion Supplies
	t[140227] = { text = "<View companion supplies.>", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2" }
	t[122661] = { text = "<View goods and repair gear.>", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt2" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt1" }
	t[141839] = { text = "<Recite from the Corrosive Codex.>" } 										-- Corrosive Codex								-- Zah'Ran

	t = MAP("SCNR: Silvermoon City", { 2605, })
	t[139182] = { text = "Kith'ix is somewhere beneath Atal'Utek", }									-- The Aqir Swarm (95533) Lor'themar Theron

   	t = NPC("Allari the Souleater", { 263524, })
   	t[139905] = { text = "Are you joining Riftblade Maella's strike team?", close = true}				-- Stalkers of the Stars (96049) Allari the Souleater (263524)

	t = NPC("Arator", { 244644, 237510, 240267, 261878, 263011, })
   	t[133853] = { text = "Alonsus Faol asks that we meet him at the Sunwell." }							-- Meet at the Sunwell (86837)   Arator (244644)
   	t[133856] = { text = "Let's go." }																	-- Meet at the Sunwell (86837)   Arator (244644)
   	t[133121] = { text = "I'm ready!" }																	-- A Bulwark Remade (86833)      Arator (237510)
   	t[136685] = { text = "What will you do next?" }														-- A Bulwark Remade (86833)      Arator (237510)
   	t[133560] = { text = "Let's go. (Start Scenario)" }													-- The Battle of the Bridge (88769) Arator (240267)
   	t[139162] = { text = "We need to track down the other aqir." }										-- The Aqir Swarm (95533) Arator (261878)
   	t[141702] = { text = "Orweyna saw something-- she can explain" }
   	local INTRO_SEEN = "GOTalk:136564:136565"
   	t[136565] = { prio = 10, text = "Let's discuss the plan in full", when = function() return not TalkCacheSeen(INTRO_SEEN) end, cacheKey = INTRO_SEEN }
   	t[136564] = { prio = 10, text = "I don't have time <Skip>", when = function() return TalkCacheSeen(INTRO_SEEN) end }

   	t = NPC("Archmage Y'mera", { 263519, })
   	t[140038] = { text = "I can help, but I'll need some help becoming invisible." }					-- Veterams of the Great Dark (96703) Archmage Y'mera (263519)

	t = NPC("Anduin Wrynn", { 249289, })
   	t[135179] = { text = "<Explain that Lor'Themar wants to see Umbric freed.>" }						-- You Know This Evil? (91967) Anduin Wrynn (249289)
   	t[135178] = { text = "<Explain how Umbric is reaserching a way into the Voidstorm>" }				-- You Know This Evil? (91967) Anduin Wrynn (249289)

   	t = NPC("Astalor Bloodsworn", { 258221, })
   	t[135889] = { text = "I'm ready." }																	-- Practical Magic (92178) Astalor Bloodsworn (258221)

   	t = NPC("Botanist Nathera", { 243355, })
   	t[138589] = { text = "Train me in Herbalism." }														-- Practical Magic (92178) Botanist Nathera (243355)

   	t = NPC("Baraat the Longshot", { 263520, })
   	t[139901] = { text = "Are you joining Riftblade Maella's strike team?", close = true}				-- Veterans of the Great Dark (96703) Baraat the Longshot (263520)

   	t = NPC("Belath Dawnblade", { 263523, })
   	t[139484] = { text = "Riftblade Maella is ready. She awaits ...", close = true}						-- Stalkers of the Stars (96049) Belath Dawnblade (263523)

	t = NPC("Belil", 241455)
   	t[133290] = { text = "I've never seen a rock in my life...", prio = 10 }							-- Five Finger Discount (89204) Belil (241455)
   	t[133293] = { text = "Train me in Mining", prio = -5 }

   	t = NPC("Captain Fareeya", 268330)
   	t[140523] = { text = "Are you joining Riftblade Maella's strike team?", close = true}				-- Veterans of the Great Dark (96703) Captain Fareeya (268330)

	t = NPC("Ceera <Banker>", 239664)
   	t[132676] = { text = "H Lor'themar has requested that we be allowed...", prio = 10 }				-- Paved in Ash (86735) Ceera (239664)
   	t[134013] = { text = "A The Alliance will be staying here temporarily.", prio = 9 }					-- Paved in Ash (86735) Ceera (239664)
   	t[132677] = { text = "I would like to check my deposit box.", prio = -10 }

   	t = NPC("Commander Tala'saan", { 263522, })
   	t[139483] = { text = "Riftblade Maella is ready. She awaits ...", close = true}						-- Veterans of the Great Dark (96703) Commander Tala'saan (263522)

	t = NPC("Commander Venei Lightblood", { 248630, })
   	t[135203] = { text = "Why are you seizing people?" }												-- Deepening Shadows (91854) Commander Venei Lightblood (248630)
   	t[135204] = { text = "Arresting citizens is not why the Vanguard are here." }						-- Deepening Shadows (91854) Commander Venei Lightblood (248630)

   	t = NPC("Delver's Guide", 254565)
   	t[139923] = { text = "<Review information on your current delve progress.>" }						-- Delver's Guide (254565)

   	t = NPC("Denorin", { 244469, })
   	t[133942] = { text = "My employer asked me to look for some unique mana wyrms." }					-- Murder Row: Acting the Part (90819) Denorin (244469)
   	t[133942] = { text = "My employer asked me to look for some unique mana wyrms." }					-- Murder Row: Acting the Part (90819) Denorin (244469)

   	t = NPC("Doomsayer", { 248826, })
   	t[135052] = { text = "Hail the victories of the Vanguard and Sin'dorei you have seen so far." }		-- Deepening Shadows (91854) Doomsayer (248826)

   	t = NPC("Drathen", 253468)
   	t.__meta.stopIfQuestAvailable = { 92869, }															-- Waits for Quest Accepted (First NPCID Only)
   	t.__meta.stopIfQuestTurnIn = { 92868, 92869, }														-- Waits for Quest Hand-Ins (First NPCID Only)
   	t[136540] = { text = "Train me." }

   	t = NPC("Estelia Archtender", { 266188, })
   	t[142261] = { text = "Offering in exchange for research on the aqir." }								-- All Along the Watchtowers (95187) Estelia Archtender (266188)
   	t[142260] = { text = "Offering in exchange for research on the aqir." }								-- All Along the Watchtowers (95187) Estelia Archtender (266188)

   	t = NPC("Gaari", { 247647, })
   	t[135588] = { text = "Mr. Brightstitch isn't accepting more work right now." }						-- Mad to Measure (91386) Gaari (247647)

   	t = NPC("Galana", { 243352, })
   	t.__meta.stopIfQuestAvailable = { 93696, }															-- Waits for Quest Accepted (First NPCID Only)
   	t.__meta.stopIfQuestTurnIn = { 93730, }																-- Waits for Quest Hand-Ins (First NPCID Only)
   	t[138587] = { text = "Train me in Tailoring." }														-- Tailoring Trainer Galana (243352)

   	t = NPC("General Amias Bellamy", { 248629, 250587, })
   	t[135224] = { text = "<Offer Greeting.>" }															-- Paved in Ash (86735) General Amias Bellamy (248629)
   	t[135530] = { text = "Lor'themar requires a report." }												-- Rising Storm (92061) General Amias Bellamy (250587)

	t = NPC("Grand Magister Rommath", 249270)
   	t[135139] = { text = "<Explain that Lor'themar wants to see Umbric freed.>" }						-- You Know This Evil? (91967) Grand Magister Rommath (249270)
   	t[135140] = { text = "<Explain how Umbric is reaserching a way into the Voidstorm>" }				-- You Know This Evil? (91967) Grand Magister Rommath (249270)

   	t = NPC("Guard Captain Goldblade", 240936)
   	t[132828] = { text = "The Alliance will be staying..." }											-- Paved in Ash (86735) Guard Captain Goldblade (240936)

   	t = NPC("High Exarch Turalyon", 250580)
   	t[135523] = { text = "Lor'themar requires a report" }												-- Rising Storm (92061) High Exarch Turalyon (250580)

   	t = NPC("Jaeth", { 241399, })
   	t[132992] = { text = "<Lay the documents on the table...>" }										-- Mutual Benefit (89203) Jaeth (241399)

   	t = NPC("Jovia <Innkeeper>", 239630)
   	t[134012] = { text = "The Alliance will be staying here temporarily. Lodgings will be needed.", prio = 10 }
   	t[132666] = { text = "Lor'themar has allowed us to stay for now...", prio = 9 }						-- Paved in Ash (86735) Innkeeper Jovia (239630)
   	t[132667] = { text = "Vendor", prSel = "Opening Vendor, Shift+Click NPC to bind Hearth", prio = -5 }
   	t[132668] = { text = "HOLD SHIFT TO BIND HEARTHSTONE MANUALLY", xpop = { which = "GOSSIP_CONFIRM", containsAll = { "do you want to make", "your new home" }, within = 3, }, prio = -10, noAuto = true }

   	t = NPC("Lendranil", { 242200, })
   	t[133247] = { text = "I have some very specific upgrade needs for these gloves..." }				-- Five Finger Discount (89204) Lendranil (242200)

	t = NPC("Leona Darkstrider", { 263525, })
   	t[139507] = { text = "Grant me Spectral Sight and I will attune the Ward." }						-- Stalkers of the Stars (96049) Leona Darkstrider (263525)

   	t = NPC("Lor'themar Theron", { 235787, 262755, })
   	t[132632] = { text = "<Skip conversation> I expect you'll sort things out." }						-- Unknown Quest (XXXXX) Lor'themar Theron (235787)
   	t[134143] = { text = "What now?" }																	-- Fractured (86650) Lor'themar Theron (235787)
   	t[139378] = { text = "Everyone is here. Please begin." }											-- To the Faithful (95808) Lor'themar Theron (262755)

   	t = NPC("Lord Solanar Bloodwrath", { 266156, })
   	t[140769] = { text = "Aqir attack us every hour, I'll return after fending them off.", prio = 10 }	--	All Along the Watchtowers (95187) Lord Solanar Bloodwrath (266156)
   	t[140062] = { text = "Lor'themar says you have aqir invasions info.", prio = 01 }					--	All Along the Watchtowers (95187) Lord Solanar Bloodwrath (266156)

	t = NPC("Lothene", 241458)
   	t[133298] = { text = "I have a bag full of creature parts ...", prio = 10 }							-- Five Finger Discount (89204) Lothene (241458)
   	t[133299] = { text = "What do you have for sale?", prio = -5 }

   	t = NPC("Lothraxion", { 249268, })
   	t[135157] = { text = "<Explain that Lor'Themar wants to see Umbric freed.>" }						-- You Know This Evil? (91967) Lothraxion (249268)
   	t[135156] = { text = "<Explain how Umbric is reaserching a way into the Voidstorm>" }				-- You Know This Evil? (91967) Lothraxion (249268)

   	t = NPC("Magister Dawnblaze", { 241490, })
   	t[133545] = { text = "We killed Aradis and freed the people he too from Murder Row." }				-- What We're Owed (89208) Magister Dawnblaze (241490)

   	t = NPC("Magistrix Narinth", 239673)
   	t[132678] = { text = "H Lor'themar has has allowed us to stay in the city...", prio = 10 }			-- Paved in Ash (86735) Magistrix Narinth (239673)
   	t[134011] = { text = "A The Alliance will be staying longer than expected.", prio = 10 }			-- Paved in Ash (86735) Magistrix Narinth (239673)

   	t = NPC("Magistrix Nizara", 240940)
   	t[134014] = { text = "A The Alliance will be staying longer than expected.", prio = 10 }			-- Paved in Ash (86735) Magistrix Nizara (240940)
   	t[132845] = { text = "Let me browse your goods.", prio = -10 }										-- Quartermaster Magistrix Nizara (240940)

   	t = NPC("Maren Silverwing", 255473 )
   	t[139420] = { text = "I'd like to exchange Field Accolades for gear."  }							-- Murder Row: Acting the Part (90819) Miss Len'dali (244471)

	t = NPC("Miss Len'dali", { 244471, })
	t[133938] = { text = [[My employer sent me to purchase some "special" reagents]] }					-- Murder Row: Acting the Part (90819) Miss Len'dali (244471)

	t = NPC("Naleidea Rivergleam", { 242398, })
	t.__meta.stopIfQuestTurnIn = { 93372, 93384, 93386, 93784, }										-- Waits for Quest Hand-Ins (First NPCID Only)
	t[138392] = { prio = 10, text = "Combine all of my Coffer Key Shards" }								-- Coffer Keys
	t[137442] = { prio = 01, text = "What does the Reliquary have to offer?" }							-- Vendor Naleidea Rivergleam (242398)
	t[137445] = { prio = 01, text = "What does the Reliquary have to offer?" }							-- Vendor Naleidea Rivergleam (242398)

	t = NPC("Nelthius Shadestone", { 254616, })
-- 	t.__meta.ignoreIfQuestAvailable = { 92895, }														-- Ignores if Quest Available (First NPCID Only)
	t.__meta.stopIfQuestTurnIn = { 93453, }																-- Waits for Quest Hand-Ins (First NPCID Only)
	t[137075] = { text = "How do I choose what gravestone to leave behind in a delve should I die?", }	-- A Grave Concern (93453) Nelthius Shadestone (254616)

	t = NPC("Orweyna", { 253640, 262877, })
   	t.__meta.ignoreIfQuestAvailable = { 92895, }														-- Ignores if Quest Available (First NPCID Only)
	t[142319] = { text = "I've helped Zul'jan recover the Fang of Ula'tek.", xpop = { which = "GOSSIP_CONFIRM", containsAll = { "Are you sure" }, within = 3, }	}						-- Hagar's Invitation (92895) Orweyna (253640)
	t[139398] = { text = "I'm ready. Let's begin." }
	t[140754] = { text = "Are you all right?." }

	t = NPC("Ranger Captain Lilatha", { 257411, })
	t[139200] = { text = "<Show the Twilight's Blade missive" }											-- Torn Twilight Missive (95069) Ranger Captain Lilatha (957411)
	t[139204] = { text = "I can do that.", close = true }												-- Torn Twilight Missive (95069) Ranger Captain Lilatha (957411)

	t = NPC("Reno Jackson", { 255103, })
	t[137116] = { text = "Tell me what happened." }														-- A Missing Member (39511) Riftblade Astre (249459)

	t = NPC("Riftblade Astre", { 249459, })
	t[135199] = { text = "I'll join you." }																-- To Be Changed (91546) Riftblade Astre (249459)

	t = NPC("Riftblade Maella", { 263479, })
--	t.__meta.stopIfQuestAvailable = { 96049, 96703, }													-- Waits for Quest Accepted (First NPCID Only)
	t.__meta.stopIfQuestTurnIn = { 96048, }																-- Waits for Quest Hand-Ins (First NPCID Only)
	t[140757] = { text = "I have already ventured to the mana-bogs of Naigtal." }						-- Doesnt Click Yes As It Is A Phaze

	t = NPC("Row Rat", { 241425, })
	t[132989] = { text = "I'm looking for Jaeth. Do you know where he is?" }							-- Stir the Nest (89202) Row Rat (241425)

	t = NPC("Sergeant Vornin", { 255503, })
	t[138966] = { text = "Do you have any mounts or pets available now?" }								-- Deepening Shadows (91854) Sin'dorei Vendor (249174)

	t = NPC("Sin'dorei Vendor", { 249174, })
	t[135112] = { text = "<Explain the events of the Sunwell.>" }										-- Deepening Shadows (91854) Sin'dorei Vendor (249174)

	t = NPC("Skymaster Skyles", 239639)
	t[132674] = { text = "H Lor'themar has requested that we be allowed...", prio = 10 }				-- Paved in Ash (86735) Skymaster Skyles (239639)
	t[134010] = { text = "A The Alliance will be staying here temporarily...", prio = 9 }				-- Paved in Ash (86735) Skymaster Skyles (239639)
	t[132675] = { text = "Show me where I can fly.", prio = -10 }

	t = NPC("Soridormi", { 259153, })
	t.__meta.stopIfQuestAvailable = { 95008, }															-- Waits for Quest Accepted (First NPCID Only)
	t.__meta.stopIfQuestTurnIn = { 96245, }																-- Waits for Quest Hand-Ins (First NPCID Only)
	t[138326] = { prio = -1, text = "Can you untangle my timelines?" }									
	t[138328] = { prio = -2, text = "I've already defended the Sunwell.", xpop = { which = "GOSSIP_CONFIRM", containsAll = { "are you sure" }, within = 3, }, }
	t[138327] = { prio = -3, text = "I stopped the Voidstorm.", xpop = { which = "GOSSIP_CONFIRM", containsAll = { "are you sure" }, within = 3, }, }
	t[142318] = { prio = -4, text = "I've helped Zul'jan recover the Fang of Ula'tek.", xpop = { which = "GOSSIP_CONFIRM", containsAll = { "are you sure" }, within = 3, }, }

	t = NPC("Tarelin", { 244474, })
	t[134044] = { text = "I'm picking up a shipment for Zaen." }										-- Murder Row: Harbored Secrets (90821) Tarelin (244474)

	t = NPC("Telemancer Astrandis", { 242399, })
	t.__meta.stopIfQuestTurnIn = { 93385, }																-- Waits for Quest Hand-Ins (First NPCID Only)
	t[138619] = { text = "I wish to browse your wares." }												-- Vendor Telemancer Astrandis (242399)

	t = NPC("Thiel", { 244470, })
	t[133946] = { text = "Where can I get more of these?" }												-- Murder Row: Acting the Part (90819) Thiel (244470)

	t = NPC("Trading Post", { 249041, 249042, 268193, 268188, 268174, 268180, })
	t[121665] = { text = "I'd like to see what you have to offer this month." }							-- Trading Post Vendor Sandee Seabraid (249041)
	t[121672] = { text = "I'd like to see what you have to offer this month." }							-- Trading Post Vendor Zalani (249042)
	t[131326] = { text = "I'd like to see what you have to offer this event." }							-- Trading Post Vendor Toro (268193), Lora (268188), Kiro (268174), Nara (268180)

	t = NPC("Tyn", { 243527, })
	t[138590] = { text = "Train Skinning" }

	t = NPC("Triam Dawnsetter", { 255476, })
	t[138965] = { text = "What gear slots are available?" }												-- Murder Row: Acting the Part (90819) Thiel (244470)

	t = NPC("Valeera Sanguinar", 242381)
	t[133099] = { prio = 10, text = "Lor'themar will need the services of the Reliquary" }
	t[140926] = { prio = 01, text = "<Listen to Valeera's Story.>" }									-- Slithering Spoils (97321) Valeera Sanguinar (242381)

	t = NPC("Vaultkeeper Elysa", 239670)
	t.__meta.stopIfQuestAvailable = { 93696, 94474, }													-- Waits for Quest Accepted (First NPCID Only)
	t.__meta.stopIfQuestTurnIn = { 93730, 94474, }														-- Waits for Quest Hand-Ins (First NPCID Only)
	t[37161] = { text = "I want to browse your goods" }

	t = NPC("Vira Bloodsong", { 244472, })
	t[133969] = { text = "I'm looking to purchase more of these?" }										-- Murder Row: Acting the Part (90819) Vira Bloodsong (244472)

	t = NPC("War Chaplain Senn", { 248628, })
	t[135148] = { text = "<Explain that Lor'Themar wants to see Umbric freed.>" }						-- You Know This Evil? (91967) War Chaplain Senn (248628)
	t[135147] = { text = "<Explain how Umbric is reaserching a way into the Voidstorm>" }				-- You Know This Evil? (91967) War Chaplain Senn (248628)
	t[135149] = { text = "<Ask how they would enter the Voidstorm without Umbric's help.>" }			-- You Know This Evil? (91967) War Chaplain Senn (248628)

	t = NPC("Warpweaver Zirka", { 249050, })
	t[46950] = { text = "I would like to buy from you." }

	t = NPC("Zul'jarra", { 262758, })
	t[140771] = { text = "Let's see what he has to say." }



SetZone("Voidstorm, Eastern Kingdoms")



	t = MAP("DELV: Shadowguard Point", {2506,})
	t[134949] = { text = "Delve Story", prSel = "Stolen Mana: Pick up the Sword!" }						-- Story: Stolen Mana
	t[140712] = { text = "Delve Story", prSel = "Reclaiming the Nexus-Point: A New Hope" }				-- Story: Reclaiming the Nexus-Point
	t[135012] = { text = "Open Vendor" } 																-- Zah'Ran
	t[140123] = { text = "Abundantly Bountiful!", prSel = "Dundun Grants Abundance", }					-- Dundun's Abundance 
	local VIEW_GOSSIP_STATE = GetCharacterCacheKey("DundunsAbundancex")									-- Dundun's Abundance Cooldown
	t[140513] = { text = "Grant me some Decor", 	prSel = "Dundun Grants Decor",		when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2", replvl = {2744, "=",80,} }
	t[140495] = { text = "Grant me some Valeera", 	prSel = "Dundun Grants Val Rep",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2", replvl = {2744,"<=",79,} }
	t[140126] = { text = "Grant me some Undercoin",	prSel = "Dundun Grants Undercoin",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt2" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt3" }
	t[140496] = { text = "Grant me some Voidlight",	prSel = "Dundun Grants Voidlight",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt3" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt1" }
	local VIEW_GOSSIP_STATE = GetCharacterCacheKey("Delve:2506")											-- Gear Repair/Companion Supplies
	t[140227] = { prio = 10, text = "<View companion supplies.>", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2" }
	t[122661] = { prio = 10, text = "<View goods and repair gear.>", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt2" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt1" }
	t[141839] = { text = "<Recite from the Corrosive Codex.>" } 										-- Corrosive Codex								-- Zah'Ran

	t = MAP("DELV: Sunkiller Sanctum", {2528,2571,})
	t[136086] = { text = "Delve Story", prSel = "Core of the Problem" }									-- Story: Core of the Problem
	t[136275] = { text = "Delve Story", prSel = "Gravitational: Use Singularities, get items from sky and rooms, then place them on alters" }	-- Story: Gravitational Effect
	t[136279] = { text = "Delve Story", prSel = "Not What I Expected: " }								-- Story: Not What I Expected
	t[135012] = { text = "Open Vendor" } 																-- Zah'Ran
	t[140123] = { text = "Abundantly Bountiful!", prSel = "Dundun Grants Abundance", }					-- Dundun's Abundance 
	local VIEW_GOSSIP_STATE = GetCharacterCacheKey("DundunsAbundancex")									-- Dundun's Abundance Cooldown
	t[140513] = { text = "Grant me some Decor", 	prSel = "Dundun Grants Decor",		when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2", replvl = {2744, "=",80,} }
	t[140495] = { text = "Grant me some Valeera", 	prSel = "Dundun Grants Val Rep",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2", replvl = {2744,"<=",79,} }
	t[140126] = { text = "Grant me some Undercoin",	prSel = "Dundun Grants Undercoin",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt2" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt3" }
	t[140496] = { text = "Grant me some Voidlight",	prSel = "Dundun Grants Voidlight",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt3" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt1" }
	local VIEW_GOSSIP_STATE = GetCharacterCacheKey("Delve:2506")											-- Gear Repair/Companion Supplies
	t[140227] = { prio = 10, text = "<View companion supplies.>", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2" }
	t[122661] = { prio = 10, text = "<View goods and repair gear.>", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt2" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt1" }
	t[141839] = { text = "<Recite from the Corrosive Codex.>" } 										-- Corrosive Codex								-- Zah'Ran

	t = NPC("Alleria Windrunner", { 235521, 235502, 235763, })
	t[132609] = { text = "<Ask Alleria how you can help.>" }											-- The Far Far Frontier (86881) Alleria Windrunner (235521)
	t[132795] = { text = "<Tell Alleria you're ready to claim the Mantle.>" }							-- The Mantle of Predation (86518) Alleria Windrunner (235502)
	t[132672] = { text = "<Tell Alleria you're ready to enter Nexus-Point Xenas...>" }					-- Nexus-Point Xenas: Eclipse (86521) Alleria Windrunner (235763)

	t = NPC("Ancient Tablet", { 616667, 616704, 616705, })
	t[138319] = { text = "<Ask Alayshen what he thinks.>" }												-- Buried in the Dark (92946) Ancient Tablet (616667)
	t[138332] = { text = "<Ask Alayshen what he thinks.>" }												-- Buried in the Dark (92946) Ancient Tablet (616704)
	t[138333] = { text = "<Ask Alayshen what he thinks.>" }												-- Buried in the Dark (92946) Ancient Tablet (616705)

	t = NPC("Decimus", { 235607, 235392, 235653, 243276, 248583, 244948, 252853, 243907, })
	t[132998] = { text = "<Apply force.>" }																-- Reliable Enemies (86536) Decimus (235607)
	t[135469] = { text = "How did Xal'atath take control of the ethereals?" }							-- Reliable Enemies (86536) Decimus (235607)
	t[132757] = { text = "Explain yourself." }															-- Post Mortem (86544) Decimus (235392)
	t[132673] = { text = "Shut it down!" }																-- Nexus-Point Xenas: Eclipse (86521) Decimus (235653)
	t[134880] = { text = "I am ready to begin!" }														-- Artifice of Agression (90915) Decimus (248583)
	t[135125] = { text = "<Tell Decimus your favorite food is ripe, fresh fruit.>" }					-- Warmth for the Soul (90920) Decimus (248583)
	t[135136] = { text = "<Tell Decimus you fear spiders.>" }											-- Warmth for the Soul (90920) Decimus (248583)
	t[135131] = { text = "<Tell Decimus you regret all the lives you could not save.>" }				-- Warmth for the Soul (90920) Decimus (248583)
	t[136300] = { text = "<Give Decimus the blade.>" }													-- Shepherd of Fear (90923) Decimus (252853)
	t[136330] = { text = "I felt nothing.", close = true }												-- The Wicked End (90924) Decimus (243907)
	t[136350] = { text = "I am ready to begin!", close = true }											-- WQ Artificing Agression (92731) Decimus (243907)

	t = NPC("Fidoficus", { 246791, })
	t[134827] = { text = "<Feed the delicious snack to Fidoficus.>" }									-- Belly of the Beast (91380) Fidoficus (246791)

	t = NPC("High Exarch Turalyon", { 239810, })
	t[138593] = { text = "Let's move on. <Skip.>" }														-- Nothing Stands Forever (88706) High Exarch Turalyon (239810)

	t = NPC("Hospitus", { 235701, })
	t[135474] = { text = "Vendor", prSel = "Opening Vendor, Shift+Click NPC to bind Hearth", }				-- Innkeeper Hospitus (235701)
	t[132668] = { text = "HOLD SHIFT TO BIND HEARTHSTONE MANUALLY", xpop = { which = "GOSSIP_CONFIRM", containsAll = { "do you want to make", "your new home" }, within = 3, }, prio = -10, noAuto = true }

	t = NPC("Kifaan", { 244499, 244516, })
	t[136789] = { text = "<Hand Kifaan the Interrogated Data to interpret.>" }							-- Fits of Lucidity (90844) Kifaan (244499)
	t[136988] = { text = "<Encourage Kifaan to talk to his sister.>" }									-- Bursting at the Seams (93396) Kifaan (244516)

	t = NPC("Knight Anais", { 253594, })
	t[136581] = { text = "I'm ready." }																	-- Strung Along (91148) Knight Anais (253594)

	t = NPC("Lady Darkglen", { 241170, })
	t[132555] = { text = "I'll find Hieron. Regroup with the others." }									-- Vanished in the Void (86517) Lady Darkglen (241170)

	t = NPC("Lothraxion", { 235522, 235725, })
	t[132585] = { text = "Tell Lothraxion you're ready to survey the Voidstorm.>" }						-- The Far Far Frontier (86881) Lothraxion (235522)
	t[132756] = { text = "<Ask how Lothraxion is doing.>" }												-- Post Mortem (86544) Lothraxion (235725)

	t = NPC("Matrean Dawnfall", { 236908, })
	t[132965] = { text = "<Urge Matrean to give up his search and return ...>" }						-- Violent Conclusions (88708) Matrean Dawnfall (236908)

	t = NPC("Magister Umbric", { 239828, 235698, 247668, })
	t[133258] = { text = "Scrying platform?" }															-- Clarity of Purpose (88697) Magister Umbric (239828)
	t[135019] = { text = "<Serve Hieron's tea.>" }														-- The Town Inside Me (91542) Magister Umbric (235698)
	t[135182] = { text = "Astre and I will take care of the domanaar..." }								-- Stronger Than Before (91545) Magister Umbric (247668)
	t[136913] = { text = "BE Allow me to handle this." }												-- To Be Changed (91546) Magister Umbric (235698)

	t = NPC("Orin Straylight", { 254114, })
	t[136761] = { text = "Where does this voice lead?" }												-- O Lonely Star (92603) Orin Straylight (254114)

	t = NPC("Ravenia", { 246727, })
	t[134864] = { text = "I slew the Den-Gorger while Fidoficus cowered in fear." }						-- Mighty and Superior (91382) Ravenia (246727)

	t = NPC("Research Console", { 257042, })
	t[137576] = { text = "Commune with the Console.>" }													-- Reaserching the Storm (93970) Research Console (257042)

	t = NPC("Riftblade Maella", { 240538, 239349, 238531, 247595, })
	t[132752] = { text = "<Ask for his report on the wilds.>" }											-- Post-Mortem (86544) Riftblade Maella (240538)
	t[132535] = { text = "<Hear the scouting report.>" }												-- Edge of the Abyss (86511) Riftblade Maella (239349)
	t[132554] = { text = "Regroup with Alleria and Arator" }											-- Vanished in the Void (86517) Riftblade Maella (238531)
	t[135018] = { text = "<Serve Hieron's tea.>" }														-- The Town Inside Me (91542) Riftblade Maella (247595)

	t = NPC("Riftwalker Hieron", { 239724, 238530, })
	t[132751] = { text = "<Ask for his report on the wilds.>" }											-- Post-Mortem (86544) Riftwalker Hieron (239724)
	t[132556] = { text = "Darkglen and Maella are fine." }												-- Vanished in the Void (86517) Riftwalker Hieron (238530)

	t = NPC("Riftwalker Sideras", { 247594, })
	t[135020] = { text = "<Serve Hieron's tea.>" }														-- The Town Inside Me (91542) Riftwalker Sideras (247594)

	t = NPC("Venzilion the Reality Cracker", { 253322, })
	t[137728] = { text = "<Enter Voidspire in Story Mode>", qil = 88709 }								-- The Voidspire (88709) Venzilion the Reality Cracker (253322)

	t = NPC("Void Reasercher Anomander", { 248328, })
	t[138232] = { text = "<Inquire about Anomander's reaserch.>", prio = 10 }							-- Domus Penumbra (86510) Void Reasercher Anomander (248328)
	t[138438] = { text = "Can I see the Renown items you have for sale?", prio = -10 }					-- Quartermaster Void Reasercher Anomander (248328)

	t = NPC("Ziadan", { 256901, })
	t[138272] = { text = "<Tell them you are ready to deliver the final blow...>", }					-- Voidscar Arena: Clearing House (91606) Ziadan (256901)


SetZone("Zul'Aman, Eastern Kingdoms")


	t = MAP("DELV: Atal'Aman", {2535,2536,})
	t[136317] = { text = "Delve Story", prSel = "1: " }													-- Story: 
	t[136318] = { text = "Delve Story", prSel = "2: " }													-- Story: 
	t[136385] = { text = "Delve Story", prSel = "Toadly Unbecoming: Pick Up Sticks " }					-- Story: Toadly Unbecoming
	t[138496] = { text = "Delve Story", prSel = "4: " }													-- Story: 
	t[140366] = { text = "Delve Story", prSel = "Venomous Vapors: Open Chests, Pickup Items" }			-- Story: Venomous Vapors
	t[135012] = { text = "Open Vendor" } 																-- Zah'Ran
	t[140123] = { text = "Abundantly Bountiful!", prSel = "Dundun Grants Abundance", }					-- Dundun's Abundance 
	local VIEW_GOSSIP_STATE = GetCharacterCacheKey("DundunsAbundancex")									-- Dundun's Abundance Cooldown
	t[140513] = { text = "Grant me some Decor", 	prSel = "Dundun Grants Decor",		when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2", replvl = {2744, "=",80,} }
	t[140495] = { text = "Grant me some Valeera", 	prSel = "Dundun Grants Val Rep",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2", replvl = {2744,"<=",79,} }
	t[140126] = { text = "Grant me some Undercoin",	prSel = "Dundun Grants Undercoin",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt2" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt3" }
	t[140496] = { text = "Grant me some Voidlight",	prSel = "Dundun Grants Voidlight",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt3" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt1" }
	local VIEW_GOSSIP_STATE = GetCharacterCacheKey("Delve:2535")										-- Gear Repair/Companion Supplies
	t[140227] = { text = "<View companion supplies.>", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2" }
	t[122661] = { text = "<View goods and repair gear.>", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt2" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt1" }
	t[141839] = { text = "<Recite from the Corrosive Codex.>" } 										-- Corrosive Codex								-- Zah'Ran

	t = MAP("DELV: Twilight Crypts", {2503,2504,})
	t[135239] = { text = "Delve Story", prSel = "1: " }													-- Story: 
	t[135634] = { text = "Delve Story", prSel = "Trapped!: Get Key on Wall " }							-- Story: Trapped!
	t[135811] = { text = "Delve Story", prSel = "Loosed Loa: Pickup Elixir " }							-- Story: Loosed Loa
	t[135012] = { text = "Open Vendor" } 																-- Zah'Ran
	t[140123] = { text = "Abundantly Bountiful!", prSel = "Dundun Grants Abundance", }					-- Dundun's Abundance 
	local VIEW_GOSSIP_STATE = GetCharacterCacheKey("DundunsAbundancex")									-- Dundun's Abundance Cooldown
	t[140513] = { text = "Grant me some Decor", 	prSel = "Dundun Grants Decor",		when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2", replvl = {2744, "=",80,} }
	t[140495] = { text = "Grant me some Valeera", 	prSel = "Dundun Grants Val Rep",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2", replvl = {2744,"<=",79,} }
	t[140126] = { text = "Grant me some Undercoin",	prSel = "Dundun Grants Undercoin",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt2" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt3" }
	t[140496] = { text = "Grant me some Voidlight",	prSel = "Dundun Grants Voidlight",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt3" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt1" }
	local VIEW_GOSSIP_STATE = GetCharacterCacheKey("Delve:2503")										-- Gear Repair/Companion Supplies
	t[140227] = { text = "<View companion supplies.>", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2" }
	t[122661] = { text = "<View goods and repair gear.>", when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt2" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt1" }
	t[141839] = { text = "<Recite from the Corrosive Codex.>" } 										-- Corrosive Codex								-- Zah'Ran

	t = MAP("DNGN: Den of Nalorakk", {616377,})
	t[135009] = { text = "<Meditate on the sound of the flames.>" }										-- Den of Nalorakk Dungeon  Ethereal Pyre (616377)
	t[135010] = { text = "<Meditate on the sound of the flames.>" }										-- Den of Nalorakk Dungeon  Ethereal Pyre (616428)

	t = MAP("DNGN: Maisara Caverns", {2501,})
	t[136843] = { text = "Please take me to the entrance of Maisara Caverns." }

	t = NPC("Altar of Blessings", { 237653, })
	t[133887] = { text = "<Worship the loa.>" }															-- Blessings of the Loa (93792) Altar of Blessings (237653)

	t = NPC("Assistant Grgl-Grgl", { 250292, })
	t[137485] = { text = "King Mrgl-Mrgl is safe at the top of the temple." }							-- Following Suit (92166) Assistant Grgl-Grgl (250292)

	t = NPC("Box of Scrolls", { 616300,621538,616365, })
	t[137308] = { text = "<Tell the others.>" }															-- Amani Answers (92907) Box of Scrolls (616300)
	t[138044] = { text = "<Tell the others.>" }															-- Amani Answers (92907) Box of Scrolls (621538)
	t[137310] = { text = "<Tell the others.>" }															-- Amani Answers (92907) Box of Scrolls (616365)

	t = NPC("Chel the Chip", { 241928, })
	t.__meta.stopIfQuestAvailable = { 91932, 89507, }													-- First NPCID, Stops Gossip until quest is accepted
	t.__meta.stopIfQuestTurnIn = { 91932, 89507, }														-- First NPCID, Stops Gossip until quest is accepted
	t[134905] = { text = "Let me browse your goods." }													-- Vendor Chel the Chip (241928)

	t = NPC("Daki", { 253604, })
	t[136586] = { text = "Head to Mixer Jamanga, He is making an anti-venom." }							-- Validating the Venom (91405) Daki (253604)

	t = NPC("Dundun", { 251601, })
	t[135092] = { text = "<Learn the ways of Abundance." }												-- The Abundant Awakening (91932) Dundun (251601)

	t = NPC("Eagletender Po'vari", { 241031, })
	t[34833] = { text = "Show me where I can fly." }													

	t = NPC("Eagletender Rhyd", { 254842, })
	t[137198] = { text = "<Deliver the supplies.>" }													-- Shrine, Sealed, Delivered (93433) Eagletender Rhyd (254842)

	t = NPC("Elder Doru", { 236590, })
	t[132579] = { text = "Zul'jan sent me to find you." }												-- Important Amani (86719)       Elder Doru (236590)

	t = NPC("Elder Ren'zen", { 242464, })
	t[133102] = { text = "Do you recognize this letter you sent?" }										-- I Have a Permit (90481) Elder Ren'zen (242464)
	t[133101] = { text = "I will let them know." }														-- I Have a Permit (90481) Elder Ren'zen (242464)

	t = NPC("Elder Shimarra", { 254834, })
	t[137196] = { text = "<Deliver the supplies.>" }													-- Shrine, Sealed, Delivered (93433) Elder Shimarra (254834)

	t = NPC("Elder Thak", { 254830, })
	t[137197] = { text = "<Deliver the supplies.>" }													-- Shrine, Sealed, Delivered (93433) Elder Thak (254830)

	t = NPC("Elder Vu'lona", { 254828, })
	t[137195] = { text = "<Deliver the supplies.>" }													-- Shrine, Sealed, Delivered (93433) Elder Vu'lona (254828)

	t = NPC("Haz'kel", { 256027, })
	t[137297] = { text = "Have you seen Kanza?" }														-- A Quiet Walk Interrupted (93178) Haz'kel (256027)

	t = NPC("Kanza", { 254719, 258014, 258363, })
	t[137771] = { text = "Your mother sent me to take you home.", close = true }						-- Childlike Devotion (93179) Kanza (254719)
	t[137820] = { text = "I'll handle the stingers, Kanza." }											-- Shrine Preparations (93180) Kanza (254719)
	t[137830] = { text = "You'd like me to pick some mushrooms as well?", close = true }				-- Shrine Preparations (93180) Kanza (258014)
	t[137968] = { text = "Let's have a tea party.", close = true }										-- Temple and a Teapot (93181) Kanza (258363)

	t = NPC("Kel'vujo", { 253999, })
	t[137655] = { text = "DH I may be \"blind,\" but I see you intend to betray me." }					-- Amani Honor (93096) Kel'vujo (253999)
	t[137663] = { text = "HN Good luck fighting with your legs frozen to the ground." }					-- Amani Honor (93096) Kel'vujo (253999)
	t[138683] = { text = "MK Your stance displays your traitorous intentions." }						-- Amani Honor (93096) Kel'vujo (253999)

	t = NPC("Kovu", { 257807, })
	t[137451] = { text = "<Tell Kovu to demonstrate his combat...>" }									-- Got No Rhythm (93048) Kovu (257807)

	t = NPC("Kulzi", { 237956, })
	t[134375] = { text = "What would help them to remember?" }											-- Demands Unmet (87267) Kulzi (237956)

	t = NPC("Lady Liadrin", { 260155, })
	t[139857] = { text = "I will meet you at Atal'utek. (Skip conversation)", }							-- The Ties That Bind (95203) Lady Liadrin (26015)

	t = NPC("Lilaju", { 245589, 245664, })
	t[132891] = { text = "<Request lightwood report.>" }												-- Left in the Shadows (86652)   Lilaju (245589)
	t[134139] = { text = "We will, But we need to speak to Nalorakk to do so" }							-- Den of Nalorakk: Waking de Bear (86682) Lilaju (245664)

	t = NPC("Loa Speaker Brek", { 245512, })
	t[134196] = { text = "Where is Jan'alai?" }															-- The Flames Rise Higher (90772) Loa Speaker Brek (245512)

	t = NPC("Loa Speaker Kinduru", { 237301, 244479, 256261, 259705, })
	t[132584] = { text = "It is time to evacuate, Loa Speaker Kinduru" }								-- Important Amani (86719) Loa Speaker Kinduru (237301)
	t[133822] = { text = "I will help Zul'jarra" }														-- Left in the Shadows (86652) Loa Speaker Kinduru (244479)
	t[137365] = { text = "<Give Kinduru the mask.>" }													-- Amani Answers (92907) Loa Speaker Kinduru (256261)
	t[139407] = { text = "<I'll protect you. Go talk to Zul'jan>" }										-- Legacy of the Amani (93011) Loa Speaker Kinduru (259705)

	t = NPC("Loa Speaker Sij'ta", { 246537, })
	t[135825] = { text = "<Give Sij'ta the broken hexlord staff>" }										-- Denial Denied (87317) Loa Speaker Sij'ta (246537)

	t = NPC("Loa Speaker Tobul", { 250068, })
	t[135472] = { text = "How do we speak to Halazzi?" }												-- Halazzi's Guide (92084) Loa Speaker Tobul (250068)

	t = NPC("Maisara Caverns", { 254381, })
	t[136843] = { text = "Please take me to the entrance of Maisara Caverns" }							-- Maisara Caverns () Kul'amara the Fierce (254381)

	t = NPC("Mixer Jamanga", { 247201, 247254, })
	t[134564] = { text = "Can you make an anti-venom from these samples?" }								-- Validating the Venom (91405) Mixer Jamanga (247201)
	t[134622] = { text = "What's going on here?" }														-- Seeking Shadra (91408) Mixer Jamanga (247254)

	t = NPC("Magovu", { 240279, })
	t.__meta.stopIfQuestAvailable = { 92387,92388,97625, }												-- First NPCID, Stops Gossip until quest is accepted
	t.__meta.stopIfQuestTurnIn    = { 92386,93566,94813,97625, }										-- First NPCID, Stops Gossip until quest is accepted
	t[135605] = { text = "Can I see the Renown items you have for sale?" }								-- Vendor () Magovu (240279)

	t = NPC("Namaji", { 240975, })
	t[135138] = { text = "Go with Kagara to the festival", xpop = { which = "GOSSIP_CONFIRM", containsAny = { "Are you sure" }, within = 3, }, }  -- Love Triangle (89233) Namaji (240975)

	t = NPC("Old Koko", { 255185, })
	t[137130] = { text = "Train Me", }																	-- Fishing Trainer () Old Koko (255185)

	t = NPC("Packpeddle of War", { 258213, })
	local VIEW_GOSSIP_STATE = GetCharacterCacheKey("NPC:258213")											-- Gear Repair/Companion Supplies
	t[137866] = { text = "Blessing: Berserker",	prSel = "Next Open Repair Equipment",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt1" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt2" }
	t[137865] = { text = "Repair Equipment.",	prSel = "Next Open Berserker Blessing",	when = function() return GetViewGossipState(VIEW_GOSSIP_STATE) == "Opt2" end, cacheKey = VIEW_GOSSIP_STATE, cacheValue = "Opt1" }

	t = NPC("Ri'kari", { 255907, })
	t[137188] = { text = "<Tell Ri'kari you're ready...>" }												-- The Final Exam (93051)   Ri'kari (255907)

	t = NPC("Shim'dak", { 253037, })
	t[39623] = { text = "Train Me.", prio = 0 }															-- Cooking Trainer  Shim'dak (253037)
	t[39624] = { text = "Let me browse your ...", prio = 5, print = "MidnightCooking" }					-- Cooking Trainer  Shim'dak (253037)

	t = NPC("Tak'lejo", { 244562, })
	t[135286] = { text = "Where are the shamans?" }														-- Left in the Shadows (86652)   Tak'lejo (244562)

	t = NPC("Tavikko", { 240274, })
	t.__meta.stopIfQuestTurnIn = { 93409, }												-- First NPCID, Stops Gossip until quest is accepted
   	t[132700] = { text = "Vendor", prSel = "Opening Vendor, Shift+Click NPC to bind Hearth", prio = -5 }
   	t[132699] = { text = "HOLD SHIFT TO BIND HEARTHSTONE MANUALLY", xpop = { which = "GOSSIP_CONFIRM", containsAll = { "do you want to make", "your new home" }, within = 3, }, prio = -10, noAuto = true }

	t = NPC("Torundo the Grizzled", { 236591, })
	t[132582] = { text = "Zul'jan sent me to find you." }												-- Important Amani (86719)       Torundo the Grizzled (236591)

	t = NPC("Vun'zarah", { 244591, })
	t[134081] = { text = "Do you know anything that will help us speak to Jan'alai?" }					-- Coals of a Dead Loa (86661) Vun'zarah (244591)
	t[134561] = { text = "Halazzi has sent me to find a venom expert, Do you know of one?" }			-- Validating the Venom (91405) Vun'zarah (244591)

	t = NPC("Warlord Akutu", { 238063, })
	t[134247] = { text = "Sij'ta said this will help you." }											-- Curse Cleanse (87254) Warlord Akutu (238063)

	t = NPC("Witherbark Visitor", { 242392, })
	t[133188] = { text = "Tell me a Witherbark story." }												-- A Witherbark Story (90483) Witherbark Visitor (242392)

	t = NPC("Zul'jan", { 245646, 253806, 256643, })
	t[134133] = { text = "Are you okay, Zul'jan" }														-- Broken Bridges (91062) Zul'jan (245646)
	t[138427] = { text = "<Tell Zul'jan you'd like to enter...", qil = 92954 }							-- Maisara Caverns: Master of Souls (92954) Zul'jan (253806)
	t[138526] = { text = "We are ready, Go ahead Zul'jan" }												-- Legend of the Amani (93011) Zul'jan (256643)

	t = NPC("Zul'jarra", { 236659, 240215, 240216, 253980, 241306, 246409, 253848, 255269, 259255, })
	t[138031] = { text = "<Skip the forest times meeting.>" }											-- Isolation (86723) Zul'jarra (236659)
	t[134140] = { text = "<Enter the Den of Nalorakk with Zul'jarra>" }									-- Den of Nalorakk: Unforgiven (91958) Zul'jarra (240215)
	t[138171] = { text = "What is next?" }																-- Den of Nalorakk: Unforgiven (91958) Zul'jarra (240215)
	t[132827] = { text = "Is there nothing we can do?" }												-- Hash'ey Away (86683) Zul'jarra (240216)
	t[135208] = { text = "I am ready to battle Mor'duun" }												-- Blade Shattered (86692) Zul'jarra (253980)
	t[134131] = { text = "<Start the celebration.>" }													-- De Legend of de Hash'ey (86693) Zul'jarra (241306)
	t[136468] = { text = "<Leave Nalorakk's Den.>" }													-- Den of Nalorakk Dungeon  Zul'jarra (246409)
	t[137417] = { text = "<Return the entire story to Zul'jarra.>" }									-- Dead End (93012) Zul'jarra (253848)
	t[138570] = { text = "The civilians are gone." }													-- Serving the Serpent's Head (93265) Zul'jarra (255269)
	t[139180] = { text = "<Let Zul'jarra know you are ready.>" }										-- Down With the Skies (92920) Zul'jarra (259255)

	t = NPC("Zungam's Anvil", { 255504, })
	t[137204] = { text = "<Repair Equipment.>" }														-- Repair () Zungam's Anvil (245646)

	t = NPC("Quest: Crab Clues", { 612366, 259329, })
	t[137687] = { text = "Take note of this for Kahanea." }												-- Crab Clues (93258) Suspicious Debris (612366)
	t[137685] = { text = "Take note of this for Kahanea." }												-- Crab Clues (93258) Crawler Corpse (259329)

	t = NPC("Quest: Following Suit", { 617497, 617500, })
	t[137476] = { text = "<Collect the knapsack.>" }													-- Following Suit (92166) Out of Place Knapsack (617497)
	t[137477] = { text = "<Collect the papers.>" }														-- Following Suit (92166) Scattered Papers (617500)

