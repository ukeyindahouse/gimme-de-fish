-- CheckLog.lua: đọc log FishingMaster và tạo báo cáo ngắn (cùng định dạng với check_log.py)
-- Cách dùng: chạy file này trong executor (sau khi đã chạy FishingMaster một lúc).
-- Kết quả: copy vào clipboard, lưu ở Ukoric/Configs/FishingMaster/<tên>_Report.txt, và in ra console (F9).
-- Định dạng log: "YYYY-MM-DD HH:MM:SS | nội dung[ xN]"  (xN = dòng lặp, " <- " = xuống dòng)

local lp = game:GetService("Players").LocalPlayer
-- FishingMaster ghi log vào Ukoric/... (thư mục cũ Avenoric/... chỉ còn để đọc log cũ nếu Ukoric chưa có)
local dir = "Ukoric/Configs/FishingMaster/"
local path = dir .. lp.Name .. "_Log.txt"
local GAP = 120
local MAX_ENTRIES = 30000

local okr, raw = pcall(readfile, path)
if not okr or type(raw) ~= "string" then
	local oldDir = "Avenoric/Configs/FishingMaster/"
	local okOld, rawOld = pcall(readfile, oldDir .. lp.Name .. "_Log.txt")
	if okOld and type(rawOld) == "string" then
		path, okr, raw = oldDir .. lp.Name .. "_Log.txt", true, rawOld
	end
end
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
local warpDiag = {}
local restDiag = {}
local fastFailed, givingUp, safe = 0, 0, 0
local versions, verOrder, curVer = {}, {}, "?"
local startupOk, startupMiss, placeChanges, webhookFail, watchdog, trimmed = 0, {}, {}, {}, 0, 0
local wdCause = {}
local bossKeys = {"Too Far From Spot", "Fight Ended Without Catch", "Region On A Locked Island", "Trip Error", "Going Home Failed"}

