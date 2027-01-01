-- Fishing Master | Userkey The Scripter
-- Version: v1.46.0 (2027-01-01)  <- sửa số version ở dòng dưới
(getgenv and getgenv() or _G).__FmVersion = "v1.46.0"
local U = {} -- (v1.18.0) bảng gom các hàm/giá trị ít dùng để tiết kiệm chỗ local cấp cao nhất
if not game:IsLoaded() then game.Loaded:Wait() end

-- Chuyển dữ liệu cũ: sao chép (không xóa) Avenoric/* sang Ukoric/*, bỏ qua file đã có
pcall(function()
	if not (isfolder and listfiles and readfile and writefile and makefolder and isfile) then return end
	local function cp(a, b)
		if not isfolder(a) then return end
		if not isfolder(b) then makefolder(b) end
		for _, q in listfiles(a) do
			local n = (tostring(q):gsub("\\", "/")):match("([^/]+)/?$")
			if n then
				if isfolder(a .. "/" .. n) then
					cp(a .. "/" .. n, b .. "/" .. n)
				elseif not isfile(b .. "/" .. n) then
					writefile(b .. "/" .. n, readfile(a .. "/" .. n))
				end
			end
		end
	end
	cp("Avenoric", "Ukoric")
end)

local ps = game:GetService("Players")
repeat task.wait() until ps.LocalPlayer

local lp = ps.LocalPlayer
local rv
do
	local sh = getrenv().shared
	local rvCache = {}
	-- Game update: controllers moved from shared to ReplicatedStorage.Controllers (ModuleScript)
	rv = setmetatable({}, {__index = function(_, k)
		local c = rvCache[k]
		if c ~= nil then return c end
		local v = sh[k]
		if v == nil then
			local folder = game:GetService("ReplicatedStorage"):FindFirstChild("Controllers")
			local m = folder and folder:FindFirstChild(tostring(k))
			if not m and folder then
				-- (v1.28.1) Controller bị đổi tên (ví dụ EquipmentsController -> EquipmentController): thử vài tên gần giống
				local sk0, alts = tostring(k), {}
				local a1 = sk0:gsub("sController$", "Controller")
				if a1 ~= sk0 then alts[#alts + 1] = a1 end
				if not sk0:find("Controller$") then alts[#alts + 1] = sk0 .. "Controller" end
				local a2 = sk0:gsub("Controller$", "")
				if a2 ~= sk0 then alts[#alts + 1] = a2 end
				for _, a in alts do
					local mm = folder:FindFirstChild(a)
					if mm and mm:IsA("ModuleScript") then
						m = mm
						local ge0 = getgenv()
						ge0.__FmAlias = ge0.__FmAlias or {}
						ge0.__FmAlias[sk0] = a
						break
					end
				end
			end
			if m and m:IsA("ModuleScript") then
				local ok, r = pcall(require, m)
				if ok then v = r end
			end
		end
		if v ~= nil then rvCache[k] = v end
		return v
	end})
	local tl0 = os.clock()
	while lp:GetAttribute("IsLoaded") ~= true and os.clock() - tl0 < 90 do task.wait(0.2) end
	if lp:GetAttribute("IsLoaded") ~= true then warn("[FishingMaster] IsLoaded not set after 90s, continuing anyway") end
	local t0 = os.clock()
	repeat task.wait(0.1) until sh.started == true or os.clock() - t0 > 30
end

local qk = {Right = "D", Left = "A", Up = "W", Down = "S"}

local function pd() return rv.PlayerDataV2Controller:Fetch() end

local function zx(t, nw)
	local fp, g = `Ukoric/Configs/FishingMaster/{lp.Name}_Log.txt`, getgenv().__FmLq
	if not g then
		g = {pq = {}, dt = false}
		getgenv().__FmLq = g
	end
	local m, ts = (tostring(t):gsub("%s*\n%s*", " <- ")), os.date("%Y-%m-%d %H:%M:%S")
	local hk = getgenv().__FmHook
	if hk and hk.log then pcall(hk.log, m) end
	local la = g.pq[#g.pq]
	if la and la[2] == m then
		la[1], la[3] = ts, la[3] + 1
	else
		table.insert(g.pq, {ts, m, 1})
		while #g.pq > 2000 do table.remove(g.pq, 1) end
	end
	local function wr()
		g.dt = false
		local n = nw and #g.pq or #g.pq - 1
		if n <= 0 then return end
		local b = {}
		for i = 1, n do
			local x = g.pq[i]
			b[i] = `{x[1]} | {x[2]}{x[3] > 1 and ` x{x[3]}` or ""}`
		end
		local s = table.concat(b, "\n") .. "\n"
		local ok = pcall(function()
			for _, x in {"Ukoric", "Ukoric/Configs", "Ukoric/Configs/FishingMaster"} do
				if not isfolder(x) then makefolder(x) end
			end
			if appendfile and isfile(fp) then appendfile(fp, s) else writefile(fp, (isfile(fp) and readfile(fp) or "") .. s) end
		end)
		if ok then
			for _ = 1, n do table.remove(g.pq, 1) end
		end
	end
	if nw then
		wr()
		return
	end
	if g.dt then return end
	g.dt = true
	task.delay(2, wr)
end
-- (v1.28.1) báo alias controller đã dùng (một lần, sau khi khởi động)
task.delay(15, function()
	for k, v in (getgenv().__FmAlias or {}) do pcall(zx, `[Compat] Controller Alias: {k} -> {v}`) end
end)

-- [Log] Cắt bớt log cũ khi file quá lớn (mỗi bản ghi là một dòng nên cắt ở đầu dòng; do...end: không tốn local cấp cao nhất)
do
	local ok, n = pcall(function()
		local fp = `Ukoric/Configs/FishingMaster/{lp.Name}_Log.txt`
		if not (isfile and readfile and writefile and isfile(fp)) then return nil end
		local raw = readfile(fp)
		local LIMIT, KEEP = 2000000, 1000000
		if #raw <= LIMIT then return nil end
		local tail = raw:sub(-KEEP)
		local nl = tail:find("\n", 1, true)
		if nl then tail = tail:sub(nl + 1) end
		writefile(fp, tail)
		return #raw - #tail
	end)
	if ok and n then zx(`[Log] Trimmed {math.floor(n / 1024)} KB Of Old Entries`) end
end

-- [Webhook] Discord webhook (do...end: không tốn biến local cấp cao nhất)
do
	local g = getgenv()
	local H = {n = {fish = 0, rare = 0, boss = 0, err = 0, roll = 0, wd = 0}, gr = {}, ib = {}, q = {}, cd = {}, t0 = os.clock(), beat = os.clock()}
	g.__FmHook = H
	H.evs = {"Rare Catch", "Boss Caught", "Gacha", "Quest Done", "Watchdog", "Error", "Stopped", "Disconnected", "Summary", "Game Update", "Satchel Full", "Boss Limit", "Island Boss"}
	H.rank = {Common = 1, Uncommon = 2, Rare = 3, Epic = 4, Legendary = 5, Mythical = 6, Divine = 7, Huge = 8}
	local js = game:GetService("HttpService")
	local function on(ev)
		local e = H.F and H.F.hv
		return type(e) == "table" and table.find(e, ev) ~= nil
	end
	-- (v1.19.0) Ping Discord chỉ với các sự kiện người dùng chọn ("Ping Events", flag hg); mặc định: các sự kiện ảnh hưởng việc treo máy
	H.pingDef = {"Error", "Stopped", "Disconnected", "Watchdog", "Satchel Full", "Game Update"}
	function H.pingOn(ev)
		local e = H.F and H.F.hg
		if type(e) ~= "table" then e = H.pingDef end
		return table.find(e, ev) ~= nil
	end
	function H.post(title, desc, color, ping)
		local u = H.F and H.F.hu
		u = type(u) == "string" and (u:gsub("%s", "")) or ""
		if not (u:match("^https://discord%.com/api/webhooks/%d+/[%w_%-]+") or u:match("^https://discordapp%.com/api/webhooks/%d+/[%w_%-]+")) then
			return false, "Invalid Webhook URL"
		end
		local rq = request or http_request or (type(http) == "table" and http.request)
		if type(rq) ~= "function" then return false, "No Request Function" end
		local pid = ping and H.F and tostring(H.F.hp or ""):match("^%d+$")
		local body = js:JSONEncode({
			username = "FishingMaster",
			content = pid and `<@{pid}>` or nil,
			allowed_mentions = {parse = {}, users = pid and {pid} or {}},
			embeds = {{title = title, description = tostring(desc):sub(1, 1800), color = color or 3447003, footer = {text = `{lp.Name} | {g.__FmVersion or "?"} | {game.JobId:sub(1, 8)}`}, timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")}},
		})
		local ok, r = pcall(rq, {Url = u, Method = "POST", Headers = {["Content-Type"] = "application/json"}, Body = body})
		if not ok then return false, tostring(r):sub(1, 80) end
		local sc = type(r) == "table" and (r.StatusCode or r.Status_Code)
		if sc == 429 then return false, "Rate Limited" end
		if sc ~= 200 and sc ~= 204 then return false, `Http {sc or "No Response"}` end
		return true
	end
	function H.send(ev, title, desc, color, ping, key, sec)
		if not on(ev) then return end
		if key then
			local now = os.clock()
			if (H.cd[key] or 0) > now then return end
			H.cd[key] = now + (sec or 60)
		end
		if #H.q >= 15 then return end
		H.q[#H.q + 1] = {title, desc, color, H.pingOn(ev)}
	end
	-- (v1.30.0) Thống kê theo đảo, giai đoạn 1: chỉ đo và ghi log, chưa tự đổi đảo.
	-- Coin là chênh lệch ròng trong lúc ở đảo (gồm bán cá/thưởng/trừ tiền), đọc như chỉ số tham khảo, không phải lợi nhuận thuần.
	H.isl = {}
	do
		local ok, raw = pcall(readfile, `Ukoric/Configs/FishingMaster/{lp.Name}_IslandStats.json`)
		if ok and type(raw) == "string" then
			local okd, d = pcall(function() return js:JSONDecode(raw) end)
			if okd and type(d) == "table" then
				for isl, s in d do
					if type(isl) == "string" and type(s) == "table" then
						H.isl[isl] = {t = tonumber(s.t) or 0, fish = tonumber(s.fish) or 0, rare = tonumber(s.rare) or 0, boss = tonumber(s.boss) or 0, coin = tonumber(s.coin) or 0}
					end
				end
			end
		end
	end
	function H.islOf(isl)
		local k = type(isl) == "string" and isl ~= "" and isl or "Sea"
		local s = H.isl[k]
		if not s then
			s = {t = 0, fish = 0, rare = 0, boss = 0, coin = 0}
			H.isl[k] = s
		end
		return s
	end
	function H.islText()
		local rows = {}
		for isl, s in H.isl do
			if s.t >= 60 then
				local h = s.t / 3600
				table.insert(rows, {isl = isl, fph = s.fish / h, text = `{isl}: {math.floor(s.t / 60)}m | Fish {s.fish} ({math.floor(s.fish / h + 0.5)}/h) | Rare+ {s.rare} | Boss {s.boss} | CoinDelta {math.floor(s.coin / h + 0.5)}/h`})
			end
		end
		table.sort(rows, function(a, b) return a.fph > b.fph end)
		local out = {}
		for i = 1, math.min(#rows, 6) do out[i] = rows[i].text end
		return table.concat(out, "\n")
	end
	function H.catch(name, fo, boss, isl)
		H.n.fish += 1
		local rar = fo and fo.rarity
		local st = H.islOf(isl)
		st.fish += 1
		if boss then st.boss += 1 end
		if rar and (H.rank[rar] or 0) >= 3 then st.rare += 1 end
		local where = isl ~= "" and isl or "Sea"
		if boss then
			H.n.boss += 1
			H.send("Boss Caught", "Boss Caught", `**{name}**\nIsland: {where}`, 15158332, true)
		elseif rar and (H.rank[rar] or 0) >= (H.rank[H.F and H.F.hr or "Legendary"] or 5) then
			H.n.rare += 1
			H.send("Rare Catch", `{rar} Catch`, `**{name}**\nIsland: {where}`, 15844367, true)
		end
	end
	function H.gacha(nm, k, t)
		H.n.roll += k
		local hits = {}
		for _, x in t do
			local rar = tostring(x):match("%(([%w ]+)%)$")
			if rar then H.gr[rar] = (H.gr[rar] or 0) + 1 end
			if rar and (H.rank[rar] or 0) >= (H.rank[H.F and H.F.hr or "Legendary"] or 5) then table.insert(hits, x) end
		end
		if #hits > 0 then
			H.send("Gacha", `Gacha: {nm}`, `{table.concat(hits, "\n")}\nRolls this session: {H.n.roll}`, 10181046, true)
		end
	end
	function H.quest(title, detail)
		H.ql = H.ql or {}
		H.ql[#H.ql + 1] = `{title}: {tostring(detail)}`
		while #H.ql > 200 do table.remove(H.ql, 1) end
		H.send("Quest Done", `Quest Done: {title}`, tostring(detail), 5763719)
	end
	-- (v1.16.0) Gợi ý khi cùng một lỗi lặp >= 5 lần: gửi webhook "Error" kèm cách đọc (cooldown 30 phút mỗi loại)
	H.hc = {}
	H.hints = {
		{"Spawn Not Set", "OutOfRange", "Server cho là đứng quá xa NPC đặt spawn. Xem dòng `Before Set Spawn | Dist To NPC`: nhỏ nghĩa là server chưa thấy vị trí mới, lớn nghĩa là tới sai NPC."},
		{"Sell Status", "OutOfRange", "Đứng quá xa người bán khi bán cá. Xem dòng `[Sell] SellAll Answer ... | Dist`."},
		{"Arrived No", "Fast Travel", "Fast Travel không tới được đảo. Xem dòng `[Warp] Fast Travel ... Portal Dist`: `?` là không tìm thấy cổng; đã `Moved` mà vẫn bị từ chối hai lần thì script bỏ Fast Travel tới đảo đó 10 phút."},
		{"Sell Status", "NoPass", "Server trả NoPass khi bán (có thể thiếu gamepass hoặc điều kiện bán); chưa rõ chi tiết, xem các dòng `[Sell]` quanh đó."},
		{"Reset NotInRegion", nil, "Điểm quăng nằm ngoài vùng câu của đảo; thử đổi đảo/điểm câu hoặc kiểm tra vị trí nhân vật."},
	}
	function H.log(m)
		local p7 = m:sub(1, 7)
		if p7 ~= "[State]" and p7 ~= "[Config" and p7 ~= "[Webhoo" and p7 ~= "[Stats]" then
			H.beat = os.clock()
			H.last, H.lastAt = m, H.beat
			if p7 == "[Error]" then H.lastErr = m end
		end
		if m:sub(1, 1) ~= "[" then return end
		if m:sub(1, 7) == "[Error]" then
			H.n.err += 1
			H.send("Error", "Script Error", m, 15548997, false, `err{m:sub(8, 60)}`, 600)
		elseif m:sub(1, 22) == "[Compat] Event Missing" then
			H.send("Game Update", "Game Update Suspected", `{m}\nThe game may have renamed an event. Check the log and update the script.`, 15105570, true, `cm{m:sub(24, 70)}`, 3600)
		elseif m:sub(1, 12) == "[Fish] Stop:" then
			H.why, H.whyAt = m:sub(13):gsub("^%s+", ""), os.clock()
			H.send("Stopped", "Auto Fish Stopped", m, 16753920, true, "stop", 300)
		elseif m:sub(1, 33) == "[Boss] Skip: Daily Reward Limit R" then
			H.send("Boss Limit", "Boss Daily Limit Reached", m:sub(8), 15105570, false, "bl", 21600)
		elseif m:sub(1, 15) == "[Rejoin] Kicked" and on("Disconnected") then
			task.spawn(H.post, "Disconnected / Kicked", m, 10038562, H.pingOn("Disconnected"))
		else
			for _, h in H.hints do
				if m:find(h[1], 1, true) and (not h[2] or m:find(h[2], 1, true)) then
					H.hc[h[1]] = (H.hc[h[1]] or 0) + 1
					if H.hc[h[1]] >= 5 then
						H.hc[h[1]] = 0
						H.send("Error", `Repeated: {h[1]}`, `{h[3]}\n\n{m:sub(1, 200)}`, 15105570, false, `hint{h[1]}`, 1800)
					end
					break
				end
			end
		end
	end
	task.spawn(function()
		while g.__FmHook == H do
			local it = table.remove(H.q, 1)
			if it then
				local ok, e = H.post(it[1], it[2], it[3], it[4])
				if ok then
					H.le = nil
					task.wait(1.2)
				else
					if H.le ~= e then
						H.le = e
						zx(`[Webhook] Send Failed: {e}`)
					end
					task.wait(e == "Rate Limited" and 5 or 1)
				end
			else
				task.wait(1)
			end
		end
	end)
	H.modes = {{"af", "Auto Fish"}, {"ab", "Auto Boss"}, {"am", "Auto All"}, {"fp", "Auto Full"}, {"ib", "Island Boss"}, {"hq", "Island Quest"}, {"rw", "Rainbow Boss"}, {"tk", "Auto Raid"}, {"qa", "Rod Quest"}, {"ka", "Skill Quest"}, {"ya", "Soul Quest"}, {"dq", "Daily Quest"}, {"au", "Newest Island"}, {"as", "Auto Sell"}, {"ua", "Delete Unit"}, {"xa", "Delete Aura"}, {"gs", "Auto Roll"}, {"ma", "Skill Market"}, {"rb", "Buy Rod"}, {"ai", "Auto Island"}, {"zy", "Safe"}, {"hf", "Hidden Fishing"}}
	local function num(n)
		local t = tostring(math.floor(tonumber(n) or 0))
		local r
		repeat
			t, r = t:gsub("^(-?%d+)(%d%d%d)", "%1,%2")
		until r == 0
		return t
	end
	function H.status(commit)
		local d = pd() or {}
		local on2 = {}
		for _, m in H.modes do
			if H.F and H.F[m[1]] == true then table.insert(on2, m[2]) end
		end
		local now = os.clock()
		local up = now - H.t0
		local coin = tonumber(d.Coin) or 0
		if not H.c0 then H.c0 = coin end
		local hrs = math.max(up / 3600, 1 / 60)
		local out = `Coin **{num(coin)}** ({coin - H.c0 >= 0 and "+" or ""}{num(coin - H.c0)} session`
		if H.cl then out ..= `, {coin - H.cl >= 0 and "+" or ""}{num(coin - H.cl)} since last report` end
		out ..= `)\nGem **{num(d.Gem)}**\nModes: {#on2 > 0 and table.concat(on2, ", ") or "None"}\nCaught {H.n.fish} ({num(H.n.fish / hrs)}/h) | Rare+ {H.n.rare} | Boss {H.n.boss} | Rolls {H.n.roll} | Errors {H.n.err} | Watchdog {H.n.wd}`
		if H.F and H.F.fp == true and U.fprog then
			local okp, pg = pcall(U.fprog)
			if okp and pg then out ..= `\nFull: {pg}` end
		end
		if H.n.roll > 0 then
			local rs = {}
			for r, c in H.gr do table.insert(rs, {r, c}) end
			table.sort(rs, function(a, b) return (H.rank[a[1]] or 0) > (H.rank[b[1]] or 0) end)
			local parts = {}
			for i = 1, math.min(#rs, 6) do parts[i] = `{rs[i][1]} {rs[i][2]}` end
			if #parts > 0 then out ..= `\nGacha: {table.concat(parts, ", ")}` end
		end
		do
			local ibp = {}
			for isl, c in H.ib do table.insert(ibp, `{isl} {c}`) end
			table.sort(ibp)
			if #ibp > 0 then out ..= `\nIsland Boss Casts: {table.concat(ibp, ", ")}` end
		end
		local islText = H.islText()
		if islText ~= "" then out ..= `\nIsland Stats (cumulative):\n{islText}` end
		if H.why then out ..= `\nLast stop: {H.why:sub(1, 120)} ({math.floor((now - H.whyAt) / 60)}m ago)` end
		out ..= `\nUptime {math.floor(up / 3600)}h {math.floor(up % 3600 / 60)}m | Script {g.__FmVersion or "?"}`
		if commit then H.cl = coin end
		return out
	end
	task.spawn(function()
		local nx
		while g.__FmHook == H do
			task.wait(10)
			if not H.c0 then
				local okp, dp = pcall(pd)
				if okp and type(dp) == "table" and tonumber(dp.Coin) then H.c0, H.cl = tonumber(dp.Coin), tonumber(dp.Coin) end
			end
			local mn = H.F and tonumber(H.F.hm)
			if H.F and mn == nil then mn = 60 end
			mn = mn or 0
			if mn <= 0 then
				nx = nil
			elseif not nx then
				nx = os.clock() + math.max(mn, 5) * 60
			elseif os.clock() >= nx then
				nx = os.clock() + math.max(mn, 5) * 60
				local ok, t = pcall(H.status, true)
				H.send("Summary", "Status", ok and t or `Status Error: {t}`, 3447003)
			end
		end
	end)
	-- Mẫu thống kê đảo mỗi 10s: cộng thời gian và chênh lệch coin cho đảo của mẫu trước.
	-- dt chặn ở 30s để khoảng treo máy/hop server không thổi phồng thời gian ở một đảo.
	task.spawn(function()
		local lastT, lastI, lastCoin, tick = os.clock(), nil, nil, 0
		while g.__FmHook == H do
			task.wait(10)
			tick += 1
			local now = os.clock()
			local dt = math.min(now - lastT, 30)
			local oki, isl = pcall(function() return rv.IslandRegionController:GetCurrentIslandId() end)
			local okd, d = pcall(pd)
			local coin = okd and type(d) == "table" and tonumber(d.Coin) or nil
			if lastI and dt > 0 then
				local st = H.islOf(lastI)
				st.t += dt
				if coin and lastCoin then st.coin += coin - lastCoin end
			end
			lastT, lastI, lastCoin = now, oki and type(isl) == "string" and isl or nil, coin
			if tick % 6 == 0 then
				pcall(writefile, `Ukoric/Configs/FishingMaster/{lp.Name}_IslandStats.json`, js:JSONEncode(H.isl))
			end
			if tick % 60 == 0 then
				local t = H.islText()
				if t ~= "" then zx(`[Stats] Island Stats:\n{t}`) end
			end
		end
	end)
end

-- [CheckLog] Phân tích log ngay trong script và gửi báo cáo qua webhook.
-- Phần phân tích là bản sao của CheckLog.lua (mục 2-4): sửa một nơi thì phải sửa cả nơi kia. do...end: không tốn local cấp cao nhất.
do
	local H = getgenv().__FmHook
	H.startTs = os.date("%Y-%m-%d %H:%M:%S")

	-- Trả về báo cáo (chuỗi) và số bản ghi; since = chuỗi thời gian "YYYY-MM-DD HH:MM:SS", chỉ lấy bản ghi mới hơn mốc này
	function H.report(since)
		zx("[CheckLog] Report Requested", true)
		local GAP, MAX_ENTRIES = 120, 30000
		local okr, raw = pcall(readfile, `Ukoric/Configs/FishingMaster/{lp.Name}_Log.txt`)
		if not okr or type(raw) ~= "string" then return nil, "Cannot Read Log" end
		local entries, skip, lines = {}, false, 0
		for line in raw:gmatch("[^\r\n]+") do
			lines += 1
			if lines % 4000 == 0 then task.wait() end
			local ts, msg = line:match("^(%d%d%d%d%-%d%d%-%d%d %d%d:%d%d:%d%d) | (.*)$")
			if ts then
				skip = since ~= nil and ts <= since
				if not skip then
					local base, cnt = msg:match("^(.-) x(%d+)$")
					local n = 1
					if base then
						msg, n = base, tonumber(cnt) or 1
					end
					entries[#entries + 1] = {ts = ts, msg = msg, n = n}
				end
			elseif not skip and #entries > 0 then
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
		if #entries == 0 then return nil, "Log Empty" end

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

		for ei, e in entries do
			if ei % 4000 == 0 then
				task.wait()
			end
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
				-- (v1.20.1) gom nguyên văn các dòng chẩn đoán warp / đặt spawn để in trong báo cáo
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
		local R = {}
		local function add(s)
			R[#R + 1] = s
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

		return table.concat(R, "\n"), #entries
	end

	-- Phân tích, lưu file + clipboard, rồi xếp hàng gửi qua webhook (chạy trong task.spawn). Trả về true/false và thông báo ngắn
	function H.sendReport(since)
		local rep, n = H.report(since)
		if not rep then return false, tostring(n) end
		pcall(writefile, `Ukoric/Configs/FishingMaster/{lp.Name}_Report.txt`, rep .. "\n")
		local copied = pcall(function()
			if setclipboard then setclipboard(rep) else error("no clipboard") end
		end)
		local u = H.F and H.F.hu
		u = type(u) == "string" and (u:gsub("%s", "")) or ""
		if not (u:match("^https://discord%.com/api/webhooks/%d+/[%w_%-]+") or u:match("^https://discordapp%.com/api/webhooks/%d+/[%w_%-]+")) then
			return false, "Invalid Webhook URL (Saved File" .. (copied and ", Copied)" or ")")
		end
		H.lastRep = os.date("%Y-%m-%d %H:%M:%S")
		local safe = rep:gsub("```", "'''")
		local chunks, cur, len = {}, {}, 0
		for line in (safe .. "\n"):gmatch("([^\n]*)\n") do
			line = line:sub(1, 300)
			if len + #line + 1 > 1650 and #cur > 0 then
				chunks[#chunks + 1] = table.concat(cur, "\n")
				cur, len = {}, 0
			end
			cur[#cur + 1] = line
			len += #line + 1
		end
		if #cur > 0 then chunks[#chunks + 1] = table.concat(cur, "\n") end
		local cut = #chunks > 8
		while #chunks > 8 do table.remove(chunks) end
		local ok, st = pcall(H.status)
		while #H.q > 24 do table.remove(H.q, 1) end
		table.insert(H.q, {"Status " .. tostring(getgenv().__FmVersion or "?"), ok and st or ("Status Error: " .. tostring(st)), 3447003, false})
		for i, c in chunks do
			local tail = cut and i == #chunks and "\n...(cắt bớt, xem file _Report.txt)" or ""
			table.insert(H.q, {`Log Report {i}/{#chunks}`, "```\n" .. c .. tail .. "\n```", 3447003, false})
		end
		return true, `Queued {#chunks + 1} Messages{copied and " | Copied" or ""}`
	end
end

local function sk()
	local d, o = pd(), {}
	local r = d and d.Rods and d.Rods[d.RodEquip]
	for s, id in r and r.BookSlots or {} do
		if type(id) == "string" and id ~= "" and id ~= "None" then table.insert(o, {s, id}) end
	end
	table.sort(o, function(a, b) return a[1] < b[1] end)
	return o
end

function U.eq()
	local d, c = pd(), lp.Character
	local rd = d and d.RodEquip
	if type(rd) ~= "string" or rd == "" or rd == "None" then return nil, "No Rod" end
	if not c then return nil, "No Character" end
	local function hd() return c:FindFirstChild(rd) and c[rd]:IsA("Tool") end
	if hd() then return true end
	rv.HeldToolController.SetHeldSlot:Fire(1)
	local dl = os.clock() + 5
	repeat task.wait(0.1) until hd() or os.clock() > dl
	if hd() then return true end
	return nil, "Equip Timeout"
end

local function tg(h)
	local w = workspace:FindFirstChild("World")
	local il, ip = w and w:FindFirstChild("Islands"), RaycastParams.new()
	ip.FilterType, ip.FilterDescendantsInstances = Enum.RaycastFilterType.Include, {il}
	local radii = {40, 37, 34, 30}
	pcall(function()
		local c = require(game:GetService("ReplicatedStorage").Data.Config.FishingConfig).Cast
		local mx, mn = tonumber(c.BaitMaxDist), tonumber(c.BaitMinDist)
		if mx and mn and mx >= mn then
			local st = (mx - mn) / 3
			radii = {mx, mx - st, mx - st * 2, mn}
		end
	 end)
	for i = 0, 15 do
		local a = math.rad(i * 22.5)
		for _, r in radii do
			local p = Vector3.new(h.Position.X + math.sin(a) * r, 3, h.Position.Z + math.cos(a) * r)
			if not il or not workspace:Raycast(p + Vector3.new(0, 100, 0), Vector3.new(0, -100, 0), ip) then return p end
		end
	end
	return nil
end

local function fp(s)
	local lm, st = s.fp[1], s.fp[2]
	local el = workspace:GetServerTimeNow() - st
	local pk = (2 * math.max(0, math.ceil((el * 2.4 - 1) / 2)) + 1) / 2.4
	if pk < lm then task.wait(pk - el) end
	rv.FishingController.FishFirstPull:Fire()
end

function U.rl(f, s, ks)
	local fc, mv, sq, nc = rv.FishingController, rv.RodController.Moveset, 0, 0
	local kt = f.skt or {nf = 0, at = os.clock() + 20}
	f.skt = kt
	local fi, nk = 0, 0
	while f.st == "Running" and not s.cr and not s.rr do
		local t = os.clock()
		if s.q and t >= s.q[2] then local qd = qk[s.q[1]] or (type(s.q[1]) == "string" and #s.q[1] == 1 and s.q[1]:upper()) or nil; if qd then fc.FishQTEResponse:Fire(qd) end; s.q = nil end
		-- Spam skill thuần: lần lượt Z, X, C, V... cứ 0.05 giây một lệnh, KHÔNG kiểm tra Energy, máu, cooldown hay khoá
		-- (chỉ tạm ngừng khi đang chờ trả lời minigame WASD để không phá minigame)
		if not s.q and t >= nk and #ks > 0 then
			fi = fi % #ks + 1
			mv:Fire(ks[fi][1], ks[fi][2])
			kt.nf += 1
			nk = t + 0.05
		end
		if t >= kt.at then
			if kt.nf > 0 then
				zx(`[Skill] Last 20s | Fires {kt.nf}`)
			end
			kt.nf, kt.at = 0, t + 20
		end
		if t >= nc and t >= s.sw and t >= s.bs then
			sq = sq % 65535 + 1
			fc.FishReelPull:Fire(sq)
			nc = math.max(nc, t - 0.01) + 1 / 6 + 0.005
		end
		task.wait()
	end
	return nil
end

local ra = {"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythical", "Divine", "Huge"}

local md
do
	local mdStubs = {
		RodModifiers = {Resolve = function() return {} end},
	}

	md = function(...)
		local p = {...}
		local x = game:GetService("ReplicatedStorage")
		for _, n in p do
			x = x:FindFirstChild(n)
			if not x then
				local st = mdStubs[p[#p]]
				if st then return st end
				error(`Module Missing: {n}`)
			end
		end
		return require(x)
	end
end

-- Rainbow Boss: config mới bỏ joinsPerWindow/craftsPerWindow/WindowSeconds, chỉ chặn khi chắc chắn đã hết lượt
rawset(rv, "sbFull", function(sc, cf, nw, kind)
	local ok, r = pcall(function()
		local c = md("Data", "Config", "SuperBossConfig")
		local ws = c.WindowSeconds or cf.WindowSeconds
		local lim = kind == "Join" and (cf.joinsPerWindow or cf.stealsPerWindow) or cf.craftsPerWindow
		if not lim then return false end
		return md("Shared", "Lib", "raidWindow").Used(sc[kind .. "WindowStart"] or 0, sc[kind .. "Count"] or 0, nw, ws) >= lim
	end)
	return ok and r == true
end)

-- Boss divine: mỗi boss chỉ được thưởng 3 lần mỗi ngày (BossRewards[id] = {Count, WindowStart})
rawset(rv, "bossFull", function(id)
	local ok, full, used = pcall(function()
		local e = (pd().BossRewards or {})[id]
		if not e then return false, 0 end
		local nw = workspace:GetServerTimeNow()
		local o2, u = pcall(function() return md("Shared", "Lib", "raidWindow").Used(e.WindowStart or 0, e.Count or 0, nw, 86400) end)
		if not (o2 and type(u) == "number") then u = (nw - (e.WindowStart or 0) < 86400) and (e.Count or 0) or 0 end
		return u >= 3, u
	end)
	return ok and full == true, ok and used or 0
end)

rawset(rv, "stName", function(n)
	if type(n) ~= "number" then return tostring(n) end
	rv.__stc = rv.__stc or {}
	if rv.__stc[n] then return rv.__stc[n] end
	local pri, oth = {}, {}
	pcall(function()
		for _, m in game:GetService("ReplicatedStorage").Data.Enums:GetChildren() do
			if m:IsA("ModuleScript") then
				local ok2, t = pcall(require, m)
				if ok2 and type(t) == "table" then
					local nm = m.Name:lower()
					local function scan(tb, pre)
						for k, v in pairs(tb) do
							if v == n and type(k) == "string" then
								table.insert((nm:find("spawn") or nm:find("travel") or nm:find("island")) and pri or oth, `{m.Name}.{pre}{k}`)
							end
						end
					end
					if t.Ok ~= nil then scan(t, "") end
					-- (v1.15.4) enum lồng (ví dụ SpawnEnums.SetSpawnStatus, SellEnums.Status): chỉ nhận bảng con có khóa Ok
					for k2, sub in pairs(t) do
						if type(k2) == "string" and type(sub) == "table" and sub.Ok ~= nil then scan(sub, k2 .. ".") end
					end
				end
			end
		end
	end)
	local l = #pri > 0 and pri or oth
	table.sort(l)
	local r = `{n}{#l > 0 and ` ({table.concat(l, "/"):sub(1, 120)})` or ""}`
	rv.__stc[n] = r
	return r
end)

rawset(rv, "rollHist", function()
	local g = getgenv and getgenv() or _G
	if g.__FmRollHist then return g.__FmRollHist end
	g.__FmRollHist = {}
	pcall(function()
		local p = "Ukoric/Configs/FishingMaster/GachaHistory.json"
		if isfile and isfile(p) then
			local t = game:GetService("HttpService"):JSONDecode(readfile(p))
			if type(t) == "table" then g.__FmRollHist = t end
		end
	end)
	return g.__FmRollHist
end)
rawset(rv, "rollSave", function()
	if not writefile then return end
	pcall(writefile, "Ukoric/Configs/FishingMaster/GachaHistory.json", game:GetService("HttpService"):JSONEncode(rv.rollHist()))
end)

local function fl() return md("Shared", "Lib", "FishStorageRules").GetState(pd()).isFull end

local function zn(p) return typeof(p) == "Vector3" and `{math.floor(p.X)}, {math.floor(p.Y)}, {math.floor(p.Z)}` or "None" end

local function ze(id)
	local ok, x = pcall(function() return md("Data", "Catalog").Fish.GetById(id) end)
	return ok and x and `{x.name} ({x.rarity})` or tostring(id)
end

-- HUD riêng: tên cá + máu (UI gốc của game không còn cập nhật khi script tự quăng cần)
do
	local genv = getgenv and getgenv() or _G
	if genv.__FmHud then pcall(function() genv.__FmHud:Destroy() end) end
	local function hn(n)
		if type(n) ~= "number" then return "?" end
		local t = tostring(math.floor(n)):reverse():gsub("(%d%d%d)", "%1,"):reverse()
		return (t:gsub("^,", ""))
	end
	pcall(function()
		local gui = Instance.new("ScreenGui")
		gui.Name, gui.ResetOnSpawn, gui.DisplayOrder, gui.IgnoreGuiInset = "FmHud", false, 50, true
		gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
		genv.__FmHud = gui
		local lb = Instance.new("TextLabel")
		lb.AnchorPoint, lb.Position, lb.Size = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 70), UDim2.fromOffset(300, 46)
		lb.BackgroundColor3, lb.BackgroundTransparency = Color3.fromRGB(15, 15, 15), 0.45
		lb.TextColor3, lb.TextSize, lb.Font = Color3.new(1, 1, 1), 15, Enum.Font.GothamMedium
		lb.TextWrapped, lb.Visible, lb.Text = true, false, ""
		lb.Parent = gui
		local uc = Instance.new("UICorner") uc.CornerRadius = UDim.new(0, 8) uc.Parent = lb
		task.spawn(function()
			while gui.Parent do
				local f = genv.__FmF
				local st = type(f) == "table" and f.s
				if type(st) == "table" and st.id and (st.fp or st.rl) and not (st.cr or st.rr) then
					lb.Text = `{ze(st.id)}\nHP {hn(st.xh)} / {hn(st.xm)}`
					lb.Visible = true
				else
					lb.Visible = false
				end
				task.wait(0.1)
			end
		end)
	end)
end

local function zv(f, c, k, t)
	f.zv = f.zv or {}
	if f.zv[c] == k then return end
	f.zv[c] = k
	zx(t or k)
end

local function ns(id, p)
	local b, bd, bx
	for _, x in game:GetService("CollectionService"):GetTagged("Interactive") do
		if x:GetAttribute("InteractiveId") == id then
			local pa = (x:FindFirstChildWhichIsA("ProximityPrompt", true) or {}).Parent
			local q = pa and (pa:IsA("BasePart") and pa.Position or pa:IsA("Attachment") and pa.WorldPosition) or x:IsA("Model") and x:GetPivot().Position or x:IsA("BasePart") and x.Position
			if q and (not bd or (q - p).Magnitude < bd) then b, bd, bx = q, (q - p).Magnitude, x end
		end
	end
	return b, bx
end

local sn = 0

local function sq(p, t)
	if sn >= 4 then return false end
	local dn = false
	sn += 1
	task.spawn(function()
		pcall(function() lp:RequestStreamAroundAsync(p, t) end)
		sn, dn = sn - 1, true
	end)
	local dl = os.clock() + t + 1
	repeat task.wait(0.1) until dn or os.clock() > dl
	return dn
end

local fz, cj, ut = {Enum.HumanoidStateType.Freefall, Enum.HumanoidStateType.FallingDown, Enum.HumanoidStateType.Ragdoll}, nil, nil

local function lc()
	local c = lp.Character
	local r, h = c and c:FindFirstChild("HumanoidRootPart"), c and c:FindFirstChildOfClass("Humanoid")
	if r and h and h.Health > 0 and r:IsA("BasePart") then return c, r, h end
	return nil
end

local function pz(p, cf)
	p.CFrame = cf
	p.AssemblyLinearVelocity, p.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
end

local function uc(j)
	if j.ca then j.ca:Disconnect(); j.cr:Disconnect() end
	for p, v in j.cc do pcall(function() p.CanCollide = v end) end
	for e, v in j.ss do pcall(function() j.h:SetStateEnabled(e, v) end) end
	j.c, j.h, j.ca, j.cr, j.cc, j.ss, j.pl = nil, nil, nil, nil, {}, {}, {}
end

local function ac(j, c, h)
	uc(j)
	j.c, j.h, j.pd = c, h, true
	for _, e in fz do j.ss[e] = h:GetStateEnabled(e); h:SetStateEnabled(e, false) end
	j.ca = c.DescendantAdded:Connect(function() j.pd = true end)
	j.cr = c.DescendantRemoving:Connect(function() j.pd = true end)
end

local function nx(j)
	local c, _, h = lc()
	if not c then return end
	if j.s >= 1e5 and j.oc and c ~= j.oc then error("Respawn", 0) end
	if c ~= j.c then ac(j, c, h) end
	if j.pd then
		j.pd, j.pl = false, {}
		for _, d in c:GetDescendants() do
			if d:IsA("BasePart") then
				if j.cc[d] == nil then j.cc[d] = d.CanCollide end
				table.insert(j.pl, d)
			end
		end
	end
	for _, p in j.pl do if p.CanCollide then p.CanCollide = false end end
	if h.Sit or h.SeatPart then h.Sit = false end
end

function U.hx(j, dt)
	local c, r, h = lc()
	if not c then
		if j.c then uc(j) end
		j.st = "Respawn"
		return
	end
	if j.s >= 1e5 and j.oc and c ~= j.oc then error("Respawn", 0) end
	if c ~= j.c then ac(j, c, h) end
	local d = j.p - r.Position
	local ar, fd = d.Magnitude <= j.s * dt, Vector3.new(d.X, 0, d.Z)
	j.lk = ar and j.fk or fd.Magnitude > 1e-3 and fd.Unit or j.lk
	j.st = ar and "Arrived" or "Moving"
	-- (v1.18.0) bị server kéo lại: nhân vật lệch xa vị trí vừa đặt ở frame trước
	if j.ex and os.clock() - (j.et or 0) < 0.5 and (r.Position - j.ex).Magnitude > (j.s >= 1e5 and 12 or 8) then
		U.pull(j, (r.Position - j.ex).Magnitude)
	end
	local tp = ar and j.p or r.Position + d.Unit * j.s * dt
	pz(r, CFrame.lookAlong(tp, j.lk))
	j.ex, j.et = tp, os.clock()
end

function U.sv(x)
	return x and tostring(x):sub(1, 28) or "-"
end

-- (v1.19.0) Cầu dao: 3 vòng lỗi mềm liên tiếp (mỗi vòng = 5 lỗi) khi đang theo đuổi cùng một mục tiêu => tắt công tắc mục tiêu đó
function U.brk(f, tg, why)
	U.bk = U.bk or {}
	U.bk[tg] = (U.bk[tg] or 0) + 1
	if U.bk[tg] >= 3 then
		U.bk[tg] = 0
		if f.off then f.off(tg, `Breaker: 3 Failed Rounds ({tostring(why):sub(1, 60)})`, true) end
		local Hk = getgenv().__FmHook
		if Hk then
			pcall(Hk.send, "Error", "Circuit Breaker", `Switched off **{tg}** after 3 failed rounds in a row.\nLast: {tostring(why):sub(1, 200)}`, 15548997, true, `brk{tg}`, 600)
		end
	end
end

-- (v1.18.0) 3 lần bị kéo lại trong 20s => chế độ chậm 5 phút (giới hạn tốc độ di chuyển 100 stud/s thay vì dịch tức thời)
function U.pull(j, dv)
	local now = os.clock()
	local t = U.pbt or {}
	U.pbt = t
	t[#t + 1] = now
	while #t > 0 and now - t[1] > 20 do table.remove(t, 1) end
	j.ex = nil
	if #t >= 3 and not (U.pbUntil and now < U.pbUntil) then
		U.pbUntil = now + 300
		U.pbn = (U.pbn or 0) + 1
		zx(`[Move] Position Pulled Back x{#t} In 20s ({math.floor(dv)} studs), Slow Mode 5 min (#{U.pbn})`)
		local Hk = getgenv().__FmHook
		if Hk then
			pcall(Hk.send, "Error", "Teleport Pulled Back", `Server pulled the character back {#t} times in 20s. Movement limited to 100 studs/s for 5 min (#{U.pbn}).`, 15105570, false, "pull", 1800)
		end
	end
end

local function cz(j, st, why)
	if j.dn then return end
	j.dn = true
	j.cs:Disconnect(); j.ch:Disconnect()
	pcall(uc, j)
	pcall(function()
		local _, r = lc()
		if r then r.AssemblyLinearVelocity, r.AssemblyAngularVelocity = Vector3.zero, Vector3.zero end
		if r and not j.nl and r.Position.Y < -10 then pz(r, CFrame.new(ut(r.Position) or Vector3.new(r.Position.X, 12, r.Position.Z)) * r.CFrame.Rotation) end
	end)
	j.st, j.why = st, why
	if cj == j then cj = nil end
end

local function mo(p, s, fk)
	if typeof(p) ~= "Vector3" or p.Magnitude ~= p.Magnitude or p.Magnitude == math.huge then return nil, "Move Failed: Bad Point" end
	if typeof(fk) == "Vector3" and not (fk.Magnitude > 1e-3) then fk = nil end
	if cj then
		cj.nl = true
		cj:Stop()
	end
	if U.pbUntil and os.clock() < U.pbUntil and s > 100 then s = 100 end
	local c, r, h = lc()
	if s < 1e5 and p.Y < -10 then p = ut(p) or Vector3.new(p.X, 12, p.Z) end
	if r and s < 1e5 and r.Position.Y < -10 then
		local u = ut(r.Position)
		if u then pz(r, CFrame.new(u) * r.CFrame.Rotation) end
	end
	local j = {st = "Moving", p = p, s = s, oc = c, cc = {}, ss = {}, pl = {}, lk = r and Vector3.new(r.CFrame.LookVector.X, 0, r.CFrame.LookVector.Z).Unit or -Vector3.zAxis}
	j.fk = fk or j.lk
	function j.Stop(x) cz(x or j, "Stopped") end
	if c then ac(j, c, h) end
	local rs = game:GetService("RunService")
	j.cs = rs.Stepped:Connect(function()
		local ok, e = pcall(nx, j)
		if not ok then cz(j, "Failed", `Move Failed: {e}`) end
	end)
	j.ch = rs.Heartbeat:Connect(function(dt)
		local ok, e = pcall(U.hx, j, dt)
		if not ok then cz(j, "Failed", `Move Failed: {e}`) end
	end)
	cj = j
	return j
end

local L -- khai báo trước: bo() (dòng ~1664) dùng L.Flags trước khi thư viện UI được tạo
local ap, hv, aq, xf

function U.gf(f, p, fk)
	for _ = 1, 4 do
		local _, r = lc()
		if not r then return nil, "No Character" end
		local d = p - r.Position
		if Vector3.new(d.X, 0, d.Z).Magnitude <= 2 then return true end
		if f.st ~= "Running" then return nil end
		local hi, j, e = Vector3.new(d.X, 0, d.Z).Magnitude > 50, nil, nil
		for i = hi and 1 or 3, 3 do
			local _, r2 = lc()
			if not r2 then return nil, "No Character" end
			local q = i == 1 and Vector3.new(r2.Position.X, 1000, r2.Position.Z) or i == 2 and Vector3.new(p.X, 1000, p.Z) or p
			if hi and i == 3 then sq(p, 10) end
			j, e = mo(q, hi and i ~= 2 and 1e6 or 30, fk)
			if not j then return nil, e end
			local dl = os.clock() + (q - r2.Position).Magnitude / 30 + 5
			repeat task.wait() until j.st == "Arrived" or j.dn or f.st ~= "Running" or os.clock() > dl
			if j.st ~= "Arrived" or f.st ~= "Running" then break end
		end
		local why = j.why
		j:Stop()
		if why then return nil, why end
		if f.st ~= "Running" then return nil end
		task.wait(0.5)
	end
	local _, r = lc()
	if r and Vector3.new(p.X - r.Position.X, 0, p.Z - r.Position.Z).Magnitude <= 2 then return true end
	return nil, "Move Timeout"
end

local go = U.gf

function U.gd(c, p)
	local rp = RaycastParams.new()
	rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, {c}
	local r = workspace:Raycast(p + Vector3.new(0, 20, 0), Vector3.new(0, -60, 0), rp)
	return r and Vector3.new(p.X, r.Position.Y + 3, p.Z) or p
end

local function lk(sr, kp)
	local d, ct, sc, st, hl = pd(), md("Data", "Catalog"), rv.SellController, {}, {}
	for _, r in sr do st[r] = true end
	for u, x in d.Inventory.Fishes do
		local fi = ct.Fish.GetById(x.fishId)
		if x.locked ~= true and (kp[u] or not (fi and st[fi.rarity] and (not x.isHuge or st.Huge))) then
			local s, v = sc:ToggleLock(u)
			if s ~= 0 or v ~= true then return hl, `Lock Failed: {x.fishId}` end
			table.insert(hl, u)
		end
	end
	return hl, nil
end

local function zb(sr, kp)
	local d, ct, st, n = pd(), md("Data", "Catalog"), {}, 0
	for _, r in sr do st[r] = true end
	for u, x in d.Inventory.Fishes do
		local fi = ct.Fish.GetById(x.fishId)
		if x.locked ~= true and not kp[u] and fi and st[fi.rarity] and (not x.isHuge or st.Huge) then n += 1 end
	end
	return n
end

local function uk(hl)
	local d, sc = pd(), rv.SellController
	for _, u in hl do
		local x = d.Inventory.Fishes[u]
		if x then
			local s, v = sc:ToggleLock(u)
			if s == 0 and v == true then s, v = sc:ToggleLock(u) end
			if s ~= 0 or v ~= false then return nil, `Unlock Failed: {x.fishId}` end
		end
	end
	return true, nil
end

local function tr(f)
	local c = lp.Character
	local h = c and c:FindFirstChild("HumanoidRootPart")
	if not h then return nil, "No Character" end
	local o, sw = h.CFrame, rv.Swimming and rv.Swimming:IsSwimming()
	local isl = rv.IslandRegionController:GetCurrentIslandId()
	local function ls(p)
		local q, x = ns("npc_fish_seller", p)
		local ii = x and x:GetAttribute("IslandId")
		if q and ii and isl and isl ~= "" and ii ~= isl then return nil end
		return q
	end
	local np = ls(o.Position)
	if not np then
		sq(o.Position, 5)
		np = ls(o.Position)
	end
	local hint = xf("npc_fish_seller", isl)
	if not np and hint then
		sq(hint, 8)
		np = ls(hint)
	end
	if not np then
		zx(`[Sell] No Fish Seller Near {zn(o.Position)}`)
		return "Auto Fish Failed: No Fish Seller"
	end
	f.pkt = 0
	local hl, e = lk(f.sr(), f.kp())
	zx(`[Sell] Start | Seller {zn(np)} | Table {hint and zn(hint) or "None"} | Rarity {table.concat(f.sr(), "/")} | Locked To Keep {#hl}{e and ` | {e}` or ""}`)
	if e then
		local _, ue = uk(hl)
		return nil, ue or e
	end
	local hd = f.hf and f.hf() and not f.bu
	local mv, sp = hd and hv or go, hd and Vector3.new(np.X, math.max(6, np.Y - 9.95), np.Z) or aq(c, np, o.Position)
	local w, we, s
	local left0 = zb(f.sr(), f.kp())
	local lastLeft, stall = left0, 0
	sp = sp or np + Vector3.new(0, 3, 0)
	-- v1.8.2: không hidden thì bay tới gần người bán, rồi đứng trùng vị trí NPC và giữ yên đến khi bán xong (hết giật)
	local hold
	local function stand()
		if hold and not hold.dn and hold.st == "Arrived" and cj == hold then return true end
		if hold then hold:Stop(); hold = nil end
		local _, r = lc()
		if not r then return nil, "No Character" end
		if ((r.Position - np) * Vector3.new(1, 0, 1)).Magnitude > 60 then
			local okm, em = mv(f, sp, Vector3.new(np.X - sp.X, 0, np.Z - sp.Z).Unit)
			if f.st ~= "Running" then return nil end
			local _, r2 = lc()
			if not r2 then return nil, "No Character" end
			if not okm and ((r2.Position - np) * Vector3.new(1, 0, 1)).Magnitude > 60 then return nil, em or "Move Timeout" end
		end
		local j, e = mo(np, 1e6, Vector3.new(np.X - sp.X, 0, np.Z - sp.Z))
		if not j then return nil, e end
		local dl = os.clock() + 2
		repeat task.wait() until j.st == "Arrived" or j.dn or f.st ~= "Running" or os.clock() > dl
		if j.dn then return nil, j.why or "Move Failed" end
		if j.st ~= "Arrived" then j:Stop(); return nil, "Move Timeout" end
		hold = j
		return true
	end
	local okl, erl = pcall(function()
	for i = 1, 8 do
		if hd then
			w, we = mv(f, sp, Vector3.new(o.LookVector.X, 0, o.LookVector.Z).Unit, math.min(sp.Y, 10))
		else
			w, we = stand()
		end
		if hd and not w and f.st == "Running" then zx(`[Hidden] Sell Move Failed: {we or "Unknown"}`) end
		if not w or f.st ~= "Running" then break end
		task.wait(i == 1 and 0.5 or 1)
		s = rv.SellController:SellAll()
		task.wait(0.3)
		local left, _, cr = zb(f.sr(), f.kp()), lc()
		zx(`[Sell] SellAll Answer {tostring(s)} | Try {i} | Left {left}/{left0} | Dist {cr and math.floor(((cr.Position - np) * Vector3.new(1, 0, 1)).Magnitude) or "?"} Dy {cr and math.floor(cr.Position.Y - np.Y) or "?"}`)
		-- (v1.17.0) SellEnums.Status: 1 = OutOfRange (đứng lại chỗ rồi thử tiếp), 8 = Busy (chờ rồi thử tiếp); mã khác dừng
		if s ~= 1 and s ~= 8 then break end
		if s == 8 then task.wait(1.5) end
		stall = left < lastLeft and 0 or stall + 1
		lastLeft = left
		if stall == 1 then task.wait(2) end
		if stall >= 2 then break end
	end
	end)
	if hold then
		local _, hr = lc()
		if hr then pz(hr, CFrame.new(sp) * hr.CFrame.Rotation) end
		hold:Stop()
		hold = nil
	end
	if not okl then error(erl, 0) end
	if (s == 1 or s == 8) and zb(f.sr(), f.kp()) < left0 then
		zx("[Sell] Partial: Sold Some, Answer 1 Remains, Continue Next Round")
		s = 0
	end
	local uo, ue = uk(hl)
	if f.st == "Running" and not sw then mv(f, hd and f.hp and f.hi == rv.IslandRegionController:GetCurrentIslandId() and f.hp or o.Position, Vector3.new(o.LookVector.X, 0, o.LookVector.Z).Unit, math.min(sp.Y, 10)) end
	if sw then f.rp = true end
	do
		local _, cr = lc()
		if cr and cr.Position.Y > 300 and f.st == "Running" then
			local gp = ut(cr.Position)
			if gp then
				mo(gp, 1e6)
				task.wait(0.2)
				zx(`[Sell] Recovered From Hover | {zn(gp)}`)
			else
				zx(`[Sell] Still High At {zn(cr.Position)}, No Ground Below`)
			end
		end
	end
	zx(`[Sell] End | Answer {tostring(s)} | Move {w and "Ok" or we or "Stopped"} | Unlock {uo and "Ok" or ue}`)
	if f.st ~= "Running" then return nil, nil end
	if not uo then return nil, ue end
	if not w then return nil, we or "Move Failed" end
	if s == 3 then return "Auto Fish Failed: Satchel Full" end
	if s ~= 0 then return nil, `Sell Status {rv.stName(s)}` end
	return nil, nil
end

local iz, ix, bn, bi = {}, {}, {}, {}
for _, x in {{"Starter Island", "island_starter"}, {"Jungle Island", "island_jungle"}, {"Desert Island", "island_desert"}, {"Snow Island", "island_snow"}, {"Volcanic Island", "island_volcano"}, {"Fossil Island", "island_fossil"}, {"Lotus Island", "island_lotus"}} do
	table.insert(iz, x[1])
	ix[x[1]] = x[2]
end
for _, x in {{"Truck", "truck"}, {"Red Truck", "red_truck"}} do
	table.insert(bn, x[1])
	bi[x[1]] = x[2]
end

local function ic() return rv.IslandRegionController:GetCurrentIslandId() end

local function rs(id, wd)
	local c, r = lc()
	local w = workspace:FindFirstChild("World")
	local il = w and w:FindFirstChild("Islands")
	local fo = il and il:FindFirstChild(id or ic())
	if not (c and fo) then return nil end
	local ip, o, rd, ct, rr, k = RaycastParams.new(), {}, Random.new(), r.Position, 150, 150
	ip.FilterType, ip.FilterDescendantsInstances = Enum.RaycastFilterType.Include, {il}
	if wd then
		for _, x in game:GetService("CollectionService"):GetTagged("IslandRegion") do
			if x:IsA("BasePart") and x:GetAttribute("islandId") == fo.Name then ct, rr, k = x.Position, x.Size.X / 2, 400 end
		end
	end
	for i = 1, k do
		if i % 50 == 0 then task.wait() end
		local a, d = rd:NextNumber(0, math.pi * 2), rd:NextNumber(10, rr)
		local h = workspace:Raycast(Vector3.new(ct.X + math.sin(a) * d, 150, ct.Z + math.cos(a) * d), Vector3.new(0, -200, 0), ip)
		if h and h.Instance:IsDescendantOf(fo) and h.Position.Y > 3.5 and h.Position.Y < 20 then
			local g = h.Position
			for i = 0, 7 do
				local b = math.rad(i * 45)
				if not workspace:Raycast(Vector3.new(g.X + math.sin(b) * 12, 103, g.Z + math.cos(b) * 12), Vector3.new(0, -100, 0), ip) and tg({Position = g}) then
					table.insert(o, g + Vector3.new(0, 3, 0))
					break
				end
			end
		end
	end
	return #o > 0 and o[rd:NextInteger(1, #o)] or nil
end

-- (v1.27.0) Game đổi: đảo mở theo LEVEL, không còn quest mở đảo. requiredLevel lấy từ IslandConfig, không có thì ProgressionConfig.Islands.
function U.il(id)
	local c = md("Data", "Config", "IslandConfig")[id]
	local rl = type(c) == "table" and c.requiredLevel or nil
	if type(rl) ~= "number" then
		local ok, pg = pcall(md, "Data", "Config", "ProgressionConfig")
		local e = ok and type(pg) == "table" and type(pg.Islands) == "table" and pg.Islands[id] or nil
		rl = type(e) == "table" and e.requiredLevel or nil
	end
	return type(rl) == "number" and rl or nil
end
local function ul(id)
	local c, d = md("Data", "Config", "IslandConfig")[id], pd()
	if c and c.defaultUnlocked == true or d and d.UnlockedIslands and d.UnlockedIslands[id] == true then return true end
	local rl = U.il(id)
	return rl ~= nil and d ~= nil and (tonumber(d.Level) or 0) >= rl
end

local function rg(id)
	for _, x in game:GetService("CollectionService"):GetTagged("IslandRegion") do
		if x:IsA("BasePart") and x:GetAttribute("islandId") == id then return x.Position end
	end
	return nil
end

local hs = game:GetService("HttpService")

local function vi(p)
	local id = ic()
	if id ~= "" then return id end
	for _, x in game:GetService("CollectionService"):GetTagged("IslandRegion") do
		if x:IsA("BasePart") and (x.Position - p).Magnitude < x.Size.X / 2 then return x:GetAttribute("islandId") end
	end
	return ""
end

function U.uh(id)
	local c, r = lc()
	local w = workspace:FindFirstChild("World")
	local il = w and w:FindFirstChild("Islands")
	local fo = il and il:FindFirstChild(id)
	if not (c and fo) then return nil end
	local ct, rr = r.Position, 250
	for _, x in game:GetService("CollectionService"):GetTagged("IslandRegion") do
		if x:IsA("BasePart") and x:GetAttribute("islandId") == id then ct, rr = x.Position, x.Size.X / 2 end
	end
	local ip, o, rd = RaycastParams.new(), {}, Random.new()
	ip.FilterType, ip.FilterDescendantsInstances = Enum.RaycastFilterType.Include, {il}
	for _ = 1, 400 do
		local a, d = rd:NextNumber(0, math.pi * 2), math.sqrt(rd:NextNumber()) * rr
		local h = workspace:Raycast(Vector3.new(ct.X + math.sin(a) * d, 500, ct.Z + math.cos(a) * d), Vector3.new(0, -520, 0), ip)
		if h and h.Instance:IsDescendantOf(fo) and h.Position.Y > 3.5 then table.insert(o, h.Position) end
	end
	table.sort(o, function(a, b) return a.Y > b.Y end)
	for i, g in o do
		if i % 20 == 0 then task.wait() end
		local q = Vector3.new(g.X, -35, g.Z)
		if tg({Position = q}) then return q, g.Y end
	end
	return nil
end

ut = function(p)
	local w = workspace:FindFirstChild("World")
	local il, ip = w and w:FindFirstChild("Islands"), RaycastParams.new()
	if not il then return nil end
	ip.FilterType, ip.FilterDescendantsInstances = Enum.RaycastFilterType.Include, {il}
	local h = workspace:Raycast(Vector3.new(p.X, 500, p.Z), Vector3.new(0, -520, 0), ip)
	return h and h.Position + Vector3.new(0, 3, 0)
end

hv = function(f, p, fk, ty)
	local _, r0 = lc()
	local dh = r0 and ((p - r0.Position) * Vector3.new(1, 0, 1)).Magnitude or 0
	-- (v1.23.0) cùng đảo (trong 500 stud, cả hai đầu nằm trên đất của đảo): chui xuống rồi trượt ngang dưới đất, không bay lên Y=1000.
	-- Khác đảo / đang ở trên cao / ngoài biển: đường cũ.
	local ug = r0 and dh <= 500 and r0.Position.Y < 200 and ic() ~= "" and ut(r0.Position) ~= nil and ut(p) ~= nil
	if ug then
		ty = -35
	elseif dh > 50 then
		ty = 1000
	end
	if r0 then zx(`[Hidden] Move {ug and "Underground" or ty == 1000 and "Sky" or "Near"} | {math.floor(dh)} Studs`) end
	for i = 1, 3 do
		local _, r = lc()
		if not r then return nil, "No Character" end
		local q = i == 1 and Vector3.new(r.Position.X, ty, r.Position.Z) or i == 2 and Vector3.new(p.X, ty, p.Z) or p
		if i == 3 and ty == 1000 then sq(p, 10) end
		local j, e = mo(q, i == 2 and 30 or 1e6, fk)
		if not j then return nil, e end
		local dl = os.clock() + (q - r.Position).Magnitude / 30 + 5
		repeat task.wait() until j.st == "Arrived" or j.dn or f.st ~= "Running" or os.clock() > dl
		if j.dn then return nil, j.why or "Move Failed" end
		if f.st ~= "Running" then return nil end
		if j.st ~= "Arrived" then return nil, "Move Timeout" end
	end
	return true
end

ap = function(c, np, p, d)
	if d == 0 then return np end
	local u = Vector3.new(p.X, np.Y, p.Z) - np
	return U.gd(c, np + (u.Magnitude > 0.1 and u.Unit or Vector3.xAxis) * (d or 6))
end

aq = function(c, np, p, rd, ip)
	local w = workspace:FindFirstChild("World")
	local il = w and w:FindFirstChild("Islands")
	rd = rd or 10
	if not ip and il then
		ip = RaycastParams.new()
		ip.FilterType, ip.FilterDescendantsInstances = Enum.RaycastFilterType.Include, {il}
	end
	if ip then
		local u = Vector3.new(p.X - np.X, 0, p.Z - np.Z)
		local a0 = u.Magnitude > 0.1 and math.atan2(u.X, u.Z) or 0
		local function gs(i, hz)
			local a = a0 + math.rad((i % 2 == 0 and 1 or -1) * math.ceil(i / 2) * 22.5)
			local h = workspace:Raycast(np + Vector3.new(math.sin(a), 0, math.cos(a)) * hz + Vector3.new(0, 20, 0), Vector3.new(0, -60, 0), ip)
			return h and h.Material ~= Enum.Material.Water and math.abs(h.Position.Y + 3 - np.Y) <= 6 and h.Position + Vector3.new(0, 3, 0) or nil
		end
		for i = 0, 15 do
			local hz = rd - 0.05
			for _ = 1, 4 do
				local s = gs(i, hz)
				if not s then break end
				local m = (s - np).Magnitude
				if m <= rd and m >= rd - 0.1 then return s end
				hz = math.sqrt(math.max((rd - 0.05) ^ 2 - (s.Y - np.Y) ^ 2, 0))
			end
		end
		for k = math.floor(rd) - 1, 4, -1 do
			for i = 0, 15 do
				local s = gs(i, k)
				if s and (s - np).Magnitude <= rd then return s end
			end
		end
	end
	return ap(c, np, p, 0)
end

local function an(f, c, np, p, rd)
	if f.hf() then
		local sp = Vector3.new(np.X, math.max(6, np.Y - (rd or 10) + 0.05), np.Z)
		return hv(f, sp, nil, math.min(sp.Y, 10))
	end
	local sp = aq(c, np, p, rd)
	return go(f, sp, Vector3.new(np.X - sp.X, 0, np.Z - sp.Z).Unit)
end

function U.bv(k)
	local a = game:GetService("ReplicatedStorage"):FindFirstChild("Assets")
	local m = a and a:FindFirstChild("Cars")
	m = m and m:FindFirstChild(k)
	m = m and m:FindFirstChild("Model")
	return m and m:GetAttribute("Speed")
end

local function gb(f, k)
	local c, r = lc()
	local cf = workspace:FindFirstChild("Cars")
	if not c then return nil, "No Character" end
	if not cf then return nil, "No Cars Folder" end
	local nm = tostring(lp.UserId)
	local om = cf:FindFirstChild(nm)
	local ct = md("Data", "Catalog", "Car")
	local function pc() return ct[k] and ct[k].price or 0 end
	local function ok(x) return x and x:FindFirstChild("Main") and x:FindFirstChild("DSeat") and x:GetAttribute("Speed") == U.bv(k) and ((x.Main.Position - r.Position) * Vector3.new(1, 0, 1)).Magnitude < 500 end
	if ok(om) then
		zx(`[Boat] Use Own {k} At {zn(om.Main.Position)}`)
		return om
	end
	if pc() > (pd().Coin or 0) then k = "truck" end
	if ok(om) then
		zx(`[Boat] Use Own {k} At {zn(om.Main.Position)}`)
		return om
	end
	local mp, mx = ns("npc_car_merchant", r.Position)
	if not mp then
		zx(`[Boat] No Boat Merchant Near {zn(r.Position)}`)
		return nil, "No Boat Merchant"
	end
	local g, e = go(f, aq(c, mp, r.Position))
	if not g then
		zx(`[Boat] Walk To Merchant {zn(mp)} Failed: {e or "Stopped"}`)
		return nil, e
	end
	local P = md("Stardust").Packet
	P("SpawnCarEvent", P.String):Fire(`{k}/{mx:GetAttribute("IslandId")}`)
	local dl = os.clock() + 8
	repeat
		task.wait(0.2)
		local x = cf:FindFirstChild(nm)
		if x and x ~= om and x:FindFirstChild("Main") and x:FindFirstChild("DSeat") then
			zx(`[Boat] Spawned {k} At {mx:GetAttribute("IslandId")} {zn(x.Main.Position)}`)
			return x
		end
	until os.clock() > dl or f.st ~= "Running"
	zx(`[Boat] Spawn {k} At {mx:GetAttribute("IslandId")}: {f.st == "Running" and "Timeout" or "Stopped"}`)
	return nil, f.st == "Running" and "Boat Spawn Timeout" or nil
end

local function pq(m, v)
	for _, x in m and m:GetDescendants() or {} do
		if x:IsA("ProximityPrompt") then x.Enabled = v end
	end
end

local function sb(f, m)
	local c, r, h = lc()
	if not c then return nil, "No Character" end
	local ds = m:FindFirstChild("DSeat")
	local pp = m:FindFirstChild("RaidDrivePrompt", true) or ds and ds:FindFirstChildWhichIsA("ProximityPrompt", true)
	if not (ds and pp) then return nil, "No Boat Seat" end
	pq(m, true)
	if ds.Occupant == h then return true end
	local q = (r.Position - ds.Position) * Vector3.new(1, 0, 1)
	local g, e = go(f, ds.Position + Vector3.new(0, 3, 0) + (q.Magnitude > 0.1 and q.Unit or Vector3.xAxis) * 3)
	if not g then
		zx(`[Boat] Walk To Seat Failed: {e or "Stopped"}`)
		return nil, e
	end
	if cj then cj:Stop() end
	local dl, lc2 = os.clock() + 20, false
	repeat
		fireproximityprompt(pp)
		local d1 = os.clock() + 1
		repeat task.wait(0.1) until ds.Occupant == h or os.clock() > d1
		if ds.Occupant ~= h and not lc2 then
			lc2 = true
			rv.FishingController.FishLootConfirm:Fire()
			rv.FishingController.FishCancel:Fire()
		end
	until ds.Occupant == h or os.clock() > dl
	zx(`[Boat] Sit: {ds.Occupant == h and "Ok" or "Timeout"}{pp.Name == "RaidDrivePrompt" and " (Raid Drive)" or ""}{lc2 and " (Loot Confirm Sent)" or ""}`)
	if ds.Occupant ~= h then return nil, "Sit Timeout" end
	return true
end

local function dv(f, m, id, pt)
	local _, _, h = lc()
	local mn, ds = m:FindFirstChild("Main"), m:FindFirstChild("DSeat")
	local ap, ao = mn and mn:FindFirstChild("AlignPosition"), mn and mn:FindFirstChild("AlignOrientation")
	local cp = id and rg(id)
	if not (h and ds and ap and ao) then return nil, "Bad Boat" end
	if not cp and (id or not pt) then return nil, "No Island Region" end
	local sp, y, cc, sx = m:GetAttribute("Speed") or 30, ap.Position.Y, {}, {}
	for _, x in {m, lp.Character} do
		for _, p in x:GetDescendants() do
			if p:IsA("BasePart") then cc[p] = p.CanCollide end
			if p:IsA("Seat") or p:IsA("VehicleSeat") then table.insert(sx, p) end
		end
	end
	local w = workspace:FindFirstChild("World")
	local il, rp = w and w:FindFirstChild("Islands"), RaycastParams.new()
	rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, {il}
	local tp, to, er, cn, on, sh = Vector3.new(mn.Position.X, 0, mn.Position.Z), pt and Vector3.new(pt.X, 0, pt.Z) or Vector3.new(cp.X, 0, cp.Z), nil, nil, false, nil
	local hd, hl = (to - tp).Magnitude > 1e-3 and (to - tp).Unit or Vector3.new(mn.CFrame.LookVector.X, 0, mn.CFrame.LookVector.Z).Unit, math.max(mn.Size.X, mn.Size.Z) / 2 + 3
	cn = game:GetService("RunService").Stepped:Connect(function(_, dt)
		local ok, e = pcall(function()
			for _, x in sx do
				local c = x.Occupant and x.Occupant.Parent
				if c and c ~= lp.Character then
					for _, p in c:GetDescendants() do
						if p:IsA("BasePart") and cc[p] == nil then cc[p] = p.CanCollide end
					end
				end
			end
			for p in cc do
				if p.CanCollide then p.CanCollide = false end
			end
			local q = to - tp
			if q.Magnitude > 0.05 and not sh then
				hd = q.Unit
				local nx2 = tp + hd * math.min(q.Magnitude, sp * dt)
				local r = not pt and on and il and workspace:Raycast(Vector3.new(nx2.X, 103, nx2.Z) + hd * hl, Vector3.new(0, -100, 0), rp)
				if r then sh = r.Position else tp = nx2 end
			end
			ap.Position, ao.CFrame = Vector3.new(tp.X, y, tp.Z), CFrame.Angles(0, math.atan2(-hd.X, -hd.Z), 0)
		end)
		if not ok then er = `Boat Drive Failed: {e}`; cn:Disconnect() end
	end)
	local lb, lt, dl, dn = math.huge, os.clock(), os.clock() + (to - tp).Magnitude / sp * 1.5 + 30, false
	local t0 = os.clock()
	zx(`[Boat] Drive To {id or "Point"} | From {zn(mn.Position)} | To {zn(to)} | {pt and "Point" or "Island"} | Speed {sp}`)
	while f.st == "Running" and not er do
		task.wait(0.25)
		if ds.Occupant ~= h then er = "Left Boat"; break end
		on = ic() == id
		if sh then
			task.wait(0.5)
			dn = true
			break
		end
		if on and not pt then
			local mp, mx = ns("npc_car_merchant", mn.Position)
			local nq = mp and mx:GetAttribute("IslandId") == id and Vector3.new(mp.X, 0, mp.Z)
			if nq and nq ~= to then to, lb = nq, math.huge end
		end
		local d = (Vector3.new(mn.Position.X, 0, mn.Position.Z) - to).Magnitude
		if d < lb - 1 then lb, lt = d, os.clock() end
		if d < (pt and 3 or 15) or on and not pt and os.clock() - lt > 2 then dn = true; break end
		if os.clock() - lt > 4 then er = "Boat Stuck" end
		if os.clock() > dl then er = "Boat Timeout" end
	end
	if cn.Connected then cn:Disconnect() end
	for p, v in cc do pcall(function() p.CanCollide = v end) end
	local dd = os.clock() + 3
	while ds.Occupant == h and os.clock() < dd do
		h.Sit, h.Jump = false, true
		task.wait(0.2)
	end
	local _, r = lc()
	zx(`[Boat] Drive End: {er or dn and "Arrived" or "Stopped"} | At {zn(mn.Position)} | {math.floor(os.clock() - t0)} s{sh and " | Shore" or ""}`)
	local hj = r and mo(r.Position, 30)
	task.wait(1)
	if er or not dn then
		if hj then hj:Stop() end
		return nil, er
	end
	return true, sh
end

local zy = {on = false, rq = false, nt = 0, ss = 0, fr = {}, wl = {}, hu = {}, nm = {}, hp = -1e9}
local zj = `Ukoric/Configs/FishingMaster/{lp.Name}_Safe.json`
pcall(function()
	local d = hs:JSONDecode(readfile(zj))
	if type(d) ~= "table" or d.JobId ~= game.JobId then return end
	for k, t in {RealPlayers = zy.wl, HubUsers = zy.hu} do
		for _, x in type(d[k]) == "table" and d[k] or {} do
			if type(x) == "table" and tonumber(x.UserId) then t[tonumber(x.UserId)], zy.nm[tonumber(x.UserId)] = x.Seen or true, x.Name end
		end
	end
end)
local function zf()
	local o = {JobId = game.JobId, RealPlayers = {}, HubUsers = {}}
	for k, t in {RealPlayers = zy.wl, HubUsers = zy.hu} do
		for u in t do
			local p = game:GetService("Players"):GetPlayerByUserId(u)
			zy.nm[u] = p and p.Name or zy.nm[u]
			table.insert(o[k], {Name = zy.nm[u] or "?", UserId = u, Seen = type(t[u]) == "string" and t[u] or nil})
		end
	end
	pcall(function()
		for _, x in {"Ukoric", "Ukoric/Configs", "Ukoric/Configs/FishingMaster"} do
			if not isfolder(x) then makefolder(x) end
		end
		writefile(zj, hs:JSONEncode(o))
	end)
end
-- Tự cập nhật toạ độ NPC: quét NPC thật đang có trong map, lưu cache (theo phiên bản game) để dùng khi NPC chưa được tải
do
	local CS, HS = game:GetService("CollectionService"), game:GetService("HttpService")
	local path = "Ukoric/Configs/FishingMaster/NpcCache.json"
	local db, dirty, lastSave = {}, false, 0
	pcall(function()
		if isfile and isfile(path) then
			local t = HS:JSONDecode(readfile(path))
			if type(t) == "table" and t.ver == game.PlaceVersion and type(t.npc) == "table" then db = t.npc end
		end
	end)
	local function put(il, id, p)
		db[il] = db[il] or {}
		local o = db[il][id]
		if not o or math.abs(o[1] - p.X) + math.abs(o[3] - p.Z) > 1 then
			db[il][id] = {math.floor(p.X * 10) / 10, math.floor(p.Y * 10) / 10, math.floor(p.Z * 10) / 10}
			dirty = true
			zx(`[NPC] Updated {il} {id} {math.floor(p.X)}, {math.floor(p.Y)}, {math.floor(p.Z)}`)
		end
	end
	rawset(rv, "npcScan", function()
		for _, x in CS:GetTagged("Interactive") do
			local id, il = x:GetAttribute("InteractiveId"), x:GetAttribute("IslandId")
			if type(id) == "string" and type(il) == "string" then
				local p = x:IsA("Model") and x:GetPivot().Position or x:IsA("BasePart") and x.Position
				if p then put(il, id, p) end
			end
		end
		-- điểm spawn Rainbow Boss (dùng để gợi ý tải map)
		local w = workspace:FindFirstChild("World")
		local isl = w and w:FindFirstChild("Islands")
		local sb = isl and isl:FindFirstChild("island_lotus") and isl.island_lotus:FindFirstChild("SuperBoss")
		for _, y in sb and sb:GetChildren() or {} do
			if y:IsA("BasePart") then put("island_lotus", "__superboss", y.Position) break end
		end
		if dirty and writefile and os.clock() - lastSave > 10 then
			dirty, lastSave = false, os.clock()
			pcall(writefile, path, HS:JSONEncode({ver = game.PlaceVersion, npc = db}))
		end
	end)
	rawset(rv, "npcPos", function(il, id)
		local e = db[il] and db[il][id]
		return e and Vector3.new(e[1], e[2], e[3]) or nil
	end)
	local genv = getgenv and getgenv() or _G
	local tok = {}
	genv.__FmNpcTok = tok
	task.spawn(function()
		while genv.__FmNpcTok == tok do
			pcall(rv.npcScan)
			task.wait(3)
		end
	end)
end

local wz = {island_starter = Vector3.new(-37.4, 11.1, 305.9), island_jungle = Vector3.new(-1161.1, 10.8, -61.9), island_desert = Vector3.new(-44.1, 10.1, -935.4), island_snow = Vector3.new(1171.7, 9.4, -266.5), island_volcano = Vector3.new(1772.5, 9.2, 1069.3), island_fossil = Vector3.new(-543.2, 10.6, 2172.3), island_lotus = Vector3.new(1180.8, 11.9, 2392.7)}

function U.wm(id)
	for _, x in game:GetService("CollectionService"):GetTagged("Interactive") do
		if x:GetAttribute("InteractiveId") == "npc_car_merchant" and x:GetAttribute("IslandId") == id then return x:IsA("Model") and x:GetPivot().Position or x:IsA("BasePart") and x.Position or rv.npcPos(id, "npc_car_merchant") or wz[id] end
	end
	return rv.npcPos(id, "npc_car_merchant") or wz[id]
end

local wv
if getgenv and getgenv().__FmW then pcall(getgenv().__FmW.Destroy, getgenv().__FmW) end
pcall(function()
	local pg, lt = lp:WaitForChild("PlayerGui"), rv.LoadingController
	local x = pg:WaitForChild("Loading", 10):Clone()
	local fr = x.Frame
	x.Name, x.Enabled, x.ResetOnSpawn, x.DisplayOrder = hs:GenerateGUID(false), false, false, 1000
	fr.BackgroundTransparency, fr.Background.Gradient.ImageTransparency, fr.Background.Rectangle.BackgroundTransparency, fr.ImageLabel.ImageTransparency = 0, 0, 0, 0
	fr.tips.Position, fr.Bar.Position = lt._originalTipsPos, lt._originalBarPos
	fr.Bar.MasteryText.Text = "Teleporting..."
	x.Parent = pg
	wv = x
end)
if getgenv then getgenv().__FmW = wv end

local wg, wk, wp, wo = 0, nil, 0, {}
local wt = {"Tips: Cast your bobber near ripple spots to catch rare fish!", "Tips: Different rods provide unique luck and strength boosts.", "Tips: Keep an eye on the tension bar to avoid snapping your line!", "Tips: Upgrade your bait at the bait shop to attract bigger fish.", "Tips: Perfect catches grant extra experience and rare materials.", "Tips: Check the weather! Some mythical fish only appear in storms.", "Tips: Visit the fish merchant to convert your catches into Coins & Gems.", "Tips: Explore distant islands once you discover their fast travel points.", "Tips: Rare auras and rod skins can be equipped to show off your style.", "Tips: Complete daily quests for bonus rewards and crates.", "Tips: Fill out your fish Index to track every species you've caught!"}

local function wc(v, ok)
	if not (wv and wv.Parent) then return end
	wg += 1
	local g, fr, ts, lt = wg, wv.Frame, game:GetService("TweenService"), rv.LoadingController
	local b, bg = fr.Bar, fr.Background
	pcall(function()
		if v then
			if wk then wk:Disconnect() end
			for _, x in wo do x:Cancel() end
			fr.BackgroundTransparency, bg.Gradient.ImageTransparency, bg.Rectangle.BackgroundTransparency, fr.ImageLabel.ImageTransparency = 0, 0, 0, 0
			b.Position, fr.tips.Position = UDim2.new(lt._originalBarPos.X.Scale, lt._originalBarPos.X.Offset, 1.25, 0), UDim2.new(lt._originalTipsPos.X.Scale, lt._originalTipsPos.X.Offset, 1.35, 0)
			b.Fill.Size, b.MasteryText.Text, wp, wv.Enabled = UDim2.fromScale(0, 1), "Loading game...", 0, true
			local cp, tp = 0, 0
			wk = game:GetService("RunService").RenderStepped:Connect(function(dt)
				tp = wp
				if tp > cp then cp = math.min(cp + math.max((tp - cp) * math.clamp(dt * 10, 0, 1), 5e-4), tp) end
				local t = os.clock()
				b.Fill.Size, b.Fish.Position, b.Fish.Rotation = UDim2.fromScale(cp, 1), UDim2.new(cp, 0, 0.5, math.sin(t * 10) * 3), math.sin(t * 12) * 10
			end)
			wo = {ts:Create(b.Shine, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {ImageTransparency = 0.25})}
			wo[1]:Play()
			ts:Create(b, TweenInfo.new(0.65, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = lt._originalBarPos}):Play()
			task.delay(0.08, function() ts:Create(fr.tips, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = lt._originalTipsPos}):Play() end)
			local ti3, op = math.random(1, #wt), lt._originalTipsPos
			fr.tips.Text = wt[ti3]
			task.spawn(function()
				while true do
					task.wait(2.5)
					if wg ~= g then return end
					ti3 = ti3 % #wt + 1
					local x = ts:Create(fr.tips, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = UDim2.new(op.X.Scale, op.X.Offset, op.Y.Scale - 0.035, op.Y.Offset)})
					x:Play()
					x.Completed:Wait()
					if wg ~= g then return end
					fr.tips.Text, fr.tips.Position = wt[ti3], UDim2.new(op.X.Scale, op.X.Offset, op.Y.Scale + 0.035, op.Y.Offset)
					ts:Create(fr.tips, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = op}):Play()
				end
			end)
			task.spawn(function()
				for k, x in {"Starting up...", "Building interface...", "Loading your data...", "Preparing gameplay..."} do
					task.wait(1)
					if wg ~= g then return end
					wp, b.MasteryText.Text = k * 0.22, x
				end
			end)
			return
		end
		if ok then wp = 1 end
		b.MasteryText.Text = ok and "Ready!" or "Teleport Failed"
		task.spawn(function()
			task.wait(ok and 0.4 or 1)
			if wg ~= g then return end
			ts:Create(fr.tips, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Position = UDim2.new(lt._originalTipsPos.X.Scale, lt._originalTipsPos.X.Offset, 1.35, 0)}):Play()
			task.delay(0.06, function() ts:Create(b, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Position = UDim2.new(lt._originalBarPos.X.Scale, lt._originalBarPos.X.Offset, 1.25, 0)}):Play() end)
			local q = TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
			ts:Create(bg.Gradient, q, {ImageTransparency = 1}):Play()
			ts:Create(bg.Rectangle, q, {BackgroundTransparency = 1}):Play()
			ts:Create(fr.ImageLabel, q, {ImageTransparency = 1}):Play()
			ts:Create(fr, TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 1}):Play()
			task.wait(1.5)
			if wg ~= g then return end
			if wk then wk:Disconnect() end
			for _, x in wo do x:Cancel() end
			wv.Enabled = false
		end)
	end)
end

function U.wy(f, id, mp, h, o)
	if cj then cj:Stop() end
	local r = h.Parent and h.Parent:FindFirstChild("HumanoidRootPart")
	if not r then return nil, "Warp Failed: No Character" end
	local sp, cf, ok, rg = md("Shared", "Lib", "SpawnPointDialogue"), CFrame.new(r.Position + Vector3.new(0, 1000, 0)), false, false
	local lx
	o.rc = rv.IslandRegionController.RegionChanged.OnClientEvent:Connect(function(x) if x == id then rg = true end end)
	o.hb = game:GetService("RunService").Heartbeat:Connect(function()
		if r.Parent then
			-- (v1.20.0) đếm số lần server kéo nhân vật khỏi vị trí vừa ghim (> 12 stud trong 0,5s)
			if o.px and os.clock() - o.pt < 0.5 and (r.Position - o.px).Magnitude > 12 then o.pulls = (o.pulls or 0) + 1 end
			r.AssemblyLinearVelocity, r.CFrame = Vector3.zero, cf
			o.px, o.pt = cf.Position, os.clock()
		end
	end)
	task.wait(0.3)
	cf = CFrame.new(mp.X, 1000, mp.Z)
	task.wait(0.6)
	cf = CFrame.new(mp + Vector3.new(4, 3, 0))
	task.wait(0.2)
	local d0 = os.clock() + 3
	repeat task.wait() until rg or os.clock() > d0 or f.st ~= "Running"
	o.rc:Disconnect()
	local npp = mp
	do
		local live
		local CS = game:GetService("CollectionService")
		local function fnd()
			for _, x in CS:GetTagged("Interactive") do
				if x:GetAttribute("InteractiveId") == "npc_car_merchant" and x:GetAttribute("IslandId") == id then
					return x:IsA("Model") and x:GetPivot().Position or x:IsA("BasePart") and x.Position or nil
				end
			end
		end
		local t1 = os.clock() + 3
		repeat
			live = fnd()
			if not live then task.wait(0.2) end
		until live or os.clock() > t1 or f.st ~= "Running"
		-- NPC chưa được tải: quét tải map quanh vùng đảo (3x3 điểm) cho tới khi thấy NPC
		if not live and f.st == "Running" then
			for _, z in CS:GetTagged("IslandRegion") do
				if live or f.st ~= "Running" then break end
				if z:IsA("BasePart") and z:GetAttribute("islandId") == id then
					local ex, ez = z.Size.X / 3, z.Size.Z / 3
					for gx = -1, 1 do
						for gz = -1, 1 do
							if live or f.st ~= "Running" then break end
							sq(Vector3.new(z.Position.X + gx * ex, 2, z.Position.Z + gz * ez), 4)
							live = fnd()
						end
					end
				end
			end
		end
		zx(`[Warp] {id} | NPC Table {zn(mp)} | NPC Live {zn(live)}`)
		if live and (live - mp).Magnitude > 3 then
			cf = CFrame.new(live + Vector3.new(4, 3, 0))
			task.wait(0.5)
		end
		npp = live or mp
	end
	-- (v1.15.4) Spawn Not Set (2) = OutOfRange dù tự báo ~4 stud: chờ server nhận vị trí rồi ghi khoảng cách thực
	-- (v1.20.0) lần thử lại: tiến sát NPC bằng cách đi dần (~20 stud/s) thay vì dịch tức thời
	-- (v1.20.3) tắt thử nghiệm đi dần: báo cáo v1.20.1 cho thấy không giúp (cùng OutOfRange), trong khi v1.17.0 thử lại sau khi đứng yên lại thành công
	if false and f.wwalk and f.st == "Running" then
		local tp = npp + Vector3.new(3, 3, 0)
		cf = CFrame.new(npp + Vector3.new(24, 3, 0))
		task.wait(0.6)
		local t0 = os.clock()
		while f.st == "Running" and os.clock() - t0 < 4 do
			local cur = cf.Position
			local dv = tp - cur
			if dv.Magnitude < 1 then break end
			local dt = task.wait()
			cf = CFrame.new(cur + dv.Unit * math.min(dv.Magnitude, 20 * dt))
		end
	end
	task.wait(0.7)
	-- (v1.20.2) liệt kê các Interactive gần nhân vật (tối đa 6, trong 60 stud) để biết NPC đặt spawn thật của đảo
	pcall(function()
		local near = {}
		for _, x in game:GetService("CollectionService"):GetTagged("Interactive") do
			local pp = x:IsA("Model") and x:GetPivot().Position or x:IsA("BasePart") and x.Position or nil
			if pp and r.Parent then
				local dd = (pp - r.Position).Magnitude
				if dd <= 60 then near[#near + 1] = {tostring(x:GetAttribute("InteractiveId")), math.floor(dd)} end
			end
		end
		table.sort(near, function(a, b) return a[2] < b[2] end)
		local o2 = {}
		for i = 1, math.min(#near, 6) do o2[i] = `{near[i][1]} {near[i][2]}` end
		zx(`[Warp] {id} | Near Interactives {#o2 > 0 and table.concat(o2, ", ") or "None"}`)
	end)
	zx(`[Warp] {id} | Before Set Spawn | Dist To NPC {r.Parent and math.floor((r.Position - npp).Magnitude) or "?"} | Pos {zn(r.Parent and r.Position)} | NPC {zn(npp)} | Pulled {o.pulls or 0} | Walk Off`)
	local dl, na = os.clock() + 24, 0
	local spk = md("Data", "Packets", "SpawnPackets").SetSpawnAtUnlockNPC
	local lx2, dlg
	while not ok and os.clock() < dl and f.st == "Running" do
		na += 1
		-- (1) hành động "Set Spawn" của hội thoại NPC (cách gốc của game)
		local dn2 = false
		task.spawn(function()
			local okd, ed = pcall(function() sp.CreateAction(true, {}, {}).on_select(function(x) lx2, dn2 = x, true end) end)
			dlg = okd and "Returned" or "Err " .. tostring(ed):sub(1, 70)
			dn2 = true
		end)
		local d1 = os.clock() + 2
		repeat task.wait(0.1) until dn2 or (pd() or {}).SpawnIsland == id or os.clock() > d1 or f.st ~= "Running"
		if (pd() or {}).SpawnIsland == id then ok = true end
		-- (2) gọi thẳng packet đặt spawn
		if not ok and f.st == "Running" then
			local fin, st = false, nil
			task.spawn(function()
				local s1, r1 = pcall(function() return spk:Fire() end)
				st = s1 and r1 or ("err:" .. tostring(r1):sub(1, 60))
				fin = true
			end)
			local d2 = os.clock() + 3
			repeat task.wait() until fin or os.clock() > d2
			lx = st
			local d5 = os.clock() + 1.5
			repeat task.wait(0.1) until (pd() or {}).SpawnIsland == id or os.clock() > d5 or f.st ~= "Running"
			if (pd() or {}).SpawnIsland == id then ok = true end
		end
		-- (v1.17.0) SetSpawnStatus: 1 NotReady (chờ), 2 OutOfRange (dịch sát NPC hơn rồi thử lại), 3 Locked (không thử nữa)
		if not ok and lx == 3 then break end
		if not ok and lx == 2 then
			-- (v1.20.3) 16:34 (v1.17.0): thất bại 3 lần rồi thử lại sau ~4s đứng yên thì Ok ngay lần đầu; không dịch lại, chỉ chờ server nhận vị trí
			task.wait(2.5)
		elseif not ok and lx == 1 then
			task.wait(1.5)
		end
		if not ok and na >= 6 then break end
		if not ok then task.wait(0.3) end
	end
	if ok then
		local d3 = os.clock() + 3
		repeat task.wait() until (pd() or {}).SpawnIsland == id or os.clock() > d3 or f.st ~= "Running"
	end
	o.hb:Disconnect()
	zx(`[Warp] {id} | Region Event {rg and "Yes" or "No"} | Set Spawn {ok and "Ok" or "Failed"} After {na} Tries | Result {rv.stName(lx)} | Dialogue {tostring(lx2)} {dlg or "Pending"} | Spawn Island {(pd() or {}).SpawnIsland or "?"}`)
	if f.st ~= "Running" then return nil end
	if not ok then return nil, `Warp Failed: Spawn Not Set ({rv.stName(lx)})` end
	if (pd() or {}).SpawnIsland ~= id then return nil, "Warp Failed: Spawn Island Unchanged" end
	local bc, tk, d4 = md("Controllers", "BackpackController"), false, os.clock() + 10
	while f.st == "Running" and os.clock() < d4 do
		local s, v = pcall(function() return bc.TeleportToSpawn:Fire() end)
		tk = s and v == true
		if tk then break end
		task.wait(0.5)
	end
	if f.st ~= "Running" then return nil end
	if not tk then return nil, "Warp Failed: Respawn Refused" end
	dl = os.clock() + 8
	repeat task.wait(0.2) until ic() == id and lc() or os.clock() > dl
	local _, wr = lc()
	zx(`[Warp] {id} | Respawn Ok | Island Now {ic() ~= "" and ic() or "Sea"} | At {zn(wr and wr.Position)}`)
	if ic() ~= id then return nil, "Warp Failed: Not On Island" end
	return true
end

local wb = true

local function wx(f, id)
	if not wb or not ul(id) then return nil end
	if os.clock() < (f.wbc or 0) then return nil, `Warp Paused {math.ceil(f.wbc - os.clock())}s` end
	-- Trước khi dịch chuyển: xác nhận loot và huỷ phiên câu (giống bước ngồi thuyền), tránh server từ chối vì đang trong phiên câu
	pcall(function()
		local fcw = rv.FishingController
		fcw.FishLootConfirm:Fire()
		fcw.FishCancel:Fire()
	end)
	task.wait(1)
	-- Gamepass Fast Travel (cổng dịch chuyển): ưu tiên nếu tài khoản có entitlement fast_travel
	if ((pd() or {}).Entitlements or {}).fast_travel == true and os.clock() >= (f.ftc or 0) and os.clock() >= ((f.ftx or {})[id] or 0) and ic() ~= id then
		zx(`[Warp] Fast Travel {ic() ~= "" and ic() or "Sea"} -> {id}`)
		wc(true)
		local arrived = false
		local pk = md("Data", "Packets", "FastTravelPackets").TravelToIsland
		-- (v1.15.1) Thử nghiệm: cổng Fast Travel có ProximityPrompt MaxDist 12, nên đứng sát cổng của đảo hiện tại trước khi gửi packet.
		-- (v1.20.0) Từ chối 2 lần khi đã đứng sát cổng thì bỏ Fast Travel tới đảo đích đó 10 phút (f.ftx[id]); bộ đếm theo từng đảo (f.ftf[id]).
		local function ftn()
			local cur = ic()
			if cur == "" then return nil end
			local _, r = lc()
			if not r then return nil end
			local CS = game:GetService("CollectionService")
			local function fndp()
				local best
				for _, x in CS:GetTagged("Interactive") do
					if x:GetAttribute("InteractiveId") == "fast_travel" and x:FindFirstAncestor(cur) then
						local pr = x:FindFirstChildWhichIsA("ProximityPrompt", true)
						local a = pr and pr.Parent or x
						local p = a:IsA("BasePart") and a.Position or a:IsA("Model") and a:GetPivot().Position
						if p and (not best or (p - r.Position).Magnitude < (best - r.Position).Magnitude) then best = p end
					end
				end
				return best
			end
			local tgt = fndp()
			f.ptl = f.ptl or {}
			if tgt then
				f.ptl[cur] = tgt
			elseif f.ptl[cur] then
				-- (v1.20.0) cổng chưa được tải (map streaming): yêu cầu tải quanh vị trí đã biết rồi tìm lại
				sq(f.ptl[cur], 4)
				tgt = fndp() or f.ptl[cur]
			else
				for _, z in CS:GetTagged("IslandRegion") do
					if tgt or f.st ~= "Running" then break end
					if z:IsA("BasePart") and z:GetAttribute("islandId") == cur then
						local ex, ez = z.Size.X / 3, z.Size.Z / 3
						for gx = -1, 1 do
							for gz = -1, 1 do
								if tgt or f.st ~= "Running" then break end
								sq(Vector3.new(z.Position.X + gx * ex, 2, z.Position.Z + gz * ez), 4)
								tgt = fndp()
							end
						end
					end
				end
				if tgt then f.ptl[cur] = tgt end
			end
			if not tgt then return nil end
			local d = math.floor((r.Position - tgt).Magnitude)
			if d <= 8 then return nil, d end
			if cj then cj:Stop() end
			local cf = CFrame.new(tgt + Vector3.new(0, 3, 4))
			local hb = game:GetService("RunService").Heartbeat:Connect(function()
				if r.Parent then r.AssemblyLinearVelocity, r.CFrame = Vector3.zero, cf end
			end)
			-- (v1.20.3) báo cáo v1.20.1: dịch <= 38 stud tới cổng thì Status 0, dịch >= 89 stud thì Status 2 (4/4 lần). Nghi server chưa nhận vị trí mới sau bước nhảy xa; giữ lâu hơn theo khoảng cách (tối đa 5s)
			task.wait(math.clamp(0.8 + d / 30, 0.8, 5))
			return hb, d
		end
		local okn, hb, nd = pcall(ftn)
		if not okn then
			zx(`[Warp] Fast Travel Near Portal Error: {tostring(hb):sub(1, 80)}`)
			hb, nd = nil, nil
		end
		-- (v1.20.2) thời gian kể từ lần Fast Travel trước (kiểm tra giả thuyết cooldown)
		local sinceTry = f.ftt and math.floor(os.clock() - f.ftt) or "-"
		local sinceOk = f.fto and math.floor(os.clock() - f.fto) or "-"
		f.ftt = os.clock()
		local fin, st, retried = false, nil, false
		task.spawn(function()
			-- (v1.15.4) SpyWarp: game gửi tham số thứ 2 kiểu boolean (true -> 3, rồi false -> 0 và tới đảo); trước đây script gửi số 0
			-- (v1.20.0) bỏ lần thử Fire(id, true): game gọi true trước và nhận 3 (từ chối), tham số này có thể là kiểu trả phí; chỉ dùng false
			local s1, r1 = pcall(function() return pk:Fire(id, false) end)
			-- (v1.20.3) Status 2 sau khi đã dịch tới cổng: giữ nguyên chỗ 3s rồi gửi lại một lần
			if s1 and r1 == 2 and hb and f.st == "Running" then
				retried = true
				task.wait(3)
				s1, r1 = pcall(function() return pk:Fire(id, false) end)
			end
			st = s1 and r1 or ("err:" .. tostring(r1):sub(1, 60))
			fin = true
		end)
		local d2 = os.clock() + 9
		repeat task.wait(0.1) until fin or os.clock() > d2 or f.st ~= "Running"
		if hb then hb:Disconnect() end
		local d3 = os.clock() + (type(st) == "number" and 10 or 8)
		repeat task.wait(0.2) until ic() == id or os.clock() > d3 or f.st ~= "Running"
		arrived = ic() == id
		zx(`[Warp] Fast Travel {id} | Status {st} | Arrived {arrived and "Yes" or "No"} | Island Now {ic() ~= "" and ic() or "Sea"} | Portal Dist {nd or "?"}{hb and " Moved" or ""} | Since Last Try {sinceTry}s | Since Last Ok {sinceOk}s{retried and " | Retried" or ""}`)
		-- (v1.20.0) bộ đếm theo đảo đích (trước đây là một biến chung f.ftn, 2 lần thất bại bất kỳ tắt luôn bước đứng sát cổng cho mọi đảo, dẫn tới Portal Dist ? và Status 2 lặp lại)
		if nd then
			f.ftf = f.ftf or {}
			if arrived then
				f.ftf[id] = 0
			else
				f.ftf[id] = (f.ftf[id] or 0) + 1
				if f.ftf[id] >= 2 then
					f.ftf[id] = 0
					f.ftx = f.ftx or {}
					f.ftx[id] = os.clock() + 600
					zx(`[Warp] Fast Travel To {id} Rejected Twice Near Portal, Skipping It For 10 min`)
				end
			end
		end
		if arrived then
			f.fto = os.clock()
			task.wait(1.5)
			wc(false, true)
			f.ftc, f.wbc, f.wbn = 0, 0, 0
			zx(`[Warp] {id}: Arrived (Fast Travel)`)
			return true
		end
		f.ftc = os.clock() + 20
		zx("[Warp] Fast Travel Failed, Using Spawn Warp, Fast Travel Paused 20 s")
		wc(false, false)
		if f.st ~= "Running" then return nil end
	end
	local mp = U.wm(id)
	if not mp then return nil, "Warp Failed: No Boat Merchant" end
	local ok, e = nil, nil
	zx(`[Warp] Start {ic() ~= "" and ic() or "Sea"} -> {id}`)
	wc(true)
	local wtries = 0
	while f.st == "Running" do
		local dl, h = os.clock() + 8, nil
		repeat
			local _, _, x = lc()
			h = x
			if not h then task.wait(0.2) end
		until h or os.clock() > dl or f.st ~= "Running"
		if not h then continue end
		local o: {hb: RBXScriptConnection?, rc: RBXScriptConnection?} = {}
		local s
		f.wwalk = wtries >= 1
		s, ok, e = pcall(U.wy, f, id, mp, h, o)
		if o.hb then o.hb:Disconnect() end
		if o.rc then o.rc:Disconnect() end
		if not s then ok, e = nil, `Warp Failed: {ok}` end
		if ok or f.st ~= "Running" then break end
		wtries += 1
		if wtries >= 2 then
			f.wbn = (f.wbn or 0) + 1
			f.wbc = os.clock() + math.min(15 * f.wbn, 90)
			zx(`[Warp] {id}: {e or "Warp Failed"}, Giving Up, Warp Paused {math.floor(f.wbc - os.clock())} s`)
			break
		end
		zx(`[Warp] {id}: {e or "Warp Failed"}, Retrying`)
		task.wait(1)
	end
	wc(false, ok)
	if ok then f.wbn, f.wbc = 0, 0 end
	zx(`[Warp] {id}: {ok and "Arrived" or e or "Stopped"}`)
	return ok, e
end

do
	local xp = {island_starter = {npc_car_merchant = Vector3.new(-37.4, 11.1, 305.9), npc_daily_quest = Vector3.new(-4, 11.1, 305.3), npc_fish_seller = Vector3.new(-31.8, 19.6, 407), npc_gacha_aura = Vector3.new(-55.7, 55.3, 538.6), npc_gacha_book = Vector3.new(-32.8, 19.7, 432.3), npc_gacha_unit = Vector3.new(-177.2, 27, 420.5), npc_premium_skill = Vector3.new(-169.8, 22.2, 489), npc_rod_shop = Vector3.new(-29.7, 12, 354.2)}, island_desert = {npc_car_merchant = Vector3.new(-44.1, 10.1, -935.4), npc_daily_quest = Vector3.new(4.7, 10.4, -1078.1), npc_fish_seller = Vector3.new(35.5, 10.6, -1151.2), npc_rod_shop = Vector3.new(64.9, 10.4, -1130.4), npc_sage_yijiu = Vector3.new(3.6, 75.6, -1264.2), npc_unlock_island_3 = Vector3.new(-56.8, 10, -1021.6), npc_white_tiger = Vector3.new(87.1, 43.4, -1355.9)}, island_lotus = {npc_car_merchant = Vector3.new(1180.8, 11.9, 2392.7), npc_chu_xin_rod = Vector3.new(1096.9, 22.1, 2522.5), npc_daily_quest = Vector3.new(1170.5, 12, 2449), npc_fish_seller = Vector3.new(1142.1, 34, 2621.6), npc_gacha_aura = Vector3.new(1147.5, 34, 2658.5), npc_gacha_book = Vector3.new(1211.8, 24.5, 2486.5), npc_gacha_unit = Vector3.new(1291.4, 24.3, 2616.4), npc_premium_skill = Vector3.new(1158.8, 34, 2594), npc_rainbow_bait_crafter = Vector3.new(1010.8, 28.8, 2691.3), npc_super_boss_summoner = Vector3.new(982.4, 24.3, 2634.7), npc_unlock_island_7 = Vector3.new(1125.1, 12, 2416.7)}, island_jungle = {npc_car_merchant = Vector3.new(-1161.1, 10.8, -61.9), npc_daily_quest = Vector3.new(-1302.9, 11.1, -63.2), npc_fish_seller = Vector3.new(-1278.6, 10.9, -182.5), npc_rod_shop = Vector3.new(-1227.4, 11.9, -145.7), npc_unlock_island_2 = Vector3.new(-1268.8, 11.3, -110)}, island_snow = {npc_car_merchant = Vector3.new(1171.7, 9.4, -266.5), npc_daily_quest = Vector3.new(1309.7, 28.3, -361.4), npc_fish_seller = Vector3.new(1264.3, 27.7, -348.6), npc_giang_lao_snow = Vector3.new(1529.4, 143.6, -348.4), npc_phoenix = Vector3.new(1385, 11.7, -513.7), npc_raid_ticket = Vector3.new(1395.4, 27.6, -280.7), npc_rod_shop = Vector3.new(1331.6, 28.5, -330.1), npc_unlock_island_4 = Vector3.new(1239.5, 9.7, -322.6)}, island_volcano = {npc_azure_dragon = Vector3.new(2118.3, 121.9, 1295.5), npc_bamboo_rod = Vector3.new(1945.3, 18.9, 1295.6), npc_car_merchant = Vector3.new(1772.5, 9.2, 1069.3), npc_crimson_bead_rod = Vector3.new(1840.8, 9.8, 1101.2), npc_daily_quest = Vector3.new(1951.7, 9.6, 1071.7), npc_duan_gan_volcano = Vector3.new(1847.4, 12.8, 1227.3), npc_fish_seller = Vector3.new(1929.2, 9.7, 1094.7), npc_unlock_island_5 = Vector3.new(1885.8, 12.2, 1067.6)}, island_fossil = {npc_car_merchant = Vector3.new(-543.2, 10.6, 2172.3), npc_daily_quest = Vector3.new(-663, 15.5, 2316.5), npc_dread_fish_rod = Vector3.new(-886.2, 243.7, 2467.4), npc_fei_tian_fossil = Vector3.new(-872.8, 17.1, 2171.2), npc_fish_seller = Vector3.new(-757.8, 19, 2345.2), npc_ha_dieu_de_fossil = Vector3.new(-675.7, 72.9, 2267.1), npc_supreme_king = Vector3.new(-603.8, 186.4, 2541.9), npc_unlock_island_6 = Vector3.new(-555.2, 9.4, 2230.8)}}

	xf = function(id, il, a)
		local lv = rv.npcPos(il, id)
		if lv then return lv end
		if xp[il] and xp[il][id] then return xp[il][id] end
		if not a then return nil end
		for _, v in xp do
			if v[id] then return v[id] end
		end
		return nil
	end
end

local function wn(f, tp, tg)
	local _, r = lc()
	if not wb or not r then return nil end
	local bu, bd = nil, math.huge
	for id, p0 in wz do
		local p = rv.npcPos(id, "npc_car_merchant") or p0
		local d = ((p - tp) * Vector3.new(1, 0, 1)).Magnitude
		if d < bd and ul(id) then bu, bd = id, d end
	end
	local sv = ((r.Position - tp) * Vector3.new(1, 0, 1)).Magnitude - bd
	if not bu or ic() == bu or sv < 300 then return nil end
	zx(`[Travel] Warp To {bu} Before Sailing To {tg} | Saves {math.floor(sv)} Studs`)
	return wx(f, bu)
end

local function ti(f, id, k)
	if ic() == id then return true end
	local w, we = wx(f, id)
	if w or f.st ~= "Running" then return w end
	if we then f.nq = {Title = "Teleport", Text = `{we}, Sailing`} end
	if not ul(id) and (wz[id] or rg(id)) then wn(f, wz[id] or rg(id), id) end
	if f.st ~= "Running" then return nil end
	zx(`[Travel] Sail {ic() ~= "" and ic() or "Sea"} -> {id}{we and ` | Warp: {we}` or not ul(id) and " | Island Locked" or not wb and " | Instant Teleport Off" or ""}`)
	local function fx(x)
		zx(`[Travel] Sail To {id} Failed: {x or "Stopped"}`)
		return nil, x
	end
	local m, e = gb(f, k)
	if not m then return fx(e) end
	local g
	g, e = sb(f, m)
	if not g then return fx(e) end
	g, e = dv(f, m, id)
	if not g then return fx(e) end
	local c, r = lc()
	if not c then return fx("No Character") end
	local mp, mx = ns("npc_car_merchant", r.Position)
	local cp = mp and mx:GetAttribute("IslandId") == id and mp or e and e + ((e - r.Position) * Vector3.new(1, 0, 1)).Unit * 12 or rg(id)
	g, e = go(f, ap(c, cp, r.Position))
	if not g then return fx(e) end
	task.wait(0.5)
	if ic() ~= id then return fx("Not On Island") end
	zx(`[Travel] Sail Arrived {id}`)
	return true
end

function U.zm(p, wi)
	if zy.wl[p.UserId] then return true end
	local hm = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
	local an = hm and hm:FindFirstChildOfClass("Animator")
	for _, t in an and an:GetPlayingAnimationTracks() or {} do
		if t.WeightCurrent > 0.05 and t.Animation and wi[t.Animation.AnimationId] then
			zy.wl[p.UserId] = wi[t.Animation.AnimationId]
			local h = p.Character:FindFirstChild("HumanoidRootPart")
			zx(`[Safe] Real Player Seen: {p.Name} ({p.UserId}) | {wi[t.Animation.AnimationId]} | At {zn(h and h.Position)}`)
			zf()
			return true
		end
	end
	return false
end

function U.zg(p)
	if zy.hu[p.UserId] then return true end
	local hm = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
	local an = hm and hm:FindFirstChildOfClass("Animator")
	for _, t in an and an:GetPlayingAnimationTracks() or {} do
		if t.Animation and t.Animation.AnimationId:match("%d+$") == "180435571" and math.abs(t.Speed - 0.37) < 0.01 and t.WeightTarget < 0.05 then
			zy.hu[p.UserId] = true
			zx(`[Safe] Hub User Seen: {p.Name} ({p.UserId})`)
			zf()
			return true
		end
	end
	return false
end

local function zq(p)
	local hm = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
	local an = hm and hm:FindFirstChildOfClass("Animator")
	for _, t in an and an:GetPlayingAnimationTracks() or {} do
		if t.Animation and t.Animation.AnimationId:match("%d+$") == "180435571" and math.abs(t.Speed - 0.41) < 0.01 and t.WeightTarget < 0.05 then return true end
	end
	return false
end

function U.zw()
	local c, r = lc()
	local id = r and vi(r.Position) or ""
	local am = c and c:FindFirstChild("Animate")
	if not am then return false end
	local g = id ~= "" and os.clock() >= zy.ss and rg(id)
	if g then
		zy.ss = os.clock() + 10
		task.spawn(sq, Vector3.new(g.X, 2, g.Z), 5)
	end
	local wi, nr, cs = {}, false, game:GetService("CollectionService")
	for _, n in {"walk", "run", "jump"} do
		for _, x in am:FindFirstChild(n) and am[n]:GetChildren() or {} do
			if x:IsA("Animation") then wi[x.AnimationId] = n == "jump" and "Jump" or "Walk" end
		end
	end
	for _, p in game:GetService("Players"):GetPlayers() do
		local h = p ~= lp and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		if h then
			if zy.fr[p.UserId] == nil then
				local ok, v = pcall(lp.IsFriendsWith, lp, p.UserId)
				zy.fr[p.UserId] = ok and v == true
			end
			for _, x in zy.fr[p.UserId] == false and not U.zg(p) and U.zm(p, wi) and id ~= "" and cs:GetTagged("IslandRegion") or {} do
				if x:IsA("BasePart") and x:GetAttribute("islandId") == id and (x.Position - h.Position).Magnitude < x.Size.X / 2 then nr, zy.by = true, {p.Name, p.UserId, id, zy.wl[p.UserId]} end
			end
		end
	end
	return nr
end

local function zh()
	zy.nt = os.clock() + 30
	local b = zy.by or {}
	zx(`[Safe] Hop From {game.JobId:sub(1, 8)} | Real Player {b[1] or "?"} ({b[2] or "?"}) | Seen {b[4] == "Jump" and "Jumping" or "Walking"} | {b[3] or "?"} | {#game:GetService("Players"):GetPlayers()} Players`, true)
	local ok, r = pcall(function() return hs:JSONDecode((game :: any):HttpGet(`https://games.roblox.com/v1/games/{game.PlaceId}/servers/Public?sortOrder=Asc&limit=100`)) end)
	if not ok or type(r) ~= "table" or type(r.data) ~= "table" then return nil, "Hop Failed: Server List" end
	local o = {}
	for _, s in r.data do
		if type(s) == "table" and type(s.id) == "string" and s.id ~= game.JobId and tonumber(s.playing) and tonumber(s.maxPlayers) and s.playing < s.maxPlayers then table.insert(o, s.id) end
	end
	if #o == 0 then return nil, "Hop Failed: No Server" end
	local tp = game:GetService("TeleportService")
	local ds = o[math.random(1, math.min(5, #o))]
	zy.hp = os.clock()
	zx(`[Safe] Teleporting To {ds:sub(1, 8)}`, true)
	pcall(function() getgenv().__FmQueue() end)
	local tk, e = pcall(tp.TeleportToPlaceInstance, tp, game.PlaceId, ds, lp)
	if not tk then return nil, `Hop Failed: {e}` end
	task.wait(15)
	return nil, "Hop Failed: Teleport Timeout"
end

local function sa()
	local cs, n = game:GetService("CollectionService"), 0
	for _, x in cs:GetTagged("IslandRegion") do
		if x:IsA("BasePart") then sq(Vector3.new(x.Position.X, 2, x.Position.Z), 10) end
	end
	for _, x in cs:GetTagged("BossRegion") do
		if x:IsA("BasePart") then n += 1 end
	end
	return n
end

local function bq()
	local ev, pl, up, sa, ek, ew = rv.EventController and rv.EventController._active_events, md("Data", "Catalog", "Boss").Pools, false, nil, nil, nil
	for k, v in type(ev) == "table" and ev or {} do
		if pl[k] then
			local t = type(v) == "table" and tonumber(v.started_at)
			up, sa = true, t and math.max(sa or 0, t) or sa
			if not ew or t and t >= (tonumber(ew.started_at) or 0) then ek, ew = k, type(v) == "table" and v or {} end
		end
	end
	return up, sa, ek, ew
end

function U.br(f)
	if not bq() then
		f.bx = nil
		return nil
	end
	local function fd()
		local n = 0
		for _, x in game:GetService("CollectionService"):GetTagged("BossRegion") do
			local fx = x:IsA("BasePart") and x:FindFirstChild("BossSpawnerFX")
			n += 1
			if fx and fx:GetAttribute("BossSpawnerFXActive") == true and x ~= f.bx then return x, n end
		end
		return nil, n
	end
	local x, n = fd()
	if x or n >= 12 or os.clock() < (f.sc or 0) then return x end
	for _, z in game:GetService("CollectionService"):GetTagged("IslandRegion") do
		if f.st ~= "Running" then break end
		if z:IsA("BasePart") then
			sq(Vector3.new(z.Position.X, 2, z.Position.Z), 10)
			x = fd()
			if x then return x end
		end
	end
	f.sc = os.clock() + 5
	return nil
end

function U.zd(m)
	local mn = m and m:FindFirstChild("Main")
	if not mn then return nil end
	local cf, sz, rp, st, pt, bn = mn.CFrame, mn.Size, RaycastParams.new(), {}, {}, {}
	rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, {m}
	for _, x in m:GetDescendants() do
		if x:IsA("Seat") or x:IsA("VehicleSeat") then table.insert(st, x) end
	end
	for z = 0, sz.Z / 2, 0.5 do
		for x = -sz.X / 2, sz.X / 2, 0.5 do
			local o = cf:PointToWorldSpace(Vector3.new(x, 0, z))
			local h = workspace:Raycast(Vector3.new(o.X, cf.Position.Y + 20, o.Z), Vector3.new(0, -40, 0), rp)
			if h and h.Instance.CanCollide and h.Normal.Y > 0.95 then
				local k = math.floor(h.Position.Y * 2 + 0.5)
				bn[k] = (bn[k] or 0) + 1
				table.insert(pt, {h.Position, k})
			end
		end
	end
	local fk, fn = nil, 0
	for k, n in bn do
		if n > fn then fk, fn = k, n end
	end
	local c, b, bd = cf:PointToWorldSpace(Vector3.new(0, 0, sz.Z / 4)), nil, math.huge
	for _, v in pt do
		if math.abs(v[2] - fk) <= 1 then
			local fr = true
			for _, q in st do
				local l = q.CFrame:PointToObjectSpace(v[1])
				if math.abs(l.X) < q.Size.X / 2 + 0.75 and math.abs(l.Z) < q.Size.Z / 2 + 0.75 then fr = false; break end
			end
			local d = ((v[1] - c) * Vector3.new(1, 0, 1)).Magnitude
			if fr and d < bd then b, bd = v[1], d end
		end
	end
	return b
end

local function oz(m)
	local _, r, h = lc()
	if not (r and m and m.Parent) or h.SeatPart or rv.Swimming and rv.Swimming:IsSwimming() then return false end
	local rp = RaycastParams.new()
	rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, {m}
	return workspace:Raycast(r.Position, Vector3.new(0, -6, 0), rp) ~= nil
end

local function sd(f, m)
	local p = U.zd(m)
	if not p then return false end
	local g = U.gf(f, p + Vector3.new(0, 3, 0))
	if not g or f.st ~= "Running" then return false end
	if not mo(p + Vector3.new(0, 3, 0), 30) then return false end
	task.wait(1)
	return oz(m)
end

local function bw(f)
	local _, r = lc()
	if not r then return nil, "No Character" end
	local x = f.br
	local id = x and x.Parent and x.Parent.Parent and x.Parent.Parent.Name or ic()
	local np = ns("npc_fish_seller", r.Position)
	if not np and rg(id) then
		sq(Vector3.new(rg(id).X, 2, rg(id).Z), 10)
		np = ns("npc_fish_seller", r.Position)
	end
	if not np then return nil, "No Fish Seller" end
	local w = workspace:FindFirstChild("World")
	local il, ip = w and w:FindFirstChild("Islands"), RaycastParams.new()
	ip.FilterType, ip.FilterDescendantsInstances = Enum.RaycastFilterType.Include, {il}
	local d = (r.Position - np) * Vector3.new(1, 0, 1)
	local u, pt = d.Magnitude > 1 and d.Unit or Vector3.xAxis, nil
	for k = 10, math.max(300, d.Magnitude), 5 do
		local q = np + u * k
		if not workspace:Raycast(Vector3.new(q.X, 103, q.Z), Vector3.new(0, -100, 0), ip) then
			pt = q
			break
		end
	end
	if not pt then return nil, "No Water Near Fish Seller" end
	zx(`[Boss] Satchel Full, Sell Trip | Seller {zn(np)} | Water {zn(pt)}`)
	local m, e = gb(f, f.bk())
	if not m then return nil, e end
	local ok
	ok, e = sb(f, m)
	if not ok then return nil, e end
	ok, e = dv(f, m, id, pt)
	if ok then sd(f, m) end
	return ok, e
end

local function hz(f, y)
	local _, r = lc()
	if not r then return nil, "No Character" end
	local function sw() return rv.Swimming and rv.Swimming:IsSwimming() end
	if cj and not cj.dn and not sw() and r.Position.Y > y - 2 then return true end
	local j, e = mo(Vector3.new(r.Position.X, y, r.Position.Z), 30)
	if not j then return nil, e end
	local dl = os.clock() + 4
	repeat task.wait(0.1) until j.st == "Arrived" and not sw() or j.dn or f.st ~= "Running" or os.clock() > dl
	if j.dn then return nil, j.why or "Hover Failed" end
	if f.st ~= "Running" then return nil end
	if sw() then return nil, "Hover Failed: Still Swimming" end
	return true
end

function U.bo(f)
	local x
	-- Lazy Mode: Rainbow đứng cuối thứ tự nên không xét Celestial ở bước Boss này
	if f.rn() and not f.lz() and ul("island_lotus") and os.clock() >= (f.bl or 0) then
		local cf, nw = md("Data", "Config", "SuperBossConfig").Bosses.celestial_rainbow, workspace:GetServerTimeNow()
		if (f.s.rt or 0) > 0 then zv(f, "rt", f.s.rt, `[Rainbow] Spawned Signal At {os.date("%H:%M:%S", f.s.rt)}`) end
		local w = workspace:FindFirstChild("World")
		local il = w and w:FindFirstChild("Islands") and w.Islands:FindFirstChild("island_lotus")
		local sb = il and il:FindFirstChild("SuperBoss")
		if il and not sb and nw - (f.s.rt or -1e9) < cf.lifetimeSeconds and os.clock() >= (f.rs or 0) then
			f.rs = os.clock() + 10
			sq(rv.npcPos("island_lotus", "__superboss") or Vector3.new(1143, 2, 2674), 10)
			sb = il:FindFirstChild("SuperBoss")
		end
		for _, y in sb and sb:GetChildren() or {} do
			local fx = y:IsA("BasePart") and y:FindFirstChild("BossSpawnerFX")
			if fx and fx:GetAttribute("BossSpawnerFXActive") == true then x = y end
		end
		local sc = (pd().SuperBoss or {})[cf.id] or {}
		if x and (rv.sbFull(sc, cf, nw, "Join") or rv.bossFull(cf.fishId)) then
			zv(f, "bs", "rnone", "[Rainbow] Skip: No Attempts Left Today")
			x = nil
		end
	end
	if not x and not f.ab() then return nil end
	if not x then
		local up, sa, ek, ew = bq()
		if f.s.bv ~= nil then
			zx(`[Boss] Server Claim Signal: {tostring(f.s.bv)}`)
			f.s.bv = nil
		end
		if not up then
			f.s.bc = false
			if (tonumber(pd().LastBossKillSlot) or 0) < workspace:GetServerTimeNow() // 2400 * 2400 and os.clock() >= (f.bl or 0) then f.bx = nil end
			zv(f, "bs", "none", "[Boss] No Boss Event")
			return nil
		end
		local ex = ew and math.max(tonumber(ew.expire_at) or 0, tonumber(ew.admin_override_expire_at) or 0) or 0
		zv(f, "be", `{ek}{sa}`, `[Boss] Event {ek} | Started {sa and os.date("%H:%M:%S", sa) or "?"} | Ends {ex > 0 and os.date("%H:%M:%S", ex) or "?"}{ew and ew.admin_override_expire_at and " | Admin" or ""}`)
		local lk, ws = tonumber(pd().LastBossKillSlot) or 0, sa or workspace:GetServerTimeNow() // 2400 * 2400
		if f.s.bc then
			zv(f, "bs", "claimed", "[Boss] Skip: Server Says Claimed")
			return nil
		end
		if lk >= ws then
			zv(f, "bs", `killed{ws}`, `[Boss] Skip: Already Killed This Window (Last Kill {lk} >= Start {ws})`)
			return nil
		end
		local bpl = md("Data", "Catalog", "Boss").Pools[ek]
		if type(bpl) == "table" and bpl[1] then
			local qs = {}
			for _, e in bpl do
				if type(e) == "table" and e.id then qs[#qs + 1] = `{e.id}={select(2, rv.bossFull(e.id))}` end
			end
			zv(f, "bs", `qc{ek}{sa}`, `[Boss] Quota Check {ek} | Used {table.concat(qs, ", ")}`)
			local all = true
			for _, e in bpl do
				if type(e) == "table" and e.id and not rv.bossFull(e.id) then all = false end
			end
			-- ngoại lệ: quest skill đang cần hạ đúng boss này thì vẫn đánh dù đã đủ 3 lần thưởng
			local need = false
			if all and L.Flags.ka == true then
				local cqx = (pd().Quest or {}).Current or {}
				local cfx = (md("Data", "Config", "QuestConfig").Data or {})[cqx.Id] or {}
				local pgx = cqx.Progress or {}
				for _, t in cfx.trackers or {} do
					if t.fishId and (tonumber(pgx[t.field]) or 0) < t.target then
						for _, e in bpl do
							if type(e) == "table" and e.id == t.fishId then need = true end
						end
					end
				end
				local t1 = cfx.tracker
				if t1 and t1.fishKind == "Boss" and (tonumber(pgx[t1.field]) or 0) < t1.target then need = true end
			end
			if all and need then
				zv(f, "bs", `quotaneed{ek}`, `[Boss] Daily Limit Reached But Skill Quest Needs It ({bpl[1].id}), Continuing`)
			elseif all then
				zv(f, "bs", `quota{ek}`, `[Boss] Skip: Daily Reward Limit Reached ({bpl[1].id}) | Used {select(2, rv.bossFull(bpl[1].id))} / 3`)
				return nil
			end
		end
		if os.clock() < (f.bl or 0) then
			zv(f, "bs", `lock{f.bl}`, `[Boss] Skip: Miss Lockout {math.ceil(f.bl - os.clock())} s Left`)
			return nil
		end
		x = U.br(f)
		if not x then
			zv(f, "bs", "nf", `[Boss] Skip: Active Region Not Found ({#game:GetService("CollectionService"):GetTagged("BossRegion")} Regions Loaded)`)
			return nil
		end
	end
	local id, q = x.Parent and x.Parent.Parent and x.Parent.Parent.Name, Vector3.new(x.Position.X, 3, x.Position.Z)
	local _, r, h = lc()
	if not r then return nil, "No Character" end
	zv(f, "bs", `x{x:GetFullName()}`, `[Boss] Active Region {x.Name} On {id or "?"} | Center {zn(q)} | Me {zn(r.Position)} On {ic() ~= "" and ic() or "Sea"}`)
	f.br = x
	local sw = rv.Swimming and rv.Swimming:IsSwimming()
	local cm = workspace:FindFirstChild("Cars")
	cm = cm and cm:FindFirstChild(tostring(lp.UserId))
	local cn = cm and cm:FindFirstChild("Main") and ((cm.Main.Position - q) * Vector3.new(1, 0, 1)).Magnitude <= 42
	if (((r.Position - q) * Vector3.new(1, 0, 1)).Magnitude <= 40 or cn and oz(cm)) and not h.SeatPart then
		if cn and (oz(cm) and cj and not cj.dn or sd(f, cm)) then
			f.bm = cm
			pq(cm, false)
			zv(f, "bp", "deck", `[Boss] At Spot On Boat Deck | {zn(r.Position)}`)
			return q
		end
		if f.st ~= "Running" then return nil end
		local ok, e = hz(f, q.Y + 9)
		if not ok then return nil, e end
		zv(f, "bp", "hover", `[Boss] At Spot Hovering | {zn(r.Position)}{cn and " | Deck Failed" or " | No Boat Near"}`)
		return q
	end
	f.zv.bp = nil
	if not (f.hm or f.bb or sw or h.SeatPart) and ic() ~= "" and f.ao() and zb(f.sr(), f.kp()) > 0 then
		local hd, sf = tr(f)
		zx(`[Boss] Sell Before Boss: {hd or sf or "Done"}`)
		if f.st ~= "Running" then return nil end
		_, r, h = lc()
		if not r then return nil, "No Character" end
	end
	if not (f.hm or f.bb or sw or h.SeatPart) and ic() ~= "" then
		f.hm = {r.CFrame, ic()}
		zx(`[Boss] Home Saved {ic()} | {zn(r.Position)}`)
	end
	if f.bg ~= x then
		f.bg = x
		zx(`[Boss] Going To {x.Name} On {id or "?"}`)
	end
	if id and ic() ~= id and (wx(f, id) or not ul(id) and wn(f, q, id)) then
		_, r, h = lc()
		if not r then return nil, "No Character" end
	end
	if f.st ~= "Running" then return nil end
	local d = (r.Position - q) * Vector3.new(1, 0, 1)
	local m, e = gb(f, f.bk())
	if not m then return nil, e end
	local ok
	ok, e = sb(f, m)
	if not ok then return nil, e end
	local w, cs = workspace:FindFirstChild("World"), workspace:FindFirstChild("Cars")
	local il, ip, a0, pt = w and w:FindFirstChild("Islands"), RaycastParams.new(), math.floor(lp.UserId * 0.6180339887 % 1 * 8), nil
	ip.FilterType, ip.FilterDescendantsInstances = Enum.RaycastFilterType.Include, {il}
	for i = 0, 7 do
		local p, fr = q + Vector3.new(math.sin((a0 + i) * math.pi / 4), 0, math.cos((a0 + i) * math.pi / 4)) * 34, true
		for _, x in cs and cs:GetChildren() or {} do
			local mn = x.Name ~= tostring(lp.UserId) and x:FindFirstChild("Main")
			if mn and ((mn.Position - p) * Vector3.new(1, 0, 1)).Magnitude < 28 then fr = false; break end
		end
		if fr and (not il or not workspace:Raycast(p + Vector3.new(0, 100, 0), Vector3.new(0, -100, 0), ip)) then pt = p; break end
	end
	ok, e = dv(f, m, id, pt or q + (d.Magnitude > 1 and d.Unit or Vector3.xAxis) * 34)
	if not ok then return nil, e end
	f.bb = true
	if sd(f, m) then
		f.bm = m
		pq(m, false)
		zx(`[Boss] Trip Done, On Boat Deck | {zn(m.Main.Position)}{pt and "" or " | No Free Spot, Fallback"}`)
		return q
	end
	if f.st ~= "Running" then return nil end
	ok, e = hz(f, q.Y + 9)
	if not ok then return nil, e end
	zx(`[Boss] Trip Done, Deck Failed, Hovering | {zn(q)}`)
	return q
end

local qd = {
	{"unlock_island_2", "island_starter", "island_jungle", "Jungle Island", {RequiredCoin = 40000}},
	{"unlock_island_3", "island_jungle", "island_desert", "Desert Island", {RequiredCoin = 180000}},
	{"unlock_island_4", "island_desert", "island_snow", "Snow Island", {RequiredCoin = 900000, RequiredFish = 3}, {"Legendary", "island_desert"}},
	{"unlock_island_5", "island_snow", "island_volcano", "Volcanic Island", {RequiredCoin = 4000000, RequiredFishes = {frozen_crown_dragonfish = 1, frosttusk_seal = 1, frostmaw_monster = 1}}},
	{"unlock_island_6", "island_volcano", "island_fossil", "Fossil Island", {RequiredCoin = 15000000, RequiredFishes = {ancient_trihorn_fish = 1, stormblade_shark = 1, lavascale_dragonfish = 1}}},
}

local qt, qz, qm = {
	{"crimson_bead_rod", "island_volcano", "island_volcano", "Crimson Bead Rod", {RequiredFished = 0}, nil, "legacy_rod"},
	{"bamboo_rod", "island_volcano", "island_volcano", "Bamboo Rod", {RequiredBamboo = 0}, nil, "crimson_bead_rod", "island_jungle"},
	{"heaven_piercer_turtle_rod", "island_fossil", "island_fossil", "Heaven Piercer Turtle Rod", {RequiredFish = 0}, {"Legendary", "island_fossil"}, nil, "island_fossil"},
	{"zen_staff_rod", "island_fossil", "island_fossil", "Zen Staff Rod", {RequiredFish = 0}, nil, nil, "island_fossil"},
	{"dread_fish_rod", "island_fossil", "island_fossil", "Dread Fish Rod", {RequiredFish = 0}, {"Mythical", "island_fossil"}, nil, "island_fossil"},
	{"godslayer_rod_chain", "island_lotus", "island_lotus", "Godslayer Rod Chain", {}, nil, nil, nil, nil, {
		{"godslayer_rod_v1", "island_lotus", "island_lotus", "Godslayer Rod V1", {RequiredFish = 0}, nil, nil, "island_fossil"},
		{"diamond_dragon_rod", "island_lotus", "island_lotus", "Diamond Dragon Rod", {}},
		{"golden_beast_rod", "island_lotus", "island_lotus", "Golden Beast Rod", {}, nil, nil, "island_lotus"},
		{"godslayer_rod_v2", "island_lotus", "island_lotus", "Godslayer Rod V2", {}, nil, nil, nil, nil, nil, "island_snow"},
	}},
	{"taiji_hooking_art_v2", "island_snow", "island_snow", "Taiji Hooking Art V2 Upgrade", {}, nil, nil, "*", nil, nil, nil, true},
	{"heaven_earth_reversal", "island_desert", "island_desert", "Heaven & Earth Reversal", {}, nil, nil, nil, nil, nil, nil, true},
	{"one_hook_supreme_v2", "island_lotus", "island_lotus", "One Hook Supreme V2 Upgrade", {}, nil, nil, "island_lotus", nil, nil, nil, true},
	{"primordial_eight_trigrams_art", "island_snow", "island_snow", "Primordial Eight Trigrams Art", {}, nil, nil, "*", nil, nil, nil, true},
	{"ultimate_taiji_nine_palaces", "island_lotus", "island_snow", "Ultimate Taiji Nine Palaces Hook Art", {}, nil, nil, "*", nil, nil, nil, true},
	{"heaven_lifting_hook", "island_desert", "island_desert", "Heaven-Lifting Hook", {}, nil, nil, nil, nil, nil, nil, true},
	{"pure_yang_hooking_art", "island_volcano", "island_volcano", "Pure Yang Hooking Art", {}, nil, nil, "*", nil, nil, nil, true},
	{"upside_down_golden_hook", "island_jungle", "island_jungle", "Upside-Down Golden Hook", {}, nil, nil, "*", nil, nil, nil, true},
}, {}, {}
for _, q in qt do
	if not (q[12] or q[13]) then table.insert(qz, q[4]) end
	qm[q[4]] = q
end

local qg, qgz = {
	{"white_tiger", "island_desert", "island_desert", "White Tiger Soul", {RequiredFish = 3}, {"Legendary", "island_desert", 1000}, nil, "island_desert", true},
	{"phoenix", "island_snow", "island_snow", "Phoenix Soul", {RequiredFish = 3}, {"Legendary", "island_snow"}, nil, "island_snow", true},
	{"azure_dragon", "island_volcano", "island_volcano", "Azure Dragon Soul", {RequiredFish = 0, CatchWithSkill = 0}, {"Legendary", "island_volcano"}, nil, "island_volcano", true},
	{"supreme_king", "island_fossil", "island_fossil", "Supreme King Soul", {CatchWithSkill = 0, RequiredBooks = {}}, nil, nil, "island_fossil", true},
}, {}
for _, q in qg do table.insert(qgz, q[4]) end

local function qe(id, p)
	local r, c = table.clone(type(p) == "table" and p or {}), (md("Data", "Config", "QuestConfig").Data or {})[id]
	if not c then return r end
	local function st(k, v) if k ~= nil and v ~= nil and r[k] == nil then r[k] = v end end
	st("RequiredCoin", c.cost and c.cost.coin)
	st("RequiredFish", c.fish and c.fish.count)
	st("RequiredFishes", c.namedFish)
	st("RequiredBooks", c.books)
	st("RequiredBookCount", c.books and c.books.taiji_hooking_art)
	st("RequiredBamboo", c.items and c.items.bamboo_fragment)
	st("RequiredGem", c.cost and c.cost.gem)
	st("RequiredAny", c.fishAny)
	st("RequiredWeights", c.namedFishMinWeight)
	st("RequiredItems", c.items)
	st("Tr", c.tracker and {c.tracker} or c.trackers)
	if c.tracker then st(({CurrentFished = "RequiredFished", CurrentFish = "RequiredFish", CurrentKills = "RequiredKills", CurrentUsedSkill = "CatchWithSkill"})[c.tracker.field], c.tracker.target) end
	return r
end

-- (v1.25.0) Yêu cầu của quest chưa nhận: ưu tiên QuestConfig (giá/yêu cầu hiện tại của game); số cứng q[5] chỉ bù cho khóa mà config không có.
function U.pr(q)
	local r = qe(q[1], {})
	for k, v in q[5] or {} do
		if r[k] == nil then r[k] = v end
	end
	return r
end

local function qc(q, d, pr)
	local ct, n, ks, df, id, rr, qf = md("Data", "Catalog"), {}, {}, {}, q[1], q[6], md("Data", "Config", "QuestConfig")
	local wk, sw, fa = id == "unlock_island_6" and qf.UnlockIsland6MinWeightKg or pr.RequiredWeights or {}, ((qf.Data or {})[id] or {}).namedFishStrictWeight == true, pr.RequiredAny
	local function wo(x)
		local w, v = wk[x.fishId], x.weight or 0
		if not w then return id ~= "unlock_island_6" end
		return sw and v > w or not sw and v >= w
	end
	if rr then
		for _, x in (ct.Island.GetById(rr[2]) or {}).fishes or {} do df[x.fishId] = true end
	end
	local rf = rr and {["*"] = pr.RequiredFish or 1} or pr.RequiredFishes or {}
	for u, x in d.Inventory and d.Inventory.Fishes or {} do
		local fi = ct.Fish.GetById(x.fishId)
		local k = rr and fi and fi.rarity == rr[1] and df[x.fishId] and (x.weight or 0) >= (rr[3] or 0) and "*" or not rr and rf[x.fishId] and wo(x) and x.fishId
		if k and (n[k] or 0) < rf[k] then n[k], ks[u] = (n[k] or 0) + 1, true end
	end
	local ok, na = (d.Coin or 0) >= (pr.RequiredCoin or 0) and (d.Gem or 0) >= (pr.RequiredGem or 0), 0
	for k, v in rf do
		if (n[k] or 0) < v then ok = false end
	end
	if type(fa) == "table" then
		local sp3 = {}
		for _, lk in {false, true} do
			for u, x in d.Inventory and d.Inventory.Fishes or {} do
				local fi = ct.Fish.GetById(x.fishId)
				if na < (fa.count or 1) and not ks[u] and (not fa.distinct or not sp3[x.fishId]) and (x.locked == true) == lk and fi and (not fa.kind or fi.kind == fa.kind) and (not fa.rarity or fi.rarity == fa.rarity) and (not fa.minWeightExclusive or (x.weight or 0) > fa.minWeightExclusive) then na, ks[u], sp3[x.fishId] = na + 1, true, true end
			end
		end
		if na < (fa.count or 1) then ok = false end
	end
	if id == "crimson_bead_rod" and (pr.CurrentFished or 0) < (pr.RequiredFished or 1) then ok = false end
	if (id == "zen_staff_rod" or id == "godslayer_rod_v1") and (pr.CurrentFish or 0) < (pr.RequiredFish or 1) then ok = false end
	if id == "bamboo_rod" and md("Shared", "getItemCount")(d, "bamboo_fragment") < (pr.RequiredBamboo or 1) then ok = false end
	if (id == "azure_dragon" or id == "supreme_king") and (pr.CurrentUsedSkill or 0) < (pr.CatchWithSkill or (id == "azure_dragon" and 100 or 5)) then ok = false end
	if id == "phoenix" or id == "supreme_king" or id == "godslayer_rod_v2" then
		for b, v in id == "phoenix" and qf.PhoenixRequiredBooks or id == "supreme_king" and (pr.RequiredBooks or {rod_gate_20_percent = 1}) or pr.RequiredBooks or {} do
			if (((d.Inventory or {}).Books or {})[b] or 0) < v then ok = false end
		end
	end
	if q[12] then
		for b, v in pr.RequiredBooks or {} do
			if (((d.Inventory or {}).Books or {})[b] or 0) < v then ok = false end
		end
		for k, v in pr.RequiredItems or {} do
			if md("Shared", "getItemCount")(d, k) < v then ok = false end
		end
		for _, t in pr.Tr or {} do
			if (tonumber(pr[t.field]) or 0) < t.target then ok = false end
		end
	end
	return ok, ks
end

local function qn(f)
	local qd2 = md("Data", "Config", "QuestConfig").Data or {}
	for _, q in qd do
		if not qd2[q[1]] then continue end
		if not ul(q[3]) then return ul(q[2]) and not f.qx[q[1]] and q or nil end
	end
	return nil
end

local function qw(f, k, t, h)
	if f.qw[k] then return end
	f.qw[k], f.nq = true, {Title = h or "Rod Quest", Text = t}
end

local function qp(f)
	local q, d = f.qs(), pd()
	if not q or f.qx[q[1]] then return nil end
	if q[10] then
		local ir, c = md("Shared", "Lib", "questRules").IsCompleted, q[10]
		local x
		for _, y in c do
			if not ir(d, y[1]) then x = y break end
		end
		if not x then
			f.qx[q[1]], f.nq = true, {Title = "Rod Quest", Text = `{q[4]} Already Done`}
			return nil
		end
		if not ul(x[2]) then return qw(f, `i{q[1]}`, `Rod Quest Waiting: Island Locked`) end
		if x[1] == "diamond_dragon_rod" and not f.ab() then qw(f, `a{x[1]}`, "Rod Quest Waiting: Turn On Auto Boss For Boss Fish") end
		if x[1] == "godslayer_rod_v2" and (((d.Inventory or {}).Books or {}).ultimate_taiji_nine_palaces or 0) < 1 then return qw(f, `b{x[1]}`, "Rod Quest Waiting: No Ultimate Taiji Nine Palaces Hook Art Book") end
		q = x
		if f.qx[q[1]] then return nil end
	end
	if d.Quest and d.Quest.Done and d.Quest.Done[q[1]] then
		f.qx[q[1]], f.nq = true, {Title = "Rod Quest", Text = `{q[4]} Already Done`}
		return nil
	end
	if not ul(q[2]) then return qw(f, `i{q[1]}`, `Rod Quest Waiting: Island Locked`) end
	if q[7] and not (d.Rods and d.Rods[q[7]]) then return qw(f, `r{q[1]}`, `Rod Quest Waiting: No {q[7] == "legacy_rod" and "Legacy Rod" or "Crimson Bead Rod"}`) end
	local cfq = (md("Data", "Config", "QuestConfig").Data or {})[q[1]] or {}
	if cfq.fishAny and cfq.fishAny.kind == "Boss" and not (f.ab() or f.rn()) then qw(f, `a{q[1]}`, "Quest Waiting: Turn On Auto Boss For Boss Fish") end
	local cq = (d.Quest or {}).Current or {}
	if q[12] and cq.Id == q[1] then
		local pr = qe(q[1], cq.Progress)
		for _, t in pr.Tr or {} do
			if t.rodId and not (d.Rods or {})[t.rodId] and (tonumber(pr[t.field]) or 0) < t.target then qw(f, `r{q[1]}`, `Rod Quest Waiting: No {(md("Data", "Catalog").Rod.GetById(t.rodId) or {}).name or t.rodId}`) end
			if t.islandId and not ul(t.islandId) and (tonumber(pr[t.field]) or 0) < t.target then qw(f, `l{q[1]}{t.islandId}`, `Rod Quest Waiting: {q[4]} Needs {(md("Data", "Catalog").Island.GetById(t.islandId) or {}).name or t.islandId} Unlocked`) end
			if t.raid == true and (tonumber(pr[t.field]) or 0) < t.target then qw(f, `s{q[1]}`, `Rod Quest Waiting: {q[4]} Needs {t.target} {(md("Data", "Catalog").Skill.GetById(t.skillId or "") or {}).name or "Skill"} Uses In A Sea Raid`) end
			if t.fishKind == "Boss" and not (f.ab() or f.rn()) and (tonumber(pr[t.field]) or 0) < t.target then qw(f, `k{q[1]}`, "Rod Quest Waiting: Turn On Auto Boss Or Auto Rainbow Boss") end
		end
		local c4 = (md("Data", "Config", "QuestConfig").Data or {})[q[1]] or {}
		for _, x in c4.drops or {} do
			if x.fishId and md("Shared", "getItemCount")(d, x.itemId) < ((c4.items or {})[x.itemId] or 1) and not (x.fishId == "celestial_rainbow" and f.rn() or x.fishId ~= "celestial_rainbow" and f.ab()) then qw(f, `d{x.itemId}`, `Rod Quest Waiting: Turn On {x.fishId == "celestial_rainbow" and "Auto Rainbow Boss" or "Auto Boss"} For {(md("Data", "Catalog").Material.GetById(x.itemId) or {}).name or x.itemId}`) end
		end
	end
	return q
end

local function qk(d, ys)
	local r, dn, so = {}, (d.Quest or {}).Done or {}, (d.Inventory or {}).Souls or {}
	for _, q in qg do
		if table.find(ys or {}, q[4]) and not dn[q[1]] and so[q[1]] ~= true then table.insert(r, q) end
	end
	return r
end

local function qy(f)
	local d = pd()
	local cq = (d.Quest or {}).Current or {}
	local ls = qk(d, f.ys())
	for i, q in ls do
		if q[1] == cq.Id then table.insert(ls, 1, table.remove(ls, i)); break end
	end
	for _, q in ls do
		local id, pr = q[1], cq.Id == q[1] and qe(q[1], cq.Progress) or {}
		local fb = (pr.CurrentUsedSkill or 0) < (pr.CatchWithSkill or (id == "azure_dragon" and 100 or 5))
		local mb = {}
		for b, v in id == "phoenix" and md("Data", "Config", "QuestConfig").PhoenixRequiredBooks or id == "supreme_king" and not fb and (pr.RequiredBooks or {rod_gate_20_percent = 1}) or {} do
			if (((d.Inventory or {}).Books or {})[b] or 0) < v then table.insert(mb, (md("Data", "Catalog").Skill.GetById(b) or {}).name or b) end
		end
		table.sort(mb)
		if f.qx[id] then
			continue
		elseif not ul(q[2]) then
			qw(f, `yi{id}`, `Soul Quest Waiting: {q[4]} Island Locked`, "Soul Quest")
		elseif #mb > 0 then
			qw(f, `yb{id}`, `Soul Quest Waiting: {q[4]} Needs Books: {table.concat(mb, ", ")}`, "Soul Quest")
		elseif fb and (id == "azure_dragon" or id == "supreme_king") and (((d.Inventory or {}).Books or {})[id == "azure_dragon" and "one_hook_supreme" or "rod_gate_20_percent"] or 0) < 1 then
			qw(f, `ye{id}`, `Soul Quest Waiting: No {id == "azure_dragon" and "One Hook Supreme" or "Rod Gate 20%"} Book`, "Soul Quest")
		else
			return q
		end
	end
	return nil
end

local function qv(q)
	local d = pd()
	if not q then return {} end
	local cq = d.Quest and d.Quest.Current
	local _, ks = qc(q, d, cq and cq.Id == q[1] and qe(q[1], cq.Progress) or U.pr(q))
	return ks
end

function U.gn(q, ni, il)
	local id, g = ni or ((md("Data", "Config", "QuestConfig").Data or {})[q[1]] or {}).npcId or `npc_{q[1]}`, rg(il or q[3])
	local p = ns(id, Vector3.zero)
	if not p and g then
		sq(Vector3.new(g.X, 2, g.Z), 10)
		p = ns(id, Vector3.zero)
	end
	return p
end

function U.ub(b, v)
	local d = pd()
	local nd, re, li = v - md("Utils", "skillBookAvailability").GetCounts(d, b).available, d.Rods and d.Rods[d.RodEquip], nil
	for s, id in re and re.BookSlots or {} do
		if nd > 0 and id == b then
			local i = tonumber(tostring(s):match("%d+"))
			local x = i and rv.EquipmentsController.EquipMoveset:Fire("", i)
			if x ~= "Success" then return nil, `Unequip Book Failed: {x or "No Response"}` end
			local dl = os.clock() + 3
			repeat task.wait(0.2) until (((pd().Rods or {})[d.RodEquip] or {}).BookSlots or {})[s] ~= b or os.clock() > dl
			nd, li = nd - 1, i
			zx(`[Gear] Turn In Book Off {d.RodEquip} Slot{i}: {b}`)
		end
	end
	if nd > 0 then return nil, "Unequip Book Failed: Book On Another Rod" end
	return true, nil, li
end

function U.uz(f, q, ac)
	local qr, iu = rv.QuestController, q[1]:find("^unlock_island_") ~= nil
	local tt, px = iu and "Island Guide" or q[9] and "Soul Quest" or "Rod Quest", iu and "Unlock Island Failed" or q[9] and "Soul Quest Failed" or "Rod Quest Failed"
	local rw2 = ((((md("Data", "Config", "QuestConfig").Data or {})[q[1]] or {}).reward or {}).book) or ""
	local function vb() return ((pd().Inventory or {}).Books or {})[rw2] or 0 end
	local v0 = vb()
	local function dn() return md("Shared", "Lib", "questRules").IsCompleted(pd(), q[1]) or rw2 ~= "" and vb() > v0 or q[9] and ((pd().Inventory or {}).Souls or {})[q[1]] == true end
	if not ac then
		local a, m = qr:Accept(q[1])
		zx(`[Quest] Accept {q[1]}: {tostring(a)} {m or ""}`)
		if a ~= true then
			f.qx[q[1]], f.nq = true, {Title = tt, Text = `{px}: {m or "Accept Refused"}`}
			return true
		end
		local dl = os.clock() + 3
		repeat task.wait(0.2) until (pd().Quest or {}).Current and pd().Quest.Current.Id == q[1] or os.clock() > dl
		local cq = (pd().Quest or {}).Current
		if not (cq and cq.Id == q[1]) then return nil, "Quest Not Saved" end
		if q[11] then
			f.nq = {Title = tt, Text = `{q[4]} Quest Accepted`}
			return true
		end
		if not qc(q, pd(), qe(q[1], cq.Progress)) then
			f.nq = {Title = tt, Text = `{q[4]} Quest Accepted, Requirements Not Met`}
			return true
		end
	end
	local cq = (pd().Quest or {}).Current
	local _, ks = qc(q, pd(), cq and cq.Id == q[1] and qe(q[1], cq.Progress) or U.pr(q))
	for u in ks do
		local x = pd().Inventory.Fishes[u]
		if x and x.locked == true then
			local s, v = rv.SellController:ToggleLock(u)
			if s ~= 0 or v ~= false then
				f.qx[q[1]], f.nq = true, {Title = tt, Text = `{px}: Unlock Fish Failed`}
				return true
			end
		end
	end
	local bi2
	for b, v in q[1] == "phoenix" and md("Data", "Config", "QuestConfig").PhoenixRequiredBooks or qe(q[1], cq and cq.Id == q[1] and cq.Progress or {}).RequiredBooks or {} do
		local bo2, be2, bs2 = U.ub(b, v)
		if not bo2 then
			f.qx[q[1]], f.nq = true, {Title = tt, Text = `{px}: {be2}`}
			return true
		end
		if b == "taiji_hooking_art" then bi2 = bs2 end
	end
	local cp, m = qr:Complete(q[1])
	zx(`[Quest] Complete {q[1]}: {tostring(cp)} {m or ""}`)
	if cp ~= true then
		f.qx[q[1]], f.nq = true, {Title = tt, Text = `{px}: {m or "Complete Refused"}`}
		return true
	end
	local dl = os.clock() + 5
	repeat task.wait(0.2) until dn() or os.clock() > dl
	if not dn() then
		f.qx[q[1]], f.nq = true, {Title = tt, Text = `{px}: Not Completed`}
		return true
	end
	if getgenv().__FmHook then pcall(getgenv().__FmHook.quest, tt, q[1]) end
	if f.off and not iu then
		local okc2, why = pcall(function()
			local d3 = pd()
			if q[9] then
				if #qk(d3, f.ys()) == 0 then return "ya" end
			else
				local sel = f.qs()
				if sel and md("Shared", "Lib", "questRules").IsCompleted(d3, sel[1]) then return L.Flags.ka == true and "ka" or "qa" end
			end
		end)
		if okc2 and why then f.off(why, `{tt} Done, Switch Off`) end
	end
	if q[1] == "taiji_hooking_art_v2" then
		f.qx[q[1]] = true
		local d2 = pd()
		for sl, x in ((d2.Rods or {})[d2.RodEquip] or {}).BookSlots or {} do
			if not bi2 and x == "taiji_hooking_art" then bi2 = tonumber(tostring(sl):match("%d+")) end
		end
		local x = bi2 and rv.EquipmentsController.EquipMoveset:Fire("taiji_hooking_art_v2", bi2)
		if bi2 and x ~= "Success" then
			f.nq = {Title = tt, Text = `Got {q[4]}, Equip V2 Failed: {x or "No Response"}`}
			return true
		end
	end
	if q[9] and ({human = true, [""] = true})[pd().SoulEquip or ""] then
		local eo = rv.EquipmentsController.EquipmentEquip:Fire("soul", q[1])
		f.nq = {Title = tt, Text = eo == true and `Got {q[4]}, Equipped` or `Got {q[4]}, Equip Soul Failed`}
		return true
	end
	if q[12] then f.qx[q[1]] = true end
	f.nq = {Title = tt, Text = `{iu and "Unlocked" or "Got"} {q[4]}`}
	return true
end

function U.ug(f, q, ac)
	local cd = (md("Data", "Config", "QuestConfig").Data or {})[q[1]] or {}
	local il, ni = ac and q[11] or q[3], ac and q[11] and cd.turnInNpcId or cd.npcId or `npc_{q[1]}`
	local ok, e = ti(f, il, f.bk())
	if not ok then return nil, e or f.st == "Running" and "Move Failed" or nil end
	local np = U.gn(q, ni, il)
	if not np then return nil, "No Island Guide" end
	local c, rt = lc()
	if not rt then return nil, "No Character" end
	ok, e = an(f, c, np, rt.Position)
	if not ok then return nil, e or f.st == "Running" and "Move Failed" or nil end
	if f.st ~= "Running" then return nil end
	return U.uz(f, q, ac)
end

-- (v1.24.0) Auto Full: một nút cày từ người mới tới endgame. Dùng lại các chế độ sẵn có, tự chọn quest tiếp theo, tự bỏ qua quest bị kẹt.
U.fys = {}
for _, q in qg do table.insert(U.fys, q[4]) end

-- Quest Rod/Skill kế tiếp có thể làm: chưa xong, chưa bị đánh dấu hỏng, đảo đã mở, đã có rod yêu cầu, không đang bị tạm bỏ qua.
function U.fq(f)
	local d, now = pd(), os.clock()
	local dn = (d.Quest or {}).Done or {}
	f.fps = f.fps or {}
	local cur = ((d.Quest or {}).Current or {}).Id
	if cur then
		for _, q in qt do
			if q[1] == cur then return q end
			for _, x in q[10] or {} do
				if x[1] == cur then return q end
			end
		end
	end
	for _, q in qt do
		local id = q[1]
		local rl = (((md("Data", "Config", "QuestConfig").Data or {})[id]) or {}).requiredLevel or 0
		if not dn[id] and not f.qx[id] and (f.fps[id] or 0) < now and (d.Level or 0) >= rl and ul(q[2]) and (not q[7] or (d.Rods or {})[q[7]]) then return q end
	end
	return nil
end

-- Quest đang chọn mà chờ điều kiện (thiếu sách/tiền/cá...) quá 10 phút thì nhường quest khác 30 phút.
function U.fw(f)
	local q = f.qs()
	if not q then return end
	f.fps, f.fpt = f.fps or {}, f.fpt or {}
	local ok, r = pcall(qp, f)
	if ok and r then
		f.fpt[q[1]] = nil
		return
	end
	local t0 = f.fpt[q[1]] or os.clock()
	f.fpt[q[1]] = t0
	if os.clock() - t0 > 600 then
		f.fps[q[1]], f.fpt[q[1]] = os.clock() + 1800, nil
		zx(`[Full] Skip {q[4]} For 30 Min (Waiting Over 10 Min)`)
	end
end

-- Tiến độ để đọc trong Summary: đảo, quest Rod/Skill, Soul, Boss
function U.fprog()
	local d = pd()
	local dn, so = (d.Quest or {}).Done or {}, (d.Inventory or {}).Souls or {}
	local isl, rd, rt, sd, st, sl, bd, bt = 0, 0, 0, 0, 0, 0, 0, 0
	for _, n in iz do
		if ul(ix[n]) then isl += 1 end
	end
	for _, q in qt do
		for _, x in q[10] or {q} do
			if q[12] then
				st += 1
				if dn[x[1]] then sd += 1 end
			else
				rt += 1
				if dn[x[1]] then rd += 1 end
			end
		end
	end
	for _, q in qg do
		if dn[q[1]] or so[q[1]] == true then sl += 1 end
	end
	local seen = d.DiscoveredFish or {}
	for id, v in md("Data", "Catalog", "Fish") do
		if type(v) == "table" and v.kind == "Boss" then
			bt += 1
			if seen[id] then bd += 1 end
		end
	end
	local cfp, sp = md("Data", "Config", "PlayerConfig"), 0
	for _, v in d.StatPoints or {} do
		if type(v) == "number" then sp += v end
	end
	local free = ((cfp.StatPoints or {}).PointsPerLevel or 3) * (d.Level or 0) - sp
	local nr, nl2 = nil, math.huge
	for id, pg in md("Data", "Config", "ProgressionConfig").Rods or {} do
		if not (d.Rods or {})[id] and (pg.requiredLevel or 0) < nl2 then nr, nl2 = id, pg.requiredLevel or 0 end
	end
	return `Level {d.Level or 0}/{(cfp.Level or {}).MaxLevel or 1000} | Next Rod {nr and `{nr} (Lv {nl2})` or "None"} | Free Stat Points {free} | Islands {isl}/{#iz} | Rod Quests {rd}/{rt} | Skill Quests {sd}/{st} | Souls {sl}/{#qg} | Bosses {bd}/{bt}`
end

-- (v1.26.0) Máu/năng lượng: HP lấy từ Humanoid; Energy dò theo thuộc tính có chữ energy trên nhân vật/người chơi/Humanoid (chưa rõ nguồn thật, xem DumpStats mục 10).
function U.fv()
	local c, _, h = lc()
	if not h then return nil, nil end
	local hp = h.MaxHealth > 0 and h.Health / h.MaxHealth or nil
	local en
	for _, o in {c, lp, h} do
		local e, m
		for k, v in o:GetAttributes() do
			if type(v) == "number" then
				local n = tostring(k):lower()
				if n:find("energy") then
					if n:find("max") then m = v elseif not e then e = v end
				end
			end
		end
		if e and m and m > 0 then
			en = e / m
			break
		end
	end
	return hp, en
end

-- Nghỉ khi HP hoặc Energy < 20%: đứng im tới khi cả hai >= 90%.
function U.fa()
	local c, _, h = lc()
	local o = {}
	for _, x in {{"Char", c}, {"Player", lp}, {"Hum", h}} do
		local ob = x[2]
		if ob then
			for k, v in ob:GetAttributes() do
				local n = tostring(k):lower()
				if type(v) == "number" and (n:find("health") or n:find("hp") or n:find("energy") or n:find("stamina") or n:find("vital")) then
					o[#o + 1] = `{x[1]}.{k}={math.floor(v * 100) / 100}`
				end
			end
		end
	end
	local d = pd()
	for k, v in d or {} do
		local n = tostring(k):lower()
		if n:find("health") or n:find("hp") or n:find("energy") or n:find("vital") or n:find("stamina") then
			o[#o + 1] = `Data.{k}={type(v) == "number" and v or type(v)}`
		end
	end
	zx(`[Rest] Vitals Attrs: {#o > 0 and table.concat(o, ", ", 1, math.min(#o, 20)) or "None"} | Humanoid {h and `{math.floor(h.Health)}/{math.floor(h.MaxHealth)}` or "?"}`)
end

function U.fl(f)
	local hp, en = U.fv()
	if not f.fvd then f.fvd = true; pcall(U.fa) end
	zv(f, "fvs", `{hp and math.floor(hp * 10) or "?"}/{en and math.floor(en * 10) or "?"}`, `[Rest] Vitals HP {hp and math.floor(hp * 100) or "?"}% Energy {en and math.floor(en * 100) or "?"}%`)
	if not en then zv(f, "fve", "1", "[Rest] Energy Source Not Found, Using HP Only") end
	local low = (hp and hp < 0.2) or (en and en < 0.2)
	local ok = (not hp or hp >= 0.9) and (not en or en >= 0.9)
	if f.fvr then
		if ok then f.fvr = false end
	elseif low then
		f.fvr = true
		zx(`[Rest] HP {hp and math.floor(hp * 100) or "?"}% Energy {en and math.floor(en * 100) or "?"}% Below 20%, Standing Still Until 90%`)
	end
	return f.fvr == true
end

function U.uq(f, q)
	if not q then return nil end
	local d = pd()
	local cq = d.Quest and d.Quest.Current
	local ci = cq and cq.Id or ""
	local up, un, uc, cd = `Ukoric/Configs/FishingMaster/{lp.Name}_Unit.txt`, d.Units or {}, rv.UnitController, (md("Data", "Config", "QuestConfig").Data or {})[ci] or {}
	local ow, ue, uu = un.Owned or {}, un.Equipped or {}, (cd.tracker or {}).equippedUnitId or ((cd.drops or {})[1] or {}).equippedUnitId
	if uu and q[1] == ci then
		local hv, cx, un2 = false, nil, (md("Data", "Catalog").Unit.GetById(uu) or {}).name or uu
		for _, u in ue do
			if (ow[u] or {}).UnitId == uu then hv = true end
		end
		for u, x in ow do
			if not cx and x.UnitId == uu then cx = u end
		end
		if not hv and not cx then return qw(f, `uc{uu}`, `Rod Quest Waiting: No {un2} Unit`) end
		if not hv then
			local ou, o0 = #ue >= (un.Capacity or 1) and ue[#ue] or "", nil
			if isfile and isfile(up) then
				local rk, s0 = pcall(readfile, up)
				o0 = rk and s0 and s0:match("^([^\n]*)\n")
			end
			if ou ~= "" then
				local ok, r = uc:Unequip(ou)
				zx(`[Unit] Unequip {(ow[ou] or {}).UnitId or ou} For {un2}: {tostring(ok)} {r or ""}`)
				if not ok then
					f.qx[q[1]], f.nq = true, {Title = "Rod Quest", Text = `Rod Quest Failed: Unequip Unit {r or "No Response"}`}
					return true
				end
			end
			pcall(writefile, up, `{o0 or ou}\n{cx}`)
			local ok, r = uc:Equip(cx)
			zx(`[Unit] Equip {un2}: {tostring(ok)} {r or ""}`)
			if not ok then
				if ou ~= "" then uc:Equip(ou) end
				if not o0 then pcall(delfile, up) end
				f.qx[q[1]], f.nq = true, {Title = "Rod Quest", Text = `Rod Quest Failed: Equip {un2} {r or "No Response"}`}
				return true
			end
			f.nq = {Title = "Rod Quest", Text = `{un2} Joined The Team`}
		end
	elseif not uu and not f.qw.ur and isfile and isfile(up) then
		local rk, s = pcall(readfile, up)
		local ou, cx = (rk and s or ""):match("^([^\n]*)\n([^\n]*)")
		local ok, r = true, nil
		if cx and table.find(ue, cx) then ok, r = uc:Unequip(cx) end
		if ok and ou and ou ~= "" and ow[ou] and not table.find((pd().Units or {}).Equipped or {}, ou) then ok, r = uc:Equip(ou) end
		zx(`[Unit] Restore {ou and (ow[ou] or {}).UnitId or "None"}: {tostring(ok)} {r or ""}`)
		if ok then
			pcall(delfile, up)
			f.nq = {Title = "Rod Quest", Text = "Unit Team Restored"}
		else
			qw(f, "ur", `Restore Unit Failed: {r or "No Response"}`)
		end
	end
	if ci ~= "" and ci ~= q[1] then return nil end
	local rl = ((md("Data", "Config", "QuestConfig").Data or {})[q[1]] or {}).requiredLevel
	if ci ~= q[1] and rl and (d.Level or 0) < rl then
		qw(f, `l{q[1]}`, `Quest Waiting: {q[4]} Needs Level {rl} (Now {d.Level or 0})`)
		return nil
	end
	local pr = ci == q[1] and qe(q[1], cq.Progress) or U.pr(q)
	if not qc(q, d, pr) then
		if (q[1]:find("_inheritance$") or q[1] == "godslayer_rod_v1" or q[1] == "diamond_dragon_rod" or q[1] == "golden_beast_rod" or q[1] == "godslayer_rod_v2" or q[12]) and qc(q, d, setmetatable({RequiredCoin = 0, RequiredGem = 0, RequiredBooks = {}}, {__index = pr})) then
			local ms = {}
			if (d.Coin or 0) < (pr.RequiredCoin or 0) then table.insert(ms, `{pr.RequiredCoin} Coins`) end
			if (d.Gem or 0) < (pr.RequiredGem or 0) then table.insert(ms, `{pr.RequiredGem} Gems`) end
			for b, v in pr.RequiredBooks or {} do
				if (((d.Inventory or {}).Books or {})[b] or 0) < v then table.insert(ms, `{v} {(md("Data", "Catalog").Skill.GetById(b) or {}).name or b} Book`) end
			end
			qw(f, `m{q[1]}`, `Rod Quest Waiting: {q[4]} Needs {table.concat(ms, ", ")}`)
		end
		return nil
	end
	local _, rt = lc()
	if not rt then return nil, "No Character" end
	local o, oi = rt.CFrame, ic()
	zx(`[Quest] Trip {q[1]} To {ci == q[1] and q[11] or q[3]} | From {oi ~= "" and oi or "Sea"} | {ci == q[1] and "Accepted" or "Not Accepted"}`)
	local ok, e = U.ug(f, q, ci == q[1])
	local hk, he = true, nil
	if f.st == "Running" and oi ~= "" and ic() ~= oi then hk, he = ti(f, oi, f.bk()) end
	if hk and f.st == "Running" and ic() == oi and not f.hf() then hk, he = go(f, o.Position, Vector3.new(o.LookVector.X, 0, o.LookVector.Z).Unit) end
	zx(`[Quest] Trip {q[1]} End: {ok and "Ok" or e or "Stopped"} | Return {hk and "Ok" or he or "Stopped"}`)
	f.rp = f.rp or not hk
	return true, not ok and e or not hk and f.st == "Running" and (he or "Return Failed") or nil
end

local function lr(f, o, oi)
	local ok, e = true, nil
	if f.st == "Running" and oi ~= "" and ic() ~= oi then ok, e = ti(f, oi, f.bk()) end
	if ok and f.st == "Running" and ic() == oi and not f.hf() then ok, e = go(f, o.Position, Vector3.new(o.LookVector.X, 0, o.LookVector.Z).Unit) end
	f.rp = f.rp or not ok
	return ok, e
end

function U.lz(f)
	local gp = Vector3.new(1125.1, 12, 2416.7)
	local ok, e = ti(f, "island_lotus", f.bk())
	if not ok then return nil, e or f.st == "Running" and "Move Failed" or nil end
	sq(gp, 10)
	local c, rt = lc()
	if not rt then return nil, "No Character" end
	local np = ns("npc_unlock_island_7", gp) or gp
	ok, e = go(f, aq(c, np, rt.Position), Vector3.new(np.X - rt.Position.X, 0, np.Z - rt.Position.Z).Unit)
	if not ok then return nil, e or f.st == "Running" and "Move Failed" or nil end
	return f.st == "Running" or nil
end

local function lw(f)
	local ci, P = md("Shared", "getItemCount"), md("Stardust").Packet
	local cp, bf = P("Quest/CollectSnowFlower"):Response(P.Boolean8, P.String), 0
	zx(`[Lotus] Flowers Start | {ci(pd(), "snow_flower")} / 10`)
	while f.st == "Running" do
		local d = pd()
		local cq, ev = (d.Quest or {}).Current or {}, rv.EventController and rv.EventController._active_events
		local pr, n = cq.Progress or {}, ci(d, "snow_flower")
		if n >= 10 or cq.Id ~= "unlock_island_7" or pr.Step ~= 1 or not (type(ev) == "table" and ev.weather_rainbow_rain) then break end
		local wt = (pr.NextFlowerSpawnAt or 0) - workspace:GetServerTimeNow()
		if wt > 0 then
			task.wait(math.min(wt + 0.2, 6))
			continue
		end
		local function fp()
			local w = workspace:FindFirstChild("World")
			local sf = w and w:FindFirstChild("SnowFlowerSpawns")
			return sf and sf:FindFirstChild(tostring(pr.SpawnIndex))
		end
		local pt = fp()
		if not pt then
			sq(rg("island_snow") or Vector3.new(1310, 28, -361), 10)
			pt = fp()
		end
		if not (pt and pt:IsA("BasePart")) then return nil, `Lotus Flowers Failed: Spawn {pr.SpawnIndex} Missing` end
		local ok, e = go(f, pt.Position + Vector3.new(0, 3, 0))
		if not ok then return nil, e or f.st == "Running" and "Move Failed" or nil end
		if f.st ~= "Running" then break end
		local a, m = cp:Fire()
		zx(`[Lotus] Flower {pr.SpawnIndex}: {tostring(a)} {m or ""}`)
		if a == true then
			bf = 0
			local dl = os.clock() + 3
			repeat task.wait(0.15) until ci(pd(), "snow_flower") > n or os.clock() > dl
		else
			bf += 1
			if bf >= 3 then return nil, `Lotus Flowers Failed: {m or "Refused"}` end
		end
		task.wait(0.8)
	end
	zx(`[Lotus] Flowers End | {ci(pd(), "snow_flower")} / 10`)
	return true
end

function U.le()
	local d = pd()
	local cq = (d.Quest or {}).Current or {}
	return cq.Id == "unlock_island_7" and (cq.Progress or {}).Step == 2 and not ul("island_lotus") and md("Shared", "getItemCount")(d, "magma_essence") < 10
end

local function lq(f)
	if not ((md("Data", "Config", "QuestConfig").Data or {}).unlock_island_7) then return nil end
	if not (ul("island_fossil") and not ul("island_lotus")) or f.qx.unlock_island_7 then return nil end
	local d, ci = pd(), md("Shared", "getItemCount")
	local cq = (d.Quest or {}).Current or {}
	local ev = rv.EventController and rv.EventController._active_events
	local pr, n, m = cq.Progress or {}, ci(d, "snow_flower"), ci(d, "magma_essence")
	if cq.Id ~= "" and cq.Id ~= "unlock_island_7" then return nil end
	if cq.Id == "unlock_island_7" and pr.Step == 3 then
		local cs = ((md("Data", "Config", "QuestConfig").Data or {}).unlock_island_7 or {}).cost or {}
		local xg, xc, hg, hc = cs.gem or 200, cs.coin or 10000000, d.Gem or 0, d.Coin or 0
		if hg < xg or hc < xc then
			local function cm(x) return (tostring(math.floor(x)):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")) end
			local ms = {}
			if hg < xg then table.insert(ms, `Gems {cm(hg)} / {cm(xg)}`) end
			if hc < xc then table.insert(ms, `Coins {cm(hc)} / {cm(xc)}`) end
			zv(f, "lq", `p{hg}{hc}`, `[Lotus] Step 3 | Not Enough {table.concat(ms, ", ")}`)
			qw(f, "l3", `Lotus Island Waiting: Not Enough {table.concat(ms, ", ")}`, "Island Guide")
			return nil
		end
	elseif cq.Id == "unlock_island_7" and pr.Step ~= 1 and not (pr.Step == 2 and m >= 10) then
		zv(f, "lq", `s{pr.Step}{m}`, pr.Step == 2 and `[Lotus] Step 2 | Magma Essence {m} / 10` or `[Lotus] Step {pr.Step} | Not Handled Yet`)
		return nil
	end
	local rn = type(ev) == "table" and ev.weather_rainbow_rain
	if cq.Id == "" and not rn then zv(f, "lq", "norain", "[Lotus] Accept Waiting: No Rainbow Rain") end
	local gt, wk = cq.Id == "" and rn or pr.Step == 1 and n >= 10 or pr.Step == 2 and m >= 10 or pr.Step == 3, cq.Id == "unlock_island_7" and pr.Step == 1 and n < 10 and rn
	if wk and (pr.WeatherSlot ~= math.floor(rn.started_at or 0) or type(pr.SpawnIndex) ~= "number" or pr.SpawnIndex < 1) then
		zv(f, "lq", `t{pr.WeatherSlot}{pr.SpawnIndex}{rn.started_at}`, `[Lotus] No Flower Target | Slot {pr.WeatherSlot} | Index {pr.SpawnIndex} | Rain {rn.started_at}`)
		wk = false
	end
	if not (gt or wk) then return nil end
	local _, rt = lc()
	if not rt then return nil, "No Character" end
	local o, oi = rt.CFrame, ic()
	local ok, e
	if wk then
		zx(`[Lotus] Flower Trip | {n} / 10 | From {oi ~= "" and oi or "Sea"}`)
		ok, e = true, nil
		if ic() ~= "island_snow" then ok, e = ti(f, "island_snow", f.bk()) end
		if ok and f.st == "Running" then ok, e = lw(f) end
	else
		zx(`[Lotus] Guide Trip | {cq.Id == "" and "Accept" or pr.Step == 3 and "Pay" or `Advance Step {pr.Step}`} | Flowers {n} | Essence {m} | From {oi ~= "" and oi or "Sea"}`)
		ok, e = U.lz(f)
		if ok then
			local qr = rv.QuestController
			if cq.Id == "" then
				local a, m = qr:Accept("unlock_island_7")
				zx(`[Quest] Accept unlock_island_7: {tostring(a)} {m or ""}`)
				if a ~= true then f.qx.unlock_island_7, f.nq = true, {Title = "Island Guide", Text = `Unlock Island Failed: {m or "Accept Refused"}`} end
				ok = a == true
			end
			local p2 = ((pd().Quest or {}).Current or {}).Progress or {}
			if ok and (p2.Step == 1 and ci(pd(), "snow_flower") >= 10 or p2.Step == 2 and ci(pd(), "magma_essence") >= 10) then
				local a, ms = qr:Advance("unlock_island_7")
				zx(`[Quest] Advance unlock_island_7 Step {p2.Step}: {tostring(a)} {ms or ""}`)
				if a ~= true then f.qx.unlock_island_7, f.nq = true, {Title = "Island Guide", Text = `Unlock Island Failed: {ms or "Advance Refused"}`} end
				local s0, dl = p2.Step, os.clock() + 3
				repeat task.wait(0.2) until a ~= true or (((pd().Quest or {}).Current or {}).Progress or {}).Step ~= s0 or os.clock() > dl
				p2 = ((pd().Quest or {}).Current or {}).Progress or {}
			end
			local cs = ((md("Data", "Config", "QuestConfig").Data or {}).unlock_island_7 or {}).cost or {}
			if ok and p2.Step == 3 and (pd().Gem or 0) >= (cs.gem or 200) and (pd().Coin or 0) >= (cs.coin or 10000000) then
				local a, ms = qr:Complete("unlock_island_7")
				zx(`[Quest] Complete unlock_island_7: {tostring(a)} {ms or ""}`)
				f.qx.unlock_island_7, f.nq = a ~= true or nil, {Title = "Island Guide", Text = a == true and "Unlocked Lotus Island" or `Unlock Island Failed: {ms or "Complete Refused"}`}
			end
			ok = true
		end
	end
	local hk, he = lr(f, o, oi)
	zx(`[Lotus] Trip End: {ok and "Ok" or e or "Stopped"} | Return {hk and "Ok" or he or "Stopped"}`)
	return true, not ok and e or not hk and f.st == "Running" and (he or "Return Failed") or nil
end

function U.dy(f)
	local d, du = pd(), md("Shared", "Lib", "DailyQuestUtil")
	local dq = d.DailyQuest
	if type(dq) ~= "table" or type(dq.Active) ~= "table" then return nil end
	local a = dq.Active
	zv(f, "dq", `{a.Template}{a.IslandId}{a.Progress}`, a.Template ~= "" and `[Daily] Active {a.Template} On {a.IslandId ~= "" and a.IslandId or "Any"} | {a.Progress or 0} / {a.Target or "?"}` or "[Daily] No Active Quest")
	if a.Template ~= "" then
		if not du.IsSkillGachaQuest(a) or f.qw.dp then return nil end
		local sc = rv.SkillGachaController
		local q = sc.GetQuote:Fire(1)
		if type(q) ~= "table" or not q.ok then return nil, `Daily Quest Pull Failed: {type(q) == "table" and q.reason or "No Quote"}` end
		if (d.Coin or 0) < q.coin_cost then
			if not f.qw.dc then f.qw.dc, f.nq = true, {Title = "Daily Quest", Text = "Daily Quest Waiting: Not Enough Coin"} end
			return nil
		end
		f.qw.dc = nil
		sc._requestId = (tonumber(sc._requestId) or 0) + 1
		local r, p0 = sc.Pull:Fire("Coin", 1, sc._requestId), a.Progress or 0
		if type(r) ~= "table" or not r.ok then return nil, `Daily Quest Pull Failed: {type(r) == "table" and r.reason or "No Response"}` end
		local function mv()
			local x = pd().DailyQuest.Active
			return x.Template == "" or (x.Progress or 0) > p0
		end
		local dl = os.clock() + 5
		repeat task.wait(0.2) until mv() or os.clock() > dl
		if not mv() then f.qw.dp, f.nq = true, {Title = "Daily Quest", Text = "Daily Quest Failed: Pull Not Counted"} end
		return true
	end
	if os.clock() < (f.dx or 0) or (((d.Quest or {}).Current or {}).Id or "") ~= "" then return nil end
	if du.AcceptsLeft(dq, md("Shared", "Lib", "DailyRewardUtil").get_now()) <= 0 then
		if not f.qw.dd then f.qw.dd, f.nq = true, {Title = "Daily Quest", Text = "Daily Quest Done For Today"} end
		return nil
	end
	local id = f.fi() or ic()
	if id == "" or not ul(id) then return nil end
	zx(`[Daily] Going To {id} For A New Quest | {du.AcceptsLeft(dq, md("Shared", "Lib", "DailyRewardUtil").get_now())} Left`)
	local ok, e = ti(f, id, f.bk())
	if not ok then return true, e or f.st == "Running" and "Move Failed" or nil end
	local w = workspace:FindFirstChild("World")
	local fo = w and w:FindFirstChild("Islands") and w.Islands:FindFirstChild(id)
	local function nf()
		for _, x in game:GetService("CollectionService"):GetTagged("Interactive") do
			if fo and x:GetAttribute("InteractiveId") == "npc_daily_quest" and x:IsDescendantOf(fo) then return x:IsA("Model") and x:GetPivot().Position or x:IsA("BasePart") and x.Position or nil end
		end
		return nil
	end
	local np, g = nf(), rg(id)
	if not np and g then
		sq(Vector3.new(g.X, 2, g.Z), 10)
		np = nf()
	end
	if not np then
		f.dx = os.clock() + 60
		return true, "Daily Quest Failed: No Quest NPC"
	end
	local c, rt = lc()
	if not rt then return nil, "No Character" end
	ok, e = an(f, c, np, rt.Position)
	if not ok then return true, e or f.st == "Running" and "Move Failed" or nil end
	if f.st ~= "Running" then return true end
	local ak, m = rv.QuestController:AcceptDaily()
	f.rp = true
	if ak == true then
		zx(`[Daily] Accepted: {m}`)
		return true
	end
	f.dx, f.nq = os.clock() + 60, {Title = "Daily Quest", Text = `Daily Quest Failed: {m ~= "" and m or "Accept Refused"}`}
	return true
end

local function ss(f)
	local s, fc = f.s, rv.FishingController
	if f.ag() then
		local gq, gz = pcall(f.lo)
		if not gq then
			zx(`[Gear] Error: {gz}`)
			f.lx = os.clock() + 60
		end
	end
	local ks = sk()
	if #ks == 0 and f.ag() then
		-- (v1.28.0) Không còn skill: thử gắn lại bộ skill đã lưu ("Save Current Skills As Boss Set") trước khi dừng
		pcall(f.gs, "boss")
		ks = sk()
		zv(f, "nse", tostring(#ks), `[Skill] No Skill Equipped, Restore Saved Set: {#ks > 0 and "OK" or "Failed (Save A Set First)"}`)
	end
	if #ks == 0 then return "Auto Fish Failed: No Skill Equipped" end
	-- Lazy Mode: Boss trước Raid, có Boss thì bỏ qua vào Raid vòng này
	local lbp, lbe
	if f.lz() then
		zv(f, "lz", "1", "[Lazy] Lazy Mode On | Order: Boss > Raid > Island Boss > Rainbow Boss > Farm")
		lbp, lbe = U.bo(f)
	end
	local rz, rze = nil, nil
	if f.tkJoin() and not lbp then
		local g3, a3, b3 = pcall(f.rz)
		if g3 then rz, rze = a3, b3 else rze = `Raid Error: {a3}` end
	else
		f.ir = false
	end
	if rze then
		zx(`[Raid] {rze}`)
		return nil, rze
	end
	if rz == true then return nil end
	local ev = rv.EventController and rv.EventController._active_events
	local lv = f.au() and not rz and type(ev) == "table" and ev.weather_rainbow_rain
	if lv then
		local u, ue = lq(f)
		if u or ue then return nil, ue end
	end
	local bp, be = lbp or (typeof(rz) == "Vector3" and rz or nil), lbe
	if not bp and (f.ab() or f.rn()) then bp, be = U.bo(f) end
	f.bu = bp ~= nil
	if f.ag() then
		local gm = bp and "boss" or "farm"
		if gm == "farm" or f.sm ~= "boss" then
			local okg, eg = pcall(f.gs, gm)
			if not okg then
				zv(f, "gse", tostring(eg), `[Skill] Error: {eg}`)
				f.sx = os.clock() + 120
			end
		end
		f.sm = gm
	end
	if not bp and f.bm then
		pq(f.bm, true)
		f.bm, f.rp = nil, true
		if cj then cj:Stop() end
	end
	if be then
		zx(`[Boss] Trip Error: {be}`)
		return nil, be
	end
	if not bp and f.bb then f.bb, f.rp = false, true end
	if not bp and f.hm then
		local o, oi = f.hm[1], f.hm[2]
		zx(`[Boss] Going Home To {oi} | {zn(o.Position)} | From {ic() ~= "" and ic() or "Sea"} | Auto Boss {f.ab() and "On" or "Off"}`)
		local ok, e = true, nil
		if ic() ~= oi then ok, e = ti(f, oi, f.bk()) end
		if ok and f.st == "Running" and not f.hf() then ok, e = go(f, o.Position, Vector3.new(o.LookVector.X, 0, o.LookVector.Z).Unit) end
		if f.st ~= "Running" then return nil end
		if not ok then
			zx(`[Boss] Going Home Failed: {e or "Return Failed"}`)
			return nil, e or "Return Failed"
		end
		f.hm, f.rp = nil, false
		return nil
	end
	-- Island Boss (v1.9.1): tính sớm và ưu tiên trên quest/daily/Newest Island/Farm Island; chỉ nhường boss thời tiết và Raid.
	local ibi, ibb, ibl, ibbl
	if bp and f.ib() then zv(f, "ibp", "1", "[IslandBoss] Waiting: Weather Boss Or Raid Has Priority") end
	if not bp and f.ib() then
		local G = getgenv and getgenv() or _G
		local okb, i1, i2, i3 = pcall(f.bi)
		if okb then
			-- (v1.16.0) Island Boss Priority = "After Quests": chỉ chọn boss đảo khi không có quest/daily/đảo mới nào cần đi (xem trước dòng `local fi`)
			if i1 and (L.Flags.ip == "After Quests" or f.fp()) and not f.am() then ibl, ibbl = i1, i2 elseif i1 then ibi, ibb = i1, i2 end
			if i1 then
				G.__FmIBt = G.__FmIBt or {}
				G.__FmIBt[i2] = true
				zv(f, "ib", `{i1}{i2}`, `[IslandBoss] Target {i2} On {i1} | Priority {L.Flags.ip == "After Quests" and "After Quests" or "First"} | Chance Per Catch {tostring(((md("Data", "Catalog", "Boss").IslandPools or {})[i1] or {}).chance)} | Now On {ic() ~= "" and ic() or "Sea"}`)
			elseif (i3 or 0) > 0 then
				zv(f, "ib", "locked", `[IslandBoss] Waiting: {i3} Missing Boss On Locked Island, Back To Normal Farm`)
			else
				zv(f, "ib", "done", "[IslandBoss] Done: All Island Bosses Reached Daily Limit (3/3), Back To Normal Farm Until Reset")
				local names = {}
				for id in G.__FmIBt or {} do table.insert(names, ze(id)) end
				table.sort(names)
				G.__FmIBt = nil
				pcall(function()
					local Hk = G.__FmHook
					if Hk and #names > 0 then Hk.send("Island Boss", "Island Boss Daily Done", `Daily limit reached (3/3): **{table.concat(names, ", ")}**\nBack to normal farm; Auto Island Boss resumes after the daily reset.`, 5763719, true, "ibd", 60) end
				end)
			end
		else
			zv(f, "ibe", tostring(i1), `[IslandBoss] Error: {i1}`)
		end
	end
	-- Auto All (v1.21.0): vé Raid cần cá thì đi câu cá đó trước, rồi mới tới boss đảo / Hard Quest
	local tm
	if not bp and f.tk() then
		local _, mi, _, nd = f.tq()
		tm = nd and mi
	end
	if not bp and L.Flags.fv ~= false and U.fl(f) then
		local dl = os.clock() + 120
		repeat task.wait(1) until not U.fl(f) or os.clock() > dl or f.st ~= "Running"
		if f.st ~= "Running" then return nil end
		if f.fvr then
			f.fvr = false
			zx("[Rest] Waited 120 s, Continue Fishing")
		end
	end
	if f.fa() then
		if f.am() then
			zv(f, "am", "1", "[All] Auto All On | Order: Raid > Weather Boss > Celestial > Raid Ticket > Island Boss > Hard Quest > Farm Island")
		else
			zv(f, "fp", "1", "[Full] Auto Full On | Order: Raid > Weather Boss > Rod/Skill/Soul Quests > Daily > Celestial > Raid Ticket > Island Boss > Hard Quest > Farm Island")
		end
		if tm then ibi, ibb, ibl, ibbl = nil, nil, nil, nil end
	end
	if f.fp() and not bp then
		U.fw(f)
		if L.Flags.fr ~= false then pcall(U.fr, f) end
	end
	if not bp and (not ibi or f.fa()) then
		if f.au() and not lv then
			local u, ue = lq(f)
			if u or ue then return nil, ue end
		end
		for _, q in {f.au() and qn(f) or false, f.qa() and qp(f) or false, f.ya() and qy(f) or false} do
			local u, ue = U.uq(f, q or nil)
			if u or ue then return nil, ue end
		end
		if f.dq() then
			local u, ue = U.dy(f)
			if u or ue then return nil, ue end
		end
		-- Lazy Mode: đổi vé Raid trước Rainbow; chế độ khác giữ thứ tự cũ
		if f.lz() and f.tk() then
			local u, ue = f.rk()
			if u or ue then return nil, ue end
		end
		if f.rn() then
			local u, ue = f.ru()
			if u or ue then return nil, ue end
		end
		if not f.lz() and f.tk() then
			local u, ue = f.rk()
			if u or ue then return nil, ue end
		end
	end
	-- Nhiệm vụ đảo Hard (v1.11.0): chạy sau các khối quest khác nên chúng được ưu tiên; chỉ nhận khi không có nhiệm vụ nào đang làm.
	local hqi
	do
		local cid = ((pd().Quest or {}).Current or {}).Id or ""
		if f.hqa and cid ~= f.hqa then
			zx(`[HardQuest] Ended {f.hqa}`)
			pcall(function() if getgenv().__FmHook then getgenv().__FmHook.quest("Island Quest", f.hqa) end end)
			f.hqa = nil
		end
	end
	if not bp and not ibi and f.hqf() then
		local okh, qid, isl, npc, act = pcall(f.hs)
		if not okh then
			zv(f, "hqe", tostring(qid), `[HardQuest] Error: {qid}`)
		elseif qid then
			if act then
				hqi, f.hqa = isl, qid
				zv(f, "hq", qid, `[HardQuest] Active {qid} | Fish On {isl}`)
			else
				zx(`[HardQuest] Going To {npc} On {isl} For {qid} | From {ic() ~= "" and ic() or "Sea"}`)
				local st, e = f.nv(isl, npc, "Island Quest", function()
					local a, m2 = rv.QuestController:Accept(qid)
					zx(`[HardQuest] Accept {qid}: {tostring(a)} {m2 or ""}`)
					if a ~= true then
						if f.fp() then
							f.hqt = f.hqt or {}
							f.hqt[qid] = os.clock() + 900
						else
							f.qx[qid] = true
						end
						f.nq = {Title = "Island Quest", Text = `Island Quest Refused: {m2 or "Accept Refused"}`}
						return nil, false, m2
					end
					local dl = os.clock() + 3
					repeat task.wait(0.2) until ((pd().Quest or {}).Current or {}).Id == qid or os.clock() > dl
					local okq = ((pd().Quest or {}).Current or {}).Id == qid
					if okq then f.nq = {Title = "Island Quest", Text = `Accepted {qid}`} end
					return nil, okq, m2
				end)
				if f.st ~= "Running" then return nil end
				if e then return nil, e end
				if not st then f.hx = os.clock() + 60 end
				return nil
			end
		end
	end
	local rq = not bp and f.qa() and qp(f)
	local rc = rq and rq[8] and ((pd().Quest or {}).Current or {}).Id or ""
	local cfr = rq and (md("Data", "Config", "QuestConfig").Data or {})[rq[1]] or {}
	rc = rq and (rc == rq[1] or rc == "" and (rq[1]:find("_inheritance$") or rq[1] == "godslayer_rod_v1" or rq[1] == "diamond_dragon_rod" or rq[1] == "golden_beast_rod" or rq[1] == "godslayer_rod_v2" or cfr.namedFish)) and rq[8]
	if rc == "*" then
		local d3, ct3 = pd(), md("Data", "Catalog")
		local cq3 = (d3.Quest or {}).Current or {}
		local p3, c3 = qe(rq[1], cq3.Id == rq[1] and cq3.Progress or {}), (md("Data", "Config", "QuestConfig").Data or {})[rq[1]] or {}
		rc = nil
		for _, t in p3.Tr or {} do
			local il = t.islandId
			for _, x in t.fishId and not il and ct3.Island.GetAll() or {} do
				for _, y in x.fishes or {} do
					if y.fishId == t.fishId then il = x.id end
				end
			end
			if not rc and il and ul(il) and (tonumber(p3[t.field]) or 0) < t.target then rc = il end
		end
		for _, x in c3.drops or {} do
			if not rc and x.islandId and ul(x.islandId) and md("Shared", "getItemCount")(d3, x.itemId) < ((c3.items or {})[x.itemId] or 1) then rc = x.islandId end
		end
		-- cá chỉ định (namedFish): tìm đảo có loài cá đó nếu còn thiếu
		for fid, need in c3.namedFish or {} do
			if not rc then
				local have, mw = 0, (c3.namedFishMinWeight or {})[fid] or 0
				for _, x in (d3.Inventory or {}).Fishes or {} do
					local w = x.weight or 0
					if x.fishId == fid and (c3.namedFishStrictWeight and w > mw or not c3.namedFishStrictWeight and w >= mw) then have += 1 end
				end
				if have < need then
					for _, x in ct3.Island.GetAll() do
						for _, y in x.fishes or {} do
							if not rc and y.fishId == fid and ul(x.id) then rc = x.id end
						end
					end
				end
			end
		end
	end
	if rq then
		local d4, c4 = pd(), (md("Data", "Config", "QuestConfig").Data or {})[rq[1]] or {}
		local it = {}
		for k, v in c4.items or {} do it[#it + 1] = `{k} {md("Shared", "getItemCount")(d4, k)}/{v}` end
		zv(f, "qp", `{rq[1]}{tostring(rc)}{table.concat(it, ",")}`, `[Quest] Plan {rq[1]} | Accepted {tostring(((d4.Quest or {}).Current or {}).Id == rq[1])} | Fish Island {tostring(rc)} | {table.concat(it, ", ")}`)
	end
	local da = not bp and f.dq() and (pd().DailyQuest or {}).Active
	local yq = not bp and f.ya() and qy(f)
	local lu = not bp and f.au() and U.le() and "island_volcano"
	local nu, nl
	if not bp and f.au() then
		for _, n in iz do
			if ul(ix[n]) then nl = ix[n] end
		end
		if qn(f) or not ul("island_lotus") then nu, nl = nl, nil end
	end
	if not ibi and ibl and not bp and not (lu or rc or (da and da.Template ~= "" and da.IslandId ~= "") or (yq and yq[8]) or hqi or nu or tm or nl) then ibi, ibb = ibl, ibbl end
	local nw0, nwf
	if f.fp() then
		for _, n in iz do
			if ul(ix[n]) then nw0 = ix[n] end
		end
		nwf = (pd().Level or 0) < (((md("Data", "Config", "PlayerConfig") or {}).Level or {}).MaxLevel or 1000)
	end
	local fi = not bp and (ibi or lu or rc or da and da.Template ~= "" and da.IslandId ~= "" and da.IslandId or yq and yq[8] or hqi or nu or tm or nl or (nwf and nw0 or nil) or f.fi() or nw0)
	f.tg = not bp and (ibi and "ib" or (lu or rc) and (L.Flags.ka == true and "ka" or "qa") or (yq and yq[8]) and "ya" or hqi and "hq") or nil
	-- (v1.19.0) Dry Run: chỉ ghi quyết định chọn đảo cùng các ứng viên, không đổi đảo (không chặn các việc khác như nhận quest/bán)
	if L.Flags.dr == true and fi and ic() ~= fi then
		zv(f, "dry", `{fi}{f.tg or ""}`, `[DryRun] Would Go To {fi} For {f.tg or "Default"} | ib={U.sv(ibi)} lu={U.sv(lu)} rc={U.sv(rc)} da={da and U.sv(da.IslandId) or "-"} yq={yq and U.sv(yq[8]) or "-"} hq={U.sv(hqi)} nu={U.sv(nu)} tm={U.sv(tm)} nl={U.sv(nl)} | Now On {ic() ~= "" and ic() or "Sea"} | Weather/Raid Boss {bp and "Yes" or "No"}`)
		fi = nil
	end
	-- (v1.28.0) Đảo muốn tới bị khóa: ghi chẩn đoán (đảo, level, level yêu cầu) rồi lùi về đảo mở cao nhất thay vì dừng Auto Fish
	if fi and not ul(fi) then
		local dl = pd()
		zv(f, "il" .. fi, "1", `[Fish] Island Locked: {fi} | Level {math.floor(tonumber(dl and dl.Level) or 0)} | Need {U.il(fi) or "?"} | UnlockedIslands {dl and dl.UnlockedIslands and dl.UnlockedIslands[fi] == true and "Yes" or "No"}`)
		local fb
		for _, n in iz do
			if ul(ix[n]) then fb = ix[n] end
		end
		if fb and fb ~= fi then
			zv(f, "ilu" .. fi, fb, `[Fish] Island Locked, Using {fb} Instead Of {fi}`)
			fi, f.tg = fb, nil
		end
	end
	if fi and ic() ~= fi then
		zx(`[Fish] Go To {fi} For {ibi and `Island Boss {ibb}` or lu and "Lotus Magma Essence" or rc and `Rod Quest {rq[1]}` or da and da.Template ~= "" and da.IslandId ~= "" and `Daily {da.Template}` or yq and yq[8] and `Soul {yq[1]}` or hqi and "Island Quest Hard" or nu and "Unlock Island" or tm and "Raid Ticket Fish" or nl and "Newest Island" or "Farm Island"} | From {ic() ~= "" and ic() or "Sea"}{ul(fi) and "" or " | Locked"}`)
		if not ul(fi) then return "Auto Fish Failed: Island Locked" end
		local ok, e = ti(f, fi, f.bk())
		if not ok then return nil, e end
		f.rp = true
		return nil
	end
	if f.ao() and fl() and not f.ir then
		if bp then
			local ok, e = bw(f)
			if not ok then return nil, e end
		end
		local hd, sf = tr(f)
		if hd or sf or f.st ~= "Running" then return hd, sf end
		task.wait(1)
		if fl() then return "Auto Fish Failed: Satchel Full" end
		if bp then return nil end
	end
	local ok, e = U.eq()
	if not ok then return nil, e end
	local h = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
	if not h then return nil, "No Character" end
	if f.hp and not f.hf() then
		if cj and cj.p == f.hp then cj:Stop() end
		f.hp, f.rp = nil, true
	end
	local hi = not bp and f.hf()
	if hi then
		local id = vi(h.Position)
		if f.rp and f.hp and f.hi == id and (f.hkp or 0) < 3 then
			f.rp = false
			f.hkp = (f.hkp or 0) + 1
			zx(`[Hidden] Keep Spot ({f.hkp}/3 Without Catch)`)
		end
		if f.rp or not f.hp or f.hi ~= id then
			local gy
			f.hp, f.hi, f.hkp = nil, id, 0
			if id ~= "" then f.hp, gy = U.uh(id) end
			if f.hp then
				f.rp = false
				zx(`[Hidden] Spot {math.floor(f.hp.X)}, {math.floor(f.hp.Z)} Under Ground Y {math.floor(gy)} On {id}`)
			elseif id ~= "" then
				zx(`[Hidden] No Spot On {id}, Normal Spot`)
			end
		end
		if f.hp and not (cj and not cj.dn and cj.p == f.hp) then
			local q = tg({Position = f.hp})
			local fk = q and ((q - f.hp) * Vector3.new(1, 0, 1)).Unit
			local mk, me = hv(f, f.hp, fk, -35)
			if f.st ~= "Running" then return nil end
			if not mk then
				zx(`[Hidden] Underground Move Failed: {me or "Unknown"}, Fallback To Surface Route`)
				local _, hr = lc()
				local u = hr and hr.Position.Y < -10 and ut(hr.Position)
				if u then
					mo(u, 1e6)
					task.wait(0.1)
				end
				mk, me = go(f, ut(f.hp) or Vector3.new(f.hp.X, 12, f.hp.Z), fk)
				if f.st ~= "Running" then return nil end
			end
			if not mk then return nil, me or "Move Failed" end
			local j = mo(f.hp, 1e6, fk)
			local dl = os.clock() + 2
			repeat task.wait() until not j or j.st == "Arrived" or j.dn or os.clock() > dl
			if not (j and j.st == "Arrived") then return nil, j and j.why or "Hide Failed" end
		end
	end
	if not bp and not (hi and f.hp) and (f.rp or rv.Swimming and rv.Swimming:IsSwimming() or not tg(h)) then
		f.rp = false
		local g = rs(vi(h.Position)) or vi(h.Position) ~= "" and rs(vi(h.Position), true)
		if not g and vi(h.Position) == "" then
			local nb, nd = nil, math.huge
			for _, x in game:GetService("CollectionService"):GetTagged("IslandRegion") do
				local id = x:GetAttribute("islandId")
				if x:IsA("BasePart") and type(id) == "string" and ul(id) and (x.Position - h.Position).Magnitude < nd then nb, nd = id, (x.Position - h.Position).Magnitude end
			end
			if nb then
				f.rp = true
				zx(`[Fish] Off Island At {zn(h.Position)}, Going To Nearest {nb}`)
				local ok, e = ti(f, nb, f.bk())
				return nil, not ok and (e or "Move Failed") or nil
			end
		end
		if not g then
			zx(`[Fish] No Open Water Spot On {vi(h.Position) ~= "" and vi(h.Position) or "Sea"} | {zn(h.Position)}`)
			return "Auto Fish Failed: No Open Water"
		end
		local q = tg({Position = g})
		local mk, me = go(f, g, q and ((q - g) * Vector3.new(1, 0, 1)).Unit)
		zx(`[Fish] New Spot {zn(g)} On {vi(g) ~= "" and vi(g) or "?"}: {mk and "Ok" or me or "Stopped"}`)
		if not mk then return nil, me end
	end
	if not bp and rv.Swimming and rv.Swimming:IsSwimming() then
		f.rp = true
		return nil, "Swimming"
	end
	local p = bp or tg(h)
	if not p then
		zx(`[Fish] No Open Water To Cast | {zn(h.Position)}`)
		return "Auto Fish Failed: No Open Water"
	end
	s.wa, s.fp, s.rl, s.q, s.cr, s.rr, s.sw, s.bs, s.id = nil, nil, nil, nil, nil, nil, 0, 0, nil
	s.xh, s.xm, s.xp = nil, nil, 1
	local zt, zl = os.clock(), `{bp and "[Boss]" or "[Fish]"} Cast {ic() ~= "" and ic() or "Sea"} {zn(p)} | Dist {math.floor(((h.Position - p) * Vector3.new(1, 0, 1)).Magnitude)}`
	fc.FishCast:Fire(1, p)
	local dl = os.clock() + 3
	repeat task.wait() until s.wa or s.fp or s.rl or s.cr or s.rr or f.st ~= "Running" or os.clock() > dl
	if not (s.wa or s.fp or s.rl or s.cr or s.rr) then
		if f.st == "Running" then fc.FishLootConfirm:Fire() end
		zx(`{zl} | No Cast Ack`)
		return nil, "No Cast Ack"
	end
	if ibi and ic() == ibi then
		local Hk = (getgenv and getgenv() or _G).__FmHook
		if Hk and Hk.ib then
			local n = (Hk.ib[ibi] or 0) + 1
			Hk.ib[ibi] = n
			if n % 25 == 0 then zx(`[IslandBoss] Casts On {ibi}: {n} | Target {ibb}`) end
		end
	end
	dl = os.clock() + 25
	repeat task.wait() until s.fp or s.rl or s.cr or s.rr or f.st ~= "Running" or os.clock() > dl
	if s.fp and not (s.rl or s.cr or s.rr) and f.st == "Running" then
		fp(s)
		repeat task.wait() until s.rl or s.cr or s.rr or f.st ~= "Running" or os.clock() > dl
	end
	local fo = s.id and md("Data", "Catalog").Fish.GetById(s.id)
	local bf = fo and fo.kind == "Boss"
	if bf then zx(`[Boss] Hooked {ze(s.id)} | HP {s.xh or "?"} / {s.xm or "?"}`) end
	local zq, zk, zc = not bp and f.qa() and qp(f), ks, (pd().Quest or {}).Current or {}
	local zp = qe(zc.Id, zc.Progress)
	local zs = zq and zc.Id == zq[1] and (zq[1] == "zen_staff_rod" and fo and fo.rarity == "Legendary" and ic() == "island_fossil" and "taiji_hooking_art_v2") or not bp and f.ya() and (zp.CurrentUsedSkill or 0) < (zp.CatchWithSkill or 1) and (zc.Id == "azure_dragon" and "one_hook_supreme" or zc.Id == "supreme_king" and fo and fo.rarity == "Legendary" and ic() == "island_fossil" and "rod_gate_20_percent")
	local zr = zq or bp and f.qa() and qp(f)
	if not zs and zr and zr[12] and zc.Id == zr[1] and fo then
		local re2 = pd().RodEquip
		for _, dg in {false, true} do
			for _, t in zp.Tr or {} do
				if not zs and t.skillId and (t.event == "SkillDamage") == dg and t.event ~= "SkillUse" and t.raid ~= true and (not bp or t.fishKind == "Boss") and (tonumber(zp[t.field]) or 0) < t.target and (not t.islandId or t.islandId == ic()) and (not t.rarity or t.rarity == fo.rarity) and (not t.fishId or t.fishId == s.id) and (not t.fishKind or t.fishKind == fo.kind) and (not t.rodId or t.rodId == re2) then zs = t.skillId end
			end
		end
	end
	if zs then
		zk = {}
		for _, x in ks do
			if x[2] == zs then table.insert(zk, x) end
		end
		if #zk == 0 then
			local rq2 = zr and zc.Id == zr[1]
			zk = ks
			qw(f, `z{zs}`, `{rq2 and "Rod" or "Soul"} Quest Waiting: Equip {({taiji_hooking_art = "Taiji Hooking Art", taiji_hooking_art_v2 = "Taiji Hooking Art V2", one_hook_supreme = "One Hook Supreme", rod_gate_20_percent = "Rod Gate 20%"})[zs] or (md("Data", "Catalog").Skill.GetById(zs) or {}).name or zs}`, rq2 and "Rod Quest" or "Soul Quest")
		end
	end
	local up = L.Flags.hls == true and hi and f.hp and s.rl and f.st == "Running" and cj and not cj.dn and cj.p == f.hp and cj.fk
	local uj = up and mo(Vector3.new(f.hp.X, 1000, f.hp.Z), 1e6, up)
	local re = s.rl and f.st == "Running" and U.rl(f, s, zk) or not (s.cr or s.rr) and f.st == "Running" and "Bite Timeout"
	if uj then zx("[Hidden] Lift To Sky While Reeling") end
	if uj and not uj.dn then mo(f.hp, 1e6, up) end
	zx(`{zl} | Bite {s.id and ze(s.id) or "None"} | {s.cr and (s.cr[1] and "Caught" or "Lost") or s.rr and `Reset {s.rr}` or re or "Stopped"}{s.id and ` | HP {s.xh or "?"} / {s.xm or "?"}{s.xp == 2 and " Phase 2" or ""}` or ""} | {math.floor(os.clock() - zt)} s`)
	if s.cr and s.cr[1] then f.hkp = 0 end
	if s.cr and s.cr[1] and getgenv().__FmHook then pcall(getgenv().__FmHook.catch, s.id and ze(s.id) or "?", fo, bf, ic()) end
	if bf and not (s.cr and s.cr[1]) then
		f.bl = os.clock() + 180
		zx(`[Boss] Fight Ended Without Catch ({s.rr or "No Reset"}), Lockout 180 s`)
	end
	if f.st ~= "Running" or re then
		if s.cr and s.cr[1] and not s.cr[2] then task.wait(0.75); fc.FishLootConfirm:Fire() end
		if not (s.cr or s.rr) then fc.FishCancel:Fire(); task.wait(1) end
		return nil, re
	end
	if bp and s.rr == "TooFar" then
		f.btf = (f.btf or 0) + 1
		if f.btf >= 2 then
			f.btf, f.bb, f.rp = 0, false, true
			zx("[Boss] Too Far From Spot, Re-approaching")
			return nil
		end
	elseif bp then
		f.btf = 0
	end
	if bp and s.rr == "IslandLocked" then
		f.bx, f.bb, f.rp = f.br, false, true
		zx("[Boss] Region On A Locked Island, Skipped")
		return nil
	end
	if s.rr == "NoSkillEquipped" then
		if f.ag() and #sk() == 0 then
			pcall(f.gs, "boss")
			if #sk() > 0 then zx("[Skill] Server Said No Skill, Restored Saved Set"); return nil end
		end
		return "Auto Fish Failed: No Skill Equipped"
	end
	if s.rr == "SatchelFull" and not f.ao() then return "Auto Fish Failed: Satchel Full" end
	if s.rr == "SessionActive" then
		fc.FishLootConfirm:Fire()
		fc.FishCancel:Fire()
		task.wait(1)
	end
	if f.ir and f.rss and s.rr == "Swimming" then
		table.insert(f.rbs, f.rss - Vector3.new(0, 3, 0))
		zx(`[Raid] Stand {zn(f.rss)}: Swimming, Marked Bad`)
		f.rsk, f.rss = false, false
	end
	if f.ir and f.rsk and (s.rr == "RaidSpotTaken" or s.rr == "RaidNoSpot") then
		zx(`[Raid] Fish Spot {f.rsk}: {s.rr}, Trying Another`)
		f.rt[f.rsk], f.rsk = os.clock() + 30, false
	end
	if s.rr then return nil, s.rr end
	if s.cr[1] then
		f.c += 1
		if not s.cr[2] then task.wait(0.75); fc.FishLootConfirm:Fire() end
	end
	task.wait(0.6)
	return nil
end

local function rn(f)
	local n, k = 0, 0
	local function qxr()
		local now = os.clock()
		for id, t in f.qxe or {} do
			if now > t then
				rawset(f.qx, id, nil)
				f.qxe[id] = nil
				zx(`[Quest] Retry Allowed: {id}`)
			end
		end
	end
	-- Hồi phục theo bậc khi lỗi mềm lặp lại (v1.12.0): bậc 2 hủy phiên câu, bậc 3 hồi sinh về spawn, bậc 4+ đi lại tới đảo câu. Bậc 3+ nghỉ 120s giữa các lần.
	local function recover(st, why)
		zx(`[Recover] Stage {st} | Last Failure: {why}`)
		pcall(function()
			local fcw = rv.FishingController
			fcw.FishLootConfirm:Fire()
			fcw.FishCancel:Fire()
		end)
		task.wait(1)
		if st < 3 then return end
		if os.clock() < (f.rcx or 0) then
			zx(`[Recover] Stage {st} Skipped: Cooldown {math.ceil(f.rcx - os.clock())}s`)
			return
		end
		f.rcx = os.clock() + 120
		pcall(function()
			local H = getgenv().__FmHook
			if H and st >= 4 then H.send("Watchdog", "Auto Fish Stuck", `Soft failures keep repeating (stage {st}).\nLast: {tostring(why):sub(1, 200)}`, 15105570, false, "rec", 600) end
		end)
		if st == 3 then
			local okb, r = pcall(function() return md("Controllers", "BackpackController").TeleportToSpawn:Fire() end)
			zx(`[Recover] Respawn: {tostring(okb and r)}`)
			local dl = os.clock() + 8
			repeat task.wait(0.3) until (lc() and ic() ~= "") or os.clock() > dl or f.st ~= "Running"
		else
			local isl = f.fi() or (pd() or {}).SpawnIsland or ic()
			if isl and isl ~= "" and ul(isl) then
				local ok, e = ti(f, isl, f.bk())
				zx(`[Recover] Travel {isl}: {ok and "Ok" or e or "Stopped"}`)
			end
		end
		f.rp = true
	end
	while f.st == "Running" do
		qxr()
		if f.fq then
			f.st = "Stopped"
			break
		end
		if f.iw() then
			task.wait(0.5)
			continue
		end
		if zy.on and zy.rq and not (f.bu or f.bb or f.hm or f.ir) then
			zy.rq = false
			local _, e = zh()
			if e then zx(`[Safe] {e}`, true) end
			f.nq = {Title = "Safe", Text = e}
			continue
		end
		local hw = zy.on and zy.rq and "w" or ""
		zv(f, "sh", hw, hw == "w" and `[Safe] Hop Waiting For Boss Trip{f.bu and " | At Boss" or ""}{f.bb and " | On Boat" or ""}{f.hm and " | Home Not Restored" or ""}` or "[Safe] Hop Wait Over")
		f.bz = true
		local hd, sf = ss(f)
		f.bz = false
		if hd then
			zx(`[Fish] Stop: {hd}`)
			f.why = hd
			return
		end
		if sf then zx(`[Fish] Soft Failure: {sf}`) end
		n = sf and n + 1 or 0
		if not sf and not hd then k = 0 end
		if not sf and f.tg and U.bk then U.bk[f.tg] = 0 end
		if n >= 5 then
			n, f.rp, f.nq = 0, true, {Title = "Auto Fish", Text = `Auto Fish Retry: {sf}`}
			k += 1
			if f.tg then U.brk(f, f.tg, sf) end
			if cj then cj:Stop() end
			if k >= 2 then recover(math.min(k, 4), sf) end
			task.wait(1)
		elseif sf then
			task.wait(1)
		end
	end
end

L = (function()
local ps, uis, tws, gs, hs = game:GetService("Players"), game:GetService("UserInputService"), game:GetService("TweenService"), game:GetService("GuiService"), game:GetService("HttpService")
local ge = getgenv and getgenv() or _G
local c = {bg = Color3.fromRGB(37, 37, 34), cd = Color3.fromRGB(47, 47, 43), hv = Color3.fromRGB(58, 58, 54), pr = Color3.fromRGB(68, 68, 63), tx = Color3.fromRGB(244, 240, 232), dm = Color3.fromRGB(168, 164, 156), ac = Color3.fromRGB(76, 194, 255), er = Color3.fromRGB(214, 106, 94)}
local fn, fb, ww, wh, nw, th = Enum.Font.BuilderSansMedium, Enum.Font.BuilderSansBold, 580, 340, 150, 40
local ip = "rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json"
local ir, ib = Font.new(ip), Font.new(ip, Enum.FontWeight.Bold)
local mb, tc, mm, kb = Enum.UserInputType.MouseButton1, Enum.UserInputType.Touch, Enum.UserInputType.MouseMovement, Enum.UserInputType.Keyboard
local ti = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local L = {Flags = {}}

local function mk(k, p, ch)
	local o = Instance.new(k)
	for i, v in p do
		if i ~= "Parent" then o[i] = v end
	end
	for _, x in ch or {} do x.Parent = o end
	o.Parent = p.Parent
	return o
end

local function rc(r) return mk("UICorner", {CornerRadius = UDim.new(0, r)}) end
local function sk(t, col) return mk("UIStroke", {Color = col or c.tx, Transparency = t, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}) end
local function pd(l, r, t, b) return mk("UIPadding", {PaddingLeft = UDim.new(0, l), PaddingRight = UDim.new(0, r or l), PaddingTop = UDim.new(0, t or 0), PaddingBottom = UDim.new(0, b or t or 0)}) end
local function ll(g) return mk("UIListLayout", {Padding = UDim.new(0, g), SortOrder = Enum.SortOrder.LayoutOrder}) end
local function tw(o, p, d) tws:Create(o, d and TweenInfo.new(d, Enum.EasingStyle.Quad, Enum.EasingDirection.Out) or ti, p):Play() end

local function tl(p, ch)
	local d = {BackgroundTransparency = 1, Font = fn, TextColor3 = c.tx, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, Text = ""}
	for i, v in p do d[i] = v end
	return mk("TextLabel", d, ch)
end

local function ig(p, ch)
	local d = {BackgroundTransparency = 1, FontFace = ir, TextColor3 = c.tx, TextSize = 16, Text = ""}
	for i, v in p do d[i] = v end
	return mk("TextLabel", d, ch)
end

local function bt(p, ch)
	local d = {BackgroundTransparency = 1, AutoButtonColor = false, Text = "", BorderSizePixel = 0}
	for i, v in p do d[i] = v end
	return mk("TextButton", d, ch)
end

local function hov(b, base)
	b.MouseEnter:Connect(function() if uis.MouseEnabled then tw(b, {BackgroundColor3 = c.hv}) end end)
	b.MouseLeave:Connect(function() tw(b, {BackgroundColor3 = base()}) end)
	b.MouseButton1Down:Connect(function() tw(b, {BackgroundColor3 = c.pr}, 0.05) end)
	b.MouseButton1Up:Connect(function() tw(b, {BackgroundColor3 = uis.MouseEnabled and c.hv or base()}) end)
end

local function gui()
	local sg = mk("ScreenGui", {Name = hs:GenerateGUID(false), IgnoreGuiInset = true, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999})
	if not pcall(function() sg.Parent = gethui and gethui() or game:GetService("CoreGui") end) then sg.Parent = ps.LocalPlayer:WaitForChild("PlayerGui") end
	return sg
end

local function fit(sg, f, sc, w, h)
	local s, i = sg.AbsoluteSize, gs:GetGuiInset().Y
	local v = math.clamp(math.min((s.X - 24) / w, (s.Y - i - 24) / h), 0.5, 1)
	sc.Scale = v
	f.Position = UDim2.fromOffset(s.X / 2, i + (s.Y - i) / 2)
	return v
end

local function cfn(s)
	if s == nil then return true end
	if type(s) ~= "string" or s == "" then return false end
	for seg in (s .. "/"):gmatch("([^/]*)/") do
		if not seg:match("^[%w _%-]+$") then return false end
	end
	return true
end

local function mkd(p)
	local d = ""
	for seg in p:gmatch("([^/]+)/") do
		d = d == "" and seg or d .. "/" .. seg
		if not isfolder(d) then makefolder(d) end
	end
end


function L:Window(o)
	o = o or {}
	if not cfn(o.Config) then error("Window Failed: Bad Config", 0) end
	if ge.__AvW then pcall(ge.__AvW.Destroy, ge.__AvW) end
	local W = {Tabs = {}, Current = nil, cn = {}, key = o.Key == nil and Enum.KeyCode.LeftControl or o.Key, sx = false, sl = "", kw = false, fc = nil, sv = 1, fd = nil, w = ww, h = wh}
	local sg = gui()
	W.Gui = sg
	local mn = mk("Frame", {Name = "Main", Size = UDim2.fromOffset(ww, wh), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = c.bg, BorderSizePixel = 0, Parent = sg}, {rc(12), sk(0.85)})
	W.Main = mn
	local sc = mk("UIScale", {Parent = mn})
	local tb = mk("Frame", {Size = UDim2.new(1, 0, 0, th), BackgroundTransparency = 1, Parent = mn})
	tl({Text = tostring(o.Title or "Ukoric"), Font = fb, Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -116, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = tb})
	local function cap(x, g)
		local b = bt({Size = UDim2.fromOffset(40, 28), Position = UDim2.new(1, x, 0, 6), BackgroundColor3 = c.hv, Parent = tb}, {rc(6)})
		local i = ig({Text = g, TextSize = 14, TextColor3 = c.dm, Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, Parent = b})
		b.MouseEnter:Connect(function() if uis.MouseEnabled then tw(b, {BackgroundTransparency = 0}) end end)
		b.MouseLeave:Connect(function() tw(b, {BackgroundTransparency = 1}) end)
		return b, i
	end
	local xb, xi = cap(-46, "x")
	local nb = cap(-88, "minus")
	local tsf = mk("Frame", {AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -12, 1, -12), Size = UDim2.fromOffset(300, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 100, Parent = sg}, {ll(8)})

	function W:Notify(n)
		n = n or {}
		if n.Title == nil and n.Text == nil then error("Notify Failed: No Text", 0) end
		local t = n.Time == nil and 4 or n.Time
		if type(t) ~= "number" or t ~= t or t <= 0 then error("Notify Failed: Bad Time", 0) end
		local f = mk("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = c.cd, BorderSizePixel = 0, ZIndex = 100, Parent = tsf}, {rc(8), sk(0.9), pd(18, 14, 10, 10)})
		mk("Frame", {Position = UDim2.fromOffset(-12, 2), Size = UDim2.new(0, 3, 1, -4), BackgroundColor3 = n.Error and c.er or c.ac, BorderSizePixel = 0, ZIndex = 101, Parent = f}, {rc(2)})
		local lay = mk("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 101, Parent = f}, {ll(2)})
		tl({Text = tostring(n.Title or "Ukoric"), Font = fb, Size = UDim2.new(1, 0, 0, 18), TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 102, LayoutOrder = 1, Parent = lay})
		if n.Text ~= nil then tl({Text = tostring(n.Text), TextSize = 13, TextColor3 = c.dm, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, ZIndex = 102, LayoutOrder = 2, Parent = lay}) end
		local us = mk("UIScale", {Scale = 0.9, Parent = f})
		tw(us, {Scale = 1})
		task.delay(t, function() if f.Parent then f:Destroy() end end)
		return f
	end

	local function run(f, ...)
		if not f then return end
		local ok, e = pcall(f, ...)
		if ok then return end
		warn("Callback Failed: " .. tostring(e))
		W:Notify({Title = "Callback Failed", Text = tostring(e), Error = true})
	end

	local cp, cd, dirty, pend, dead = o.Config and `Ukoric/Configs/{o.Config}.json`, {}, false, false, false
	if cp and isfile and isfile(cp) then
		local ok, d = pcall(function() return hs:JSONDecode(readfile(cp)) end)
		if ok and type(d) == "table" then cd = d else
			pcall(function() writefile(cp .. ".bad", readfile(cp)); delfile(cp) end)
			W:Notify({Title = "Config Load Failed", Text = "Invalid Json", Error = true})
		end
	end
	local function save()
		if not cp or not dirty then return end
		dirty = false
		pcall(function()
			mkd(cp)
			writefile(cp, hs:JSONEncode(cd))
		end)
	end
	local function put(e, v)
		if not e.Flag then return end
		L.Flags[e.Flag] = v
		if not cp then return end
		if e.sv then cd[e.Flag] = e.sv(v) else cd[e.Flag] = v end
		dirty = true
		if pend or dead then return end
		pend = true
		task.delay(0.5, function() pend = false; save() end)
	end
	local function done(e)
		if not e.Flag then return end
		L.Flags[e.Flag] = e:Get()
		local s = cd[e.Flag]
		if s == nil then return end
		pcall(function()
			if e.ld then s = e.ld(s) end
			e:Set(s)
		end)
	end

	local nv = mk("Frame", {Position = UDim2.fromOffset(12, th + 4), Size = UDim2.new(0, nw, 1, -(th + 16)), BackgroundTransparency = 1, Parent = mn})
	local sbx = mk("Frame", {Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = c.cd, BorderSizePixel = 0, ClipsDescendants = true, Parent = nv}, {rc(6), sk(0.9)})
	local sst = sbx:FindFirstChildOfClass("UIStroke")
	ig({Text = "magnifying-glass", TextSize = 14, TextColor3 = c.dm, Position = UDim2.fromOffset(9, 0), Size = UDim2.fromOffset(16, 32), Parent = sbx})
	local sb = mk("TextBox", {BackgroundTransparency = 1, Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -36, 1, 0), Font = fn, TextSize = 13, TextColor3 = c.tx, PlaceholderText = "Search", PlaceholderColor3 = c.dm, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, Text = "", Parent = sbx})
	sb.Focused:Connect(function() tw(sst, {Color = c.ac, Transparency = 0}) end)
	sb.FocusLost:Connect(function() tw(sst, {Color = c.tx, Transparency = 0.9}) end)
	local tf = mk("ScrollingFrame", {Position = UDim2.fromOffset(0, 40), Size = UDim2.new(1, 0, 1, -40), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ScrollingDirection = Enum.ScrollingDirection.Y, Parent = nv}, {ll(4)})
	local pg = mk("Frame", {Position = UDim2.fromOffset(nw + 20, th + 4), Size = UDim2.new(1, -(nw + 32), 1, -(th + 16)), BackgroundTransparency = 1, ClipsDescendants = true, Parent = mn})
	local function page()
		local p = mk("ScrollingFrame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = c.dm, ScrollBarImageTransparency = 0.5, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ScrollingDirection = Enum.ScrollingDirection.Y, Visible = false, Parent = pg}, {ll(4), pd(2, 8, 2, 4)})
		for _, k in {"CanvasPosition", "AbsoluteCanvasSize", "AbsoluteWindowSize"} do p:GetPropertyChangedSignal(k):Connect(function() W.fd() end) end
		return p
	end
	local sr = page()
	local function fade(top)
		local f = mk("Frame", {Size = UDim2.new(1, -8, 0, 20), Position = top and UDim2.new() or UDim2.new(0, 0, 1, -20), BackgroundColor3 = c.bg, BorderSizePixel = 0, ZIndex = 5, Visible = false, Parent = pg})
		mk("UIGradient", {Rotation = 90, Transparency = NumberSequence.new(top and 0 or 1, top and 1 or 0), Parent = f})
		return f
	end
	local ft, fb2 = fade(true), fade(false)
	local function fd()
		local p = W.sx and sr or W.Current and W.Current.Page
		if not p then ft.Visible, fb2.Visible = false, false; return end
		ft.Visible, fb2.Visible = p.CanvasPosition.Y > 1, p.AbsoluteCanvasSize.Y - p.AbsoluteWindowSize.Y - p.CanvasPosition.Y > 1
	end
	W.fd = fd
	local ov = bt({Size = UDim2.fromScale(1, 1), ZIndex = 50, Visible = false, Parent = mn})
	ov.Activated:Connect(function() if W.fc then W.fc() end end)
	local fl = bt({Size = UDim2.fromOffset(44, 44), BackgroundColor3 = Color3.fromRGB(18, 18, 21), BackgroundTransparency = 0.08, Parent = sg}, {rc(22)})
	ig({Text = "studio", FontFace = ib, TextSize = 24, TextColor3 = Color3.fromRGB(247, 247, 248), Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(24, 24), Active = false, Parent = fl})

	local function cl()
		local s, n, hw, hh = sg.AbsoluteSize, gs:GetGuiInset().Y, W.w * sc.Scale / 2, W.h * sc.Scale / 2
		mn.Position = UDim2.fromOffset(math.clamp(mn.Position.X.Offset, hw, s.X - hw), math.clamp(mn.Position.Y.Offset, n + hh, s.Y - hh))
	end
	local function rsz(w, h)
		local s, n = sg.AbsoluteSize, gs:GetGuiInset().Y
		W.w, W.h = math.clamp(math.round(tonumber(w) or W.w), 420, math.max(420, s.X - 24)), math.clamp(math.round(tonumber(h) or W.h), 260, math.max(260, s.Y - n - 24))
		mn.Size = UDim2.fromOffset(W.w, W.h)
		W.sv = math.clamp(math.min((s.X - 24) / W.w, (s.Y - n - 24) / W.h), 0.5, 1)
		sc.Scale = W.sv
		cl()
	end
	local function fx()
		W.sv = fit(sg, mn, sc, W.w, W.h)
		fl.Position = UDim2.fromOffset(16, gs:GetGuiInset().Y + 8)
	end
	function W:Resize(w, h) rsz(w, h) end
	fx()
	local dr
	local function hd(p, ax, ay)
		local b = bt({AnchorPoint = p.AnchorPoint, Position = p.Position, Size = p.Size, ZIndex = 3, Parent = mn})
		table.insert(W.cn, b.InputBegan:Connect(function(i)
			if i.UserInputType ~= mb and i.UserInputType ~= tc then return end
			local w0, h0, d0, s0 = W.w, W.h, i.Position, sc.Scale
			local lx, ly = mn.Position.X.Offset - W.w * s0 / 2, mn.Position.Y.Offset - W.h * s0 / 2
			dr = {i = i, mv = function(q)
				rsz(ax and w0 + (q.X - d0.X) / s0 or W.w, ay and h0 + (q.Y - d0.Y) / s0 or W.h)
				mn.Position = UDim2.fromOffset(lx + W.w * sc.Scale / 2, ly + W.h * sc.Scale / 2)
				cl()
			end}
		end))
	end
	hd({AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 0, 1, 0), Size = UDim2.fromOffset(16, 16)}, true, true)
	hd({AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, -16, 0, 10)}, false, true)
	hd({AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, th), Size = UDim2.new(0, 10, 1, -(th + 16))}, true, false)
	table.insert(W.cn, sg:GetPropertyChangedSignal("AbsoluteSize"):Connect(fx))

	function W:Show()
		mn.Visible, sc.Scale = true, W.sv
	end
	function W:Hide() mn.Visible = false end
	local function tg() if mn.Visible then W:Hide() else W:Show() end end
	fl.Activated:Connect(tg)
	nb.Activated:Connect(function() W:Hide() end)
	local arm, an = false, 0
	xb.Activated:Connect(function()
		if arm then (W :: any):Destroy(); return end
		arm, an = true, an + 1
		local n = an
		tw(xb, {BackgroundColor3 = c.er, BackgroundTransparency = 0})
		xi.TextColor3 = Color3.new(1, 1, 1)
		task.delay(3, function()
			if an ~= n or not arm then return end
			arm = false
			tw(xb, {BackgroundColor3 = c.hv, BackgroundTransparency = 1})
			xi.TextColor3 = c.dm
		end)
	end)

	table.insert(W.cn, tb.InputBegan:Connect(function(i)
		if i.UserInputType ~= mb and i.UserInputType ~= tc then return end
		local p0, d0 = mn.Position, i.Position
		dr = {i = i, mv = function(p)
			local s, n, hw, hh = sg.AbsoluteSize, gs:GetGuiInset().Y, mn.AbsoluteSize.X / 2, mn.AbsoluteSize.Y / 2
			mn.Position = UDim2.fromOffset(math.clamp(p0.X.Offset + p.X - d0.X, hw, s.X - hw), math.clamp(p0.Y.Offset + p.Y - d0.Y, n + hh, s.Y - hh))
		end}
	end))
	table.insert(W.cn, uis.InputChanged:Connect(function(i)
		if not dr or (i.UserInputType ~= mm and i ~= dr.i) then return end
		dr.mv(i.Position)
	end))
	table.insert(W.cn, uis.InputEnded:Connect(function(i)
		if not dr or (i ~= dr.i and i.UserInputType ~= mb) then return end
		if dr.up then dr.up() end
		dr = nil
	end))
	table.insert(W.cn, uis.InputBegan:Connect(function(i)
		if i.UserInputType ~= kb or W.kw or not W.key or i.KeyCode ~= W.key or uis:GetFocusedTextBox() then return end
		tg()
	end))

	local function jump(e)
		local p = e.Tab.Page
		p.CanvasPosition = Vector2.new(0, math.max(0, (e.Row.AbsolutePosition.Y - p.AbsolutePosition.Y) / sc.Scale + p.CanvasPosition.Y - 4))
		local st = e.Row:FindFirstChildOfClass("UIStroke")
		if not st then return end
		tw(st, {Color = c.ac, Transparency = 0})
		task.delay(0.8, function() tw(st, {Color = c.tx, Transparency = 0.92}, 0.4) end)
	end

	function W:Search(s)
		s = tostring(s or "")
		W.sl = s
		if sb.Text ~= s then sb.Text = s end
		for _, x in sr:GetChildren() do
			if x:IsA("GuiButton") then x:Destroy() end
		end
		if s == "" then
			if not W.sx then return nil end
			W.sx, sr.Visible = false, false
			if W.Current then W.Current.Page.Visible = true end
			fd()
			return nil
		end
		local n, q = 0, s:lower()
		for _, T in W.Tabs do
			for _, e in T.Rows do
				if e.Kind ~= "Section" and e.Kind ~= "Label" and e.Name:lower():find(q, 1, true) then
					n += 1
					local b = bt({Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = c.cd, LayoutOrder = n, Parent = sr}, {rc(6), sk(0.92), pd(12, 12)})
					tl({Text = e.Name, Size = UDim2.new(0.6, 0, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = b})
					tl({Text = e.Sec and `{T.Name} · {e.Sec}` or T.Name, TextSize = 12, TextColor3 = c.dm, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0.4, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, Parent = b})
					hov(b, function() return c.cd end)
					b.Activated:Connect(function()
						W:Search("")
						T:Select()
						task.defer(jump, e)
					end)
				end
			end
		end
		if not W.sx then
			W.sx, sr.Visible = true, true
			if W.Current then W.Current.Page.Visible = false end
		end
		fd()
		return n
	end
	sb:GetPropertyChangedSignal("Text"):Connect(function() if sb.Text ~= W.sl then W:Search(sb.Text) end end)

	function W:Tab(t)
		t = t or {}
		local T = {Rows = {}, Name = tostring(t.Name or "Tab"), W = W, n = 0, sec = nil}
		local b = bt({Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = c.cd, LayoutOrder = #W.Tabs + 1, Parent = tf}, {rc(6)})
		local bar = mk("Frame", {Size = UDim2.fromOffset(3, 16), Position = UDim2.fromOffset(0, 10), BackgroundColor3 = c.ac, BorderSizePixel = 0, Visible = false, Parent = b}, {rc(2)})
		local ico = t.Icon and ig({Text = tostring(t.Icon), TextColor3 = c.dm, Position = UDim2.fromOffset(10, 0), Size = UDim2.fromOffset(20, 36), TextXAlignment = Enum.TextXAlignment.Center, Parent = b})
		local nm = tl({Text = T.Name, TextColor3 = c.dm, Position = UDim2.fromOffset(ico and 38 or 12, 0), Size = UDim2.new(1, -(ico and 46 or 20), 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = b})
		local p = page()
		T.Page, T.Btn = p, b
		local function paint(on)
			tw(b, {BackgroundTransparency = on and 0 or 1})
			bar.Visible, nm.TextColor3 = on, on and c.tx or c.dm
			if ico then ico.TextColor3, ico.FontFace = on and c.tx or c.dm, on and ib or ir end
		end
		T.pt = paint
		b.MouseEnter:Connect(function() if uis.MouseEnabled then tw(b, {BackgroundColor3 = c.hv, BackgroundTransparency = 0}) end end)
		b.MouseLeave:Connect(function() tw(b, {BackgroundColor3 = c.cd, BackgroundTransparency = W.Current == T and 0 or 1}) end)
		function T:Select()
			if W.sx then W:Search("") end
			if W.Current == T then return end
			if W.Current then W.Current.Page.Visible = false; W.Current.pt(false) end
			W.Current, p.Visible = T, true
			paint(true)
			fd()
		end
		b.Activated:Connect(function() T:Select() end)
		table.insert(W.Tabs, T)
		if not W.Current then T:Select() else paint(false) end

		local function add(e)
			T.n += 1
			e.Row.LayoutOrder = T.n
			table.insert(T.Rows, e)
			return e
		end
		local function row(k, r)
			if type(r.Name) ~= "string" then error(`{k} Failed: Bad Name`, 0) end
			if r.Flag ~= nil and type(r.Flag) ~= "string" then error(`{k} Failed: Bad Flag`, 0) end
			local f = bt({Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = c.cd, Parent = p}, {rc(6), sk(0.92), pd(12, 12)})
			hov(f, function() return c.cd end)
			local l = tl({Text = r.Name, Size = UDim2.new(0.5, 0, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = f})
			local e = {Row = f, Kind = k, Name = r.Name, Flag = r.Flag, Tab = T, Sec = T.sec, Label = l}
			function e:Get() return (e :: any).v end
			return add(e), f, l
		end
		local function txt(e, l)
			function e:Set(s) l.Text = tostring(s) end
			function e:Get() return l.Text end
			return e
		end

		function T:Section(r)
			r = r or {}
			local l = tl({Text = tostring(r.Name or ""), Font = fb, TextSize = 13, Size = UDim2.new(1, 0, 0, 30), TextYAlignment = Enum.TextYAlignment.Bottom, Parent = p}, {pd(4, 0, 0, 4)})
			T.sec = l.Text
			return txt(add({Row = l, Kind = "Section", Name = l.Text, Tab = T}), l)
		end

		function T:Label(r)
			r = r or {}
			local f = mk("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = c.cd, BorderSizePixel = 0, Parent = p}, {rc(6), sk(0.92), pd(12, 12, 10, 10)})
			local l = tl({Text = tostring(r.Text or ""), TextSize = 13, TextColor3 = c.dm, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, Parent = f})
			return txt(add({Row = f, Kind = "Label", Name = l.Text, Tab = T, Sec = T.sec}), l)
		end

		function T:Button(r)
			r = r or {}
			local e, f, l = row("Button", r)
			ig({Text = "chevron-small-right", TextSize = 14, TextColor3 = c.dm, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(16, 44), TextXAlignment = Enum.TextXAlignment.Center, Parent = f})
			f.Activated:Connect(function() run(r.Callback) end)
			return txt(e, l)
		end

		function T:Toggle(r)
			r = r or {}
			local e, f = row("Toggle", r)
			local sw = mk("Frame", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(40, 20), BackgroundColor3 = c.ac, BackgroundTransparency = 1, BorderSizePixel = 0, Parent = f}, {rc(10), sk(0.2, c.dm)})
			local st = sw:FindFirstChildOfClass("UIStroke")
			local kn = mk("Frame", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 4, 0.5, 0), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = c.dm, BorderSizePixel = 0, Parent = sw}, {rc(6)})
			local sl = tl({Text = "Off", TextSize = 13, TextColor3 = c.dm, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -48, 0, 0), Size = UDim2.fromOffset(40, 44), TextXAlignment = Enum.TextXAlignment.Right, Parent = f})
			e.v, e.ld = r.Default == true, function(s) return s == true end
			local function draw(a)
				local on, g = e.v, a and tw or function(x, q) for i, v in q do x[i] = v end end
				g(sw, {BackgroundTransparency = on and 0 or 1})
				g(st, {Transparency = on and 1 or 0.2})
				g(kn, {Position = UDim2.new(0, on and 24 or 4, 0.5, 0), BackgroundColor3 = on and c.bg or c.dm})
				sl.Text = on and "On" or "Off"
			end
			draw(false)
			function e:Set(v)
				v = v == true
				if v == e.v then return end
				e.v = v
				draw(true)
				put(e, v)
				run(r.Callback, v)
			end
			f.Activated:Connect(function() e:Set(not e.v) end)
			done(e)
			return e
		end

		function T:Slider(r)
			r = r or {}
			local lo, hi, st = tonumber(r.Min), tonumber(r.Max), r.Step == nil and 1 or tonumber(r.Step)
			if not (lo and hi and hi > lo) then error("Slider Failed: Bad Range", 0) end
			if not (st and st > 0) then error("Slider Failed: Bad Step", 0) end
			local e, f = row("Slider", r)
			local vl = tl({Text = "", TextSize = 13, TextColor3 = c.dm, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(44, 44), TextXAlignment = Enum.TextXAlignment.Right, Parent = f})
			local hit = bt({AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -52, 0.5, 0), Size = UDim2.fromOffset(120, 28), Parent = f})
			local tr = mk("Frame", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.new(1, 0, 0, 4), BackgroundColor3 = c.hv, BorderSizePixel = 0, Parent = hit}, {rc(2)})
			local fi = mk("Frame", {Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = c.ac, BorderSizePixel = 0, Parent = tr}, {rc(2)})
			local kn = mk("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = c.ac, BorderSizePixel = 0, Parent = hit}, {rc(7), mk("UIStroke", {Color = c.bg, Thickness = 2})})
			local function q(v) return math.clamp(lo + math.round((v - lo) / st) * st, lo, hi) end
			local d0 = r.Default
			e.v, e.ld = q(type(d0) == "number" and d0 == d0 and d0 or lo), tonumber
			local function draw()
				local a = (e.v - lo) / (hi - lo)
				fi.Size, kn.Position, vl.Text = UDim2.new(a, 0, 1, 0), UDim2.new(a, 0, 0.5, 0), ("%g"):format(e.v)
			end
			draw()
			function e:Set(v)
				if type(v) ~= "number" or v ~= v then error("Slider Set Failed: Not A Number", 0) end
				v = q(v)
				if v == e.v then return end
				e.v = v
				draw()
				put(e, v)
				run(r.Callback, v)
			end
			local function at(x) e:Set(lo + math.clamp((x - hit.AbsolutePosition.X) / hit.AbsoluteSize.X, 0, 1) * (hi - lo)) end
			hit.InputBegan:Connect(function(i)
				if i.UserInputType ~= mb and i.UserInputType ~= tc then return end
				p.ScrollingEnabled = false
				dr = {i = i, mv = function(v) at(v.X) end, up = function() p.ScrollingEnabled = true end}
				at(i.Position.X)
			end)
			done(e)
			return e
		end

		function T:Dropdown(r)
			r = r or {}
			if type(r.Options) ~= "table" then error("Dropdown Failed: Bad Options", 0) end
			local e, f = row("Dropdown", r)
			local mu = r.Multi == true
			e.Options = {}
			local function opts(l)
				local seen = {}
				e.Options = {}
				for _, s in l do
					if type(s) == "string" and not seen[s] then seen[s] = true; table.insert(e.Options, s) end
				end
			end
			opts(r.Options)
			local box = bt({AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(150, 28), BackgroundColor3 = c.bg, Parent = f}, {rc(4), sk(0.9)})
			local bl = tl({Text = "", TextSize = 13, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -34, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = box})
			local ch = ig({Text = "chevron-small-down", TextSize = 14, TextColor3 = c.dm, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 0), Size = UDim2.fromOffset(16, 28), TextXAlignment = Enum.TextXAlignment.Center, Parent = box})
			local function norm(v)
				if mu then
					if type(v) ~= "table" then error("Dropdown Set Failed: Not A Table", 0) end
					local want, out = {}, {}
					for _, s in v do want[s] = true end
					for _, s in e.Options do
						if want[s] then table.insert(out, s) end
					end
					return out
				end
				if v == nil then return nil end
				if table.find(e.Options, v) then return v end
				error("Dropdown Set Failed: Unknown Option", 0)
			end
			local function same(a, b)
				if not mu then return a == b end
				if #a ~= #b then return false end
				for i, s in a do
					if b[i] ~= s then return false end
				end
				return true
			end
			e.v = if mu then (if type(r.Default) == "table" then norm(r.Default) else {}) else (if table.find(e.Options, r.Default) then r.Default else nil)
			if mu then e.ld = function(s) return type(s) == "table" and s or {} end else e.sv, e.ld = function(v) return if v == nil then false else v end, function(s) return s ~= false and s or nil end end
			local function has(s) return mu and table.find(e.v, s) ~= nil or not mu and e.v == s end
			local function draw()
				local any = mu and #e.v > 0 or not mu and e.v ~= nil
				bl.Text, bl.TextColor3 = any and (mu and table.concat(e.v, ", ") or e.v) or "None", any and c.tx or c.dm
			end
			draw()
			function e:Get() return mu and table.clone(e.v) or e.v end
			local function emit(v)
				e.v = v
				draw()
				put(e, e:Get())
				run(r.Callback, e:Get())
			end
			function e:Set(v)
				v = norm(v)
				if same(v, e.v) then return end
				emit(v)
			end
			function e:Refresh(l)
				if type(l) ~= "table" then error("Dropdown Refresh Failed: Bad Options", 0) end
				opts(l)
				local v = mu and norm(e.v) or (table.find(e.Options, e.v) and e.v or nil)
				if not same(v, e.v) then emit(v) end
				draw()
			end
			local fy
			local function close()
				if not fy then return end
				fy:Destroy()
				fy, ov.Visible, ch.Text, W.fc = nil, false, "chevron-small-down", nil
			end
			local function open()
				if fy then close(); return end
				if W.fc then W.fc() end
				W.fc, ov.Visible, ch.Text = close, true, "chevron-small-up"
				local s, bp = sc.Scale, (box.AbsolutePosition - mn.AbsolutePosition) / sc.Scale
				local h = math.max(math.min(#e.Options, 5), 1) * 32 + 8
				local y = bp.Y + 32
				if y + h > W.h - 8 then y = bp.Y - h - 4 end
				fy = mk("Frame", {Position = UDim2.fromOffset(bp.X, y), Size = UDim2.fromOffset(box.AbsoluteSize.X / s, h), BackgroundColor3 = c.cd, BorderSizePixel = 0, Parent = ov}, {rc(6), sk(0.85), pd(4, 4, 4, 4)})
				local ls = mk("ScrollingFrame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = c.dm, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ScrollingDirection = Enum.ScrollingDirection.Y, Parent = fy}, {ll(0)})
				if #e.Options == 0 then tl({Text = "No Options", TextSize = 13, TextColor3 = c.dm, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -10, 0, 32), Parent = ls}) end
				for n, s in e.Options do
					local sel = has(s)
					local b = bt({Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = c.hv, BackgroundTransparency = sel and 0 or 1, LayoutOrder = n, Parent = ls}, {rc(4)})
					tl({Text = s, TextSize = 13, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -36, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = b})
					local ck = ig({Text = "check", TextSize = 14, TextColor3 = c.ac, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 0), Size = UDim2.fromOffset(16, 32), TextXAlignment = Enum.TextXAlignment.Center, Visible = sel, Parent = b})
					b.MouseEnter:Connect(function() if uis.MouseEnabled then tw(b, {BackgroundTransparency = 0}) end end)
					b.MouseLeave:Connect(function() tw(b, {BackgroundTransparency = has(s) and 0 or 1}) end)
					b.Activated:Connect(function()
						if not mu then e:Set(s); close(); return end
						local v, i = e:Get(), table.find(e.v, s)
						if i then table.remove(v, i) else table.insert(v, s) end
						e:Set(v)
						ck.Visible = has(s)
						tw(b, {BackgroundTransparency = ck.Visible and 0 or 1})
					end)
				end
			end
			box.Activated:Connect(open)
			hov(box, function() return c.bg end)
			done(e)
			return e
		end

		function T:TextBox(r)
			r = r or {}
			local e, f = row("TextBox", r)
			local bx = mk("Frame", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(150, 28), BackgroundColor3 = c.bg, BorderSizePixel = 0, ClipsDescendants = true, Parent = f}, {rc(4), sk(0.9)})
			local st = bx:FindFirstChildOfClass("UIStroke")
			local x = mk("TextBox", {BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -16, 1, 0), Font = fn, TextSize = 13, TextColor3 = c.tx, PlaceholderText = tostring(r.Placeholder or ""), PlaceholderColor3 = c.dm, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, Text = type(r.Default) == "string" and r.Default or "", Parent = bx})
			e.v, e.ld = x.Text, tostring
			function e:Set(v)
				v = tostring(v)
				x.Text = v
				if v == e.v then return end
				e.v = v
				put(e, v)
				run(r.Callback, v)
			end
			x.Focused:Connect(function() tw(st, {Color = c.ac, Transparency = 0}) end)
			x.FocusLost:Connect(function()
				tw(st, {Color = c.tx, Transparency = 0.9})
				e:Set(x.Text)
			end)
			done(e)
			return e
		end

		local function kc(v)
			if v == nil then return nil end
			if typeof(v) == "EnumItem" and v.EnumType == Enum.KeyCode then return v end
			return false
		end

		function T:Keybind(r)
			r = r or {}
			local d = kc(r.Default)
			if d == false then error("Keybind Failed: Bad Key", 0) end
			local e, f = row("Keybind", r)
			local cb = bt({AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(0, 24), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = c.bg, Parent = f}, {rc(4), sk(0.9), pd(10, 10)})
			local kl = tl({Text = "", TextSize = 12, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, TextXAlignment = Enum.TextXAlignment.Center, Parent = cb})
			local wt = false
			e.v, e.sv, e.ld = d, function(v) return v and v.Name or false end, function(s) return type(s) == "string" and Enum.KeyCode[s] or nil end
			local function draw()
				kl.Text, kl.TextColor3 = wt and "..." or (e.v and e.v.Name or "None"), (wt or e.v) and c.tx or c.dm
			end
			draw()
			function e:Set(v)
				local k = kc(v)
				if k == false then error("Keybind Set Failed: Bad Key", 0) end
				if k == e.v then return end
				e.v = k
				draw()
				put(e, k)
			end
			hov(cb, function() return c.bg end)
			cb.Activated:Connect(function()
				wt = not wt
				W.kw = wt
				draw()
			end)
			table.insert(W.cn, uis.InputBegan:Connect(function(i, gp)
				if i.UserInputType ~= kb then return end
				if wt then
					wt, W.kw = false, false
					if i.KeyCode == Enum.KeyCode.Backspace then e:Set(nil) elseif i.KeyCode ~= Enum.KeyCode.None then e:Set(i.KeyCode) end
					draw()
					return
				end
				if gp or not e.v or i.KeyCode ~= e.v or uis:GetFocusedTextBox() then return end
				run(r.Callback)
			end))
			done(e)
			return e
		end

		return T
	end

	function W:Destroy()
		dead = true
		for _, x in W.cn do x:Disconnect() end
		W.cn = {}
		save()
		sg:Destroy()
		if ge.__AvW == W then ge.__AvW = nil end
	end

	ge.__AvW = W
	return W
end

return L
end)()

local ge = getgenv()
local gi = (function()
	local dc, p = crypt and crypt.base64decode or base64_decode, "Ukoric/Assets/UkoricLogo.png"
	if not (dc and getcustomasset and writefile) then return nil end
	local ok, r = pcall(function()
		if not isfolder("Ukoric") then makefolder("Ukoric") end
		if not isfolder("Ukoric/Assets") then makefolder("Ukoric/Assets") end
		writefile(p, dc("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"))
		return getcustomasset(p)
	end)
	return ok and type(r) == "string" and r or nil
end)()
ge.__FmGT = (ge.__FmGT or 0) + 1
if ge.__FmG then ge.__FmG.st = "Stopped" end
if ge.__FmD then pcall(function() ge.__FmD:Destroy() end) end
ge.__FmD = nil
-- (v1.28.2) Tách Flag trùng: sr = Sell Rarity (bảng), srt = Farm Skill Rotation (boolean); hl = Auto Log Report phút (chuỗi số), hls = Hidden Lift (boolean).
-- (v1.29.0) Chống lỗi config: trước khi UI nạp, kiểm kiểu dữ liệu từng Flag đã biết, sửa giá trị sai kiểu và ghi log.
-- Config cũ: giá trị boolean ở sr/hl là của công tắc, chuyển sang khóa mới. Khóa lạ được giữ nguyên để tương thích bản sau.
do
	local cp = `Ukoric/Configs/FishingMaster/{lp.Name}.json`
	if isfile and readfile and writefile and isfile(cp) then
		local ok, cd = pcall(function() return hs:JSONDecode(readfile(cp)) end)
		if ok and type(cd) == "table" then
			local fixed = {}
			if type(cd.sr) == "boolean" and cd.srt == nil then cd.srt, cd.sr = cd.sr, nil; table.insert(fixed, "sr->srt") end
			if type(cd.hl) == "boolean" and cd.hls == nil then cd.hls, cd.hl = cd.hl, nil; table.insert(fixed, "hl->hls") end
			local spec = {
				table = {"ys", "sr", "ur", "xr", "mm", "hg", "hv"},
				boolean = {"af", "ab", "ib", "hq", "dr", "am", "lz", "fp", "fr", "fv", "au", "dq", "rw", "tk", "tc", "qa", "ka", "ya", "as", "pq", "ua", "xa", "gs", "gp", "ma", "rb", "ai", "tv", "zy", "wb", "hf", "hls", "ag", "bsk", "srt", "rl"},
				string = {"fi", "ip", "rt", "qs", "ks", "gk", "gr", "gt", "gi", "gv", "gn", "rd", "si", "sv", "es", "ea", "lg", "sb", "ri", "rj", "hu", "hp", "hr", "hm", "hw", "hl"},
			}
			for _, k in spec.table do
				local v = cd[k]
				if v ~= nil and type(v) ~= "table" then
					cd[k] = nil
					table.insert(fixed, `{k}: {type(v)} -> removed`)
				elseif type(v) == "table" then
					local seen, out, bad = {}, {}, false
					for _, s in v do
						if type(s) == "string" and not seen[s] then seen[s] = true; table.insert(out, s) else bad = true end
					end
					if bad then cd[k] = out; table.insert(fixed, `{k}: cleaned`) end
				end
			end
			for _, k in spec.boolean do
				if cd[k] ~= nil and type(cd[k]) ~= "boolean" then
					table.insert(fixed, `{k}: {type(cd[k])} -> removed`)
					cd[k] = nil
				end
			end
			for _, k in spec.string do
				-- Dropdown đơn lưu false khi chưa chọn; TextBox lưu chuỗi.
				if cd[k] ~= nil and type(cd[k]) ~= "string" and cd[k] ~= false then
					table.insert(fixed, `{k}: {type(cd[k])} -> removed`)
					cd[k] = nil
				end
			end
			if #fixed > 0 then
				pcall(writefile, cp, hs:JSONEncode(cd))
				zx(`[Config] Repaired {#fixed} Value(s): {table.concat(fixed, ", ")}`)
			end
			-- (v1.32.0) Sao lưu config khi khởi động nếu nội dung khác bản sao lưu gần nhất; giữ 5 bản.
			-- Bản sao lưu chứa webhook như config gốc, chỉ để khôi phục trên máy này, không chia sẻ.
			pcall(function()
				if not (isfolder and makefolder and listfiles and delfile) then return end
				local dir = "Ukoric/Configs/FishingMaster/Backups"
				if not isfolder("Ukoric/Configs/FishingMaster") then makefolder("Ukoric/Configs/FishingMaster") end
				if not isfolder(dir) then makefolder(dir) end
				local cur = hs:JSONEncode(cd)
				local mine = {}
				for _, p in listfiles(dir) do
					local name = tostring(p):match("([^/\\]+)$") or ""
					if name:sub(1, #lp.Name + 1) == lp.Name .. "_" then table.insert(mine, name) end
				end
				table.sort(mine)
				local latest = mine[#mine]
				local same = false
				if latest then
					local okb, rawb = pcall(readfile, dir .. "/" .. latest)
					same = okb and rawb == cur
				end
				if not same then
					local stamp = os.date("%Y%m%d-%H%M%S")
					writefile(`{dir}/{lp.Name}_{stamp}.json`, cur)
					table.insert(mine, `{lp.Name}_{stamp}.json`)
					table.sort(mine)
					zx(`[Config] Backup Saved: {lp.Name}_{stamp}.json`)
				end
				while #mine > 5 do
					pcall(delfile, dir .. "/" .. table.remove(mine, 1))
				end
			end)
		end
	end
end
local gw = L:Window({Title = `Fishing Master {(getgenv and getgenv() or _G).__FmVersion} | Userkey The Scripter`, Config = `FishingMaster/{lp.Name}`})
zx(`[Script] Fishing Master {(getgenv and getgenv() or _G).__FmVersion} | Userkey The Scripter`)
do
	local on = gw.Notify
	gw.Notify = function(s, q)
		if type(q) == "table" then zx(`[{q.Title or "Hub"}] {q.Text or ""}`) end
		return on(s, q)
	end
	local ok, ex = pcall(function() return table.concat({identifyexecutor()}, " ") end)
	local uis = game:GetService("UserInputService")
	zx(`[Hub] Loaded | Place {game.PlaceVersion} | Server {game.JobId:sub(1, 8)} | {#ps:GetPlayers()} Players | {ok and ex or "Unknown Executor"} | {uis.TouchEnabled and not uis.KeyboardEnabled and "Mobile" or "PC"}`)
end
do
	for _, x in gw.Gui:GetChildren() do
		local t = x:IsA("GuiButton") and x:FindFirstChildWhichIsA("TextLabel")
		if t and t.Text == "studio" then x.Visible = false end
	end
	if ge.__FmNg then pcall(ge.__FmNg) end
	local tws, cs = game:GetService("TweenService"), {}
	local ok0, b0 = pcall(function() return lp.PlayerGui:WaitForChild("HUD", 5).Frame.Buttons end)
	local hu, ht = ok0 and b0 or nil, 0
	local hb = hu and hu:FindFirstAncestorOfClass("ScreenGui")
	local sh = Instance.new("ScreenGui")
	sh.Name, sh.ResetOnSpawn, sh.IgnoreGuiInset, sh.ZIndexBehavior, sh.DisplayOrder = hs:GenerateGUID(false), false, true, Enum.ZIndexBehavior.Sibling, 998
	if hb then
		sh.IgnoreGuiInset = hb.IgnoreGuiInset
		pcall(function() sh.ScreenInsets = hb.ScreenInsets end)
	end
	if not pcall(function() sh.Parent = gethui() end) then sh.Parent = lp.PlayerGui end
	local se, fl = hu and hu:FindFirstChild("Settings"), nil
	if se then
		fl = se:Clone()
		for _, d in fl:GetDescendants() do
			if d:IsA("LuaSourceContainer") or d.Name == "HasNotification" then d:Destroy() end
		end
		local t = fl:FindFirstChild("Title", true)
		if t and t:IsA("TextLabel") then t.Text = "Fishing Master" end
		if gi then
			for _, d in fl:GetDescendants() do
				if d:IsA("ImageLabel") and d.Name == "Icon" then
					d.Image = gi
					local u = Instance.new("UICorner")
					u.CornerRadius, u.Parent = UDim.new(1, 0), d
				end
			end
		end
		fl.Name, fl.AnchorPoint, fl.LayoutOrder, fl.Parent = "FishingMaster", Vector2.zero, 0, sh
	else
		fl = Instance.new("ImageButton")
		fl.Name, fl.Size, fl.BackgroundColor3, fl.BackgroundTransparency, fl.AutoButtonColor, fl.Image = "FishingMaster", UDim2.fromOffset(44, 44), Color3.fromRGB(18, 18, 21), 0.08, false, gi or ""
		local u = Instance.new("UICorner")
		u.CornerRadius, u.Parent = UDim.new(0, 22), fl
		fl.Parent = sh
	end
	local fu = fl:FindFirstChildOfClass("UIScale")
	if not fu then
		fu = Instance.new("UIScale")
		fu.Parent = fl
	end
	local hz = se ~= nil
	-- Kéo thả: giữ và kéo nút để đổi vị trí (vị trí được lưu lại), bấm nhanh để mở/đóng menu
	local BP = "Ukoric/Configs/FishingMaster/BtnPos.json"
	local off, drag, moved, p0, o0 = ge.__FmBtnOff or Vector2.zero, false, false, nil, nil
	if not ge.__FmBtnOff then
		pcall(function()
			if isfile and isfile(BP) then
				local t = game:GetService("HttpService"):JSONDecode(readfile(BP))
				off = Vector2.new(tonumber(t.x) or 0, tonumber(t.y) or 0)
			end
		end)
	end
	local function ap(bx, by, w, h)
		local sz = sh.AbsoluteSize
		if sz.X > 0 and sz.Y > 0 then
			off = Vector2.new(math.clamp(off.X, -bx, math.max(sz.X - w - bx, -bx)), math.clamp(off.Y, -by, math.max(sz.Y - h - by, -by)))
		end
		return UDim2.fromOffset(bx + off.X, by + off.Y)
	end
	local function hp()
		if hz and not (hu and hu.Parent and hu:IsDescendantOf(game)) and os.clock() - ht > 1 then
			ht = os.clock()
			local ok, b = pcall(function() return lp.PlayerGui.HUD.Frame.Buttons end)
			hu = ok and b or nil
			hb = hu and hu:FindFirstAncestorOfClass("ScreenGui")
		end
		local s, i = hz and hu and hu:FindFirstChild("Settings"), hz and hu and hu:FindFirstChild("Index")
		if s and i and hb then
			local u, g = s:FindFirstChildOfClass("UIScale"), sh.AbsolutePosition
			local z, c1 = s.AbsoluteSize / math.max(u and u.Scale or 1, 0.01), s.AbsolutePosition + s.AbsoluteSize / 2
			local p = c1 * 2 - (i.AbsolutePosition + i.AbsoluteSize / 2) - z / 2 - g
			fl.Size, fl.Position = UDim2.fromOffset(z.X, z.Y), ap(p.X, p.Y, z.X, z.Y)
			fl.Visible = hb.Enabled and hu.Parent.Visible and hu.Visible and s.Visible
		else
			fl.Size, fl.Position, fl.Visible = UDim2.fromOffset(44, 44), ap(16, game:GetService("GuiService"):GetGuiInset().Y + 8, 44, 44), true
		end
	end
	hp()
	table.insert(cs, game:GetService("RunService").RenderStepped:Connect(hp))
	local fm, fv = fl:FindFirstChild("Image"), false
	local fk = fm and fm:FindFirstChild("Icon")
	local function fa(x, ro)
		tws:Create(fu, TweenInfo.new(0.12, Enum.EasingStyle.Back), {Scale = x}):Play()
		if fk and ro then tws:Create(fk, TweenInfo.new(0.12, Enum.EasingStyle.Back), {Rotation = ro}):Play() end
	end
	table.insert(cs, fl.MouseEnter:Connect(function()
		fv = true
		fa(1.05, 5)
	end))
	table.insert(cs, fl.MouseLeave:Connect(function()
		fv = false
		fa(1, 0)
	end))
	table.insert(cs, fl.MouseButton1Down:Connect(function() fa(0.9) end))
	table.insert(cs, fl.MouseButton1Up:Connect(function() fa(fv and 1.05 or 1) end))
	table.insert(cs, fl.Activated:Connect(function()
		if moved then moved = false return end
		if gw.Main.Visible then gw:Hide() else gw:Show() end
	end))
	local UIS = game:GetService("UserInputService")
	table.insert(cs, fl.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			drag, moved, p0, o0 = true, false, Vector2.new(i.Position.X, i.Position.Y), off
		end
	end))
	table.insert(cs, UIS.InputChanged:Connect(function(i)
		if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = Vector2.new(i.Position.X, i.Position.Y) - p0
			if moved or d.Magnitude > 8 then
				moved = true
				off = o0 + d
			end
		end
	end))
	table.insert(cs, UIS.InputEnded:Connect(function(i)
		if drag and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
			drag = false
			ge.__FmBtnOff = off
			if moved and writefile then pcall(writefile, BP, game:GetService("HttpService"):JSONEncode({x = off.X, y = off.Y})) end
		end
	end))
	local function dn()
		for _, c in cs do c:Disconnect() end
		table.clear(cs)
		pcall(function() sh:Destroy() end)
		if ge.__FmNg == dn then ge.__FmNg = nil end
	end
	ge.__FmNg = dn
	table.insert(cs, gw.Gui.Destroying:Connect(dn))
end
local gr = false
local function wg(k, fn)
	if gr then
		fn()
		return
	end
	task.spawn(function()
		repeat task.wait(0.1) until gr
		if L.Flags[k] == true then fn() end
	end)
end
local gt, ft = gw:Tab({Name = "General", Icon = "shrimp"}), nil

local xl: {[any]: any} = {}

local function xt()
	local d, r = pd(), lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
	local n, f, i = 0, ge.__FmF, ic()
	for _ in (d.Inventory or {}).Fishes or {} do n += 1 end
	local fu = md("Shared", "Lib", "FishStorageRules").GetState(d).isFull
	local p = r and `{math.floor(r.Position.X)}, {math.floor(r.Position.Y)}, {math.floor(r.Position.Z)}` or "None"
	return `[State] Island {i ~= "" and i or "Sea"} | Pos {p} | Coin {d.Coin or 0} | Satchel {n}{fu and " Full" or ""} | Quest {((d.Quest or {}).Current or {}).Id or ""} | Daily {((d.DailyQuest or {}).Active or {}).Template or ""} | Rod {d.RodEquip or "?"} | Farm {f and f.st or "Off"}{f and f.bu and " At Boss" or ""}`
end

local function cx(fn, ...)
	local r, dn
	task.spawn(function(...)
		local tb
		r = table.pack(xpcall(fn, function(x)
			tb = debug.traceback(tostring(x), 2)
			return x
		end, ...))
		if not r[1] and not xl[r[2]] and (tb ~= xl.lt or os.clock() - (xl.tt or 0) > 60) then
			xl.lt, xl.tt = tb, os.clock()
			zx(`[Error] {tb or r[2]}`)
			local ok, s = pcall(xt)
			if ok then zx(s) end
		end
		dn = true
	end, ...)
	repeat task.wait() until dn
	return table.unpack(r, 1, r.n)
end

local function fb(f)
	local s, fc = f.s, rv.FishingController
	for n, cb in {
		FishWaitingAck = function() s.wa = true end,
		FishFirstPullStart = function(id, hp, mx, lm, st) s.fp, s.id, s.xh, s.xm = {lm, st}, id, hp, mx end,
		FishFirstPullResult = function(m) s.pm = m end,
		FishReelStartAck = function(id, hp, mx) s.rl, s.id, s.xh, s.xm = true, s.id or id, s.xh or hp, s.xm or mx end,
		FishReelHPUpdate = function(hp) s.xh = hp end,
		FishReelPhaseHP = function(hp, mx) s.xh, s.xm, s.xp = hp, mx, 2 end,
		FishQTEPrompt = function(d) s.q = {d, os.clock() + 0.2 + math.random() * 0.15} end,
		FishQTECancel = function() s.q = nil end,
		FishSkillWindow = function(w) s.sw = os.clock() + w end,
		FishBossStun = function(w) s.bs = os.clock() + w end,
		FishCatchResult = function(ok, _, _, _, _, sp) s.cr = {ok, sp} end,
		FishReset = function(r) s.rr = r end,
	} do
		local ev = fc[n]
		if ev and ev.OnClientEvent then
			table.insert(f.cs, ev.OnClientEvent:Connect(cb))
		else
			zx(`[Compat] Event Missing: {n}`)
		end
	end
	table.insert(f.cs, rv.BossRegionController.BossSpawnClaimed.OnClientEvent:Connect(function(v) s.bc, s.bv = v == true, v end))
	table.insert(f.cs, md("Data", "Packets", "SuperBossPackets").Spawned.OnClientEvent:Connect(function() s.rt = workspace:GetServerTimeNow() end))
	table.insert(f.cs, md("Data", "Packets", "DailyQuestPackets").Completed.OnClientEvent:Connect(function(g, c)
		if f.dq() then
			f.nq = {Title = "Daily Quest", Text = `Daily Quest Done: +{g} Gem, +{c} Coin`}
			if getgenv().__FmHook then pcall(getgenv().__FmHook.quest, "Daily Quest", `+{g} Gem, +{c} Coin`) end
		end
	end))
	table.insert(f.cs, rv.RodController.ReplicatedSkillCooldown.OnClientEvent:Connect(function(t)
		if typeof(t) ~= "table" then return end
		for k, v in t do
			if type(v) == "table" and type(v.phase) == "string" then s.cd[k] = {v.phase, os.clock() + (tonumber(v.remaining) or 0)} end
		end
	end))
	local tb
	local ok, e = xpcall(rn, function(x)
		tb = debug.traceback(tostring(x), 2)
		return x
	end, f)
	for _, c in f.cs do c:Disconnect() end
	local _, hr = lc()
	local hq = (f.hp or f.hf()) and hr and hr.Position.Y > -10 and ut(hr.Position)
	if hq and (hr.Position.Y < hq.Y - 4 or hr.Position.Y > 500) then
		mo(hq, 1e6)
		task.wait(0.1)
	end
	if cj then cj:Stop() end
	if not ok then
		zx(`[Auto Fish] Crash: {tb or e}`)
		xl[e] = true
		error(e, 0)
	end
end

local function fs()
	local o = ge.__FmF
	if o then
		o.st = "Stopped"
		local dl = os.clock() + 5
		repeat task.wait(0.1) until o.dn or os.clock() > dl
	end
	-- qx = danh sách nhiệm vụ bị bỏ qua sau lỗi; từ v1.15.0 mỗi mục tự hết hạn sau 15 phút (rn xóa) để quest không bị khóa vĩnh viễn vì một lần bị từ chối thoáng qua
	local qxe = {}
	local qxm = setmetatable({}, {__newindex = function(t, k, v)
		rawset(t, k, v)
		if v then qxe[k] = os.clock() + 900 end
	end})
	local f = {st = "Running", s = {cd = {}, sw = 0, bs = 0, rt = 0}, cs = {}, c = 0, rp = true, dn = false, bu = false, qx = qxm, qxe = qxe, qw = {}, nq = false, zv = {sh = ""}, rx = 0, tx = 0, lx = 0, ry = 0, ir = false, rt = {}, rsk = false, rss = false, rcs = false, rbs = {}}
	function f.ao() return L.Flags.as == true end
	function f.am() return L.Flags.am == true end -- (v1.21.0) Auto All: một nút làm Raid > Boss > Celestial > Boss đảo > Farm (+ Hard Quest); tắt các quest Skill/Daily/Rod/Soul/Newest Island
	function f.lz() return L.Flags.lz == true and not f.am() end -- (v1.35.0) Lazy Mode: Boss > Raid > Island Boss > Rainbow Boss > Farm, không quest/daily
	function f.fp() return L.Flags.fp == true and not f.am() and not f.lz() end -- (v1.24.0) Auto Full
	function f.fa() return f.am() or f.fp() end -- boss/raid/celestial/boss đảo/hard quest luôn bật khi Auto All hoặc Auto Full
	function f.au() return L.Flags.au == true and not f.am() end
	function f.qa() return ((L.Flags.qa == true or L.Flags.ka == true) and not f.am()) or (f.fp() and f.qs() ~= nil) end
	function f.qs()
		if f.fp() then return U.fq(f) end
		return L.Flags.ka == true and qm[L.Flags.ks] or L.Flags.ka ~= true and qm[L.Flags.qs] or nil
	end
	function f.ya() return (L.Flags.ya == true and not f.am()) or f.fp() end
	function f.ys() return f.fp() and U.fys or L.Flags.ys or {} end
	function f.kp(nf)
		local k = f.au() and qv(qn(f)) or {}
		for u in f.qa() and qv(qp(f)) or {} do k[u] = true end
		local d = pd()
		local cq = (d.Quest or {}).Current or {}
		for _, q in f.ya() and qk(d, f.ys()) or {} do
			for u in select(2, qc(q, d, cq.Id == q[1] and qe(q[1], cq.Progress) or {RequiredFish = 3})) do k[u] = true end
		end
		if f.tk() then
			local k2, _, _, nd = f.tq()
			for u in nd and k2 or {} do k[u] = true end
		end
		for _, q in f.qa() and (f.qs() or {})[10] or {} do
			if md("Shared", "Lib", "questRules").IsCompleted(d, q[1]) then continue end
			for u in select(2, qc(q, d, qe(q[1], cq.Id == q[1] and cq.Progress or {}))) do k[u] = true end
		end
		if L.Flags.pq ~= false then
			local okp, pk = pcall(f.pk)
			if okp and type(pk) == "table" then
				for u in pk do k[u] = true end
			elseif not okp then
				zv(f, "pke", tostring(pk), `[Keep] Error: {pk}`)
			end
		end
		return k
	end
	-- Giữ cá cho nhiệm vụ chưa xong (v1.14.0), kể cả khi tính năng quest tương ứng đang tắt: fishAny (ví dụ 5 boss khác loài) và namedFish (cá chỉ định + cân nặng tối thiểu).
	-- Chỉ giữ đúng số lượng cần (cá nặng nhất cho fishAny, cá nhẹ nhất đủ điều kiện cho namedFish). Kết quả được lưu 15s để vòng bán không phải quét lại.
	function f.pk()
		if f.pkc and os.clock() < (f.pkt or 0) then return f.pkc end
		local out, d = {}, pd()
		local ct, data = md("Data", "Catalog"), md("Data", "Config", "QuestConfig").Data or {}
		local qr = md("Shared", "Lib", "questRules")
		local books, fishes = (d.Inventory or {}).Books or {}, (d.Inventory or {}).Fishes or {}
		local meta = {}
		local function fo(id)
			local m = meta[id]
			if m == nil then
				m = ct.Fish.GetById(id) or false
				meta[id] = m
			end
			return m
		end
		local function done(id, c)
			if c.repeatable then
				local b = (c.reward or {}).book
				return b ~= nil and (tonumber(books[b]) or 0) > 0
			end
			local okc, r = pcall(qr.IsCompleted, d, id)
			return okc and r == true
		end
		local total = 0
		for id, c in data do
			local il = type(c) == "table" and type(c.requires) == "table" and c.requires.island
			if type(c) == "table" and (c.fishAny or c.namedFish) and (not il or ul(il)) and not done(id, c) then
				local got = 0
				local fa = c.fishAny
				if type(fa) == "table" then
					local cand = {}
					for u, x in fishes do
						local f2 = fo(x.fishId)
						local w = tonumber(x.weight) or 0
						if f2 and (not fa.kind or f2.kind == fa.kind) and (not fa.rarity or f2.rarity == fa.rarity) and (not fa.minWeight or w >= fa.minWeight) and (not fa.minWeightExclusive or w > fa.minWeightExclusive) then
							cand[#cand + 1] = {u, x.fishId, w}
						end
					end
					table.sort(cand, function(a, b) return a[3] > b[3] end)
					local sp = {}
					for _, e in cand do
						if got >= (fa.count or 1) then break end
						if not (fa.distinct and sp[e[2]]) then
							sp[e[2]] = true
							out[e[1]] = true
							got += 1
						end
					end
				end
				for fid, need in c.namedFish or {} do
					local mw = (c.namedFishMinWeight or {})[fid] or 0
					local cand = {}
					for u, x in fishes do
						local w = tonumber(x.weight) or 0
						if x.fishId == fid and (c.namedFishStrictWeight and w > mw or not c.namedFishStrictWeight and w >= mw) then cand[#cand + 1] = {u, w} end
					end
					table.sort(cand, function(a, b) return a[2] < b[2] end)
					for i = 1, math.min(need, #cand) do
						out[cand[i][1]] = true
						got += 1
					end
				end
				if got > 0 then
					total += got
					zv(f, "pk" .. id, tostring(got), `[Keep] {id}: {got} Fish Protected From Selling`)
				end
			end
		end
		f.pkc, f.pkt = out, os.clock() + 15
		return out
	end
	function f.sr() return type(L.Flags.sr) == "table" and L.Flags.sr or {} end
	function f.fi() return ix[L.Flags.fi] end
	function f.ab() return L.Flags.ab == true or f.fa() or f.lz() end
	function f.ib() return L.Flags.ib == true or f.fa() or f.lz() end
	-- (v1.16.0) Tự tắt công tắc khi việc đã xong: ghi log + webhook "Quest Done" (công tắc lưu ở getgenv().__FmTog / __FmIBT)
	function f.off(key, why, silent)
		local G = getgenv and getgenv() or _G
		local t = (G.__FmTog or {})[key] or (G.__FmTogX or {})[key] or (key == "ib" and G.__FmIBT or nil)
		if t then pcall(function() t:Set(false) end) end
		zx(`[AutoOff] {key}: {why}`)
		if not silent then pcall(function() if G.__FmHook then G.__FmHook.quest("Auto Off", `{key}: {why}`) end end) end
	end
	-- Boss đảo còn thiếu: Catalog.Boss.IslandPools (xác suất mỗi lần câu ở đảo đó), "thiếu" = chưa có trong pd().DiscoveredFish.
	-- Trả về island_id, boss_id. Bỏ qua boss ở OverseasBosses (celestial, raid) và đảo chưa mở. Ưu tiên đảo đang đứng.
	function f.bi()
		local cf = md("Data", "Catalog", "Boss")
		local seen = pd().DiscoveredFish or {}
		local bi, bb, lk = nil, nil, 0
		for isl, e in cf.IslandPools or {} do
			for _, x in (type(e) == "table" and e.id) and {e} or (type(e) == "table" and e or {}) do
				if type(x) == "table" and type(x.id) == "string" then
					local _, used = rv.bossFull(x.id)
					zv(f, "ibc" .. isl, `{math.floor(used or 0)}{ul(isl) and 1 or 0}`, `[IslandBoss] Check {x.id} On {isl} | Today {math.floor(used or 0)} / 3 | Unlocked {ul(isl) and "Yes" or "No"}`)
				end
				if type(x) == "table" and type(x.id) == "string" and not rv.bossFull(x.id) and not (cf.OverseasBosses or {})[x.id] and x.id ~= "celestial_rainbow" and not ul(isl) then
					lk += 1
					zv(f, "ibl" .. isl, "locked", `[IslandBoss] Skip {x.id}: Island {isl} Locked`)
				elseif type(x) == "table" and type(x.id) == "string" and not rv.bossFull(x.id) and not (cf.OverseasBosses or {})[x.id] and x.id ~= "celestial_rainbow" then
					if not bi or isl == ic() or (bi ~= ic() and isl < bi) then bi, bb = isl, x.id end
				end
			end
		end
		return bi, bb, lk
	end
	function f.hqf() return L.Flags.hq == true or f.fa() end
	-- Nhiệm vụ đảo Hard (questType island_quests, id *_hard, autoComplete: tự trả thưởng ở lần câu cuối).
	-- Trả về: id, đảo câu, npcId, đang-nhận(bool). nil nếu đang có nhiệm vụ khác / không có nhiệm vụ hợp lệ.
	function f.hs()
		if os.clock() < (f.hx or 0) then return nil end
		local d = pd()
		local cur = ((d.Quest or {}).Current or {}).Id or ""
		local data = md("Data", "Config", "QuestConfig").Data or {}
		local fpm = f.fp()
		-- Auto Full (v1.26.0): làm mọi bậc easy/medium/hard; chế độ cũ chỉ làm hard
		local function isq(id, c) return type(c) == "table" and c.questType == "island_quests" and (fpm or tostring(id):find("_hard$") ~= nil) end
		if cur ~= "" then
			local c = data[cur]
			if isq(cur, c) then return cur, c.npcIsland, c.npcId, true end
			return nil
		end
		if fpm then
			-- Nhận quest ở đảo mở cao nhất (Full câu ở đó). Bậc theo luck rod đang cầm: luck cao thì cá Common/Uncommon ít đi nên bậc dễ chậm hơn.
			local prog = md("Data", "Config", "ProgressionConfig")
			local rods, now = prog.Rods or {}, os.clock()
			local lk = (rods[d.RodEquip] or {}).luck or 0
			local pref = lk < 150 and {"_easy", "_medium", "_hard"} or lk < 300 and {"_medium", "_easy", "_hard"} or {"_hard", "_medium", "_easy"}
			local best
			for _, n in iz do
				if ul(ix[n]) then best = ix[n] end
			end
			-- phải có rod vào đảo (DesignCheck.entry.rod) hoặc rod có luck không thấp hơn
			local er = (((prog.DesignCheck or {})[best] or {}).entry or {}).rod
			local need = er and (rods[er] or {}).luck or 0
			local owns = not er or (d.Rods or {})[er] ~= nil
			if not owns then
				for rid in d.Rods or {} do
					if ((rods[rid] or {}).luck or 0) >= need then
						owns = true
						break
					end
				end
			end
			f.hqt = f.hqt or {}
			if best and owns then
				for _, t in pref do
					for id, c in data do
						if isq(id, c) and c.npcIsland == best and tostring(id):find(t .. "$") and not f.qx[id] and (f.hqt[id] or 0) < now then
							return id, c.npcIsland, c.npcId, false
						end
					end
				end
			end
			return nil
		end
		local fi = f.fi()
		local bq, bc, bsc
		for id, c in data do
			if isq(id, c) and not f.qx[id] and type(c.npcIsland) == "string" and ul(c.npcIsland) then
				local sc = c.npcIsland == fi and math.huge or ((c.reward or {}).coin or 0)
				if not bq or sc > bsc or (sc == bsc and id < bq) then bq, bc, bsc = id, c, sc end
			end
		end
		if bq then return bq, bc.npcIsland, bc.npcId, false end
		return nil
	end
	function f.hf() return L.Flags.hf == true end
	function f.dq() return (L.Flags.dq == true and not f.am()) or f.fp() end
	function f.rn()
		if L.Flags.rw == true or f.fa() or f.lz() then return true end
		if L.Flags.ka ~= true then return false end
		local q, d = f.qs(), pd()
		local c4 = q and ((d.Quest or {}).Current or {}).Id == q[1] and (md("Data", "Config", "QuestConfig").Data or {})[q[1]] or {}
		for _, x in c4.drops or {} do
			if x.fishId == "celestial_rainbow" and md("Shared", "getItemCount")(d, x.itemId) < ((c4.items or {})[x.itemId] or 1) then return true end
		end
		return false
	end
	-- (v1.33.0) Thu thập vé: câu cá đổi vé và đổi vé như Auto Raid nhưng không vào Raid,
	-- giống chế độ tích mồi Rainbow. Bật tc thì chặn vào Raid kể cả Auto All/Full đang bật.
	function f.tc() return L.Flags.tc == true end
	function f.tk() return L.Flags.tk == true or f.fa() or f.tc() or f.lz() end
	function f.tkJoin() return (L.Flags.tk == true or f.fa() or f.lz()) and not f.tc() end
	function f.nv(il, ni, tg, fn, ux, tt)
		local ok, e = ti(f, il, f.bk())
		if not ok then return nil, e or f.st == "Running" and "Move Failed" or nil end
		local _, lr = lc()
		local gu = lr and lr.Position.Y < -10 and ut(lr.Position)
		if gu then
			mo(gu, 1e6)
			task.wait(0.1)
		end
		local np = U.gn({}, ni, il)
		if not np then
			f.nq = {Title = tt, Text = `{tt} Failed: No NPC`}
			return nil
		end
		for _, u in ux or {} do
			local s2, v = rv.SellController:ToggleLock(u)
			if s2 ~= 0 or v ~= false then
				f.nq = {Title = tt, Text = `{tt} Failed: Unlock Fish Failed`}
				return nil
			end
		end
		local c, rt = lc()
		if not rt then return nil, "No Character" end
		ok, e = an(f, c, np, rt.Position)
		if not ok then return nil, e or f.st == "Running" and "Move Failed" or nil end
		if f.st ~= "Running" then return nil end
		local _, st, m = fn()
		f.rp = true
		return st, nil, m
	end
	function f.tq()
		local d, ct, rc2 = pd(), md("Data", "Catalog"), md("Data", "Config", "RaidConfig")
		local ex, ks, mi, n, fs2 = rc2.Exchange, {}, nil, 0, (pd().Inventory or {}).Fishes or {}
		local r, wu, nw = d.Raid or {}, md("Shared", "Lib", "raidWindow").Used, workspace:GetServerTimeNow()
		local nd = ul(rc2.RequiredIsland) and wu(r.ExchangeWindowStart or 0, r.ExchangeCount or 0, nw, rc2.WindowSeconds) < rc2.ExchangesPerWindow and md("Shared", "getItemCount")(d, rc2.TicketId) < (rc2.RewardsPerWindow or rc2.RunsPerWindow or 3) - wu(r.RewardWindowStart or 0, r.RewardCount or 0, nw, rc2.WindowSeconds)
		for _, il in ex.Islands do
			local sp, cs = {}, {}
			for _, x in (ct.Island.GetById(il) or {}).fishes or {} do sp[x.fishId] = true end
			for u, x in fs2 do
				local fo = ct.Fish.GetById(x.fishId)
				if sp[x.fishId] and fo and fo.rarity == ex.Rarity and x.locked ~= true and x.isHuge ~= true then table.insert(cs, u) end
			end
			table.sort(cs, md("Shared", "Lib", "QuestFishRules").CheapestFirst(fs2))
			for i = 1, math.min(#cs, ex.PerIsland) do ks[cs[i]] = true end
			if #cs >= ex.PerIsland then
				n += 1
			elseif not mi and ul(il) then
				mi = il
			end
		end
		return ks, mi, n == #ex.Islands, nd
	end
	function f.rk()
		local rc2 = md("Data", "Config", "RaidConfig")
		if not ul(rc2.RequiredIsland) then return qw(f, "tl", "Raid Ticket Waiting: Snow Island Locked", "Raid Ticket") end
		if os.clock() < (f.tx or 0) then return nil end
		local _, _, ok, nd = f.tq()
		if not (ok and nd) then return nil end
		zx(`[Raid] Going To {rc2.InteractiveIds.TicketNpc} For A Ticket | From {ic() ~= "" and ic() or "Sea"}`)
		local pt = md("Data", "Packets", "RaidPackets").ExchangeTicket
		local st, e = f.nv(rc2.RequiredIsland, rc2.InteractiveIds.TicketNpc, "Raid Ticket", function()
			local s3 = pt:Fire()
			return s3 ~= 3, s3
		end, nil, "Raid Ticket")
		if st == nil then
			f.tx = os.clock() + 60
			return true, e
		end
		local nm = ({[0] = "Ok", "Left", "Not Loaded", "Not Near", "No Ticket", "Daily Limit", "Full", "Busy", "Not Member", "Forfeited", "Wrong Order", "Wrong Phase", "Already Claimed", "Unknown", "Missing Fish", "Error", "On Other Pad", "Starting", "No Gems", "No Books", "Book Full", "Already Traded", "Island Locked"})[st or -1] or tostring(st or "No Response")
		zx(`[Raid] Exchange Ticket: {nm}`)
		if st == 0 then
			f.nq = {Title = "Raid Ticket", Text = "Raid Ticket Exchanged"}
			return true
		end
		f.tx, f.nq = os.clock() + 300, {Title = "Raid Ticket", Text = `Raid Ticket Failed: {nm}`}
		return true
	end
	function f.rz()
		local rc, cf, en = rv.RaidController, md("Data", "Config", "RaidConfig"), md("Data", "Enums", "RaidEnums")
		local rp, ph, d, sn = md("Data", "Packets", "RaidPackets"), rv.RaidController and rv.RaidController._phase or 0, pd(), {}
		for k, v in en.Status do sn[v] = (k:gsub("(%l)(%u)", "%1 %2")) end
		f.ir = ph >= en.Phase.Counting
		local c, r = lc()
		if not r then return nil, "No Character" end
		local function lg(t) zx(`[Raid] {t}`) end
		local function ix2(id, p)
			local o = {}
			for _, x in game:GetService("CollectionService"):GetTagged("Interactive") do
				local q = x:GetAttribute("InteractiveId") == id and (x:IsA("Model") and x:GetPivot().Position or x:IsA("BasePart") and x.Position)
				if q then table.insert(o, {x, q}) end
			end
			table.sort(o, function(a, b) return (a[2] - p).Magnitude < (b[2] - p).Magnitude end)
			return o
		end
		local function fr2(p)
			if zy.fr[p.UserId] == nil then
				local ok, v = pcall(lp.IsFriendsWith, lp, p.UserId)
				zy.fr[p.UserId] = ok and v == true
			end
			return zy.fr[p.UserId]
		end
		local function pk(ps)
			local md2, b0, bs = L.Flags.rt or "Solo", nil, -1
			for _, x in ps do
				local m, n, fz2 = x[1], 0, false
				while m.Parent and m.Parent.Name ~= "Raids" do m = m.Parent end
				local a = m:GetAttribute("RaidPhase")
				for _, p in game:GetService("Players"):GetPlayers() do
					local h = p ~= lp and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
					if h and (h.Position - x[2]).Magnitude <= cf.PadLeaveRadius then n, fz2 = n + 1, fz2 or fr2(p) end
				end
				local op = a == nil or a == en.Phase.Waiting or a == en.Phase.Counting
				local sc = op and n == 0 and (a == nil or a == en.Phase.Waiting) and 0 or op and n < cf.MaxMembers and (md2 == "Anyone" and n or md2 == "With Friends" and fz2 and 10 + n) or nil
				if sc and sc > bs then b0, bs = {x[1], x[2], m.Name, n}, sc end
			end
			return b0
		end
		local function tr2(q)
			local cs, m, b = workspace:FindFirstChild("Cars"), nil, 600
			for _, x in cs and cs:GetChildren() or {} do
				local dd = x:IsA("Model") and x.Name:find("^RaidTruck_") and (x:GetPivot().Position - r.Position).Magnitude
				if dd and dd < b then m, b = x, dd end
			end
			if not m then return nil, "No Truck" end
			local ip, w = RaycastParams.new(), nil
			ip.FilterType, ip.FilterDescendantsInstances, ip.RespectCanCollide = Enum.RaycastFilterType.Exclude, {c, cs, workspace:FindFirstChild("Ocean")}, true
			for rr = 20, 120, 10 do
				for i = 0, 31 do
					local p = q + Vector3.new(math.cos(i * math.pi / 16) * rr, 0, math.sin(i * math.pi / 16) * rr)
					local h = not w and workspace:Raycast(Vector3.new(p.X, 200, p.Z), Vector3.new(0, -400, 0), ip)
					if not w and (not h or h.Material == Enum.Material.Water or h.Position.Y < 2) then w = p end
				end
				if w then break end
			end
			if not w then return nil, "No Water Near Guide" end
			lg(`Truck {m.Name} | {math.floor(b)} Studs To Truck | {math.floor((w - m:GetPivot().Position).Magnitude)} Studs To Water Near Guide`)
			local ok, e = sb(f, m)
			if not ok then return nil, e end
			return dv(f, m, nil, w)
		end
		if ph < en.Phase.AwaitReady then
			if ph >= en.Phase.Counting then
				task.wait(1)
				return true
			end
			local ci, dr = md("Shared", "getItemCount"), d.Raid or {}
			if os.clock() < (f.ry or 0) or ci(d, cf.TicketId) < 1 or not ul(cf.RequiredIsland) or md("Shared", "Lib", "raidWindow").Used(dr.RewardWindowStart or 0, dr.RewardCount or 0, workspace:GetServerTimeNow(), cf.WindowSeconds) >= (cf.RewardsPerWindow or cf.RunsPerWindow or 3) then return nil end
			lg(`Join Trip | Tickets {ci(d, cf.TicketId)} | Team {L.Flags.rt or "Solo"} | From {ic() ~= "" and ic() or "Sea"}`)
			local ok, e = ti(f, cf.RequiredIsland, f.bk())
			if not ok then
				f.ry = os.clock() + 60
				return nil, e or "Snow Trip Failed"
			end
			c, r = lc()
			if not r then return nil, "No Character" end
			local ps = ix2(cf.InteractiveIds.Pad, r.Position)
			if #ps == 0 then
				sq(rg(cf.RequiredIsland) or r.Position, 10)
				ps = ix2(cf.InteractiveIds.Pad, r.Position)
			end
			local pd3 = pk(ps)
			if not pd3 then
				lg(`No Pad For Team {L.Flags.rt or "Solo"} | {#ps} Pads Seen`)
				f.ry = os.clock() + 30
				return qw(f, "rpf", "Raid Waiting: No Free Pad", "Raid")
			end
			ok, e = go(f, pd3[2] + Vector3.new(0, 3, 0))
			if not ok then
				f.ry = os.clock() + 30
				return nil, e or "Move Failed"
			end
			local s1 = rp.JoinPad:Fire()
			lg(`Join Pad {pd3[3]} ({pd3[4]} Others): {sn[s1] or tostring(s1)}`)
			if s1 ~= 0 then
				f.ry, f.nq = os.clock() + 60, {Title = "Raid", Text = `Raid Join Failed: {sn[s1] or "No Response"}`}
				return true
			end
			local t0 = os.clock()
			repeat task.wait(0.5) until (rc._phase or 0) >= en.Phase.AwaitReady or (rc._phase or 0) == en.Phase.Waiting and os.clock() - t0 > 5 or f.st ~= "Running" or os.clock() - t0 > cf.CountdownSeconds + cf.LockMaxSeconds + 30
			lg(`Pad Wait End: Phase {rc._phase or "?"} After {math.floor(os.clock() - t0)} s`)
			return true
		end
		local sl = workspace:FindFirstChild("RaidSlots")
		sl = sl and sl:FindFirstChild(`Slot{rc._slot or 0}`)
		local st2, dn2 = rc._started or 0, rc._done or 0
		local nk = ph == en.Phase.AwaitReady and 1 or ph == en.Phase.Running and st2 == dn2 and dn2 < #cf.Islands and dn2 + 1 or nil
		if nk or ph == en.Phase.Won then
			local ia = nk and sl and sl:FindFirstChild("Indicators")
			ia = ia and ia:FindFirstChild(tostring(nk))
			ia = ia and (ia:IsA("Attachment") and ia or ia:FindFirstChildWhichIsA("Attachment", true))
			local g = ix2(cf.InteractiveIds.StartNpc, ia and ia.WorldPosition or r.Position)[1]
			if not g then
				lg(`No Raid Guide | Phase {ph} | Island {nk or "Claim"}`)
				task.wait(2)
				return true
			end
			if nk and nk > 1 and (g[2] - r.Position).Magnitude > 150 then
				local ok, e = tr2(g[2])
				lg(ok and `Truck To Island {nk}: Arrived` or `Truck To Island {nk} Failed: {e or "Stopped"}`)
				if f.st ~= "Running" then return nil end
				c, r = lc()
				if not r then return nil, "No Character" end
			end
			if (g[2] - r.Position).Magnitude > 10 then
				lg(`Going To Raid Guide {nk and `Island {nk}` or "Claim"} | {math.floor((g[2] - r.Position).Magnitude)} Studs`)
				local i3 = RaycastParams.new()
				i3.FilterType, i3.FilterDescendantsInstances, i3.RespectCanCollide = Enum.RaycastFilterType.Exclude, {c, workspace:FindFirstChild("Cars"), workspace:FindFirstChild("Ocean")}, true
				local ok, e = go(f, aq(c, g[2], r.Position, 10, i3), Vector3.new(g[2].X - r.Position.X, 0, g[2].Z - r.Position.Z).Unit)
				if not ok then return nil, e or "Move Failed" end
			end
			local s2 = (ph == en.Phase.Won and rp.Claim or rp.StartIsland):Fire()
			lg(`{ph == en.Phase.Won and "Claim" or `Start Island {nk}`}: {sn[s2] or tostring(s2)}`)
			if ph == en.Phase.Won and s2 == 0 then f.nq = {Title = "Raid", Text = "Raid Reward Claimed"} end
			task.wait(s2 == 0 and 1 or 2)
			return true
		end
		if ph ~= en.Phase.Running then
			task.wait(1)
			return true
		end
		local sp = {}
		for _, x in sl and sl:GetDescendants() or {} do
			if x.Name == cf.Template.FishSpots then
				for _, y in x:GetChildren() do
					local q = y:IsA("BasePart") and y.Position or y:IsA("Attachment") and y.WorldPosition or y:IsA("Model") and y:GetPivot().Position
					if q then table.insert(sp, q) end
				end
			end
		end
		if not (f.rcs and f.rcs[1] == sl and f.rcs[3] == st2 and #f.rcs[2] == #sp) then lg(`Fish Spots Found: {#sp} In Slot {rc._slot or "?"} | Island {st2}`) end
		f.rcs = {sl, sp, st2}
		local q0, k0, b1 = nil, nil, math.huge
		for _, q in f.rcs[2] do
			local k = `{math.floor(q.X)},{math.floor(q.Z)}`
			if (f.rt[k] or 0) < os.clock() and (q - r.Position).Magnitude < b1 then q0, k0, b1 = q, k, (q - r.Position).Magnitude end
		end
		if not q0 then
			lg("No Free Fish Spot")
			task.wait(2)
			return true
		end
		if f.rsk ~= k0 or not f.rss or (r.Position - f.rss).Magnitude > 8 then
			local ip = RaycastParams.new()
			ip.FilterType, ip.FilterDescendantsInstances, ip.RespectCanCollide = Enum.RaycastFilterType.Exclude, {c, workspace:FindFirstChild("Cars"), workspace:FindFirstChild("Ocean")}, true
			local gp
			local function fl3(h)
				if not (h and h.Material ~= Enum.Material.Water and h.Position.Y > q0.Y + 1 and h.Normal.Y > 0.8) then return false end
				for _, b in f.rbs do
					if ((b - h.Position) * Vector3.new(1, 0, 1)).Magnitude < 5 then return false end
				end
				for _, o in {Vector3.new(1.5, 0, 0), Vector3.new(-1.5, 0, 0), Vector3.new(0, 0, 1.5), Vector3.new(0, 0, -1.5)} do
					local h2 = workspace:Raycast(h.Position + o + Vector3.new(0, 5, 0), Vector3.new(0, -10, 0), ip)
					if not (h2 and math.abs(h2.Position.Y - h.Position.Y) < 1 and h2.Normal.Y > 0.7) then return false end
				end
				return true
			end
			local rmax = math.min(40, ((cf.Fish or {}).ShoreMaxDistance or 45) - 5)
			for rr = 12, rmax, 4 do
				for i = 0, 31 do
					local a = i * math.pi / 16
					local h = not gp and workspace:Raycast(q0 + Vector3.new(math.cos(a) * rr, 100, math.sin(a) * rr), Vector3.new(0, -200, 0), ip)
					if not gp and fl3(h) then gp = h.Position + Vector3.new(0, 3, 0) end
				end
			end
			local hv2 = not gp
			gp = gp or q0 + Vector3.new(16, 9, 0)
			lg(`Fish Spot {k0} | {hv2 and "Hover" or "Stand"} {math.floor(gp.X)}, {math.floor(gp.Y)}, {math.floor(gp.Z)} | {math.floor(b1)} Studs Away`)
			local ok, e = go(f, gp, Vector3.new(q0.X - gp.X, 0, q0.Z - gp.Z).Unit)
			if ok and hv2 then ok, e = hz(f, gp.Y) end
			if not ok then return nil, e or "Move Failed" end
			f.rsk, f.rss = k0, gp
		end
		return q0
	end
	function f.ag() return L.Flags.ag == true end
	function f.ru()
		local d, cf = pd(), md("Data", "Config", "SuperBossConfig").Bosses.celestial_rainbow
		if not ul("island_lotus") then return qw(f, "rl", "Rainbow Boss Waiting: Lotus Island Locked", "Rainbow Boss") end
		if os.clock() < (f.rx or 0) then return nil end
		local sc, nw = (d.SuperBoss or {})[cf.id] or {}, workspace:GetServerTimeNow()
		if rv.sbFull(sc, cf, nw, "Join") then return nil end
		local hoard = rv.bossFull(cf.fishId) -- đã đủ 3/3 hôm nay
		if hoard and L.Flags.rw ~= true and not f.am() then return nil end
		-- Chế độ tích mồi: vẫn câu cá và chế mồi Rainbow nhưng không triệu hồi; hết giới hạn mồi thì tự tắt Auto Rainbow Boss
		local function stop(why)
			if f.am() then
				zv(f, "ras", why, `[Rainbow] {why}, Skip Celestial Until Reset (Auto All Keeps Running)`)
				return nil
			end
			zx(`[Rainbow] {why}, Auto Rainbow Boss Off`)
			f.nq = {Title = "Rainbow Boss", Text = `{why}. Auto Rainbow Boss Turned Off`}
			if ge.__FmRwTg then ge.__FmRwTg:Set(false) end
			return nil
		end
		local fs2, ni, pk, ux = (d.Inventory or {}).Fishes or {}, cf.summonerNpcId, "Summon", {}
		if not hoard and md("Shared", "getItemCount")(d, cf.baitId) > 0 then
			if nw - (f.s.rt or -1e9) < cf.lifetimeSeconds then return nil end
		else
			if rv.sbFull(sc, cf, nw, "Craft") then
				if hoard then return stop("Bait Craft Limit Reached") end
				return nil
			end
			local sp, kp = md("Shared", "Lib", "QuestFishRules").SpeciesOf(cf.recipe.islandId, cf.recipe.rarity), f.kp()
			if #sp ~= cf.recipe.species then return nil end
			for _, fi in sp do
				local lu, ll
				for u, x in fs2 do
					if x.fishId == fi and x.locked ~= true and (not lu or (x.weight or 0) < (fs2[lu].weight or 0)) then lu = u end
					if x.fishId == fi and x.locked == true and not kp[u] and (not ll or (x.weight or 0) < (fs2[ll].weight or 0)) then ll = u end
				end
				if lu and kp[lu] then return qw(f, "rk", "Rainbow Bait Waiting: Fish Kept For Quest", "Rainbow Boss") end
				if not lu and not ll then return nil end
				if not lu then table.insert(ux, ll) end
			end
			ni, pk = cf.crafterNpcId, "CraftBait"
		end
		zx(`[Rainbow] Going To {ni} For {pk} | From {ic() ~= "" and ic() or "Sea"}`)
		local pt = md("Data", "Packets", "SuperBossPackets")[pk]
		local st, e = f.nv(cf.islandId, ni, `Rainbow {pk}`, function()
			local s3 = pt:Fire()
			return s3 ~= 2, s3
		end, ux, "Rainbow Boss")
		if st == nil then
			f.rx = os.clock() + 60
			return true, e
		end
		local nm = ({[0] = "Ok", "Not Loaded", "Not Near", "No Bait", "Daily Limit", "Missing Fish", "Busy", "Error", "Island Locked"})[st or -1] or tostring(st or "No Response")
		zx(`[Rainbow] {pk}: {nm}{hoard and " | Hoarding Bait" or ""}`)
		if hoard and st == 4 then return stop("Bait Limit Reached") end
		if st == 0 then
			if pk == "Summon" then f.s.rt = workspace:GetServerTimeNow() end
			f.nq = {Title = "Rainbow Boss", Text = pk == "Summon" and "Celestial Rainbow Summoned" or "Rainbow Bait Crafted"}
			return true
		end
		f.rx, f.nq = os.clock() + 60, {Title = "Rainbow Boss", Text = `Rainbow {pk == "Summon" and "Summon" or "Bait"} Failed: {nm}`}
		return true
	end
	function f.lo()
		if os.clock() < (f.lx or 0) then return end
		local ct, ba, eq2, sp = md("Data", "Catalog"), md("Utils", "skillBookAvailability"), rv.EquipmentsController, `Ukoric/Configs/FishingMaster/{lp.Name}_Books.txt`
		local function fe(e)
			zx(`[Gear] {e}`)
			f.lx = os.clock() + 60
			qw(f, "gr", e, "Gear")
		end
		local function bs(id) return ((pd().Rods or {})[id] or {}).BookSlots or {} end
		local function ra(id, r)
			local c, a = ct.Rod.GetById(id), 0
			for _, x in c and md("Shared", "Lib", "RodModifiers").Resolve(c, r) or {} do
				if x.stat == "attackDamage" and x.op == "add" then a += x.value end
			end
			return a
		end
		local function sl(id)
			local c, o = ct.Rod.GetById(id), {}
			local lv = md("Shared", "Lib", "getRequiredExp_Level").getLevel(((pd().Rods or {})[id] or {}).MasteryXp or 0)
			for n, u in c and c.slotUnlockLevels or {} do
				if n <= (c.skillSlots or 0) and u <= lv then table.insert(o, n) end
			end
			return o
		end
		local function pb(b, i, id)
			local x = eq2.EquipMoveset:Fire(b, i)
			if x ~= "Success" then return nil, `Book Equip Failed: {x or "No Response"}` end
			local dl = os.clock() + 3
			repeat task.wait(0.2) until (bs(id)[`Slot{i}`] or "") == b or b == "" and bs(id)[`Slot{i}`] == "None" or os.clock() > dl
			return true
		end
		local function cr(id)
			for s, b in bs(id) do
				local i = tonumber(tostring(s):match("%d+"))
				if i and b ~= "" and b ~= "None" then
					local ok, e = pb("", i, id)
					if not ok then return nil, e end
				end
			end
			return true
		end
		local function er(id)
			if pd().RodEquip == id then return true end
			if eq2.EquipmentEquip:Fire("rod", id) ~= true then return nil, "Rod Equip Failed: Refused" end
			local dl = os.clock() + 5
			repeat task.wait(0.2) until pd().RodEquip == id or os.clock() > dl
			if pd().RodEquip ~= id then return nil, "Rod Equip Failed: Timeout" end
			return true
		end
		local function bf(d, id, rm)
			local on, fm, b0, v0 = {}, 0, nil, -1
			for _, b in bs(id) do on[b] = true end
			for b in (d.Inventory or {}).Books or {} do
				if (ct.Skill.GetById(b) or {}).rarity == "Mythical" then fm += ba.GetCounts(d, b).available end
			end
			for b in (d.Inventory or {}).Books or {} do
				local c = ct.Skill.GetById(b)
				local v = c and c.damageCoef or 0
				if c and not on[b] and ba.GetCounts(d, b).available > 0 and not (c.rarity == "Mythical" and fm <= rm) and (v > v0 or v == v0 and b < b0) then b0, v0 = b, v end
			end
			return b0
		end
		local function rb()
			local ok, s = pcall(function() return isfile(sp) and readfile(sp) or nil end)
			return ok and type(s) == "string" and s:split("\n") or nil
		end
		local function sv(id, s)
			if rb() then return end
			pcall(writefile, sp, `{id}\n{s.Slot1 or ""}\n{s.Slot2 or ""}\n{s.Slot3 or ""}\n{s.Slot4 or ""}\n`)
			zx(`[Gear] Saved Books Of {id}`)
		end
		local d = pd()
		local cq, il = (d.Quest or {}).Current or {}, ic()
		local q = (cq.Id or "") ~= "" and f.qa() and qp(f) or nil
		if not (q and q[1] == cq.Id) then q = (cq.Id or "") ~= "" and f.ya() and qy(f) or nil end
		if q and q[1] ~= cq.Id then q = nil end
		local pr, qr, rq, fi = q and qe(q[1], cq.Progress) or {}, nil, {}, {}
		for _, x in q and ct.Island.GetAll() or {} do
			for _, y in x.fishes or {} do fi[y.fishId] = x.id end
		end
		for _, pi in {true, false} do
			for _, dg in {false, true} do
				for _, x in pr.Tr or {} do
					if x.raid ~= true and (tonumber(pr[x.field]) or 0) < x.target then
						if x.rodId and (d.Rods or {})[x.rodId] then qr = qr or x.rodId end
						if x.skillId and ((x.islandId or fi[x.fishId or ""]) == il) == pi and (x.event == "SkillDamage") == dg and not table.find(rq, x.skillId) then table.insert(rq, x.skillId) end
					end
				end
			end
		end
		local h, t, ta, cl, gx, rm, bd = d.RodEquip, d.RodEquip, -1, {}, {}, 0, false
		local nq = qr ~= nil or #rq > 0
		for id, r in d.Rods or {} do
			local a = ra(id, r)
			if a > ta or a == ta and id == h then t, ta = id, a end
		end
		t = qr or t
		local sn = not nq and rb()
		if t ~= h then
			for s, b in bs(h) do cl[s] = b end
			if nq then sv(h, cl) end
			local ok, e = cr(h)
			if ok then ok, e = er(t) end
			if ok then zx(`[Gear] Rod {h} -> {t}`) else fe(e); bd, t = true, pd().RodEquip end
		end
		for id, r in bd and {} or pd().Rods or {} do
			for _, b in id ~= t and r.BookSlots or {} do
				if b ~= "" and b ~= "None" and not table.find(gx, id) then table.insert(gx, id) end
			end
		end
		for _, id in gx do
			local ok, e = er(id)
			if ok then ok, e = cr(id) end
			local o2, e2 = er(t)
			if not (ok and o2) then fe(e or e2); bd, t = true, pd().RodEquip; break end
			zx(`[Gear] Books Taken Off {id}`)
		end
		if bd then sn, rq = nil, {} end
		if sn then cl = {Slot1 = sn[2], Slot2 = sn[3], Slot3 = sn[4], Slot4 = sn[5]} end
		for _, r in rq do
			local d2, s2, sx, lv, hv = pd(), bs(t), nil, math.huge, false
			for _, x in s2 do
				if x == r then hv = true end
			end
			if not hv and (((d2.Inventory or {}).Books or {})[r] or 0) < 1 then
				qw(f, `gb{r}`, `{q[9] and "Soul" or "Rod"} Quest Waiting: No {(ct.Skill.GetById(r) or {}).name or r} Book`, q[9] and "Soul Quest" or "Rod Quest")
			elseif not hv and ba.GetCounts(d2, r).available > 0 then
				for _, n in sl(t) do
					local x = s2[`Slot{n}`] or ""
					if not sx and (x == "" or x == "None") then sx, lv = n, -1 end
				end
				for _, n in lv > 0 and sl(t) or {} do
					local x = s2[`Slot{n}`] or ""
					local v = (ct.Skill.GetById(x) or {}).damageCoef or 0
					if not table.find(rq, x) and v < lv then sx, lv = n, v end
				end
				if sx then
					sv(t, s2)
					local o = rb()
					if o then
						o[6] = `{o[6] or ""},{r}`
						pcall(writefile, sp, table.concat(o, "\n"))
					end
					local ok, e = pb(r, sx, t)
					if not ok then fe(e); return end
					zx(`[Gear] Quest {q[1]} {t} Slot{sx}: {r}`)
				end
			end
		end
		if sn then
			local pl = (sn[6] or ""):split(",")
			for _, n in sl(t) do
				local k = `Slot{n}`
				local v = bs(t)[k] or ""
				if v ~= "" and v ~= cl[k] and table.find(pl, v) then
					local ok, e = pb("", n, t)
					if not ok then fe(e); return end
					zx(`[Gear] Quest Book Off {t} {k}: {v}`)
				end
			end
		end
		for _, n in sl(t) do
			local d2, k = pd(), `Slot{n}`
			local v, c0, on = bs(t)[k] or "", cl[k], false
			for _, x in bs(t) do
				if x == c0 then on = true end
			end
			if v == "" or v == "None" then
				local b = type(c0) == "string" and c0 ~= "" and c0 ~= "None" and not on and ba.GetCounts(d2, c0).available > 0 and c0 or bf(d2, t, rm)
				if b then
					local ok, e = pb(b, n, t)
					if not ok then fe(e); return end
					zx(`[Gear] {t} {k}: {b}`)
				end
			end
		end
		if sn then
			pcall(delfile, sp)
			zx(`[Gear] Books Restored From {sn[1] or "?"}`)
		end
	end
	-- (v1.22.0) Bộ skill cho Auto Gear: đánh boss thì nạp bộ đã lưu (không đổi bừa), farm cá thì xoay chiêu theo độ thành thạo (pd().SkillMastery).
	-- Không chạy khi đang bật quest Rod/Soul (f.lo đang tự lo sách cho quest). Chỉ thay sách ở ô đang mở của rod đang cầm; không câu dở thì mới đổi.
	function f.gs(mode)
		if not f.ag() or f.qa() or f.ya() then return end
		local okr, rl = pcall(function() return rv.FishingController:IsReeling() end)
		if okr and rl then return end
		local d, hs = pd(), game:GetService("HttpService")
		local t = d.RodEquip
		if type(t) ~= "string" or t == "" or t == "None" then return end
		local ct, ba, eq2 = md("Data", "Catalog"), md("Utils", "skillBookAvailability"), rv.EquipmentsController
		local sp = `Ukoric/Configs/FishingMaster/{lp.Name}_SkillSet.json`
		local function bs() return ((pd().Rods or {})[t] or {}).BookSlots or {} end
		local function sl()
			local c, o = ct.Rod.GetById(t), {}
			local lv = md("Shared", "Lib", "getRequiredExp_Level").getLevel(((pd().Rods or {})[t] or {}).MasteryXp or 0)
			for n, u in c and c.slotUnlockLevels or {} do
				if n <= (c.skillSlots or 0) and u <= lv then table.insert(o, n) end
			end
			table.sort(o)
			return o
		end
		local function pb(b, i)
			local x = eq2.EquipMoveset:Fire(b, i)
			if x ~= "Success" then return nil, `Book Equip Failed: {x or "No Response"}` end
			local dl = os.clock() + 3
			repeat task.wait(0.2) until (bs()[`Slot{i}`] or "") == b or b == "" and bs()[`Slot{i}`] == "None" or os.clock() > dl
			return true
		end
		local function fail(e)
			zx(`[Skill] {e}`)
			f.sx = os.clock() + 120
			return nil, e
		end
		if mode == "boss" then
			if L.Flags.bsk == false then return true end
			local okf, sv = pcall(function() return isfile(sp) and hs:JSONDecode(readfile(sp)) or nil end)
			local want = okf and type(sv) == "table" and sv.boss
			if type(want) ~= "table" then return true end
			for _ = 1, 2 do
				local ch = false
				for _, n in sl() do
					local b, cur = want[n], bs()
					if type(b) == "string" and b ~= "" and b ~= "None" and cur[`Slot{n}`] ~= b then
						local at
						for k, x in cur do
							if x == b then at = tonumber(tostring(k):match("%d+")) end
						end
						if at then
							local ok, e = pb("", at)
							if not ok then return fail(e) end
						end
						if ba.GetCounts(pd(), b).available > 0 then
							local ok, e = pb(b, n)
							if not ok then return fail(e) end
							ch = true
							zx(`[Skill] Boss Set {t} Slot{n}: {b}`)
						else
							zv(f, "gsm", `{n}{b}`, `[Skill] Boss Set Missing Book {(ct.Skill.GetById(b) or {}).name or b} (Slot{n})`)
						end
					end
				end
				if not ch then break end
			end
			return true
		end
		if L.Flags.srt ~= true then return true end
		if os.clock() < (f.sx or 0) then return true end
		f.sx = os.clock() + (tonumber(L.Flags.ri) or 10) * 60
		-- Mỗi lần dùng một chiêu thì mastery của chiêu đó +10 (người dùng xác nhận). Chỉ xoay Ô ĐẦU TIÊN; các ô còn lại giữ nguyên để gặp cá mạnh vẫn câu nhanh.
		local cur, ms, cap, eqd, sls = bs(), d.SkillMastery or {}, 990, {}, sl()
		for _, v in ms do
			if type(v) == "number" and v > cap then cap = v end
		end
		local hi = sls[1]
		if not hi then return true end
		for _, n in sls do
			local b = cur[`Slot{n}`]
			if type(b) == "string" and b ~= "" and b ~= "None" then eqd[b] = true end
		end
		local hb = cur[`Slot{hi}`]
		if type(hb) ~= "string" or hb == "None" then hb = "" end
		local hm = hb ~= "" and (tonumber(ms[hb]) or 0) or math.huge
		local nb, nm
		for b in (d.Inventory or {}).Books or {} do
			local m = tonumber(ms[b]) or 0
			if not eqd[b] and m < cap and m < hm and ba.GetCounts(d, b).available > 0 and (not nm or m < nm) then nb, nm = b, m end
		end
		if not nb then return true end
		local ok, e = pb(nb, hi)
		if not ok then return fail(e) end
		zx(`[Skill] Rotate {t} Slot{hi}: {hb ~= "" and hb or "-"} ({hb ~= "" and hm or 0}) -> {nb} ({nm}) | Cap {cap}`)
		return true
	end
	function f.bk() return bi[L.Flags.sb] or "truck" end
	function f.iw()
		local j, id, g, b, t, u, o = ge.__FmI, ix[L.Flags.si], ge.__FmG, ge.__FmR, ge.__FmT, ge.__FmU, ge.__FmO
		return g and not g.dn and (g.bz or g.rq and not f.bu) or b and not b.dn and (b.bz or b.rq and not f.bu) or j and not j.dn and (j.bz or id and ic() ~= id) or t and not t.dn and t.bz or u and not u.dn and (u.bz or u.rq and not f.bu) or o and not o.dn and (o.bz or o.rq and not f.bu) or false
	end
	ge.__FmF = f
	task.spawn(function()
		while not f.dn do
			local x = f.nq
			if x then
				f.nq = false
				gw:Notify(x)
			end
			task.wait(0.5)
		end
	end)
	local ok, e = cx(fb, f)
	if not ok then f.why = `Auto Fish Failed: {e}` end
	f.dn = true
	if ge.__FmF ~= f or not f.why then return end
	task.spawn(function()
		local sk, sv = pcall(xt)
		if sk then zx(sv) end
	end)
	gw:Notify({Title = "Auto Fish", Text = f.why})
	ft:Set(false)
end

local function ib(j)
	local n = 0
	while j.st == "Running" do
		local id, fm = ix[L.Flags.si], ge.__FmF
		if not id then j.why = "Auto Island Failed: No Island Selected"; return end
		if ic() == id then j.ar = true; return end
		if not (fm and not fm.dn and fm.bz or ge.__FmG and not ge.__FmG.dn and ge.__FmG.bz) then
			j.bz = true
			local ok, e = ti(j, id, bi[L.Flags.sb] or "truck")
			j.bz = false
			if ok then j.ar = true; return end
			n = j.st == "Running" and n + 1 or n
			if n >= 3 then j.why = `Auto Island Failed: {e}`; return end
		end
		task.wait(1)
	end
end

local it
function U.is()
	local o = ge.__FmI
	if o then
		o.st = "Stopped"
		local dl = os.clock() + 5
		repeat task.wait(0.1) until o.dn or os.clock() > dl
	end
	local j = {st = "Running", ar = false}
	ge.__FmI = j
	local ok, e = cx(ib, j)
	if not ok then j.why = `Auto Island Failed: {e}` end
	j.dn = true
	if ge.__FmI ~= j or not (j.why or j.ar) then return end
	if j.why then gw:Notify({Title = "Auto Island", Text = j.why}) end
	it:Set(false)
end

local nz, nl, nj = {
	{"Fish Merchant - Starter Island", "npc_fish_seller", "island_starter"},
	{"Rod Merchant - Starter Island", "npc_rod_shop", "island_starter"},
	{"Boat Merchant - Starter Island", "npc_car_merchant", "island_starter"},
	{"Skill Master", "npc_gacha_book", "island_starter"},
	{"Auras Dealer", "npc_gacha_aura", "island_starter"},
	{"Unit Summoner", "npc_gacha_unit", "island_starter"},
	{"Skill Market", "npc_premium_skill", "island_starter"},
	{"Daily Quests - Starter Island", "npc_daily_quest", "island_starter"},
	{"Jungle Island Guide", "npc_unlock_island_2", "island_jungle"},
	{"Fish Merchant - Jungle Island", "npc_fish_seller", "island_jungle"},
	{"Rod Merchant - Jungle Island", "npc_rod_shop", "island_jungle"},
	{"Boat Merchant - Jungle Island", "npc_car_merchant", "island_jungle"},
	{"Daily Quests - Jungle Island", "npc_daily_quest", "island_jungle"},
	{"Desert Island Guide", "npc_unlock_island_3", "island_desert"},
	{"Fish Merchant - Desert Island", "npc_fish_seller", "island_desert"},
	{"Rod Merchant - Desert Island", "npc_rod_shop", "island_desert"},
	{"Boat Merchant - Desert Island", "npc_car_merchant", "island_desert"},
	{"Daily Quests - Desert Island", "npc_daily_quest", "island_desert"},
	{"White Tiger Guardian", "npc_white_tiger", "island_desert"},
	{"Sage Yijiu", "npc_sage_yijiu", "island_desert"},
	{"Snow Island Guide", "npc_unlock_island_4", "island_snow"},
	{"Fish Merchant - Snow Island", "npc_fish_seller", "island_snow"},
	{"Rod Merchant - Snow Island", "npc_rod_shop", "island_snow"},
	{"Boat Merchant - Snow Island", "npc_car_merchant", "island_snow"},
	{"Daily Quests - Snow Island", "npc_daily_quest", "island_snow"},
	{"Phoenix Guardian", "npc_phoenix", "island_snow"},
	{"Taiji Master", "npc_giang_lao_snow", "island_snow"},
	{"Ticket Keeper", "npc_raid_ticket", "island_snow"},
	{"Volcanic Island Guide", "npc_unlock_island_5", "island_volcano"},
	{"Fish Merchant - Volcanic Island", "npc_fish_seller", "island_volcano"},
	{"Boat Merchant - Volcanic Island", "npc_car_merchant", "island_volcano"},
	{"Daily Quests - Volcanic Island", "npc_daily_quest", "island_volcano"},
	{"Crimson Bead Craftsman", "npc_crimson_bead_rod", "island_volcano"},
	{"Bamboo Rod Craftsman", "npc_bamboo_rod", "island_volcano"},
	{"Azure Dragon Guardian", "npc_azure_dragon", "island_volcano"},
	{"Duan Gan", "npc_duan_gan_volcano", "island_volcano"},
	{"Fossil Island Guide", "npc_unlock_island_6", "island_fossil"},
	{"Fish Merchant - Fossil Island", "npc_fish_seller", "island_fossil"},
	{"Boat Merchant - Fossil Island", "npc_car_merchant", "island_fossil"},
	{"Daily Quests - Fossil Island", "npc_daily_quest", "island_fossil"},
	{"Heaven Piercer Craftsman", "npc_ha_dieu_de_fossil", "island_fossil"},
	{"Zen Staff Craftsman", "npc_fei_tian_fossil", "island_fossil"},
	{"Dread Fish Craftsman", "npc_dread_fish_rod", "island_fossil"},
	{"Supreme King Guardian", "npc_supreme_king", "island_fossil"},
	{"Lotus Island Guide", "npc_unlock_island_7", "island_lotus"},
	{"Fish Merchant - Lotus Island", "npc_fish_seller", "island_lotus"},
	{"Boat Merchant - Lotus Island", "npc_car_merchant", "island_lotus"},
	{"Daily Quests - Lotus Island", "npc_daily_quest", "island_lotus"},
	{"Skill Master - Lotus Island", "npc_gacha_book", "island_lotus"},
	{"Auras Dealer - Lotus Island", "npc_gacha_aura", "island_lotus"},
	{"Unit Summoner - Lotus Island", "npc_gacha_unit", "island_lotus"},
	{"Skill Market - Lotus Island", "npc_premium_skill", "island_lotus"},
	{"Chu Xin - Rod Quests", "npc_chu_xin_rod", "island_lotus"},
	{"Rainbow Bait Crafter", "npc_rainbow_bait_crafter", "island_lotus"},
	{"Super Boss Summoner", "npc_super_boss_summoner", "island_lotus"},
}, {}, {}
for _, v in nz do
	table.insert(nl, v[1])
	nj[v[1]] = v
end

local function ne(v)
	local w = workspace:FindFirstChild("World")
	local fo = w and w:FindFirstChild("Islands") and w.Islands:FindFirstChild(v[3])
	if not fo then return nil end
	for _, x in game:GetService("CollectionService"):GetTagged("Interactive") do
		if x:GetAttribute("InteractiveId") == v[2] and x:IsDescendantOf(fo) then
			local pa = (x:FindFirstChildWhichIsA("ProximityPrompt", true) or {}).Parent
			return pa and (pa:IsA("BasePart") and pa.Position or pa:IsA("Attachment") and pa.WorldPosition) or x:IsA("Model") and x:GetPivot().Position or x:IsA("BasePart") and x.Position or nil
		end
	end
	return nil
end

local function nw(j)
	local v, n = nj[L.Flags.sv], 0
	if not v then j.why = "Teleport Failed: No NPC Selected"; return end
	while j.st == "Running" do
		local fm = ge.__FmF
		if not (fm and not fm.dn and fm.bz or ge.__FmG and not ge.__FmG.dn and ge.__FmG.bz) then
			j.bz = true
			local ok, e = ti(j, v[3], bi[L.Flags.sb] or "truck")
			local c, r = lc()
			local np = ok and r and ne(v)
			if ok and r and not np then
				local g = rg(v[3])
				sq(g and Vector3.new(g.X, 2, g.Z) or r.Position, 10)
				np = ne(v)
			end
			if ok and not r then ok, e = nil, "No Character" end
			if ok and not np then ok, e = nil, "NPC Not Found" end
			if ok and j.st == "Running" then
				local sp = aq(c, np, r.Position)
				ok, e = go(j, sp,Vector3.new(np.X - sp.X, 0, np.Z - sp.Z).Unit)
			end
			j.bz = false
			if ok and j.st == "Running" then j.ar = true; return end
			if e == "NPC Not Found" then j.why = `Teleport Failed: {e}`; return end
			n = j.st == "Running" and n + 1 or n
			if n >= 3 then j.why = `Teleport Failed: {e or "Move Failed"}`; return end
		end
		task.wait(1)
	end
end

local nk
function U.ny()
	local o = ge.__FmT
	if o then
		o.st = "Stopped"
		local dl = os.clock() + 5
		repeat task.wait(0.1) until o.dn or os.clock() > dl
	end
	local j = {st = "Running", ar = false}
	ge.__FmT = j
	local ok, e = cx(nw, j)
	if not ok then j.why = `Teleport Failed: {e}` end
	j.dn = true
	if ge.__FmT ~= j or not (j.why or j.ar) then return end
	if j.why then gw:Notify({Title = "Teleport", Text = j.why}) end
	nk:Set(false)
end

local ga, gm = {"Skill Master", "Ocean Chest", "Dragon Chest", "Aura", "Unit"}, {["Ocean Chest"] = "crate_ocean_chest", ["Dragon Chest"] = "crate_dragon_chest"}

local function fw()
	local x = ge.__FmF
	return x and not x.dn and (x.bz or x.bu) or false
end

function U.gl(j)
	local RK = {Common = 1, Uncommon = 2, Rare = 3, Epic = 4, Legendary = 5, Mythical = 6, Divine = 7}
	local sc = rv.SkillGachaController
	local function on() return j.st == "Running" and ge.__FmGT == j.tk and L.Flags.gs == true end
	-- (v1.45.0) Tự dừng khi chạm pity: pity reset/giảm sau lượt roll là đã chạm mốc
	local function pitySnap()
		local d = pd() or {}
		local gd = L.Flags.gk == "Unit" and nil or L.Flags.gk == "Aura" and d.AuraGacha or gm[L.Flags.gk] and d.CrateGacha or d.SkillGacha
		local pp = type(gd) == "table" and gd.Pity or nil
		local vals = {}
		local function walk(v, path)
			if type(v) == "table" then for k2, x in v do walk(x, `{path}.{tostring(k2)}`) end
			elseif type(v) == "number" then vals[path] = v end
		end
		if type(pp) == "table" then walk(pp, "Pity") end
		return vals
	end
	local function pityHit(before, after)
		for path, v in before do
			local a = after[path]
			if a and a < v then return path, v, a end
		end
		return nil
	end
	while on() do
		local k, cr = L.Flags.gr == "x10" and 10 or 1, gm[L.Flags.gk]
		local mx, rsv = math.floor(tonumber(L.Flags.gn) or 0), tonumber(L.Flags.gv) or 0
		local so = RK[L.Flags.gt] or 0
		local nm0 = tostring(L.Flags.gi or ""):lower()
		nm0 = nm0:gsub("^%s+", ""):gsub("%s+$", "")
		if mx > 0 and (j.n or 0) >= mx then j.why = `Auto Roll Stopped: Reached {mx} Rolls` return end
		if mx > 0 and mx - (j.n or 0) < k then k = 1 end
		local cc = cr and md("Data", "Config", "CrateConfig").GetCrate(cr)
		if cr and not cc then
			j.why = "Auto Roll Failed: No Chest"
			return
		end
		local ag, ut = L.Flags.gk == "Aura" and md("Data", "Config", "AuraGachaConfig").Pull, L.Flags.gk == "Unit" and rv.UnitGachaController
		local nm = cc and cc.DisplayName or ag and "Aura" or ut and "Unit" or "Skill Master"
		local function ca()
			local d = pd()
			if cc then return (((d.CrateGacha or {}).Credits or {})[cr] or 0) >= k or ((cc.Currency == "Coin" and d.Coin or d.Gem) or 0) >= (cc.Prices[k] or math.huge) end
			if ag then return ((d.AuraGacha or {}).Credits or 0) >= k or (d.Gem or 0) >= math.ceil(ag.CostGem * k * (ag.BulkDiscount[k] or 1)) end
			local q = (ut or sc).GetQuote:Fire(k)
			if type(q) ~= "table" or not q.ok then return nil, type(q) == "table" and q.reason or "No Quote" end
			if ut and (q.storage_available or 0) < k then return nil, "Storage Full" end
			return (d.Coin or 0) >= q.coin_cost
		end
		-- true nếu quay tiếp sẽ làm tiền còn lại thấp hơn mức giữ lại
		local function rs()
			if rsv <= 0 then return false end
			local d = pd()
			if cc then
				if (((d.CrateGacha or {}).Credits or {})[cr] or 0) >= k then return false end
				return ((cc.Currency == "Coin" and d.Coin or d.Gem) or 0) - (cc.Prices[k] or 0) < rsv
			end
			if ag then
				if ((d.AuraGacha or {}).Credits or 0) >= k then return false end
				return (d.Gem or 0) - math.ceil(ag.CostGem * k * (ag.BulkDiscount[k] or 1)) < rsv
			end
			local q = (ut or sc).GetQuote:Fire(k)
			if type(q) ~= "table" or not q.ok then return false end
			return (d.Coin or 0) - q.coin_cost < rsv
		end
		local af, ae = ca()
		if ae then
			j.why = `Auto Roll Failed: {ae}`
			return
		end
		if not af then
			task.wait(5)
			continue
		end
		if rs() then j.why = "Auto Roll Stopped: Currency Reserve Reached" return end
		j.rq = true
		while on() and fw() do task.wait(0.5) end
		if not on() then j.rq = false return end
		j.bz, j.rq = true, false
		local r
		while on() do
			if mx > 0 and (j.n or 0) >= mx then break end
			if mx > 0 and mx - (j.n or 0) < k then break end
			if rs() then break end
			local pityBefore = L.Flags.gp and pitySnap() or nil
			local rc = ut or not (cc or ag) and sc
			if rc then rc._requestId = (tonumber(rc._requestId) or 0) + 1 end
			r = cc and rv.CrateGachaController.OpenPacket:Fire(cr, k) or ag and rv.AuraGachaController.Pull:Fire(k) or ut and ut.Pull:Fire(k, ut._requestId) or not (cc or ag or ut) and sc.Pull:Fire("Coin", k, sc._requestId)
			for _ = 1, rc and (type(r) ~= "table" or r.reason == "pending") and 5 or 0 do
				task.wait(3)
				local x = rc.Recover:Fire(rc._requestId)
				if type(x) == "table" and x.reason ~= "pending" and x.reason ~= "none" then r = x; break end
			end
			if type(r) ~= "table" or not r.ok then break end
			local ct, t, hit = md("Data", "Catalog"), {}, nil
			local hh = rv.rollHist()
			for _, x in r.results or {} do
				local sv = cc and ct.RodSkin.GetById(x.rod_skin_id) or ag and ct.Aura.GetById(x.aura_id) or ut and ct.Unit.GetById(x.unit_id) or not (cc or ag or ut) and ct.Skill.GetById(x.skill_id)
				local id = x.rod_skin_id or x.aura_id or x.unit_id or x.skill_id
				local nme = sv and sv.name or id
				table.insert(t, `{nme} ({x.rarity})`)
				table.insert(hh, {os.date("%H:%M:%S"), nm, tostring(nme), tostring(x.rarity)})
				if not hit and ((so > 0 and (RK[x.rarity] or 0) >= so) or (nm0 ~= "" and (tostring(id):lower():find(nm0, 1, true) or tostring(nme):lower():find(nm0, 1, true)))) then
					hit = `{nme} ({x.rarity})`
				end
			end
			while #hh > 300 do table.remove(hh, 1) end
			rv.rollSave()
			j.n = (j.n or 0) + k
			j.nt = {Title = nm, Text = table.concat(t, ", ")}
			if getgenv().__FmHook then pcall(getgenv().__FmHook.gacha, nm, k, t) end
			if hit then
				j.bz = false
				task.wait(0.6)
				j.why = `Auto Roll Stopped: Got {hit}`
				return
			end
			if pityBefore then
				local path, bv, av = pityHit(pityBefore, pitySnap())
				if path then
					j.bz = false
					task.wait(0.6)
					j.why = `Auto Roll Stopped: Pity Reached ({path} {bv} -> {av})`
					return
				end
			end
			task.wait(1)
			if not ca() then break end
		end
		j.bz = false
		if not on() then return end
		if mx > 0 and (j.n or 0) >= mx then j.why = `Auto Roll Stopped: Reached {mx} Rolls` return end
		if rs() then j.why = "Auto Roll Stopped: Currency Reserve Reached" return end
		if type(r) ~= "table" then
			j.why = "Auto Roll Failed: No Response"
			return
		end
		if not r.ok and r.reason ~= "insufficient_coin" and r.reason ~= "insufficient_gem" then
			j.why = `Auto Roll Failed: {r.reason}`
			return
		end
		task.wait(1)
	end
end

local gs
function U.gg()
	ge.__FmGT = (ge.__FmGT or 0) + 1
	local mytk = ge.__FmGT
	local o = ge.__FmG
	if o then
		o.st = "Stopped"
		local dl = os.clock() + 5
		repeat task.wait(0.1) until o.dn or os.clock() > dl
	end
	if ge.__FmGT ~= mytk then return end
	local j = {st = "Running", dn = false, nt = false, bz = false, rq = false, tk = mytk}
	ge.__FmG = j
	task.spawn(function()
		while not j.dn do
			local x = j.nt
			if x then
				j.nt = false
				gw:Notify(x)
			end
			task.wait(0.5)
		end
	end)
	local ok, e = cx(U.gl, j)
	if not ok then j.why = `Auto Roll Failed: {e}` end
	j.dn = true
	if ge.__FmG ~= j or not j.why then return end
	gw:Notify({Title = "Auto Roll", Text = j.why})
	gs:Set(false)
end

local mz, mi = {}, {}
pcall(function()
	local ct, t = md("Data", "Catalog"), {}
	for id, v in md("Data", "Config", "SkillMarketConfig").Listings do
		local x = ct.Skill.GetById(id)
		table.insert(t, {x and x.name or id, id, v.price or 0})
	end
	table.sort(t, function(a, b) return a[3] < b[3] or a[3] == b[3] and a[1] < b[1] end)
	for _, x in t do
		table.insert(mz, x[1])
		mi[x[1]] = x[2]
	end
end)

function U.ml(j)
	local rp, mc = game:GetService("ReplicatedStorage"), rv.SkillMarketController
	local cf, ba, en, sx = md("Data", "Config", "SkillMarketConfig"), md("Utils", "skillBookAvailability"), md("Data", "Config", "EntitlementConfig"), {}
	while j.st == "Running" do
		local st, ea = rp:GetAttribute("SkillMarketStock"), rp:GetAttribute("SkillMarketEndsAt")
		local sl, kl = type(ea) == "number" and ea - cf.IntervalSeconds or 0, type(st) == "string" and st:split(",") or {}
		for _, nm in L.Flags.mm or {} do
			if j.st ~= "Running" then return end
			local id, d = mi[nm], pd()
			local sm = type(d.SkillMarket) == "table" and d.SkillMarket or {}
			if id and table.find(kl, id) and not sx[`{sl}{id}`] and not (sm.SlotStart == sl and (sm.Bought or {})[id]) and (d.Gem or 0) >= (cf.Price(id) or math.huge) and ba.GetCounts(d, id).owned < en.BookStackCap(d) then
				local r = mc.BuyDirect:Fire(id)
				if type(r) ~= "table" then
					j.why = "Auto Buy Skill Market Failed: No Response"
					return
				end
				if r.reason == "ok" then
					j.nt = {Title = "Skill Market", Text = `Bought {nm}`}
				elseif r.reason == "bought" or r.reason == "out_of_stock" or r.reason == "full" then
					sx[`{sl}{id}`] = true
				elseif r.reason ~= "insufficient" and r.reason ~= "busy" then
					j.why = `Auto Buy Skill Market Failed: {r.reason}`
					return
				end
				task.wait(1)
			end
		end
		task.wait(5)
	end
end

function U.xu(j)
	local uc, uo, ct = rv.UnitController, md("Shared", "Units", "UnitCore"), md("Data", "Catalog")
	while j.st == "Running" do
		local d, rr, q = pd(), {}, {}
		for _, r in L.Flags.ur or {} do rr[r] = true end
		for id, u in type(d.Units) == "table" and type(d.Units.Owned) == "table" and d.Units.Owned or {} do
			if type(u) == "table" and rr[u.Rarity] and u.locked ~= true and not uo.IsEquipped(d.Units, id) then table.insert(q, id) end
		end
		if #q > 0 then
			j.rq = true
			while j.st == "Running" and fw() do task.wait(0.5) end
			if j.st ~= "Running" then return end
			j.bz, j.rq = true, false
			local t = {}
			for _, id in q do
				if j.st ~= "Running" then break end
				local u = (pd().Units.Owned or {})[id]
				if u and u.locked ~= true and not uo.IsEquipped(pd().Units, id) then
					local ok, e = uc:RemoveUnit(id)
					if ok ~= true then
						if e == "fishing_locked" then break end
						if e ~= "locked" and e ~= "equipped" then
							j.bz = false
							j.why = `Auto Delete Unit Failed: {e or "No Response"}`
							return
						end
					else
						local x = ct.Unit.GetById(u.UnitId)
						table.insert(t, `{x and x.name or u.UnitId} ({u.Rarity})`)
						task.wait(0.5)
					end
				end
			end
			j.bz = false
			if #t > 0 then j.nt = {Title = "Unit", Text = `Deleted {table.concat(t, ", ")}`} end
		end
		task.wait(5)
	end
end

local xk
function U.xy()
	local o = ge.__FmU
	if o then
		o.st = "Stopped"
		local dl = os.clock() + 5
		repeat task.wait(0.1) until o.dn or os.clock() > dl
	end
	local j = {st = "Running", dn = false, nt = false, bz = false, rq = false}
	ge.__FmU = j
	task.spawn(function()
		while not j.dn do
			local x = j.nt
			if x then
				j.nt = false
				gw:Notify(x)
			end
			task.wait(0.5)
		end
	end)
	local ok, e = cx(U.xu, j)
	if not ok then j.why = `Auto Delete Unit Failed: {e}` end
	j.dn = true
	if ge.__FmU ~= j or not j.why then return end
	gw:Notify({Title = "Unit", Text = j.why})
	xk:Set(false)
end

function U.xo(j)
	local ec, ct = rv.EquipmentsController, md("Data", "Catalog")
	local function al(d, k)
		local a = type(d.Inventory) == "table" and type(d.Inventory.Auras) == "table" and d.Inventory.Auras[k]
		local c = type(a) == "table" and type(a.catalogId) == "string" and ct.Aura.GetById(a.catalogId)
		return c and a.locked ~= true and d.AuraEquip ~= k and c or nil
	end
	while j.st == "Running" do
		local d, rr, q = pd(), {}, {}
		for _, r in L.Flags.xr or {} do rr[r] = true end
		for k in type(d.Inventory) == "table" and type(d.Inventory.Auras) == "table" and d.Inventory.Auras or {} do
			local c = al(d, k)
			if c and rr[c.rarity] then table.insert(q, k) end
		end
		if #q > 0 then
			j.rq = true
			while j.st == "Running" and fw() do task.wait(0.5) end
			if j.st ~= "Running" then return end
			j.bz, j.rq = true, false
			local t = {}
			for _, k in q do
				if j.st ~= "Running" then break end
				local c = al(pd(), k)
				if c and rr[c.rarity] then
					local ok = ec.EquipmentRemove:Fire("aura", k)
					if ok ~= true then
						j.bz = false
						j.why = ok == false and "Auto Delete Aura Failed: Remove Refused" or "Auto Delete Aura Failed: No Response"
						return
					end
					table.insert(t, `{c.name or c.id} ({c.rarity})`)
					task.wait(0.5)
				end
			end
			j.bz = false
			if #t > 0 then j.nt = {Title = "Aura", Text = `Deleted {table.concat(t, ", ")}`} end
		end
		task.wait(5)
	end
end

local xz
function U.xw()
	local o = ge.__FmO
	if o then
		o.st = "Stopped"
		local dl = os.clock() + 5
		repeat task.wait(0.1) until o.dn or os.clock() > dl
	end
	local j = {st = "Running", dn = false, nt = false, bz = false, rq = false}
	ge.__FmO = j
	task.spawn(function()
		while not j.dn do
			local x = j.nt
			if x then
				j.nt = false
				gw:Notify(x)
			end
			task.wait(0.5)
		end
	end)
	local ok, e = cx(U.xo, j)
	if not ok then j.why = `Auto Delete Aura Failed: {e}` end
	j.dn = true
	if ge.__FmO ~= j or not j.why then return end
	gw:Notify({Title = "Aura", Text = j.why})
	xz:Set(false)
end

local mk
function U.mg()
	local o = ge.__FmM
	if o then
		o.st = "Stopped"
		local dl = os.clock() + 5
		repeat task.wait(0.1) until o.dn or os.clock() > dl
	end
	local j = {st = "Running", dn = false, nt = false}
	ge.__FmM = j
	task.spawn(function()
		while not j.dn do
			local x = j.nt
			if x then
				j.nt = false
				gw:Notify(x)
			end
			task.wait(0.5)
		end
	end)
	local ok, e = cx(U.ml, j)
	if not ok then j.why = `Auto Buy Skill Market Failed: {e}` end
	j.dn = true
	if ge.__FmM ~= j or not j.why then return end
	gw:Notify({Title = "Skill Market", Text = j.why})
	mk:Set(false)
end

local rz, ri = {}, {}
for _, x in {{"Stone Rod", "stone_rod"}, {"Iron Rod", "iron_rod"}, {"Golden Rod", "golden_rod"}, {"Steel Rod", "steel_rod"}, {"Golden Steel Rod", "golden_steel_rod"}, {"Diamond Steel Rod", "diamond_steel_rod"}, {"Taoist Rod", "taoist_rod"}, {"Legacy Rod", "legacy_rod"}} do
	table.insert(rz, x[1])
	ri[x[1]] = x[2]
end

local function rm(id)
	for k = 1, 2 do
		for _, x in game:GetService("CollectionService"):GetTagged("Interactive") do
			if x:GetAttribute("InteractiveId") == "npc_rod_shop" and x:GetAttribute("IslandId") == id then
				local q = x:IsA("Model") and x:GetPivot().Position or x:IsA("BasePart") and x.Position
				if q then return q end
			end
		end
		local g = k == 1 and rg(id)
		if g then sq(Vector3.new(g.X, 2, g.Z), 10) end
	end
	return nil
end

local function ru(j, id, il)
	local ok, e = ti(j, il, bi[L.Flags.sb] or "truck")
	if not ok then return nil, e or j.st == "Running" and "Move Failed" or nil end
	local np = rm(il)
	if not np then return nil, "No Rod Merchant" end
	local c, rt = lc()
	if not rt then return nil, "No Character" end
	local sp = aq(c, np, rt.Position)
	ok, e = go(j, sp, Vector3.new(np.X - sp.X, 0, np.Z - sp.Z).Unit)
	if not ok then return nil, e or j.st == "Running" and "Move Failed" or nil end
	if j.st ~= "Running" then return nil end
	local r = rv.FishingRodShopController.PurchaseRod:Fire(id)
	if r == nil then return nil, "No Response" end
	if r ~= true then return nil, "Purchase Refused" end
	j.by = true
	local eqc = rv.EquipmentsController
	if not eqc then return nil, "No EquipmentsController" end
	if eqc.EquipmentEquip:Fire("rod", id) ~= true then return nil, "Equip Refused" end
	local dl = os.clock() + 5
	repeat task.wait(0.1) until pd().RodEquip == id or os.clock() > dl
	if pd().RodEquip ~= id then return nil, "Equip Timeout" end
	return true
end

function U.rj(j)
	local nm = L.Flags.rd
	local id = ri[nm]
	if not id then j.why = "Auto Buy Rod Failed: No Rod Selected"; return end
	local cf = md("Data", "Config", "RodShopConfig")[id]
	if not cf then j.why = "Auto Buy Rod Failed: No Price"; return end
	while j.st == "Running" do
		local d = pd()
		if d.Rods and d.Rods[id] then j.why = "Auto Buy Rod Failed: Already Owned"; return end
		if not ul(cf.islandId) then j.why = "Auto Buy Rod Failed: Island Locked"; return end
		if (d.Coin or 0) < cf.price then
			task.wait(5)
			continue
		end
		j.rq = true
		while j.st == "Running" and (fw() or ge.__FmG and not ge.__FmG.dn and ge.__FmG.bz or ge.__FmI and not ge.__FmI.dn or ge.__FmT and not ge.__FmT.dn) do task.wait(0.5) end
		if j.st ~= "Running" then return end
		j.bz, j.rq = true, false
		local _, rt = lc()
		if not rt then j.why = "Auto Buy Rod Failed: No Character"; return end
		local o, oi = rt.CFrame, ic()
		local ok, e = ru(j, id, cf.islandId)
		local hk, he = true, nil
		if j.st == "Running" and oi ~= "" and ic() ~= oi then hk, he = ti(j, oi, bi[L.Flags.sb] or "truck") end
		if hk and j.st == "Running" and ic() == oi then hk, he = go(j, o.Position, Vector3.new(o.LookVector.X, 0, o.LookVector.Z).Unit) end
		j.bz = false
		if j.st ~= "Running" then return end
		local t = ok and `Bought {nm}` or j.by and `Bought {nm}, {e}` or `Auto Buy Rod Failed: {e}`
		j.why = hk and t or `{t}, Return Failed: {he or "Move Failed"}`
		return
	end
end

local rk
function U.rh()
	local o = ge.__FmR
	if o then
		o.st = "Stopped"
		local dl = os.clock() + 5
		repeat task.wait(0.1) until o.dn or os.clock() > dl
	end
	local j = {st = "Running", dn = false, bz = false, rq = false, by = false}
	ge.__FmR = j
	local ok, e = cx(U.rj, j)
	if not ok then j.why = `Auto Buy Rod Failed: {e}` end
	j.dn = true
	if ge.__FmR ~= j or not j.why then return end
	gw:Notify({Title = "Rod Merchant", Text = j.why})
	rk:Set(false)
end

-- (v1.25.0) Auto Full: tự mua rod ở shop khi đủ level + đủ coin + đảo đã mở + luck cao hơn rod đang cầm. Dùng lại job Auto Buy Rod (U.rh).
function U.fr(f)
	if os.clock() < (f.frt or 0) then return end
	f.frt = os.clock() + 20
	if L.Flags.rb == true or ge.__FmR and not ge.__FmR.dn then return end
	local d = pd()
	local shop, prog = md("Data", "Config", "RodShopConfig"), md("Data", "Config", "ProgressionConfig").Rods or {}
	local cur = (prog[d.RodEquip] or {}).luck or 0
	-- rod làm bằng quest (đủ level, đảo đã mở, chưa có) mà tốt hơn thì chừa coin cho quest, không mua rod shop kém hơn
	for _, q in qt do
		local pg = prog[q[1]]
		if pg and not (d.Rods or {})[q[1]] and (d.Level or 0) >= (pg.requiredLevel or 0) and ul(q[2]) and (pg.luck or 0) > cur then cur = pg.luck end
	end
	local bn, bl
	for nm, id in ri do
		local cf, pg = shop[id], prog[id] or {}
		if type(cf) == "table" and cf.price and not (d.Rods or {})[id] and ul(cf.islandId) and (d.Coin or 0) >= cf.price and (d.Level or 0) >= (pg.requiredLevel or 0) and (pg.luck or 0) > cur and (not bl or (pg.luck or 0) > bl) then
			bn, bl = nm, pg.luck or 0
		end
	end
	if not bn then return end
	L.Flags.rd = bn
	zx(`[Full] Buy Rod {bn} (Luck {bl}, Price {shop[ri[bn]].price})`)
	rk:Set(true)
end

local lgv = {v = false}
gt:Section({Name = "Farm"})
do
	local bl, tk = gt:Label({Text = "Next Boss: --"}), {}
	ge.__FmL = tk
	task.spawn(function()
		local ok, en, iv = cx(function()
			local d, n = md("Data", "Catalog", "Fish"), {}
			for k, v in md("Data", "Catalog", "Boss").Pools do
				if v[1] and d[v[1].id] then n[k] = d[v[1].id].name end
			end
			return n, md("Data", "Catalog", "Event").Constant.OCCURRENCE_INTERVAL
		end)
		if not ok or type(iv) ~= "number" then
			while ge.__FmL == tk do
				bl:Set(lgv.v and "Boss Tiếp Theo: Không Rõ" or "Next Boss: Unknown")
				task.wait(1)
			end
			return
		end
		while ge.__FmL == tk do
			local t, ek, ex = workspace:GetServerTimeNow(), nil, 0
			local ev = rv.EventController and rv.EventController._active_events
			for k, v in type(ev) == "table" and ev or {} do
				if en[k] then ek, ex = k, math.max(v.expire_at or 0, v.admin_override_expire_at or 0) end
			end
			local lf = math.max(0, math.floor((ek and ex or (t // iv + 1) * iv) - t))
			local ms, nh = `{lf // 60}:{string.format("%02d", lf % 60)}`, os.date("%H:%M", math.floor((t // iv + 1) * iv))
			bl:Set(ek and (lgv.v and `Boss Đang Xuất Hiện: {en[ek]} - Còn {ms}` or `Boss Up: {en[ek]} - {ms} Left`) or (lgv.v and `Boss Tiếp Theo: {nh} - Còn {ms}` or `Next Boss: {nh} - In {ms}`))
			task.wait(1)
		end
	end)
end
gt:Dropdown({Name = "Select Farm Island", Options = iz, Flag = "fi"})
ft = gt:Toggle({Name = "Auto Fish", Flag = "af", Callback = function(v)
	local o = ge.__FmF
	if v then
		wg("af", fs)
	elseif o then
		if o.bz and (o.s.fp or o.s.rl) and not (o.s.cr or o.s.rr) then o.fq = true else o.st = "Stopped" end
	end
end})
ge.__FmTogX = {ab = gt:Toggle({Name = "Auto Boss", Flag = "ab"})}
ge.__FmIBT = gt:Toggle({Name = "Auto Island Boss", Flag = "ib"})
gt:Dropdown({Name = "Island Boss Priority", Options = {"First", "After Quests"}, Default = "First", Flag = "ip"})
ge.__FmTogX.hq = gt:Toggle({Name = "Auto Island Quest (Hard)", Flag = "hq"})
gt:Toggle({Name = "Dry Run (Log Island Choice)", Flag = "dr"})

do
	local qq, qb, kz = {}, {qa = "Auto Rod Quest", ka = "Auto Skill Quest", au = "Auto Newest Island", dq = "Auto Daily Quest", ya = "Auto Soul Quest", tk = "Auto Raid", rw = "Auto Rainbow Boss"}, {}
	for _, q in qt do
		if q[12] or q[13] then table.insert(kz, q[4]) end
	end
	local function qo(k)
		return function(v)
			if not v then return end
			wg(k, function()
				for x, t in qq do
					if x ~= k and L.Flags[x] == true then
						t:Set(false)
						gw:Notify({Title = "Auto Fish", Text = `{qb[x]} Turned Off: One Mode At A Time`})
					end
				end
			end)
		end
	end
	gt:Section({Name = "All In One"})
	ge.__FmAMT = gt:Toggle({Name = "Auto All (One Button)", Flag = "am", Callback = function(v)
		if not v then return end
		wg("am", function()
			if L.Flags.fp == true and ge.__FmFPT then ge.__FmFPT:Set(false) end
			if L.Flags.lz == true and ge.__FmLZT then ge.__FmLZT:Set(false) end
			for x, t in qq do
				if L.Flags[x] == true then t:Set(false) end
			end
			gw:Notify({Title = "Auto Fish", Text = `Auto All On: Raid > Boss > Celestial > Island Boss > Farm (Hard Quest){L.Flags.af == true and "" or ". Turn On Auto Fish"}`})
		end)
	end})

	ge.__FmLZT = gt:Toggle({Name = "Lazy Mode", Flag = "lz", Callback = function(v)
		if not v then return end
		wg("lz", function()
			if L.Flags.am == true and ge.__FmAMT then ge.__FmAMT:Set(false) end
			if L.Flags.fp == true and ge.__FmFPT then ge.__FmFPT:Set(false) end
			for x, t in qq do
				if L.Flags[x] == true then t:Set(false) end
			end
			gw:Notify({Title = "Auto Fish", Text = `Lazy Mode On: Boss > Raid > Island Boss > Rainbow Boss > Farm{L.Flags.af == true and "" or ". Turn On Auto Fish"}`})
		end)
	end})

	ge.__FmFPT = gt:Toggle({Name = "Auto Full (Newbie To Endgame)", Flag = "fp", Callback = function(v)
		if not v then return end
		wg("fp", function()
			if L.Flags.am == true and ge.__FmAMT then ge.__FmAMT:Set(false) end
			if L.Flags.lz == true and ge.__FmLZT then ge.__FmLZT:Set(false) end
			for x, t in qq do
				if L.Flags[x] == true then t:Set(false) end
			end
			if L.Flags.af ~= true then ft:Set(true) end
			if L.Flags.as ~= true and ge.__FmAS then ge.__FmAS:Set(true) end
			gw:Notify({Title = "Auto Fish", Text = "Auto Full On: Islands > Quests > Boss > Raid > Celestial > Farm. Auto Fish And Auto Sell Turned On"})
		end)
	end})

	gt:Toggle({Name = "Full: Auto Buy Rods", Default = true, Flag = "fr"})
	gt:Toggle({Name = "Rest When HP/Energy Low", Default = true, Flag = "fv"})

	-- Quest gộp Rod/Skill/Soul vào một mục, không còn ba mục riêng (v1.33.0)
	gt:Section({Name = "Quest"})
	qq.au = gt:Toggle({Name = "Auto Newest Island", Flag = "au", Callback = qo("au")})
	qq.dq = gt:Toggle({Name = "Auto Daily Quest", Flag = "dq", Callback = qo("dq")})
	qq.rw = gt:Toggle({Name = "Auto Rainbow Boss", Flag = "rw", Callback = qo("rw")})
	ge.__FmRwTg = qq.rw
	gt:Dropdown({Name = "Select Rod Quest", Options = qz, Flag = "qs"})
	qq.qa = gt:Toggle({Name = "Auto Rod Quest", Flag = "qa", Callback = qo("qa")})
	gt:Dropdown({Name = "Select Skill Quest", Options = kz, Flag = "ks"})
	qq.ka = gt:Toggle({Name = "Auto Skill Quest", Flag = "ka", Callback = qo("ka")})
	gt:Dropdown({Name = "Select Soul Quest", Options = qgz, Default = {}, Multi = true, Flag = "ys"})
	qq.ya = gt:Toggle({Name = "Auto Soul Quest", Flag = "ya", Callback = qo("ya")})

	gt:Section({Name = "Raid"})
	gt:Dropdown({Name = "Select Raid", Options = {"Solo", "With Friends", "Anyone"}, Default = "Solo", Flag = "rt"})
	qq.tk = gt:Toggle({Name = "Auto Raid", Flag = "tk", Callback = qo("tk")})
	gt:Toggle({Name = "Collect Raid Tickets Only", Flag = "tc"})
	ge.__FmTog = {qa = qq.qa, ka = qq.ka, ya = qq.ya, rw = qq.rw, tk = qq.tk}
end

gt:Section({Name = "Sell"})
gt:Dropdown({Name = "Sell Rarity", Options = ra, Default = {}, Multi = true, Flag = "sr"})
ge.__FmAS = gt:Toggle({Name = "Auto Sell", Flag = "as"})
gt:Toggle({Name = "Keep Quest Fish", Default = true, Flag = "pq"})

local fql = {}
local tz, qtx = gw:Tab({Name = "Status", Icon = "trophy"}), `Iq{game:GetService("HttpService"):GenerateGUID(false)}`
-- (v1.38.0) Bảng trạng thái treo máy: cập nhật 5 giây/lần, liếc là biết đang làm gì
tz:Section({Name = "Idle Status"})
fql.idle = tz:Label({Text = "Loading..."})
tz:Section({Name = "Island Quest"})
U.iql = tz:Label({Text = qtx})
local rtx = `Rq{game:GetService("HttpService"):GenerateGUID(false)}`
tz:Section({Name = "Rod Quest"})
local rql = tz:Label({Text = rtx})
local ktx = `Kq{game:GetService("HttpService"):GenerateGUID(false)}`
tz:Section({Name = "Skill Quest"})
local sql = tz:Label({Text = ktx})
local ytx = `Yq{game:GetService("HttpService"):GenerateGUID(false)}`
tz:Section({Name = "Soul Quest"})
local yql = tz:Label({Text = ytx})
tz:Section({Name = "Boss Rewards (Today)"})
fql.bt = `Bq{game:GetService("HttpService"):GenerateGUID(false)}`
fql.b = tz:Label({Text = fql.bt})
tz:Section({Name = "Raid (Today)"})
fql.rt = `Rq{game:GetService("HttpService"):GenerateGUID(false)}`
fql.r = tz:Label({Text = fql.rt})
-- (v1.40.0) Hiện pity gacha đọc từ PlayerData (Aura/Skill/Crate đều có bảng Pity)
tz:Section({Name = "Bag Value"})
fql.bag = tz:Label({Text = "Loading..."})
tz:Section({Name = "Gacha Pity"})
fql.pity = tz:Label({Text = "Loading..."})
tz:Section({Name = "Gacha Rates"})
fql.gr = tz:Label({Text = "Loading..."})
tz:Section({Name = "Gacha History"})
fql.gh = tz:Label({Text = "Loading..."})
tz:Section({Name = "Leaderboards"})
fql.lb = tz:Label({Text = "Press Check Leaderboards"})
tz:Button({Name = "Check Leaderboards", Callback = function()
	gw:Notify({Title = "Leaderboards", Text = "Scanning..."})
	local okb, errb = pcall(function()
	-- (v1.36.0) Quét nguồn bảng xếp hạng của game: leaderstats, module/controller tên
	-- Leaderboard/Ranking, và nhãn GUI chứa Rank/Top. Script chưa từng đọc dữ liệu này
	-- nên bản đầu ghi log [Rank] để xác định đúng nguồn, rồi mới hiện hạng chính xác.
	local lines = {}
	local function add(s)
		table.insert(lines, s)
		zx(`[Rank] {s}`)
	end
	local ls = lp:FindFirstChild("leaderstats")
	if ls then
		for _, v in ls:GetChildren() do
			add(`leaderstats {v.Name} = {tostring(v.Value)}`)
		end
	else
		add("leaderstats: None")
	end
	local rs = game:GetService("ReplicatedStorage")
	local found = 0
	for _, x in rs:GetDescendants() do
		local n = x.Name:lower()
		if n:find("leaderboard", 1, true) or n:find("ranking", 1, true) then
			found += 1
			if found <= 20 then add(`Module {x:GetFullName()}`) end
		end
	end
	add(`Leaderboard Modules Found: {found}`)
	local gui = 0
	local pg = lp:FindFirstChildOfClass("PlayerGui")
	if pg then
		for _, x in pg:GetDescendants() do
			if x:IsA("TextLabel") or x:IsA("TextButton") then
				local t = x.Text or ""
				local low = t:lower()
				if low:find("leaderboard", 1, true) or low:find("ranking", 1, true) or t:match("#%d+") or low:match("top %d+") then
					gui += 1
					if gui <= 3 then add(`GUI {x.Name}: {t:sub(1, 120)}`) end
				end
			end
		end
	end
	add(`Rank GUI Labels Found: {gui}`)
	local okp, d = pcall(pd)
	if okp and type(d) == "table" then
		local stats = {}
		for k, v in d do
			if type(v) == "number" then
				local low = tostring(k):lower()
				if low:find("level", 1, true) or low:find("coin", 1, true) or low:find("gem", 1, true) or low:find("catch", 1, true) or low:find("kill", 1, true) then
					table.insert(stats, `{k}={v}`)
				end
			end
		end
		table.sort(stats)
		add(`Own Stats: {#stats > 0 and table.concat(stats, " | ") or "None Found"}`)
	end
	-- (v1.41.0) Đọc sâu LeaderboardConfig/Packets/Leaderstat ngay trong nút này
	local dn = 0
	local function dump(name, v, depth, seen)
		dn += 1
		if dn > 300 then if dn == 301 then add("(dump truncated at 300 lines)") end return end
		if type(v) ~= "table" then add(`{name} = {tostring(v):sub(1, 100)}`) return end
		if seen[v] then return end
		seen[v] = true
		local n = 0
		for k, x in v do
			n += 1
			if n > 40 then add(`{name}: ...`) break end
			if depth < 3 then dump(`{name}.{tostring(k)}`, x, depth + 1, seen) else add(`{name}.{tostring(k)}: {type(x)}`) end
		end
		seen[v] = nil
	end
	-- (v1.43.0) Đọc LeaderboardController qua rv (trạng thái đang chạy của game)
	pcall(function()
		local lc = rv.LeaderboardController
		if lc then dump("LeaderboardController", lc, 0, {}) else add("LeaderboardController: not in rv") end
	end)
	local targets = {
		{"LeaderboardControllerModule", rs:FindFirstChild("Controllers") and rs.Controllers:FindFirstChild("LeaderboardController")},
		{"LeaderboardConfig", rs:FindFirstChild("Data") and rs.Data:FindFirstChild("Config") and rs.Data.Config:FindFirstChild("LeaderboardConfig")},
		{"LeaderboardPackets", rs:FindFirstChild("Data") and rs.Data:FindFirstChild("Packets") and rs.Data.Packets:FindFirstChild("LeaderboardPackets")},
		{"Leaderstat", rs:FindFirstChild("Shared") and rs.Shared:FindFirstChild("Modules") and rs.Shared.Modules:FindFirstChild("Leaderstat")},
	}
	for _, t in targets do
		if t[2] then
			local ok, v = pcall(require, t[2])
			if ok then dump(t[1], v, 0, {}) else add(`{t[1]}: require failed {tostring(v):sub(1, 100)}`) end
		else add(`{t[1]}: not found`) end
	end
	-- Tìm dòng chứa tên của mình trong GUI (bảng hạng thường hiện tên + hạng)
	if pg then
		for _, x in pg:GetDescendants() do
			if (x:IsA("TextLabel") or x:IsA("TextButton")) and x.Text and x.Text:find(lp.Name, 1, true) then
				add(`GUI Own Name: {x:GetFullName()} Text="{x.Text:sub(1, 120)}"`)
			end
		end
	end
	fql.lb:Set(table.concat(lines, "\n"))
	gw:Notify({Title = "Leaderboards", Text = `Scan Done: {found} Modules, {gui} GUI Labels (Details In Log)`})
	end)
	if not okb then zx(`[Rank] Error: {tostring(errb)}`, true) gw:Notify({Title = "Leaderboards", Text = `Error: {tostring(errb):sub(1, 120)}`}) end
end})
tz:Button({Name = "Probe Variables", Callback = function()
	-- (v1.37.0) Dò biến sâu để tìm đúng nguồn bảng xếp hạng: cấu trúc PlayerData
	-- (khóa + kiểu, 2 cấp), module/config/packet tên chứa Rank/Leader/Top/Score,
	-- controller khả nghi và cây GUI xếp hạng. Chỉ ghi khóa/kiểu/tên, không ghi
	-- webhook hay giá trị config. Kết quả lưu file Probe để gửi lại phân tích.
	local out = {`FishingMaster Probe {(getgenv and getgenv() or _G).__FmVersion} | {os.date("%Y-%m-%d %H:%M:%S")} | Player {lp.Name}`}
	local function add(s) table.insert(out, s) end
	local keys = {"rank", "leader", "top", "score", "board", "season", "trophy", "point"}
	local function hit(name)
		local low = tostring(name):lower()
		for _, k in keys do
			if low:find(k, 1, true) then return true end
		end
		return false
	end
	add("\n== PlayerData Structure (key: type) ==")
	local okp, d = pcall(pd)
	if okp and type(d) == "table" then
		local top = {}
		for k, v in d do table.insert(top, {tostring(k), v}) end
		table.sort(top, function(a, b) return a[1] < b[1] end)
		for _, e in top do
			local k, v = e[1], e[2]
			if type(v) == "table" then
				local n, sub = 0, {}
				for k2, v2 in v do
					n += 1
					if n <= 40 then table.insert(sub, `{tostring(k2)}:{type(v2)}`) end
				end
				table.sort(sub)
				add(`{k}: table[{n}] \{ {table.concat(sub, ", ")} \}`)
			else
				add(`{k}: {type(v)} = {tostring(v):sub(1, 60)}`)
			end
		end
	else
		add("PlayerData: Not Loaded")
	end
	add("\n== Suspect Keys In PlayerData (rank/leader/top/score/board/season/trophy/point) ==")
	local function walk(t, path, depth)
		if depth > 3 or type(t) ~= "table" then return end
		for k, v in t do
			local p = path == "" and tostring(k) or `{path}.{tostring(k)}`
			if hit(k) then add(`{p}: {type(v)}{type(v) ~= "table" and " = " .. tostring(v):sub(1, 80) or ""}`) end
			if type(v) == "table" then walk(v, p, depth + 1) end
		end
	end
	if okp and type(d) == "table" then walk(d, "", 1) end
	add("\n== ReplicatedStorage Suspect Modules/Config/Packets ==")
	local rs = game:GetService("ReplicatedStorage")
	local nmod = 0
	for _, x in rs:GetDescendants() do
		if hit(x.Name) and (x:IsA("ModuleScript") or x:IsA("Folder")) then
			nmod += 1
			if nmod <= 100 then add(`{x.ClassName} {x:GetFullName()}`) end
		end
	end
	add(`Total Suspect Modules/Folders: {nmod}`)
	add("\n== Data/Config Children ==")
	local cfg = rs:FindFirstChild("Data") and rs.Data:FindFirstChild("Config")
	if cfg then
		local names = {}
		for _, x in cfg:GetChildren() do table.insert(names, x.Name) end
		table.sort(names)
		add(table.concat(names, ", "))
	else
		add("Data/Config: Not Found")
	end
	add("\n== Controllers Suspect (rv) ==")
	local ctl = {"LeaderboardController", "RankingController", "RankController", "TopController", "ScoreController", "SeasonController", "TrophyController"}
	for _, n in ctl do
		local ok, v = pcall(function() return rv[n] end)
		add(`rv.{n}: {ok and v ~= nil and type(v) or "missing"}`)
	end
	add("\n== PlayerGui Suspect Objects ==")
	local pg = lp:FindFirstChildOfClass("PlayerGui")
	local ngui = 0
	if pg then
		for _, x in pg:GetDescendants() do
			if hit(x.Name) then
				ngui += 1
				if ngui <= 80 then
					local extra = (x:IsA("TextLabel") or x:IsA("TextButton")) and ` Text="{(x.Text or ""):sub(1, 80)}"` or ""
					add(`{x.ClassName} {x:GetFullName()}{extra}`)
				end
			end
		end
	end
	add(`Total Suspect GUI Objects: {ngui}`)
	-- (v1.39.0) Dò sâu đúng module đã thấy: LeaderboardConfig/Packets/Leaderstat + Pity
	add("\n== Deep Dump: Leaderboard + Pity ==")
	local function dump(name, v, depth, seen)
		if type(v) ~= "table" then
			add(`{name} = {tostring(v):sub(1, 100)} ({type(v)})`)
			return
		end
		if seen[v] then add(`{name} = <cycle>`) return end
		seen[v] = true
		local n = 0
		for k, x in v do
			n += 1
			if n > 60 then add(`{name}: ... (truncated)`) break end
			if depth < 3 then dump(`{name}.{tostring(k)}`, x, depth + 1, seen)
			else add(`{name}.{tostring(k)}: {type(x)}`) end
		end
		if n == 0 then add(`{name} = \{\} (empty table)`) end
		seen[v] = nil
	end
	local rs = game:GetService("ReplicatedStorage")
	local targets = {
		{"LeaderboardConfig", rs:FindFirstChild("Data") and rs.Data:FindFirstChild("Config") and rs.Data.Config:FindFirstChild("LeaderboardConfig")},
		{"LeaderboardPackets", rs:FindFirstChild("Data") and rs.Data:FindFirstChild("Packets") and rs.Data.Packets:FindFirstChild("LeaderboardPackets")},
		{"Leaderstat", rs:FindFirstChild("Shared") and rs.Shared:FindFirstChild("Modules") and rs.Shared.Modules:FindFirstChild("Leaderstat")},
	}
	for _, t in targets do
		if t[2] then
			local ok, v = pcall(require, t[2])
			if ok then dump(t[1], v, 0, {}) else add(`{t[1]}: require failed {tostring(v):sub(1, 120)}`) end
		else
			add(`{t[1]}: not found`)
		end
	end
	local d2 = pd() or {}
	for _, k in {"AuraGacha", "SkillGacha", "CrateGacha", "DailyReward", "DailyQuest"} do
		if d2[k] ~= nil then dump(`PlayerData.{k}`, d2[k], 0, {}) end
	end
	add("\n== leaderstats ==")
	local ls = lp:FindFirstChild("leaderstats")
	if ls then
		for _, v in ls:GetChildren() do add(`{v.Name} ({v.ClassName}) = {tostring(v.Value)}`) end
	else
		add("None")
	end
	local path = `Ukoric/Configs/FishingMaster/{lp.Name}_Probe.txt`
	local text = table.concat(out, "\n")
	local okw = pcall(writefile, path, text)
	local copied = pcall(function()
		if setclipboard then setclipboard(text) else error("no clipboard") end
	end)
	-- Gửi kết quả dò về webhook theo từng khúc (embed Discord giới hạn ~4096 ký tự),
	-- tối đa 10 tin để không tràn hàng đợi webhook. Nội dung không chứa webhook/config.
	local sent = 0
	local hook = (getgenv and getgenv() or _G).__FmHook
	if hook and hook.send and type(L.Flags.hu) == "string" and L.Flags.hu ~= "" then
		local chunks, cur = {}, ""
		for _, line in out do
			if #cur + #line + 1 > 3400 and cur ~= "" then
				table.insert(chunks, cur)
				cur = ""
			end
			cur = cur == "" and line or cur .. "\n" .. line
		end
		if cur ~= "" then table.insert(chunks, cur) end
		for i, chunk in chunks do
			if i > 10 then break end
			hook.send("Summary", `Probe Variables {i}/{math.min(#chunks, 10)}`, "```\n" .. chunk .. "\n```", 3447003, false)
			sent += 1
		end
	end
	zx(`[Probe] Done | {#out} Lines | Modules {nmod} | GUI {ngui} | Saved {path} | Webhook {sent} Message(s)`)
	gw:Notify({Title = "Probe Variables", Text = okw and `Probe Saved{copied and " + Copied" or ""}{sent > 0 and ` + Sent To Webhook ({sent})` or " (Webhook Not Set)"}` or "Probe Failed To Save"})
end})

local tm = gw:Tab({Name = "Misc", Icon = "four-squares-grid"})
tm:Section({Name = "Delete"})
tm:Dropdown({Name = "Delete Unit Rarity", Options = {"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythical"}, Default = {}, Multi = true, Flag = "ur"})
xk = tm:Toggle({Name = "Auto Delete Unit", Flag = "ua", Callback = function(v)
	if v then wg("ua", U.xy) elseif ge.__FmU then ge.__FmU.st = "Stopped" end
end})
tm:Dropdown({Name = "Delete Aura Rarity", Options = {"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythical", "Divine"}, Default = {}, Multi = true, Flag = "xr"})
xz = tm:Toggle({Name = "Auto Delete Aura", Flag = "xa", Callback = function(v)
	if v then wg("xa", U.xw) elseif ge.__FmO then ge.__FmO.st = "Stopped" end
end})

local tq = gw:Tab({Name = "Shop", Icon = "shopping-basket"})
tq:Section({Name = "Gacha"})
tq:Dropdown({Name = "Select Gacha", Options = ga, Default = "Skill Master", Flag = "gk"})
tq:Dropdown({Name = "Select Roll", Options = {"x1", "x10"}, Default = "x1", Flag = "gr"})
gs = tq:Toggle({Name = "Auto Roll", Flag = "gs", Callback = function(v)
	if v then wg("gs", U.gg) else
		ge.__FmGT = (ge.__FmGT or 0) + 1
		if ge.__FmG then ge.__FmG.st = "Stopped" end
	end
end})
tq:Toggle({Name = "Stop At Pity", Flag = "gp"})
tq:Dropdown({Name = "Stop At Rarity", Options = {"Off", "Rare", "Epic", "Legendary", "Mythical", "Divine"}, Default = "Off", Flag = "gt"})
tq:TextBox({Name = "Stop At Item (name or id)", Placeholder = "e.g. dragon", Flag = "gi"})
tq:TextBox({Name = "Keep Currency (stop below)", Placeholder = "0 = off", Flag = "gv"})
tq:TextBox({Name = "Max Rolls Per Session", Placeholder = "0 = unlimited", Flag = "gn"})
tq:Section({Name = "Market"})
tq:Dropdown({Name = "Select Skills", Options = mz, Default = {}, Multi = true, Flag = "mm"})
mk = tq:Toggle({Name = "Auto Buy Skill Market", Flag = "ma", Callback = function(v)
	if v then wg("ma", U.mg) elseif ge.__FmM then ge.__FmM.st = "Stopped" end
end})
tq:Dropdown({Name = "Select Rod", Options = rz, Flag = "rd"})
rk = tq:Toggle({Name = "Auto Buy Rod", Flag = "rb", Callback = function(v)
	if v then
		wg("rb", function()
			if it then it:Set(false) end
			if nk then nk:Set(false) end
			U.rh()
		end)
	elseif ge.__FmR then ge.__FmR.st = "Stopped" end
end})

local tl = gw:Tab({Name = "Teleport", Icon = "person-teleport"})
tl:Section({Name = "Island"})
tl:Dropdown({Name = "Select Island", Options = iz, Flag = "si"})
it = tl:Toggle({Name = "Auto Island", Flag = "ai", Callback = function(v)
	if v then
		wg("ai", function()
			if rk then rk:Set(false) end
			if nk then nk:Set(false) end
			U.is()
		end)
	elseif ge.__FmI then ge.__FmI.st = "Stopped" end
end})
tl:Section({Name = "NPC"})
tl:Dropdown({Name = "Select NPC", Options = nl, Flag = "sv"})
nk = tl:Toggle({Name = "Teleport To NPC", Flag = "tv", Callback = function(v)
	if v then
		wg("tv", function()
			if it then it:Set(false) end
			if rk then rk:Set(false) end
			U.ny()
		end)
	elseif ge.__FmT then ge.__FmT.st = "Stopped" end
end})
tl:Section({Name = "Server"})
do
	local hb = false
	local function vh(lw)
		if hb then
			gw:Notify({Title = "Server", Text = "Hop Failed: Already Hopping"})
			return
		end
		hb = true
		local ok, r = pcall(function() return hs:JSONDecode((game :: any):HttpGet(`https://games.roblox.com/v1/games/{game.PlaceId}/servers/Public?sortOrder={lw and "Asc" or "Desc"}&limit=100`)) end)
		local o, e = {}, nil
		for _, s in ok and type(r) == "table" and type(r.data) == "table" and r.data or {} do
			if type(s) == "table" and type(s.id) == "string" and s.id ~= game.JobId and tonumber(s.playing) and tonumber(s.maxPlayers) and s.playing < s.maxPlayers - 1 then table.insert(o, s) end
		end
		if not (ok and type(r) == "table" and type(r.data) == "table") then e = "Hop Failed: Server List"
		elseif #o == 0 then e = "Hop Failed: No Server"
		else
			if lw then table.sort(o, function(a, b) return a.playing < b.playing end) end
			local s = lw and o[1] or o[math.random(1, #o)]
			local tp = game:GetService("TeleportService")
			zy.hp = os.clock()
			zx(`[Server] Hop{lw and " Low" or ""} From {game.JobId:sub(1, 8)} To {s.id:sub(1, 8)} | {s.playing}/{s.maxPlayers} Players`, true)
			local tk, te = pcall(tp.TeleportToPlaceInstance, tp, game.PlaceId, s.id, lp)
			if tk then task.wait(15) end
			e = tk and "Hop Failed: Teleport Timeout" or `Hop Failed: {te}`
		end
		hb = false
		gw:Notify({Title = "Server", Text = e})
	end
	tl:Button({Name = "Hop Server", Callback = function() task.spawn(vh, false) end})
	tl:Button({Name = "Hop Low Server", Callback = function() task.spawn(vh, true) end})
end

local ez, eo = {cs = {}, o = {}, w = {}}, nil
do
	local ov = ge.__FmV
	if ov then
		ov.w = {}
		if ov.rw then pcall(ov.rw) end
		for _, c in ov.cs do c:Disconnect() end
	end
	ge.__FmV = ez
	for _, n in {"RodSkinId", "AuraCatalogId"} do
		if ov then ez.o[n] = ov.o[n] else ez.o[n] = lp:GetAttribute(n) end
		table.insert(ez.cs, lp:GetAttributeChangedSignal(n):Connect(function()
			local v = lp:GetAttribute(n)
			if v == ez.w[n] then return end
			ez.o[n] = v
			if ez.w[n] then lp:SetAttribute(n, ez.w[n]) end
		end))
	end
	local et, an = 0, "AuraCatalogId"
	table.insert(ez.cs, game:GetService("RunService").Heartbeat:Connect(function()
		if not ez.w[an] or os.clock() < et then return end
		et = os.clock() + 0.25
		local c = lp.Character
		local fx = c and c:FindFirstChild("ClientAuraEffect")
		for _, d in fx and fx:GetDescendants() or {} do
			if d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") or d:IsA("Light") or d:IsA("Highlight") then
				if not d.Enabled then d.Enabled = true end
			elseif d:IsA("BasePart") and d.LocalTransparencyModifier ~= 0 then
				d.LocalTransparencyModifier = 0
			end
		end
	end))
	local sn, ac, ah, zo = "RodSkinId", {}, nil, {}
	local function rw(t)
		local sk, df, nm = ez.w[sn], eo and eo[3], ah
		local r = sk and df and nm and df[1](t.Name, df[2][sk])
		if not r or r.id == t.Animation.AnimationId then return end
		local n = ac[r.id]
		if not n then
			local an2 = Instance.new("Animation")
			an2.AnimationId = r.id
			local ok, x = pcall(nm.LoadAnimation, nm, an2)
			if not ok or not x then return end
			n, ac[r.id] = x, x
		end
		n.Priority, n.Looped = r.priority, r.looped
		t:AdjustWeight(0.001, 0)
		zo[t] = n
		n:Play(r.fadeTime, 1, r.playbackSpeed)
		local c1
		c1 = t.Stopped:Connect(function()
			c1:Disconnect()
			if zo[t] ~= n then return end
			zo[t] = nil
			for _, n2 in zo do
				if n2 == n then return end
			end
			n:Stop(r.fadeTime)
		end)
	end
	local function hk2(c)
		local h = c and c:WaitForChild("Humanoid", 10)
		local nm = h and h:WaitForChild("Animator", 10)
		if not nm or ge.__FmV ~= ez then return end
		ah, ac, zo = nm, {}, {}
		table.insert(ez.cs, nm.AnimationPlayed:Connect(rw))
	end
	table.insert(ez.cs, lp.CharacterAdded:Connect(hk2))
	task.spawn(hk2, lp.Character)
	ez.rw = function()
		for t, n in zo do
			pcall(function() n:Stop(0.15); t:AdjustWeight(1, 0.15) end)
		end
		zo = {}
		for _, t in ah and ah:GetPlayingAnimationTracks() or {} do
			if t.WeightTarget > 0 then rw(t) end
		end
	end
	local ok, a, b, rz2 = cx(function()
		local ct, rk, sa2 = md("Data", "Catalog"), {}, {}
		for _, v in ct.RodSkin.GetAll() do
			if type(v) == "table" and type(v.id) == "string" then sa2[v.id] = v.animations end
		end
		for i, r in ra do rk[r] = i end
		local function bl(t)
			local l, m, n = {}, {}, {"Default"}
			for _, v in t.GetAll() do
				if type(v) == "table" and type(v.name) == "string" and type(v.id) == "string" then table.insert(l, v); m[v.name] = v.id end
			end
			table.sort(l, function(x, y)
				local p, q = rk[x.rarity] or 0, rk[y.rarity] or 0
				if p ~= q then return p > q end
				return x.name < y.name
			end)
			for _, v in l do table.insert(n, v.name) end
			return {n, m}
		end
		return bl(ct.RodSkin), bl(ct.Aura), {md("Data", "Config", "RodAnimationConfig").Resolve, sa2}
	end)
	if ok then eo = {a, b, rz2} else gw:Notify({Title = "Visual", Text = "Effect List Failed: Catalog Error"}) end
end

function U.ep(n, id)
	ez.w[n] = id
	lp:SetAttribute(n, id or ez.o[n])
	if ez.rw then ez.rw() end
end

-- Rod Skin/Aura chuyển vào tab Setting mục GUI, bỏ tab Visual riêng (v1.33.0)

local function zp()
	if ge.__FmP then return nil, "Already On" end
	ge.__FmP = true
	local sc, lt, tr, oc = rv.SettingsController, game:GetService("Lighting"), workspace.Terrain, workspace:FindFirstChild("Ocean")
	local ul = true
	for k, v in {ultra_low_graphic = true, show_others_vfx = false, show_my_vfx = false, show_cutscenes = false, show_damage_indicator = false, camera_shaking = false, auto_fishing_hide_vfx = true} do
		if not (sc and sc._SetLocal and pcall(sc._SetLocal, sc, k, v)) then ul = false end
	end
	local function ko(d)
		d.Enabled = false
		d:GetPropertyChangedSignal("Enabled"):Connect(function() if d.Enabled then d.Enabled = false end end)
	end
	local function lf()
		if lt.GlobalShadows then lt.GlobalShadows = false end
		if lt.FogEnd < 1e9 then lt.FogEnd = 1e9 end
	end
	local function kx(d)
		if d:IsA("PostEffect") then
			ko(d)
		elseif d:IsA("Atmosphere") then
			local function z() if d.Density ~= 0 or d.Haze ~= 0 or d.Glare ~= 0 then d.Density, d.Haze, d.Glare = 0, 0, 0 end end
			z()
			d.Changed:Connect(z)
		end
	end
	local function px(d)
		if d == tr or oc and d:IsDescendantOf(oc) then return end
		if d:IsA("ParticleEmitter") then
			d.Lifetime = NumberRange.new(0)
			ko(d)
		elseif d:IsA("Beam") or d:IsA("Trail") or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles") or d:IsA("Light") or d:IsA("Highlight") then
			ko(d)
		elseif d:IsA("Decal") then
			d.Transparency = 1
		elseif d:IsA("SurfaceAppearance") then
			task.defer(pcall, d.Destroy, d)
		elseif d:IsA("BasePart") and d.Material ~= Enum.Material.Water then
			d.Material, d.Reflectance, d.CastShadow = Enum.Material.SmoothPlastic, 0, false
		end
	end
	lf()
	lt:GetPropertyChangedSignal("GlobalShadows"):Connect(lf)
	lt:GetPropertyChangedSignal("FogEnd"):Connect(lf)
	for _, d in lt:GetChildren() do pcall(kx, d) end
	lt.ChildAdded:Connect(function(d) pcall(kx, d) end)
	pcall(function() tr.WaterWaveSize, tr.WaterWaveSpeed, tr.WaterReflectance = 0, 0, 0 end)
	workspace.DescendantAdded:Connect(function(d) pcall(px, d) end)
	task.spawn(function()
		for i, d in workspace:GetDescendants() do
			pcall(px, d)
			if i % 2000 == 0 then task.wait() end
		end
	end)
	local rn, ui = game:GetService("RunService"), game:GetService("UserInputService")
	ui.WindowFocusReleased:Connect(function() pcall(rn.Set3dRenderingEnabled, rn, false) end)
	ui.WindowFocused:Connect(function() pcall(rn.Set3dRenderingEnabled, rn, true) end)
	local function sm(d)
		if not d:IsA("Sound") then return end
		d.Volume = 0
		d:GetPropertyChangedSignal("Volume"):Connect(function() if d.Volume ~= 0 then d.Volume = 0 end end)
	end
	game.DescendantAdded:Connect(function(d) pcall(sm, d) end)
	task.spawn(function()
		for i, d in game:GetDescendants() do
			pcall(sm, d)
			if i % 2000 == 0 then task.wait() end
		end
	end)
	local function ax(d)
		if d:IsA("Accoutrement") or d:IsA("Clothing") or d:IsA("ShirtGraphic") or d:IsA("CharacterMesh") then task.defer(pcall, d.Destroy, d) end
	end
	local function cr(c)
		for _, d in c:GetDescendants() do pcall(ax, d) end
		c.DescendantAdded:Connect(function(d) pcall(ax, d) end)
	end
	local function pa(p)
		if p == lp then return end
		if p.Character then cr(p.Character) end
		p.CharacterAdded:Connect(cr)
	end
	for _, p in ps:GetPlayers() do pa(p) end
	ps.PlayerAdded:Connect(pa)
	if not ul then return nil, "Game Settings Failed: Settings Error" end
	return true
end

U.lgd = {["Probe Variables"] = "Dò Biến", ["Check Leaderboards"] = "Kiểm Tra Bảng Xếp Hạng", ["Lazy Mode"] = "Chế Độ Lazy", ["Self Check"] = "Tự Kiểm Tra", ["Collect Raid Tickets Only"] = "Chỉ Thu Thập Vé Raid", ["Delete Unit Rarity"] = "Độ Hiếm Unit Cần Xóa", ["Delete Aura Rarity"] = "Độ Hiếm Aura Cần Xóa", ["Rest When HP/Energy Low"] = "Nghỉ Khi Máu/Năng Lượng Thấp", ["Full: Auto Buy Rods"] = "Full: Tự Mua Rod", ["Auto Full (Newbie To Endgame)"] = "Tự Động Full (Người Mới Tới Endgame)", ["Hidden: Lift To Sky While Reeling"] = "Hidden: Nâng Lên Trời Khi Kéo Cá", ["Boss Skill Set"] = "Bộ Skill Đánh Boss", ["Save Current Skills As Boss Set"] = "Lưu Skill Hiện Tại Làm Bộ Đánh Boss", ["Clear Boss Skill Set"] = "Xóa Bộ Skill Đánh Boss", ["Farm Skill Rotation"] = "Xoay Chiêu Khi Farm Cá", ["Rotation Interval (Min)"] = "Chu Kỳ Xoay Chiêu (Phút)", ["Auto All (One Button)"] = "Tự Động Tất Cả (1 Nút)", ["All In One"] = "Tất Cả Trong Một", ["Select Farm Island"] = "Chọn Đảo Câu", ["Auto Fish"] = "Tự Động Câu Cá", ["Auto Boss"] = "Tự Động Săn Boss", ["Auto Island Boss"] = "Tự Động Săn Boss Đảo", ["Auto Island Quest (Hard)"] = "Tự Động Nhiệm Vụ Đảo (Khó)", ["Auto Rainbow Boss"] = "Tự Động Boss Cầu Vồng", ["Auto Raid"] = "Tự Động Raid", ["Select Raid"] = "Chọn Raid", ["Select Rod Quest"] = "Chọn Nhiệm Vụ Cần", ["Auto Rod Quest"] = "Tự Động Nhiệm Vụ Cần", ["Select Skill Quest"] = "Chọn Nhiệm Vụ Kỹ Năng", ["Auto Skill Quest"] = "Tự Động Nhiệm Vụ Kỹ Năng", ["Auto Newest Island"] = "Tự Động Câu Đảo Mới Nhất", ["Auto Daily Quest"] = "Tự Động Nhiệm Vụ Hằng Ngày", ["Select Soul Quest"] = "Chọn Nhiệm Vụ Tộc", ["Auto Soul Quest"] = "Tự Động Nhiệm Vụ Tộc", ["Sell Rarity"] = "Độ Hiếm Cần Bán", ["Auto Sell"] = "Tự Động Bán", ["Keep Quest Fish"] = "Giữ Cá Cho Nhiệm Vụ", ["Delete Rarity"] = "Độ Hiếm Cần Xóa", ["Auto Delete Unit"] = "Tự Động Xóa Unit", ["Auto Delete Aura"] = "Tự Động Xóa Aura", ["Select Gacha"] = "Chọn Gacha", ["Select Roll"] = "Chọn Số Lượt Quay", ["Auto Roll"] = "Tự Động Quay", ["Select Skills"] = "Chọn Kỹ Năng", ["Auto Buy Skill Market"] = "Tự Động Mua Skill Market", ["Select Rod"] = "Chọn Cần Câu", ["Auto Buy Rod"] = "Tự Động Mua Cần", ["Select Island"] = "Chọn Đảo", ["Auto Island"] = "Tự Động Tới Đảo", ["Select NPC"] = "Chọn NPC", ["Teleport To NPC"] = "Dịch Chuyển Tới NPC", ["Hop Server"] = "Đổi Server", ["Hop Low Server"] = "Đổi Server Ít Người", ["Rod Skin"] = "Skin Cần Câu", ["Aura"] = "Aura", ["Select Language"] = "Chọn Ngôn Ngữ", ["Select Boat"] = "Chọn Thuyền", ["Safe"] = "An Toàn", ["Hidden Fishing"] = "Câu Cá Ẩn", ["FPS Booster"] = "Tăng FPS", ["Auto Gear"] = "Tự Động Trang Bị", ["Instant Teleport"] = "Dịch Chuyển Tức Thì"}
local function lgp()
	for _, T in gw.Tabs do
		if T.Name == "Status" then continue end
		for _, e in T.Rows do
			if not e.Label then continue end
			e.en = e.en or e.Name
			e.Name = lgv.v and U.lgd[e.en] or e.en
			e.Label.Text = e.Name
		end
	end
end
local ts = gw:Tab({Name = "Setting", Icon = "gear"})
ts:Section({Name = "GUI"})
ts:Dropdown({Name = "Select Language", Options = {"Vietnamese", "English"}, Default = "English", Flag = "lg", Callback = function(v)
	lgv.v = v == "Vietnamese"
	lgp()
end})
if eo then
	ts:Dropdown({Name = "Rod Skin", Options = eo[1][1], Default = "Default", Flag = "es", Callback = function(v) U.ep("RodSkinId", eo[1][2][v]) end})
	ts:Dropdown({Name = "Aura", Options = eo[2][1], Default = "Default", Flag = "ea", Callback = function(v) U.ep("AuraCatalogId", eo[2][2][v]) end})
end
ts:Section({Name = "Config"})
ts:Button({Name = "Self Check", Callback = function()
	gw:Notify({Title = "Self Check", Text = "Running..."})
	local okb, errb = pcall(function()
	-- Kiểm tra sức khỏe script, không đổi trạng thái game (chỉ ghi/xóa một file tạm).
	local pass, warn, fail = 0, 0, 0
	local function report(level, text)
		if level == "OK" then pass += 1 elseif level == "WARN" then warn += 1 else fail += 1 end
		zx(`[SelfCheck] {level}: {text}`)
	end
	report("OK", `Version {(getgenv and getgenv() or _G).__FmVersion}`)
	local ctl = {"FishingController", "IslandRegionController", "PlayerDataV2Controller", "QuestController", "RaidController", "SellController"}
	local miss = {}
	for _, n in ctl do
		local ok, v = pcall(function() return rv[n] end)
		if not ok or v == nil then table.insert(miss, n) end
	end
	if #miss == 0 then report("OK", `Controllers { #ctl }/{ #ctl }`) else report("FAIL", `Controllers Missing: {table.concat(miss, ", ")} (Game May Have Updated)`) end
	local cfgPath = `Ukoric/Configs/FishingMaster/{lp.Name}.json`
	local okc, raw = pcall(readfile, cfgPath)
	local okd, cd = false, nil
	if okc and type(raw) == "string" then okd, cd = pcall(function() return hs:JSONDecode(raw) end) end
	if okd and type(cd) == "table" then
		local n = 0
		for _ in cd do n += 1 end
		report("OK", `Config Valid | {n} Keys`)
	else
		report("WARN", "Config Missing Or Invalid (Defaults Will Be Used)")
	end
	local tmp = "Ukoric/Configs/FishingMaster/SelfCheck.tmp"
	local okw = pcall(writefile, tmp, "ok")
	local okr, back = pcall(readfile, tmp)
	pcall(delfile, tmp)
	if okw and okr and back == "ok" then report("OK", "File Write/Read") else report("FAIL", "File Write/Read Failed (Executor File Access)") end
	local hu = L.Flags.hu
	if type(hu) == "string" and hu:match("^https://discord%.com/api/webhooks/%d+/.+") then
		report("OK", "Webhook URL Format")
	elseif type(hu) == "string" and hu ~= "" then
		report("WARN", "Webhook URL Format Looks Wrong")
	else
		report("WARN", "Webhook Not Set")
	end
	local okf, fid = pcall(function() return ix[L.Flags.fi] end)
	if okf and fid then
		local oku, unlocked = pcall(ul, fid)
		if oku and unlocked then report("OK", `Farm Island {L.Flags.fi} Unlocked`) else report("WARN", `Farm Island {L.Flags.fi} Locked Or Unknown`) end
	else
		report("WARN", "Farm Island Not Selected")
	end
	local okp, d = pcall(pd)
	if okp and type(d) == "table" then
		local rod = d.Rods and d.Rods[d.RodEquip]
		local skills = 0
		for i = 1, 4 do
			local b = rod and rod.BookSlots and rod.BookSlots[`Slot{i}`]
			if type(b) == "string" and b ~= "None" and b ~= "" then skills += 1 end
		end
		if skills > 0 then report("OK", `Skills Equipped {skills}/4`) else report("FAIL", "No Skill Equipped (Auto Fish Will Stop)") end
		local fishes = 0
		for _ in (d.Inventory or {}).Fishes or {} do fishes += 1 end
		report("OK", `Fish In Bag {fishes}`)
	else
		report("FAIL", "Player Data Not Loaded")
	end
	local ch = lp.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	if hum and hum.Health > 0 then report("OK", `Character Alive | HP {math.floor(hum.Health)}`) else report("WARN", "Character Dead Or Not Spawned") end
	zx(`[SelfCheck] Done | OK {pass} | Warn {warn} | Fail {fail}`)
	gw:Notify({Title = "Self Check", Text = `OK {pass} | Warn {warn} | Fail {fail} (Details In Log)`})
	end)
	if not okb then zx(`[SelfCheck] Error: {tostring(errb)}`, true) gw:Notify({Title = "Self Check", Text = `Error: {tostring(errb):sub(1, 120)}`}) end
end})
ts:Button({Name = "Export Profile (No Webhook)", Callback = function()
	-- Xuất profile từ L.Flags hiện tại, loại webhook URL (hu) và Ping User ID (hp).
	local prof = {}
	for k, v in L.Flags do
		if k ~= "hu" and k ~= "hp" then prof[k] = v end
	end
	local ok, text = pcall(function() return hs:JSONEncode(prof) end)
	if not ok then
		gw:Notify({Title = "Profile", Text = "Export Failed"})
		return
	end
	local path = `Ukoric/Configs/FishingMaster/{lp.Name}_Profile.json`
	local okw = pcall(writefile, path, text)
	local copied = pcall(function()
		if setclipboard then setclipboard(text) else error("no clipboard") end
	end)
	zx(`[Config] Profile Exported (No Webhook/Ping ID): {path}`)
	gw:Notify({Title = "Profile", Text = okw and (copied and "Exported + Copied (No Webhook)" or "Exported (No Webhook)") or "Export Failed"})
end})
ts:Button({Name = "Restore Latest Config Backup", Callback = function()
	local dir = "Ukoric/Configs/FishingMaster/Backups"
	local mine = {}
	pcall(function()
		for _, p in listfiles(dir) do
			local name = tostring(p):match("([^/\\]+)$") or ""
			if name:sub(1, #lp.Name + 1) == lp.Name .. "_" then table.insert(mine, name) end
		end
	end)
	table.sort(mine)
	local latest = mine[#mine]
	if not latest then
		gw:Notify({Title = "Config Backup", Text = "No Backup Found"})
		return
	end
	local ok, raw = pcall(readfile, dir .. "/" .. latest)
	if not ok or type(raw) ~= "string" then
		gw:Notify({Title = "Config Backup", Text = "Restore Failed"})
		return
	end
	-- Kiểm tra JSON hợp lệ trước khi ghi đè config hiện tại.
	local okd, d = pcall(function() return hs:JSONDecode(raw) end)
	if not okd or type(d) ~= "table" then
		gw:Notify({Title = "Config Backup", Text = "Backup Invalid, Not Restored"})
		return
	end
	local okw = pcall(writefile, `Ukoric/Configs/FishingMaster/{lp.Name}.json`, raw)
	zx(`[Config] Backup Restored: {latest} (Restart Script To Apply)`)
	gw:Notify({Title = "Config Backup", Text = okw and `Restored {latest}, Restart Script` or "Restore Failed"})
end})
ts:Section({Name = "Game"})
ts:Dropdown({Name = "Select Boat", Options = bn, Default = "Truck", Flag = "sb"})
ts:Toggle({Name = "Safe", Flag = "zy", Callback = function(v) zy.on = v == true end})
ts:Toggle({Name = "Instant Teleport", Default = true, Flag = "wb", Callback = function(v) wb = v == true end})
ts:Toggle({Name = "Hidden Fishing", Flag = "hf"})
ts:Toggle({Name = "Hidden: Lift To Sky While Reeling", Flag = "hls"})
ts:Toggle({Name = "Auto Gear", Default = true, Flag = "ag"})
ts:Toggle({Name = "Boss Skill Set", Default = true, Flag = "bsk"})
ts:Button({Name = "Save Current Skills As Boss Set", Callback = function()
	local d = pd()
	local r = d.Rods and d.Rods[d.RodEquip]
	local o, n = {}, 0
	for i = 1, 4 do
		local b = r and r.BookSlots and r.BookSlots[`Slot{i}`]
		o[i] = type(b) == "string" and b ~= "None" and b or ""
		if o[i] ~= "" then n += 1 end
	end
	if n == 0 then
		gw:Notify({Title = "Skill Set", Text = "No Skill Equipped On Current Rod"})
		return
	end
	local ok = pcall(writefile, `Ukoric/Configs/FishingMaster/{lp.Name}_SkillSet.json`, game:GetService("HttpService"):JSONEncode({boss = o, rod = d.RodEquip}))
	gw:Notify({Title = "Skill Set", Text = ok and `Boss Set Saved ({n} Skills)` or "Save Failed"})
	if ok then zx(`[Skill] Boss Set Saved | Rod {d.RodEquip} | {table.concat(o, ",")}`) end
end})
ts:Button({Name = "Clear Boss Skill Set", Callback = function()
	pcall(delfile, `Ukoric/Configs/FishingMaster/{lp.Name}_SkillSet.json`)
	gw:Notify({Title = "Skill Set", Text = "Boss Set Cleared"})
	zx("[Skill] Boss Set Cleared")
end})
ts:Toggle({Name = "Farm Skill Rotation", Flag = "srt"})
ts:Dropdown({Name = "Rotation Interval (Min)", Options = {"5", "10", "15", "30"}, Default = "10", Flag = "ri"})
ts:Toggle({Name = "Reload Script After Rejoin", Default = true, Flag = "rl"})
ts:TextBox({Name = "Reload Script File Or URL", Placeholder = "FishingMaster.lua", Flag = "rj"})
-- Nạp lại script sau khi rejoin / hop server (v1.13.0): dùng queue_on_teleport (executor không cần autoexec).
-- Nguồn: ô "Reload Script File Or URL" (mặc định FishingMaster.lua trong thư mục workspace của executor). Gọi qua getgenv().__FmQueue().
ge.__FmQd = nil
ge.__FmQueue = function()
	if ge.__FmQd then return true end
	if L.Flags.rl == false then return nil, "Reload Off" end
	local q = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport)
	if type(q) ~= "function" then
		zx("[Rejoin] No queue_on_teleport, Script Will Not Reload")
		return nil, "No queue_on_teleport"
	end
	local src = tostring(L.Flags.rj or "")
	src = (src:gsub("^%s+", ""):gsub("%s+$", ""))
	if src == "" then src = "https://raw.githubusercontent.com/ukeyindahouse/gimme-de-fish/main/FishingMaster.lua" end
	local isUrl = src:find("^https?://") ~= nil
	if not isUrl and not (isfile and isfile(src)) then
		zx(`[Rejoin] Reload Source Missing: {src}`)
		return nil, "Reload Source Missing"
	end
	local code = `repeat task.wait() until game:IsLoaded()\ntask.wait(3)\nlocal p = {string.format("%q", src)}\nlocal ok, s = pcall(readfile, p)\nif not ok and p:find("^https?://") then ok, s = pcall(function() return game:HttpGet(p) end) end\nif ok and type(s) == "string" then local f = loadstring(s) if f then f() end end`
	local ok, e = pcall(q, code)
	if not ok then
		zx(`[Rejoin] Queue Failed: {e}`)
		return nil, "Queue Failed"
	end
	ge.__FmQd = true
	zx(`[Rejoin] Reload Queued: {isUrl and "URL" or src}`)
	return true
end
task.spawn(function()
	task.wait(6)
	local q = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport)
	local src = tostring(L.Flags.rj or "")
	if src == "" then src = "https://raw.githubusercontent.com/ukeyindahouse/gimme-de-fish/main/FishingMaster.lua" end
	local good = type(q) == "function" and (src:find("^https?://") ~= nil or (isfile and isfile(src)))
	zx(`[Rejoin] Reload Check: queue_on_teleport {type(q) == "function" and "Yes" or "No"} | Source {src} {good and "Ok" or "Missing"}`)
end)
local jr = false
pcall(function() ge.__FmJ:Disconnect() end)
local gv = game:GetService("GuiService") :: any
ge.__FmJ = gv.ErrorMessageChanged:Connect(function(m)
	if jr or type(m) ~= "string" or m == "" then return end
	if os.clock() - zy.hp < 30 then
		zx(`[Rejoin] Ignored During Hop: {m}`, true)
		return
	end
	local ok, c = pcall(function() return gv:GetErrorCode() end)
	local cv = ok and typeof(c) == "EnumItem" and c.Value or "?"
	if ok and (c == Enum.ConnectionError.DisconnectEvicted or c == Enum.ConnectionError.DisconnectDuplicatePlayer) then
		zx(`[Rejoin] Skipped, Same Account Elsewhere ({cv}): {m}`, true)
		return
	end
	jr = true
	zx(`[Rejoin] Kicked ({cv}): {m}`, true)
	task.spawn(function()
		pcall(ge.__FmQueue)
		local tp = game:GetService("TeleportService")
		while true do
			pcall(tp.Teleport, tp, game.PlaceId, lp)
			task.wait(10)
		end
	end)
end)
local zl = {}
ge.__FmZ = zl
task.spawn(function()
	while ge.__FmZ == zl do
		task.wait(0.5)
		local sk, se = pcall(function()
			local f, ok, w = ge.__FmF, true, false
			if zy.on and os.clock() >= zy.nt then ok, w = cx(U.zw) end
			if not (ok and w) then
				zy.rq = false
			elseif f and not f.dn and f.st == "Running" then
				zy.rq = true
			else
				gw:Notify({Title = "Safe", Text = "Player On Island, Hopping"})
				local _, e = zh()
				if e then zx(`[Safe] {e}`, true) end
				gw:Notify({Title = "Safe", Text = e})
			end
		end)
		if not sk then zx(`[Safe] Loop Error: {se}`) end
	end
end)
ts:Button({Name = "FPS Booster", Callback = function()
	local ok, e = zp()
	gw:Notify({Title = "FPS Booster", Text = ok and "On Until Rejoin" or e})
end})
ts:Section({Name = "Discord Webhook"})
do
	local H = getgenv().__FmHook
	H.F = L.Flags
	ts:TextBox({Name = "Webhook URL", Placeholder = "https://discord.com/api/webhooks/...", Flag = "hu"})
	ts:TextBox({Name = "Ping User ID", Placeholder = "Discord user ID (optional)", Flag = "hp"})
	ts:Dropdown({Name = "Ping Events", Options = H.evs, Default = table.clone(H.pingDef), Multi = true, Flag = "hg"})
	ts:Dropdown({Name = "Webhook Min Rarity", Options = ra, Default = "Legendary", Flag = "hr"})
	ts:Dropdown({Name = "Webhook Events", Options = H.evs, Default = table.clone(H.evs), Multi = true, Flag = "hv"})
	ts:TextBox({Name = "Webhook Summary (minutes)", Placeholder = "60 (0 = off)", Flag = "hm"})
	ts:TextBox({Name = "Watchdog (minutes)", Placeholder = "10 (0 = off)", Flag = "hw"})
	task.spawn(function()
		while getgenv().__FmHook == H do
			task.wait(15)
			local mn = tonumber(L.Flags.hw)
			if mn == nil then mn = 10 end
			local f = ge.__FmF
			if mn > 0 and L.Flags.af == true and f and not f.dn and f.st == "Running" and os.clock() - H.beat > math.max(mn, 3) * 60 then
				H.beat = os.clock()
				H.n.wd += 1
				-- (v1.31.0) Phân loại nguyên nhân kẹt từ dòng hoạt động cuối + trạng thái hiện tại, chụp snapshot trước khi restart.
				local last = H.last or "(no activity log)"
				local cause = "Unknown"
				local rules = {
					{"Travel", {"[Warp]", "[Travel]", "[Boat]", "Sail", "Fast Travel"}},
					{"Boss", {"[Boss]", "[IslandBoss]", "[Rainbow]"}},
					{"Quest", {"[Quest]", "[Daily]", "[HardQuest]", "Quest Waiting"}},
					{"Sell", {"[Sell]"}},
					{"Gacha", {"[Gacha]", "Roll"}},
					{"Rest", {"[Rest]"}},
					{"Safe", {"[Safe]", "[Rejoin]", "Hop"}},
					{"Fishing", {"Bite", "[Fish]", "[Hidden]", "Cast"}},
					{"Error", {"[Error]"}},
				}
				for _, r in rules do
					local hit = false
					for _, k in r[2] do
						if last:find(k, 1, true) then hit = true; break end
					end
					if hit then cause = r[1]; break end
				end
				local isl, pos, quest = "?", "?", "?"
				pcall(function() isl = ic() end)
				pcall(function()
					local _, root = lc()
					if root then pos = `{math.floor(root.Position.X)}, {math.floor(root.Position.Y)}, {math.floor(root.Position.Z)}` end
				end)
				pcall(function() quest = ((pd().Quest or {}).Current or {}).Id or "" end)
				local flags = {}
				if f.bu then table.insert(flags, "AtBoss") end
				if f.bb then table.insert(flags, "OnBoat") end
				if f.hm then table.insert(flags, "HomeNotRestored") end
				if f.ir then table.insert(flags, "InRaid") end
				if f.fvr then table.insert(flags, "Resting") end
				local snap = `Island {isl ~= "" and isl or "Sea"} | Pos {pos} | State {f.st} | Target {f.tg or "None"} | Quest {quest ~= "" and quest or "None"} | Flags {#flags > 0 and table.concat(flags, ",") or "None"}`
				zx(`[Watchdog] No Activity For {mn} min, Restarting Auto Fish (#{H.n.wd})`, true)
				zx(`[Watchdog] Cause: {cause} | {snap} | Last Activity: {last:sub(1, 220)}`, true)
				if H.lastErr and H.lastErr ~= last then zx(`[Watchdog] Last Error: {H.lastErr:sub(1, 220)}`, true) end
				H.send("Watchdog", "Watchdog Restart", `No activity for {mn} min. Restarting Auto Fish (#{H.n.wd}).\nCause: **{cause}**\n{snap}\nLast: {last:sub(1, 300)}`, 16753920, true, "wd", 60)
				task.spawn(fs)
			end
		end
	end)
	task.spawn(function()
		task.wait(8)
		local pv, pf = tostring(game.PlaceVersion), "Ukoric/Configs/FishingMaster/PlaceVer.txt"
		local okr, old = pcall(readfile, pf)
		if okr and type(old) == "string" then old = (old:gsub("%s", "")) else old = nil end
		if old ~= pv then
			pcall(writefile, pf, pv)
			if old and old ~= "" then
				zx(`[Compat] Place Version Changed: {old} -> {pv}`)
				H.send("Game Update", "Game Updated", `Place version {old} -> {pv}. If something breaks, look for Event Missing in the log.`, 15105570, true, "pv", 3600)
			end
		end
	end)
	task.spawn(function()
		while getgenv().__FmHook == H do
			task.wait(30)
			if L.Flags.af == true and L.Flags.as ~= true then
				local okf, full = pcall(function() return md("Shared", "Lib", "FishStorageRules").GetState(pd()).isFull end)
				if okf and full == true then
					H.send("Satchel Full", "Satchel Full", "Satchel is full while Auto Sell is off.", 16753920, true, "full", 1800)
				end
			end
		end
	end)
	-- (v1.17.0) Báo cáo cuối ngày (đổi ngày UTC): coin, cá, boss, quest xong, lỗi, hạn mức boss hôm nay. Gửi qua sự kiện "Summary".
	task.spawn(function()
		local pf = "Ukoric/Configs/FishingMaster/DailyReport.txt"
		task.wait(20)
		local d0 = pd() or {}
		local base = {fish = H.n.fish, boss = H.n.boss, rare = H.n.rare, err = H.n.err, coin = tonumber(d0.Coin) or 0, t = os.clock(), q = #(H.ql or {})}
		local function nf(n)
			local t, r = tostring(math.floor(math.abs(n))), nil
			repeat
				t, r = t:gsub("^(-?%d+)(%d%d%d)", "%1,%2")
			until r == 0
			return (n < 0 and "-" or "+") .. t
		end
		while getgenv().__FmHook == H do
			task.wait(60)
			local today = os.date("!%Y-%m-%d")
			local okr, old = pcall(readfile, pf)
			if okr and type(old) == "string" then old = old:gsub("%s", "") else old = nil end
			if old ~= today then
				pcall(writefile, pf, today)
				if old and os.clock() - base.t > 600 then
					local d = pd() or {}
					local bl = {}
					for id in d.BossRewards or {} do
						local _, used = rv.bossFull(id)
						table.insert(bl, `{ze(id)} {math.floor(used or 0)}/3`)
					end
					table.sort(bl)
					local qs = {}
					for i = base.q + 1, #(H.ql or {}) do table.insert(qs, H.ql[i]) end
					local coin = tonumber(d.Coin) or 0
					H.send("Summary", `Daily Report {old}`, `Coin **{nf(coin - base.coin)}** | Caught {H.n.fish - base.fish} | Rare+ {H.n.rare - base.rare} | Boss {H.n.boss - base.boss} | Errors {H.n.err - base.err}\nQuests done: {#qs > 0 and table.concat(qs, ", "):sub(1, 400) or "none"}\nBoss limit now: {#bl > 0 and table.concat(bl, ", "):sub(1, 500) or "n/a"}`, 3447003, false, "daily", 3600)
					base = {fish = H.n.fish, boss = H.n.boss, rare = H.n.rare, err = H.n.err, coin = coin, t = os.clock(), q = #(H.ql or {})}
				end
			end
		end
	end)
	-- (v1.17.0) So sánh bảng enum của game với lần chạy trước (EnumSig.txt): báo mã thêm/đổi/xóa sau cập nhật game.
	task.spawn(function()
		task.wait(14)
		local okE, errE = pcall(function()
			local RSv = game:GetService("ReplicatedStorage")
			local dd = RSv:FindFirstChild("Data")
			local en = dd and dd:FindFirstChild("Enums")
			if not en then return end
			local cur = {}
			for _, m in en:GetChildren() do
				if m:IsA("ModuleScript") then
					local okr, t = pcall(require, m)
					if okr and type(t) == "table" then
						for k, v in pairs(t) do
							if type(v) == "table" then
								for k2, v2 in pairs(v) do
									local tv = type(v2)
									if tv == "number" or tv == "string" or tv == "boolean" then cur[`{m.Name}.{k}.{k2}`] = tostring(v2) end
								end
							else
								local tv = type(v)
								if tv == "number" or tv == "string" or tv == "boolean" then cur[`{m.Name}.{k}`] = tostring(v) end
							end
						end
					end
				end
			end
			local keys = {}
			for k in cur do keys[#keys + 1] = k end
			table.sort(keys)
			if #keys == 0 then return end
			local lines = {}
			for _, k in keys do lines[#lines + 1] = `{k}={cur[k]}` end
			local pf = "Ukoric/Configs/FishingMaster/EnumSig.txt"
			local okr, old = pcall(readfile, pf)
			pcall(writefile, pf, table.concat(lines, "\n"))
			if not (okr and type(old) == "string" and old ~= "") then return end
			local prev = {}
			for line in old:gmatch("[^\n]+") do
				local k, v = line:match("^(.-)=(.*)$")
				if k then prev[k] = v end
			end
			local diff, add, rem, chg = {}, 0, 0, 0
			for _, k in keys do
				if prev[k] == nil then
					add += 1
					table.insert(diff, `+ {k}={cur[k]}`)
				elseif prev[k] ~= cur[k] then
					chg += 1
					table.insert(diff, `~ {k}: {prev[k]} -> {cur[k]}`)
				end
			end
			for k, v in prev do
				if cur[k] == nil then
					rem += 1
					table.insert(diff, `- {k}={v}`)
				end
			end
			table.sort(diff)
			if #diff > 0 then
				zx(`[Compat] Enum Changed: +{add} -{rem} ~{chg} | {table.concat(diff, " ; "):sub(1, 300)}`)
				H.send("Game Update", "Game Enums Changed", `+{add} -{rem} ~{chg}\n` .. "```" .. `\n{table.concat(diff, "\n"):sub(1, 900)}\n` .. "```", 15105570, true, "enm", 3600)
			else
				zx(`[Compat] Enum Check: Unchanged | {#keys} Entries`)
			end
		end)
		if not okE then zx(`[Compat] Enum Check Error: {tostring(errE):sub(1, 80)}`) end
	end)
	-- (v1.19.0) Tự kiểm tra khi khởi động: các trường U đã khai báo, và mã trạng thái game khớp số được viết cứng trong code
	task.spawn(function()
		task.wait(25)
		local bad = {}
		local expect = {"bh", "bo", "br", "bv", "dy", "eq", "gd", "gg", "gl", "hx", "iq", "is", "le", "lz", "mg", "ml", "ny", "rh", "rj", "rl", "ub", "ug", "uh", "uq", "uz", "wm", "wy", "xo", "xu", "xw", "xy", "zd", "zg", "zm", "zw", "ep", "gf", "gn", "pull", "brk", "sv"}
		for _, n in expect do
			if U[n] == nil then bad[#bad + 1] = `U.{n}` end
		end
		local function en(m, sub)
			local t = md("Data", "Enums", m)
			return type(t) == "table" and t[sub] or nil
		end
		local function ck(label, t, k, v)
			if type(t) ~= "table" then bad[#bad + 1] = `{label} missing` return end
			if t[k] ~= v then bad[#bad + 1] = `{label}.{k}={tostring(t[k])} (code expects {v})` end
		end
		local sp, se = en("SpawnEnums", "SetSpawnStatus"), en("SellEnums", "Status")
		ck("SetSpawnStatus", sp, "NotReady", 1)
		ck("SetSpawnStatus", sp, "OutOfRange", 2)
		ck("SetSpawnStatus", sp, "Locked", 3)
		ck("SellStatus", se, "OutOfRange", 1)
		ck("SellStatus", se, "Empty", 3)
		ck("SellStatus", se, "Busy", 8)
		if #bad > 0 then
			zx(`[SelfCheck] Failed {#bad}: {table.concat(bad, ", "):sub(1, 400)}`)
			H.send("Game Update", "Self Check Failed", table.concat(bad, "\n"):sub(1, 900), 15548997, true, "selfchk", 3600)
		else
			zx(`[SelfCheck] OK | {#expect} U Entries, Status Enums Match`)
		end
	end)
	ts:Button({Name = "Test Webhook", Callback = function()
		task.spawn(function()
			local ok, e = H.post("Webhook OK", `{lp.Name} connected`, 5763719)
			gw:Notify({Title = "Webhook", Text = ok and "Test Sent" or `Test Failed: {e}`})
		end)
	end})
	ts:TextBox({Name = "Auto Log Report (minutes)", Placeholder = "0 = off", Flag = "hl"})
	ts:Button({Name = "Send Log Report", Callback = function()
		task.spawn(function()
			local ok, sent, msg = pcall(H.sendReport, nil)
			gw:Notify({Title = "Log Report", Text = ok and tostring(msg) or `Error: {sent}`})
		end)
	end})
	task.spawn(function()
		local nx
		while getgenv().__FmHook == H do
			task.wait(10)
			local mn = tonumber(L.Flags.hl) or 0
			if mn <= 0 then
				nx = nil
			elseif not nx then
				nx = os.clock() + math.max(mn, 5) * 60
			elseif os.clock() >= nx then
				nx = os.clock() + math.max(mn, 5) * 60
				local ok, sent = pcall(H.sendReport, H.lastRep or H.startTs)
				if not ok then zx(`[Webhook] Log Report Error: {sent}`) end
			end
		end
	end)
end

-- [Compat] Kiểm tra module/controller game khi khởi động (RodModifiers đã có stub, EventController là tùy chọn nên bỏ qua; do...end: không tốn local cấp cao nhất)
do
	task.spawn(function()
		task.wait(10)
		local RS = game:GetService("ReplicatedStorage")
		local mods = {{"Controllers", "BackpackController"}, {"Data", "Catalog"}, {"Data", "Catalog", "Boss"}, {"Data", "Catalog", "Car"}, {"Data", "Catalog", "Event"}, {"Data", "Catalog", "Fish"}, {"Data", "Config", "AuraGachaConfig"}, {"Data", "Config", "CrateConfig"}, {"Data", "Config", "EntitlementConfig"}, {"Data", "Config", "IslandConfig"}, {"Data", "Config", "QuestConfig"}, {"Data", "Config", "RaidConfig"}, {"Data", "Config", "RodAnimationConfig"}, {"Data", "Config", "RodShopConfig"}, {"Data", "Config", "SkillMarketConfig"}, {"Data", "Config", "SuperBossConfig"}, {"Data", "Enums", "RaidEnums"}, {"Data", "Packets", "DailyQuestPackets"}, {"Data", "Packets", "FastTravelPackets"}, {"Data", "Packets", "RaidPackets"}, {"Data", "Packets", "SpawnPackets"}, {"Data", "Packets", "SuperBossPackets"}, {"Shared", "Lib", "DailyQuestUtil"}, {"Shared", "Lib", "DailyRewardUtil"}, {"Shared", "Lib", "FishStorageRules"}, {"Shared", "Lib", "QuestFishRules"}, {"Shared", "Lib", "SpawnPointDialogue"}, {"Shared", "Lib", "getRequiredExp_Level"}, {"Shared", "Lib", "questRules"}, {"Shared", "Lib", "raidWindow"}, {"Shared", "Units", "UnitCore"}, {"Shared", "getItemCount"}, {"Stardust"}, {"Utils", "skillBookAvailability"}}
		local ctl = {"AuraGachaController", "BossRegionController", "CrateGachaController", "EquipmentsController", "FishingController", "FishingRodShopController", "HeldToolController", "IslandRegionController", "LoadingController", "NotificationController", "PlayerDataV2Controller", "QuestController", "RaidController", "RodController", "SellController", "SettingsController", "SkillGachaController", "SkillMarketController", "Swimming", "UnitController", "UnitGachaController"}
		local function scan()
			local ms = {}
			for _, p in mods do
				local x = RS
				for _, n in p do
					x = x and x:FindFirstChild(n)
				end
				if not x then table.insert(ms, table.concat(p, "/")) end
			end
			for _, n in ctl do
				local ok, v = pcall(function() return rv[n] end)
				if not ok or v == nil then table.insert(ms, `rv.{n}`) end
			end
			table.sort(ms)
			return ms
		end
		local miss = scan()
		if #miss > 0 then
			-- controller có thể chưa tải kịp sau 10s: kiểm tra lại một lần trước khi báo thiếu
			task.wait(25)
			miss = scan()
		end
		local sig = table.concat(miss, ", ")
		if #miss == 0 then
			zx(`[Compat] Startup Check: OK | {#mods} Modules | {#ctl} Controllers`)
		else
			zx(`[Compat] Startup Check: Missing {#miss} | {sig}`)
		end
		local pf = "Ukoric/Configs/FishingMaster/CompatSig.txt"
		local okr, old = pcall(readfile, pf)
		if okr and type(old) == "string" then old = (old:gsub("%s", "")) else old = "" end
		pcall(writefile, pf, (sig:gsub("%s", "")))
		local H = getgenv().__FmHook
		if H and #miss > 0 and old ~= (sig:gsub("%s", "")) then
			H.send("Game Update", "Game Update Suspected", `Startup check: {#miss} missing.\n{sig:sub(1, 900)}`, 15105570, true, "sc", 3600)
		end
	end)
end

lgp()
zx(`[Config] Sell Rarity = {type(L.Flags.sr) == "table" and #L.Flags.sr > 0 and table.concat(L.Flags.sr, ", ") or "None"} | Auto Sell = {L.Flags.as == true and "On" or "Off"} | Farm Skill Rotation = {L.Flags.srt == true and "On" or "Off"} | Hidden Lift = {L.Flags.hls == true and "On" or "Off"} | Auto Log Report = {tonumber(L.Flags.hl) or 0} min`)
gr = true
do
	local zc, fn = {}, {{"af", "Auto Fish"}, {"ab", "Auto Boss"}, {"am", "Auto All (One Button)"}, {"fp", "Auto Full (Newbie To Endgame)"}, {"ib", "Auto Island Boss"}, {"hq", "Auto Island Quest (Hard)"}, {"rw", "Auto Rainbow Boss"}, {"tk", "Auto Raid"}, {"rt", "Select Raid"}, {"fi", "Farm Island"}, {"qs", "Rod Quest"}, {"qa", "Auto Rod Quest"}, {"ks", "Skill Quest"}, {"ka", "Auto Skill Quest"}, {"au", "Auto Newest Island"}, {"dq", "Auto Daily Quest"}, {"ys", "Soul Quest"}, {"ya", "Auto Soul Quest"}, {"sr", "Sell Rarity"}, {"as", "Auto Sell"}, {"ur", "Unit Delete Rarity"}, {"ua", "Auto Delete Unit"}, {"xr", "Aura Delete Rarity"}, {"xa", "Auto Delete Aura"}, {"gk", "Gacha"}, {"gr", "Roll"}, {"gs", "Auto Roll"}, {"mm", "Market Skills"}, {"ma", "Auto Buy Skill Market"}, {"rd", "Rod"}, {"rb", "Auto Buy Rod"}, {"si", "Island"}, {"ai", "Auto Island"}, {"sv", "NPC"}, {"tv", "Teleport To NPC"}, {"es", "Rod Skin"}, {"ea", "Aura"}, {"sb", "Boat"}, {"zy", "Safe"}, {"wb", "Instant Teleport"}, {"hf", "Hidden Fishing"}, {"hls", "Hidden Lift"}, {"srt", "Farm Skill Rotation"}, {"ag", "Auto Gear"}, {"lg", "Language"}}
	ge.__FmCw = zc
	task.spawn(function()
		local lv, nx = {}, 0
		while ge.__FmCw == zc do
			local ch = {}
			for _, x in fn do
				local v = L.Flags[x[1]]
				local ok, s = pcall(function() return type(v) == "table" and `[{table.concat(v, ", ")}]` or tostring(v) end)
				s = ok and s or "?"
				if lv[x[1]] ~= s then
					lv[x[1]] = s
					table.insert(ch, `{x[2]} = {s}`)
				end
			end
			if #ch > 0 then zx(`[Config] {table.concat(ch, " | ")}`) end
			local f = ge.__FmF
			if os.clock() >= nx and f and not f.dn then
				nx = os.clock() + 60
				local ok, s = cx(function() return `{xt()}{f.s.id and (f.s.fp or f.s.rl) and not (f.s.cr or f.s.rr) and ` | Hooked {ze(f.s.id)} HP {f.s.xh or "?"} / {f.s.xm or "?"}` or ""}` end)
				if ok then zx(s) end
			end
			task.wait(1)
		end
	end)
end

if ge.__FmC then ge.__FmC:Disconnect() end
task.spawn(function()
	local g = lp:WaitForChild("PlayerGui"):WaitForChild("Version", 30)
	local l = g and g:FindFirstChildWhichIsA("TextLabel", true)
	if not l then return end
	l.TextTransparency = 1
	ge.__FmC = l:GetPropertyChangedSignal("TextTransparency"):Connect(function() if l.TextTransparency ~= 1 then l.TextTransparency = 1 end end)
end)

task.spawn(function()
	for _ = 1, 3 do
		if sa() >= 12 then return end
		task.wait(5)
	end
	gw:Notify({Title = "Auto Boss", Text = "Boss Scan Failed: Regions Missing"})
end)

if ge.__FmA then ge.__FmA:Disconnect() end
ge.__FmA = lp.Idled:Connect(function()
	local vu = game:GetService("VirtualUser")
	vu:CaptureController()
	vu:ClickButton2(Vector2.new())
end)

do
	local nc = rv.NotificationController
	if type(nc) == "table" and type(ge.__FmNo) == "function" then nc.Push = ge.__FmNo end
	ge.__FmNo = nil
	if ge.__FmNh then ge.__FmNh:Disconnect() end
	task.spawn(function()
		local ok, h = pcall(function() return lp:WaitForChild("PlayerGui", 30):WaitForChild("NotificationGui", 30):WaitForChild("Holder", 30) end)
		if not (ok and h) then
			zx("[Hub] Hide Notifications Failed: No Holder")
			return
		end
		h.Visible = false
		ge.__FmNh = h:GetPropertyChangedSignal("Visible"):Connect(function()
			if h.Visible then h.Visible = false end
		end)
	end)
end

if ge.__FmTt then ge.__FmTt:Disconnect() end
lp:SetAttribute("PLR_TITLE", "tester")
ge.__FmTt = lp:GetAttributeChangedSignal("PLR_TITLE"):Connect(function()
	if lp:GetAttribute("PLR_TITLE") ~= "tester" then lp:SetAttribute("PLR_TITLE", "tester") end
end)

do
	local wk = {}
	ge.__FmHb = wk
	task.spawn(function()
		local t0
		while ge.__FmHb == wk do
			local h, ht = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid"), rv.HeldToolController
			if ht and h and h.Health > 0 and not ht:IsReady() then
				t0 = t0 or os.clock()
				if os.clock() - t0 >= 5 then
					t0 = nil
					pcall(function() ht.BackpackReady.OnClientEvent:Fire() end)
					zx("[Hotbar] Ready Flag Stuck, Repaired")
				end
			else
				t0 = nil
			end
			task.wait(1)
		end
	end)
end

do
	local o = ge.__FmS
	if o then
		o.on = false
		pcall(function() o.t:Stop(0) end)
		pcall(function() o.h:Stop(0) end)
	end
	local sk = {on = true, t = nil :: any, h = nil :: any}
	ge.__FmS = sk
	task.spawn(function()
		local an, ah
		while sk.on do
			local hm = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
			local a = hm and hm.Health > 0 and hm:FindFirstChildOfClass("Animator")
			if a and (a ~= an or not (sk.t and sk.t.IsPlaying)) then
				pcall(function()
					local x = Instance.new("Animation")
					x.AnimationId = "rbxassetid://180435571"
					if sk.t and an == a then sk.t:Destroy() end
					sk.t, an = a:LoadAnimation(x), a
					sk.t.Looped, sk.t.Priority = true, Enum.AnimationPriority.Core
					sk.t:Play(0, 0.01, 0.37)
				end)
			end
			local fm = ge.__FmF
			local hw = L.Flags.hf == true and fm and not fm.dn and fm.st == "Running"
			if hw and a and (a ~= ah or not (sk.h and sk.h.IsPlaying)) then
				pcall(function()
					local x = Instance.new("Animation")
					x.AnimationId = "rbxassetid://180435571"
					if sk.h and ah == a then sk.h:Destroy() end
					sk.h, ah = a:LoadAnimation(x), a
					sk.h.Looped, sk.h.Priority = true, Enum.AnimationPriority.Core
					sk.h:Play(0, 0.01, 0.41)
				end)
			elseif not hw and sk.h then
				pcall(function() sk.h:Stop(0) end)
				sk.h, ah = nil, nil
			end
			task.wait(0.5)
		end
	end)
end

do
	local o = ge.__FmHd
	if o then
		o.on = false
		o.rs()
	end
	local hh = {on = true, v = {}}
	function hh.rs()
		for d, v in hh.v do pcall(function() d[v[1]] = v[2] end) end
		hh.v = {}
	end
	ge.__FmHd = hh
	task.spawn(function()
		while hh.on do
			pcall(function()
				local nf, sn = workspace:FindFirstChild("Nametags"), {}
				for _, p in ps:GetPlayers() do
					if p ~= lp and zq(p) then
						for _, m in {p.Character, nf and nf:FindFirstChild(p.Name)} do
							for _, d in m and m:GetDescendants() or {} do
								local k = (d:IsA("BasePart") or d:IsA("Decal")) and "LocalTransparencyModifier" or (d:IsA("Beam") or d:IsA("Trail") or d:IsA("ParticleEmitter") or d:IsA("LayerCollector") or d:IsA("Highlight")) and "Enabled"
								if k then
									if not hh.v[d] then hh.v[d] = {k, d[k]} end
									d[k] = k ~= "Enabled" and 1 or false
									sn[d] = true
								end
							end
						end
					end
				end
				for d, v in hh.v do
					if not sn[d] then
						pcall(function() d[v[1]] = v[2] end)
						hh.v[d] = nil
					end
				end
			end)
			task.wait(0.25)
		end
	end)
end

function U.bh()
	for _, x in ge.__FmB or {} do
		pcall(function() x:Disconnect() end)
		pcall(function() x:Destroy() end)
	end
	local cs, fc = {}, rv.FishingController
	ge.__FmB = cs
	local ok, en, bd = cx(function()
		local fs2, n, d = md("Data", "Catalog", "Fish"), {}, {}
		for id, v in fs2 do
			if type(v) == "table" and type(v.name) == "string" then d[id] = {v.name, v.kind == "Boss"} end
		end
		for k, v in md("Data", "Catalog", "Boss").Pools do
			if v[1] and d[v[1].id] then n[k] = d[v[1].id][1] end
		end
		return n, d
	end)
	if not ok then return end
	local sr = lp.PlayerGui:WaitForChild("SessionInfo", 10)
	if not (sr and sr:FindFirstChild("Holder")) then return end
	local sg = sr:Clone()
	for _, x in sg:GetDescendants() do
		if x:IsA("LuaSourceContainer") then x:Destroy() end
	end
	sg.Name, sg.ResetOnSpawn, sg.DisplayOrder, sg.Enabled = game:GetService("HttpService"):GenerateGUID(false), false, 10, true
	local h = sg.Holder
	local hp, fn = h:FindFirstChild("FishHP"), h:FindFirstChild("FishName")
	local fi, ht = hp and hp:FindFirstChild("Fill"), hp and hp:FindFirstChild("HealthText")
	if not (fn and fi and ht) then return end
	for _, n in {"Tension", "FinisherGate", "EscapeSign"} do
		local x = h:FindFirstChild(n)
		if x then x.Visible = false end
	end
	for _, n in {"MaxHealthReduced", "MaxHealthReducedGate"} do
		local x = hp:FindFirstChild(n)
		if x then x.Visible = false end
	end
	local g1, g2, f0, tw = fi:FindFirstChild("Normal"), fi:FindFirstChild("BossPhase2"), fi.BackgroundColor3, game:GetService("TweenService")
	local px, po, pv, sv, fs = h.Position.X.Scale, h.Position.X.Offset, h.Position.Y.Offset, false, -1
	h.Position, h.Visible, fn.Visible = UDim2.new(px, po, -0.2, pv), false, true
	if not pcall(function() sg.Parent = gethui() end) then sg.Parent = lp.PlayerGui end
	table.insert(cs, sg)
	local function sl(v)
		if v == sv then return end
		sv = v
		if v then h.Visible = true end
		local t = tw:Create(h, TweenInfo.new(0.35, Enum.EasingStyle.Quint, v and Enum.EasingDirection.Out or Enum.EasingDirection.In), {Position = UDim2.new(px, po, v and 0.1 or -0.2, pv)})
		t.Completed:Connect(function() if not sv then h.Visible = false end end)
		t:Play()
	end
	local st, im, nr, iy, kh = nil, nil, 0, {}, false
	for n, v in ix do iy[v] = n end
	local function nf(n)
		return (tostring(math.floor(n + 0.5)):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
	end
	table.insert(cs, fc.FishFirstPullStart.OnClientEvent:Connect(function(id, hp, mx) st = {bd[id] and bd[id][1] or tostring(id), hp, mx, 1, bd[id] and bd[id][2]} end))
	table.insert(cs, fc.FishReelStartAck.OnClientEvent:Connect(function(id, hp, mx) if not st then st = {bd[id] and bd[id][1] or tostring(id), hp, mx, 1, bd[id] and bd[id][2]} end end))
	table.insert(cs, fc.FishReelHPUpdate.OnClientEvent:Connect(function(hp) if st then st[2] = hp end end))
	table.insert(cs, fc.FishReelPhaseHP.OnClientEvent:Connect(function(hp, mx) if st then st[2], st[3], st[4] = hp, mx, 2 end end))
	table.insert(cs, fc.FishCatchResult.OnClientEvent:Connect(function() st = nil end))
	table.insert(cs, fc.FishReset.OnClientEvent:Connect(function() st = nil end))
	table.insert(cs, fc.FishWaitingAck.OnClientEvent:Connect(function() st = nil end))
	table.insert(cs, game:GetService("RunService").RenderStepped:Connect(function()
		pcall(function()
			local ev, ek, ex = rv.EventController and rv.EventController._active_events, nil, 0
			for k, v in type(ev) == "table" and ev or {} do
				if en[k] then ek, ex = k, math.max(v.expire_at or 0, v.admin_override_expire_at or 0) end
			end
			local gh = sr.Parent and sr:FindFirstChild("Holder")
			sl((ek ~= nil or st ~= nil) and not (gh and gh.Visible))
			if not sv then return end
			if os.clock() >= nr then
				nr, im = os.clock() + 1, nil
				task.spawn(function()
					local o, v = pcall(function()
						local _, sa = bq()
						return (tonumber(pd().LastBossKillSlot) or 0) >= (sa or workspace:GetServerTimeNow() // 2400 * 2400)
					end)
					kh = o and v == true
				end)
				for _, x in game:GetService("CollectionService"):GetTagged("BossRegion") do
					local fx = x:FindFirstChild("BossSpawnerFX")
					if fx and fx:GetAttribute("BossSpawnerFXActive") == true and x.Parent and x.Parent.Parent then im = iy[x.Parent.Parent.Name] or x.Parent.Parent.Name end
				end
			end
			local lf, bo2 = math.floor(ex - workspace:GetServerTimeNow()), ek ~= nil and (not st or st[5])
			fn.Text = (st and st[1] or en[ek] or "Boss") .. (bo2 and im and ` - {im}` or "")
			if st then
				local f = math.clamp(st[2] / math.max(st[3], 1), 0, 1)
				if f ~= fs then
					fs = f
					tw:Create(fi, TweenInfo.new(0.15), {Size = UDim2.fromScale(f, 1)}):Play()
				end
				fi.BackgroundColor3 = f0
				if g1 then g1.Enabled = st[4] < 2 end
				if g2 then g2.Enabled = st[4] >= 2 end
				ht.Text = `{nf(st[2])} / {nf(st[3])}`
			else
				if fs ~= 1 then
					fs = 1
					tw:Create(fi, TweenInfo.new(0.15), {Size = UDim2.fromScale(1, 1)}):Play()
				end
				local hd = kh and ek ~= nil
				fi.BackgroundColor3 = hd and Color3.fromRGB(96, 165, 110) or Color3.fromRGB(70, 70, 80)
				if g1 then g1.Enabled = false end
				if g2 then g2.Enabled = false end
				ht.Text = hd and "Hunted" or lf > 0 and string.format("Not Hooked - %d:%02d", lf // 60, lf % 60) or "Not Hooked"
			end
		end)
	end))
end

task.spawn(U.bh)

function U.iq()
	local o = ge.__FmQ
	if o then
		o.on = false
		pcall(function() o.sg:Destroy() end)
	end
	local tk, lb, rb, ylb, klb = {on = true}, nil, nil, nil, nil
	local bblb, rrlb
	ge.__FmQ = tk
	local ok0, hu = pcall(gethui)
	for _, rt in {ok0 and hu or lp.PlayerGui, lp.PlayerGui} do
		for _, x in rt:GetDescendants() do
			if x:IsA("TextLabel") and x.Text == qtx then lb = x end
			if x:IsA("TextLabel") and x.Text == rtx then rb = x end
			if x:IsA("TextLabel") and x.Text == ytx then ylb = x end
			if x:IsA("TextLabel") and x.Text == ktx then klb = x end
			if x:IsA("TextLabel") and x.Text == fql.bt then bblb = x end
			if x:IsA("TextLabel") and x.Text == fql.rt then rrlb = x end
		end
		if lb then break end
	end
	if lb then lb.RichText = true end
	if rb then rb.RichText = true end
	if ylb then ylb.RichText = true end
	if klb then klb.RichText = true end
	if bblb then bblb.RichText = true end
	if rrlb then rrlb.RichText = true end
	fql.r:Set("Loading...")
	fql.gr:Set("Loading...")
	fql.gh:Set("Loading...")
	fql.b:Set("Loading...")
	U.iql:Set("Loading...")
	rql:Set("Loading...")
	yql:Set("Loading...")
	sql:Set("Loading...")
	local iy = {}
	for n, v in ix do iy[v] = n end
	local function nf(v)
		return (tostring(math.floor(v + 0.5)):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", ""))
	end
	local function kg(v)
		return v >= 100 and `{nf(v)} kg` or `{string.format("%.1f", v)} kg`
	end
	local qf = {
		crimson_bead_rod = {RequiredFished = 100, RequiredCoin = 3000000},
		bamboo_rod = {RequiredBamboo = 20, RequiredCoin = 3600000},
		heaven_piercer_turtle_rod = {RequiredFish = 5, RequiredCoin = 5000000},
		zen_staff_rod = {RequiredFish = 5, RequiredCoin = 5000000},
		dread_fish_rod = {RequiredFish = 1, RequiredCoin = 10000000},
		taiji_hooking_art_v2 = {RequiredKills = 100, RequiredCoin = 1000000},
	}
	local function rd(k)
		local q = qm[L.Flags[k or "qs"]]
		if not q then return nil end
		local d, ct = pd(), md("Data", "Catalog")
		local cq = d.Quest and d.Quest.Current
		local ac, id = cq and cq.Id == q[1], q[1]
		if ((d.Quest or {}).Done or {})[id] then return {`{q[4]} (Completed)`, {}} end
		local pr, df, ln = ac and qe(id, cq.Progress) or {}, qf[id] or {}, {}
		local function gv(k) return pr[k] or df[k] or 0 end
		local function ro(n, h, w, s) table.insert(ln, {`{n}: {nf(h)} / {nf(w)}`, h >= w, s}) end
		local na = not ac and "Counts only after accepting" or nil
		if q[10] then
			local ir, ci, x = md("Shared", "Lib", "questRules").IsCompleted, cq and cq.Id or "", nil
			for _, y in q[10] do
				local dn = ir(d, y[1])
				if y[1] == ci and not dn or not x and not dn then x = y end
				table.insert(ln, {`{y[4]}: {dn and "Done" or y[1] == ci and "Accepted" or "Not Done"}`, dn})
			end
			if not x then return {`{q[4]} (Completed)`, ln} end
			local xa = x[1] == ci
			local xp2 = qe(x[1], xa and cq.Progress or {})
			local _, ks = qc(x, d, xp2)
			local fa, n = xp2.RequiredAny, {}
			for v in ks do
				local fx = d.Inventory.Fishes[v]
				if fx then n[fx.fishId] = (n[fx.fishId] or 0) + 1 end
			end
			table.insert(ln, {`{iy[x[2]] or x[2]}: {ul(x[2]) and "Unlocked" or "Locked"}`, ul(x[2])})
			ro("Coins", d.Coin or 0, xp2.RequiredCoin or 0)
			ro("Gems", d.Gem or 0, xp2.RequiredGem or 0)
			if x[1] == "godslayer_rod_v1" then
				ro("Lotus Fish With Chu Xin In Team", xa and xp2.CurrentFish or 0, xp2.RequiredFish or 100, not xa and "Counts only after accepting" or "The hub puts Chu Xin in the team")
			end
			for fi, w in xp2.RequiredWeights or {} do
				local fo = ct.Fish.GetById(fi)
				ro(`{fo and fo.name or fi} Over {nf(w)} kg`, n[fi] or 0, (xp2.RequiredFishes or {})[fi] or 1)
			end
			if type(fa) == "table" then
				local c = 0
				for _ in ks do c += 1 end
				ro(`{fa.rarity or fa.kind or "Any"} Fish{fa.minWeightExclusive and ` Over {nf(fa.minWeightExclusive)} kg` or ""}`, c, fa.count or 1, fa.kind == "Boss" and "Caught by Auto Boss" or nil)
			end
			for b, v in x[1] == "godslayer_rod_v2" and xp2.RequiredBooks or {} do
				local sk2 = ct.Skill.GetById(b)
				ro(`{sk2 and sk2.name or b} Book`, ((d.Inventory or {}).Books or {})[b] or 0, v)
			end
			return {`{q[4]}: {x[4]}{xa and " (Accepted)" or ""}`, ln}
		end
		if q[12] then
			local p2, n = qe(id, ac and cq.Progress or {}), {}
			table.insert(ln, {`{iy[q[2]] or q[2]}: {ul(q[2]) and "Unlocked" or "Locked"}`, ul(q[2])})
			ro("Coins", d.Coin or 0, p2.RequiredCoin or 0)
			ro("Gems", d.Gem or 0, p2.RequiredGem or 0)
			for _, t in p2.Tr or {} do
				ro((tostring(t.label or t.field):gsub("<[^>]+>", "")), ac and tonumber(p2[t.field]) or 0, t.target, na)
			end
			for v in select(2, qc(q, d, p2)) do
				local fx = d.Inventory.Fishes[v]
				if fx then n[fx.fishId] = (n[fx.fishId] or 0) + 1 end
			end
			for fi, c in p2.RequiredFishes or {} do
				local fo, w = ct.Fish.GetById(fi), (p2.RequiredWeights or {})[fi]
				ro(`{fo and fo.name or fi}{w and ` Over {nf(w)} kg` or ""}`, n[fi] or 0, c)
			end
			for b, v in p2.RequiredBooks or {} do
				local sk2 = ct.Skill.GetById(b)
				ro(`{sk2 and sk2.name or b} Book`, ((d.Inventory or {}).Books or {})[b] or 0, v)
			end
			for k, v in p2.RequiredItems or {} do
				local mt = ct.Material.GetById(k)
				ro(mt and mt.name or k, md("Shared", "getItemCount")(d, k), v)
			end
			return {`{q[4]}{ac and " (Accepted)" or ""}`, ln}
		end
		local u = ul(q[2])
		table.insert(ln, {`{iy[q[2]] or q[2]}: {u and "Unlocked" or "Locked"}`, u})
		if q[7] then
			local r, o = ct.Rod.GetById(q[7]), d.Rods and d.Rods[q[7]] ~= nil
			table.insert(ln, {`Own {r and r.name or q[7]}: {o and "Yes" or "No"}`, o})
		end
		ro("Coins", d.Coin or 0, gv("RequiredCoin"))
		if id == "crimson_bead_rod" then
			ro("Fish With Legacy Rod", ac and pr.CurrentFished or 0, gv("RequiredFished"), na)
		elseif id == "bamboo_rod" then
			ro("Bamboo Fragments", md("Shared", "getItemCount")(d, "bamboo_fragment"), gv("RequiredBamboo"), "10% drop while fishing on Jungle Island")
		elseif id == "zen_staff_rod" then
			ro("Final Blows With Taiji Hooking Art V2", ac and pr.CurrentFish or 0, gv("RequiredFish"), `Legendary fish from Fossil Island{na and `, {na:lower()}` or ""}`)
		elseif id == "taiji_hooking_art_v2" then
			ro("Final Blows With Taiji Hooking Art", ac and pr.CurrentKills or 0, gv("RequiredKills"), `Any fish, any island{na and `, {na:lower()}` or ""}`)
			local bk = ((d.Inventory or {}).Books or {}).taiji_hooking_art or 0
			table.insert(ln, {`Taiji Hooking Art Books: {bk}`, bk >= 1, "One book is turned into V2; the hub unequips it before completing"})
		elseif q[6] then
			local c = 0
			for _ in select(2, qc(q, d, {RequiredFish = gv("RequiredFish")})) do c += 1 end
			ro(`{q[6][1]} Fish`, c, gv("RequiredFish"), `Any {q[6][1]} fish from {iy[q[6][2]] or q[6][2]}`)
		end
		return {`{q[4]}{ac and " (Accepted)" or ""}`, ln}
	end
	local function rs(r, rh2, nm)
		if not r then return `No {nm or "Rod"} Quest Selected` end
		local t = {rh2 and `<b>{r[1]}</b>` or r[1]}
		for _, v in r[2] do
			local hn = v[3] and (rh2 and ` <font color="#96938C">- {v[3]}</font>` or ` - {v[3]}`) or ""
			table.insert(t, (rh2 and `<font color="#{v[2] and "78C882" or "D66A5E"}">{v[1]}</font>` or v[1]) .. hn)
		end
		return table.concat(t, "\n")
	end
	local function dt()
		local d, q = pd(), nil
		for _, x in qd do
			if not ul(x[3]) then q = x; break end
		end
		if not q then return {} end
		local ct, cq = md("Data", "Catalog"), d.Quest and d.Quest.Current
		local pr = cq and cq.Id == q[1] and qe(q[1], cq.Progress) or U.pr(q)
		local _, ks = qc(q, d, pr)
		local ln, n, bw, fl = {{"Coins", d.Coin or 0, pr.RequiredCoin or 0}}, {}, {}, {}
		for u in ks do
			local x = d.Inventory.Fishes[u]
			if x then n[x.fishId] = (n[x.fishId] or 0) + 1 end
		end
		for _, x in d.Inventory.Fishes do bw[x.fishId] = math.max(bw[x.fishId] or 0, x.weight or 0) end
		for _, il in ix do
			for _, x in (ct.Island.GetById(il) or {}).fishes or {} do
				fl[x.fishId] = fl[x.fishId] and `{fl[x.fishId]}, {iy[il]}` or iy[il]
			end
		end
		if q[6] then
			local c = 0
			for _ in ks do c += 1 end
			table.insert(ln, {`{q[6][1]} Fish`, c, pr.RequiredFish or 1, `Any {q[6][1]} fish from {iy[q[6][2]] or q[6][2]}`})
		else
			local wk, fs = q[1] == "unlock_island_6" and md("Data", "Config", "QuestConfig").UnlockIsland6MinWeightKg or {}, {}
			for id, v in pr.RequiredFishes or {} do
				local fi = ct.Fish.GetById(id)
				local nm, rr, il = fi and fi.name or id, fi and fi.rarity or "?", fl[id] or "?"
				table.insert(fs, {nm, n[id] or 0, v, wk[id] and `Need {kg(wk[id])} - Best {bw[id] and kg(bw[id]) or "none"} - {rr} - {il}` or `{rr} - {il}`, wk[id] or 0})
			end
			table.sort(fs, function(x, y)
				if x[5] ~= y[5] then return x[5] < y[5] end
				return x[1] < y[1]
			end)
			for _, x in fs do table.insert(ln, x) end
		end
		return {q[4], ln, cq and cq.Id == q[1]}
	end
	local function yd()
		local d, ct = pd(), md("Data", "Catalog")
		local cq, so, dn, ps = (d.Quest or {}).Current or {}, (d.Inventory or {}).Souls or {}, (d.Quest or {}).Done or {}, L.Flags.ys or {}
		local se = ct.Soul.GetById(d.SoulEquip or "")
		local t = {{`Equipped Soul: {se and se.name or "Human"}`}}
		if #ps == 0 then table.insert(t, {"No Soul Quest Selected"}) end
		for _, q in qg do
			local id = q[1]
			if not table.find(ps, q[4]) then continue end
			if dn[id] or so[id] == true then
				table.insert(t, {`{q[4]} (Owned)`, true, nil, true})
				continue
			end
			local ac = cq.Id == id
			local pr, u = ac and qe(id, cq.Progress) or {}, ul(q[2])
			table.insert(t, {`{q[4]}{ac and " (Accepted)" or ""}`, nil, nil, true})
			table.insert(t, {`{iy[q[2]] or q[2]}: {u and "Unlocked" or "Locked"}`, u})
			if id == "azure_dragon" or id == "supreme_king" then
				local h, w = ac and pr.CurrentUsedSkill or 0, pr.CatchWithSkill or (id == "azure_dragon" and 100 or 5)
				table.insert(t, {`{id == "azure_dragon" and "Final Blows With One Hook Supreme" or "Legendary Final Blows With Rod Gate 20%"}: {nf(h)} / {nf(w)}`, h >= w, `{id == "azure_dragon" and "Any fish" or "Legendary fish from Fossil Island"}{ac and "" or ", counts only after accepting"}`})
			end
			if q[6] then
				local w, c = pr.RequiredFish or 3, 0
				for _ in select(2, qc(q, d, {RequiredFish = w})) do c += 1 end
				table.insert(t, {`{q[6][1]} Fish{q[6][3] and ` {nf(q[6][3])}+ kg` or ""}: {c} / {w}`, c >= w, `From {iy[q[6][2]] or q[6][2]}`})
			end
			for b, v in id == "phoenix" and md("Data", "Config", "QuestConfig").PhoenixRequiredBooks or id == "supreme_king" and (pr.RequiredBooks or {rod_gate_20_percent = 1}) or {} do
				local a = ((d.Inventory or {}).Books or {})[b] or 0
				table.insert(t, {`{(ct.Skill.GetById(b) or {}).name or b} Book: {math.min(a, v)} / {v}`, a >= v, "Taken off the rod when turning in"})
			end
		end
		return t
	end
	local function yr(r, l)
		local t = {}
		for _, v in r do
			local x = v[4] and (l and `<b>{v[1]}</b>` or v[1]) or v[2] ~= nil and l and `<font color="#{v[2] and "78C882" or "D66A5E"}">{v[1]}</font>` or v[1]
			table.insert(t, x .. (v[3] and (l and ` <font color="#96938C">- {v[3]}</font>` or ` - {v[3]}`) or ""))
		end
		return table.concat(t, "\n")
	end
	local function rq2()
		local d, cf = pd(), md("Data", "Config", "RaidConfig")
		local r, nw, wu = d and d.Raid or {}, workspace:GetServerTimeNow(), md("Shared", "Lib", "raidWindow").Used
		local rw = wu(r.RewardWindowStart or 0, r.RewardCount or 0, nw, cf.WindowSeconds)
		local ex = wu(r.ExchangeWindowStart or 0, r.ExchangeCount or 0, nw, cf.WindowSeconds)
		local ru = wu(r.RunWindowStart or 0, r.RunCount or 0, nw, cf.WindowSeconds)
		local rl2, el2 = cf.RewardsPerWindow or 3, cf.ExchangesPerWindow or 4
		local tkn = md("Shared", "getItemCount")(d, cf.TicketId)
		local vn = lgv.v
		local l1 = `{vn and "Thưởng Raid" or "Raid Rewards"}: {math.floor(rw)} / {rl2}{rw >= rl2 and (vn and " - Đã Đủ" or " - Limit Reached") or ""}`
		if lb and rw >= rl2 then l1 = `<font color="#78C882">{l1}</font>` end
		return table.concat({
			l1,
			`{vn and "Đổi Vé" or "Ticket Exchanges"}: {math.floor(ex)} / {el2}`,
			`{vn and "Số Lần Chạy" or "Runs"}: {math.floor(ru)}`,
			`{vn and "Vé Hiện Có" or "Tickets Owned"}: {tkn}`,
		}, "\n")
	end
	local function rt2()
		local gk = L.Flags.gk
		local RS, cfg, cn = game:GetService("ReplicatedStorage"), nil, nil
		if gm[gk] then
			cfg, cn = md("Data", "Config", "CrateConfig").GetCrate(gm[gk]), "CrateConfig"
		else
			local want = gk == "Aura" and "aura" or gk == "Unit" and "unit" or "skill"
			for _, m in RS.Data.Config:GetChildren() do
				local n = m.Name:lower()
				if not cfg and m:IsA("ModuleScript") and n:find("gacha") and n:find(want) then
					local ok2, t = pcall(require, m)
					if ok2 and type(t) == "table" then cfg, cn = t, m.Name end
				end
			end
		end
		local out = {}
		local function scan(v, path, depth)
			if #out >= 30 then return end
			local ks = {}
			for k2 in pairs(v) do ks[#ks + 1] = k2 end
			table.sort(ks, function(a, b) return tostring(a) < tostring(b) end)
			for _, k2 in ks do
				local x = v[k2]
				if type(x) == "table" then
					if depth > 0 then scan(x, `{path}{k2}.`, depth - 1) end
				elseif type(x) == "number" or type(x) == "string" then
					local kl = tostring(k2):lower()
					if #out < 30 and (kl:find("rate") or kl:find("chance") or kl:find("weight") or kl:find("prob") or kl:find("pity") or kl:find("odds") or kl:find("guarantee")) then
						out[#out + 1] = `{path}{k2} = {x}`
					end
				end
			end
		end
		if cfg then scan(cfg, "", 3) end
		if #out == 0 then return `{gk}: no rate fields found in game config ({cn or "no config"})` end
		return `{gk} ({cn})\n` .. table.concat(out, "\n")
	end
	local function gh2()
		local hh, cnt, tot = rv.rollHist(), {}, 0
		for _, e in hh do
			tot += 1
			cnt[e[4]] = (cnt[e[4]] or 0) + 1
		end
		local parts = {}
		for _, rn in {"Divine", "Mythical", "Legendary", "Epic", "Rare", "Uncommon", "Common"} do
			if cnt[rn] then parts[#parts + 1] = `{rn} {cnt[rn]}` end
		end
		local lines = {`Total {tot}{#parts > 0 and " | " .. table.concat(parts, " | ") or ""}`}
		for i = #hh, math.max(#hh - 11, 1), -1 do
			local e = hh[i]
			lines[#lines + 1] = `{e[1]} {e[2]}: {e[3]} ({e[4]})`
		end
		return table.concat(lines, "\n")
	end
	local function bd()
		local seen, ids = {}, {}
		for _, pool in md("Data", "Catalog", "Boss").Pools do
			for _, e in pool do
				if type(e) == "table" and e.id and not seen[e.id] then seen[e.id] = true ids[#ids + 1] = e.id end
			end
		end
		for id in (pd() or {}).BossRewards or {} do
			if not seen[id] then seen[id] = true ids[#ids + 1] = id end
		end
		table.sort(ids)
		local t, done = {}, 0
		for _, id in ids do
			local full, used = rv.bossFull(id)
			if full then done += 1 end
			local x = `{ze(id)}: {math.floor(used or 0)} / 3{full and (lgv.v and " - Đã Đủ" or " - Limit Reached") or ""}`
			table.insert(t, (lb and full) and `<font color="#78C882">{x}</font>` or x)
		end
		local head = lgv.v and `Boss Đã Đủ Hôm Nay: {done} / {#ids}` or `Bosses Done Today: {done} / {#ids}`
		table.insert(t, 1, lb and `<b>{head}</b>` or head)
		return table.concat(t, "\n")
	end
	-- (v1.42.0) Mỗi dòng Status chạy độc lập: một hàm treo không chặn các dòng còn lại
	local updBusy = {}
	local function upd(fn, apply, label, ...)
		local args = table.pack(...)
		task.spawn(function()
			while ge.__FmQ == tk do
				local done, ok, r
				if not updBusy[label] then
				updBusy[label] = true
				task.spawn(function()
					ok, r = cx(fn, table.unpack(args, 1, args.n))
					done = true
					updBusy[label] = nil
				end)
				end
				local t0 = os.clock()
				while not done and os.clock() - t0 < 5 do task.wait(0.1) end
				if not done then
					label:Set("Timed out (5s) - see log")
				elseif ok then
					local oka, erra = pcall(apply, r)
					if not oka then label:Set(`Error: {tostring(erra):sub(1, 160)}`) end
				else
					label:Set(`Error: {tostring(r):sub(1, 160)}`)
				end
				task.wait(2)
			end
		end)
	end
	upd(dt, function(r)
		if not r then return end
		local t = {r[1] and `Next Island: {r[1]}{r[3] and " (Accepted)" or ""}` or "All Islands Unlocked"}
		if lb then t[1] = `<b>{t[1]}</b>` end
		for _, v in r[2] or {} do
			local x = `{v[1]}: {nf(v[2])} / {nf(v[3])}`
			local hn = v[4] and (lb and ` <font color="#96938C">- {v[4]}</font>` or ` - {v[4]}`) or ""
			table.insert(t, (lb and `<font color="#{v[2] >= v[3] and "78C882" or "D66A5E"}">{x}</font>` or x) .. hn)
		end
		U.iql:Set(table.concat(t, "\n"))
	end, U.iql)
	upd(rd, function(r2) rql:Set(rs(r2, rb)) end, rql, "qs")
	upd(rd, function(r5) sql:Set(rs(r5, klb, "Skill")) end, sql, "ks")
	upd(yd, function(r4) if r4 then yql:Set(yr(r4, ylb)) end end, yql)
	upd(bd, function(r7) if r7 then fql.b:Set(r7) end end, fql.b)
	upd(rq2, function(r8) if r8 then fql.r:Set(r8) end end, fql.r)
	upd(rt2, function(r9) if r9 then fql.gr:Set(r9) end end, fql.gr)
	upd(gh2, function(r10) if r10 then fql.gh:Set(r10) end end, fql.gh)
	upd(function()
		local d, ct = pd(), md("Data", "Catalog")
		local tot, n, byR, top = 0, 0, {}, {}
		for _, x in (d.Inventory or {}).Fishes or {} do
			local fi = ct.Fish.GetById(x.fishId)
			local v = fi and (fi.price or fi.value or fi.sellPrice or fi.basePrice) or 0
			if type(v) ~= "number" then v = 0 end
			tot += v n += 1
			local r = fi and fi.rarity or "?"
			byR[r] = (byR[r] or 0) + 1
			table.insert(top, {v, fi and fi.name or x.fishId})
		end
		table.sort(top, function(a, b) return a[1] > b[1] end)
		local parts = {}
		for r, c in byR do table.insert(parts, `{r} x{c}`) end
		table.sort(parts)
		local tt = {}
		for i = 1, math.min(3, #top) do table.insert(tt, `{top[i][2]} ({top[i][1]})`) end
		return `Fish: {n} | Est. Value: {tot}\n{table.concat(parts, " | ")}\nTop: {#tt > 0 and table.concat(tt, ", ") or "-"}`
	end, function(r) if r then fql.bag:Set(r) end end, fql.bag)
	upd(function()
		local isl = ""
		pcall(function() isl = ic() end)
		local Hk = getgenv().__FmHook or {}
		local act = Hk.last and Hk.last:sub(1, 90) or "(no activity yet)"
		local ago = Hk.lastAt and math.max(0, math.floor(os.clock() - Hk.lastAt)) or 0
		local st = (Hk.status and Hk.status(false) or ""):gsub("%*%*", "")
		return `Island: {isl ~= "" and isl or "Sea"}\nLast activity ({ago}s ago): {act}\n{st}`
	end, function(r) if r then fql.idle:Set(r) end end, fql.idle)
	upd(function()
		-- (v1.44.0) Số lượt roll hiện tại / mốc pity của game
		local d = pd() or {}
		local RS = game:GetService("ReplicatedStorage")
		local function cfgPity(want)
			local found = {}
			pcall(function()
				for _, m in RS.Data.Config:GetChildren() do
					local n = m.Name:lower()
					if m:IsA("ModuleScript") and n:find("gacha") and n:find(want) then
						local ok2, t = pcall(require, m)
						if ok2 and type(t) == "table" then
							local function scan(v, path, depth)
								for k2, x in v do
									if type(x) == "table" then
										if depth > 0 then scan(x, `{path}{k2}.`, depth - 1) end
									elseif type(x) == "number" and tostring(k2):lower():find("pity") then
										found[#found + 1] = `{path}{k2}={x}`
									end
								end
							end
							scan(t, "", 3)
						end
					end
				end
			end)
			return found
		end
		local out = {}
		for _, g in {{"Aura", d.AuraGacha, "aura"}, {"Skill", d.SkillGacha, "skill"}, {"Crate", d.CrateGacha, "crate"}} do
			local gd = type(g[2]) == "table" and g[2] or {}
			local pp = type(gd.Pity) == "table" and gd.Pity or {}
			local parts = {}
			for k, v in pp do
				if type(v) == "table" then
					local sub = {}
					for k2, v2 in v do if type(v2) ~= "table" then table.insert(sub, `{tostring(k2)}={tostring(v2)}`) end end
					table.sort(sub)
					table.insert(parts, `{tostring(k)}: {table.concat(sub, ", ")}`)
				else
					table.insert(parts, `{tostring(k)}={tostring(v)}`)
				end
			end
			table.sort(parts)
			local cp = cfgPity(g[3])
			table.insert(out, `{g[1]} Rolls/Pity: Credits={tostring(gd.Credits)} | Current {table.concat(parts, " | ")} | Game Pity { #cp > 0 and table.concat(cp, ", ") or "(not in config)"}`)
		end
		return table.concat(out, "\n")
	end, function(r) if r then fql.pity:Set(r) end end, fql.pity)
end

task.spawn(U.iq)
