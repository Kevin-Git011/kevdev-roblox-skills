-- Number / time formatting shared by server billboards and client UI.
local Format = {}

local SUFFIXES = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc" }
-- past decillion (1e33): Ud, Dd, Td ... Nod (1e60), Vg (1e63), UVg ... NoVg (1e90), Tg (1e93), UTg, DTg (1e99)
do
	local units = { "U", "D", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No" }
	for _, u in ipairs(units) do
		table.insert(SUFFIXES, u .. "d")
	end
	table.insert(SUFFIXES, "Vg")
	for _, u in ipairs(units) do
		table.insert(SUFFIXES, u .. "Vg")
	end
	table.insert(SUFFIXES, "Tg")
	table.insert(SUFFIXES, "UTg")
	table.insert(SUFFIXES, "DTg")
end

Format.SUFFIXES = SUFFIXES -- (index i = 1000^(i-1))

-- "5Qad" / "2.5m" / "1e50" / "1,000" -> number (nil if it can't be read). Suffixes ignore case.
function Format.parse(s)
	if type(s) == "number" then
		return s
	end
	if type(s) ~= "string" then
		return nil
	end
	s = s:gsub("[,%s_]", "")
	local n = tonumber(s)
	if n then
		return n
	end
	local num, suf = s:match("^(%-?[%d%.]+)(%a+)$")
	num = tonumber(num)
	if not num then
		return nil
	end
	suf = suf:lower()
	for i, x in ipairs(SUFFIXES) do
		if x ~= "" and x:lower() == suf then
			return num * 1000 ^ (i - 1)
		end
	end
	return nil
end

-- 1234 -> "1.2K", 15000000 -> "15M", 999 -> "999"
function Format.short(n)
	n = tonumber(n) or 0
	local sign = n < 0 and "-" or ""
	n = math.abs(n)
	if n < 1000 then
		if n == math.floor(n) then
			return sign .. tostring(n)
		end
		return sign .. string.format("%.1f", n):gsub("%.0$", "")
	end
	if n >= 1e102 then
		-- past the last suffix (DTg): 1.2e105
		local e = math.floor(math.log10(n) + 1e-9)
		local m = math.floor(n / 10 ^ e * 10 + 1e-6) / 10
		if m >= 10 then
			m, e = m / 10, e + 1
		end
		return sign .. (string.format("%.1fe%d", m, e):gsub("%.0e", "e"))
	end
	local i = 1
	while n >= 999.999999 and i < #SUFFIXES do -- (tiny margin: 1e60 / 1000^19 lands a hair under 1000)
		n /= 1000
		i += 1
	end
	n = math.max(n, 1) -- (and then it would show 0.9)
	local s
	if n >= 100 then
		s = string.format("%d", math.floor(n))
	else
		s = string.format("%.1f", math.floor(n * 10) / 10):gsub("%.0$", "")
	end
	return sign .. s .. SUFFIXES[i]
end

-- 1234567 -> "1,234,567". Huge numbers (1 quadrillion+) switch to short form (tostring would give "1e+19").
function Format.comma(n)
	n = tonumber(n) or 0
	if math.abs(n) >= 1e15 then
		return Format.short(n)
	end
	local s = string.format("%.0f", math.floor(n))
	local sign = ""
	if s:sub(1, 1) == "-" then
		sign, s = "-", s:sub(2)
	end
	return sign .. s:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
end

-- 75 -> "1:15", 7.5 -> "7.5s", 300 -> "5:00"
function Format.time(sec)
	sec = math.max(0, sec)
	if sec < 60 then
		if sec == math.floor(sec) then
			return string.format("%ds", sec)
		end
		return string.format("%.1fs", sec)
	end
	sec = math.floor(sec + 0.5)
	local h = math.floor(sec / 3600)
	local m = math.floor(sec % 3600 / 60)
	local s = sec % 60
	if h > 0 then
		return string.format("%d:%02d:%02d", h, m, s)
	end
	return string.format("%d:%02d", m, s)
end

-- 0.25 -> "+25%"
function Format.pct(x)
	local v = math.floor(x * 1000 + 0.5) / 10
	if v == math.floor(v) then
		return string.format("+%d%%", v)
	end
	return string.format("+%.1f%%", v)
end

return Format
