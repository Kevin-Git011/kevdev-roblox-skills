-- Local (per-device) settings. Not saved yet.
local Settings = {
	DamageNumbers = true,
	HealthBars = true,
	BreakEffects = true,
	HoverOutline = true,
	EggPopups = true, -- "+1 Egg!" / Treasure / Double egg / "X dug up a ... egg" / mineral messages while digging
	CoinPopups = true, -- "+123 💰" floating above broken blocks
	Titles = true, -- Whirlpool titles floating over players' heads (HideUI hides them too)
	Boosts = true, -- potion + fruit boost pictures in the bottom-left corner
	Auras = true, -- crate auras on characters (SettingsPanel hides them when off)
	MusicVolume = 1, -- 0..1
	SfxVolume = 1,
	AmbienceVolume = 1, -- waves / wind / birds / mine rumble
}

Settings.Changed = Instance.new("BindableEvent")

function Settings.set(key, value)
	Settings[key] = value
	Settings.Changed:Fire(key, value)
end

return Settings
