-- CheckLog.lua: đọc log FishingMaster và tạo báo cáo ngắn (cùng định dạng với check_log.py)
-- Cách dùng: chạy file này trong executor (sau khi đã chạy FishingMaster một lúc).
-- Kết quả: copy vào clipboard, lưu ở Avenoric/Configs/FishingMaster/<tên>_Report.txt, và in ra console (F9).
-- Định dạng log: "YYYY-MM-DD HH:MM:SS | nội dung[ xN]"  (xN = dòng lặp, " <- " = xuống dòng)

local lp = game:GetService("Players").LocalPlayer
local dir = "Avenoric/Configs/FishingMaster/"
local path = dir .. lp.Name .. "_Log.txt"
local GAP = 120
local MAX_ENTRIES = 30000

local okr, raw = pcall(readfile, path)
if not okr or type(raw) ~= "string" then
	warn("[CheckLog] Không đọc được log: " .. path)
	return
end

-- 1. Đọc log
local entries = {}
for line in raw:gmatch("[^\r\n]+") do
	local ts, msg = line:match("^(%d%d%d%d%-%d%d%-%d%d %d%d:%d%d:%d%d) | (.*)$")
	if ts then
		local base, cnt = msg:match("^(.-) x(%d+)$")
		local n = 1
		if base then
			msg, n = base, tonumber(cnt) or 1
		end
		entries[#entries + 1] = {ts = ts, msg = msg, n = n}
	elseif #entries > 0 then
		entries[#entries].msg = entries[#entries].msg .. " <- " .. line
	end
end
if #entries > MAX_ENTRIES then
	local t = {}
	for i = #entries - MAX_ENTRIES + 1, #entries do
		t[#t + 1] = entries[i]
	end
	entries = t
end
if #entries == 0 then
	warn("[CheckLog] Log rỗng: " .. path)
	return
end

-- 2. Tiện ích
local function bump(t, k, n)
	t[k] = (t[k] or 0) + (n or 1)
end

local function top(t, limit)
	local arr = {}
	for k, v in t do
		arr[#arr + 1] = {k, v}
	end
	table.sort(arr, function(a, b)
		if a[2] ~= b[2] then
			return a[2] > b[2]
		end
		return a[1] < b[1]
	end)
	local out = {}
	for i = 1, math.min(#arr, limit) do
		out[i] = "  " .. arr[i][2] .. " x " .. arr[i][1]
	end
	return out
end

local function isEmpty(t)
	return next(t) == nil
end

local function toSec(ts)
	local y, mo, d, h, mi, s = ts:match("(%d+)%-(%d+)%-(%d+) (%d+):(%d+):(%d+)")
	if not y then
		return 0
	end
	return os.time({year = tonumber(y), month = tonumber(mo), day = tonumber(d), hour = tonumber(h), min = tonumber(mi), sec = tonumber(s)})
end

local function fields(msg)
	local f, pos = {}, 1
	while true do
		local a, b = msg:find(" | ", pos, true)
		if not a then
			f[#f + 1] = msg:sub(pos)
			break
		end
		f[#f + 1] = msg:sub(pos, a - 1)
		pos = b + 1
	end
	return f
end

-- 3. Phân tích
local errors, errorOrder = {}, {}
local soft, stops, resets, casts = {}, {}, {}, {}
local fast, warpFail, sailReason, sailFail = {}, {}, {}, {}
local bossSkip, bossMisc, compat = {}, {}, {}
local dists = {}
local fastFailed, givingUp, safe = 0, 0, 0
local bossKeys = {"Too Far From Spot", "Fight Ended Without Catch", "Region On A Locked Island", "Trip Error", "Going Home Failed"}

for _, e in entries do
	local msg, n = e.msg, e.n
	if msg:sub(1, 7) == "[Error]" then
		local key = msg:sub(1, 200)
		local d = errors[key]
		if not d then
			d = {n = 0, first = e.ts, last = e.ts, msg = msg}
			errors[key] = d
			errorOrder[#errorOrder + 1] = d
		end
		d.n += n
		d.last = e.ts
	else
		local s = msg:match("Soft Failure: (.+)")
		if s then
			bump(soft, s:sub(1, 90), n)
		end
		local st = msg:match("%[Fish%] Stop: (.+)")
		if st then
			bump(stops, st:sub(1, 90), n)
		end
		for r in msg:gmatch("Reset (%w+)") do
			bump(resets, r, n)
		end
		if msg:find(" | Bite ", 1, true) then
			local f = fields(msg)
			for i, part in ipairs(f) do
				if part:sub(1, 5) == "Bite " and f[i + 1] then
					local tag = msg:sub(1, 6) == "[Boss]" and "Boss" or "Fish"
					local outcome = f[i + 1]:match("^(Reset %w+)") or f[i + 1]
					bump(casts, tag .. ": " .. outcome, n)
					if msg:find("Reset TooFar", 1, true) then
						local d = msg:match("Dist (%d+)")
						if d then
							dists[#dists + 1] = tonumber(d)
						end
					end
					break
				end
			end
		end
		local _, fs, ar = msg:match("%[Warp%] Fast Travel (%S+) | Status (%S+) | Arrived (%a+)")
		if fs then
			bump(fast, "Status " .. fs .. " / Arrived " .. ar, n)
		end
		if msg:find("Fast Travel Failed", 1, true) then
			fastFailed += n
		end
		if msg:find("Giving Up, Warp Paused", 1, true) then
			givingUp += n
		end
		local wf = msg:match("%[Warp%] %S+: (Warp Failed[^,]*)")
		if wf then
			bump(warpFail, wf, n)
		end
		local sr = msg:match("%[Travel%] Sail .-| Warp: (.+)")
		if sr then
			bump(sailReason, sr:sub(1, 80), n)
		elseif msg:sub(1, 14) == "[Travel] Sail " and not msg:find("Failed", 1, true) and not msg:find("Arrived", 1, true) then
			bump(sailReason, "(không ghi lý do warp)", n)
		end
		local sf = msg:match("%[Travel%] Sail To %S+ Failed: (.+)")
		if sf then
			bump(sailFail, sf:sub(1, 80), n)
		end
		local bs = msg:match("%[Boss%] Skip: (.+)")
		if bs then
			bump(bossSkip, (bs:gsub("%d+", "N")):sub(1, 80), n)
		end
		for _, k in bossKeys do
			if msg:find(k, 1, true) then
				bump(bossMisc, k, n)
			end
		end
		local cm = msg:match("%[Compat%] Event Missing: (%w+)")
		if cm then
			bump(compat, cm, n)
		end
		if msg:sub(1, 6) == "[Safe]" then
			safe += n
		end
	end
end

-- 4. Báo cáo
local L = {}
local function add(s)
	L[#L + 1] = s
end
local function addAll(t)
	for _, s in t do
		add(s)
	end
end

add("# Báo cáo log: " .. entries[1].ts .. " -> " .. entries[#entries].ts .. " (" .. #entries .. " dòng gộp)")

add("\n## Lỗi [Error]")
if #errorOrder == 0 then
	add("  (không có)")
else
	table.sort(errorOrder, function(a, b)
		return a.n > b.n
	end)
	for i = 1, math.min(#errorOrder, 6) do
		local d = errorOrder[i]
		add("  " .. d.n .. "x (" .. d.first .. " -> " .. d.last .. ")")
		add("    " .. (d.msg:sub(1, 420):gsub(" <%- ", "\n      <- ")))
	end
end

add("\n## Câu cá")
if isEmpty(casts) then
	add("  (không có dòng cast)")
else
	addAll(top(casts, 10))
end
if not isEmpty(resets) then
	local parts = {}
	for _, line in top(resets, 8) do
		parts[#parts + 1] = (line:gsub("^%s*(%d+) x (.*)$", "%2 x%1"))
	end
	add("  Lý do server reset: " .. table.concat(parts, ", "))
end
if not isEmpty(soft) then
	add("  Soft failure:")
	addAll(top(soft, 6))
end
if not isEmpty(stops) then
	add("  Dừng hẳn:")
	addAll(top(stops, 4))
end

add("\n## Dịch chuyển / Thuyền")
add("  Fast Travel thất bại: " .. fastFailed .. " | Warp 'Giving Up': " .. givingUp)
if not isEmpty(fast) then
	add("  Kết quả Fast Travel:")
	addAll(top(fast, 6))
end
if not isEmpty(warpFail) then
	add("  Lý do warp spawn thất bại:")
	addAll(top(warpFail, 6))
end
if not isEmpty(sailReason) then
	add("  Phải đi thuyền vì:")
	addAll(top(sailReason, 6))
end
if not isEmpty(sailFail) then
	add("  Đi thuyền thất bại:")
	addAll(top(sailFail, 5))
end

add("\n## Boss")
if isEmpty(bossMisc) and #dists == 0 and isEmpty(bossSkip) then
	add("  (không có gì đáng chú ý)")
end
if not isEmpty(bossMisc) then
	local parts = {}
	for k, v in bossMisc do
		parts[#parts + 1] = k .. " x" .. v
	end
	table.sort(parts)
	add("  " .. table.concat(parts, ", "))
end
if #dists > 0 then
	table.sort(dists)
	local shown = {}
	for i = 1, math.min(#dists, 12) do
		shown[i] = tostring(dists[i])
	end
	add("  Khoảng cách khi bị TooFar: [" .. table.concat(shown, ", ") .. "]")
end
if not isEmpty(bossSkip) then
	add("  Bỏ qua boss vì:")
	addAll(top(bossSkip, 5))
end

if not isEmpty(compat) then
	add("\n## [Compat] Event bị thiếu (game có thể đã đổi tên)")
	addAll(top(compat, 10))
end
if safe > 0 then
	add("\n## [Safe]: " .. safe .. " dòng (xem nếu script tự hop/dừng bất ngờ)")
end

-- khoảng lặng
local gaps = {}
local prev = toSec(entries[1].ts)
for i = 2, #entries do
	local cur = toSec(entries[i].ts)
	if cur - prev > GAP then
		gaps[#gaps + 1] = {g = cur - prev, ts = entries[i - 1].ts, msg = entries[i - 1].msg}
	end
	prev = cur
end
add("\n## Khoảng lặng > " .. GAP .. "s (script có thể đã treo)")
if #gaps == 0 then
	add("  (không có)")
else
	table.sort(gaps, function(a, b)
		return a.g > b.g
	end)
	for i = 1, math.min(#gaps, 5) do
		add("  " .. gaps[i].g .. "s sau " .. gaps[i].ts .. ": " .. gaps[i].msg:sub(1, 110))
	end
end

-- ngữ cảnh lỗi gần nhất
local lastErr
for i = #entries, 1, -1 do
	if entries[i].msg:sub(1, 7) == "[Error]" then
		lastErr = i
		break
	end
end
if lastErr then
	add("\n## 8 dòng trước lỗi gần nhất (" .. entries[lastErr].ts .. ")")
	for i = math.max(1, lastErr - 8), lastErr - 1 do
		add("  " .. entries[i].ts:sub(12) .. " " .. entries[i].msg:sub(1, 150))
	end
end

-- 5. Xuất kết quả
local report = table.concat(L, "\n")
local copied = pcall(function()
	if setclipboard then
		setclipboard(report)
	else
		error("no clipboard")
	end
end)
pcall(function()
	writefile(dir .. lp.Name .. "_Report.txt", report .. "\n")
end)
for i, line in L do
	if i > 80 then
		break
	end
	print(line)
end
pcall(function()
	game:GetService("StarterGui"):SetCore("SendNotification", {
		Title = "CheckLog",
		Text = copied and "Đã copy báo cáo vào clipboard. Dán vào chat." or "Xong. Xem file _Report.txt hoặc console (F9).",
		Duration = 8,
	})
end)
