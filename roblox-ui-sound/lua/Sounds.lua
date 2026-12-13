-- Sound effects + background music (client only).
-- Sounds.play(name, { pitch, volume, at = Vector3 }) plays a one-shot effect.
-- Music: an upbeat playlist on the surface, a low rumble ambience while you're deep in a mine.
-- Volumes follow Settings.MusicVolume / Settings.SfxVolume (0..1).
-- Most IDs are Roblox-licensed Pro Sound Effects / APM Music; swap any of them here.
local Debris = game:GetService("Debris")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Settings = require(script.Parent.Settings)

local Sounds = {}

local function id(n)
	return "rbxassetid://" .. n
end

Sounds.Library = {
	-- (Update 2 prompt 3: every sound here is Roblox-licensed: Pro Sound Effects / APM Music / DistroKid official.
	-- The old user-uploaded click / pop / hover / error / sparkle / coin / register sounds were replaced.)
	Click = { id = id(9119717523), volume = 0.45, pitch = 1.15 }, -- Switch Click Toggle Button 2 (PSE)
	Pop = { id = id(9112872058), volume = 0.5, pitch = 1.2, region = { 0, 0.45 } }, -- Small Bubbles Float Up Pop 3 (PSE)
	Hover = { id = id(9120300134), volume = 0.22, pitch = 1.35, region = { 0, 0.18 } }, -- Typewriter Key 2 (PSE)
	Error = { id = id(9119717523), volume = 0.6, pitch = 0.55 }, -- low dull click (+ the menu shakes)
	DigSoft = { id = id(9114083746), volume = 0.55 }, -- dirt thrown from a shovel
	DigHard = { id = id(9116651688), volume = 0.35 }, -- metal on stone
	Break = { id = id(9119050772), volume = 0.45 }, -- crackling rock
	BreakHeavy = { id = id(9118587493), volume = 0.5 },
	Egg = { id = id(9113959343), volume = 0.9 }, -- egg shell crack
	Sparkle = { id = id(9113649171), volume = 0.45, pitch = 1.6 }, -- Button Click And Ring 1 (PSE), pitched up = bright ring
	Coin = { id = id(9113849583), volume = 0.3, pitch = 1.3, region = { 0, 0.6 } }, -- Coin Throws 2 (PSE), short
	Coins = { id = id(9113849583), volume = 0.7 }, -- pile of coins
	Sell = { id = id(9113728042), volume = 0.6 }, -- Cash Register 1 (PSE)
	Purchase = { id = id(9113728042), volume = 0.6, pitch = 1.1 },
	Jackpot = { id = id(1840076509), volume = 0.8 }, -- "Through the Roof" sting
	Drumroll = { id = id(9042819052), volume = 0.55, region = { 0.7, 60 } }, -- skip the quiet lead-in (crate opening stops it at the pop)
	Reveal = { id = id(9045808811), volume = 0.7 },
	RevealRare = { id = id(9045119921), volume = 0.8 },
	Rebirth = { id = id(115475565309914), volume = 0.8 },
	Reward = { id = id(1840076509), volume = 0.7 },
	Detect = { id = id(9113649171), volume = 0.3, pitch = 1.9 },
	Whoosh = { id = id(9120713942), volume = 0.5 }, -- teleports / travel buttons
	Splash = { id = id(9125703162), volume = 0.8 }, -- dolphins, water
	Seagull = { id = id(9118858259), volume = 0.45 },
	Crit = { id = id(9118587493), volume = 0.8, pitch = 0.65 }, -- Critical Hits upgrade
	Instant = { id = id(9119050772), volume = 0.8, pitch = 1.5 }, -- Instant Break upgrade
	LevelUp = { id = id(9045808811), volume = 0.6, pitch = 1.25 }, -- bought an upgrade
	Lucky = { id = id(1840076509), volume = 0.9, pitch = 1.1 }, -- Lucky Block jackpot
	-- Update 2 prompt 3 (all Pro Sound Effects, Roblox-licensed)
	DigSnow = { id = id(9119317907), volume = 0.45, region = { 0, 0.6 } }, -- snow shovel stick-in
	BreakSnow = { id = id(9125964822), volume = 0.4, region = { 0, 1.2 } }, -- snow falls into powder
	DigIce = { id = id(9126274134), volume = 0.4, pitch = 1.2 }, -- paddle into icy snow
	BreakIce = { id = id(9116938119), volume = 0.22, pitch = 1.35, region = { 0, 1.2 } }, -- glassy shatter
	IceCreak = { id = id(9125405388), volume = 0.3, pitch = 0.5 }, -- slow wood-creak pitched down = ice groan
	EggFind = { id = id(9113959343), volume = 0.6, pitch = 1.15 }, -- Rare/Epic eggs: a lighter crack + sparkle
}
-- small random pitch so sounds heard 1000x don't get grating
local VARY = { Click = 0.04, Pop = 0.06, Hover = 0.05, DigSoft = 0.07, DigHard = 0.07, Break = 0.07, BreakHeavy = 0.06,
	DigSnow = 0.08, BreakSnow = 0.07, DigIce = 0.07, BreakIce = 0.08, Coin = 0.08, Egg = 0.04, EggFind = 0.05 }