for _, e in entries do
	local msg, n = e.msg, e.n
	local sv = msg:match("^%[Script%] Fishing Master (v[%w%.%-]+)")
	if sv then
		curVer = sv
	end
	local vr = versions[curVer]
	if not vr then
		vr = {first = e.ts, last = e.ts, runs = 0, errs = 0}
		versions[curVer] = vr
		verOrder[#verOrder + 1] = curVer
	end
	vr.last = e.ts
	if sv then
		vr.runs += 1
	end
	if msg:sub(1, 7) == "[Error]" then
		local key = msg:sub(1, 200)
		local d = errors[key]
		if not d then
			d = {n = 0, first = e.ts, last = e.ts, msg = msg, byVer = {}}
			errors[key] = d
			errorOrder[#errorOrder + 1] = d
		end
		d.n += n
		d.last = e.ts
		d.byVer[curVer] = (d.byVer[curVer] or 0) + n
		vr.errs += n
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
			local pdist = msg:match("Portal Dist (%S+)")
			local pst = not pdist and "Portal (log cũ)" or pdist == "?" and "Portal ?" or msg:find("Portal Dist %S+ Moved") and "Moved Near Portal" or "Already Near Portal"
			bump(fast, "Status " .. fs .. " / Arrived " .. ar .. " / " .. pst, n)
		end
		-- gom nguyên văn các dòng chẩn đoán warp / đặt spawn để in trong báo cáo (đồng bộ bản nhúng)
		if (msg:find("[Warp]", 1, true) and (msg:find("NPC Table", 1, true) or msg:find("Before Set Spawn", 1, true) or msg:find("Region Event", 1, true) or msg:find("Near Interactives", 1, true) or msg:find("Portal Dist", 1, true))) or msg:find("Rejected Twice", 1, true) then
			warpDiag[#warpDiag + 1] = e.ts:sub(12) .. " " .. msg:sub(1, 230) .. (n > 1 and " x" .. n or "")
		end
		if msg:find("[Rest]", 1, true) or msg:find("[Skill] No Skill", 1, true) or msg:find("Controller Alias", 1, true) or msg:find("[Fish] Island Locked", 1, true) then
			restDiag[#restDiag + 1] = e.ts:sub(12) .. " " .. msg:sub(1, 230) .. (n > 1 and " x" .. n or "")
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
		if msg:find("[Compat] Startup Check: OK", 1, true) then
			startupOk += n
		end
		local sm = msg:match("%[Compat%] Startup Check: Missing (.+)")
		if sm then
			bump(startupMiss, sm:sub(1, 200), n)
		end
		local pc = msg:match("%[Compat%] Place Version Changed: (.+)")
		if pc then
			placeChanges[#placeChanges + 1] = e.ts .. " " .. pc
		end
		local wh = msg:match("%[Webhook%] Send Failed: (.+)")
		if wh then
			bump(webhookFail, wh:sub(1, 80), n)
		end
		if msg:sub(1, 10) == "[Watchdog]" then
			if msg:find("No Activity", 1, true) then watchdog += n end
			local wc = msg:match("%[Watchdog%] Cause: (%w+)")
			if wc then bump(wdCause, wc, n) end
		end
		if msg:sub(1, 5) == "[Log]" and msg:find("Trimmed", 1, true) then
			trimmed += n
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

add("\n## Phiên bản script trong log")
for _, v in verOrder do
	local r = versions[v]
	add("  " .. v .. " (" .. r.first .. " -> " .. r.last .. ") | " .. r.runs .. " lần khởi động | " .. r.errs .. " lỗi")
end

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
		local vs = {}
		for _, v in verOrder do
			if d.byVer[v] then
				vs[#vs + 1] = v .. " x" .. d.byVer[v]
			end
		end
		add("    theo version: " .. table.concat(vs, ", "))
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

if #warpDiag > 0 then
	add("\n## Chẩn đoán warp / đặt spawn (" .. #warpDiag .. " dòng, hiện 16 dòng cuối)")
	for i = math.max(1, #warpDiag - 15), #warpDiag do
		add("  " .. warpDiag[i])
	end
end

if #restDiag > 0 then
	add("\n## Máu / Năng lượng / Skill / Đảo khóa (" .. #restDiag .. " dòng, hiện 16 dòng cuối)")
	for i = math.max(1, #restDiag - 15), #restDiag do
		add("  " .. restDiag[i])
	end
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
if startupOk > 0 or not isEmpty(startupMiss) or #placeChanges > 0 then
	add("\n## Kiểm tra khởi động / cập nhật game")
	add("  Startup Check OK: " .. startupOk .. " lần")
	if not isEmpty(startupMiss) then
		add("  Startup Check thiếu:")
		addAll(top(startupMiss, 4))
	end
	for i = math.max(1, #placeChanges - 4), #placeChanges do
		add("  Place Version đổi: " .. placeChanges[i])
	end
end
if not isEmpty(webhookFail) or watchdog > 0 or trimmed > 0 then
	add("\n## Webhook / Watchdog / Log")
	if not isEmpty(webhookFail) then
		add("  Webhook gửi thất bại:")
		addAll(top(webhookFail, 5))
	end
	if watchdog > 0 then
		add("  Watchdog restart: " .. watchdog .. " lần (xem các dòng trước đó để biết kẹt ở đâu)")
		if not isEmpty(wdCause) then
			add("  Nguyên nhân kẹt theo Watchdog:")
			addAll(top(wdCause, 6))
		end
	end
	if trimmed > 0 then
		add("  Log đã tự cắt bớt: " .. trimmed .. " lần")
	end
end
if safe > 0 then
	add("\n## [Safe]: " .. safe .. " dòng (xem nếu script tự hop/dừng bất ngờ)")
end

-- khoảng lặng: chỉ tính trong cùng phiên; dòng [Script] là mốc bắt đầu phiên mới,
-- khoảng trống trước nó là thời gian offline giữa các phiên, không phải script treo.
local gaps, sessions, offlineGaps, offlineTotal = {}, 0, 0, 0
local prev = toSec(entries[1].ts)
for i, e in entries do
	if e.msg:match("^%[Script%] Fishing Master v") then sessions += 1 end
	if i > 1 then
		local cur = toSec(e.ts)
		if cur - prev > GAP then
			if e.msg:match("^%[Script%] Fishing Master v") then
				offlineGaps += 1
				offlineTotal += cur - prev
			else
				gaps[#gaps + 1] = {g = cur - prev, ts = entries[i - 1].ts, msg = entries[i - 1].msg}
			end
		end
		prev = cur
	end
end
add("\n## Khoảng lặng > " .. GAP .. "s trong cùng phiên (script có thể đã treo)")
add("  Phiên chạy trong log: " .. sessions .. " | Khoảng offline giữa các phiên > " .. GAP .. "s: " .. offlineGaps .. " lần, tổng " .. offlineTotal .. "s (không tính là treo)")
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
