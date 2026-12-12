--!strict
-- Number and time formatting. ReplicatedStorage/Shared/Util/Format
local Format = {}

local SUFFIXES = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc" }

-- 1234 -> "1.23K", 12345678 -> "12.3M"
function Format.abbreviate(n: number): string
	if n ~= n then
		return "0"
	end
	local negative = n < 0
	n = math.abs(n)
	if n < 1000 then
		local s = tostring(math.floor(n))
		return negative and "-" .. s or s
	end
	local tier = math.min(#SUFFIXES - 1, math.floor(math.log10(n) / 3))
	local scaled = n / 10 ^ (tier * 3)
	local digits = scaled >= 100 and 0 or (scaled >= 10 and 1 or 2)
	local text = string.format(`%.{digits}f`, math.floor(scaled * 10 ^ digits) / 10 ^ digits)
	if text:find(".", 1, true) then -- only trim zeros after a decimal point ("100" must stay "100")
		text = (text:gsub("0+$", ""))
		text = (text:gsub("%.$", ""))
	end
	return (negative and "-" or "") .. text .. SUFFIXES[tier + 1]
end

-- 1234567 -> "1,234,567"
function Format.commas(n: number): string
	local s = tostring(math.floor(n))
	local formatted, count
	repeat
		formatted, count = s:gsub("^(-?%d+)(%d%d%d)", "%1,%2")
		s = formatted
	until count == 0
	return s
end

-- 3725 -> "1:02:05", 65 -> "1:05"
function Format.time(seconds: number): string
	seconds = math.max(0, math.floor(seconds))
	local h = seconds // 3600
	local m = (seconds % 3600) // 60
	local s = seconds % 60
	if h > 0 then
		return string.format("%d:%02d:%02d", h, m, s)
	end
	return string.format("%d:%02d", m, s)
end

return Format