Sounds.Music = {
	Surface = { id(1836692809), id(1838941715), id(1840383905), id(1843256844) },
	Mine = id(9112795463), -- deep hollow rumble (ambience)
	-- Brainrot Beach: ukulele / island tracks + a quiet surf loop underneath
	Beach = { id(9039994116), id(119832417599435), id(103272095390233), id(138476391947632) },
	Waves = id(9126201576),
	-- Crystal Caves: dreamy, magical ambient tracks (swap freely)
	Cave = { id(86155858001498), id(1837500963) }, -- "Crystal Drift Bloom", "Fairy Dream" (APM)
	CAVE_VOLUME = 0.32,
	-- Alpine Peaks: airy, open tracks + distant mountain birds underneath (swap freely)
	Mountain = { id(90516600303189), id(9043591725), id(70881741938760) }, -- "Windy Path", "Morning Paper" (APM), "Sunrise Symphony"
	MountainBed = id(9112832297), -- Mountain Birds (Pro Sound Effects), loop
	-- Wildwood Valley: calm forest piano + birdsong underneath
	Forest = { id(106214074827775), id(122359618860415) }, -- "Peaceful Forest Piano", "Awakening Forest"
	ForestBed = id(9113444532), -- Birds Peaceful (Pro Sound Effects), loop
	-- Frostpine Village: winter tracks + cold wind; Aurora Glacier: dreamy aurora track + arctic howl (APM / PSE)
	Snow = { id(9046740461), id(1838091800) }, -- "Winter Holidays", "Winter Sunshine" (APM)
	SnowBed = id(9118747853), -- Rumble Ambience Interior Wind (semi-arctic howl), Pro Sound Effects, loop
	Glacier = { id(1841460294), id(1838091800) }, -- "Celestial Aurora", "Winter Sunshine" (APM)
	GlacierBed = id(9118747525), -- same family of arctic howl, Pro Sound Effects, loop
	DeepBed = id(9114795437), -- Ominous Underwater (Water - Underwater), Pro Sound Effects
	DEEP_BED_VOLUME = 0.18,
	ZONE_VOLUME = 0.3,
	BED_VOLUME = 0.25,
	SURFACE_VOLUME = 0.28,
	MINE_VOLUME = 0.35,
	WAVES_VOLUME = 0.22,
}

local sfxGroup, musicGroup, ambGroup

local function groups()
	if sfxGroup then
		return
	end
	sfxGroup = Instance.new("SoundGroup")
	sfxGroup.Name = "SFX"
	sfxGroup.Parent = SoundService
	musicGroup = Instance.new("SoundGroup")
	musicGroup.Name = "Music"
	musicGroup.Parent = SoundService
	ambGroup = Instance.new("SoundGroup") -- waves / wind / birds / mine rumble beds
	ambGroup.Name = "Ambience"
	ambGroup.Parent = SoundService
end

local function applyVolumes()
	groups()
	sfxGroup.Volume = Settings.SfxVolume or 1
	musicGroup.Volume = Settings.MusicVolume or 1
	ambGroup.Volume = Settings.AmbienceVolume or 1
