-- 2D UI icons (glossy cartoon style, made 2026-11-18 as AI sprite sheets in the Figma file "Mine for Eggs - UI Style",
-- cut out with scripts/slice_sheets.py. Potions/fruits by item id.
local I = {
	-- potions (each tier has its own bottle shape)
	CoinsPotion1 = "rbxassetid://77216390235750",
	LuckPotion1 = "rbxassetid://130868003372301",
	StrengthPotion1 = "rbxassetid://115193607120953",
	BreakPotion1 = "rbxassetid://84834023707274",
	CoinsPotion2 = "rbxassetid://80063584941335",
	LuckPotion2 = "rbxassetid://77123028471647",
	StrengthPotion2 = "rbxassetid://119191096798627",
	BreakPotion2 = "rbxassetid://128958021809863",
	HatchBoost = "rbxassetid://128167026697481",
	-- fruits
	Raspberry = "rbxassetid://90917469486550",
	Orange = "rbxassetid://124086468395441",
	Lemon = "rbxassetid://131984810367918",
	Apple = "rbxassetid://99602836821536",
	GoldFruit = "rbxassetid://126093309731892",
	RainbowFruit = "rbxassetid://84197230459898",
	-- currency
	Coin = "rbxassetid://114380720161445",
	Gem = "rbxassetid://90367027432933",
	Cash = "rbxassetid://107157282121959",
	-- menu buttons
	Eggs = "rbxassetid://84203525420401",
	Brainrots = "rbxassetid://129652899084980",
	Stats = "rbxassetid://106937960096752",
	Items = "rbxassetid://134011488775300",
	Gift = "rbxassetid://110066714836799",
	Trophy = "rbxassetid://103955184263288",
	Book = "rbxassetid://131022965601646",
	Tools = "rbxassetid://104854067759439",
	Rebirth = "rbxassetid://71058445715045",
	-- holographic "tech" icons for the upgrade tree (one per kind of upgrade)
	UpgPower = "rbxassetid://89400627699282",
	UpgSpeed = "rbxassetid://129105090917762",
	UpgLuck = "rbxassetid://135814498405966",
	UpgCoins = "rbxassetid://138860486541834",
	UpgGems = "rbxassetid://107802754103004",
	UpgHatch = "rbxassetid://96913538190989",
	UpgEgg = "rbxassetid://79386424471193",
	UpgWalk = "rbxassetid://113628657572150",
	UpgJump = "rbxassetid://77947069839372",
	UpgOffline = "rbxassetid://77020243008801",
	UpgRebirth = "rbxassetid://116662591611031",
	UpgCrit = "rbxassetid://74063447175256",
	UpgStorage = "rbxassetid://128536099833346",
	UpgLoot = "rbxassetid://116370314432649",
	UpgFinder = "rbxassetid://76523142604354",
	UpgNature = "rbxassetid://97982241296160",
	UpgOcean = "rbxassetid://92411845199349",
	UpgSpecial = "rbxassetid://101643818501715",
}

-- upgrade node emoji (UpgradeConfig icon) -> tech icon
local BY_EMOJI = {
	UpgPower = { "💪", "🗿", "🌳", "🦈", "🦑", "🦣", "🔮", "🧊", "⚒️" },
	UpgSpeed = { "⚡", "🔨" },
	UpgLuck = { "🍀", "🎲", "🌌", "🌈", "🎰" },
	UpgCoins = { "💰", "☀️" },
	UpgGems = { "💎", "💚" },
	UpgHatch = { "⏱️", "⏳" },
	UpgEgg = { "🥚", "🐣" },
	UpgWalk = { "👟", "🥾", "🦶", "🏄", "🦌", "🧗", "⛰️", "❄️" },
	UpgJump = { "🐇", "🐐", "🐧", "🐿️", "🎈" },
	UpgOffline = { "🌙", "😴" },
	UpgRebirth = { "🔄" },
	UpgCrit = { "💥", "⚔️" },
	UpgStorage = { "🎒", "👝", "🧺" },
	UpgLoot = { "🎁", "🗺️" },
	UpgFinder = { "⛏️", "🔎", "🪨" },
	UpgNature = { "🌱", "🌿", "🍎", "🥤", "🧃", "🪓" },
	UpgOcean = { "🐙", "🤿", "🦪", "⚓", "🌊", "🌀", "🛡️" },
}
local lookup = {}
for key, list in pairs(BY_EMOJI) do
	for _, e in ipairs(list) do
		lookup[e] = key
	end
end
-- image for an upgrade node's emoji (anything unmapped = the sparkle "special" icon)
function I.upgrade(emoji)
	return I[lookup[emoji] or "UpgSpecial"]
end

return I