end

local last = {} -- name -> os.clock(), stops the same effect stacking 30x in one frame

-- every failed action (can't afford, locked, full...) plays "Error": the open menu also gives a quick shake
local shaking = {}
local function shakePanel()
	local ok, UI = pcall(require, script.Parent.UI)
	local panel = ok and UI.currentPanel and UI.currentPanel()
	if not panel or shaking[panel] then
		return
	end
	shaking[panel] = true
	local home = panel.Position
	task.spawn(function()
		for _, dx in ipairs({ 14, -12, 9, -6, 3, 0 }) do
			panel.Position = home + UDim2.fromOffset(dx, 0)
			task.wait(0.035)
		end
		panel.Position = home
		shaking[panel] = nil
	end)
end

function Sounds.play(name, opts)
	local def = Sounds.Library[name]
	if not def or (Settings.SfxVolume or 1) <= 0 then
		return
	end
	local now = os.clock()
	if now - (last[name] or 0) < 0.04 then
		return
	end
	last[name] = now
	if name == "Error" then
		shakePanel()
	end
	groups()
	opts = opts or {}
	local s = Instance.new("Sound")
	s.SoundId = def.id
	s.Volume = (def.volume or 0.5) * (opts.volume or 1)
	local vary = VARY[name]
	s.PlaybackSpeed = (def.pitch or 1) * (opts.pitch or 1) * (vary and (1 + (math.random() * 2 - 1) * vary) or 1)
	s.SoundGroup = sfxGroup
	if def.region then -- only play part of the file (seconds)
		s.PlaybackRegionsEnabled = true
		s.PlaybackRegion = NumberRange.new(def.region[1], def.region[2])
	end
	if opts.at then
		local a = Instance.new("Attachment")
		a.WorldPosition = opts.at
		a.Parent = workspace.Terrain
		s.RollOffMinDistance = 10
		s.RollOffMaxDistance = 120
		s.Parent = a
		Debris:AddItem(a, 8)
	else
		s.Parent = SoundService
		Debris:AddItem(s, 8)
	end
	s:Play()
	return s
end

-- Music -----------------------------------------------------------------

local surface, mine, beach, waves, cave, deepBed
local inMine = false
local onBeach = false
local onDeep = false -- the Deep Ocean always plays the (dark) mine ambience
local onCave = false -- the Crystal Caves have their own playlist (everything else stays quiet there)
local zone = nil -- "Mountain" / "Forest": that map's own playlist + ambience bed (Sounds.setZone)
local zoneMusic, zoneBeds = {}, {}

-- crossfade; a track faded to 0 pauses (saves mobile CPU) and resumes where it was when faded back in
local function fade(sound, to, t)
	if not sound then
		return
	end
	if to > 0 and not sound.IsPlaying then
		if sound.TimePosition > 0 then
			sound:Resume()
		else
			sound:Play()
		end
	end
	local tw = TweenService:Create(sound, TweenInfo.new(t or 1.5), { Volume = to })
	tw.Completed:Connect(function(state)
		if state == Enum.PlaybackState.Completed and to <= 0 and sound.Volume <= 0.001 then
			sound:Pause()
		end
	end)
	tw:Play()
end

-- the music for where you are (desert playlist or beach playlist)
local function current()
	return onBeach and beach or surface
end

function Sounds.setUnderground(on)
	if onCave or zone then
		return -- the cave / peaks / valley playlists play everywhere there (mines included)
	end
	on = on or onDeep
	if on == inMine or not surface then
		return
	end
	inMine = on
	if on then
		fade(current(), 0)
		fade(waves, 0)
		mine.Volume = 0
		if not mine.IsPlaying then
			mine:Play()
		end
		fade(mine, Sounds.Music.MINE_VOLUME)
	else
		fade(mine, 0)
		fade(current(), Sounds.Music.SURFACE_VOLUME)
		if onBeach then
			fade(waves, Sounds.Music.WAVES_VOLUME)
		end
	end
end

-- On the Deep Ocean map (called by DeepAmbience): mine ambience instead of the surface playlists.
function Sounds.setDeep(on)
	if on == onDeep then
		return
	end
	onDeep = on
	fade(deepBed, on and Sounds.Music.DEEP_BED_VOLUME or 0, 2)
	Sounds.setUnderground(on)
end

-- In the Crystal Caves (called by CaveAmbience): crossfade to the cave playlist, and back when you leave.
function Sounds.setCave(on)
	if on == onCave or not surface then
		return
	end
	if on then
		onCave = true
		fade(current(), 0, 2)
		fade(waves, 0, 2)
		fade(mine, 0, 2)
		if not cave.IsPlaying then
			cave:Play()
		end
		fade(cave, Sounds.Music.CAVE_VOLUME, 2)
		inMine = true -- (keeps the surface playlists muted)
	else
		onCave = false
		fade(cave, 0, 2)
		-- back to whatever this place should play (the deep ocean's ambience or the surface playlist)
		inMine = not onDeep
		Sounds.setUnderground(onDeep)
	end
end

-- On the Alpine Peaks / in Wildwood Valley (called by MountainAmbience / ForestAmbience): crossfade to that
-- map's playlist + ambience bed. name = nil when leaving that map (only if it's still the current zone).
function Sounds.setZone(name, leaving)
	if not surface then
		return
	end
	if leaving then
		if zone ~= leaving then
			return -- another zone already took over
		end
		name = nil
	end
	if name == zone then
		return
	end
	if zone then
		fade(zoneMusic[zone], 0, 2)
		fade(zoneBeds[zone], 0, 2)
	end
	zone = name
	if name and zoneMusic[name] then
		fade(current(), 0, 2)
		fade(waves, 0, 2)
		fade(mine, 0, 2)
		fade(cave, 0, 2)
		for _, s in ipairs({ zoneMusic[name], zoneBeds[name] }) do
			if not s.IsPlaying then
				s:Play()
			end
		end
		fade(zoneMusic[name], Sounds.Music.ZONE_VOLUME, 2)
		fade(zoneBeds[name], Sounds.Music.BED_VOLUME, 2)
		inMine = true -- (keeps the surface playlists muted)
	elseif not onCave then
		inMine = not onDeep
		Sounds.setUnderground(onDeep)
	end
end

-- Crossfades between the desert and beach playlists (+ the surf loop). Called by BeachAmbience.
function Sounds.setBeach(on)
	if on == onBeach or not surface then
		return
	end
	local old = current()
	onBeach = on
	local new = current()
	if inMine then
		return -- the mine ambience keeps playing; the right playlist comes back when you surface
	end
	fade(old, 0, 2)
	fade(new, Sounds.Music.SURFACE_VOLUME, 2)
	if on and not waves.IsPlaying then
		waves:Play()
	end
	fade(waves, on and Sounds.Music.WAVES_VOLUME or 0, 2)
end

local function startMusic()
	groups()
	surface = Instance.new("Sound")
	surface.Name = "SurfaceMusic"
	surface.Volume = Sounds.Music.SURFACE_VOLUME
	surface.SoundGroup = musicGroup
	surface.Parent = SoundService
	local list = Sounds.Music.Surface
	local i = math.random(1, #list)
	local function nextTrack()
		i = i % #list + 1
		surface.SoundId = list[i]
		surface.TimePosition = 0
		surface:Play()
	end
	surface.Ended:Connect(nextTrack)
	nextTrack()
	-- beach playlist runs silently until you're on the beach
	beach = Instance.new("Sound")
	beach.Name = "BeachMusic"
	beach.Volume = 0
	beach.SoundGroup = musicGroup
	beach.Parent = SoundService
	local blist = Sounds.Music.Beach
	local bi = math.random(1, #blist)
	local function nextBeach()
		bi = bi % #blist + 1
		beach.SoundId = blist[bi]
		beach.TimePosition = 0
		beach:Play()
	end
	beach.Ended:Connect(nextBeach)
	beach.SoundId = blist[bi] -- (silent + paused until you reach the beach; fade() starts it)
	waves = Instance.new("Sound")
	waves.Name = "Waves"
	waves.SoundId = Sounds.Music.Waves
	waves.Looped = true
	waves.Volume = 0
	waves.SoundGroup = ambGroup
	waves.Parent = SoundService
	-- cave playlist runs silently until you're in the Crystal Caves
	cave = Instance.new("Sound")
	cave.Name = "CaveMusic"
	cave.Volume = 0
	cave.SoundGroup = musicGroup
	cave.Parent = SoundService
	local clist = Sounds.Music.Cave
	local ci = math.random(1, #clist)
	cave.SoundId = clist[ci]
	cave.Ended:Connect(function()
		ci = ci % #clist + 1
		cave.SoundId = clist[ci]
		cave.TimePosition = 0
		cave:Play()
	end)
	-- Alpine Peaks + Wildwood Valley playlists and ambience beds (silent until you're there)
	for _, name in ipairs({ "Mountain", "Forest", "Snow", "Glacier" }) do
		local s = Instance.new("Sound")
		s.Name = name .. "Music"
		s.Volume = 0
		s.SoundGroup = musicGroup
		s.Parent = SoundService
		local list = Sounds.Music[name]
		local k = math.random(1, #list)
		s.SoundId = list[k]
		s.Ended:Connect(function()
			k = k % #list + 1
			s.SoundId = list[k]
			s.TimePosition = 0
			s:Play()
		end)
		zoneMusic[name] = s
		local bed = Instance.new("Sound")
		bed.Name = name .. "Bed"
		bed.SoundId = Sounds.Music[name .. "Bed"]
		bed.Looped = true
		bed.Volume = 0
		bed.SoundGroup = ambGroup
		bed.Parent = SoundService
		zoneBeds[name] = bed
	end
	mine = Instance.new("Sound")
	mine.Name = "MineAmbience"
	mine.SoundId = Sounds.Music.Mine
	mine.Looped = true
	mine.Volume = 0
	mine.SoundGroup = ambGroup
	mine.Parent = SoundService
	-- Deep Ocean: an underwater bed under the mine rumble
	deepBed = Instance.new("Sound")
	deepBed.Name = "DeepBed"
	deepBed.SoundId = Sounds.Music.DeepBed
	deepBed.Looped = true
	deepBed.Volume = 0
	deepBed.SoundGroup = ambGroup
	deepBed.Parent = SoundService
	-- Aurora Glacier: the ice groans now and then
	task.spawn(function()
		while true do
			task.wait(math.random(9, 22))
			if zone == "Glacier" then
				Sounds.play("IceCreak", { pitch = 0.85 + math.random() * 0.3, volume = 0.6 + math.random() * 0.4 })
			end
		end
	end)
end

function Sounds.init()
	applyVolumes()
	Settings.Changed.Event:Connect(function(key)
		if key == "SfxVolume" or key == "MusicVolume" then
			applyVolumes()
		end
	end)
	startMusic()

	-- pop on every proximity prompt (shop, sell stand, incubators, slots, ...)
	game:GetService("ProximityPromptService").PromptTriggered:Connect(function()
		Sounds.play("Pop")
	end)
	-- pop on any button that doesn't already click (UI.button ones have a PressScale + click)
	local pg = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
	-- (plain buttons also get the hover tick + bouncy grow)
	local TS = game:GetService("TweenService")
	local function hook(b)
		if b:IsA("GuiButton") then
			b.Activated:Connect(function()
				if not b:FindFirstChild("PressScale") then
					Sounds.play("Pop")
				end
			end)
			task.defer(function()
				if b:FindFirstChild("PressScale") or b:FindFirstChildOfClass("UIScale") then
					return -- UI.button handles its own hover; don't fight another scale
				end
				local s = Instance.new("UIScale")
				s.Name = "HoverScale"
				s.Parent = b
				b.MouseEnter:Connect(function()
					TS:Create(s, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.06 }):Play()
					Sounds.play("Hover")
				end)
				b.MouseLeave:Connect(function()
					TS:Create(s, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
				end)
			end)
		end
	end
	for _, d in ipairs(pg:GetDescendants()) do
		hook(d)
	end
	pg.DescendantAdded:Connect(hook)
end

return Sounds
