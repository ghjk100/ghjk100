-- Lightning Fork (client-side only), derived from Weapon Preview v6.42 (Karinderya, place 116497287371701).
-- Each run clones the fork from ReplicatedStorage.Models.Weapons into your backpack (and again after a respawn). It is not equipped for you; there is no menu.
-- The fork keeps its inspect/transform, colour cycle, throw thunder, T travel and triple-jump flight (G toggles), synced to other script users. The server never gets this tool.
-- Top1Bat (real, held): swings play emote 75981039646929 segment tuned to the stock swing timing; while standing still, emote 124086078507690 (kneel) plays randomly once in a while (bundle 31261514737780 Idle1 is the default standing idle); bundle 153765526151 (Heavy Sword) supplies walk/run/climb/jump/fall while holding it. All played on your own Animator so EVERY player sees them (see "Top1Bat swing" block near the end). golden bat shine plus FX/SFX for the swing are script-users only (created locally per client, never replicated). Hitting a runaway NPC (IsRunaway in ClientNPCs, same box the game uses) with the bat plays rbxassetid://122606974402688 at the NPC and flings it far with a ragdoll tumble -- every script user sees and hears it (each client replays it itself), see the "runaway fling" block at the bat swing code; knobs on BatSwing.Fling* (shared with VIPPan). Hitting a runaway with the real VIPPan -- Transformed or not -- does the same fling, but VIPPan keeps its OWN default Hit sound untouched on the swinger's side (no bonk added there, stock clang never muted; local launch silent). Other script users replaying the fling hear pan's own clang at the NPC, synced with the flight (both forms -- same Handle.Hit) (VIPPan uses the same stock swing 76610074501575 / Hit marker / 8x6x10 box, only walk speed changes when Transformed): see the "VIPPan runaway fling" blocks; knobs on PanSwing.* (flight.PanSwing), flight speed knobs still on BatSwing.Fling*.
-- Re-running destroys the previous copy first. getgenv().WeaponPreview.Destroy() removes the fork and stops everything.
local env = getgenv()
if env.WeaponPreview and env.WeaponPreview.Destroy then pcall(env.WeaponPreview.Destroy) end
-- Kill stacked older copies of this file (only the newest is reachable via WeaponPreview.Destroy; deeper ones keep firing old FX/sounds).
-- No connection of this copy exists yet, so every executor-loaded handler from this file (source "=", linedefined >5000) belongs to a stacked copy. Game handlers and other scripts are untouched.
pcall(function()
	if not getconnections then return end
	local RSvc0 = game:GetService("RunService")
	local function killStacked(sig)
		for _, c in ipairs(getconnections(sig)) do
			local ok, info = pcall(function() return debug.getinfo(c.Function) end)
			if ok and info and info.source == "=" and (info.linedefined or 0) > 5000 then
				c:Disconnect()
			end
		end
	end
	killStacked(RSvc0.PreSimulation)
	killStacked(RSvc0.Heartbeat)
	killStacked(RSvc0.Stepped)
end)

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local lp = Players.LocalPlayer

local PREVIEW_ATTR, KEY_ATTR = "WP_Preview", "WP_Key"

local conns = {}
local destroyed = false
local api
local flight = {} -- the Sailor flight block fills this in; declared up here so the inspect code can ask whether the player is flying
local function connect(signal, fn)
	local c = signal:Connect(fn)
	conns[#conns + 1] = c
	return c
end

-- ===== helpers =====
local function humanoid()
	local c = lp.Character
	return c and c:FindFirstChildOfClass("Humanoid")
end
local function backpack() return lp:FindFirstChildOfClass("Backpack") end

local okCfg, weaponConfig = pcall(function() return require(RS.Modules.MeleeWeaponConfig) end)
if not okCfg or type(weaponConfig) ~= "table" then weaponConfig = {} end

local function heldPreview()
	local c = lp.Character
	if not c then return nil end
	for _, t in ipairs(c:GetChildren()) do
		if t:IsA("Tool") and t:GetAttribute(PREVIEW_ATTR) then return t end
	end
	return nil
end

local function realTool(name)
	for _, c in ipairs({ backpack(), lp.Character }) do
		if c then
			local t = c:FindFirstChild(name)
			if t and t:IsA("Tool") and not t:GetAttribute(PREVIEW_ATTR) then return t end
		end
	end
	return nil
end

local okTW, throwCfg = pcall(function() return require(RS.Modules.ThrowWeaponConfig) end)
local throwByTool = {}
if okTW and type(throwCfg) == "table" then
	for _, c in pairs(throwCfg) do
		if type(c) == "table" and c.toolName then throwByTool[c.toolName] = c end
	end
end
local function inspectIdOf(name)
	local m, t = weaponConfig[name], throwByTool[name]
	return (m and m.inspectAnimationId) or (t and t.inspectAnimationId)
end
-- Transform look. The server normally flips Transformed and swaps the grips; for a client-only
-- preview this does it locally, driven by MeleeWeaponConfig.transformedSwap.
local function resolvePath(tool, path)
	local cur = tool
	for _, n in ipairs(path) do
		cur = cur and cur:FindFirstChild(n)
	end
	return cur
end
local groupDecalT = setmetatable({}, { __mode = "k" }) -- decal/texture -> its own Transparency before it was hidden
local groupPartT = setmetatable({}, { __mode = "k" }) -- part -> its own Transparency before it was hidden (glow shells and hitboxes are not always 0)
local groupWasOn = setmetatable({}, { __mode = "k" }) -- effect -> true when this code switched it off
local function setGroupVisible(model, visible)
	if not model then return end
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			if visible then
				local o = groupPartT[d]
				if o ~= nil then d.Transparency = o groupPartT[d] = nil else d.Transparency = 0 end
			else
				if groupPartT[d] == nil then groupPartT[d] = d.Transparency < 1 and d.Transparency or 0 end -- already 1 = hidden by the game: show it at 0 later, as before
				d.Transparency = 1
			end
		elseif d:IsA("Decal") or d:IsA("Texture") then -- these stay drawn on a Transparency 1 part, which is the "peeking" texture
			if visible then
				local o = groupDecalT[d]
				if o ~= nil then d.Transparency = o groupDecalT[d] = nil end
			else
				if groupDecalT[d] == nil then groupDecalT[d] = d.Transparency end
				d.Transparency = 1
			end
		elseif d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Light") or d:IsA("Fire") or d:IsA("Smoke") or d:IsA("Sparkles") or d:IsA("Highlight") then
			if visible then
				if groupWasOn[d] then d.Enabled = true groupWasOn[d] = nil end
			else
				if d.Enabled then
					groupWasOn[d] = true
					d.Enabled = false
				end
				if d:IsA("ParticleEmitter") or d:IsA("Trail") then pcall(d.Clear, d) end -- particles/trail segments already drawn (or Emit()ed by a game script) would still show
			end
		end
	end
end
local function formSwap(tool)
	local cfg = weaponConfig[tool.Name]
	return cfg and cfg.transformedSwap or nil
end
local function applyForm(tool, transformed)
	local swap = formSwap(tool)
	if not swap then return false end
	setGroupVisible(tool:FindFirstChild(swap.hide), not transformed)
	setGroupVisible(tool:FindFirstChild(swap.show), transformed)
	for _, path in ipairs(swap.hideEffects or {}) do
		local e = resolvePath(tool, path)
		if e and (e:IsA("ParticleEmitter") or e:IsA("Trail")) then e.Enabled = not transformed end
	end
	tool:SetAttribute("Transformed", transformed)
	return true
end

-- ===== what the server does for real tools, redone locally for previews =====
-- On unequip the real tool cycles its colour (MeleeWeaponConfig.colorCycle) and goes back to swing form.
-- Y plays the inspect animation and the form turns to throw after TRANSFORM_DELAY seconds.
-- The colour mapping (BrickColor name -> parts, emitters, trails) is a best reconstruction, not read from the server.
local TRANSFORM_DELAY = 5.0 -- measured on a real LightningFork: Transformed turned true ~5.0s after the inspect animation started
local previewState = setmetatable({}, { __mode = "k" })
local colorIndex = {}

local function collectColorTargets(tool, cc)
	local t = { parts = {}, emitters = {}, trails = {} }
	local function addTrails(inst)
		if inst:IsA("Trail") then t.trails[#t.trails + 1] = { inst, inst.Color } end
		for _, d in ipairs(inst:GetDescendants()) do
			if d:IsA("Trail") then t.trails[#t.trails + 1] = { d, d.Color } end
		end
	end
	for _, path in ipairs(cc.Parts or {}) do
		local inst = resolvePath(tool, path)
		if inst then
			if inst:IsA("BasePart") then t.parts[#t.parts + 1] = { inst, inst.Color } end
			for _, d in ipairs(inst:GetDescendants()) do
				if d:IsA("BasePart") then t.parts[#t.parts + 1] = { d, d.Color } end
			end
		end
	end
	for _, path in ipairs(cc.Emitters or {}) do
		local e = resolvePath(tool, path)
		if e and e:IsA("ParticleEmitter") then t.emitters[#t.emitters + 1] = { e, e.Color } end
	end
	for _, path in ipairs(cc.Trails or {}) do
		local inst = resolvePath(tool, path)
		if inst then addTrails(inst) end
	end
	return t
end

-- glow match. Additive glow (LightEmission) of a bright colour (yellow, green, white, pink) is far stronger than the game's own blue, so every
-- non-blue colour looked blown out next to blue. glowTone scales a colour so its brightness matches the reference blue; the hue is kept. Blue itself is unchanged.
local GLOW = {
	Match = true, -- false = the old flat colours
	RefColor = Color3.fromRGB(43, 135, 255), -- the game's own Lightning Fork blue = the reference look (uncalibrated by eye: tune Strength)
	Strength = 1, -- 0 = no matching, 1 = full match to the reference brightness
	FullSat = 0.5, -- colours with at least this saturation get the full brightness match; less saturated ones (white, pale) get proportionally less
	MinScale = 0.6, -- a colour is never dimmed below this fraction of its own brightness
	YellowFull = true, -- yellow/amber hues are not dimmed by the brightness match
	DarkBoost = 1.3, -- darkest colours (red, purple) are brightened at most this much, never past full channel
	AuraLightScale = 0.5, -- flight body light brightness
	AuraRangeScale = 0.75, -- flight body light range
}
local function lumaOf(c) return 0.2126 * c.R + 0.7152 * c.G + 0.0722 * c.B end
local function glowTone(c)
	if typeof(c) ~= "Color3" or not GLOW.Match then return c end
	local y, yr = lumaOf(c), lumaOf(GLOW.RefColor)
	if y < 0.02 then return c end
	local k = math.min(yr / y, GLOW.DarkBoost)
	local _, sat = c:ToHSV()
	-- white and pale colours (no saturation) keep their full glow; only saturated bright colours are pulled down to the blue's brightness
	k = 1 + (k - 1) * math.clamp(GLOW.Strength, 0, 1) * math.clamp(sat / GLOW.FullSat, 0, 1)
	local hue = c:ToHSV()
	if GLOW.YellowFull and hue >= 0.11 and hue <= 0.22 then k = 1 end -- yellow keeps its full colour: the brightness match turned it into a dim olive that read as "no glow" on the Transformed form
	k = math.max(k, GLOW.MinScale)
	k = math.min(k, 1 / math.max(c.R, c.G, c.B, 0.001))
	return Color3.new(c.R * k, c.G * k, c.B * k)
end

local function applyColor(st, idx)
	local name = st.cc.Colors[idx]
	if not name then return end
	local color = name ~= "Original" and BrickColor.new(name).Color or nil
	-- the game's ThrowWeapon reads this attribute for the thrown projectile, the impact strike and the held tint (the server sets it on real tools)
	if st.tool then st.tool:SetAttribute("WeaponColor", color) end
	local gc = color and glowTone(color) or nil -- glowing things get the brightness-matched colour; plain (non-Neon) parts keep the real colour
	for _, p in ipairs(st.t.parts) do
		p[1].Color = color and ((p[1].Material == Enum.Material.Neon) and gc or color) or p[2]
	end
	for _, e in ipairs(st.t.emitters) do e[1].Color = gc and ColorSequence.new(gc) or e[2] end
	for _, tr in ipairs(st.t.trails) do tr[1].Color = gc and ColorSequence.new(gc) or tr[2] end
end

-- ===== server emulation =====
-- The real server sets tool attributes (Inspecting, Transformed, TwirlAt, FormAt, Form), clones effect templates from ReplicatedStorage.Effects onto the character and tweens the grips; none of that reaches a client-only preview, so it is redone here.
-- Timings confirmed on real owned tools: CandyCane (TwirlAt at Y, Transformed 1.2s later, false on unequip) and FinalTrident (Inspecting at once, grip shrinks/regrows in neon, Circle on HumanoidRootPart ~5.2s, Sungay on Head and Transformed ~5.5s, Inspecting false at animation end). Sailor Spatula and CandyGun paths are reconstructed from the configs, not measured.
local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local SERVER_LAG = 0.12 -- measured: server effects land ~0.1s after the config time
local function gfxMode() return lp:GetAttribute("GraphicsMode") end

local function softRemove(inst)
	if not inst or not inst.Parent then return end
	local life = 0
	for _, d in ipairs(inst:GetDescendants()) do
		if d:IsA("ParticleEmitter") then
			d.Enabled = false
			life = math.max(life, d.Lifetime.Max)
		end
	end
	Debris:AddItem(inst, life + 0.5)
end

local function clearFx(st, tag)
	for i = #st.fx, 1, -1 do
		local f = st.fx[i]
		if tag == nil or f.tag == tag then
			softRemove(f.inst)
			table.remove(st.fx, i)
		end
	end
end

local function weaponColorOf(tool)
	local c = tool:GetAttribute("WeaponColor")
	return typeof(c) == "Color3" and c or nil
end

-- clones Effects[tpl][name] onto the character the way the template says (AttachTo, AttachOffset, SnapToGround, EmitCount, EmitDelay, EmitDuration)
local function spawnFx(st, tpl, name, tag, burst)
	local mode = gfxMode()
	if mode == "Ultra Low" then return nil end
	local folder = RS:FindFirstChild("Effects") and RS.Effects:FindFirstChild(tpl)
	local src = folder and folder:FindFirstChild(name)
	local char = lp.Character
	if not (src and char) then return nil end
	local inst = src:Clone()
	local at = inst:GetAttribute("AttachTo")
	local host = (type(at) == "string" and char:FindFirstChild(at)) or char:FindFirstChild("HumanoidRootPart")
	if not (host and host:IsA("BasePart")) then inst:Destroy() return nil end
	if mode == "Low" then
		for _, d in ipairs(inst:GetDescendants()) do
			if d:IsA("ParticleEmitter") then
				if d:GetAttribute("RemoveOnLow") then d:Destroy()
				elseif d:GetAttribute("DisableOnLow") then d.Enabled = false end
			end
		end
	end
	local color = weaponColorOf(st.tool)
	if color then color = glowTone(color) end
	if color and st.cc and table.find(st.cc.Effects or {}, name) then
		for _, d in ipairs(inst:GetDescendants()) do
			if d:IsA("ParticleEmitter") then
				if d:GetAttribute("NoTint") ~= true then
					d.Color = ColorSequence.new(color)
				end
			end
		end
	end
	if inst:IsA("Attachment") then
		if inst:GetAttribute("SnapToGround") then
			local rp = RaycastParams.new()
			rp.FilterType = Enum.RaycastFilterType.Exclude
			rp.FilterDescendantsInstances = { char }
			local hit = Workspace:Raycast(host.Position, Vector3.new(0, -12, 0), rp)
			if hit then
				local cf = inst.CFrame
				inst.CFrame = CFrame.new(0, hit.Position.Y - host.Position.Y + 0.05, 0) * (cf - cf.Position)
			end
		end
		inst.Parent = host
	elseif inst:IsA("Model") then
		inst.Parent = char
		for _, p in ipairs(inst:GetDescendants()) do
			if p:IsA("BasePart") then
				p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, false, true
				local off = p:GetAttribute("AttachOffset")
				if typeof(off) == "CFrame" then
					p.CFrame = host.CFrame * off
					local w = Instance.new("Weld")
					w.Part0, w.Part1, w.C0 = host, p, off
					w.Parent = p
				end
			end
		end
	else
		inst:Destroy()
		return nil
	end
	local life = 0
	for _, d in ipairs(inst:GetDescendants()) do
		if d:IsA("ParticleEmitter") then
			life = math.max(life, d.Lifetime.Max)
			local count = tonumber(d:GetAttribute("EmitCount"))
			if count then
				local delay = tonumber(d:GetAttribute("EmitDelay")) or 0
				local dur = d:GetAttribute("EmitDuration")
				task.delay(delay, function()
					if d.Parent then
						d:Emit(mode == "Low" and math.max(1, math.ceil(count / 2)) or count)
						if dur ~= nil then
							if dur == 0 then d.Enabled = false
							else task.delay(dur, function() if d.Parent then d.Enabled = false end end) end
						end
					end
				end)
			end
		elseif d:IsA("Sound") then
			d:Play()
		end
	end
	st.fx[#st.fx + 1] = { inst = inst, tag = tag }
	if burst then task.delay(math.max(2.5, life) + 0.5, softRemove, inst) end
	return inst
end

-- grip tint / shrink-regrow intro (MeleeWeaponConfig.inspectSwap.intro)
local function restoreIntro(st)
	if st.introTweens then
		for _, t in ipairs(st.introTweens) do t:Cancel() end
		st.introTweens = nil
	end
	if st.introSnap then
		for _, e in ipairs(st.introSnap) do
			if e.p.Parent then e.p.Color, e.p.Material, e.p.Size = e.Color, e.Material, e.Size end
		end
		st.introSnap = nil
	end
end
local NO_INTRO_GLOW = { LightningFork = true } -- the neon colour flash of the intro is the glow that must only exist on the Transformed form
local function playIntro(tool, st, token, gripName, intro)
	local model = tool:FindFirstChild(gripName)
	if not model then return end
	restoreIntro(st)
	local list = {}
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then list[#list + 1] = { p = d, Color = d.Color, Material = d.Material, Size = d.Size } end
	end
	if #list == 0 then return end
	st.introSnap, st.introTweens = list, {}
	local secs = intro.Seconds or 0.3
	for _, e in ipairs(list) do
		if not NO_INTRO_GLOW[tool.Name] then
			local wc = weaponColorOf(tool) -- the intro flash is pink in the config; follow the weapon colour so no pink slips in right after Y
			if wc then e.p.Color = wc elseif intro.Color then e.p.Color = intro.Color end
			e.p.Material = Enum.Material.Neon
		end
		if intro.Regrow then
			local tw = TweenService:Create(e.p, TweenInfo.new(secs, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = e.Size * 0.02 })
			st.introTweens[#st.introTweens + 1] = tw
			tw:Play()
		end
	end
	task.spawn(function()
		task.wait(secs)
		if st.token ~= token or not st.introSnap then return end
		if intro.Regrow then
			for _, e in ipairs(list) do
				local tw = TweenService:Create(e.p, TweenInfo.new(secs * 1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = e.Size })
				st.introTweens[#st.introTweens + 1] = tw
				tw:Play()
			end
			task.wait(secs * 1.2 + 0.05)
		end
		if st.token == token then restoreIntro(st) end
	end)
end

-- any other loose (unwelded, unjointed) part group of a tool (Rambo's Handle2/Rambo2,...) would fall out of the world the same way: weld it to the Handle where it was authored
local function parkLoose(tool, cfg)
	local main = tool:FindFirstChild("Handle")
	if not (main and main:IsA("BasePart")) then return end
	local link, parts = {}, {}
	local function find(x)
		while link[x] ~= x do link[x] = link[link[x]] x = link[x] end
		return x
	end
	for _, d in ipairs(tool:GetDescendants()) do
		if d:IsA("BasePart") then link[d] = d parts[#parts + 1] = d end
	end
	for _, d in ipairs(tool:GetDescendants()) do
		if d:IsA("JointInstance") or d:IsA("WeldConstraint") then
			local a, b = d.Part0, d.Part1
			if a and b and link[a] and link[b] then link[find(a)] = find(b) end
		end
	end
	local mroot = find(main)
	local dh = cfg and cfg.dualHand and tool:FindFirstChild(cfg.dualHand.handle)
	local skip = dh and link[dh] and find(dh) or nil
	local done = {}
	for _, p in ipairs(parts) do
		local r = find(p)
		if r ~= mroot and r ~= skip and not done[r] then
			done[r] = true
			local pick
			for _, q in ipairs(parts) do
				if find(q) == r then
					q.CanCollide, q.CanTouch, q.CanQuery, q.Massless = false, false, false, true
					if not pick and q.Parent == tool then pick = q end
				end
			end
			pick = pick or p
			local w = Instance.new("Weld")
			w.Name = "WPPark"
			w.Part0, w.Part1 = main, pick
			w.C0 = main.CFrame:Inverse() * pick.CFrame
			w.Parent = pick
		end
	end
end
-- the transformed state: persistent effects + Transformed attribute (+ Fork body swap)
local function becomeTransformed(tool, st, cfg)
	clearFx(st, "transformed")
	local ie = cfg.inspectEffects
	local list = ie and (ie.AfterHighlight or ie.AfterEndBurst)
	if list and ie.Template then
		for _, n in ipairs(list) do spawnFx(st, ie.Template, n, "transformed", false) end
	end
	if cfg.transformedSwap then applyForm(tool, true) else tool:SetAttribute("Transformed", true) end
end
local function dropTransformed(tool, st, cfg)
	clearFx(st, "transformed")
	if cfg.transformedSwap then applyForm(tool, false) else tool:SetAttribute("Transformed", false) end
end

local RunService = game:GetService("RunService")
local function resetEmu(tool, st, cfg)
	if st.inspectCleanup then st.inspectCleanup(false) end
	restoreIntro(st)
	clearFx(st)
	if cfg and cfg.transformedSwap then applyForm(tool, false) end
	if tool:GetAttribute("Transformed") ~= nil then tool:SetAttribute("Transformed", false) end
end

local formGuardId = 0
local function emuInit(tool, st, cfg)
	if cfg and (cfg.inspectEffects or cfg.inspectSwap or cfg.transformedSwap) then
		tool:SetAttribute("Transformed", false)
		tool:SetAttribute("Inspecting", false)
	end
	parkLoose(tool, cfg)
	do -- whenever the tool is not Transformed (the first second of the inspect included), its transformed form stays hidden, re-applied right before every frame is drawn
		local swap, isw = cfg and cfg.transformedSwap, cfg and cfg.inspectSwap
		if swap and swap.show and not (isw and (isw.show == swap.show or isw.hide == swap.show)) then
			formGuardId += 1
			local bindName = "WP_FormGuard_" .. formGuardId
			pcall(function()
				RunService:BindToRenderStep(bindName, Enum.RenderPriority.Last.Value + 1, function()
					if not tool.Parent or tool:GetAttribute("Transformed") == true then return end
					setGroupVisible(tool:FindFirstChild(swap.show), false)
				end)
			end)
			tool.Destroying:Connect(function() pcall(function() RunService:UnbindFromRenderStep(bindName) end) end)
		end
	end
	tool.Destroying:Connect(function() clearFx(st) end)
end

-- inspect: Y plays the inspect animation (the game's own code); this does what the server does around it
local function runInspect(held, st, cfg, track)
	if st.inspectCleanup then st.inspectCleanup(false) end
	st.token += 1
	local token = st.token
	local t0 = os.clock()
	local ie, isw = cfg.inspectEffects, cfg.inspectSwap
	local wasT = held:GetAttribute("Transformed") == true
	local ended, transformedDone = false, false
	local conns = {}
	local hasTransform = cfg.transformedSwap ~= nil or (ie ~= nil and (ie.EndBurstAt ~= nil or ie.AfterHighlight ~= nil))

	local function after(t, fn)
		task.delay(t, function()
			if not ended and st.token == token and held.Parent == lp.Character then fn() end
		end)
	end
	local function doTransform()
		transformedDone = true
		becomeTransformed(held, st, cfg)
	end
	-- until the transform moment, keep the transformed form hidden every frame, so nothing (the game's own scripts included)
	-- can show a piece of it in the middle of the inspect animation
	do
		local swap = cfg.transformedSwap
		if swap and swap.show and not (isw and (isw.show == swap.show or isw.hide == swap.show)) then
			local hideFn = function()
				if ended or transformedDone or st.token ~= token then return end
				setGroupVisible(held:FindFirstChild(swap.show), false)
			end
			local bindName = "WP_HideForm_" .. tostring(token)
			hideFn()
			conns[#conns + 1] = RunService.Heartbeat:Connect(hideFn)
			pcall(function() RunService:BindToRenderStep(bindName, Enum.RenderPriority.Last.Value + 1, hideFn) end) -- last thing before the frame is drawn
			conns[#conns + 1] = { Disconnect = function() pcall(function() RunService:UnbindFromRenderStep(bindName) end) end }
		end
	end

	local function endInspect(cancelled)
		if ended then return end
		ended = true
		st.token += 1
		if st.inspectCleanup == endInspect then st.inspectCleanup = nil end
		for _, c in ipairs(conns) do c:Disconnect() end
		if st.highlight then st.highlight:Destroy() st.highlight = nil end
		restoreIntro(st)
		clearFx(st, "inspect")
		if held.Parent then held:SetAttribute("Inspecting", false) end
		if cancelled and hasTransform and not transformedDone then
			if env.InspectCamera then env.InspectCamera.Stop() end
			if wasT then becomeTransformed(held, st, cfg) else dropTransformed(held, st, cfg) end
		end
	end
	st.inspectCleanup = endInspect

	held:SetAttribute("Inspecting", true)
	if env.InspectCamera and not (flight.IsFlying and flight.IsFlying()) then -- the inspect shot swings the camera, and the flight steers by the camera
		local dur = cfg.transformedSwap and (TRANSFORM_DELAY + 0.7) or math.clamp(track.Length / math.max(0.1, track.Speed) + 0.3, 3, 12)
		env.InspectCamera.Run(dur)
	end
	if wasT then dropTransformed(held, st, cfg) end

	-- intro on the grip that is in the hand
	if isw and isw.intro then playIntro(held, st, token, isw.hide or "RightGrip", isw.intro) end
	if ie and ie.AfterIntro and ie.Template then
		after((isw and isw.intro and isw.intro.Seconds or 0) + SERVER_LAG, function()
			for _, n in ipairs(ie.AfterIntro) do spawnFx(st, ie.Template, n, "inspect", false) end
		end)
	end
	-- the fork: end burst, then Transformed
	if ie and ie.EndBurstAt then
		after(ie.EndBurstAt + SERVER_LAG, function()
			for _, n in ipairs(ie.EndBurst or {}) do spawnFx(st, ie.Template, n, "burst", true) end
		end)
		after(ie.EndBurstAt + (ie.AfterEndBurstDelay or 0) + SERVER_LAG + 0.08, function()
			if track.IsPlaying then doTransform() end
		end)
	elseif cfg.transformedSwap then
		after(TRANSFORM_DELAY, function()
			if track.IsPlaying then doTransform() end
		end)
	end
	conns[#conns + 1] = track.Stopped:Connect(function() endInspect(true) end)
end

-- every other weapon: the server just raises Inspecting while the inspect animation plays, and the game's own ThrowWeapon
-- client code (juggle, emitters, charge, sound) reacts to that attribute
local function genericInspect(held, st, track)
	if st.inspectCleanup then st.inspectCleanup(false) end
	st.token += 1
	local token = st.token
	held:SetAttribute("Inspecting", true)
	local c
	c = track.Stopped:Connect(function()
		c:Disconnect()
		if st.token == token and held.Parent then held:SetAttribute("Inspecting", false) end
	end)
end

-- A Transformed fork inspects like every other weapon. A running inspect is never restarted: a duplicate inspect animation is stopped at once (below).
local function onInspectTrack(track)
	local held = heldPreview()
	local st = held and previewState[held]
	if not st then return end
	local anim = track.Animation
	if not anim then return end
	if held:GetAttribute("Inspecting") == true then -- an inspect that is already running is never interrupted or restarted: a second inspect animation (double tap on Y, or the touch Inspect button) is stopped at once
		local id0 = inspectIdOf(held.Name)
		if id0 ~= nil and anim.AnimationId:find(tostring(id0), 1, true) ~= nil then
			pcall(function() track:Stop(0) end)
			return
		end
	end
	local cfg = weaponConfig[held.Name]
	if cfg and cfg.inspectAnimationId and (cfg.transformedSwap or cfg.inspectSwap or cfg.inspectEffects)
		and anim.AnimationId:find(tostring(cfg.inspectAnimationId), 1, true) then
		runInspect(held, st, cfg, track)
		return
	end
	local id = inspectIdOf(held.Name)
	if id and anim.AnimationId:find(tostring(id), 1, true) then genericInspect(held, st, track) end
end

local function setupPreview(tool, label)
	local cfg = weaponConfig[tool.Name]
	local st = { token = 0, tool = tool, fx = {}, label = label }
	previewState[tool] = st
	emuInit(tool, st, cfg)
	if cfg and cfg.colorCycle and cfg.colorCycle.Colors then
		st.cc = cfg.colorCycle
		st.t = collectColorTargets(tool, cfg.colorCycle)
		st.idx = colorIndex[label] or 1
		applyColor(st, st.idx)
	end
	tool.Unequipped:Connect(function()
		st.token += 1
		tool:SetAttribute("Inspecting", false)
		if env.InspectCamera then env.InspectCamera.Stop() end
		resetEmu(tool, st, cfg)
		if st.cc then
			st.idx = st.idx % #st.cc.Colors + 1
			colorIndex[label] = st.idx
			applyColor(st, st.idx)
		end
	end)
end

local function watchAnimator(char)
	task.spawn(function()
		local hum = char:WaitForChild("Humanoid", 10)
		local animator = hum and (hum:FindFirstChildOfClass("Animator") or hum:WaitForChild("Animator", 5))
		if animator and not destroyed then connect(animator.AnimationPlayed, onInspectTrack) end
	end)
end

-- ===== inspect camera: swings to a front angle only while a weapon is being inspected, then hands the camera back =====
-- Shared by Weapon Preview and Weapon Skin through getgenv().InspectCamera. It only starts when the camera is in the normal
-- (Custom) mode, so it never fights a game cutscene or the Helper's wash/trash view, and it always gives the camera back.
do
	local old = env.InspectCamera
	if not (old and old.version == 3) then
		if old and old.Stop then pcall(old.Stop) end
		local RunSvc = game:GetService("RunService")
		local BIND, BLEND = "InspectCameraStep", 0.35
		-- cinematic framing: the player stays dead centre, shot from the front at a slight low angle, slowly pushing in while the camera drifts round
		local SHOT = { dist0 = 9.0, dist1 = 6.5, ang0 = math.rad(30), ang1 = math.rad(6), height = -0.4, aim = Vector3.new(0, 0.9, 0), fov = 52 }
		local state
		-- while the shot runs every other on-screen UI is hidden (client side only) and put back exactly as it was afterwards
		local StarterGui = game:GetService("StarterGui")
		local UI_SKIP = { TouchGui = true }
		local CORE_HIDE = { "Backpack", "Chat", "PlayerList", "Health", "EmotesMenu" }
		local ui
		local function hideGui(g)
			if ui and g:IsA("ScreenGui") and g.Enabled and not UI_SKIP[g.Name] and not g.Name:find("Cinematic", 1, true) then
				ui.guis[g] = true
				g.Enabled = false
			end
		end
		local function restoreUi()
			local u = ui
			if not u then return end
			ui = nil
			if u.conn then u.conn:Disconnect() end
			for g in pairs(u.guis) do
				if g.Parent then pcall(function() g.Enabled = true end) end
			end
			for t in pairs(u.core) do pcall(StarterGui.SetCoreGuiEnabled, StarterGui, t, true) end
		end
		local function hideUi()
			if ui then return end
			local pg = lp:FindFirstChildOfClass("PlayerGui")
			if not pg then return end
			local mine = { guis = {}, core = {} }
			ui = mine
			for _, g in ipairs(pg:GetChildren()) do pcall(hideGui, g) end
			if gethui then -- the preview window lives outside PlayerGui, hide it too
				local okH, h = pcall(gethui)
				if okH and h then
					for _, g in ipairs(h:GetChildren()) do
						if g.Name == "WeaponPreviewGui" then pcall(hideGui, g) end
					end
				end
			end
			mine.conn = pg.ChildAdded:Connect(function(g) pcall(hideGui, g) end)
			for _, name in ipairs(CORE_HIDE) do
				local t = Enum.CoreGuiType[name]
				local ok, on = pcall(StarterGui.GetCoreGuiEnabled, StarterGui, t)
				if ok and on then
					mine.core[t] = true
					pcall(StarterGui.SetCoreGuiEnabled, StarterGui, t, false)
				end
			end
			task.spawn(function() -- safety net: the interface always comes back, even if the shot ended without Stop
				while ui == mine do
					task.wait(0.5)
					if ui == mine and (not state or os.clock() - state.t0 > state.duration + 1.5) then restoreUi() end
				end
			end)
		end
		local function keepUiHidden() -- some UI scripts switch themselves back on: hold them off every frame
			if not ui then return end
			for g in pairs(ui.guis) do
				if g.Parent and g.Enabled then g.Enabled = false end
			end
		end
		local cameraApi = { version = 3, hideUi = true }
		function cameraApi.Stop(keepType)
			if not state then return end
			state = nil
			restoreUi()
			pcall(function() RunSvc:UnbindFromRenderStep(BIND) end)
			local cam = workspace.CurrentCamera
			if not keepType and cam and cam.CameraType == Enum.CameraType.Scriptable then cam.CameraType = Enum.CameraType.Custom end
			if cam and cameraApi.fov0 then cam.FieldOfView = cameraApi.fov0 end
		end
		local function step()
			local s = state
			local cam = workspace.CurrentCamera
			local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
			if not (s and cam and root) or cam.CameraType ~= Enum.CameraType.Scriptable then
				cameraApi.Stop(true) -- someone else took the camera, or the character is gone: let go without touching it
				return
			end
			local t = os.clock() - s.t0
			if t >= s.duration then cameraApi.Stop() return end
			keepUiHidden()
			local a = 1
			if t < BLEND then a = t / BLEND elseif t > s.duration - BLEND then a = (s.duration - t) / BLEND end
			a = math.clamp(a, 0, 1)
			a = a * a * (3 - 2 * a)
			local p = math.clamp(t / s.duration, 0, 1)
			p = p * p * (3 - 2 * p)
			local base = root.CFrame * CFrame.Angles(0, SHOT.ang0 + (SHOT.ang1 - SHOT.ang0) * p, 0)
			local aim = root.Position + SHOT.aim
			local pos = base:PointToWorldSpace(Vector3.new(0, SHOT.height, -(SHOT.dist0 + (SHOT.dist1 - SHOT.dist0) * p)))
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = { lp.Character }
			params.RespectCanCollide = true
			local hit = workspace:Raycast(aim, pos - aim, params)
			if hit then pos = aim + (hit.Position - aim) * 0.92 end -- stay in front of walls
			cam.CFrame = s.saved:Lerp(CFrame.lookAt(pos, aim), a)
			cam.FieldOfView = s.fov + (SHOT.fov - s.fov) * a
		end
		function cameraApi.Run(duration)
			if state then -- already inspecting: keep the angle and just extend it
				state.duration = (os.clock() - state.t0) + duration
				return true
			end
			local cam = workspace.CurrentCamera
			if not cam or cam.CameraType ~= Enum.CameraType.Custom or not (lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")) then return false end
			cameraApi.fov0 = cam.FieldOfView
			state = { t0 = os.clock(), duration = duration, saved = cam.CFrame, fov = cam.FieldOfView }
			cam.CameraType = Enum.CameraType.Scriptable
			RunSvc:BindToRenderStep(BIND, Enum.RenderPriority.Camera.Value + 1, step)
			if cameraApi.hideUi then pcall(hideUi) end
			return true
		end
		env.InspectCamera = cameraApi
	end
end

-- ===== the Lightning Fork preview =====
local FORK_NAME = "LightningFork"

local function findForkTemplate()
	local models = RS:FindFirstChild("Models")
	local weapons = models and models:FindFirstChild("Weapons")
	if not weapons then return nil end
	local folder = weapons:FindFirstChild(FORK_NAME)
	local direct = folder and folder:FindFirstChild(FORK_NAME)
	if direct and direct:IsA("Tool") then return direct end
	for _, d in ipairs(weapons:GetDescendants()) do
		if d:IsA("Tool") and d.Name == FORK_NAME then return d end
	end
	return nil
end

local function removePreviews(noWait)
	local hum = humanoid()
	if hum and heldPreview() then
		hum:UnequipTools()
		if not noWait then task.wait(0.2) end
	end
	for _, c in ipairs({ backpack(), lp.Character }) do
		if c then
			for _, t in ipairs(c:GetChildren()) do
				if t:IsA("Tool") and t:GetAttribute(PREVIEW_ATTR) then t:Destroy() end
			end
		end
	end
end

-- Puts a client-side Lightning Fork preview into the Backpack (not equipped). Nothing is added when a real LightningFork is already owned
-- or a preview already exists. Returns the preview tool, or nil when none was added.
local function givePreview()
	if destroyed then return nil end
	local bp = backpack()
	if not bp then return nil end
	if realTool(FORK_NAME) then return nil end
	for _, c in ipairs({ bp, lp.Character }) do
		if c then
			for _, t in ipairs(c:GetChildren()) do
				if t:IsA("Tool") and t:GetAttribute(PREVIEW_ATTR) and t:GetAttribute(KEY_ATTR) == FORK_NAME then return t end
			end
		end
	end
	local template = findForkTemplate()
	if not template then return nil end
	local clone = template:Clone()
	clone:SetAttribute(PREVIEW_ATTR, true)
	clone:SetAttribute(KEY_ATTR, FORK_NAME)
	applyForm(clone, false)
	setupPreview(clone, FORK_NAME)
	clone.Parent = bp
	return clone
end

-- ===== flight =====
-- Triple jump (jump, the game's double jump, then one more press in the air) while a Transformed tool from FK.ToolKeys is held starts free flight.
-- Client-side only; nothing is fired to the server. The pose is the avatar's own animations (Hover = idle, Glide = horizontal run), cross-faded by speed;
-- ids are read live (Config.Anim override, then the BundleAnimations pack, then the Animate script). Levitation is a hovering float plus a spring on vertical speed.
-- Keys: G toggle, W/A/S/D move (camera relative), Space ascend, LeftCtrl descend, LeftShift boost.
do
	if env.SailorWings and env.SailorWings.Destroy then pcall(env.SailorWings.Destroy) end
	pcall(function() RunService:UnbindFromRenderStep("SailorFlightVisual") end)
	local staleFx = Workspace:FindFirstChild("WP_SailorFlightFx")
	if staleFx then staleFx:Destroy() end
	local HttpService = game:GetService("HttpService")

	local FK = {
		ToolKeys = { LightningFork = true }, -- the only tool that can fly while Transformed
		AirJumpDelay = 0.2, -- same lockout as MeleeWeapon's double jump: no air jump in the first 0.2s of an airtime
		PressGap = 0.14, -- minimum time between the 2nd and 3rd press
		LaunchBoost = 58,
		-- feathers + trail: the game's own wing feathers get denser while flying and take the wings' live color; the white-to-pink ribbons are replaced by a feather stream
		FeatherRate = 26, -- per wing, feathers per second while flying (the game's own emitter does 3)
		FeatherBoostRate = 60, -- extra per second at full boost
		FeatherBurstMult = 3, -- takeoff feather bursts are this many times bigger
		FeatherSize = 0.4, -- studs while flying (the game's own is 0.25)
		FeatherTexture = "rbxassetid://14992689187", -- measured live on the game's WingPart "feather" emitter; used by the trail when no game feather is found
		WingColorFallback = Color3.fromRGB(244, 117, 255), -- measured live on the game's "Wing" particle (Wing Left / Wing right); used only when the wings are not found
		TrailRate = 16, -- feathers per second from each hand and foot while moving
		TrailSize = 0.35,
		Cruise = 48,
		BoostMultiplier = 1.9,
		AscendSpeed = 36,
		DescendSpeed = 46,
		Accel = 4.2,
		MaxClimb = 380, -- studs above the takeoff height
		FovKick = 14,
		LandRayLength = 4.5,
		GroundSkim = 0.25, -- studs above standing floor height to skim when flying at ground level without landing
		-- levitation bounce
		HoverBobHeight = 0.9, -- studs, amplitude of the up/down float while hovering
		HoverBobRate = 0.55, -- cycles per second
		HoverBobFadeSpeed = 14, -- the float fades out as the requested speed rises to this (studs/s)
		HoverSway = 0.035, -- radians of gentle side roll while hovering
		-- backwards uses the default hover/glide animation (same as the rest) and sways; left/right steering gets a fancy roll kick
		BackSway = 0.10, -- radians of side-to-side roll while flying backwards
		BackSwayRate = 0.85, -- cycles per second of that sway
		SteerRollKick = 0.30, -- one-off roll kick when a left/right key is first pressed
		SteerRollRate = 9, -- how fast the steering kick decays
		SteerAnimSpeed = 1.25, -- the glide animation plays this much faster while steering sideways
		-- boost animation: the "flying animation pack" (bundle 260979725792006). Its Run wrapper
		-- (asset 124864187997834) holds the playable Animation 92072463944520, which is what plays while
		-- boost is held; its playback speed follows the real boost so the motion matches the speed.
		BoostAnimSpeedMin = 1.0, -- playback speed the moment the boost starts (x the clip's own speed)
		BoostAnimSpeedMax = 1.9, -- playback speed at full boost: matches Cruise -> Cruise*BoostMultiplier
		BounceFrequency = 8, -- vertical spring, rad/s: higher is snappier
		BounceDamping = 0.55, -- 1 = no overshoot, lower = bouncier (0.55 is roughly a 12% overshoot)
		-- avatar animations. Hover = the avatar's idle, Glide = its horizontal run pose.
		-- Anim.<name> = "rbxassetid://..." overrides the lookup; nil reads the BundleAnimations pack, then the Animate script.
		-- the intended flight animations, used on any device/account when no active BundleAnimations pack is readable. Roblox catalog animations (Flying Animation Pack idle, Fly Godly Animation run, Front Flip), ids as resolved from the BundleAnimations pack. R15 only; set a slot to nil to use that avatar's own animation instead.
		IntendedAnims = { Hover = "rbxassetid://85564489381760", Glide = "rbxassetid://78632293552542", Flip = "rbxassetid://89710876204223", Boost = "rbxassetid://92072463944520" },
		PreferLiveAnims = false, -- true = the avatar's live idle/run tracks win over IntendedAnims
		Anim = { Hover = nil, Glide = nil, Flip = nil, Boost = nil }, -- nil = read the user's current avatar animations (active BundleAnimations mix/bundle or character Animate); set an rbxassetid string here only to force an override
		AnimateSlots = { Hover = { folder = "idle", prefer = "Animation1" }, Glide = { folder = "run", prefer = "RunAnim" }, Flip = { folder = "fall", prefer = "FallAnim" }, Boost = { folder = "run", prefer = "RunAnim" } },
		AnimPriority = Enum.AnimationPriority.Action4,
		AnimFade = 0.25,
		-- takeoff flip: the avatar's own flip animation (the FallAnim of the chosen pack) plays over the hover pose right after the triple jump.
		-- Anim.Flip = "rbxassetid://..." overrides the lookup.
		TakeoffFlip = true,
		-- the Lightning Fork takeoff is a segment of an emote (catalog id; the Animation inside is read with GetObjects). Start/Stop in seconds of the 8.4 s looped emote; the default 0.0..1.1 is the lift from the standing pose into the forward-tilted float (measured from the joint curve, NOT yet checked by eye: tune Start/Stop/Speed live). nil = off.
		TakeoffEmote = { Id = 88425531063616, Start = 0.22, Stop = 1.12, Speed = 1.15, FadeIn = 0.12, FadeOut = 0.30 },
		TakeoffEmoteForkOnly = true, -- the emote takeoff is for the Lightning Fork only; the Sailor Spatula keeps the flip
		TakeoffEmoteLift = 16, -- studs/s of extra climb during the emote segment, easing out (UNCALIBRATED: 0 = no extra climb)
		FlipSpeed = 1.15,
		TakeoffFlipSpeeds = { 1.45, 1.0 }, -- one entry per flip, its animation speed: fast first flip, slower second flip = a hang at the top of the leap (nil = TakeoffFlipCount flips at FlipSpeed)
		TakeoffForward = 22, -- studs/s of forward drive along the heading at the start of the flip, easing out (uncalibrated: 0 = straight up)
		FlipPriority = Enum.AnimationPriority.Action4, -- Core is the LOWEST priority, so under the Action4 hover/glide tracks the flip never showed; hover/glide also fade out while it plays
		FlipFadeIn = 0.06,
		FlipFadeOut = 0.18,
		FlipFallbackLength = 0.65, -- only used when the track has not reported its length yet
		-- rigid wings: the game's wing sprites are locked to the UpperTorso, so they swayed (about 16 degrees) with the hover and glide animations. While flying, copies of the
		-- two "Wing" emitters sit on an invisible anchor that follows the body's AVERAGE pose instead (the game's own emitters are switched off meanwhile and restored on landing).
		-- The poses below (UpperTorso relative to HumanoidRootPart, averaged over one loop of each animation) were measured on this avatar with the two animation ids named here;
		-- with other animations or ids the wings are left as the game made them. WingsRigid = false turns it off.
		WingsRigid = true,
		WingMode = "Glued", -- "Glued": the game's own wing emitters stay on the UpperTorso and nothing touches them, so the wings move exactly with the body and cannot detach; "Pinned": the anchored copies (needs WingsRigid)
		WingPinBlend = 6, -- how fast the wings settle into the rigid pose
		WingsFollowFlip = true, -- false: the wings stay rigid on the body for the whole flight, flip and tricks included; true: they ride the torso during the takeoff flip
		TakeoffFlipCount = 2, -- how many times the avatar's flip animation plays back to back at takeoff (1 = a single flip)
		TakeoffArcLift = 22, -- studs/s of extra climb at the start of the takeoff flip, easing out over its length (uncalibrated: raise for a bigger leap)
		TakeoffBursts = true, -- feather and star bursts plus a halo ring on every flip beat and at the end of the flip
		TakeoffFovPunch = 9, -- degrees of extra field of view at takeoff that decay back (0 = off)
		WingsFrozen = false, -- the wings keep ONE pose on the body for the whole flight: no slide between the hover and the glide pose when you start or stop moving (needs WingsRigid)
		WingFrozenPose = "Hover", -- the pose the wings are frozen in: "Hover" (upright behind the back) or "Glide" (flat)
		TakeoffGhosts = true, -- neon afterimages of the body left behind during the takeoff flips (Combo / Flip / Twirl)
		TakeoffGhostInterval = 0.075, -- seconds between afterimages
		TakeoffGhostLife = 0.45, -- seconds an afterimage takes to fade out
		TakeoffGhostAlpha = 0.56, -- starting transparency of an afterimage (0 solid, 1 invisible)
		RemoteGhostDuration = 2.6, -- seconds remote script users keep spawning takeoff afterimages after a flyer enters flight (beacon state 4 entry)
		WingRootsOnBody = true, -- every frame each wing's root is put back on the live torso's wing attachment, so the wings cannot drift off the body; false = the old single rigid anchor
		WingFollowAngle = { 4, 20 }, -- degrees: the rigid wing orientation stays still while the live torso is within the first value of it and follows the torso fully at the second (nil = never follow)
		WingPoseLatch = { 0.3, 0.7 }, -- the hover/glide wing pose switches only when the body's glide amount crosses these (hysteresis), so changes of speed do not move the wings (nil = follow the glide amount continuously)
		TakeoffStyle = "Emote", -- "Emote" (the Fork uses the emote segment) or "Flip"; anything else falls back to Flip
		TakeoffBeatPunch = 4, -- degrees of extra field of view on every takeoff beat (spin start, each flip, the finish), decaying back
		WingPoseRate = 12, -- per second: how fast the wing pose follows the body between the hover pose and the glide pose (the avatar lies flat when it glides, so the wings must turn with it)
		WingSwayKeep = 0, -- 0 now: the wing roots stay on the body (WingRootsOnBody) and WingFollowAngle only lets the wings follow the torso when it leaves the rigid pose. Older note: -- 0 = the wings are pinned to the body's average pose (any sway of the torso is ignored, they can look detached); 1 = they follow the animated torso exactly (the old sway). A little of the torso's motion is kept so they stay attached
		WingFlipFollow = 22, -- per second: how fast the wings lock onto the torso while the takeoff flip plays (they ride the body through the flip instead of staying behind)
		WingFallbackTau = 0.45, -- seconds of smoothing of the wing pose against the body when the calibrated pose does not match the animation ids in use
		-- wing alignment (WingMode = Glued): the game's wing sprites are flat panels in the torso's frontal plane, rooted about 1.4 studs behind its centre, made for an upright body. In the glide pose the torso lies face-down, so the panels turn horizontal (thin slivers from behind) and float above the back. While gliding each wing attachment is turned back to the upright orientation (relative to the root, so the wings also stop swaying with the torso animation) and moved onto the back. Client-only: only the attachments' local CFrame is changed, restored on landing.
		WingGlideAlign = true, WingGlideIncline = 40, WingGlideDihedral = 40, -- degrees (uncalibrated, set by screenshot): the wing panels rise toward the head so they face a camera behind and above; the outer edges lift above the back
		WingGlideBackZ = 0.35, -- studs from the torso centre along its back axis while gliding (the game's own is about 1.4) (uncalibrated)
		WingAlignRate = 10, -- per second: how fast the wings blend between the game's pose and the aligned pose
		-- rigid wings (WingMode = Glued): the wing attachments are re-posed every frame so the wings keep the torso's AVERAGE pose against the root (FK.WingPin for the two measured animation ids, a slow average of the torso for other ids) instead of swinging with the animated torso. The leash puts them back on the live torso when the body really leaves its average pose: fully rigid below the first value, fully on the live torso at the second.
		WingRigid = true, -- false = the wings ride the animated torso
		WingRigidRot = { 40, 80 }, -- degrees between the live torso and the average pose (uncalibrated: the hover animation swings about 30)
		WingRigidPos = { 0.9, 1.8 }, -- studs between the live and the average wing root (uncalibrated)
		WingRigidRate = 14, -- per second: how fast the leash blends
		-- tilt (the sideways bank in glide): the old bank followed camera turns at gain 0.32 and strafing at 0.55, clamped at 1 rad with a fast response, so a mouse flick or an A/D tap snapped the body up to about 57 degrees
		BankYawGain = 0.2,
		BankLateralGain = 0.3,
		BankMax = 0.42, -- rad (about 24 degrees): soft ceiling of the tilt
		BankDeadzone = 0.12, -- rad/s of camera turn rate that is ignored
		BankRate = 3.2, -- per second: how fast the tilt follows its target
		BankMaxSpeed = 1.1, -- rad/s: the tilt never changes faster than this
		TakeoffWingFlash = false, -- the game's big "WingBurst Flash" wing sprite (25 studs) at takeoff; false leaves it out, the feather burst stays
		-- transform (inspect) while walking or flying: the inspect animation keys the whole body, legs and LowerTorso included. While it plays it is raised over the
		-- locomotion, and whenever the character moves, is airborne or flies, the lower body is re-posed from the locomotion animations (their own keyframes at the live track time).
		InspectLayer = true,
		InspectPriority = Enum.AnimationPriority.Action2, -- above Action-authored pack animations, which otherwise tie 50/50 with the inspect
		InspectFlightPriority = Enum.AnimationPriority.Action4, -- while flying; the flight tracks drop to ThrowFlightPriority meanwhile
		InspectLayerBlend = 10, -- how fast the legs hand over between the inspect pose and the locomotion
		WingPin = {
			HoverId = "rbxassetid://114927178120749",
			GlideId = "rbxassetid://78632293552542",
			Hover = CFrame.new(-0.200180113, 0.803351402, 0.0264645051, 0.704131842, -0.125242054, -0.698936939, 0.103707738, 0.991906106, -0.0732604563, 0.702455103, -0.0209001452, 0.711421192),
			Glide = CFrame.new(-0.137008116, -0.778506875, -1.08303678, 0.996870458, -0.00154030602, -0.0790382475, 0.0789678469, -0.0270607695, 0.99650979, -0.00367376581, -0.999632657, -0.0268544443),
		},
		-- throw while hovering/flying (uncalibrated: the throw animation keys the torso and legs too, so lower ThrowWeightGlide if it pulls the glide pose too far upright)
		ThrowLayer = true, -- false = the throw stays hidden under the flight pose like before
		ThrowPriority = Enum.AnimationPriority.Action4,
		ThrowFlightPriority = Enum.AnimationPriority.Action3, -- flight tracks while a throw plays
		ThrowWeightHover = 1,
		ThrowWeightGlide = 1,
		ThrowFadeIn = 0.05,
		ThrowFadeOut = 0.1,
		GlideStartSpeed = 6, -- below this the avatar hovers upright
		GlideFullSpeed = 20, -- at this speed and above the body is fully in the glide pose
		Keys = {
			Boost = Enum.KeyCode.LeftShift,
			Ascend = Enum.KeyCode.Space,
			Descend = Enum.KeyCode.LeftControl,
			Toggle = Enum.KeyCode.G,
		},
	}
	flight.Config = FK
	FK.Glow = GLOW -- live knobs: Match, Strength, RefColor, AuraLightScale, AuraRangeScale
	FK.FxIntensity = 1.0 -- multiplier on emitter rates and bolt frequency in Lightning Fork flight
	FK.BodyDensity = 1.0 -- density of the ORIGINAL LightningFork body particles (Effects.LightningFork emitters cloned in buildFxOn) + body bolt rate, local and remote flyers alike; live-tunable via Flight.Config.BodyDensity (1 = dense authored look; 2 was too much, especially boosting)
	FK.ZapBudget = 560 -- max live bolt parts at once (body electricity denser again); extra bolts are skipped while over it
	FK.TrailWidth = 1.0 -- arc-trail bolt thickness multiplier (flight trails are zap arc segments trailing the limbs, not ribbons)
	FK.TrailLife = 0.16 -- arc-trail segment lifetime in seconds
	FK.AuraLight = true -- pulsing PointLight on the root while the fork flies
	FK.GroundArcs = true -- bolts from the body down to the ground below (restored at ALL altitudes, always reaching the ground, original rate -- polished shape, not gated)
	FK.GroundVolley = 3 -- MAX bolts per ground-arc volley -- each volley rolls a random count 1..this, fanning out to spread landing points below (1 = always a single bolt)
	FK.FlightBoltLife = 0.18 -- lifetime of the ambient flight bolts
	FK.Sfx = true -- electricity sounds in Lightning Fork flight (false = silent)
	FK.SfxVolume = 0.25 -- master volume of the flight/transform sounds
	FK.SfxMax = 8 -- most flight sounds playing at once, all flyers together
	FK.ThrowThunder = true -- thunder crack + sky bolt where every Lightning Fork throw lands (local and other script users)
	FK.ThrowThunderVolume = 0.9 -- absolute volume of the throw thunder (not scaled by SfxVolume)
	FK.RockVolume = 1.4 -- earth rumble on impact (the game's own default is 0.2)
	FK.RockRollOff = 160 -- how far the rumble carries in studs (game default 80)
	FK.TravelVolume = 0.9 -- Travel blink sound (no longer played; kept so older configs still load)
	FK.StrikeSfxId = "rbxassetid://131300621" -- sound of the first flight-takeoff lightning strike (8.29 s asset)
	FK.StrikeSfxId2 = "rbxassetid://136200956329896" -- sound of the second flight-takeoff strike (2.24 s asset)
	FK.StrikeSfxVolume = 0.35 -- absolute volume of that strike sound
	FK.StrikeSfxDur = 2 -- seconds of the first takeoff sound before its short fade (the asset is 8.29 s)
	FK.StrikeSfxDur2 = 2.3 -- seconds of the second takeoff sound (the asset is 2.24 s)
	FK.StrikeSfxStart = 0 -- where in the asset each strike starts
	FK.TakeoffStrikeGap = 0.6 -- seconds between the two takeoff strikes, so each bolt and its sound read separately
	FK.SfxIds = { Loop = "rbxassetid://74768361388683", Crackle = "rbxassetid://118075222341359", Burst = "rbxassetid://118075222341359" } -- Roblox library electricity sounds
	FK.SfxLayer = "rbxassetid://74768361388683" -- second sound mixed with Crackle/Burst (nil = single sound)
	FK.UseBundle = false -- true = the active BundleAnimations pack drives the flight on this client; false = always the intended animations, so every user flies the same
	FK.RemoteAnimNormalize = true -- replace other players' foreign looped flight animations with the intended Hover/Glide on this client
	FK.SfxFile = "Weapon_Preview/ssj2_electric.mp3" -- your sound file in the executor workspace folder (checked every 3 s until found)
	FK.SfxId = nil -- "rbxassetid://<id>" of the same sound uploaded to Roblox: the only route that needs nothing on other users' PCs
	FK.SfxUrl = nil -- direct download link of the mp3 (e.g. a raw GitHub link): users without the file download it once into SfxFile
	FK.SfxPitch = 1 -- playback speed of the custom sound
	FK.SfxClipLength = 9.5 -- length in seconds of the custom file (used until the engine reports TimeLength; measured 9.53 s on the supplied file)
	FK.ThunderId = "rbxassetid://9120016037" -- the game's own Sounds.Thunder (8.78 s long, only the first ~1.8 s is played); nil = no thunder
	FK.TransformSfx = true -- spin, electric charge, thrust & thunder SFX during Lightning Fork inspect/transformation
	FK.TransformSfxIds = {
		Spin = "rbxassetid://135315310485417",
		SpinAlt = "rbxassetid://624706518",
		Thrust = "rbxassetid://6767836089",
		ThrustHit = "rbxassetid://6603295777",
		ThrustBoom = "rbxassetid://5540424854",
		Charge = "rbxassetid://74768361388683",
		Zap = "rbxassetid://9116273379",
		ZapAlt = "rbxassetid://118075222341359",
		Thunder = "rbxassetid://9120016037",
	}

	local PI = math.pi
	-- the emote asset holds an Animation instance; its AnimationId is the one the Animator can load. Resolved once in the background.
	local emoteInfo = { animId = nil, state = "idle" } -- idle | loading | ready | failed
	local function resolveEmote()
		local E = FK.TakeoffEmote
		if not E or not E.Id or emoteInfo.state ~= "idle" then return end
		emoteInfo.state = "loading"
		task.spawn(function()
			local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. tostring(E.Id)) end)
			local a = ok and type(objs) == "table" and objs[1] or nil
			local id = nil
			if a and typeof(a) == "Instance" and a:IsA("Animation") and a.AnimationId ~= "" then id = a.AnimationId end
			if a and typeof(a) == "Instance" then a:Destroy() end
			if not id and tonumber(E.Id) == 88425531063616 then id = "rbxassetid://112089880074848" end
			emoteInfo.animId = id
			emoteInfo.state = id and "ready" or "failed"
		end)
	end
	resolveEmote()
	flight.EmoteInfo = emoteInfo
	local ANIM_NAMES = { "Hover", "Glide", "Boost", "Flip" } -- Flip plays as a one-shot overlay; Boost blends in while boost is held; Hover/Glide blend by speed
	local updateRemoteFx -- forward declaration so renderStep calls the real function instead of nil
	-- neutral Roblox-owned Idle IDs at Weight 0.0001 + Speed 0.01*idx encode flight + fork color silently without raising arms
	local BEACON_COLORS = {
		Color3.fromRGB(43, 135, 255),
		BrickColor.new("New Yeller").Color,
		BrickColor.new("Royal purple").Color,
		BrickColor.new("Really red").Color,
		BrickColor.new("Lime green").Color,
		BrickColor.new("Institutional white").Color,
		BrickColor.new("Hot pink").Color,
	}
	local BEACON_ID_R15, BEACON_ID_R6 = "507766388", "180435571"
	local AIM_YAW_R15, AIM_PITCH_R15 = "507766666", "507768375"
	local AIM_YAW_R6,  AIM_PITCH_R6  = "128777973", "128853357"
	local BEACON_LEGACY_DECODE = {}
	for idx, id in ipairs({ "507770239", "507770453", "507770677", "507770818", "507771019", "507776043", "507777268" }) do BEACON_LEGACY_DECODE[id] = idx end
	for idx, id in ipairs({ "128777973", "128853357", "129423030", "129423131", "182435998", "182436842", "182436935" }) do BEACON_LEGACY_DECODE[id] = idx end
	local STOCK_ANIM_IDS = {
		["507766388"] = true, ["507766666"] = true, ["180435571"] = true,
		["507768375"] = true, ["14618196485"] = true, ["112089880074848"] = true,
		["913376220"] = true, ["913402848"] = true, ["180426354"] = true,
		["507767968"] = true, ["507765000"] = true, ["180436148"] = true, ["125750702"] = true,
		["507765644"] = true, ["913384386"] = true, ["913389285"] = true,
	}
	for id in pairs(BEACON_LEGACY_DECODE) do STOCK_ANIM_IDS[id] = true end
	local liveAnims = setmetatable({}, { __mode = "k" }) -- ch -> { Hover = id, Glide = id }
	local S = {
		flying = false, mode = nil, landT = 0, wasEligible = false,
		glide = 0, bobT = 0, bobW = 0, vyRate = 0,
		backW = 0, steerW = 0, steerKick = 0, steerSign = 0, yawSteer = 0,
		vel = Vector3.zero, heading = Vector3.new(0, 0, -1),
		lean = 0.1, bank = 0, yawRate = 0, boost = 0, speedNow = 0, boostAnimF = 0,
		takeoffPhase = nil, takeoffY = 0,
		trails = nil, folder = nil, anim = nil,
		rig = {}, charConns = {}, humTouched = false,
		airSince = nil, airJumps = 0, lastPress = 0,
		fov0 = nil, errored = false, dead = false,
	}
	flight.State = S

	local function typing() return UIS:GetFocusedTextBox() ~= nil end
	local function down(kc)
		if typing() then return false end
		return UIS:IsKeyDown(kc)
	end
	local MT = { up = false, down = false, boost = false, gui = nil, controls = nil, nextLookup = 0, stickX = 0, stickY = 0, stickOn = false } -- touch state: held on-screen buttons
	flight.Touch = MT
	local function getControls()
		if MT.controls then return MT.controls end
		local now = os.clock()
		if now < MT.nextLookup then return nil end
		MT.nextLookup = now + 2
		local ok, c = pcall(function()
			local ps = lp:FindFirstChild("PlayerScripts")
			local pm = ps and ps:FindFirstChild("PlayerModule")
			return pm and require(pm):GetControls()
		end)
		if ok and c and type(c.GetMoveVector) == "function" then MT.controls = c end
		return MT.controls
	end
	-- thumbstick / gamepad stick as (right, forward) in -1..1, relative to the camera like W/A/S/D; (0, 0) when idle
	local function analogMove()
		if MT.stickOn and (MT.stickX ~= 0 or MT.stickY ~= 0) then return MT.stickX, MT.stickY end -- on-screen joystick
		if typing() then return 0, 0 end
		local c = getControls()
		if c then
			local ok, v = pcall(c.GetMoveVector, c)
			if ok and typeof(v) == "Vector3" then
				if v.X * v.X + v.Z * v.Z < 0.0004 then return 0, 0 end
				return v.X, -v.Z -- the ControlModule vector has -Z forward
			end
		end
		local hum = humanoid()
		local md = hum and hum.MoveDirection or Vector3.zero
		local cam = workspace.CurrentCamera
		if md.Magnitude > 0.02 and cam then
			local l = cam.CFrame.LookVector
			local f = Vector3.new(l.X, 0, l.Z)
			if f.Magnitude > 0.05 then
				f = f.Unit
				return md:Dot(f:Cross(Vector3.yAxis)), md:Dot(f)
			end
		end
		return 0, 0
	end
	local function lerpn(a, b, t) return a + (b - a) * t end
	local function smooth(x) x = math.clamp(x, 0, 1) return x * x * (3 - 2 * x) end
	local function ease(p) return p < 0.5 and 2 * p * p or 1 - ((-2 * p + 2) ^ 2) / 2 end

	local function charParts()
		local ch = lp.Character
		if not ch then return nil end
		local root = ch:FindFirstChild("HumanoidRootPart")
		local hum = ch:FindFirstChildOfClass("Humanoid")
		if not root or not hum or hum.Health <= 0 then return nil end
		return ch, root, hum
	end

	-- Lightning Fork helpers (the Fork flies like the Sailor, without wings; its effects use the fork's live colour)
	local FORK = {}
	flight.Fork = FORK
	function FORK.isFork(t)
		return t ~= nil and (t.Name == "LightningFork" or t:GetAttribute(KEY_ATTR) == "LightningFork")
	end
	function FORK.rawColor(t) -- tracks WeaponColor (if cycled) and ZeusMain.Arc live (the real colour, not brightness-matched)
		local c = t and t:GetAttribute("WeaponColor")
		if typeof(c) == "Color3" then return c end
		local zg = t and t:FindFirstChild("ZeusGrip")
		local zm = zg and zg:FindFirstChild("ZeusMain")
		local arc = zm and zm:FindFirstChild("Arc")
		if arc and arc:IsA("ParticleEmitter") then
			local k = arc.Color.Keypoints[1]
			if k then return k.Value end
		end
		if zm and zm:IsA("BasePart") then return zm.Color end
		return Color3.fromRGB(43, 135, 255)
	end
	function FORK.color(t) return glowTone(FORK.rawColor(t)) end -- what every glowing effect uses

	local function sailorTool()
		local ch = lp.Character
		if not ch then return nil end
		for _, t in ipairs(ch:GetChildren()) do
			if t:IsA("Tool") and (FK.ToolKeys[t:GetAttribute(KEY_ATTR)] or FK.ToolKeys[t.Name]) then return t end
		end
		return nil
	end

	local function eligible(t)
		return t ~= nil and t:GetAttribute("Transformed") == true and t:GetAttribute("Inspecting") ~= true
	end

	local function flatLook()
		local cam = workspace.CurrentCamera
		local l = cam and cam.CFrame.LookVector or Vector3.new(0, 0, -1)
		local f = Vector3.new(l.X, 0, l.Z)
		if f.Magnitude < 0.05 then return nil end
		return f.Unit
	end

	-- ---------- effects ----------
	local function ensureFolder()
		if S.folder and S.folder.Parent then return S.folder end
		local f = Instance.new("Folder")
		f.Name = "WP_SailorFlightFx"
		f.Parent = Workspace
		S.folder = f
		return f
	end

	local function ring(cf, grow)
		-- broken electric arc-circle. Same cf/grow
		-- semantics for every caller: cf orients the circle (its Y/Z plane), grow is the final radius. FORK.fxUpdate spawns
		-- flickering zap segments along the expanding front; segments linger as embers behind it. No per-ring tweens/connections.
		FORK.rings = FORK.rings or {}
		if #FORK.rings >= 14 then table.remove(FORK.rings, 1) end
		FORK.rings[#FORK.rings + 1] = { cf = cf, grow = grow, col = S.ringCol or Color3.fromRGB(255, 214, 240), t0 = os.clock(), dur = 0.6, nextSpawn = 0 }
	end

	-- ---------- lightning (Lightning Fork flight) ----------
	FORK.fade = {}
	FORK.rings = {} -- active arc-circle rings, driven by fxUpdate below
	function FORK.fxUpdate() -- one shared fader for every bolt part (flicker, then fade out), instead of a Tween per part
		local list = FORK.fade
		local now = os.clock()
		do -- arc-circle rings -- expanding front spawns short zap segments (~60% coverage, thin, flickering); each segment lingers as an ember behind the front, then fades via the normal bolt fader
			local rings = FORK.rings
			if rings then
				for ri = #rings, 1, -1 do
					local r = rings[ri]
					local x = (now - r.t0) / r.dur
					if x >= 1 then
						rings[ri] = rings[#rings] rings[#rings] = nil
					elseif now >= r.nextSpawn then
						r.nextSpawn = now + 0.075
						local rad = 1 + (r.grow - 1) * (1 - (1 - x) * (1 - x)) -- Quad Out, like the old disc tween
						local origin, upv, backv = r.cf.Position, r.cf.UpVector, r.cf.BackVector
						local function pt(a, rr) return origin + upv * (math.cos(a) * rr) + backv * (math.sin(a) * rr) end
						local n = math.clamp(math.floor((2 * PI * rad / 4) * 0.6 + 0.5), 1, 5)
						local ember = math.clamp(r.grow * 0.016, 0.26, 0.5)
						for _ = 1, n do
							local a0 = math.random() * PI * 2
							local span = math.min((3 + math.random() * 2.5) / math.max(rad, 1), 1.2)
							local rr = rad * (0.92 + math.random() * 0.16)
							FORK.zap(pt(a0, rr), pt(a0 + span, rr * (0.94 + math.random() * 0.12)), r.col, math.clamp(0.07 + rad * 0.004, 0.08, 0.15), ember * (0.8 + math.random() * 0.5), 0)
						end
					end
				end
			end
		end
		local i = 1
		while i <= #list do
			local f = list[i]
			local p = f.p
			local x = (now - f.t0) / f.life
			if x >= 1 or not p.Parent then
				if p.Parent then p:Destroy() end
				list[i] = list[#list]
				list[#list] = nil
			else
				local tr = f.a + (1 - f.a) * (x ^ 1.4) -- smoother decay
				if x < 0.35 and math.random() < 0.08 then tr = math.min(tr + 0.2, 1) end
				p.Transparency = tr
				i += 1
			end
		end
	end

	function FORK.zap(a, b, col, thick, life, branches) -- three-layer bolt (glow, coloured body, white core), tapered at both ends, with side forks
		local dir = b - a
		local len = dir.Magnitude
		if len < 0.5 or typeof(col) ~= "Color3" then return end
		if #FORK.fade > (FK.ZapBudget or 560) then return end
		local u = dir.Unit
		local up = math.abs(u.Y) > 0.95 and Vector3.xAxis or Vector3.yAxis
		local side = u:Cross(up).Unit
		local side2 = u:Cross(side).Unit
		local fold = ensureFolder()
		local t0 = os.clock()
		local white = col:Lerp(Color3.new(1, 1, 1), 0.85)
		local glow = thick >= 0.2 -- glow layer only on heavy bolts (sky strikes); volley/ambient bolts stay 2-layer so many-at-once stays cheap
		-- bolt shape by midpoint displacement (each round splits every segment and offsets the middle by half the
		-- previous amount) instead of an independent random offset per segment, which made a sawtooth of chunky boxes
		local targetSegs = len <= 16 and math.clamp(math.floor(len / 1.1), 4, 14) or math.clamp(math.floor(len / 5), 12, 20) -- long bolts get more segments than short ones but capped at 20, so a volley of altitude bolts stays affordable
		local pts = { a, b }
		local disp = math.min(len * 0.15, 10) -- sub-linear wander cap, so a 150-stud bolt stays taut instead of bowing out by tens of studs
		while #pts - 1 < targetSegs do
			local np = { pts[1] }
			for i = 1, #pts - 1 do
				local mid = (pts[i] + pts[i + 1]) / 2 + side * (math.random() - 0.5) * disp + side2 * (math.random() - 0.5) * disp
				np[#np + 1] = mid
				np[#np + 1] = pts[i + 1]
			end
			pts = np
			disp *= 0.5
		end
		local joints = {}
		for i = 3, #pts - 2 do joints[#joints + 1] = pts[i] end
		local function add(size, color, alpha, cf)
			local seg = Instance.new("Part")
			seg.Anchored, seg.CanCollide, seg.CanQuery, seg.CanTouch, seg.CastShadow = true, false, false, false, false
			seg.Material = Enum.Material.Neon
			seg.Color = color
			seg.Transparency = alpha
			seg.Size = size
			seg.CFrame = cf
			seg.Parent = fold
			FORK.fade[#FORK.fade + 1] = { p = seg, t0 = t0, life = life, a = alpha }
		end
		for i = 2, #pts do
			local p, prev = pts[i], pts[i - 1]
			local t = math.clamp((i - 1.5) / (#pts - 1), 0, 1)
			local l = (p - prev).Magnitude
			if l > 0.05 then
				local cf = CFrame.lookAt((prev + p) / 2, p)
				local th = thick * (0.4 + 0.6 * math.sin(t * PI)) -- tapered at both ends
				local sl = l + th * 0.9 -- overlap so joints do not show gaps
				if glow then add(Vector3.new(th * 2.0, th * 2.0, sl), col, 0.82, cf) end
				add(Vector3.new(th, th, sl), col, 0.12, cf)
				add(Vector3.new(th * 0.35, th * 0.35, sl), white, 0, cf)
			end
		end
		if branches and branches > 0 and #joints > 0 then
			for _ = 1, branches do
				local jp = joints[math.random(1, #joints)]
				local off = (u * (0.7 + math.random() * 0.6) + side * (math.random() - 0.5) * 2 + side2 * (math.random() - 0.5) * 2).Unit -- forks point away along the bolt, short
				FORK.zap(jp, jp + off * (len * (0.16 + math.random() * 0.14)), col, thick * 0.5, life * 0.7, 0)
			end
		end
	end

	function FORK.burst(n) -- bolts radiating from the body (takeoff, tricks, flourishes)
		local _, root = charParts()
		local tool = sailorTool()
		if not (root and tool) then return end
		local col = FORK.color(tool)
		for _ = 1, math.clamp(math.floor(n / 8), 3, 12) do
			local d = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5)
			d = d.Magnitude < 0.05 and Vector3.yAxis or d.Unit
			FORK.zap(root.Position + d * 1.2, root.Position + d * (7 + math.random() * 7), col, 0.2, 0.35, 1)
		end
	end

	function FORK.travelFx(root, from, to, col, noSound) -- the blink effect between two points (sound, bolts, trail, sparks); used for local and other script users' travel
		if typeof(from) ~= "Vector3" or typeof(to) ~= "Vector3" or typeof(col) ~= "Color3" then return end
		FORK.blinkHide(root) -- the same 0.25s character/fork disappearance the game's own travel plays
		local fx = RS:FindFirstChild("Effects") and RS.Effects:FindFirstChild("LightningFork")
		-- the game's own blink sound is back; no strikes were ever supposed to be part of the teleport
		if not noSound and root and root.Parent then FORK.travelSfx(root) end
		for i = 1, 3 do
			local lift = Vector3.new(0, (i - 2) * 0.9, 0)
			FORK.zap(from + lift, to + lift, col, 0.3, 0.35)
		end
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Transparency = 1
		p.Size = Vector3.new(0.2, 0.2, 0.2)
		p.CFrame = CFrame.new(from)
		p.Parent = ensureFolder()
		local a0 = Instance.new("Attachment")
		a0.Position = Vector3.new(0, 0.3, 0)
		a0.Parent = p
		local a1 = Instance.new("Attachment")
		a1.Position = Vector3.new(0, -0.3, 0)
		a1.Parent = p
		local srcTrail = fx and fx:FindFirstChild("BlinkTrail")
		if srcTrail and srcTrail:IsA("Trail") then
			local tr = srcTrail:Clone()
			tr.Attachment0, tr.Attachment1 = a0, a1
			tr.Color = ColorSequence.new(col)
			tr.Enabled = true
			tr.Parent = p
		end
		local emitters = {}
		for _, name in ipairs({ "BlinkArc", "BlinkSpark" }) do
			local src = fx and fx:FindFirstChild(name)
			if src and src:IsA("ParticleEmitter") then
				local em = src:Clone()
				em.Color = ColorSequence.new(col)
				em.Rate = 160
				em.Enabled = true
				em.Parent = a0
				emitters[#emitters + 1] = em
			end
		end
		TweenService:Create(p, TweenInfo.new(0.12, Enum.EasingStyle.Linear), { CFrame = CFrame.new(to) }):Play()
		task.delay(0.14, function()
			for _, em in ipairs(emitters) do em.Enabled = false end
		end)
		Debris:AddItem(p, 1.6)
	end

	-- the game's own travel (ThrowWeapon.playTravelStreak) hides the teleporting character for 0.25s on arrival:
	-- every BasePart and Decal in the character gets LocalTransparencyModifier = 1, then 0. That property is client-only,
	-- so every client running this script hides the teleporting player for itself; this is what makes the character and
	-- the fork briefly disappear during the real Lightning Fork travel. Copied here for both the local and remote blink.
	function FORK.blinkHide(root)
		local ch = root and root.Parent
		if not (ch and ch:IsA("Model")) then return end
		local hidden = {}
		for _, d in ipairs(ch:GetDescendants()) do
			if d:IsA("BasePart") or d:IsA("Decal") then
				d.LocalTransparencyModifier = 1
				hidden[#hidden + 1] = d
			end
		end
		task.delay(0.25, function()
			for _, d in ipairs(hidden) do
				if d.Parent then d.LocalTransparencyModifier = 0 end
			end
		end)
	end

	function FORK.radial(pos, col, n) -- bolts radiating from a point (no character or tool needed, so it also works for other players' flyers)
		for _ = 1, math.clamp(math.floor(n / 8), 3, 12) do
			local d = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5)
			d = d.Magnitude < 0.05 and Vector3.yAxis or d.Unit
			FORK.zap(pos + d * 1.2, pos + d * (7 + math.random() * 7), col, 0.2, 0.35, 1)
		end
	end

	function FORK.colRing(cf, grow, col) -- ring() in a given colour (ring reads S.ringCol)
		local prev = S.ringCol
		S.ringCol = col
		ring(cf, grow)
		S.ringCol = prev
	end

	-- one sky-to-ground lightning strike. used only by the flight takeoff now (the teleport is silent);
	-- the bolts, ring and arcs are drawn locally on every client, and the sound is parented to the strike point,
	-- so other script users see and hear it exactly where it landed too. id/dur pick the sound per strike.
	function FORK.travelStrike(root, pos, col, volScale, pitch, tag, id, dur)
		if typeof(pos) ~= "Vector3" or typeof(col) ~= "Color3" then return end
		tag = tag or "WP_StrikeSfx"
		local ch = root and root.Parent
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		rp.RespectCanCollide = true
		local ig = { ensureFolder() }
		if ch then ig[#ig + 1] = ch end
		for _, n in ipairs({ "Projectiles", "ClientPets" }) do
			local f = Workspace:FindFirstChild(n)
			if f then ig[#ig + 1] = f end
		end
		rp.FilterDescendantsInstances = ig
		local hit = Workspace:Raycast(pos + Vector3.new(0, 8, 0), Vector3.new(0, -40, 0), rp)
		local ground = hit and hit.Position or (pos - Vector3.new(0, 3, 0))
		local function r() return (math.random() - 0.5) * 2 end
		local sky = ground + Vector3.new(r() * 5, 42 + math.random() * 8, r() * 5)
		FORK.zap(sky, ground, col, 0.4, 0.42, 2)
		FORK.zap(sky + Vector3.new(r() * 6, 0, r() * 6), ground, col, 0.19, 0.32, 1)
		FORK.colRing(CFrame.new(ground + Vector3.new(0, 0.2, 0)) * CFrame.Angles(0, 0, PI / 2), 18, col)
		FORK.radial(ground + Vector3.new(0, 1.2, 0), col, 30)
		-- one sound per strike (FK.StrikeSfxId / FK.StrikeSfxId2); the old thunder/boom/zap layers are gone
		local a = Instance.new("Attachment")
		a.Name = "WP_TravelStrike"
		a.Parent = Workspace.Terrain
		a.WorldPosition = ground + Vector3.new(0, 2, 0)
		Debris:AddItem(a, (dur or FK.StrikeSfxDur or 3) + 0.4)
		FORK.playAbs(a, id or FK.StrikeSfxId, (FK.StrikeSfxVolume or 1) * (volScale or 1), pitch or 1, dur or FK.StrikeSfxDur or 3, FK.StrikeSfxStart or 0, 300, tag)
	end

	-- T is the flyer's state table: S for the local player, the remote record r for another script user.
	-- It needs T.vel (Vector3), T.heading (Vector3), T.boost (0..1), optionally T.trick, and keeps T.zapT / T.aura itself.
	FORK.sfxLive = 0
	FORK.dl, FORK.assetResolved, FORK.assetId, FORK.assetNote, FORK.assetCheckT = nil, false, nil, nil, 0
	local function sfxHttpGet(url)
		local req = (syn and syn.request) or http_request or request or (http and http.request)
		if req then
			local ok, r = pcall(req, { Url = url, Method = "GET" })
			if ok and type(r) == "table" and r.StatusCode == 200 and type(r.Body) == "string" and #r.Body > 1000 then return r.Body end
		end
		local ok, body = pcall(function() return game:HttpGet(url) end)
		if ok and type(body) == "string" and #body > 1000 then return body end
		return nil
	end
	local function looksLikeMp3(b) return b:sub(1, 3) == "ID3" or (b:byte(1) == 0xFF and (b:byte(2) or 0) >= 0xE0) end
	local function ensureSfxFile() -- one-time download for users who do not have the file
		if not (FK.SfxUrl and FK.SfxFile and isfile and writefile) then return end
		local okE, exists = pcall(isfile, FK.SfxFile)
		if okE and exists then return end
		FORK.dl = "pending"
		task.spawn(function()
			local body = sfxHttpGet(FK.SfxUrl)
			if body and looksLikeMp3(body) then
				local dir = FK.SfxFile:match("^(.*)/[^/]+$")
				if dir and makefolder and isfolder then
					local okD, has = pcall(isfolder, dir)
					if okD and not has then pcall(makefolder, dir) end
				end
				FORK.dl = pcall(writefile, FK.SfxFile, body) and "done" or "failed"
			else
				FORK.dl = "failed"
			end
			FORK.assetResolved = false
		end)
	end
	function FORK.sfxAsset() -- the custom sound, or nil (then the library sounds play); SfxId > local file > nil
		if FK.SfxId then return FK.SfxId end
		if FORK.dl == "pending" then return nil end
		if FORK.assetResolved and (FORK.assetId or os.clock() - FORK.assetCheckT < 3) then return FORK.assetId end
		FORK.assetResolved, FORK.assetCheckT, FORK.assetId = true, os.clock(), nil
		if FK.SfxFile and isfile and getcustomasset then
			local okF, exists = pcall(isfile, FK.SfxFile)
			if okF and exists then
				local okA, a = pcall(getcustomasset, FK.SfxFile)
				if okA and type(a) == "string" and a ~= "" then
					FORK.assetId, FORK.assetNote = a, "file: " .. FK.SfxFile
					task.spawn(function()
						local ps = Instance.new("Sound")
						ps.SoundId = a
						ps.Parent = Workspace
						pcall(function() game:GetService("ContentProvider"):PreloadAsync({ ps }) end)
						ps:Destroy()
					end)
				else
					FORK.assetNote = "getcustomasset failed for " .. FK.SfxFile
				end
			else
				FORK.assetNote = "file not found: " .. tostring(FK.SfxFile)
			end
		else
			FORK.assetNote = "executor lacks isfile/getcustomasset"
		end
		return FORK.assetId
	end
	ensureSfxFile()
	function FORK.sfxOne(parent, kind, vol, pitch, dur, ovr) -- "zap" = a crackle clip, "thunder" = the big burst; custom ids from FK.SfxIds win, the built-in fork sounds are the fallback
		if FK.Sfx == false or not (parent and parent.Parent) then return end
		if FORK.sfxLive >= (FK.SfxMax or 10) then return end
		local ids = FK.SfxIds or {}
		local mine = FORK.sfxAsset()
		local custom = mine or ovr or (kind == "thunder" and ids.Burst) or (kind ~= "thunder" and ids.Crackle) or nil
		local s
		if custom then
			s = Instance.new("Sound")
			s.SoundId = custom
			pitch = mine and (FK.SfxPitch or 1) * (0.92 + 0.16 * math.random()) or math.clamp(0.9 + (pitch - 1) * 0.25, 0.7, 1.3) -- the callers' pitches were made for the blink zap: squeeze them toward 1
		elseif kind == "thunder" then
			if not FK.ThunderId then return end
			s = Instance.new("Sound")
			s.SoundId = FK.ThunderId
		else
			local fx = RS:FindFirstChild("Effects") and RS.Effects:FindFirstChild("LightningFork")
			local src = fx and fx:FindFirstChild("BlinkSound")
			if not (src and src:IsA("Sound")) then return end
			s = src:Clone()
			pcall(function() s.TimePosition = math.random() * 0.4 end)
		end
		s.Name = "WP_FlightSfx"
		s.Looped = false
		s.Volume = math.clamp(vol, 0, 3) * (FK.SfxVolume or 0.6)
		s.PlaybackSpeed = pitch
		s.RollOffMode = Enum.RollOffMode.InverseTapered
		s.RollOffMinDistance, s.RollOffMaxDistance = 10, 90
		s.Parent = parent
		if custom then
			local len = s.TimeLength > 0 and s.TimeLength or (mine and FK.SfxClipLength) or 0
			if len > 0 then
				if kind == "thunder" then dur = math.min(dur, len)
				else pcall(function() s.TimePosition = math.random() * math.max(len - dur, 0) end) end -- a random slice of the longer recording
			end
		end
		FORK.sfxLive += 1
		s:Play()
		task.delay(math.max(dur - 0.15, 0), function()
			if s.Parent then TweenService:Create(s, TweenInfo.new(0.15), { Volume = 0 }):Play() end
		end)
		Debris:AddItem(s, dur + 0.05)
		task.delay(dur + 0.1, function() FORK.sfxLive -= 1 end)
	end

	-- one-shot sounds at an absolute volume (throw thunder, impact rumble, travel blink)
	function FORK.playAbs(parent, id, vol, pitch, dur, startAt, rollMax, tag)
		if FK.Sfx == false or not (id and parent and parent.Parent) then return nil end
		local s = FORK.newSound and FORK.newSound(id) or Instance.new("Sound")
		if s.SoundId == "" then s.SoundId = id end
		s.Name = tag or "WP_Sfx"
		s.Looped = false
		s.Volume = math.clamp(vol or 1, 0, 4)
		s.PlaybackSpeed = pitch or 1
		s.RollOffMode = Enum.RollOffMode.InverseTapered
		s.RollOffMinDistance, s.RollOffMaxDistance = 20, rollMax or 160
		s.Parent = parent
		if startAt and startAt > 0 then pcall(function() s.TimePosition = startAt end) end
		s:Play()
		local life = dur or 3
		task.delay(math.max(life - 0.15, 0.02), function()
			if s.Parent then pcall(function() TweenService:Create(s, TweenInfo.new(0.15), { Volume = 0 }):Play() end) end
		end)
		Debris:AddItem(s, life + 0.05)
		return s
	end
	function FORK.blinkId()
		local fx = RS:FindFirstChild("Effects") and RS.Effects:FindFirstChild("LightningFork")
		local snd = fx and fx:FindFirstChild("BlinkSound")
		return (snd and snd:IsA("Sound") and snd.SoundId ~= "") and snd.SoundId or nil
	end
	function FORK.rockSoundId() -- DevWeap.ToyHammer.Handle.Rock: the sound the game's own impact plays
		local ok, snd = pcall(function() return RS.Models.Weapons.DevWeap.ToyHammer.Handle.Rock end)
		return (ok and snd and snd:IsA("Sound") and snd.SoundId ~= "") and snd.SoundId or "rbxassetid://18511963025"
	end
	-- the game's own travel blink sound, restored. It is the only sound on the teleport;
	-- the strike sounds belong to the flight takeoff alone.
	function FORK.travelSfx(parent)
		FORK.playAbs(parent, FORK.blinkId(), FK.TravelVolume or 0.9, 1, 1.0, 0, 180, "WP_TravelSfx")
	end
	function FORK.rockSfx(pos)
		if FK.Sfx == false or typeof(pos) ~= "Vector3" then return end
		local a = Instance.new("Attachment")
		a.Name = "WP_RockSfx"
		a.Parent = Workspace.Terrain
		a.WorldPosition = pos
		FORK.playAbs(a, FORK.rockSoundId(), FK.RockVolume or 1.4, 1, 4.2, 0, FK.RockRollOff or 160, "WP_RockSfx")
		Debris:AddItem(a, 4.6)
	end
	FORK.thunderAt = setmetatable({}, { __mode = "k" })
	function FORK.throwThunder(ch, root, col) -- thunder crack + a bolt from the sky onto the throwing hand
		if FK.ThrowThunder == false or not (ch and root and root.Parent) then return end
		local now = os.clock()
		if now - (FORK.thunderAt[ch] or 0) < 0.6 then return end
		FORK.thunderAt[ch] = now
		col = typeof(col) == "Color3" and col or Color3.fromRGB(43, 135, 255)
		local hand = ch:FindFirstChild("RightHand") or ch:FindFirstChild("Right Arm")
		local p = (hand and hand:IsA("BasePart") and hand.Position) or (root.Position + Vector3.new(0, 1.5, 0))
		local v = FK.ThrowThunderVolume or 0.9
		local ids = FK.TransformSfxIds or {}
		FORK.playAbs(root, FK.ThunderId or ids.Thunder, v, 1.08, 2.2, 0.28, 220, "WP_ThrowThunder")
		FORK.playAbs(root, ids.ThrustBoom, v * 0.55, 1.2, 0.45, 0.04, 200, "WP_ThrowThunder")
		FORK.playAbs(root, ids.ZapAlt, v * 0.5, 1.05, 0.5, 0, 200, "WP_ThrowThunder")
		local sky = p + Vector3.new((math.random() - 0.5) * 6, 36, (math.random() - 0.5) * 6)
		FORK.zap(sky, p, col, 0.38, 0.4, 2)
		FORK.colRing(CFrame.new(p) * CFrame.Angles(0, 0, PI / 2), 12, col)
		FORK.radial(p, col, 24)
	end
	function FORK.applyRocks() -- the game's impact reads hitStrike.Rocks for every Lightning Fork strike on this client
		local lf = throwByTool.LightningFork
		local r = lf and type(lf.hitStrike) == "table" and lf.hitStrike.Rocks
		if type(r) ~= "table" then return end
		if not env.WP_RocksOrig then env.WP_RocksOrig = { Volume = r.Volume, RollOff = r.RollOff } end
		local v, ro = FK.RockVolume or 1.4, FK.RockRollOff or 160
		if r.Volume ~= v then r.Volume = v end
		if r.RollOff ~= ro then r.RollOff = ro end
	end
	function FORK.restoreRocks()
		local lf = throwByTool.LightningFork
		local r = lf and type(lf.hitStrike) == "table" and lf.hitStrike.Rocks
		local o = env.WP_RocksOrig
		if type(r) == "table" and o then r.Volume, r.RollOff = o.Volume, o.RollOff end
	end
	FORK.lastImpact = { t = 0, p = Vector3.zero }
	function FORK.impactThunder(pos, col) -- thunder strikes where the projectile lands (pos = the game's strike point, 3 studs above the ground)
		if FK.ThrowThunder == false or typeof(pos) ~= "Vector3" then return end
		local now = os.clock()
		local L = FORK.lastImpact
		if now - L.t < 0.3 and (pos - L.p).Magnitude < 8 then return end
		L.t, L.p = now, pos
		col = typeof(col) == "Color3" and col or Color3.fromRGB(43, 135, 255)
		local a = Instance.new("Attachment")
		a.Name = "WP_ImpactThunder"
		a.Parent = Workspace.Terrain
		a.WorldPosition = pos
		Debris:AddItem(a, 3)
		local v = FK.ThrowThunderVolume or 0.9
		local ids = FK.TransformSfxIds or {}
		FORK.playAbs(a, FK.ThunderId or ids.Thunder, v, 1.05, 2.4, 0.28, 260, "WP_ImpactThunder")
		FORK.playAbs(a, ids.ThrustBoom, v * 0.6, 1.15, 0.5, 0.04, 220, "WP_ImpactThunder")
		FORK.playAbs(a, ids.ZapAlt, v * 0.5, 1, 0.5, 0, 220, "WP_ImpactThunder")
		local ground = pos - Vector3.new(0, 3, 0)
		local sky = ground + Vector3.new((math.random() - 0.5) * 8, 48, (math.random() - 0.5) * 8)
		FORK.zap(sky, ground, col, 0.45, 0.45, 3)
		FORK.zap(sky + Vector3.new((math.random() - 0.5) * 10, 0, (math.random() - 0.5) * 10), ground, col, 0.22, 0.35, 1)
		FORK.colRing(CFrame.new(ground + Vector3.new(0, 0.2, 0)) * CFrame.Angles(0, 0, PI / 2), 18, col)
		FORK.radial(pos, col, 32)
	end
	do -- every Lightning Fork strike the game draws on this client lands a thunder strike
		local hooked = setmetatable({}, { __mode = "k" })
		local function strikeColor(part)
			for _, d in ipairs(part:GetDescendants()) do
				if d:IsA("ParticleEmitter") and d:GetAttribute("NoTint") ~= true then
					local k = d.Color.Keypoints[1]
					if k then return k.Value end
				end
			end
			return nil
		end
		local function onStrike(c)
			if c.Name ~= "HitStrikeVfx" or not c:IsA("BasePart") then return end
			if not (c:FindFirstChild("StrikeMain") or c:FindFirstChild("StrikeBolt")) then return end
			pcall(FORK.impactThunder, c.Position, strikeColor(c))
		end
		local function hookFolder(f)
			if hooked[f] then return end
			hooked[f] = true
			connect(f.ChildAdded, onStrike)
		end
		local pf = Workspace:FindFirstChild("Projectiles")
		if pf then hookFolder(pf) end
		connect(Workspace.ChildAdded, function(c) if c.Name == "Projectiles" and c:IsA("Folder") then hookFolder(c) end end)
	end
	pcall(FORK.applyRocks)

	;(function() -- / preload flight + Lightning Fork transform sounds and keep templates cached so clones have IsLoaded = true immediately
		local SoundService = game:GetService("SoundService")
		local old = SoundService:FindFirstChild("WP_ForkSfxCache")
		if old then old:Destroy() end
		local folder = Instance.new("Folder")
		folder.Name = "WP_ForkSfxCache"
		folder.Parent = SoundService
		FORK.sfxCacheFolder = folder
		FORK.sfxCache = {}
		function FORK.newSound(id)
			local tmpl = FORK.sfxCache and id and FORK.sfxCache[id]
			if tmpl and tmpl.Parent then
				local s = tmpl:Clone()
				s.TimePosition = 0
				s.Volume = 0
				s.PlaybackSpeed = 1
				s.Looped = false
				return s
			end
			local s = Instance.new("Sound")
			if id then s.SoundId = id end
			return s
		end
		task.spawn(function()
			local list = {}
			local function addId(id)
				if type(id) == "string" and id ~= "" and not FORK.sfxCache[id] then
					local s = Instance.new("Sound")
					s.SoundId = id
					s.Volume = 0
					s.Parent = folder
					FORK.sfxCache[id] = s
					list[#list + 1] = s
				end
			end
			for _, k in ipairs({ "Loop", "Crackle", "Burst", "Layer" }) do
				addId(k == "Layer" and FK.SfxLayer or (FK.SfxIds or {})[k])
			end
			for _, id in pairs(FK.TransformSfxIds or {}) do addId(id) end
			addId(FK.ThunderId) addId(FORK.blinkId()) addId(FORK.rockSoundId()) addId(FK.StrikeSfxId) addId(FK.StrikeSfxId2) -- preload both takeoff strike sounds
			if #list > 0 then
				pcall(function() game:GetService("ContentProvider"):PreloadAsync(list) end)
			end
		end)
	end)()

	function FORK.sfx(parent, kind, vol, pitch, dur) -- layered electricity
		if FORK.sfxAsset() or not FK.SfxLayer then return FORK.sfxOne(parent, kind, vol, pitch, dur) end
		local ids = FK.SfxIds or {}
		local a = (kind == "thunder" and ids.Burst) or ids.Crackle
		local b = FK.SfxLayer
		if kind == "thunder" or dur >= 0.9 then
			FORK.sfxOne(parent, kind, vol, pitch, dur, a)
			FORK.sfxOne(parent, kind, vol * 0.8, pitch, dur, b)
		else
			FORK.sfxOne(parent, kind, vol, pitch, dur, math.random() < 0.5 and a or b)
		end
	end

	;(function() -- shared Lightning Fork inspect/transform audio + visual choreography (local & remote)
		local RunService = game:GetService("RunService")
		local SNAP_TIMES = { 2.88, 3.60, 4.34, 5.08 }

		local function trackSfx(st, s)
			if not (st and s) then return end
			local arr = st.sounds
			arr[#arr + 1] = s
			if #arr > 20 then
				for i = #arr, 1, -1 do
					if typeof(arr[i]) ~= "Instance" or not arr[i].Parent then table.remove(arr, i) end
				end
			end
		end

		local function fadeStop(s, fade)
			if typeof(s) ~= "Instance" or not s.Parent then return end
			local t = fade or 0.14
			pcall(function() TweenService:Create(s, TweenInfo.new(t), { Volume = 0 }):Play() end)
			Debris:AddItem(s, t + 0.05)
		end

		local function setChargeEmitters(bodyFx, enabled)
			if not bodyFx then return end
			for _, inst in ipairs(bodyFx) do
				if typeof(inst) == "Instance" and inst.Parent then
					for _, d in ipairs(inst:GetDescendants()) do
						if d:IsA("ParticleEmitter") then d.Enabled = enabled end
					end
				end
			end
		end

		function FORK.playClip(parent, id, vol, pitch, dur, startAt, rollMax, tag)
			if FK.Sfx == false or FK.TransformSfx == false or not (id and parent and parent.Parent) then return nil end
			local s = FORK.newSound(id)
			s.Name = tag or "WP_ForkInspectSfx"
			s.Looped = false
			s.Volume = math.clamp(vol or 1, 0, 3) * (FK.SfxVolume or 0.6)
			s.PlaybackSpeed = pitch or 1
			s.RollOffMode = Enum.RollOffMode.InverseTapered
			s.RollOffMinDistance, s.RollOffMaxDistance = 20, rollMax or 130
			s.Parent = parent
			if startAt and startAt > 0 then pcall(function() s.TimePosition = startAt end) end
			s:Play()
			if dur and dur > 0 then
				task.delay(math.max(dur - 0.14, 0.02), function()
					if s.Parent then pcall(function() TweenService:Create(s, TweenInfo.new(0.14), { Volume = 0 }):Play() end) end
				end)
				Debris:AddItem(s, dur + 0.06)
			else
				Debris:AddItem(s, 9)
			end
			return s
		end

		function FORK.newInspectFx()
			return {
				spin1 = false,
				spin1b = false,
				spinSnap = false,
				spinNextTp = 2.80,
				spinIdx = 0,
				zapNextTp = 2.78,
				snapIdx = 0,
				chargeOn = false,
				chargeSfx = nil,
				thrustDone = false,
				thrustBoom = false,
				climaxDone = false,
				stopped = false,
				sounds = {},
				lastTp = 0,
			}
		end

		function FORK.stopInspectFx(st, keepClimax)
			if not st then return end
			st.stopped = true
			local keepTail = (keepClimax == nil) and st.climaxDone or keepClimax
			if st.chargeSfx then
				fadeStop(st.chargeSfx, 0.14)
				st.chargeSfx = nil
			end
			for _, s in ipairs(st.sounds or {}) do
				if typeof(s) == "Instance" and s.Parent and not (keepTail and s.Name == "WP_ForkClimaxSfx") then
					fadeStop(s, 0.12)
				end
			end
			if not keepTail then st.sounds = {} end
		end

		function FORK.fireInspectClimax(st, ch, root, col, opts)
			if not (st and root and root.Parent) or st.climaxDone then return end
			st.climaxDone = true
			opts = opts or {}
			local ids = FK.TransformSfxIds or {}
			if st.chargeSfx then
				fadeStop(st.chargeSfx, 0.12)
				st.chargeSfx = nil
			end
			if not st.thrustDone then
				st.thrustDone = true
				trackSfx(st, FORK.playClip(root, ids.Thrust, 1.15, 1.12, 0.56, 0.14, 120, "WP_ForkClimaxSfx"))
				trackSfx(st, FORK.playClip(root, ids.ThrustHit, 0.95, 1.22, 0.44, 0.02, 120, "WP_ForkClimaxSfx"))
			end
			if not st.thrustBoom then
				st.thrustBoom = true
				trackSfx(st, FORK.playClip(root, ids.ThrustBoom, 0.85, 1.26, 0.40, 0.04, 120, "WP_ForkClimaxSfx"))
			end
			trackSfx(st, FORK.playClip(root, ids.Thunder or FK.ThunderId, 1.35, 1.06, 2.5, 0.28, 135, "WP_ForkClimaxSfx"))
			trackSfx(st, FORK.playClip(root, ids.Zap, 1.15, 1.02, 1.3, 0.22, 130, "WP_ForkClimaxSfx"))
			trackSfx(st, FORK.playClip(root, ids.ZapAlt or (FK.SfxIds and FK.SfxIds.Crackle), 0.95, 0.85, 0.9, 0, 130, "WP_ForkClimaxSfx"))
			col = col or Color3.fromRGB(43, 135, 255)
			if opts.emitters and opts.burstFn then
				pcall(opts.burstFn, ch, col)
			elseif opts.bolt then
				FORK.zap(root.Position + Vector3.new(0, 1.5, 0), root.Position + Vector3.new(0, 28, 0), col, 0.42, 0.45, 2)
				FORK.colRing(CFrame.new(root.Position - Vector3.new(0, 2.2, 0)) * CFrame.Angles(0, 0, PI / 2), 26, col)
				FORK.radial(root.Position + Vector3.new(0, 1.5, 0), col, 32)
			end
		end

		function FORK.stepInspectFx(st, ch, root, col, tp, opts, prop, bodyFx)
			if not (st and not st.stopped and ch and root and root.Parent and tp) then return end
			if tp < (st.lastTp or 0) - 0.5 then return end
			if tp > st.lastTp then st.lastTp = tp else tp = st.lastTp end
			opts = opts or {}
			col = col or Color3.fromRGB(43, 135, 255)
			local ids = FK.TransformSfxIds or {}
			local fCharge = math.clamp((tp - 2.76) / 3.12, 0, 1)

			if not st.spin1 and tp >= 0.95 then
				st.spin1 = true
				trackSfx(st, FORK.playClip(root, ids.Spin, 1.35, 1.04, 0.58, 0.04, 120, "WP_ForkSpinSfx"))
				trackSfx(st, FORK.playClip(root, ids.SpinAlt, 1.15, 1.12, 0.56, 0.04, 120, "WP_ForkSpinSfx"))
			end

			if not st.spin1b and tp >= 1.18 then
				st.spin1b = true
				trackSfx(st, FORK.playClip(root, ids.Spin, 1.15, 1.24, 0.46, 0.05, 120, "WP_ForkSpinSfx"))
			end

			if not st.spinSnap and tp >= 1.46 then
				st.spinSnap = true
				trackSfx(st, FORK.playClip(root, ids.SpinAlt, 0.80, 1.40, 0.34, 0.08, 120, "WP_ForkSpinSfx"))
			end

			if tp >= (st.spinNextTp or 2.80) and tp < 5.52 then
				st.spinIdx += 1
				local iv = lerpn(0.28, 0.21, fCharge)
				st.spinNextTp = tp + iv
				local pitch = lerpn(1.06, 1.48, fCharge) * (0.97 + 0.06 * math.random())
				trackSfx(st, FORK.playClip(root, ids.Spin, 0.65 + 0.38 * fCharge, pitch, 0.48, 0.03, 120, "WP_ForkSpinSfx"))
				if st.spinIdx % 2 == 0 then
					trackSfx(st, FORK.playClip(root, ids.SpinAlt, 0.48 + 0.25 * fCharge, pitch * 1.08, 0.38, 0.05, 120, "WP_ForkSpinSfx"))
				end
			end

			if not st.chargeOn and tp >= 2.76 then
				st.chargeOn = true
				setChargeEmitters(bodyFx, true)
			end

			if tp >= 2.76 and tp < 5.92 and FK.Sfx ~= false and FK.TransformSfx ~= false and ids.Charge then
				if not (st.chargeSfx and st.chargeSfx.Parent) then
					local cs = FORK.newSound(ids.Charge)
					cs.Name = "WP_ForkChargeLoop"
					cs.Looped = true
					cs.Volume = 0
					cs.RollOffMode = Enum.RollOffMode.InverseTapered
					cs.RollOffMinDistance, cs.RollOffMaxDistance = 20, 130
					cs.Parent = root
					cs:Play()
					st.chargeSfx = cs
				end
				st.chargeSfx.PlaybackSpeed = 1.0 + 0.34 * fCharge
				st.chargeSfx.Volume = (0.28 + 0.64 * fCharge) * (FK.SfxVolume or 0.6)
			elseif st.chargeSfx and tp >= 5.92 then
				fadeStop(st.chargeSfx, 0.12)
				st.chargeSfx = nil
			end

			local nxt = st.snapIdx + 1
			if nxt <= #SNAP_TIMES and tp >= SNAP_TIMES[nxt] and tp < 5.75 then
				st.snapIdx = nxt
				local useAlt = (nxt % 2 == 0)
				local clipId = useAlt and ids.ZapAlt or ids.Zap
				local startOff = useAlt and 0 or (0.24 + math.random() * 0.9)
				trackSfx(st, FORK.playClip(root, clipId, 0.58 + 0.35 * fCharge, 1.08 + 0.28 * fCharge, 0.42, startOff, 120, "WP_ForkZapSfx"))
			end

			if (opts.emitters or opts.bolt) and not opts.noChargeZaps and tp >= 2.76 and tp < 5.90 and tp >= (st.zapNextTp or 2.78) then
				st.zapNextTp = tp + lerpn(0.26, 0.13, fCharge)
				local mainPart = (prop and prop:FindFirstChild("Main", true)) or opts.localMain
				local rHand = ch:FindFirstChild("RightHand") or ch:FindFirstChild("Right Arm")
				local anchor = (mainPart and mainPart:IsA("BasePart") and mainPart)
					or (rHand and rHand:IsA("BasePart") and rHand)
					or root
				local center = anchor.Position + Vector3.new(0, 1.0, 0)
				local d1 = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5)
				d1 = d1.Magnitude < 0.05 and Vector3.yAxis or d1.Unit
				local d2 = Vector3.new(math.random() - 0.5, math.random() - 0.2, math.random() - 0.5)
				d2 = d2.Magnitude < 0.05 and Vector3.xAxis or d2.Unit
				local span = opts.emitters and (2.2 + 2.6 * fCharge) or (1.6 + 1.8 * fCharge)
				FORK.zap(center + d1 * 0.4, center + d2 * span, col, 0.09 + 0.06 * fCharge, 0.18, 1)
			end

			if not st.thrustDone and tp >= 5.72 then
				st.thrustDone = true
				trackSfx(st, FORK.playClip(root, ids.Thrust, 1.20, 1.12, 0.56, 0.14, 125, "WP_ForkThrustSfx"))
				trackSfx(st, FORK.playClip(root, ids.ThrustHit, 1.00, 1.22, 0.44, 0.02, 125, "WP_ForkThrustSfx"))
			end

			if not st.thrustBoom and tp >= 5.84 then
				st.thrustBoom = true
				trackSfx(st, FORK.playClip(root, ids.ThrustBoom, 0.90, 1.26, 0.42, 0.04, 125, "WP_ForkThrustSfx"))
				trackSfx(st, FORK.playClip(root, ids.ZapAlt, 0.85, 1.24, 0.34, 0, 125, "WP_ForkZapSfx"))
			end

			if not st.climaxDone and tp >= 5.94 then
				setChargeEmitters(bodyFx, false)
				FORK.fireInspectClimax(st, ch, root, col, opts)
			end
		end

		function FORK.attachInspectWatcher(animator, ch, conns, isPreviewFn)
			local curSt, curHb
			local function stopCur(keepClimax)
				if curHb then curHb:Disconnect() curHb = nil end
				if curSt then FORK.stopInspectFx(curSt, keepClimax) curSt = nil end
			end
			local function onTrack(tr)
				local anim = tr and tr.Animation
				if not (anim and anim.AnimationId:find("123045974633773", 1, true)) then return end
				local forkTool = ch:FindFirstChild("LightningFork")
				if not forkTool then return end
				stopCur(false)
				local st = FORK.newInspectFx()
				curSt = st
				local function finish()
					if curSt ~= st then return end
					stopCur()
				end
				tr.Stopped:Once(finish)
				curHb = RunService.Heartbeat:Connect(function()
					if curSt ~= st then return end
					if S.dead or not ch.Parent or not tr.IsPlaying then finish() return end
					local tNow = ch:FindFirstChild("LightningFork")
					if not tNow then finish() return end
					local root = ch:FindFirstChild("HumanoidRootPart")
					if not root then return end
					local isPrev = (isPreviewFn and isPreviewFn(tNow)) or (tNow:GetAttribute(KEY_ATTR) ~= nil)
					local mainPart = tNow:FindFirstChild("Main", true)
					FORK.stepInspectFx(st, ch, root, FORK.color(tNow), tr.TimePosition, {
						bolt = isPrev,
						emitters = false,
						noChargeZaps = true, -- no electric bolts around the fork while it is still un-transformed; the climax burst at the transform stays
						localMain = mainPart,
					})
				end)
				conns[#conns + 1] = curHb
			end
			for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do pcall(onTrack, tr) end
			conns[#conns + 1] = animator.AnimationPlayed:Connect(onTrack)
		end
	end)()

	function FORK.sfxTick(T, root, speedFrac, isHover) -- the crackle that follows the bolts: rarer and softer while hovering
		local now = os.clock()
		if now < (T.sfxNext or 0) then return end
		T.sfxNext = now + (isHover and 0.6 or (0.34 - 0.18 * speedFrac)) * (0.7 + 0.6 * math.random())
		FORK.sfx(root, "zap", isHover and 0.3 or (0.4 + 0.5 * speedFrac), (isHover and 2.2 or (1.7 + 0.7 * speedFrac)) * (0.9 + 0.2 * math.random()), 0.28)
	end

	function FORK.zapStepFor(T, root, dt, col, speedFrac, isHover) -- body electricity with coherent MOVEMENT -- rotating sweeper arcs, limb-jump arcs following the animation, waving trailing bolts, and a surge rhythm (calm builds, then a burst; synced to the aura light via T.surgeEnv)
		T.elecA = (T.elecA or math.random() * PI * 2) + dt * (3.4 + 3.2 * (speedFrac or 0)) -- continuous rotation phase, advances every frame (before the spawn gate)
		T.surgeT = (T.surgeT or math.random() * 1.7) + dt
		local surgeCyc = T.surgeT % 1.7
		local surgeOn = surgeCyc < 0.55
		local env = surgeOn and math.sin((surgeCyc / 0.55) * PI) or 0 -- smooth burst envelope, 0 at the edges, 1 mid-surge
		T.surgeEnv = env
		T.zapT = (T.zapT or 0) + dt
		local I = (FK.FxIntensity or 1) * (FK.BodyDensity or 1) -- body bolt frequency scales with the original-particle density, same knob for local and remote flyers
		local life = FK.FlightBoltLife or 0.18
		local rate = (isHover and 7 or (T.trick and 24 or (9 + 9 * (speedFrac or 0) + ((T.boost or 0) > 0.2 and 4 or 0)))) * I * (surgeOn and 1.9 or 0.75) -- the surge rhythm: quiet spells, then bursts
		if T.zapT < 1 / rate then return end
		FORK.sfxTick(T, root, speedFrac, isHover)
		T.zapT = 0
		local function r() return (math.random() - 0.5) * 2 end
		local pos = root.Position
		local pulse = 1 + 0.45 * env
		local function limbPos(names)
			local ch = root.Parent
			if not ch then return nil end
			for _, n in ipairs(names) do local p = ch:FindFirstChild(n) if p and p:IsA("BasePart") then return p.Position end end
			return nil
		end
		local function jumpArc() -- electricity jumping from the fork hand to another limb/torso -- endpoints ride the animation, so the arc stretches and dances instead of sitting in space
			local hp = limbPos({ "RightHand", "Right Arm" })
			if not hp then return end
			local targets = { { "LeftHand", "Left Arm" }, { "RightFoot", "Right Leg" }, { "LeftFoot", "Left Leg" }, { "UpperTorso", "Torso" } }
			local tp = limbPos(targets[math.random(1, #targets)])
			if tp and (hp - tp).Magnitude > 1.5 then FORK.zap(hp, tp, col, 0.08 * pulse, life, math.random() < 0.4 and 1 or 0) end
		end
		local function sweepers(rightv, backv) -- two arcs rotating around the body at elecA and elecA+PI, endpoints breathing in/out -- a continuous sweeping motion, not random re-rolls
			for k = 0, 1 do
				local ang = T.elecA + k * PI
				local dirv = rightv * math.cos(ang) + backv * math.sin(ang)
				local a = pos + dirv * 1.0 + Vector3.new(0, 0.4 + 0.5 * math.sin(T.elecA * 2 + k * 2), 0)
				local b = a + dirv * (2.4 + 1.3 * math.sin(T.elecA * 3 + k * 2.1)) + backv * 1.2 + Vector3.new(0, math.sin(T.elecA * 1.7 + k) * 0.8, 0)
				FORK.zap(a, b, col, 0.075 * pulse, life * 0.9, 0)
			end
		end
		if isHover then
			for _ = 1, 3 do
				local d1 = Vector3.new(r(), r(), r())
				d1 = d1.Magnitude < 0.05 and Vector3.yAxis or d1.Unit
				local a = pos + d1 * (0.8 + math.random() * 0.5)
				local b = a + d1 * (2.2 + math.random() * 1.6) + Vector3.new(r(), r(), r()) * 0.7
				FORK.zap(a, b, col, 0.085 * pulse, life, math.random() < 0.25 and 1 or 0)
			end
			local hv = T.heading or root.CFrame.LookVector
			local hf = Vector3.new(hv.X, 0, hv.Z)
			if hf.Magnitude > 0.05 then
				hf = hf.Unit
				local hr = hf:Cross(Vector3.yAxis)
				if hr.Magnitude > 0.05 then sweepers(hr.Unit, -hf) end
			end
			if math.random() < (surgeOn and 0.75 or 0.35) then jumpArc() end
			return
		end
		local v = T.vel
		local fwd = v.Magnitude > 2 and v.Unit or (T.heading or root.CFrame.LookVector)
		local back = -fwd
		local right = fwd:Cross(Vector3.yAxis)
		local hasRight = right.Magnitude > 0.05
		if hasRight then right = right.Unit end
		local wave = math.sin(T.elecA * 1.3) -- trailing bolts wave coherently side to side instead of teleporting randomly each tick
		local a = pos + back * (0.6 + math.random() * 0.8) + Vector3.new(r(), r() * 0.6, r()) * 0.7 + (hasRight and right * (wave * 0.9) or Vector3.zero)
		local b = a + back * (3.5 + math.random() * 4) + Vector3.new(r(), r(), r()) * 1.6
		FORK.zap(a, b, col, 0.105 * pulse, life, ((T.boost or 0) > 0.2 or T.trick or math.random() < 0.35) and 1 or 0)
		if hasRight then
			sweepers(right, back)
			local sg = math.random() < 0.5 and 1 or -1
			local a3 = pos + right * (sg * (1.3 + math.random() * 1.1) + wave * 0.5) + back * (0.4 + math.random() * 0.8) + Vector3.new(0, r() * 0.7, 0) -- trailing bolt, right side (waving)
			local b3 = a3 + back * (3 + math.random() * 3.5) + Vector3.new(r(), r(), r()) * 1.4
			FORK.zap(a3, b3, col, 0.08 * pulse, life * 0.9, 0)
			local a4 = pos + right * (-sg * (1.3 + math.random() * 1.1) + wave * 0.5) + back * (0.4 + math.random() * 0.8) + Vector3.new(0, r() * 0.7, 0) -- trailing bolt, left side (waving in phase)
			local b4 = a4 + back * (3 + math.random() * 3.5) + Vector3.new(r(), r(), r()) * 1.4
			FORK.zap(a4, b4, col, 0.065 * pulse, life * 0.85, 0)
			local a2 = pos + right * sg * 1.1 + Vector3.new(0, 0.3 + math.random() * 0.6, 0) -- shoulder arc, same random side per tick
			local b2 = a2 + right * sg * (2 + math.random() * 2) + back * (1.5 + math.random() * 2.5) + Vector3.new(0, r() * 0.8, 0)
			FORK.zap(a2, b2, col, 0.085 * pulse, life * 0.9, 0)
		end
		if math.random() < (surgeOn and 0.8 or 0.4) then jumpArc() end
	end

	function FORK.zapStep(dt, col, speedFrac, isHover) -- the local player
		local _, root = charParts()
		if root then FORK.zapStepFor(S, root, dt, col, speedFrac, isHover) end
	end

	function FORK.auraFor(T, ch, root, dt, col, speedFrac, hovering) -- body light, ground strikes, boost shockwave
		local A = T.aura
		if not A then
			A = { groundT = 0, prevBoost = 0 }
			T.aura = A
			if FK.AuraLight ~= false then
				local l = Instance.new("PointLight")
				l.Name = "WP_FlightLight"
				l.Range, l.Brightness, l.Shadows, l.Color = 16 * GLOW.AuraRangeScale, 3 * GLOW.AuraLightScale, false, col
				l.Parent = root
				A.light = l
			end
		end
		A.flickT = (A.flickT or 0) - dt -- smoothed electric hum (a fresh random every frame was a 60Hz strobe)
		if A.flickT <= 0 then A.flickT = 0.07 + math.random() * 0.08 A.flickGoal = 0.75 + math.random() * 0.45 end
		A.flick = (A.flick or 1) + ((A.flickGoal or 1) - (A.flick or 1)) * (1 - math.exp(-22 * dt))
		local flick = A.flick
		if A.light and A.light.Parent then
			A.light.Color = col
			A.light.Range = (11 + 8 * speedFrac) * GLOW.AuraRangeScale
			A.light.Brightness = (hovering and 1.4 or (2.2 + 1.4 * speedFrac)) * flick * (1 + 0.35 * (T.surgeEnv or 0)) * GLOW.AuraLightScale -- tamed at speed/boost (was 3.5+3*speedFrac and +0.7 surge: blown-out glow when boosting); still surges with the body-electricity rhythm (zapStepFor sets T.surgeEnv just before this runs)
		end
		local lid = FORK.sfxAsset() or (FK.SfxIds or {}).Loop -- looping aura under the flyer, louder with speed
		if lid and FK.Sfx ~= false then
			if not (A.loop and A.loop.Parent) then
				local s = Instance.new("Sound")
				s.Name = "WP_FlightLoop"
				s.SoundId = lid
				s.Looped = true
				s.Volume = 0
				s.RollOffMode = Enum.RollOffMode.InverseTapered
				s.RollOffMinDistance, s.RollOffMaxDistance = 10, 90
				s.Parent = root
				s:Play()
				A.loop = s
			end
			local target = (hovering and 0.2 or (0.3 + 0.25 * speedFrac)) * (FK.SfxVolume or 0.6)
			A.loop.Volume += (target - A.loop.Volume) * (1 - math.exp(-6 * dt))
		end
		local boost = T.boost or 0
		if boost > 0.6 and A.prevBoost <= 0.6 then
			FORK.colRing(CFrame.lookAt(root.Position, root.Position + (T.heading or root.CFrame.LookVector)) * CFrame.Angles(0, PI / 2, 0), 30, col)
			FORK.radial(root.Position, col, 48)
			FORK.sfx(root, "zap", 1, 0.65, 1.0)
			FORK.sfx(root, "thunder", 0.4, 1.4, 1.2)
		end
		A.prevBoost = boost
		if FK.GroundArcs ~= false then
			A.groundT += dt
			local iv = hovering and 0.9 or math.max(0.26, 0.52 - 0.26 * speedFrac) -- volley interval for a random 1-3 bolt count (average 2)
			if A.groundT >= iv then
				A.groundT = 0
				A.rp = A.rp or RaycastParams.new()
				A.rp.FilterType = Enum.RaycastFilterType.Exclude
				A.rp.FilterDescendantsInstances = { ch, ensureFolder() }
				local hit = Workspace:Raycast(root.Position, Vector3.new(0, -2000, 0), A.rp) -- always reaches the ground, whatever the altitude
				if hit then
					local alt = (root.Position - hit.Position).Magnitude
					local center = hit.Position
					local spreadR = math.clamp(alt * 0.16, 3.5, 24) -- landing points fan out wider the higher you are
					local n = math.random(1, math.max(1, math.floor(FK.GroundVolley or 3))) -- random volley size, sometimes 1, sometimes 2, sometimes 3
					local baseThick = math.min(0.14 + alt * 0.0009, 0.24)
					local phase = math.random() * PI * 2
					for i = 1, n do
						local ang = phase + (i - 1) * (PI * 2 / n) + (math.random() - 0.5) * 0.9
						local dirv = Vector3.new(math.cos(ang), 0, math.sin(ang))
						local top = root.Position + dirv * (0.6 + math.random() * 0.8) + Vector3.new(0, -(1.2 + math.random() * 0.8), 0)
						local land = center + dirv * (spreadR * (0.35 + math.random() * 0.65)) + Vector3.new(0, 0.1, 0)
						local th = baseThick * (i == 1 and 1 or 0.8)
						FORK.zap(top, land, col, th, 0.24, 0)
						if i == 1 or i == 3 then -- impact forks on two of the bolts, splitting just above their landing points
							local fa = top:Lerp(land, 0.84) + Vector3.new((math.random() - 0.5) * 1.2, 0, (math.random() - 0.5) * 1.2)
							local fang = math.random() * PI * 2
							local foff = Vector3.new(math.cos(fang), 0, math.sin(fang)) * (2 + math.random() * 3)
							FORK.zap(fa, land + foff, col, th * 0.55, 0.17, 0)
						end
					end
					FORK.sfx(root, "zap", 0.5, 2.0 * (0.9 + 0.2 * math.random()), 0.3)
					FORK.colRing(CFrame.new(center + Vector3.new(0, 0.15, 0)) * CFrame.Angles(0, 0, PI / 2), 5 + 3 * speedFrac + spreadR * 0.3, col)
				end
			end
		end
	end

	function FORK.auraStep(dt, col, speedFrac, hovering) -- the local player
		local ch, root = charParts()
		if ch and root then FORK.auraFor(S, ch, root, dt, col, speedFrac, hovering) end
	end

	function FORK.destroyAuraFor(T)
		local A = T.aura
		if not A then return end
		T.aura = nil
		if A.light then A.light:Destroy() end
		if A.loop then
			local l = A.loop
			pcall(function() TweenService:Create(l, TweenInfo.new(0.35), { Volume = 0 }):Play() end)
			Debris:AddItem(l, 0.45)
		end
	end

	function FORK.destroyAura() FORK.destroyAuraFor(S) end

	function FORK.buildFxOn(ch, col, prefix) -- shared R15 + R6 lightning trail/emitter builder (used for local and synced script flyers)
		prefix = prefix or "WP_Flight"
		local list = {}
		local fx = RS:FindFirstChild("Effects") and RS.Effects:FindFirstChild("LightningFork")
		-- flight trails are electric ARC SEGMENTS trailing the hands/feet (spawned from limb position history in
		-- renderStep/updateRemoteFx), replacing the BlinkTrail ribbons (a ribbon streak texture on
		-- four swinging limbs reads as solid scarves). Entries keep the disposable shape destroyTrails expects (an
		-- Attachment to destroy); the limb itself is only referenced via the e.part hash field, never destroyed.
		local limbDefs = {
			{ "RightHand", 0 }, { "LeftHand", 0 }, { "RightFoot", 0 }, { "LeftFoot", 0 },
			{ "Right Arm", -0.65 }, { "Left Arm", -0.65 }, { "Right Leg", -0.65 }, { "Left Leg", -0.65 },
		}
		for _, def in ipairs(limbDefs) do
			local part = ch:FindFirstChild(def[1])
			if part and part:IsA("BasePart") then
				local att = Instance.new("Attachment")
				att.Name = prefix .. "ArcTrail"
				att.Position = Vector3.new(0, def[2], 0)
				att.Parent = part
				list[#list + 1] = { att, kind = "arctrail", part = part, hist = {}, zapT = math.random() * 0.1 }
			end
		end
		local function addEmitter(part, src, name, hoverRate, flightRate, sizeScale)
			if not (part and part:IsA("BasePart") and src and src:IsA("ParticleEmitter")) then return end
			local a = Instance.new("Attachment")
			a.Name = prefix .. "TrailFx_" .. name
			a.Parent = part
			local em = src:Clone()
			em.Name = prefix .. "Lightning" .. name
			em.Color = ColorSequence.new(col)
			if sizeScale then em.Size = NumberSequence.new(sizeScale) end
			em.Rate = hoverRate
			em.Enabled = false
			em.Parent = a
			list[#list + 1] = { em, a, kind = "emitter", hoverRate = hoverRate, flightRate = flightRate }
		end
		-- body sparks: small original arc sprites emitted OUTWARD from surface points across the torso/head (not stacked at the part centre, which only made a centre blob), locked to the part so they crawl over the body instead of trailing in space. Grow/shrink size curve so each spark pops and dies instead of hanging as a dot.
		local function addSpark(part, offset, src, name, hoverRate, flightRate, sizeMax)
			if not (part and part:IsA("BasePart") and src and src:IsA("ParticleEmitter")) then return end
			local a = Instance.new("Attachment")
			a.Name = prefix .. "SparkFx_" .. name
			a.Position = offset
			a.Parent = part
			local em = src:Clone()
			em.Name = prefix .. "BodySpark" .. name
			em.Color = ColorSequence.new(col)
			em.Rate = hoverRate
			em.Enabled = false
			em.LockedToPart = true
			em.Speed = NumberRange.new(6, 12)
			em.Lifetime = NumberRange.new(0.22, 0.5)
			em.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, sizeMax), NumberSequenceKeypoint.new(1, 0) })
			em.Parent = a
			list[#list + 1] = { em, a, kind = "emitter", hoverRate = hoverRate, flightRate = flightRate }
		end
		local root = ch:FindFirstChild("HumanoidRootPart")
		local torso = ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso") or root
		local rHand = ch:FindFirstChild("RightHand") or ch:FindFirstChild("Right Arm")
		local lHand = ch:FindFirstChild("LeftHand") or ch:FindFirstChild("Left Arm")
		if fx then -- dense original-particle body set: the game's own LightningFork emitters run continuously on the body, at rates around/above their authored burst rates (the BodyDensity knob in both render loops scales them further, local and remote alike)
			if root then
				addEmitter(root, fx:FindFirstChild("BlinkArc"), "BlinkArc", 4, 14, 0.55)
				addEmitter(root, fx:FindFirstChild("BlinkSpark"), "BlinkSpark", 4, 16, 0.55)
			end
			if torso then
				addEmitter(torso, fx:FindFirstChild("Crackle", true), "Crackle", 3, 12, nil) -- recursive: Crackle lives under Eyes (the old direct find returned nil, so it never emitted)
				addEmitter(torso, fx:FindFirstChild("Cloak"), "Cloak", 2, 7, nil)
				local chargeAtt = fx:FindFirstChild("Charge")
				addEmitter(torso, chargeAtt and chargeAtt:FindFirstChild("Charge"), "Charge", 3, 12, 0.5) -- original Charge glow, flattened to 0.5 like the other scaled emitters
				addEmitter(torso, fx:FindFirstChild("Absorb1", true), "Absorb", 3, 10, nil)
			end
			local strikeMain = fx:FindFirstChild("StrikeMain")
			local l1 = strikeMain and strikeMain:FindFirstChild("Lighting1")
			local strikeBolt = fx:FindFirstChild("StrikeBolt")
			local l2 = strikeBolt and strikeBolt:FindFirstChild("Lightning")
			if rHand and l1 then addEmitter(rHand, l1, "HandArcR", 2, 9, 0.35) end
			if lHand and l1 then addEmitter(lHand, l1, "HandArcL", 2, 9, 0.35) end
			if torso and l2 then addEmitter(torso, l2, "TorsoBolt", 2, 7, 0.4) end
			-- spark layer: rotating BlinkSpark/BlinkArc/Crackle sources over surface spots (back, shoulders, chest, waist, head-back)
			local sparkSrcs = { fx:FindFirstChild("BlinkSpark"), fx:FindFirstChild("BlinkArc"), fx:FindFirstChild("Crackle", true) }
			if torso then
				local spots = {
					Vector3.new(0, 0.6, 0.4), Vector3.new(-0.65, 0.55, 0.3), Vector3.new(0.65, 0.55, 0.3),
					Vector3.new(0, -0.45, 0.4), Vector3.new(0, 0.25, -0.45),
					Vector3.new(-0.55, -0.15, -0.4), Vector3.new(0.55, -0.15, -0.4),
				}
				for i, off in ipairs(spots) do
					local si = (i - 1) % 3 + 1
					addSpark(torso, off, sparkSrcs[si], "T" .. i, 4, 14, si == 3 and 0.7 or 1.15)
				end
			end
			local lowerTorso = ch:FindFirstChild("LowerTorso")
			if lowerTorso then addSpark(lowerTorso, Vector3.new(0, 0.25, 0.35), sparkSrcs[1], "Waist", 4, 13, 1.15) end
			local headPart = ch:FindFirstChild("Head")
			if headPart then addSpark(headPart, Vector3.new(0, 0.2, 0.3), sparkSrcs[3], "Head", 3, 9, 0.6) end
		elseif torso then
			local a = Instance.new("Attachment")
			a.Name = prefix .. "TrailFx_Spark"
			a.Parent = torso
			local em = Instance.new("ParticleEmitter")
			em.Name = prefix .. "LightningSpark"
			em.Color = ColorSequence.new(col)
			em.LightEmission = 1
			em.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0) })
			em.Lifetime = NumberRange.new(0.25, 0.45)
			em.Speed = NumberRange.new(4, 10)
			em.SpreadAngle = Vector2.new(180, 180)
			em.Rate = 8
			em.Enabled = false
			em.Parent = a
			list[#list + 1] = { em, a, kind = "emitter", hoverRate = 8, flightRate = 24 }
		end
		return list
	end

	-- arc-trail step shared by the local and remote render loops: sample the limb's
	-- position history every frame and spawn fading zap segments from its lagged position, so segments stream behind it
	function FORK.arcTrailStep(e, dt, on, speed, col)
		local part = e.part
		if not (part and part.Parent) then return end
		local now = os.clock()
		local hist = e.hist
		hist[#hist + 1] = { t = now, p = part.Position }
		while hist[1] and hist[1].t < now - 0.3 do table.remove(hist, 1) end
		e.zapT = (e.zapT or 0) - dt
		if on and col and e.zapT <= 0 and #hist > 1 then
			local lag = math.clamp(9 / math.max(speed, 1), 0.08, 0.25)
			local oldp = hist[1].p
			for hi = #hist, 1, -1 do if hist[hi].t <= now - lag then oldp = hist[hi].p break end end
			if (part.Position - oldp).Magnitude > 1.5 then
				FORK.zap(oldp, part.Position, col, 0.07 * (FK.TrailWidth or 1), FK.TrailLife or 0.16, 0)
				e.zapT = 0.11
			end
		end
	end

	function FORK.makeTrails(ch) -- R15 + R6 BlinkTrail ribbons + ambient & flight lightning emitters
		local col = FORK.color(sailorTool())
		S.forkCol = col -- latch the fork's colour for the whole flight (unequipping it mid-air must not turn the FX blue)
		S.wingCol, S.ringCol = col, col
		S.trails = FORK.buildFxOn(ch, col, "WP_Flight")
		S.trailCol = col
		S.forkFx = true
	end

	-- ---------- wing color + feathers ----------
	-- The feathers come from the wing effects the game already put on the character (WingVFXParts); no wing models are built here.
	-- Color: read live from the game's own "Wing" particle (Wing Left / Wing right), so feathers and trail always match the wings, including the weapon's color cycle.
	local featherOrig = setmetatable({}, { __mode = "k" }) -- emitter -> { Rate, Color, Size } exactly as the game made it

	local function refreshWingFx()
		local ch = lp.Character
		local feathers, stars, col = {}, {}, nil
		if ch then
			for _, d in ipairs(ch:GetDescendants()) do
				if d:IsA("ParticleEmitter") then
					if d.Name == "feather" and d.Parent and d.Parent.Name == "WingPart" then
						feathers[#feathers + 1] = d
					elseif d.Name == "Star30" and d.Parent and d.Parent.Name == "WingPart" then
						stars[#stars + 1] = d
					elseif not col and d.Name == "Wing" and d.Parent and (d.Parent.Name == "Wing Left" or d.Parent.Name == "Wing right") then
						local k = d.Color.Keypoints[1]
						col = k and k.Value or nil
					end
				end
			end
		end
		local ft = sailorTool()
		if FORK.isFork(ft) then
			S.forkCol = FORK.color(ft)
			col = S.forkCol -- the fork has no wings: its lightning colour drives trails, ghosts and sparks
		elseif S.forkFx and S.forkCol then
			col = S.forkCol -- fork unequipped mid-flight: keep the latched colour instead of falling back to blue
		end
		S.featherList, S.starList, S.wingCol, S.wingFxT = feathers, stars, col, os.clock()
	end

	local function featherList()
		if not S.featherList or os.clock() - (S.wingFxT or 0) > 0.4 then refreshWingFx() end
		return S.featherList
	end

	local function emitFeathers(n)
		if FORK.isFork(sailorTool()) then FORK.burst(n) return end
		n = math.floor(n * FK.FeatherBurstMult)
		for _, d in ipairs(featherList()) do pcall(d.Emit, d, n) end
	end

	local function emitStars(n)
		if FORK.isFork(sailorTool()) then FORK.burst(n * 0.5) return end
		featherList() -- also refreshes the star list
		for _, d in ipairs(S.starList or {}) do pcall(d.Emit, d, n) end
	end

	local function haloRing(grow) -- a vertical ring around the body, facing the heading
		local _, root = charParts()
		if root then ring(CFrame.lookAt(root.Position, root.Position + S.heading) * CFrame.Angles(0, PI / 2, 0), grow) end
	end

	-- every frame while flying: far more feathers, bigger, in the wings' color. On landing they go back exactly as the game made them.
	local function applyFeathers(flying)
		for _, d in ipairs(featherList()) do
			local o = featherOrig[d]
			if flying then
				if not o then
					o = { Rate = d.Rate, Color = d.Color, Size = d.Size }
					featherOrig[d] = o
				end
				d.Rate = FK.FeatherRate + FK.FeatherBoostRate * S.boost
				d.Size = NumberSequence.new(FK.FeatherSize)
				if S.wingCol then d.Color = ColorSequence.new(S.wingCol) end
			elseif o then
				d.Rate, d.Color, d.Size = o.Rate, o.Color, o.Size
				featherOrig[d] = nil
			end
		end
	end

	-- feather stream from hands and feet (replaces the old white-to-pink ribbons, which read as a jet exhaust): small feathers in the wings' color
	-- that stay in the air where you passed. S.trails keeps the { emitter, attachment } shape that the render step and destroyTrails already use.
	local function makeTrails(ch)
		refreshWingFx()
		S.forkFx = false
		if FORK.isFork(sailorTool()) then return FORK.makeTrails(ch) end
		local list = {}
		local col = S.wingCol or FK.WingColorFallback
		local src = S.featherList[1]
		local texture = (src and src.Texture ~= "" and src.Texture) or FK.FeatherTexture
		for _, n in ipairs({ "RightHand", "LeftHand", "RightFoot", "LeftFoot", "Right Arm", "Left Arm", "Right Leg", "Left Leg" }) do
			local part = ch:FindFirstChild(n)
			if part and part:IsA("BasePart") then
				local a = Instance.new("Attachment")
				a.Name = "WP_FlightTrail0"
				a.Parent = part
				local em = Instance.new("ParticleEmitter")
				em.Name = "WP_FlightTrailFeather"
				em.Texture = texture
				em.Color = ColorSequence.new(col)
				em.Size = NumberSequence.new({
					NumberSequenceKeypoint.new(0, FK.TrailSize * 0.6),
					NumberSequenceKeypoint.new(0.3, FK.TrailSize),
					NumberSequenceKeypoint.new(1, 0),
				})
				em.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.15, 0.15),
					NumberSequenceKeypoint.new(0.6, 0.3),
					NumberSequenceKeypoint.new(1, 1),
				})
				em.Lifetime = NumberRange.new(0.8, 1.3)
				em.Speed = NumberRange.new(0.3, 1.2)
				em.SpreadAngle = Vector2.new(30, 30)
				em.Rotation = NumberRange.new(0, 360)
				em.RotSpeed = NumberRange.new(-120, 120)
				em.Acceleration = Vector3.new(0, -1.5, 0)
				em.Drag = 1.5
				em.LightEmission = 0.5
				em.LightInfluence = 0
				em.ZOffset = 0.2
				em.LockedToPart = false
				em.Rate = FK.TrailRate
				em.Enabled = false
				em.Parent = a
				list[#list + 1] = { em, a }
			end
		end
		S.trails = list
		S.trailCol = col
	end

	local function destroyTrails()
		FORK.destroyAura()
		if not S.trails then return end
		for _, e in ipairs(S.trails) do
			for _, i in ipairs(e) do i:Destroy() end
		end
		S.trails = nil
	end

	-- ---------- flight constraints ----------
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.RespectCanCollide = true

	local function buildRig(root)
		local att = Instance.new("Attachment")
		att.Name = "WP_FlightAtt"
		att.Parent = root
		local lv = Instance.new("LinearVelocity")
		lv.Name = "WP_FlightLV"
		lv.Attachment0 = att
		lv.RelativeTo = Enum.ActuatorRelativeTo.World
		lv.MaxForce = math.huge
		lv.VectorVelocity = Vector3.zero
		lv.Parent = root
		local ao = Instance.new("AlignOrientation")
		ao.Name = "WP_FlightAO"
		ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
		ao.Attachment0 = att
		ao.RigidityEnabled = false
		ao.MaxTorque = math.huge
		ao.MaxAngularVelocity = math.huge
		ao.Responsiveness = 28
		ao.CFrame = root.CFrame.Rotation
		ao.Parent = root
		S.rig = { att = att, lv = lv, ao = ao }
	end

	local function destroyRig()
		for _, i in pairs(S.rig) do i:Destroy() end
		S.rig = {}
	end

	-- ---------- avatar animations ----------
	local function firstId(t, prefer)
		if type(t) ~= "table" then return nil end
		if prefer and type(t[prefer]) == "string" then return t[prefer] end
		local keys = {}
		for k, v in pairs(t) do
			if type(v) == "string" then keys[#keys + 1] = k end
		end
		table.sort(keys)
		return keys[1] and t[keys[1]] or nil
	end

	-- the pack chosen in the BundleAnimations tool (only when active via __BundleAnimCleanup or autoLoad)
	local function bundleIds()
		if not (isfile and readfile) then return nil end
		local ok, res = pcall(function()
			if not (isfile("BundleAnimations/config.json") and isfile("BundleAnimations/anims_cache.json")) then return nil end
			local cfg = HttpService:JSONDecode(readfile("BundleAnimations/config.json"))
			if env.__BundleAnimCleanup == nil and cfg.autoLoad ~= true then return nil end
			if cfg.lastMode == "mix" and type(cfg.mix) == "table" then
				-- "mix" mode of the BundleAnimations tool: each slot names its own bundle (hover = IdleAnimation slot, glide = RunAnimation slot)
				local cacheMix = HttpService:JSONDecode(readfile("BundleAnimations/anims_cache.json"))
				local function mixId(slot, prefer)
					local m = cfg.mix[slot]
					local bundle = type(m) == "table" and cacheMix[tostring(m.id)] or nil
					return type(bundle) == "table" and firstId(bundle[slot], prefer) or nil
				end
				local h, g, f = mixId("IdleAnimation", "Animation1"), mixId("RunAnimation", "RunAnim"), mixId("FallAnimation", "FallAnim")
				if h or g or f then return { Hover = h, Glide = g, Flip = f } end
				return nil
			end
			if cfg.lastMode ~= "bundle" or not cfg.lastBundle then return nil end
			local cache = HttpService:JSONDecode(readfile("BundleAnimations/anims_cache.json"))
			local b = cache[tostring(cfg.lastBundle)]
			if type(b) ~= "table" then return nil end
			return { Hover = firstId(b.IdleAnimation, "Animation1"), Glide = firstId(b.RunAnimation, "RunAnim"), Flip = firstId(b.FallAnimation, "FallAnim") }
		end)
		if ok then return res end
		return nil
	end

	local function animateId(ch, folderName, prefer)
		local an = ch:FindFirstChild("Animate")
		local f = an and an:FindFirstChild(folderName)
		if not f then return nil end
		local a = prefer and f:FindFirstChild(prefer)
		if a and a:IsA("Animation") and a.AnimationId ~= "" then return a.AnimationId end
		for _, c in ipairs(f:GetChildren()) do
			if c:IsA("Animation") and c.AnimationId ~= "" then return c.AnimationId end
		end
		return nil
	end

	local function isNonLocoAnim(ch, num)
		local an = ch:FindFirstChild("Animate")
		if an then
			for _, fn in ipairs({ "mood", "toolnone", "toolslash", "toollunge", "sit", "climb", "swim", "swimidle", "jump", "fall" }) do
				local f = an:FindFirstChild(fn)
				if f then
					for _, c in ipairs(f:GetChildren()) do
						if c:IsA("Animation") and c.AnimationId:match("(%d+)%s*$") == num then return true end
					end
				end
			end
		end
		return false
	end
	local function captureLiveTrack(ch, tr)
		if not (ch and tr and tr.Animation and tr.Looped) then return end
		local id = tr.Animation.AnimationId
		local num = id and id:match("(%d+)%s*$")
		if not num or STOCK_ANIM_IDS[num] or isNonLocoAnim(ch, num) then return end
		local hum = ch:FindFirstChildOfClass("Humanoid")
		local st = hum and hum:GetState()
		local H = Enum.HumanoidStateType
		local grounded = st == H.Running or st == H.RunningNoPhysics or st == H.Landed
		local rec = liveAnims[ch]
		if not rec then rec = {} liveAnims[ch] = rec end
		local pr = tr.Priority
		if (pr == Enum.AnimationPriority.Idle or pr == Enum.AnimationPriority.Core) and grounded then
			rec.Hover = id
		elseif pr == Enum.AnimationPriority.Movement and st ~= H.Freefall and st ~= H.Jumping then
			rec.Glide = id
		end
	end

	local function resolveAnimIds(ch, hum)
		local ids, src = {}, {}
		local isR6 = hum and hum.RigType == Enum.HumanoidRigType.R6
		local animator = hum and hum:FindFirstChildOfClass("Animator")
		if animator then
			-- Refresh Hover from currently playing looped Idle/Core track so stopped emotes are never kept
			local cur = liveAnims[ch]
			if cur then cur.Hover = nil end
			for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
				captureLiveTrack(ch, tr)
			end
		end
		local live = liveAnims[ch]
		local b = (not isR6) and FK.UseBundle == true and bundleIds() or nil
		local FALLBACK_ANIMS = isR6
			and { Hover = "rbxassetid://180435571", Glide = "rbxassetid://180426354" }
			or { Hover = "rbxassetid://85564489381760", Glide = "rbxassetid://78632293552542" }
		for _, name in ipairs(ANIM_NAMES) do
			local id, from = FK.Anim[name], "override"
			if not id and b and b[name] then id, from = b[name], "bundle" end
			local intended = (not isR6) and type(FK.IntendedAnims) == "table" and FK.IntendedAnims[name] or nil
			if not id and FK.PreferLiveAnims and live and live[name] then id, from = live[name], "live" end
			if not id and intended then id, from = intended, "intended" end
			if not id and live and live[name] then id, from = live[name], "live" end
			if not id then
				local slot = FK.AnimateSlots[name]
				id, from = animateId(ch, slot.folder, slot.prefer), "animate"
				if not id and name == "Glide" then
					id, from = animateId(ch, "walk", "WalkAnim"), "animate"
				end
				if name == "Flip" and id and (id:find("507767968", 1, true) or id:find("180436148", 1, true)) then id = nil end -- the stock fall pose is not a flip
			end
			if not id and FALLBACK_ANIMS[name] then id, from = FALLBACK_ANIMS[name], "fallback" end
			if id and (name ~= "Flip" or FK.TakeoffFlip) then ids[name], src[name] = id, from end
		end
		return ids, src, isR6
	end

	local L = nil -- inspect layer state while an inspect (transform) animation plays; see "transform (inspect) layer" below
	local function flightPriority(A)
		if A.throw or (L and S.flying) then return FK.ThrowFlightPriority end
		return FK.AnimPriority
	end

	-- ---------- throw while hovering or flying ----------
	-- The game's ThrowWeapon plays the tool's own "Animation" child (Action2, 0.4s, keys the whole body, its "Hit" marker releases the projectile).
	-- The flight tracks sit at Action4, so that animation was hidden. While it plays, it is raised to ThrowPriority and the flight tracks drop to
	-- ThrowFlightPriority, so the throw shows over the hover/glide pose and the flight underneath keeps running. Nothing of the game's throw is changed.
	local function setFlightPriority(A, p)
		if A.prioNow == p then return end
		A.prioNow = p
		for _, tr in pairs(A.tracks) do pcall(function() tr.Priority = p end) end
	end
	local function endThrow(A)
		local T = A.throw
		if not T then return end
		A.throw = nil
		pcall(function() T.track.Priority = T.prio0 end)
		setFlightPriority(A, flightPriority(A))
	end
	local function updateThrow(A)
		local T = A.throw
		if T then
			local tr = T.track
			local ok, playing = pcall(function() return tr.IsPlaying end)
			if not ok or not playing then
				endThrow(A)
				return
			end
			-- fade the layer out over the last ThrowFadeOut seconds so the flight pose does not pop back
			if not T.fading and tr.Length > 0 and tr.TimePosition >= tr.Length - FK.ThrowFadeOut then
				T.fading = true
				pcall(function() tr:AdjustWeight(0.001, FK.ThrowFadeOut) end)
			end
			return
		end
		if not FK.ThrowLayer then return end
		local tool = sailorTool()
		local anim = tool and tool:FindFirstChildOfClass("Animation")
		local animator = A.animator
		if not (anim and animator and animator.Parent) then return end
		for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
			if tr.Animation == anim and tr.IsPlaying and tr.TimePosition < math.max(tr.Length - FK.ThrowFadeOut, 0.05) then -- a finished track is still listed for a moment: only a playing one that has not reached its tail is a new throw
				A.throw = { track = tr, prio0 = tr.Priority, fading = false }
				setFlightPriority(A, FK.ThrowFlightPriority)
				tr.Priority = FK.ThrowPriority
				tr:AdjustWeight(S.glide > 0.5 and FK.ThrowWeightGlide or FK.ThrowWeightHover, FK.ThrowFadeIn)
				return
			end
		end
	end

	local function nearestBeaconIdx(col)
		if not col then return 1 end
		local bestIdx, bestD = 1, math.huge
		for i, c in ipairs(BEACON_COLORS) do
			local dr, dg, db = col.R - c.R, col.G - c.G, col.B - c.B
			local d = dr * dr + dg * dg + db * db
			if d < bestD then bestD, bestIdx = d, i end
		end
		return bestIdx
	end
	local localBeacon = { track = nil, yawTrack = nil, pitchTrack = nil, code = nil, ch = nil, isR6 = nil, throwUntil = 0, throwDir = nil, travelUntil = 0 }
	local THROW_ANCHOR_Y = 1.5
	local function computeThrowAimDir(root, tool)
		local h = tool and tool:FindFirstChild("Handle")
		local origin = (h and h:IsA("BasePart") and h.Position) or (root and root.Position)
		if not origin then return Vector3.new(0, 0, -1) end
		local okM, mouse = pcall(function() return lp:GetMouse() end)
		local hitPos = okM and mouse and mouse.Hit and mouse.Hit.Position
		if typeof(hitPos) == "Vector3" then
			local d = hitPos - origin
			if d.Magnitude >= 0.05 then return d.Unit end
		end
		local cam = Workspace.CurrentCamera
		if cam then
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			local ig = { lp.Character }
			for _, fn in ipairs({ "Projectiles", "ClientPets", "ToyHammerEffects", "WP_SailorFlightFx" }) do
				local f = Workspace:FindFirstChild(fn)
				if f then ig[#ig + 1] = f end
			end
			params.FilterDescendantsInstances = ig
			params.RespectCanCollide = true
			local look = cam.CFrame.LookVector
			local aim = Workspace:Raycast(cam.CFrame.Position, look * 300, params)
			local target = aim and aim.Position or (cam.CFrame.Position + look * 300)
			local d = target - origin
			if d.Magnitude >= 0.2 then return d.Unit end
		end
		return root and root.CFrame.LookVector or Vector3.new(0, 0, -1)
	end
	local function rootAnchoredAim(ch, root, origin, dir, pf)
		if not (ch and root and typeof(origin) == "Vector3" and typeof(dir) == "Vector3" and dir.Magnitude > 0.05) then
			return dir
		end
		local u = dir.Unit
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		local ig = { ch }
		for _, fn in ipairs({ "ClientCandySnow", "ToyHammerEffects", "WP_SailorFlightFx", "Projectiles" }) do
			local f = Workspace:FindFirstChild(fn)
			if f then ig[#ig + 1] = f end
		end
		if pf and not table.find(ig, pf) then ig[#ig + 1] = pf end
		rp.FilterDescendantsInstances = ig
		rp.RespectCanCollide = true
		local hit = Workspace:Raycast(origin, u * 150, rp)
		local targetPos = hit and hit.Position or (origin + u * 150)
		local anchor = root.Position + Vector3.new(0, THROW_ANCHOR_Y, 0)
		local fromAnchor = targetPos - anchor
		if fromAnchor.Magnitude < 0.2 then return u end
		local chk = Workspace:Raycast(anchor, fromAnchor, rp)
		if not chk or (chk.Position - targetPos).Magnitude < 1.5 then
			return fromAnchor.Unit
		end
		return u
	end
	local function stopAimTracks()
		for _, k in ipairs({ "yawTrack", "pitchTrack" }) do
			local t = localBeacon[k]
			localBeacon[k] = nil
			if t then
				pcall(function() t:Stop(0) end)
				pcall(function() t:Destroy() end)
			end
		end
	end
	local function forkInThrowMode(tool)
		if not FORK.isFork(tool) then return false end
		local tcfg = throwByTool[tool.Name]
		-- The Lightning Fork plays the SAME tool animation for a melee swing and for a throw,
		-- so the animation's Hit marker alone cannot tell them apart. The fork only really
		-- throws in throw form (config.throwWhenTransformed); a swing must never be announced
		-- to remote users or they draw a lightning bolt that was never thrown.
		if type(tcfg) == "table" and tcfg.throwWhenTransformed then
			return tool:GetAttribute("Transformed") == true
		end
		return true
	end
	local function markLocalThrow(explicitDir)
		local tool = sailorTool()
		if not FORK.isFork(tool) then return end
		local ch = lp.Character
		local root = ch and ch:FindFirstChild("HumanoidRootPart")
		local dir = explicitDir
		if not (typeof(dir) == "Vector3" and dir.Magnitude > 0.1) then
			local h = tool:FindFirstChild("Handle")
			local hPos = (h and h:IsA("BasePart") and h.Position) or (root and root.Position)
			dir = rootAnchoredAim(ch, root, hPos, computeThrowAimDir(root, tool), Workspace:FindFirstChild("Projectiles"))
		end
		localBeacon.throwDir = (typeof(dir) == "Vector3" and dir.Magnitude > 0.1) and dir.Unit or Vector3.new(0, 0, -1)
		-- hold the state-5 pulse a little longer than before (0.34 -> 0.46 s). The beacon and
		-- aim speeds replicate a network tick behind the animation, so a short pulse could be missed
		-- by observers and the remote bolt arrived late or not at all.
		localBeacon.throwUntil = os.clock() + 0.46

	end
	local function stopLocalBeacon()
		local bt = localBeacon.track
		localBeacon.track, localBeacon.code, localBeacon.ch, localBeacon.isR6, localBeacon.throwUntil, localBeacon.throwDir = nil, nil, nil, nil, 0, nil
		localBeacon.travelUntil = 0
		if bt then
			pcall(function() bt:Stop(0) end)
			pcall(function() bt:Destroy() end)
		end
		stopAimTracks()
	end
	local function updateLocalBeacon()
		if S.dead then stopLocalBeacon() return end
		local ch = lp.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		if not (ch and hum and hum.Health > 0) then stopLocalBeacon() return end
		local tool = sailorTool()
		if not FORK.isFork(tool) then stopLocalBeacon() return end
		local throwing = os.clock() < localBeacon.throwUntil
		local state = throwing and 5 or (S.flying and 4 or (tool:GetAttribute("Inspecting") == true and 2 or (tool:GetAttribute("Transformed") == true and 3 or 1)))
		if not throwing and os.clock() < (localBeacon.travelUntil or 0) then state = 6 end -- travel pulse (state 6 -> codes 36..42)
		local idx = nearestBeaconIdx(FORK.rawColor(tool))
		local code = (state - 1) * 7 + idx -- 1..35 (state 5 = throw)
		local isR6 = hum.RigType == Enum.HumanoidRigType.R6
		local animator = hum:FindFirstChildOfClass("Animator") or hum
		if throwing and localBeacon.throwDir then
			local d = localBeacon.throwDir
			local yaw = math.atan2(d.X, d.Z)
			local pitch = math.asin(math.clamp(d.Y, -1, 1))
			local yawSpd = 0.10 + ((yaw + PI) / (2 * PI)) * 0.62
			local pitchSpd = 0.10 + ((pitch + PI / 2) / PI) * 0.62
			local function ensureAim(field, id, spd)
				local tr = localBeacon[field]
				if tr and localBeacon.ch == ch and localBeacon.isR6 == isR6 then
					local okP, pl = pcall(function() return tr.IsPlaying end)
					if okP and pl then pcall(function() tr:AdjustSpeed(spd) end) return end
				end
				if tr then pcall(function() tr:Stop(0) tr:Destroy() end) end
				local a = Instance.new("Animation")
				a.AnimationId = "rbxassetid://" .. id
				local okA, ntr = pcall(function() return animator:LoadAnimation(a) end)
				a:Destroy()
				if okA and ntr then
					ntr.Priority = Enum.AnimationPriority.Core
					ntr.Looped = true
					pcall(function() ntr:Play(0, 0.005, spd) end)
					localBeacon[field] = ntr
				end
			end
			ensureAim("yawTrack", isR6 and AIM_YAW_R6 or AIM_YAW_R15, yawSpd)
			ensureAim("pitchTrack", isR6 and AIM_PITCH_R6 or AIM_PITCH_R15, pitchSpd)
		elseif localBeacon.yawTrack or localBeacon.pitchTrack then
			stopAimTracks()
		end
		if localBeacon.track and localBeacon.ch == ch and localBeacon.isR6 == isR6 then
			local okP, playing = pcall(function() return localBeacon.track.IsPlaying end)
			if okP and playing then
				if localBeacon.code ~= code then
					localBeacon.code = code
					pcall(function() localBeacon.track:AdjustSpeed(0.01 * code) end)
				end
				return
			end
		end
		local old = localBeacon.track
		if old then pcall(function() old:Stop(0) old:Destroy() end) end
		local ba = Instance.new("Animation")
		ba.AnimationId = "rbxassetid://" .. (isR6 and BEACON_ID_R6 or BEACON_ID_R15)
		local okB, btr = pcall(function() return animator:LoadAnimation(ba) end)
		ba:Destroy()
		if okB and btr then
			btr.Priority = Enum.AnimationPriority.Core
			btr.Looped = true
			pcall(function() btr:Play(0, 0.005, 0.01 * code) end)
			localBeacon.track, localBeacon.code, localBeacon.ch, localBeacon.isR6 = btr, code, ch, isR6
		end
	end
	flight.BeaconState = function() return localBeacon end
	flight.MarkTravel = function() localBeacon.travelUntil = os.clock() + 0.45 end -- called by the preview fork's travel

	local function stopAnims(fade)
		local A = S.anim
		S.anim = nil
		if not A then return end
		endThrow(A)
		for _, tr in pairs(A.tracks) do
			pcall(function() tr:Stop(fade) end)
			task.delay(fade + 0.1, function() pcall(function() tr:Destroy() end) end)
		end
		if A.emote then
			local et = A.emote
			A.emote = nil
			pcall(function() et:Stop(fade) end)
			task.delay(fade + 0.1, function() pcall(function() et:Destroy() end) end)
		end
		if A.flip then
			local ft = A.flip
			A.flip = nil
			pcall(function() ft:Stop(fade) end)
			task.delay(fade + 0.1, function() pcall(function() ft:Destroy() end) end)
		end
	end

	-- Animate stops its own tracks while the humanoid is PlatformStand, so the flight plays the avatar's animations itself
	local function startAnims(hum, ch)
		stopAnims(0)
		local animator = hum:FindFirstChildOfClass("Animator") or hum:WaitForChild("Animator", 1) or hum
		local ids, src, isR6 = resolveAnimIds(ch, hum)
		local A = { tracks = {}, ids = ids, src = src, animator = animator, isR6 = isR6 }
		for _, name in ipairs(ANIM_NAMES) do
			local id = ids[name]
			if id then
				local a = Instance.new("Animation")
				a.AnimationId = id
				local ok, tr = pcall(function() return animator:LoadAnimation(a) end)
				a:Destroy()
				if ok and tr then
					if name == "Flip" then
						tr.Priority = FK.FlipPriority
						tr.Looped = false
						A.flip = tr
					else
						tr.Priority = FK.AnimPriority
						tr.Looped = true
						tr:Play(FK.AnimFade, 0.001, 1)
						A.tracks[name] = tr
					end
				end
			end
		end
		if emoteInfo.state == "failed" then emoteInfo.state = "idle" resolveEmote() end -- one more try on the next flight
		if not isR6 and FK.TakeoffEmote and emoteInfo.animId then
			local ea = Instance.new("Animation")
			ea.AnimationId = emoteInfo.animId
			local okE, etr = pcall(function() return animator:LoadAnimation(ea) end)
			ea:Destroy()
			if okE and etr then
				etr.Priority = FK.FlipPriority
				etr.Looped = false
				A.emote = etr
			end
		end
		if next(A.tracks) == nil and not isR6 then return false end
		S.anim = A
		return true
	end

	-- hover <-> glide by speed; while boost is held the boost animation takes over and its
	-- playback speed follows the real boost speed ("flying animation pack" Run)
	local function updateAnims(dt)
		local A = S.anim
		if not A then return end
		local g = S.glide
		updateThrow(A)
		-- a track that never finished loading (Length 0: the asset was removed or is not loadable)
		-- is treated as absent, otherwise it would fade hover/glide out and leave the body unposed
		local boostTr = A.tracks.Boost
		local boostReady = false
		if boostTr then
			local okLen, len = pcall(function() return boostTr.Length end)
			boostReady = okLen and type(len) == "number" and len > 0
		end
		local b = boostReady and math.clamp(S.boost or 0, 0, 1) or 0
		b = b * math.clamp((S.speedNow - FK.Cruise * 0.55) / math.max(FK.Cruise * 0.45, 1), 0, 1)
		local want = { Hover = (1 - g) * (1 - b), Glide = g * (1 - b), Boost = b }
		if not A.tracks.Hover then want.Glide, want.Hover = want.Glide + want.Hover, 0 end
		if not A.tracks.Glide then want.Hover, want.Glide = want.Hover + want.Glide, 0 end
		-- the takeoff flip owns the whole body while it plays: hover/glide/boost fade out under it and back in as it fades
		local flipping = A.flipEnd ~= nil and os.clock() < A.flipEnd - FK.FlipFadeOut
		A.flipW = (A.flipW or 0) + ((flipping and 1 or 0) - (A.flipW or 0)) * (1 - math.exp(-25 * (dt or 1 / 60)))
		local k = 1 - A.flipW
		for name in pairs(want) do want[name] = want[name] * k end
		for name, tr in pairs(A.tracks) do
			pcall(function() tr:AdjustWeight(math.max(want[name] or 0, 0.001), 0) end)
		end
		local gt = A.tracks.Glide
		if gt then
			local f = math.clamp(S.speedNow / (FK.Cruise * FK.BoostMultiplier), 0, 1)
			-- the glide pose plays faster while steering sideways, which reads as a fancier turn
			pcall(function() gt:AdjustSpeed(lerpn(0.9, 1.45, f) * (1 + (FK.SteerAnimSpeed - 1) * (S.steerW or 0))) end)
		end
		local bt = A.tracks.Boost
		if bt and boostReady then
			-- 1x at cruise, BoostAnimSpeedMax at full boost. The target comes from the real speed so
			-- the clip ramps exactly as the body accelerates (not when Shift goes down), and it is
			-- smoothed so a bump or a collision does not make the pose stutter.
			local base = math.max(FK.Cruise, 1)
			local target = math.clamp((S.speedNow - base) / (base * math.max((FK.BoostMultiplier or 1.9) - 1, 0.01)), 0, 1) * math.clamp(S.boost or 0, 0, 1)
			S.boostAnimF = (S.boostAnimF or 0) + (target - (S.boostAnimF or 0)) * (1 - math.exp(-4 * (dt or 1 / 60)))
			pcall(function() bt:AdjustSpeed(lerpn(FK.BoostAnimSpeedMin or 1, FK.BoostAnimSpeedMax or 1.9, S.boostAnimF)) end)
		end
	end

	-- ---------- takeoff flip ----------
	-- plays the avatar's flip once (Core priority, over the hover/glide tracks) and returns how long the takeoff trick should last
	local function playFlip()
		local A = S.anim
		local tr = A and A.flip
		if not tr then return nil end
		local speeds = FK.TakeoffFlipSpeeds
		if type(speeds) ~= "table" or #speeds == 0 then
			speeds = {}
			for i = 1, math.max(math.floor(FK.TakeoffFlipCount or 1), 1) do speeds[i] = FK.FlipSpeed end
		end
		local count = #speeds
		pcall(function() tr.Looped = count > 1 end)
		if not pcall(function() tr:Play(FK.FlipFadeIn, 1, math.max(speeds[1], 0.05)) end) then return nil end
		local len = tr.Length > 0 and tr.Length or FK.FlipFallbackLength
		local starts, pers, dur = {}, {}, 0
		for i = 1, count do
			starts[i] = dur
			pers[i] = math.max(len / math.max(speeds[i], 0.05), 0.2)
			dur += pers[i]
		end
		A.flipEnd = os.clock() + dur
		for i = 2, count do -- every flip after the first runs at its own speed
			task.delay(starts[i], function()
				if S.anim ~= A or not S.flying then return end
				pcall(function() tr:AdjustSpeed(math.max(speeds[i], 0.05)) end)
			end)
		end
		if FK.TakeoffBursts then
			local function beat(grow, nFeathers, nStars)
				if S.anim ~= A or not S.flying then return end
				emitFeathers(nFeathers)
				emitStars(nStars)
				haloRing(grow)
				local _, r = charParts()
				if r then ring(CFrame.new(r.Position - Vector3.new(0, 2.6, 0)) * CFrame.Angles(0, 0, PI / 2), grow * 0.8) end
				S.punch = (S.punch or 0) + (FK.TakeoffBeatPunch or 0)
			end
			for i = 1, count do
				task.delay(starts[i] + pers[i] * 0.5, function() beat(22 + 6 * i, 22, 14) end)
			end
			task.delay(dur, function() beat(44, 40, 30) end)
		end
		task.delay(math.max(dur - FK.FlipFadeOut, 0), function()
			if S.anim == A and tr.IsPlaying then pcall(function() tr:Stop(FK.FlipFadeOut) end) end
		end)
		return dur
	end

	-- ---------- takeoff emote segment ----------
	-- plays FK.TakeoffEmote.Start..Stop of the emote over the hover pose and returns how long the takeoff trick lasts, or nil when the emote track is not available
	local function playEmote()
		local A = S.anim
		local E = FK.TakeoffEmote
		if not (A and E) then return nil end
		local speed = math.max(E.Speed or 1, 0.05)
		local from = math.max(E.Start or 0, 0)
		local to = math.max(E.Stop or (from + 1), from + 0.2)
		local dur = (to - from) / speed
		local fadeOut = math.min(E.FadeOut or 0.35, dur * 0.6)
		local tr = A.emote
		if A.isR6 then
			-- R6 rigs cannot play the R15 emote asset; updateR6Pose drives a matching superhero lift curve procedurally
			tr = nil
		else
			if not tr then return nil end
			if not pcall(function()
				tr:Play(E.FadeIn or 0.08, 1, speed)
				tr.TimePosition = from
			end) then return nil end
		end
		-- hover/glide fade out under the emote and come back exactly while it fades
		A.flipEnd = os.clock() + dur - fadeOut + FK.FlipFadeOut
		if FK.TakeoffBursts then
			local function beat(grow, nFeathers, nStars, bolts)
				if S.anim ~= A or not S.flying then return end
				emitFeathers(nFeathers)
				emitStars(nStars)
				haloRing(grow)
				local _, r = charParts()
				if r and bolts then
					local col = (S.forkFx and S.forkCol) or FORK.color(sailorTool())
					S.ringCol = col
					FORK.zap(r.Position - Vector3.new(0, 3, 0), r.Position + Vector3.new(0, 26, 0), col, 0.35, 0.42, 2)
					FORK.burst(48)
				end
				S.punch = (S.punch or 0) + (FK.TakeoffBeatPunch or 0)
			end
			task.delay(dur * 0.42, function() beat(22, 22, 14, true) end)
			task.delay(dur * 0.88, function() beat(30, 36, 26, true) end)
		end
		if tr then
			task.delay(math.max(dur - fadeOut, 0), function()
				if S.anim == A and tr.IsPlaying then pcall(function() tr:Stop(fadeOut) end) end
			end)
		end
		return dur
	end

	-- ---------- transform (inspect) layer ----------
	-- The inspect (transform) animation keys every joint, legs and LowerTorso included, so walking or flying during it froze the legs in the inspect pose,
	-- and at Action it tied 50/50 with Action-authored pack animations. Animations can't be masked per joint, so the legs are re-posed after the Animator:
	-- each Stepped the lower-body Motor6D.Transform is rebuilt from the locomotion animations' own keyframes, sampled at their live TimePosition.
	local KSP = game:GetService("KeyframeSequenceProvider")
	local LOWER_POSES = { LowerTorso = true, LeftUpperLeg = true, LeftLowerLeg = true, LeftFoot = true, RightUpperLeg = true, RightLowerLeg = true, RightFoot = true }
	local LOCO_FOLDERS = { "walk", "run", "idle", "jump", "fall", "climb", "swim", "swimidle" }
	local PRIO_RANK = { Core = 0, Idle = 1, Movement = 2, Action = 3, Action2 = 4, Action3 = 5, Action4 = 6 }
	local EASE_STYLE = { Linear = Enum.EasingStyle.Linear, Cubic = Enum.EasingStyle.Cubic, CubicV2 = Enum.EasingStyle.Cubic, Elastic = Enum.EasingStyle.Elastic, Bounce = Enum.EasingStyle.Bounce }
	local ksCache, ksPending = {}, {} -- id -> { poses = { [poseName] = { key,... } } } | false when the fetch failed

	local function idKey(id)
		return id and tostring(id):match("(%d+)%s*$") or nil
	end

	local function loadKs(id)
		local key = idKey(id)
		if not key then return nil end
		local c = ksCache[key]
		if c ~= nil then return c or nil end
		if ksPending[key] then return nil end
		ksPending[key] = true
		task.spawn(function()
			local ok, res = pcall(function()
				local ks = KSP:GetKeyframeSequenceAsync("rbxassetid://" .. key)
				local poses = {}
				local kfs = ks:GetKeyframes()
				table.sort(kfs, function(a, b) return a.Time < b.Time end)
				for _, kf in ipairs(kfs) do
					for _, p in ipairs(kf:GetDescendants()) do
						if p:IsA("Pose") and LOWER_POSES[p.Name] and p.Weight > 0 then
							local list = poses[p.Name]
							if not list then list = {} poses[p.Name] = list end
							list[#list + 1] = {
								t = kf.Time, cf = p.CFrame, hold = p.EasingStyle.Name == "Constant",
								style = EASE_STYLE[p.EasingStyle.Name], dir = Enum.EasingDirection[p.EasingDirection.Name],
							}
						end
					end
				end
				ks:Destroy()
				return { poses = poses }
			end)
			ksCache[key] = ok and res or false
			ksPending[key] = nil
		end)
		return nil
	end

	local function samplePose(list, t)
		local n = #list
		if n == 0 then return nil end
		if n == 1 or t <= list[1].t then return list[1].cf end
		if t >= list[n].t then return list[n].cf end
		for i = 1, n - 1 do
			local a, b = list[i], list[i + 1]
			if t < b.t then
				if a.hold then return a.cf end
				local span = b.t - a.t
				local x = span > 0 and (t - a.t) / span or 1
				if a.style and a.style ~= Enum.EasingStyle.Linear then x = TweenService:GetValue(x, a.style, a.dir or Enum.EasingDirection.In) end
				return a.cf:Lerp(b.cf, x)
			end
		end
		return list[n].cf
	end

	local function locoIds(ch)
		local set = {}
		local an = ch:FindFirstChild("Animate")
		if not an then return set end
		for _, fn in ipairs(LOCO_FOLDERS) do
			local f = an:FindFirstChild(fn)
			if f then
				for _, a in ipairs(f:GetChildren()) do
					local k = a:IsA("Animation") and idKey(a.AnimationId)
					if k then set[k] = true end
				end
			end
		end
		return set
	end

	local function refreshFlightPriority()
		local A = S.anim
		if A and not A.throw then setFlightPriority(A, flightPriority(A)) end
	end

	local function applyLayerPriority()
		local l = L
		if not l then return end
		local want = S.flying and FK.InspectFlightPriority or FK.InspectPriority
		if l.prio ~= want then
			l.prio = want
			pcall(function() l.track.Priority = want end)
		end
		refreshFlightPriority()
	end

	-- any inspect animation of the tool in hand (preview or real), not only the Sailor's
	local function onAnimationPlayed(track)
		if not FK.InspectLayer or S.dead then return end
		local ch = lp.Character
		local tool = ch and ch:FindFirstChildOfClass("Tool")
		local anim = track.Animation
		if not (tool and anim) then return end
		local id = inspectIdOf(tool.Name) or inspectIdOf(tool:GetAttribute(KEY_ATTR) or "")
		if not (id and anim.AnimationId:find(tostring(id), 1, true)) then return end
		local motors = {}
		for _, j in ipairs(ch:GetDescendants()) do -- Motor6D rigs and the physics-joint rig (AnimationConstraint): both carry the animated Transform
			local part1 = (j:IsA("Motor6D") and j.Part1) or (j:IsA("AnimationConstraint") and j.Attachment1 and j.Attachment1.Parent) or nil
			if part1 and part1.Parent == ch and LOWER_POSES[part1.Name] then motors[part1.Name] = j end
		end
		if not motors.LowerTorso then return end -- R15 only
		L = { track = track, ch = ch, motors = motors, m = 0, loco = locoIds(ch) }
		for k in pairs(L.loco) do loadKs(k) end
		if S.anim then for _, aid in pairs(S.anim.ids) do loadKs(aid) end end
		applyLayerPriority()
	end

	local R6_JOINTS = { "RootJoint", "Neck", "Left Shoulder", "Right Shoulder", "Left Hip", "Right Hip" }
	local function updateR6Pose()
		if not (S.flying or S.mode == "land") then return end
		local A = S.anim
		if not (A and A.isR6) then return end
		local ch = lp.Character
		if not ch then return end
		local torso = ch:FindFirstChild("Torso")
		local root = ch:FindFirstChild("HumanoidRootPart")
		if not (torso and root) then return end
		local joints = {}
		for _, jn in ipairs(R6_JOINTS) do
			local j = root:FindFirstChild(jn) or torso:FindFirstChild(jn)
			if j and j:IsA("Motor6D") then joints[jn] = j end
		end
		local g = S.glide or 0
		local w = S.mode == "land" and math.max(0, 1 - (os.clock() - S.landT) / 0.34) or 1
		local tr = S.takeoffPhase
		local isEmote = tr and tr.name == "TakeoffEmote"
		local hId = A.ids and A.ids.Hover or ""
		local gId = A.ids and A.ids.Glide or ""
		local isStockR6 = (A.src and A.src.Hover == "fallback") or (hId:find("180435571", 1, true) ~= nil and (gId == "" or gId:find("180426354", 1, true) ~= nil))
		if not isEmote and not isStockR6 then return end
		local lift = 0
		if isEmote then
			local p = math.clamp((os.clock() - tr.t0) / math.max(tr.dur, 0.01), 0, 1)
			lift = math.sin(p * PI)
			g = math.max(g, smooth((p - 0.15) / 0.7) * 0.85)
		end
		local function blend(name, target)
			local j = joints[name]
			if j then j.Transform = j.Transform:Lerp(target, w) end
		end
		local pitch = -(0.12 + 0.55 * g + 0.4 * lift)
		local armSweep = 0.25 + 0.45 * g + 0.5 * lift
		local legTuck = 0.18 + 0.25 * g + 0.3 * lift
		blend("RootJoint", CFrame.new(0, 0.15 * lift, 0) * CFrame.Angles(pitch, 0, 0))
		blend("Neck", CFrame.Angles(-pitch * 0.55, 0, 0))
		blend("Left Shoulder", CFrame.Angles(-armSweep, 0, -0.22 - 0.15 * lift))
		blend("Right Shoulder", CFrame.Angles(-armSweep, 0, 0.22 + 0.15 * lift))
		blend("Left Hip", CFrame.Angles(-legTuck, 0, -0.06))
		blend("Right Hip", CFrame.Angles(-legTuck * 0.7, 0, 0.06))
	end

	local function layerStep(dt)
		updateR6Pose()
		local l = L
		if not l then return end
		local ch = lp.Character
		local ok, playing = pcall(function() return l.track.IsPlaying end)
		if not ok or not playing or ch ~= l.ch then
			L = nil
			refreshFlightPriority()
			return
		end
		applyLayerPriority()
		local hum = ch:FindFirstChildOfClass("Humanoid")
		if not hum then return end
		local H = Enum.HumanoidStateType
		local st = hum:GetState()
		local grounded = st == H.Running or st == H.RunningNoPhysics or st == H.Landed
		local flyingNow = S.flying or S.mode == "land"
		local want = (flyingNow or not grounded or hum.MoveDirection.Magnitude > 0.05) and 1 or 0
		l.m += (want - l.m) * (1 - math.exp(-FK.InspectLayerBlend * dt))
		if l.m < 0.01 then return end
		local src = {}
		if flyingNow then
			local A = S.anim
			if A then
				for name, tr in pairs(A.tracks) do
					local c = loadKs(A.ids[name])
					if c then src[#src + 1] = { c = c, t = tr.TimePosition, w = tr.WeightCurrent, p = 0 } end
				end
			end
		else
			local animator = hum:FindFirstChildOfClass("Animator")
			if animator then
				for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
					local k = tr ~= l.track and tr.Animation and idKey(tr.Animation.AnimationId)
					if k and l.loco[k] then
						local c = loadKs(k)
						if c then src[#src + 1] = { c = c, t = tr.TimePosition, w = tr.WeightCurrent, p = PRIO_RANK[tr.Priority.Name] or 0 } end
					end
				end
			end
		end
		if #src == 0 then return end -- locomotion keyframes not loaded (yet): the legs keep the inspect pose
		for name, motor in pairs(l.motors) do
			if motor.Parent then
				local best, acc, sum = -1, nil, 0
				for _, sc in ipairs(src) do
					local list = sc.c.poses[name]
					if list and sc.w > 0.01 and sc.p >= best then
						local cf = samplePose(list, sc.t)
						if cf then
							if sc.p > best then best, acc, sum = sc.p, nil, 0 end
							sum += sc.w
							acc = acc and acc:Lerp(cf, sc.w / sum) or cf
						end
					end
				end
				if acc then motor.Transform = motor.Transform:Lerp(acc, l.m) end
			end
		end
	end
	for _, aid in pairs(FK.Anim) do loadKs(aid) end

	-- ---------- rigid wings ----------
	-- The game's wing sprites are two "Wing" emitters on the UpperTorso attachments "Wing Left" / "Wing right". They ride the animated torso, so they swayed with the
	-- hover/glide animations and stayed behind in the flip. While flying, copies of the two emitters sit on an invisible anchor that is set every frame, after the animation:
	-- * rigid pose: the torso's AVERAGE pose against the root (measured for the two animation ids in FK.WingPin), blended between hover and glide only when the body really
	-- switches pose (hysteresis), so the wings neither sway with the run cycle nor slide with every speed change;
	-- * flip: the anchor locks onto the live torso while the takeoff flip plays, so the wings stay attached to the body;
	-- * other animation ids: the wing pose is the torso's pose against the root, smoothed over FK.WingFallbackTau seconds.
	-- The game's own emitters are cleared and muted while the copies run (a wing the game switches on is muted at once, so nothing doubles) and restored on landing.
	local function destroyWingPin()
		local P = S.wingPin
		if not P then return end
		S.wingPin = nil
		for _, e in ipairs(P.list) do
			if e.conn then e.conn:Disconnect() e.conn = nil end
			if e.orig and e.orig.Parent then e.orig.Enabled = e.enabled0 end
			if e.cloneEm then e.cloneEm.Enabled = false end
		end
		local anchor, ut = P.anchor, P.ut
		if anchor and anchor.Parent then
			if ut and ut.Parent then
				-- the copies' last sprites fade out while following the body instead of hanging in the air
				anchor.Anchored = false
				local w = Instance.new("Weld")
				w.Part0, w.Part1, w.C0 = ut, anchor, ut.CFrame:ToObjectSpace(anchor.CFrame)
				w.Parent = anchor
				Debris:AddItem(anchor, 1.5)
			else
				anchor:Destroy()
			end
		end
	end

	local function buildWingPin(ch)
		destroyWingPin()
		S.wingPinNote = nil
		if not FK.WingsRigid or FK.WingMode ~= "Pinned" then S.wingPinNote = "wings: the game's own, welded to the torso" return end
		local ut = ch:FindFirstChild("UpperTorso")
		if not ut then S.wingPinNote = "wings left as the game made them: no UpperTorso (R6)" return end
		local root = ch:FindFirstChild("HumanoidRootPart")
		if not root then return end
		local list = {}
		for _, n in ipairs({ "Wing Left", "Wing right" }) do
			local a = ut:FindFirstChild(n)
			local e = a and a:IsA("Attachment") and a:FindFirstChild("Wing")
			if e and e:IsA("ParticleEmitter") then list[#list + 1] = { att = a, orig = e } end
		end
		if #list == 0 then S.wingPinNote = "wings left as the game made them: wing emitters not found" return end
		local fx = ensureFolder()
		for _, old in ipairs(fx:GetChildren()) do
			if old.Name == "WP_WingAnchor" then old:Destroy() end -- a copy still fading from the last flight would show a second pair of wings
		end
		local pin, ids = FK.WingPin, S.anim and S.anim.ids
		local calibrated = pin ~= nil and ids ~= nil and ids.Hover == pin.HoverId and ids.Glide == pin.GlideId
		local anchor = Instance.new("Part")
		anchor.Name = "WP_WingAnchor"
		anchor.Anchored, anchor.CanCollide, anchor.CanQuery, anchor.CanTouch, anchor.CastShadow, anchor.Massless = true, false, false, false, false, true
		anchor.Transparency = 1
		anchor.Size = Vector3.new(0.2, 0.2, 0.2)
		anchor.CFrame = ut.CFrame -- starts on the torso, where the game's wings were: no jump at takeoff
		anchor.Parent = fx
		local P = { anchor = anchor, ut = ut, list = list, follow = 1, wg = 0, wgTarget = 0, calibrated = calibrated, rel = root.CFrame:ToObjectSpace(ut.CFrame) }
		S.wingPin = P
		for _, e in ipairs(list) do
			local c = e.att:Clone()
			c.Name = e.att.Name .. " (rigid)"
			c.Parent = anchor
			e.cloneEm = c:FindFirstChild("Wing")
			e.clone, e.base = c, e.att.CFrame -- the copy's local CFrame is rewritten every frame to keep the wing root on the live torso
			e.enabled0 = e.orig.Enabled
			if e.cloneEm then e.cloneEm.Enabled = e.enabled0 end
			e.mute = true
			e.orig.Enabled = false
			pcall(function() e.orig:Clear() end) -- sprites the game already emitted would show next to the copy for up to a second
			e.mute = false
			e.conn = e.orig:GetPropertyChangedSignal("Enabled"):Connect(function()
				if e.mute or S.wingPin ~= P then return end
				e.enabled0 = e.orig.Enabled -- what the game wants: the copy mirrors it, the original stays muted
				if e.cloneEm then e.cloneEm.Enabled = e.enabled0 end
				if e.enabled0 then
					e.mute = true
					e.orig.Enabled = false
					e.mute = false
				end
			end)
		end
		if not calibrated then S.wingPinNote = "wings: smoothed against the body (the calibrated pose is for other animation ids)" end
	end

	local function updateWingPin(dt)
		local P = S.wingPin
		if not P then return end
		local ch, root = charParts()
		local ut = P.ut
		if not (ch and root and ut and ut.Parent and P.anchor.Parent) then destroyWingPin() return end
		local A = S.anim
		local flipping = FK.WingsFollowFlip and A ~= nil and A.flipEnd ~= nil and os.clock() < A.flipEnd
		local k = flipping and FK.WingFlipFollow or FK.WingPinBlend
		P.follow += ((flipping and 1 or 0) - P.follow) * (1 - math.exp(-k * dt))
		local rel
		if P.calibrated then
			local pin = FK.WingPin
			local gt = math.clamp(S.glide, 0, 1)
			local lt = FK.WingPoseLatch
			if lt and not FK.WingsFrozen then
				if P.latch == nil then P.latch = gt > 0.5 end
				if P.latch and gt < lt[1] then P.latch = false elseif not P.latch and gt > lt[2] then P.latch = true end
				gt = P.latch and 1 or 0
			end
			if FK.WingsFrozen then gt = FK.WingFrozenPose == "Glide" and 1 or 0 end
			P.wgTarget = gt
			P.wg += (gt - P.wg) * (1 - math.exp(-FK.WingPoseRate * dt))
			rel = pin.Hover:Lerp(pin.Glide, smooth(P.wg))
		else
			local cur = root.CFrame:ToObjectSpace(ut.CFrame)
			if flipping then P.rel = cur else P.rel = P.rel:Lerp(cur, 1 - math.exp(-dt / math.max(FK.WingFallbackTau, 0.02))) end
			rel = P.rel
		end
		local rigid = root.CFrame * rel
		local keep = math.clamp(FK.WingSwayKeep or 0, 0, 1)
		if keep > 0 and P.calibrated then rigid = rigid:Lerp(ut.CFrame, keep) end
		local target = P.follow > 0.999 and ut.CFrame or ut.CFrame:Lerp(rigid, 1 - P.follow)
		if FK.WingRootsOnBody then
			local fa = FK.WingFollowAngle
			if fa and P.calibrated and P.follow < 0.999 then
				-- the more the live torso leaves the rigid pose (a pose change, a trick) the more the wings follow it: still while the body only sways, never detached when it really moves
				local r = ut.CFrame:ToObjectSpace(target)
				local err = math.deg(math.acos(math.clamp((r.RightVector.X + r.UpVector.Y - r.LookVector.Z - 1) / 2, -1, 1)))
				local w = smooth((err - fa[1]) / math.max(fa[2] - fa[1], 1e-3))
				P.fw = (P.fw or 0) + (w - (P.fw or 0)) * (1 - math.exp(-14 * dt))
				target = target:Lerp(ut.CFrame, P.fw)
			end
			local anchorCF = CFrame.new(ut.Position) * target.Rotation
			P.anchor.CFrame = anchorCF
			for _, e in ipairs(P.list) do
				if e.clone and e.base then
					local live = ut.CFrame:PointToWorldSpace(e.base.Position)
					e.clone.CFrame = CFrame.new(anchorCF:PointToObjectSpace(live)) * e.base.Rotation
				end
			end
		else
			P.anchor.CFrame = target
		end
	end

	-- ---------- wing alignment, rigid on the back ----------
	local wingAlign = { base = setmetatable({}, { __mode = "k" }), k = 0, wg = 0, follow = 1, fwR = 0, fwP = 0 }
	local WING_ATTACHMENTS = { "Wing Left", "Wing right" }
	local function restoreWingAlign()
		for att, base in pairs(wingAlign.base) do
			if att.Parent then att.CFrame = base end
		end
		table.clear(wingAlign.base)
		wingAlign.k, wingAlign.wg, wingAlign.follow, wingAlign.fwR, wingAlign.fwP = 0, 0, 1, 0, 0
		wingAlign.latch, wingAlign.rel = nil, nil
	end
	-- the torso's average pose against the root: the pose the wings keep
	local function wingRigidRel(dt, root, ut)
		local W = wingAlign
		local pin, ids = FK.WingPin, S.anim and S.anim.ids
		if pin and ids and ids.Hover == pin.HoverId and ids.Glide == pin.GlideId then
			local gt = math.clamp(S.glide, 0, 1)
			local lt = FK.WingPoseLatch
			if lt and not FK.WingsFrozen then
				if W.latch == nil then W.latch = gt > 0.5 end
				if W.latch and gt < lt[1] then W.latch = false elseif not W.latch and gt > lt[2] then W.latch = true end
				gt = W.latch and 1 or 0
			end
			if FK.WingsFrozen then gt = FK.WingFrozenPose == "Glide" and 1 or 0 end
			W.wg += (gt - W.wg) * (1 - math.exp(-FK.WingPoseRate * dt))
			return pin.Hover:Lerp(pin.Glide, smooth(W.wg))
		end
		local cur = root.CFrame:ToObjectSpace(ut.CFrame)
		W.rel = W.rel and W.rel:Lerp(cur, 1 - math.exp(-dt / math.max(FK.WingFallbackTau, 0.02))) or cur
		return W.rel
	end
	local function updateWingAlign(dt)
		local gliding = S.flying or S.mode == "land"
		local ch, root = charParts()
		local ut = ch and ch:FindFirstChild("UpperTorso")
		if not (FK.WingGlideAlign and FK.WingMode == "Glued" and gliding and root and ut) then
			if next(wingAlign.base) then restoreWingAlign() end
			return
		end
		local W = wingAlign
		W.k += (math.clamp(S.glide, 0, 1) - W.k) * (1 - math.exp(-FK.WingAlignRate * dt))
		local g = smooth(W.k)
		local liveCF = ut.CFrame
		local liveRot = liveCF.Rotation
		-- each wing root and orientation in the torso's own frame (the game's pose, moved and tilted for the glide)
		local entries = {}
		for _, n in ipairs(WING_ATTACHMENTS) do
			local att = ut:FindFirstChild(n)
			if att and att:IsA("Attachment") then
				local base = W.base[att]
				if not base then
					base = att.CFrame
					W.base[att] = base
				end
				local sideZ = base.Z >= 0 and 1 or -1
				local sx = base.X >= 0 and 1 or -1
				local aligned = CFrame.Angles(0, -sx * math.rad(FK.WingGlideDihedral or 0), 0) * CFrame.Angles(math.rad(FK.WingGlideIncline or 0), 0, 0) * base.Rotation
				entries[#entries + 1] = {
					att = att,
					pos = Vector3.new(base.X, base.Y, lerpn(base.Z, sideZ * FK.WingGlideBackZ, g)),
					rot = base.Rotation:Lerp(aligned, g),
				}
			end
		end
		local rigidCF, wr, wp = nil, 1, 1 -- wr / wp: 0 = fully on the average pose, 1 = fully on the live torso
		if FK.WingRigid and #entries > 0 then
			local A = S.anim
			local flipping = FK.WingsFollowFlip and A ~= nil and A.flipEnd ~= nil and os.clock() < A.flipEnd
			W.follow += ((flipping and 1 or 0) - W.follow) * (1 - math.exp(-(flipping and FK.WingFlipFollow or FK.WingPinBlend) * dt))
			rigidCF = root.CFrame * wingRigidRel(dt, root, ut)
			local r = liveRot:Inverse() * rigidCF.Rotation
			local errRot = math.deg(math.acos(math.clamp((r.RightVector.X + r.UpVector.Y - r.LookVector.Z - 1) / 2, -1, 1)))
			local errPos = 0
			for _, e in ipairs(entries) do
				local d = (liveCF:PointToWorldSpace(e.pos) - rigidCF:PointToWorldSpace(e.pos)).Magnitude
				if d > errPos then errPos = d end
			end
			local lr, lq = FK.WingRigidRot, FK.WingRigidPos
			local tR = smooth((errRot - lr[1]) / math.max(lr[2] - lr[1], 1e-3))
			local tP = smooth((errPos - lq[1]) / math.max(lq[2] - lq[1], 1e-3))
			local kk = 1 - math.exp(-FK.WingRigidRate * dt)
			W.fwR += (tR - W.fwR) * kk
			W.fwP += (tP - W.fwP) * kk
			wr = math.max(W.follow, W.fwR)
			wp = math.max(W.follow, W.fwP)
		end
		for _, e in ipairs(entries) do
			local worldPos, refRot = liveCF:PointToWorldSpace(e.pos), liveRot
			if rigidCF then
				worldPos = worldPos:Lerp(rigidCF:PointToWorldSpace(e.pos), 1 - wp)
				refRot = rigidCF.Rotation:Lerp(liveRot, wr)
			end
			e.att.CFrame = CFrame.new(liveCF:PointToObjectSpace(worldPos)) * (liveRot:Inverse() * refRot * e.rot)
		end
	end

	-- ---------- state changes ----------
	local function restoreFov()
		local cam = workspace.CurrentCamera
		if cam and S.fov0 and cam.CameraType ~= Enum.CameraType.Scriptable then cam.FieldOfView = S.fov0 end
		S.fov0 = nil
	end

	local function restoreHumanoid()
		if not S.humTouched then return end
		S.humTouched = false
		local ch = lp.Character
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		local root = ch and ch:FindFirstChild("HumanoidRootPart")
		if root then root.AssemblyAngularVelocity = Vector3.zero end
		if hum then
			hum.PlatformStand = false
			hum.AutoRotate = true
			if hum.Health > 0 then pcall(function() hum:ChangeState(Enum.HumanoidStateType.Freefall) end) end
		end
	end

	local function cleanupNow()
		pcall(stopLocalBeacon) -- never leave a beacon announcing flight/colour after landing, death or character removal; updateLocalBeacon recreates it next frame if a fork is still held
		S.flying, S.mode, S.takeoffPhase = false, nil, nil
		pcall(applyFeathers, false)
		pcall(destroyWingPin)
		pcall(restoreWingAlign)
		destroyRig()
		restoreHumanoid()
		destroyTrails()
		stopAnims(0.1)
		S.glide, S.boost, S.bobW, S.vyRate, S.boostAnimF = 0, 0, 0, 0, 0
		S.backW, S.steerW, S.steerKick, S.steerSign, S.yawSteer = 0, 0, 0, 0, 0
		S.punch = 0
		restoreFov()
	end

	local function finishLanding()
		S.mode = nil
		pcall(destroyWingPin)
		pcall(restoreWingAlign)
		destroyRig()
		restoreHumanoid()
		stopAnims(FK.AnimFade)
	end

	local function buildRayIgnore(ch)
		local ig = { ch, ensureFolder() }
		for _, fn in ipairs({ "Projectiles", "ClientPets", "ClientCandySnow", "ToyHammerEffects" }) do
			local f = Workspace:FindFirstChild(fn)
			if f then ig[#ig + 1] = f end
		end
		return ig
	end

	local startTakeoffPhase
	local function takeoff()
		if S.dead or S.flying or S.mode then return false end
		local ch, root, hum = charParts()
		if not ch then return false end
		local tool = sailorTool()
		if not eligible(tool) then return false end
		if not startAnims(hum, ch) then return false end
		destroyTrails()
		rayParams.FilterDescendantsInstances = buildRayIgnore(ch)
		makeTrails(ch)
		pcall(buildWingPin, ch)
		buildRig(root)
		hum.PlatformStand = true
		hum.AutoRotate = false
		S.humTouched = true
		S.flying = true
		S.takeoffY = root.Position.Y
		local look = root.CFrame.LookVector
		local flat = Vector3.new(look.X, 0, look.Z)
		S.heading = flatLook() or (flat.Magnitude > 0.05 and flat.Unit) or Vector3.new(0, 0, -1)
		S.vel = root.AssemblyLinearVelocity + Vector3.new(0, FK.LaunchBoost, 0)
		S.lean, S.bank, S.yawRate, S.boost = 0.2, 0, 0, 0
		S.glide, S.bobT, S.bobW, S.vyRate = 0, 0, 0, 0
		S.backW, S.steerW, S.steerKick, S.steerSign, S.yawSteer = 0, 0, 0, 0, 0
		S.takeoffPhase = nil
		local cam = workspace.CurrentCamera
		if cam and not S.fov0 then S.fov0 = cam.FieldOfView end
		local forkCol = FORK.isFork(tool) and FORK.color(tool) or nil
		S.ringCol = forkCol
		ring(CFrame.new(root.Position - Vector3.new(0, 2.8, 0)) * CFrame.Angles(0, 0, PI / 2), forkCol and 24 or 34)
		local st = previewState[tool]
		if forkCol then
			-- two lightning strikes at flight takeoff, each with its own sound and its own flash:
			-- strike 1 (131300621) now, strike 2 (136200956329896) FK.TakeoffStrikeGap later, so the two booms do not overlap.
			FORK.travelStrike(root, root.Position, forkCol, 1, 1, "WP_TakeoffStrike", FK.StrikeSfxId, FK.StrikeSfxDur)
			local strikeAng = math.random() * math.pi * 2
			local strikeOff = Vector3.new(math.cos(strikeAng), 0, math.sin(strikeAng)) * (3.5 + math.random() * 2.5)
			task.delay(FK.TakeoffStrikeGap or 0.6, function()
				if S.flying and root.Parent then
					FORK.travelStrike(root, root.Position + strikeOff, forkCol, 1, 0.95, "WP_TakeoffStrike", FK.StrikeSfxId2, FK.StrikeSfxDur2)
				end
			end)
			FORK.zap(root.Position - Vector3.new(0, 3, 0), root.Position + Vector3.new(0, 28, 0), forkCol, 0.42, 0.45, 2)
			FORK.burst(64)
		end
		if st and not FORK.isFork(tool) then
			spawnFx(st, "SailorSpatula", "WingBurst", "flight", true)
			if FK.TakeoffWingFlash then spawnFx(st, "SailorSpatula", "WingBurst Flash", "flight", true) end
		end
		task.delay(0.12, function()
			if not S.flying then return end
			emitFeathers(40)
			if FK.TakeoffBursts then emitStars(24) end
		end)
		S.punch = FK.TakeoffFovPunch or 0
		local style = FK.TakeoffStyle or "Emote"
		if style == "Emote" and (not FK.TakeoffEmote or (FK.TakeoffEmoteForkOnly and not FORK.isFork(tool))) then style = "Flip" end
		local function flipPhase()
			if not S.flying or S.takeoffPhase then return end
			local len = FK.TakeoffFlip and playFlip() or nil
			startTakeoffPhase("TakeoffFlip", len or 0.75)
		end
		local function emotePhase()
			if not S.flying or S.takeoffPhase then return end
			local len = playEmote()
			if len then
				startTakeoffPhase("TakeoffEmote", len)
			else
				flipPhase()
			end
		end
		if style == "Emote" then
			emotePhase()
		else
			flipPhase()
		end
		return true
	end

	local function land(reason)
		if not S.flying then return end
		S.flying = false
		S.takeoffPhase = nil
		S.mode = "land"
		S.landT = os.clock()
		S.lastLand = reason or "land"
	end

	local function currentPhi() -- body pitch from the velocity direction, in radians (0 level, negative nose up, positive nose down)
		return (S.lean - PI / 2) * S.glide
	end

	-- afterimage: a neon copy of the body parts, left where the avatar was and faded out
	local GHOST_PARTS = { "Head", "UpperTorso", "LowerTorso", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot" }
	local function spawnGhost(k, srcCh, colOverride)
		local ch = srcCh or lp.Character
		if not ch then return end
		local col = colOverride or S.wingCol or FK.WingColorFallback
		local folder = ensureFolder()
		local life = FK.TakeoffGhostLife or 0.5
		for _, n in ipairs(GHOST_PARTS) do
			local p = ch:FindFirstChild(n)
			if p and p:IsA("BasePart") then
				local ok, c = pcall(function() return p:Clone() end)
				if ok and c then
					for _, d in ipairs(c:GetChildren()) do
						if not d:IsA("DataModelMesh") then d:Destroy() end -- joints, attachments, face decal, surface appearance: only a mesh stays
					end
					c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch, c.CastShadow, c.Massless = true, false, false, false, false, true
					c.Material = Enum.Material.Neon
					c.Color = ((k or 0) % 2 == 0) and col or col:Lerp(Color3.new(1, 1, 1), 0.55)
					c.Transparency = FK.TakeoffGhostAlpha or 0.45
					if c:IsA("MeshPart") then pcall(function() c.TextureID = "" end) end
					c.CFrame = p.CFrame
					c.Parent = folder
					TweenService:Create(c, TweenInfo.new(life, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1 }):Play()
					Debris:AddItem(c, life + 0.1)
				end
			end
		end
	end

	startTakeoffPhase = function(name, dur)
		if not S.flying or S.takeoffPhase then return end
		local _, root = charParts()
		S.takeoffPhase = { name = name, t0 = os.clock(), dur = math.max(dur or 0.8, 0.1) }
		if root then
			S.punch = (S.punch or 0) + (FK.TakeoffBeatPunch or 0)
		end
		if name == "TakeoffFlip" and FK.TakeoffBursts and root then
			local mine = S.takeoffPhase
			ring(CFrame.new(root.Position - Vector3.new(0, 2.6, 0)) * CFrame.Angles(0, 0, PI / 2), 30)
			task.delay(mine.dur * 0.5, function()
				if S.takeoffPhase == mine and S.flying then
					emitStars(10)
					haloRing(32)
				end
			end)
			task.spawn(function()
				while S.takeoffPhase == mine and S.flying and not S.dead do
					emitFeathers(2)
					task.wait(0.06)
				end
			end)
		end
		if FK.TakeoffGhosts and root and (name == "TakeoffFlip" or name == "TakeoffEmote") then
			local ghostFor, gk = S.takeoffPhase, 0
			task.spawn(function()
				while S.takeoffPhase == ghostFor and S.flying and not S.dead do
					gk += 1 pcall(spawnGhost, gk)
					task.wait(math.max(FK.TakeoffGhostInterval or 0.05, 0.02))
				end
			end)
		end
		emitFeathers(25)
		if root and name ~= "TakeoffEmote" then
			ring(CFrame.lookAt(root.Position, root.Position + S.heading) * CFrame.Angles(0, PI / 2, 0), 26)
		end
	end

	-- ---------- per-frame ----------
	local function physicsStep(dt)
		local tool = sailorTool()
		local ok = eligible(tool)
		S.wasEligible = ok
		if S.flying and not ok and not (tool and tool:GetAttribute("Inspecting") == true) then land("untransformed") end -- a transform mid-air keeps flying
		if not (S.flying or S.mode) then return end

		local ch, root, hum = charParts()
		if not ch then return end
		local lv, ao = S.rig.lv, S.rig.ao
		if not (lv and ao and lv.Parent and ao.Parent) then cleanupNow() return end

		if S.mode == "land" then
			local t = os.clock() - S.landT
			ao.CFrame = CFrame.lookAt(Vector3.zero, S.heading)
			local tv = Vector3.new(S.vel.X * 0.15, math.max(S.vel.Y * 0.3, -6), S.vel.Z * 0.15)
			S.vel = S.vel:Lerp(tv, 1 - math.exp(-9 * dt))
			S.vyRate = 0
			lv.VectorVelocity = S.vel
			S.speedNow = S.vel.Magnitude
			S.boost += (0 - S.boost) * (1 - math.exp(-6 * dt))
			S.glide += (0 - S.glide) * (1 - math.exp(-9 * dt))
			if t > 0.34 then finishLanding() end
			return
		end

		if hum and not hum.PlatformStand then hum.PlatformStand = true end
		if hum and hum.AutoRotate then hum.AutoRotate = false end

		local cam = workspace.CurrentCamera
		local cl = cam.CFrame
		local fl = flatLook()
		local prev = S.heading
		if fl then
			S.heading = S.heading:Lerp(fl, 1 - math.exp(-5 * dt))
			if S.heading.Magnitude < 0.05 then S.heading = fl end
			S.heading = S.heading.Unit
		end
		local hv = S.heading
		local rightH = hv:Cross(Vector3.yAxis)
		local yr = prev:Cross(hv).Y / math.max(dt, 1e-3) -- >0 turning left
		S.yawRate += (math.clamp(yr, -4, 4) - S.yawRate) * (1 - math.exp(-8 * dt))

		local mx = (down(Enum.KeyCode.D) and 1 or 0) - (down(Enum.KeyCode.A) and 1 or 0)
		local mz = (down(Enum.KeyCode.W) and 1 or 0) - (down(Enum.KeyCode.S) and 1 or 0)
		if mx == 0 and mz == 0 then mx, mz = analogMove() end
		-- remember the steering direction so the animation blend can react (backwards vs left/right)
		local backTarget = (mz < -0.15) and 1 or 0
		local steerTarget = (math.abs(mx) > 0.15) and 1 or 0
		S.backW = (S.backW or 0) + (backTarget - (S.backW or 0)) * (1 - math.exp(-9 * dt))
		S.steerW = (S.steerW or 0) + (steerTarget - (S.steerW or 0)) * (1 - math.exp(-9 * dt))
		local steerSign = mx > 0.15 and 1 or (mx < -0.15 and -1 or 0)
		if steerSign ~= 0 and steerSign ~= (S.steerSign or 0) then S.steerKick = (S.steerKick or 0) + steerSign * (FK.SteerRollKick or 0) end
		S.steerSign = steerSign
		S.steerKick = (S.steerKick or 0) * math.exp(-(FK.SteerRollRate or 9) * dt)
		local my = ((down(FK.Keys.Ascend) or MT.up) and 1 or 0) - ((down(FK.Keys.Descend) or MT.down) and 1 or 0)
		local boosting = (down(FK.Keys.Boost) or MT.boost) and (mx ~= 0 or mz ~= 0) -- Shift alone is not a boost
		local speed = FK.Cruise * (boosting and FK.BoostMultiplier or 1)
		S.boost += ((boosting and 1 or 0) - S.boost) * (1 - math.exp(-6 * dt))

		local dir = cl.LookVector * mz + cl.RightVector * mx
		if dir.Magnitude > 1 then dir = dir.Unit end
		local target = dir * speed
		if my > 0 then target += Vector3.new(0, FK.AscendSpeed, 0) elseif my < 0 then target -= Vector3.new(0, FK.DescendSpeed, 0) end

		-- ground below: keep flying even on ground by smoothly skimming just above floor height
		local fallSpeed = math.max(0, -S.vel.Y)
		local ground = Workspace:Raycast(root.Position, Vector3.new(0, -(math.max(FK.LandRayLength, 8) + fallSpeed * 0.14), 0), rayParams)

		local accel = FK.Accel
		local tr = S.takeoffPhase
		if tr then
			local p = (os.clock() - tr.t0) / tr.dur
			if p >= 1 then
				S.takeoffPhase = nil
				tr = nil
			else
				accel = math.max(FK.Accel * 2, 9)
				if tr.name == "TakeoffFlip" then
					target = target * 0.35 + hv * ((FK.TakeoffForward or 0) * (1 - 0.6 * smooth(p))) + Vector3.new(0, (FK.TakeoffArcLift or 0) * (1 - smooth(p)) + 4, 0)
				elseif tr.name == "TakeoffEmote" then
					target = target * 0.35 + hv * ((FK.TakeoffForward or 0) * (1 - 0.6 * smooth(p))) + Vector3.new(0, (FK.TakeoffEmoteLift or 0) * (1 - smooth(p)) + 4, 0)
				end
			end
		end

		if root.Position.Y > S.takeoffY + FK.MaxClimb and target.Y > 0 then target = Vector3.new(target.X, 0, target.Z) end

		-- levitation: a slow float that fades out while the player is steering, plus an underdamped spring on vertical speed
		S.bobT += dt
		local bobOmega = 2 * PI * FK.HoverBobRate
		local bobWT = tr and 0 or (1 - math.clamp(target.Magnitude / FK.HoverBobFadeSpeed, 0, 1))
		S.bobW += (bobWT - S.bobW) * (1 - math.exp(-4 * dt))
		local bobVel = FK.HoverBobHeight * bobOmega * math.cos(bobOmega * S.bobT) * S.bobW
		local ty = target.Y + bobVel
		local w0 = tr and FK.BounceFrequency * 1.6 or FK.BounceFrequency
		local zeta = tr and 0.9 or FK.BounceDamping
		if ground then
			local floorH = (hum and hum.RigType == Enum.HumanoidRigType.R15) and (hum.HipHeight + root.Size.Y * 0.35) or 3
			local gap = root.Position.Y - (ground.Position.Y + floorH + (FK.GroundSkim or 0.25))
			if gap < 0 then
				ty = math.max(ty, -gap * 14)
				if S.vel.Y < 0 then S.vel = Vector3.new(S.vel.X, math.max(S.vel.Y, -gap * 12), S.vel.Z) end
				S.vyRate = math.max(S.vyRate, 0)
				w0, zeta = math.max(w0, 16), 1.0
			elseif ty < 0 then
				ty = math.max(ty, -gap * 7)
				w0, zeta = math.max(w0, 14), 1.0
			end
		end
		local vy, vr = S.vel.Y, S.vyRate
		local steps = math.clamp(math.ceil(dt * 120), 1, 8)
		local h = dt / steps
		for _ = 1, steps do
			vr += (w0 * w0 * (ty - vy) - 2 * zeta * w0 * vr) * h
			vy += vr * h
		end
		vy = math.clamp(vy, -math.max(FK.DescendSpeed, 46) * 1.4, math.max(FK.LaunchBoost, FK.AscendSpeed) * 1.3)
		S.vyRate = vr
		local horiz = Vector3.new(S.vel.X, 0, S.vel.Z):Lerp(Vector3.new(target.X, 0, target.Z), 1 - math.exp(-accel * dt))
		S.vel = Vector3.new(horiz.X, vy, horiz.Z)
		lv.VectorVelocity = S.vel

		local sp = S.vel.Magnitude
		-- pitch from the HORIZONTAL speed, not the forward component, so backwards and sideways flight lie flat instead of flipping upside down
		local hSpeed = math.sqrt(S.vel.X * S.vel.X + S.vel.Z * S.vel.Z)
		local leanT = 0.1
		if sp > 4 then leanT = math.atan2(hSpeed, S.vel.Y) * math.clamp(sp / 10, 0.15, 1) end
		leanT = math.clamp(leanT, -0.5, 2.9)
		S.lean += (leanT - S.lean) * (1 - math.exp(-7 * dt))

		-- how far the body is in the glide pose (the avatar's horizontal run) instead of hovering upright
		local speedGlide = smooth((sp - FK.GlideStartSpeed) / math.max(FK.GlideFullSpeed - FK.GlideStartSpeed, 1))
		local glideT = speedGlide
		if tr then
			if tr.name == "TakeoffEmote" then
				local p = math.clamp((os.clock() - tr.t0) / math.max(tr.dur, 0.01), 0, 1)
				glideT = speedGlide * smooth((p - 0.65) / 0.35)
			else
				glideT = 0
			end
		end
		S.glide += (glideT - S.glide) * (1 - math.exp(-6 * dt))

		local lateral = S.vel:Dot(rightH)
		local fwLevel = S.lean >= PI / 2 and 1 or math.clamp(math.sin(math.max(S.lean, 0)), 0, 1)
		local yawIn = S.yawRate
		local dz = FK.BankDeadzone
		if math.abs(yawIn) <= dz then yawIn = 0 else yawIn -= dz * (yawIn > 0 and 1 or -1) end
		local rawBank = -yawIn * FK.BankYawGain + lateral / FK.Cruise * FK.BankLateralGain
		local bankT = (rawBank / (1 + math.abs(rawBank) / FK.BankMax)) * fwLevel * S.glide
		local bankLimit = FK.BankMaxSpeed * dt
		S.bank += math.clamp((bankT - S.bank) * (1 - math.exp(-FK.BankRate * dt)), -bankLimit, bankLimit)

		-- the glide animation already lies the torso flat, so the root only follows the velocity direction (phi) instead of tipping the whole body 90 degrees
		local phi = currentPhi()
		-- pressing S turns the body the opposite way so it faces where it is travelling; sideways steering still turns into travel.
		local yawT = 0
		local backW = S.backW or 0
		local df = Vector3.new(dir.X, 0, dir.Z)
		if df.Magnitude > 0.05 then
			local t = df.Unit
			local a = math.atan2(hv:Cross(t).Y, hv:Dot(t))
			if backW > 0.5 then
				yawT = a -- full turn: backwards faces along the backward travel direction
			else
				yawT = math.clamp(a, -PI / 2, PI / 2)
			end
		end
		local yawW = math.max(S.steerW or 0, backW)
		S.yawSteer = (S.yawSteer or 0) + (yawT * yawW - (S.yawSteer or 0)) * (1 - math.exp(-10 * dt))

		local frame = CFrame.lookAt(Vector3.zero, hv)
		local sway = FK.HoverSway * S.bobW * math.sin(S.bobT * bobOmega * 0.8)
		-- a slow side-to-side sway while flying backwards, and a decaying roll kick when steering left/right
		local backSway = (FK.BackSway or 0) * (S.backW or 0) * math.sin(S.bobT * 2 * PI * (FK.BackSwayRate or 0.85))
		local steerKick = (S.steerKick or 0) * (S.steerW or 0)
		local roll = S.bank + sway + backSway + steerKick
		ao.CFrame = frame * CFrame.Angles(0, S.yawSteer, 0) * CFrame.Angles(-phi, 0, 0) * CFrame.Angles(0, 0, -roll)
		S.speedNow = sp
	end

	local function renderStep(dt)
		local active = S.flying or S.mode == "land"
		FORK.fxUpdate() -- fades every live bolt part
		FORK.applyRocks() -- keeps the impact rumble at FK.RockVolume / FK.RockRollOff (live-tunable)
		updateAnims(dt)
		updateWingPin(dt)
		updateWingAlign(dt)

		if S.flying then
			applyFeathers(true)
			S.featherDirty = true
		elseif S.featherDirty then
			applyFeathers(false)
			S.featherDirty = false
		end

		if S.trails and not active then destroyTrails() end
		pcall(updateLocalBeacon)
		if updateRemoteFx then local okR, errR = pcall(updateRemoteFx, dt) if not okR and not S.remoteErrored then S.remoteErrored = true warn("[SailorFlight] remoteFx: " .. tostring(errR)) end end
		if S.trails then
			local col = S.wingCol
			if S.forkFx then
				local ft = sailorTool()
				if FORK.isFork(ft) then S.forkCol = FORK.color(ft) end
				col = S.forkCol or FORK.color(ft) -- latched fork colour, so unequipping it mid-flight never flashes blue
				S.wingCol, S.ringCol = col, col
			end
			local trailsOn = S.flying and (S.speedNow > (S.forkFx and 6 or 25) or S.takeoffPhase ~= nil)
			local fxOn = S.flying and S.forkFx or trailsOn
			local speedFrac = math.clamp(S.speedNow / math.max(FK.Cruise * FK.BoostMultiplier, 1), 0, 1)
			local rateMult = 1 + S.boost * 0.35 -- gentle boost density gain (was 0.9: at full boost that stacked with BodyDensity into soup)
			local recolor = col ~= nil and col ~= S.trailCol
			for _, e in ipairs(S.trails) do
				local obj = e[1]
				if e.kind == "arctrail" then
					FORK.arcTrailStep(e, dt, trailsOn, S.speedNow, col)
				elseif e.kind == "emitter" then
					obj.Enabled = fxOn
					if fxOn then
						local r = lerpn(e.hoverRate, e.flightRate, speedFrac) * rateMult * (FK.FxIntensity or 1) * (FK.BodyDensity or 1)
						obj.Rate = r
					end
				else
					obj.Enabled = trailsOn
				end
				if recolor and obj:IsA("ParticleEmitter") then obj.Color = ColorSequence.new(col) end
			end
			if recolor then S.trailCol = col end
			if S.flying and S.forkFx then
				FORK.zapStep(dt, col, speedFrac, not (S.speedNow > 10 or S.takeoffPhase ~= nil))
				FORK.auraStep(dt, col, speedFrac, not (S.speedNow > 10 or S.takeoffPhase ~= nil))
			end
		end

		local cam = workspace.CurrentCamera
		if S.fov0 and cam and cam.CameraType ~= Enum.CameraType.Scriptable then
			S.punch = (S.punch or 0) * math.exp(-4 * dt)
			local tgt = S.fov0 + (S.flying and S.punch or 0) + (S.flying and FK.FovKick * math.clamp(S.speedNow / (FK.Cruise * FK.BoostMultiplier), 0, 1) or 0)
			cam.FieldOfView += (tgt - cam.FieldOfView) * (1 - math.exp(-5 * dt))
			if not active and math.abs(cam.FieldOfView - S.fov0) < 0.05 then
				cam.FieldOfView = S.fov0
				S.fov0 = nil
			end
		end
	end

	-- ---------- input ----------
	local function onJumpPress()
		if S.dead or S.flying or S.mode then return end
		if not eligible(sailorTool()) then return end
		local _, _, hum = charParts()
		if not hum then return end
		local state = hum:GetState()
		if state ~= Enum.HumanoidStateType.Freefall and state ~= Enum.HumanoidStateType.Jumping then return end
		local now = os.clock()
		if not S.airSince or now - S.airSince < FK.AirJumpDelay then return end
		if now - S.lastPress < FK.PressGap then return end
		S.lastPress = now
		S.airJumps += 1
		if S.airJumps >= 2 then -- 1st air jump = the game's double jump, 2nd = the triple jump
			S.airJumps = 0
			takeoff()
		end
	end

	local function hookCharacter(ch)
		for _, c in ipairs(S.charConns) do c:Disconnect() end
		table.clear(S.charConns)
		S.airSince, S.airJumps = nil, 0
		task.spawn(function()
			local hum = ch:WaitForChild("Humanoid", 10)
			if not hum or lp.Character ~= ch or S.dead then return end
			local H = Enum.HumanoidStateType
			S.charConns[#S.charConns + 1] = hum.StateChanged:Connect(function(_, new)
				if new == H.Freefall or new == H.Jumping then
					S.airSince = S.airSince or os.clock()
				elseif new == H.Landed or new == H.Running or new == H.RunningNoPhysics or new == H.Swimming
					or new == H.Climbing or new == H.Seated or new == H.GettingUp then
					S.airSince, S.airJumps = nil, 0
				end
			end)
			S.charConns[#S.charConns + 1] = hum.Died:Connect(cleanupNow)
			local cur = hum:GetState()
			if cur == H.Freefall or cur == H.Jumping then S.airSince = os.clock() end
			local animator = hum:FindFirstChildOfClass("Animator") or hum:WaitForChild("Animator", 5)
			if animator and lp.Character == ch and not S.dead then
				for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do -- kill any beacon/aim track a stacked older copy left playing on this character: it keeps announcing its old state/colour to other script users after unequip, and no live render loop remains to stop it. This copy recreates its own next frame if a fork is held
					local id0 = tr.Animation and tr.Animation.AnimationId
					local num0 = id0 and id0:match("(%d+)%s*$")
					if num0 and (num0 == BEACON_ID_R15 or num0 == BEACON_ID_R6 or num0 == AIM_YAW_R15 or num0 == AIM_PITCH_R15 or num0 == AIM_YAW_R6 or num0 == AIM_PITCH_R6) and tr.WeightCurrent < 0.05 and math.abs(tr.Speed) < 0.5 then
						pcall(function() tr:Stop(0) end)
						pcall(function() tr:Destroy() end)
					end
				end
				local lastThrowAnimT, lastZeusLaunchT = 0, 0
				pcall(FORK.attachInspectWatcher, animator, ch, S.charConns, function(t) return heldPreview() == t end)
				for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do pcall(captureLiveTrack, ch, tr) end
				S.charConns[#S.charConns + 1] = animator.AnimationPlayed:Connect(function(tr)
					pcall(captureLiveTrack, ch, tr)
					pcall(onAnimationPlayed, tr)
					local anim = tr and tr.Animation
					if anim and anim.AnimationId:find("135974492686126", 1, true) and forkInThrowMode(sailorTool()) then
						lastThrowAnimT = os.clock()
						pcall(function()
							tr:GetMarkerReachedSignal("Hit"):Once(function()
								if S.dead or lp.Character ~= ch or not forkInThrowMode(sailorTool()) then return end
								-- give the local FastCast projectile a couple of frames to show up first.
								-- Its real launch direction is the ground truth; only if it was not seen do we
								-- fall back to the aim estimate, so a throw is never announced twice with two
								-- slightly different directions.
								task.delay(0.03, function()
									if S.dead or lp.Character ~= ch then return end
									if (os.clock() - lastZeusLaunchT) > 0.09 then
										markLocalThrow()
									end
								end)
							end)
						end)
					end
				end)
				local hookedProj = nil
				local function hookProjFolder(pf)
					if not pf or pf == hookedProj or lp.Character ~= ch or S.dead then return end
					hookedProj = pf
					local function onProjChild(child)
						if not (child and child.Name == "ZeusMain" and child:IsA("BasePart")) then return end
						local tool = sailorTool()
						if not FORK.isFork(tool) then return end
						local function handleSpawn()
							if not child.Parent or lp.Character ~= ch then return end
							local root = ch:FindFirstChild("HumanoidRootPart")
							local h = tool:FindFirstChild("Handle")
							local refPos = (h and h:IsA("BasePart") and h.Position) or (root and root.Position)
							local p0 = child.Position
							if not (root and refPos and (p0 - refPos).Magnitude < (h and 5 or 14)) then return end
							lastZeusLaunchT = os.clock()
							local l0 = child.CFrame.LookVector
							markLocalThrow(rootAnchoredAim(ch, root, p0, l0, pf))
						end
						if child.Position.Magnitude < 0.01 then
							task.defer(function()
								if child.Parent then handleSpawn() end
							end)
						else
							handleSpawn()
						end
					end
					S.charConns[#S.charConns + 1] = pf.ChildAdded:Connect(onProjChild)
					for _, c in ipairs(pf:GetChildren()) do onProjChild(c) end
				end
				local existingPf = Workspace:FindFirstChild("Projectiles")
				if existingPf then hookProjFolder(existingPf) end
				S.charConns[#S.charConns + 1] = Workspace.ChildAdded:Connect(function(c)
					if c.Name == "Projectiles" then hookProjFolder(c) end
				end)
			end
		end)
	end

	connect(UIS.InputBegan, function(input, gpe)
		if S.dead or UIS:GetFocusedTextBox() then return end
		local kc = input.KeyCode
		if kc == Enum.KeyCode.Space or kc == Enum.KeyCode.ButtonA then
			onJumpPress()
			return
		end
		if gpe then return end
		local K = FK.Keys
		if kc == K.Toggle then
			if S.flying then land("toggle") elseif not S.mode then takeoff() end
		end
	end)
	-- touch jump button (no key to see): a request that does not come from Space or gamepad A
	connect(UIS.JumpRequest, function()
		if typing() then return end
		if down(Enum.KeyCode.Space) or UIS:IsGamepadButtonDown(Enum.UserInputType.Gamepad1, Enum.KeyCode.ButtonA) then return end
		onJumpPress()
	end)

	-- ---------- touch controls (joystick + ContextActionUtility round buttons matching Travel) ----------
	;(function()
		local GuiService = game:GetService("GuiService")
		local holds = {} -- input object -> "up" / "down" / "boost"
		local function buttonsWanted()
			if FK.TouchButtons == false or FK.TouchUI == false then return false end
			return FK.TouchButtons == true or UIS.TouchEnabled
		end
		local function stickWanted() -- joystick
			return FK.TouchStick == true or (FK.TouchStick == nil and UIS.TouchEnabled)
		end
		local function releaseAll()
			table.clear(holds)
			MT.up, MT.down, MT.boost = false, false, false
		end

		local ACT_FLY = "WP_FlightFly"
		local ACT_UNFLY = "WP_FlightUnfly"
		local ACT_UP = "WP_FlightUp"
		local ACT_BOOST = "WP_FlightBoost"
		local ACT_DOWN = "WP_FlightDown"
		local POS_TOGGLE = UDim2.new(0.715, 0, -0.4169, 0) -- CAU slot 3: right-upper of JumpButton
		local POS_UP = UDim2.new(-0.0396, 0, -1.1077, 0) -- CAU slot 6: top above JumpButton
		local POS_BOOST = UDim2.new(-0.858, 0, -0.858, 0) -- CAU slot 5: upper-left outer above Travel
		local POS_DOWN = UDim2.new(-1.75, 0, -0.62, 0) -- left-above Travel & below Boost (clear of Travel/MobileServe/Inspect)

		local cauRequested, cauRef = false, nil
		local fallbackBtns = {}
		local curFlyShown, curCtrlsShown = false, false

		local function getCau()
			if cauRef then return cauRef end
			if not cauRequested then
				cauRequested = true
				task.spawn(function()
					local m = RS:FindFirstChild("ContextActionUtility") or RS:WaitForChild("ContextActionUtility", 5)
					if m and not S.dead then
						local ok, res = pcall(require, m)
						if ok and type(res) == "table" and not S.dead then cauRef = res end
					end
				end)
			end
			return cauRef
		end

		local function getJumpButton()
			local pg = lp:FindFirstChildOfClass("PlayerGui")
			local tg = pg and pg:FindFirstChild("TouchGui")
			local tcf = tg and tg:FindFirstChild("TouchControlFrame")
			return tcf and tcf:FindFirstChild("JumpButton")
		end

		local function unbindFallback(name)
			local fb = fallbackBtns[name]
			if not fb then return end
			fallbackBtns[name] = nil
			for _, c in ipairs(fb.conns) do c:Disconnect() end
			if fb.btn then fb.btn:Destroy() end
		end

		local function bindFallbackButton(name, titleText, pos, fn)
			unbindFallback(name)
			local jb = getJumpButton()
			if not jb then return nil end
			local btn = Instance.new("ImageButton")
			btn.Name = name .. "Button"
			btn.BackgroundTransparency = 1
			btn.Size = UDim2.new(0.8, 0, 0.8, 0)
			btn.Image = "rbxassetid://5713982324"
			btn.ImageTransparency = 0.5
			btn.AnchorPoint = Vector2.new(0.5, 0.5)
			btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			btn.BorderColor3 = Color3.fromRGB(125, 125, 125)
			btn.Position = pos
			local corner = Instance.new("UICorner")
			corner.CornerRadius = UDim.new(0.5, 0)
			corner.Parent = btn
			local lbl = Instance.new("TextLabel")
			lbl.Name = "title"
			lbl.AnchorPoint = Vector2.new(0.5, 0.5)
			lbl.Position = UDim2.new(0.5, 0, 0.5, 0)
			lbl.BackgroundTransparency = 1
			lbl.Size = UDim2.new(0.75, 0, 0.45, 0)
			lbl.Font = Enum.Font.SourceSansBold
			lbl.TextScaled = true
			lbl.TextTransparency = 0.5
			lbl.TextColor3 = Color3.new(255, 255, 255)
			lbl.TextXAlignment = Enum.TextXAlignment.Center
			lbl.TextYAlignment = Enum.TextYAlignment.Center
			lbl.Text = titleText
			lbl.Parent = btn
			local function setTint(c)
				btn.ImageColor3 = c
				lbl.TextColor3 = c
			end
			local conns = {}
			conns[#conns + 1] = btn.InputBegan:Connect(function(input)
				fn(name, Enum.UserInputState.Begin, input)
				setTint(btn.BorderColor3)
			end)
			conns[#conns + 1] = btn.InputChanged:Connect(function(input)
				fn(name, Enum.UserInputState.Change, input)
			end)
			local function onEnd(input)
				fn(name, Enum.UserInputState.End, input)
				setTint(btn.BackgroundColor3)
			end
			conns[#conns + 1] = btn.InputEnded:Connect(onEnd)
			conns[#conns + 1] = GuiService.MenuOpened:Connect(function() onEnd(nil) end)
			conns[#conns + 1] = btn.MouseLeave:Connect(function() setTint(btn.BackgroundColor3) end)
			btn.Parent = jb
			fallbackBtns[name] = { btn = btn, conns = conns }
			return btn
		end

		local function unbindActionBtn(name)
			unbindFallback(name)
			if cauRef then
				pcall(function() cauRef:UnbindAction(name) end)
			end
		end

		local function bindActionBtn(name, titleText, pos, fn)
			local cau = getCau()
			if not cau then return false end
			unbindFallback(name)
			local ok = pcall(function()
				cau:BindAction(name, fn, true)
				local b = cau:GetButton(name)
				if b then b.Position = pos end
				cau:SetTitle(name, titleText)
			end)
			if not ok then
				pcall(function() cau:UnbindAction(name) end)
				bindFallbackButton(name, titleText, pos, fn)
			end
			return true
		end

		local function isActionButtonAlive(name)
			if fallbackBtns[name] then
				return fallbackBtns[name].btn and fallbackBtns[name].btn.Parent ~= nil
			end
			if cauRef then
				local ok, b = pcall(function() return cauRef:GetButton(name) end)
				return ok and b ~= nil and b.Parent ~= nil
			end
			return false
		end

		local function isTapInput(input)
			if not input then return true end
			local t = input.UserInputType
			return t == Enum.UserInputType.Touch or t == Enum.UserInputType.MouseButton1
		end
		local function makeHoldHandler(which)
			return function(_, state, input)
				if state == Enum.UserInputState.Begin then
					if not isTapInput(input) then return Enum.ContextActionResult.Pass end
					if input then holds[input] = which end
					MT[which] = true
				elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
					if input then
						holds[input] = nil
						local still = false
						for _, w in pairs(holds) do if w == which then still = true break end end
						MT[which] = still
					else
						for inp, w in pairs(holds) do if w == which then holds[inp] = nil end end
						MT[which] = false
					end
				end
				return Enum.ContextActionResult.Sink
			end
		end

		local function onFlyBtn(_, state, input)
			if state == Enum.UserInputState.Begin then
				if not isTapInput(input) then return Enum.ContextActionResult.Pass end
				if not S.flying and not S.mode and not S.dead then takeoff() end
			end
			return Enum.ContextActionResult.Sink
		end
		local function onUnflyBtn(_, state, input)
			if state == Enum.UserInputState.Begin then
				if not isTapInput(input) then return Enum.ContextActionResult.Pass end
				if S.flying and not S.dead then land("touch") end
			end
			return Enum.ContextActionResult.Sink
		end
		local onUpBtn = makeHoldHandler("up")
		local onBoostBtn = makeHoldHandler("boost")
		local onDownBtn = makeHoldHandler("down")

		local function unbindAllButtons()
			curFlyShown, curCtrlsShown = false, false
			releaseAll()
			for _, n in ipairs({ ACT_FLY, ACT_UNFLY, ACT_UP, ACT_BOOST, ACT_DOWN }) do
				unbindActionBtn(n)
			end
		end

		local function syncButtons()
			local wantBtns = buttonsWanted() and UIS.TouchEnabled and not S.dead
			local wantFly = wantBtns and (not S.flying) and (not S.mode) and (S.wasEligible == true)
			local wantCtrls = wantBtns and (S.flying == true)
			if (wantFly or wantCtrls) and not getCau() then return end
			if wantCtrls ~= curCtrlsShown or (wantCtrls and not isActionButtonAlive(ACT_UNFLY)) then
				curCtrlsShown = wantCtrls
				if wantCtrls then
					bindActionBtn(ACT_UNFLY, "Unfly", POS_TOGGLE, onUnflyBtn)
					bindActionBtn(ACT_UP, "Up", POS_UP, onUpBtn)
					bindActionBtn(ACT_BOOST, "Boost", POS_BOOST, onBoostBtn)
					bindActionBtn(ACT_DOWN, "Down", POS_DOWN, onDownBtn)
				else
					releaseAll()
					for _, n in ipairs({ ACT_UNFLY, ACT_UP, ACT_BOOST, ACT_DOWN }) do unbindActionBtn(n) end
				end
			end
			if wantFly ~= curFlyShown or (wantFly and not isActionButtonAlive(ACT_FLY)) then
				curFlyShown = wantFly
				if wantFly then
					bindActionBtn(ACT_FLY, "Fly", POS_TOGGLE, onFlyBtn)
				else
					unbindActionBtn(ACT_FLY)
				end
			end
		end

		local stickZone, stickReset
		local function buildTouchUI()
			if MT.gui or S.dead then return end
			local parent
			if gethui then
				local okH, h = pcall(gethui)
				if okH and h then parent = h end
			end
			parent = parent or lp:FindFirstChildOfClass("PlayerGui")
			if not parent then return end
			local old = parent:FindFirstChild("WeaponPreviewTouch")
			if old then old:Destroy() end
			local g = Instance.new("ScreenGui")
			g.Name = "WeaponPreviewTouch"
			g.ResetOnSpawn = false
			g.DisplayOrder = 50
			-- on-screen joystick: a touch that starts inside the zone is the neutral point, the offset from it (clamped to StickRadius) is the stick
			stickZone = Instance.new("Frame")
			stickZone.Name = "WPStick"
			stickZone.BackgroundTransparency = 1
			stickZone.Active = true
			stickZone.AnchorPoint, stickZone.Position, stickZone.Size = Vector2.new(0, 1), UDim2.new(0, 24, 1, -24), UDim2.fromOffset(200, 200)
			stickZone.Visible = false
			stickZone.Parent = g
			local stickBase = Instance.new("Frame")
			stickBase.BackgroundColor3, stickBase.BackgroundTransparency, stickBase.BorderSizePixel = Color3.fromRGB(20, 24, 36), 0.5, 0
			stickBase.AnchorPoint, stickBase.Position, stickBase.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(140, 140)
			stickBase.Parent = stickZone
			Instance.new("UICorner", stickBase).CornerRadius = UDim.new(1, 0)
			local baseStroke = Instance.new("UIStroke", stickBase)
			baseStroke.Color, baseStroke.Transparency, baseStroke.Thickness = Color3.new(1, 1, 1), 0.6, 2
			local stickThumb = Instance.new("Frame")
			stickThumb.BackgroundColor3, stickThumb.BackgroundTransparency, stickThumb.BorderSizePixel = Color3.fromRGB(150, 200, 255), 0.2, 0
			stickThumb.AnchorPoint, stickThumb.Position, stickThumb.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(62, 62)
			stickThumb.Parent = stickBase
			Instance.new("UICorner", stickThumb).CornerRadius = UDim.new(1, 0)
			local stickInput, stickStart
			stickReset = function()
				stickInput, stickStart = nil, nil
				MT.stickX, MT.stickY = 0, 0
				stickThumb.Position = UDim2.fromScale(0.5, 0.5)
			end
			MT.stickReset = stickReset
			connect(stickZone.InputBegan, function(input)
				if stickInput then return end
				if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
					stickInput = input
					stickStart = Vector2.new(input.Position.X, input.Position.Y)
				end
			end)
			connect(UIS.InputChanged, function(input)
				if not stickInput or not stickStart then return end
				local same = input == stickInput
				local mouseDrag = stickInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement
				if not (same or mouseDrag) then return end
				local radius = math.max(FK.StickRadius or 55, 10)
				local dz = math.clamp(FK.StickDeadzone or 0.15, 0, 0.9)
				local d = Vector2.new(input.Position.X, input.Position.Y) - stickStart
				local len = d.Magnitude
				if len < 1e-3 then
					MT.stickX, MT.stickY = 0, 0
					stickThumb.Position = UDim2.fromScale(0.5, 0.5)
					return
				end
				local dir = d / len
				local shown = math.min(len, radius)
				stickThumb.Position = UDim2.new(0.5, dir.X * shown, 0.5, dir.Y * shown)
				local m = math.min(len / radius, 1)
				if m < dz then
					MT.stickX, MT.stickY = 0, 0
				else
					local k = (m - dz) / (1 - dz)
					MT.stickX, MT.stickY = dir.X * k, -dir.Y * k -- screen Y grows downward; forward = up
				end
			end)
			connect(UIS.InputEnded, function(input)
				if stickInput and input == stickInput then stickReset() end
			end)
			connect(UIS.WindowFocusReleased, stickReset)
			g.Parent = parent
			MT.gui = g
		end

		connect(UIS.InputEnded, function(input)
			local which = holds[input]
			if not which then return end
			holds[input] = nil
			local still = false
			for _, w in pairs(holds) do if w == which then still = true break end end
			MT[which] = still
		end)
		connect(UIS.WindowFocusReleased, releaseAll)
		connect(RunService.Heartbeat, function()
			if S.dead then return end
			syncButtons()
			if not MT.gui or not stickZone then return end
			local showStick = (S.flying == true) and stickWanted()
			MT.stickOn = showStick
			if stickZone.Visible ~= showStick then
				stickZone.Visible = showStick
				if not showStick and stickReset then stickReset() end
			end
		end)

		MT.Build = buildTouchUI
		MT.Release = releaseAll
		MT.Destroy = function()
			unbindAllButtons()
			MT.stickX, MT.stickY, MT.stickOn = 0, 0, false
			if MT.gui then MT.gui:Destroy() MT.gui = nil end
		end
		if stickWanted() then
			local ok, err = pcall(buildTouchUI)
			if not ok then warn("[SailorFlight] touch stick: " .. tostring(err)) end
		end
		if buttonsWanted() and UIS.TouchEnabled then getCau() end
	end)()

	-- no walking/running sound while flying. The game's RbxCharacterSounds keeps "Running" and "Climbing" (both rbxasset://sounds/action_footsteps_plastic.mp3)
	-- as Sound instances under HumanoidRootPart (read live: classic Sounds, SoundService.CharacterSoundsUseNewApi = Default; the AudioPlayer branch is only for the new API).
	-- Volume is set to 0 for as long as the flight, takeoff or landing lasts and put back afterwards; Playing is left alone because RbxCharacterSounds flips it itself.
	do
		local silenced = {} -- [Sound or AudioPlayer] = original Volume
		local function isFootstep(i)
			local isSound = i:IsA("Sound")
			if not (isSound or i:IsA("AudioPlayer")) then return false end
			local n = i.Name
			if n == "Running" or n == "Climbing" then return true end
			local okA, asset = pcall(function() return isSound and i.SoundId or i.Asset end)
			return okA and type(asset) == "string" and asset:lower():find("footstep", 1, true) ~= nil
		end
		local function silence(i)
			if silenced[i] == nil then
				local ok, v = pcall(function() return i.Volume end)
				if not ok or type(v) ~= "number" then return end
				silenced[i] = v
			end
			pcall(function() i.Volume = 0 end)
		end
		local function restore()
			for i, v in pairs(silenced) do
				silenced[i] = nil
				if i.Parent then pcall(function() i.Volume = v end) end
			end
		end
		flight.RestoreFootsteps = restore
		connect(RunService.Heartbeat, function()
			if S.dead then return end
			if not (S.flying == true or S.mode ~= nil) then
				if next(silenced) then restore() end
				return
			end
			local ch = lp.Character
			local root = ch and ch:FindFirstChild("HumanoidRootPart")
			if not root then return end
			for _, i in ipairs(root:GetChildren()) do
				if isFootstep(i) then silence(i) end
			end
		end)
	end

	connect(RunService.Stepped, function(_, dt)
		if S.dead then return end
		local ok, err = pcall(layerStep, dt)
		if not ok and not S.layerErrored then S.layerErrored = true warn("[SailorFlight] inspect layer: " .. tostring(err)) end
	end)
	connect(RunService.Heartbeat, function(dt)
		if S.dead then return end
		local ok, err = pcall(physicsStep, dt)
		if not ok and not S.errored then S.errored = true warn("[SailorFlight] physics: " .. tostring(err)) end
	end)
	RunService:BindToRenderStep("SailorFlightVisual", Enum.RenderPriority.Last.Value, function(dt)
		if S.dead then return end
		local ok, err = pcall(renderStep, dt)
		if not ok and not S.errored then S.errored = true warn("[SailorFlight] render: " .. tostring(err)) end
	end)

	-- passive multiplayer visual sync (REMOTE_FX) across all Lightning Fork states (1=held, 2=inspect, 3=transformed, 4=flying, 5=throw)
	local clearAllRemoteFx
	;(function()
	local REMOTE_ANIMS = {
		["112089880074848"] = true,
		["85564489381760"] = true,
		["78632293552542"] = true,
		-- the boost animation ("flying animation pack" Run). Without this the remote normalizer
		-- treats it as a foreign Action4 loop and stops it, so other script users never saw the boost pose.
		["92072463944520"] = true,
	}
	local remoteFlyers = {} -- Player -> state table
	local function findForkTemplate()
		local folder = RS:FindFirstChild("Models") and RS.Models:FindFirstChild("Weapons") and RS.Models.Weapons:FindFirstChild("LightningFork", true)
		if not folder then return nil end
		return folder:IsA("Tool") and folder or folder:FindFirstChildWhichIsA("Tool", true)
	end
	local function recolorRemoteInst(inst, col, partsToo)
		if not (inst and inst.Parent) then return end
		for _, d in ipairs(inst:GetDescendants()) do
			if partsToo and d:IsA("BasePart") then d.Color = col
			elseif d:IsA("ParticleEmitter") or d:IsA("Trail") then d.Color = ColorSequence.new(col) end
		end
		if inst:IsA("ParticleEmitter") or inst:IsA("Trail") then inst.Color = ColorSequence.new(col) end
	end
	local function attachRemoteForkProp(ch, col, mode, isOriginal) -- mode = "normal" (RightGrip) or "transformed" (ZeusGrip)
		local hand = ch:FindFirstChild("RightHand") or ch:FindFirstChild("Right Arm")
		local tpl = findForkTemplate()
		local gripName = mode == "normal" and "RightGrip" or "ZeusGrip"
		local src = tpl and tpl:FindFirstChild(gripName)
		if not (hand and hand:IsA("BasePart") and src and tpl) then return nil end
		local ok, prop = pcall(function() return src:Clone() end)
		if not (ok and prop) then return nil end
		prop.Name = "WP_RemoteForkProp"
		local mainName = mode == "normal" and "Main" or "ZeusMain"
		local mainPart = prop:FindFirstChild(mainName, true)
		if not (mainPart and mainPart:IsA("BasePart")) then prop:Destroy() return nil end
		local m = mainPart:FindFirstChildWhichIsA("Motor6D") or prop:FindFirstChildWhichIsA("Motor6D", true)
		local handle = Instance.new("Part")
		handle.Name = "Handle"
		handle.Size = Vector3.new(0.2, 0.2, 0.2)
		handle.Transparency = 1
		handle.Anchored, handle.CanCollide, handle.CanQuery, handle.CanTouch, handle.Massless = false, false, false, false, true
		for _, d in ipairs(prop:GetDescendants()) do
			if d:IsA("LuaSourceContainer") then
				d:Destroy()
			elseif d:IsA("Motor6D") and d ~= m then
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.Massless = false, false, false, false, true
				d.Transparency = 0
				if mode == "transformed" then d.Color = col end
			elseif d:IsA("ParticleEmitter") or d:IsA("Trail") then
				if not (mode == "normal" and isOriginal) then d.Color = ColorSequence.new(col) end
				if d.Name == "Arc" or d.Name == "Spark" or d.Name == "Spark1" or d.Name == "Spark2" then d.Enabled = true end
			end
		end
		local rgAtt = hand:FindFirstChild("RightGripAttachment")
		local gripOffset = rgAtt and rgAtt.CFrame or (CFrame.new(0, hand.Name == "Right Arm" and -1 or -0.15, 0) * CFrame.Angles(-PI / 2, 0, 0))
		local gripC0 = gripOffset * tpl.Grip:Inverse()
		local handleCF = hand.CFrame * gripC0
		handle.CFrame = handleCF
		handle.Parent = prop
		local targetCF = handleCF * (m and m.C0 or CFrame.new())
		local relToMain = mainPart.CFrame:Inverse()
		for _, d in ipairs(prop:GetDescendants()) do
			if d:IsA("BasePart") and d ~= mainPart and d ~= handle then
				d.CFrame = targetCF * (relToMain * d.CFrame)
			end
		end
		mainPart.CFrame = targetCF
		if m then
			m.Part0 = handle
			m.Part1 = mainPart
		else
			local wMain = Instance.new("WeldConstraint")
			wMain.Part0, wMain.Part1 = handle, mainPart
			wMain.Parent = mainPart
		end
		local wGrip = Instance.new("Weld")
		wGrip.Name = "RightGrip"
		wGrip.Part0, wGrip.Part1 = hand, handle
		wGrip.C0 = gripC0
		wGrip.Parent = handle
		prop.Parent = ch
		return prop
	end
	local function attachRemoteBodyFx(ch, col, mode, prop) -- mode = "charge" (inspect) or "transformed" (Cloak + Eyes)
		local fx = RS:FindFirstChild("Effects") and RS.Effects:FindFirstChild("LightningFork")
		if not fx then return {} end
		local created = {}
		local torso = ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso") or ch:FindFirstChild("HumanoidRootPart")
		local head = ch:FindFirstChild("Head")
		local rHand = ch:FindFirstChild("RightHand") or ch:FindFirstChild("Right Arm")
		if mode == "charge" then
			local src = fx:FindFirstChild("Charge")
			if src then
				local mainPart = prop and prop:FindFirstChild("Main", true)
				for _, target in ipairs({ mainPart, rHand }) do
					if target and target:IsA("BasePart") then
						local c = src:Clone()
						c.Name = "WP_RemoteBodyFx"
						for _, d in ipairs(c:GetDescendants()) do
							if d:IsA("ParticleEmitter") then d.Color = ColorSequence.new(col) d.Enabled = false end
						end
						c.Parent = target
						created[#created + 1] = c
					end
				end
			end
		elseif mode == "transformed" then
			local cloak = fx:FindFirstChild("Cloak")
			if cloak and torso then
				local a = Instance.new("Attachment")
				a.Name = "WP_RemoteBodyFx"
				local em = cloak:Clone()
				em.Color = ColorSequence.new(col)
				em.Enabled = true
				em.Parent = a
				a.Parent = torso
				created[#created + 1] = a
			end
			local eyes = fx:FindFirstChild("Eyes")
			if eyes and head then
				local e = eyes:Clone()
				e.Name = "WP_RemoteBodyFx"
				e.Position = Vector3.new(0, 0.12, -head.Size.Z * 0.5)
				for _, d in ipairs(e:GetDescendants()) do
					if d:IsA("ParticleEmitter") then d.Color = ColorSequence.new(col) d.Enabled = true end
				end
				e.Parent = head
				created[#created + 1] = e
			end
		end
		return created
	end
	local function fireRemoteBurst(ch, col)
		local root = ch and ch:FindFirstChild("HumanoidRootPart")
		if not root then return end
		FORK.zap(root.Position + Vector3.new(0, 1.5, 0), root.Position + Vector3.new(0, 28, 0), col, 0.45, 0.45, 2)
		FORK.colRing(CFrame.new(root.Position - Vector3.new(0, 2.2, 0)) * CFrame.Angles(0, 0, PI / 2), 26, col)
		FORK.radial(root.Position + Vector3.new(0, 1.5, 0), col, 32)
		local fx = RS:FindFirstChild("Effects") and RS.Effects:FindFirstChild("LightningFork")
		if fx then
			for _, n in ipairs({ "StrikeMain", "StrikeBolt" }) do
				local src = fx:FindFirstChild(n)
				if src then
					local c = src:Clone()
					c.Name = "WP_RemoteBurst"
					for _, d in ipairs(c:GetDescendants()) do
						if d:IsA("ParticleEmitter") then
							d.Color = ColorSequence.new(col)
							d.Enabled = false
							task.defer(function() pcall(d.Emit, d, 18) end)
						end
					end
					c.Parent = root
					Debris:AddItem(c, 2.5)
				end
			end
		end
	end
	local function clearRemoteAnims(r)
		if r.inspectFx then
			FORK.stopInspectFx(r.inspectFx, false)
			r.inspectFx = nil
		end
		r.inspectTrack = nil
		r.inspectT0 = nil
		for _, k in ipairs({ "inspect", "hover", "glide", "boostTrack", "emote" }) do
			local tr = r[k]
			if tr then
				r[k] = nil
				pcall(function() tr:Stop(0.15) end)
				task.delay(0.25, function() pcall(function() tr:Destroy() end) end)
			end
		end
	end
	local function clearRemoteBodyFx(r)
		for _, inst in ipairs(r.bodyFx or {}) do
			if typeof(inst) == "Instance" then inst:Destroy() end
		end
		r.bodyFx = nil
	end
	local function clearRemoteTrails(r)
		FORK.destroyAuraFor(r)
		for _, e in ipairs(r.trails or {}) do
			for _, inst in ipairs(e) do
				if typeof(inst) == "Instance" then inst:Destroy() end
			end
		end
		r.trails = nil
	end
	local function destroyRemoteFx(p)
		local r = remoteFlyers[p]
		if not r then return end
		remoteFlyers[p] = nil
		if r.prop then r.prop:Destroy() end
		clearRemoteBodyFx(r)
		clearRemoteTrails(r)
		clearRemoteAnims(r)
	end
	local remoteForkCol = setmetatable({}, { __mode = "k" }) -- last Lightning Fork colour per player, for flights after they unequip it
	local legacySeen = setmetatable({}, { __mode = "k" }) -- player -> { id, n }: legacy emote-id beacons must persist 3 consecutive scans before they are believed, so a normal wave/laugh/dance fade (which only dips through low weight for a few ms) can never be mistaken for a beacon
	local function detectRemoteForkState(p)
		local ch = p.Character
		if not ch then return 0 end
		local hum = ch:FindFirstChildOfClass("Humanoid")
		local root = ch:FindFirstChild("HumanoidRootPart")
		if not (hum and root and hum.Health > 0) then return 0 end
		local tool, otherTool
		for _, t in ipairs(ch:GetChildren()) do
			if t:IsA("Tool") then
				if t.Name == "LightningFork" then tool = t else otherTool = t end
			end
		end
		if otherTool then remoteForkCol[p] = nil end -- another weapon in hand: the fork colour is no longer theirs
		if tool then remoteForkCol[p] = { col = FORK.color(tool), t = os.clock(), ch = ch } end
		local latch = remoteForkCol[p]
		local latchedCol = (latch and latch.ch == ch and os.clock() - latch.t < 6) and latch.col or nil -- short-lived and this character only: a stale latch used to repaint innocent players in some other fork's colour long after unequip/respawn
		local realTransformed = tool and (tool:GetAttribute("Transformed") == true or tool:FindFirstChild("ZeusGrip") ~= nil)
		local ps = hum.PlatformStand or hum:GetState() == Enum.HumanoidStateType.PlatformStanding
		local animMatch, beaconCode, hasFlightAnim, throwAnim, inspectAnim = false, nil, false, false, false
		local legacyHit, legacyIdx = nil, nil
		local aimYaw, aimPitch = nil, nil
		local animator = hum:FindFirstChildOfClass("Animator")
		if animator then
			for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
				local id = tr.Animation and tr.Animation.AnimationId
				local num = id and id:match("(%d+)%s*$")
				if num then
					if (num == BEACON_ID_R15 or num == BEACON_ID_R6) and tr.Speed > 0.004 and tr.Speed < 0.47 and tr.WeightCurrent < 0.05 then
						beaconCode = math.clamp(math.floor(tr.Speed * 100 + 0.5), 1, 42)
					elseif (num == AIM_YAW_R15 or num == AIM_YAW_R6) and tr.Speed >= 0.08 and tr.Speed <= 0.75 and tr.WeightCurrent < 0.05 then
						aimYaw = ((tr.Speed - 0.10) / 0.62) * (2 * PI) - PI
					elseif (num == AIM_PITCH_R15 or num == AIM_PITCH_R6) and tr.Speed >= 0.08 and tr.Speed <= 0.75 and tr.WeightCurrent < 0.05 then
						aimPitch = math.clamp(((tr.Speed - 0.10) / 0.62) * PI - PI / 2, -PI / 2, PI / 2)
					else
						local bIdx = BEACON_LEGACY_DECODE[num]
						if bIdx and tr.WeightCurrent < 0.02 then -- legacy senders play their colour emote at ~0.005 weight; a real emote is weight ~1 and only passes <0.02 in its last few ms, which the 3-scan confirmation below rejects (the old <0.15-or-slow-speed test fired on every wave/laugh/dance fade)
							legacyHit, legacyIdx = num, bIdx
						elseif REMOTE_ANIMS[num] then
							animMatch = true
							if tr.Priority == Enum.AnimationPriority.Action4 and tr.WeightCurrent > 0.2 then hasFlightAnim = true end
						elseif num == "135974492686126" and tr.TimePosition < 0.35 then
							throwAnim = true
						elseif num == "123045974633773" then
							inspectAnim = true
						end
					end
				end
			end
		end
		if legacyHit then
			local ls = legacySeen[p]
			if ls and ls.id == legacyHit then ls.n += 1 else ls = { id = legacyHit, n = 1 } legacySeen[p] = ls end
			if ls.n >= 3 and not beaconCode then beaconCode = 21 + legacyIdx end
		else
			legacySeen[p] = nil
		end
		local aimDir = nil
		if aimYaw and aimPitch then
			local cp = math.cos(aimPitch)
			aimDir = Vector3.new(cp * math.sin(aimYaw), math.sin(aimPitch), cp * math.cos(aimYaw)).Unit
		end
		if beaconCode then
			local st = math.floor((beaconCode - 1) / 7) + 1
			local cIdx = (beaconCode - 1) % 7 + 1
			local col = (tool and FORK.color(tool)) or glowTone(BEACON_COLORS[cIdx]) -- beacon colour is authoritative; the latched colour must never repaint it (that made strikes land in some other colour)
			return st, ch, hum, root, col, cIdx, tool ~= nil, hasFlightAnim, throwAnim, aimDir
		end
		if tool and (tool:GetAttribute("Inspecting") == true or inspectAnim) then
			return 2, ch, hum, root, FORK.color(tool), 1, true, hasFlightAnim, throwAnim, aimDir
		end
		if realTransformed and ps then -- PlatformStand only: an ordinary jump (FloorMaterial Air) with a flying-pack bundle anim must not read as flight
			return 4, ch, hum, root, FORK.color(tool), 1, true, hasFlightAnim, throwAnim, aimDir
		end
		if hasFlightAnim and ps then -- no-tool fallback now needs BOTH an Action4 flight anim at real weight AND PlatformStand (script/other flyers), never a mere airborne jump with a common flying animation pack equipped
			return 4, ch, hum, root, latchedCol or Color3.fromRGB(43, 135, 255), 1, false, hasFlightAnim, throwAnim, aimDir
		end
		return 0
	end
	local function spawnRemoteStrikeImpact(pos, col)
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		local ig = { ensureFolder() }
		for _, fn in ipairs({ "Projectiles", "ClientNPCs", "ClientPets", "ClientCandySnow", "ToyHammerEffects" }) do
			local f = Workspace:FindFirstChild(fn)
			if f then ig[#ig + 1] = f end
		end
		rp.FilterDescendantsInstances = ig
		rp.RespectCanCollide = true
		local snap = Workspace:Raycast(pos + Vector3.new(0, 1, 0), Vector3.new(0, -20, 0), rp)
		local strikePos = snap and (snap.Position + Vector3.new(0, 3, 0)) or pos
		local fold = ensureFolder()
		FORK.zap(strikePos + Vector3.new(0, 26, 0), strikePos - Vector3.new(0, 3, 0), col, 0.45, 0.45, 2)
		local fx = RS:FindFirstChild("Effects") and RS.Effects:FindFirstChild("LightningFork")
		if fx then
			local p = Instance.new("Part")
			p.Name = "WP_RemoteStrikeVfx"
			p.Size = Vector3.new(0.2, 0.2, 0.2)
			p.Transparency = 1
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
			p.CFrame = CFrame.new(strikePos)
			for _, n in ipairs({ "StrikeMain", "StrikeBolt" }) do
				local src = fx:FindFirstChild(n)
				if src then src:Clone().Parent = p end
			end
			for _, d in ipairs(p:GetDescendants()) do
				if d:IsA("ParticleEmitter") then
					if d:GetAttribute("NoTint") ~= true then d.Color = ColorSequence.new(col) end
					d.Enabled = false
					local cnt = tonumber(d:GetAttribute("EmitCount")) or 12
					task.defer(function() pcall(d.Emit, d, cnt) end)
				end
			end
			p.Parent = fold
			Debris:AddItem(p, 1.8)
		end
		if snap then pcall(FORK.rockSfx, strikePos) end -- the game's earth rumble on remote impacts
		pcall(FORK.impactThunder, strikePos, col) -- thunder lands with the remote projectile
		local okR, thMod = pcall(require, RS.Modules:FindFirstChild("ToyHammerEffects"))
		if okR and thMod and thMod.GroundRocks and snap then
			pcall(thMod.GroundRocks, strikePos, fold)
		end
	end
	local function spawnRemoteThrowProj(ch, root, col, aimDir)
		local hand = ch:FindFirstChild("RightHand") or ch:FindFirstChild("Right Arm") or root
		local head = ch:FindFirstChild("Head")
		local look = (typeof(aimDir) == "Vector3" and aimDir.Magnitude > 0.1) and aimDir.Unit or root.CFrame.LookVector
		if not aimDir and head and head:IsA("BasePart") then
			local hl = head.CFrame.LookVector
			if hl:Dot(look) > 0.3 then look = Vector3.new(look.X, hl.Y * 0.7, look.Z).Unit end
		end
		local dir = look.Unit
		local origin = hand.Position
		local anchor = root.Position + Vector3.new(0, THROW_ANCHOR_Y, 0)
		local rp = RaycastParams.new()
		rp.FilterType = Enum.RaycastFilterType.Exclude
		local ig = { ch, ensureFolder() }
		for _, fn in ipairs({ "Projectiles", "ClientPets", "ClientCandySnow", "ToyHammerEffects" }) do
			local f = Workspace:FindFirstChild(fn)
			if f then ig[#ig + 1] = f end
		end
		rp.FilterDescendantsInstances = ig
		rp.RespectCanCollide = true
		local hit = Workspace:Raycast(anchor, dir * 150, rp)
		if hit and hit.Distance < 3 and hand ~= root and (origin - anchor).Magnitude > 0.4 then
			local handHit = Workspace:Raycast(origin, dir * 150, rp)
			if handHit and handHit.Distance > hit.Distance + 1 then hit = handHit end
		end
		local impactPos = hit and hit.Position or (anchor + dir * 150)
		local visualVec = impactPos - origin
		local totalDist = math.max(visualVec.Magnitude, 0.2)
		local visualDir = visualVec.Magnitude > 0.05 and visualVec.Unit or dir
		local tpl = findForkTemplate()
		local zg = tpl and tpl:FindFirstChild("ZeusGrip")
		local zmSrc = zg and zg:FindFirstChild("ZeusMain")
		local proj = zmSrc and zmSrc:Clone() or Instance.new("Part")
		proj.Name = "WP_RemoteThrowFork"
		for _, d in ipairs(proj:GetDescendants()) do
			if d:IsA("Motor6D") or d:IsA("WeldConstraint") or d:IsA("LuaSourceContainer") then d:Destroy()
			elseif d:IsA("ParticleEmitter") or d:IsA("Trail") then d.Color = ColorSequence.new(col) d.Enabled = true end
		end
		proj.Anchored, proj.CanCollide, proj.CanQuery, proj.CanTouch, proj.CastShadow, proj.Massless = true, false, false, false, false, true
		proj.Material = Enum.Material.Neon
		proj.Color = col
		proj.Transparency = 0
		if not zmSrc then proj.Size = Vector3.new(0.4, 0.4, 4) end
		local fx = RS:FindFirstChild("Effects") and RS.Effects:FindFirstChild("LightningFork")
		local srcTrail = fx and fx:FindFirstChild("BlinkTrail")
		local a0 = Instance.new("Attachment", proj) a0.Position = Vector3.new(0, 0.3, 0)
		local a1 = Instance.new("Attachment", proj) a1.Position = Vector3.new(0, -0.3, 0)
		local tr = (srcTrail and srcTrail:IsA("Trail")) and srcTrail:Clone() or Instance.new("Trail")
		tr.Attachment0, tr.Attachment1 = a0, a1
		tr.Color = ColorSequence.new(col)
		if not (srcTrail and srcTrail:IsA("Trail")) then tr.LightEmission = 1 end
		tr.Enabled = true
		tr.Parent = proj
		proj.CFrame = CFrame.lookAt(origin, origin + visualDir)
		proj.Parent = ensureFolder()
		local speed = 140
		local flown = 0
		local conn
		conn = RunService.Heartbeat:Connect(function(stepDt)
			if S.dead or not proj.Parent then if conn then conn:Disconnect() end return end
			local step = math.min(speed * stepDt, totalDist - flown)
			if step <= 0 then
				conn:Disconnect()
				proj:Destroy()
				spawnRemoteStrikeImpact(impactPos, col)
				return
			end
			flown += step
			local pos = origin + visualDir * flown
			proj.CFrame = CFrame.lookAt(pos, pos + visualDir)
			if flown >= totalDist - 0.01 then
				conn:Disconnect()
				proj:Destroy()
				spawnRemoteStrikeImpact(impactPos, col)
				return
			end
		end)
	end
	local THROW_ANIM_NUM = "135974492686126"
	local function normalizeRemoteFlightAnims(r)
		if FK.RemoteAnimNormalize == false then return end
		local hum = r.hum
		if not (hum and hum.Parent and hum.RigType == Enum.HumanoidRigType.R15) then return end
		local animator = hum:FindFirstChildOfClass("Animator")
		if not animator then return end
		local foreign = false
		for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
			if tr ~= r.hover and tr ~= r.glide and tr ~= r.emote then
				local id = tr.Animation and tr.Animation.AnimationId
				local num = id and id:match("(%d+)%s*$")
				if num and not REMOTE_ANIMS[num] and num ~= THROW_ANIM_NUM and tr.Looped and tr.Priority == Enum.AnimationPriority.Action4 then
					foreign = true
					pcall(function() tr:Stop(0.1) end)
				end
			end
		end
		if foreign then r.ownFlight = true end
		if r.ownFlight then
			local I = FK.IntendedAnims or {}
			local function loadR(id)
				local a = Instance.new("Animation")
				a.AnimationId = id
				local okA, t = pcall(function() return animator:LoadAnimation(a) end)
				a:Destroy()
				if okA and t then t.Priority = Enum.AnimationPriority.Action4 t.Looped = true return t end
			end
			if I.Hover and not r.hover then r.hover = loadR(I.Hover) end
			if I.Glide and not r.glide then r.glide = loadR(I.Glide) end
			if I.Boost and not r.boostTrack then r.boostTrack = loadR(I.Boost) end
			if r.hover and not r.hover.IsPlaying then pcall(function() r.hover:Play(0.2, 1, 1) end) end
			if r.glide and not r.glide.IsPlaying then pcall(function() r.glide:Play(0.2, 0.001, 1) end) end
			if r.boostTrack and not r.boostTrack.IsPlaying then pcall(function() r.boostTrack:Play(0.2, 0.001, 1) end) end
		end
	end
	local remoteScanT = 0
	updateRemoteFx = function(dt)
		remoteScanT += dt
		local scan = remoteScanT >= 0.04
		if scan then remoteScanT = 0 end
		if scan then
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= lp then
					local st, ch, hum, root, col, cIdx, hasRealTool, hasFlightAnim, throwAnim, aimDir = detectRemoteForkState(p)
					local cur = remoteFlyers[p]
					if st > 0 then
						if not cur or cur.ch ~= ch then
							destroyRemoteFx(p)
							cur = { ch = ch, hum = hum, root = root, col = col, cIdx = cIdx, state = 0, zapT = 0, lastThrowT = 0, inThrowWindow = false, hideUntil = 0, hasReal = hasRealTool, hasFlightAnim = hasFlightAnim }
							remoteFlyers[p] = cur
						end
						cur.hasReal = hasRealTool
						cur.hasFlightAnim = hasFlightAnim
						local now = os.clock()
						-- Handle remote throw strictly once per state=5 launch pulse when exact root-anchored aimDir is present
						if st == 5 then
							if aimDir and not cur.inThrowWindow and now - (cur.lastThrowT or 0) > 0.50 then
								cur.inThrowWindow = true
								cur.lastThrowT = now

								if not hasRealTool then
									cur.hideUntil = now + 0.9
									if cur.prop then cur.prop:Destroy() cur.prop = nil cur.propMode = nil end
									spawnRemoteThrowProj(ch, root, col, aimDir)
								end
							end
						else
							cur.inThrowWindow = false
						end
						-- remote Lightning Fork travel (state 6 pulse). The jump itself replicates with the character; this draws the blink effect between where the flyer was and where it landed.
						cur.posHist = cur.posHist or {}
						local ph = cur.posHist
						ph[#ph + 1] = { t = now, p = root.Position }
						while #ph > 0 and now - ph[1].t > 1 do table.remove(ph, 1) end
						if st == 6 then
							if not cur.inTravelWindow and now - (cur.lastTravelT or 0) > 0.6 then
								cur.inTravelWindow = true
								cur.lastTravelT = now
								if not hasRealTool then FORK.travelSfx(root) end -- the game's blink sound, heard at once
								if not hasRealTool then
									local fromPos
									for _, s in ipairs(ph) do
										if now - s.t >= 0.25 then fromPos = s.p else break end
									end
									cur.travelFrom = fromPos or ph[1].p
									cur.travelArmUntil = now + 0.9
								end
							end
						else
							cur.inTravelWindow = false
						end
						if cur.travelArmUntil and cur.travelFrom then
							if (root.Position - cur.travelFrom).Magnitude > 6 then
								local fromPos, rootRef = cur.travelFrom, root
								cur.travelArmUntil = nil
								task.delay(0.12, function() -- let the replicated position settle on the landing point
									if S.dead or not rootRef.Parent then return end
									FORK.travelFx(rootRef, fromPos, rootRef.Position, cur.col or col, true)
								end)
							elseif now > cur.travelArmUntil then
								cur.travelArmUntil = nil -- the position never moved: still show a strike at the flyer so the travel is not silent
								FORK.zap(root.Position - Vector3.new(0, 2, 0), root.Position + Vector3.new(0, 22, 0), col, 0.35, 0.4, 2)
							end
						end
						local effState = (st == 5 or st == 6) and (cur.prevStableState or 3) or st
						if st ~= 5 and st ~= 6 then cur.prevStableState = st end
						-- Ensure fork prop is always attached & visible whenever not hidden by a throw
						local wantProp = (effState <= 2) and "normal" or "transformed"
						local isOrig = (cIdx == 1)
						if hasRealTool or now < (cur.hideUntil or 0) then
							if cur.prop then cur.prop:Destroy() cur.prop = nil cur.propMode = nil end
						elseif cur.propMode ~= wantProp or not (cur.prop and cur.prop.Parent) or cur.cIdx ~= cIdx then
							if cur.prop then cur.prop:Destroy() end
							cur.prop = attachRemoteForkProp(ch, col, wantProp, isOrig)
							cur.propMode = wantProp
							cur.cIdx = cIdx
						end
						local prevState = cur.state
						if prevState ~= effState then
							local prevFx, prevT0 = cur.inspectFx, cur.inspectT0
							if prevState == 2 and prevFx then
								if not prevFx.climaxDone and (effState == 3 or (now - (prevT0 or now)) >= 3.2) then
									FORK.fireInspectClimax(prevFx, ch, root, col, {
										bolt = not hasRealTool,
										emitters = not hasRealTool,
										burstFn = fireRemoteBurst,
									})
								end
								FORK.stopInspectFx(prevFx)
								cur.inspectFx = nil
								cur.inspectTrack = nil
								cur.inspectT0 = nil
							end
							cur.state = effState
							clearRemoteBodyFx(cur)
							if effState == 2 then
								if not hasRealTool then
									cur.bodyFx = attachRemoteBodyFx(ch, col, "charge", cur.prop)
								end
								cur.inspectT0 = now
								cur.inspectFx = FORK.newInspectFx()
							elseif effState >= 3 and not hasRealTool then
								cur.bodyFx = attachRemoteBodyFx(ch, col, "transformed")
							end
							local animator = hum:FindFirstChildOfClass("Animator")
							if effState == 2 and animator then
								local foundTr
								for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
									if tr.Animation and tr.Animation.AnimationId:find("123045974633773", 1, true) then foundTr = tr break end
								end
								if foundTr then
									cur.inspectTrack = foundTr
								elseif not hasRealTool and hum.RigType == Enum.HumanoidRigType.R15 then
									local ia = Instance.new("Animation")
									ia.AnimationId = "rbxassetid://123045974633773"
									local okI, itr = pcall(function() return animator:LoadAnimation(ia) end)
									ia:Destroy()
									if okI and itr then
										itr.Priority = Enum.AnimationPriority.Action
										itr.Looped = false
										pcall(function() itr:Play(0.1, 1, 1.25) end)
										cur.inspect = itr
										cur.inspectTrack = itr
									end
								end
							elseif cur.inspect then
								pcall(function() cur.inspect:Stop(0.1) end)
								cur.inspect = nil
							end
							if effState == 4 then
								if not cur.trails then cur.trails = FORK.buildFxOn(ch, col, "WP_Remote") end
								FORK.zap(root.Position - Vector3.new(0, 3, 0), root.Position + Vector3.new(0, 22, 0), col, 0.35, 0.4, 2)
								FORK.sfx(root, "thunder", 0.9, 1.1, 1.8)
								FORK.sfx(root, "zap", 1, 0.8, 0.9)
								if FK.TakeoffGhosts and prevState ~= 4 then -- takeoff afterimages were local-flyer-only before: recreate them here from this client's beacon state-4 entry (script users only, clones never replicate)
									local gCh, gCol, gt0 = ch, col, os.clock()
									local gk = 0
									task.spawn(function()
										while not S.dead and gCh.Parent and cur.ch == gCh and cur.state == 4 and os.clock() - gt0 < (FK.RemoteGhostDuration or 2.6) do
											gk += 1
											pcall(spawnGhost, gk, gCh, gCol)
											task.wait(math.max(FK.TakeoffGhostInterval or 0.075, 0.02))
										end
									end)
								end
								if animator and hum.RigType == Enum.HumanoidRigType.R15 and not hasFlightAnim then
									local function loadR(id, prio, loop)
										local a = Instance.new("Animation")
										a.AnimationId = id
										local okA, tr = pcall(function() return animator:LoadAnimation(a) end)
										a:Destroy()
										if okA and tr then tr.Priority = prio tr.Looped = loop return tr end
									end
									cur.hover = cur.hover or loadR("rbxassetid://85564489381760", Enum.AnimationPriority.Action4, true)
									cur.glide = cur.glide or loadR("rbxassetid://78632293552542", Enum.AnimationPriority.Action4, true)
									if cur.hover and not cur.hover.IsPlaying then pcall(function() cur.hover:Play(0.2, 1, 1) end) end
									if cur.glide and not cur.glide.IsPlaying then pcall(function() cur.glide:Play(0.2, 0.001, 1) end) end
									if prevState ~= 4 then
										cur.emote = loadR(emoteInfo.animId or "rbxassetid://112089880074848", Enum.AnimationPriority.Action4, false)
										if cur.emote then
											local E = FK.TakeoffEmote or { Start = 0.22, Stop = 1.12, Speed = 1.15, FadeIn = 0.12, FadeOut = 0.30 }
											local dur = ((E.Stop or 1.12) - (E.Start or 0.22)) / math.max(E.Speed or 1.15, 0.1)
											pcall(function()
												cur.emote:Play(E.FadeIn or 0.12, 1, E.Speed or 1.15)
												cur.emote.TimePosition = E.Start or 0.22
											end)
											local emRef = cur.emote
											task.delay(math.max(dur - (E.FadeOut or 0.30), 0.1), function()
												if emRef.IsPlaying then pcall(function() emRef:Stop(E.FadeOut or 0.30) end) end
											end)
										end
									end
								end
							else
								clearRemoteTrails(cur)
								cur.ownFlight = nil if cur.hover then pcall(function() cur.hover:Stop(0.2) end) cur.hover = nil end
								if cur.glide then pcall(function() cur.glide:Stop(0.2) end) cur.glide = nil end
								if cur.emote then pcall(function() cur.emote:Stop(0.1) end) cur.emote = nil end
							end
						elseif cur.col ~= col then
							cur.col = col
							for _, e in ipairs(cur.trails or {}) do e[1].Color = ColorSequence.new(col) end
							recolorRemoteInst(cur.prop, col, cur.propMode == "transformed")
							for _, inst in ipairs(cur.bodyFx or {}) do recolorRemoteInst(inst, col, false) end
						end
					elseif cur then
						destroyRemoteFx(p)
					end
				end
			end
			for p in pairs(remoteFlyers) do
				if not p.Parent then destroyRemoteFx(p) end
			end
		end
		for _, r in pairs(remoteFlyers) do
			local root = r.root
			if root and root.Parent and r.state == 4 then
				local pos = root.Position
				local dtSafe = math.max(dt or 1/60, 1e-3)
				local dp = r.lastPos and (pos - r.lastPos) or Vector3.zero
				r.lastPos = pos
				local posVel = dp / dtSafe
				local rawVel = root.AssemblyLinearVelocity
				local vel = rawVel.Magnitude >= posVel.Magnitude and rawVel or posVel
				local sp = vel.Magnitude
				local speedFrac = math.clamp(sp / math.max(FK.Cruise * FK.BoostMultiplier, 1), 0, 1)
				local trailsOn = sp > 6
				r.normT = (r.normT or 0) + dt
				if r.normT >= 0.15 then
					r.normT = 0
					pcall(normalizeRemoteFlightAnims, r)
				end
				if r.hover and r.glide and (not r.hasFlightAnim or r.ownFlight) then
					local g = smooth((sp - FK.GlideStartSpeed) / math.max(FK.GlideFullSpeed - FK.GlideStartSpeed, 1))
					-- boost pose for remote own-flight script users. The replicating client already
					-- blends this when it runs the updated script; this local blend covers its older builds
					-- / other flight scripts, speed-matched exactly like the local flyer.
					local b = (r.boostTrack and math.clamp(r.boost or 0, 0, 1)) or 0
					pcall(function()
						r.hover:AdjustWeight(math.max((1 - g) * (1 - b), 0.001), 0.1)
						r.glide:AdjustWeight(math.max(g * (1 - b), 0.001), 0.1)
					end)
					if r.boostTrack then
						local base = math.max(FK.Cruise, 1)
						local target = math.clamp((sp - base) / (base * math.max((FK.BoostMultiplier or 1.9) - 1, 0.01)), 0, 1) * b
						r.boostF = (r.boostF or 0) + (target - (r.boostF or 0)) * (1 - math.exp(-4 * math.max(dt or 1/60, 1e-3)))
						pcall(function()
							r.boostTrack:AdjustWeight(math.max(b, 0.001), 0.1)
							r.boostTrack:AdjustSpeed(lerpn(FK.BoostAnimSpeedMin or 1, FK.BoostAnimSpeedMax or 1.9, r.boostF))
						end)
					end
				end
				for _, e in ipairs(r.trails or {}) do
					local obj = e[1]
					if obj.Parent then
						if e.kind == "arctrail" then
							FORK.arcTrailStep(e, dt, trailsOn, sp, r.col)
						elseif e.kind == "emitter" then
							obj.Enabled = true
							obj.Rate = lerpn(e.hoverRate, e.flightRate, speedFrac) * (1 + (r.boost or 0) * 0.35) * (FK.FxIntensity or 1) * (FK.BodyDensity or 1) -- same density + boost scaling the local flyer gets, so remote script users see the identical dense body particles
						end
					end
				end
				do -- the same electricity the flyer sees, driven by the measured velocity
					local hv = Vector3.new(vel.X, 0, vel.Z)
					r.heading = hv.Magnitude > 1 and hv.Unit or (r.heading or root.CFrame.LookVector)
					r.vel = vel
					r.boost = math.clamp((sp - FK.Cruise * 1.05) / math.max(FK.Cruise * (FK.BoostMultiplier - 1.05), 1), 0, 1)
					local hoverR = not (sp > 10)
					FORK.zapStepFor(r, root, dt, r.col, speedFrac, hoverR)
					FORK.auraFor(r, r.ch, root, dt, r.col, speedFrac, hoverR)
				end
			elseif root and root.Parent and r.state == 2 and r.inspectFx then
				local tr = r.inspectTrack
				local anim = tr and tr.IsPlaying and tr
				if not anim then
					local hum = r.hum
					local animator = hum and hum:FindFirstChildOfClass("Animator")
					if animator then
						for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
							if t.Animation and t.Animation.AnimationId:find("123045974633773", 1, true) then
								anim = t
								r.inspectTrack = t
								break
							end
						end
					end
				end
				local tp = anim and anim.TimePosition or 0
				local elapsed = (os.clock() - (r.inspectT0 or os.clock())) * 1.25
				if tp <= 0.02 and elapsed > 0.25 then tp = elapsed end
				FORK.stepInspectFx(r.inspectFx, r.ch, root, r.col, tp, {
					bolt = not r.hasReal,
					emitters = not r.hasReal,
					burstFn = fireRemoteBurst,
				}, r.prop, r.bodyFx)
			end
		end
	end
	connect(Players.PlayerRemoving, destroyRemoteFx)
	clearAllRemoteFx = function()
		for p in pairs(remoteFlyers) do destroyRemoteFx(p) end
	end
	end)()

	connect(lp.CharacterRemoving, cleanupNow)
	connect(lp.CharacterAdded, hookCharacter)
	if lp.Character then hookCharacter(lp.Character) end
	S.wasEligible = eligible(sailorTool())

	flight.IsFlying = function() return S.flying end
	flight.Takeoff = takeoff
	flight.Land = function() land("api") end
	flight.Reset = cleanupNow
	flight.JumpPress = onJumpPress -- what a jump press does for the triple jump counter (also usable from the executor)
	flight.AnimInfo = function() return S.anim and { ids = S.anim.ids, source = S.anim.src } or nil end
	flight.LayerInfo = function() return L and { m = L.m, prio = L.prio and L.prio.Name, flying = S.flying } or nil end -- read-only: the transform layer while an inspect plays
	function flight.Destroy()
		if MT.Destroy then pcall(MT.Destroy) end
		if flight.RestoreFootsteps then pcall(flight.RestoreFootsteps) end
		if S.dead then return end
		S.dead = true
		L = nil
		pcall(function() RunService:UnbindFromRenderStep("SailorFlightVisual") end)
		stopLocalBeacon()
		if clearAllRemoteFx then clearAllRemoteFx() end
		pcall(FORK.restoreRocks)
		cleanupNow()
		for _, c in ipairs(S.charConns) do c:Disconnect() end
		table.clear(S.charConns)
		if FORK.sfxCacheFolder then FORK.sfxCacheFolder:Destroy() FORK.sfxCacheFolder = nil FORK.sfxCache = nil end
		if S.folder then S.folder:Destroy() S.folder = nil end
	end
end

-- ===== Lightning Fork travel for previews =====
-- The game's T handler only fires LightningTravelEvent with a unit direction and the server moves you; a preview fork has no server tool, so the move is done locally for a held, Transformed preview fork (a real owned fork keeps the game's travel).
-- Key, Distance and Cooldown come from ThrowWeaponConfig.LightningFork.lightningTravel. The preview travels the full Distance along the flat aim direction, keeping its height; only a real wall in the path cuts it short. The blink is FORK.travelFx, with the game's 0.25s hide.
do
	local FORK = flight.Fork
	local cfg = { Key = Enum.KeyCode.T, Distance = 25, Cooldown = 2, WallPad = 2.5 }
	local lt = throwByTool.LightningFork and throwByTool.LightningFork.lightningTravel
	if type(lt) == "table" then
		cfg.Key = lt.Key or cfg.Key
		cfg.Distance = lt.Distance or cfg.Distance
		cfg.Cooldown = lt.Cooldown or cfg.Cooldown
	end
	local last = -math.huge

	local function forkInHand()
		local t = heldPreview()
		if t and t.Name == "LightningFork" and t:GetAttribute("Transformed") == true and t:GetAttribute("Inspecting") ~= true then return t end
		return nil
	end

	local function travel()
		local tool = forkInHand()
		if not tool then return false end
		local now = os.clock()
		if now - last < cfg.Cooldown then return false end
		local ch = lp.Character
		local root = ch and ch:FindFirstChild("HumanoidRootPart")
		local hum = ch and ch:FindFirstChildOfClass("Humanoid")
		local cam = Workspace.CurrentCamera
		if not (root and hum and hum.Health > 0 and cam) then return false end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local ignore = { ch }
		for _, n in ipairs({ "Projectiles", "ClientPets", "WP_SailorFlightFx" }) do
			local f = Workspace:FindFirstChild(n)
			if f then ignore[#ignore + 1] = f end
		end
		for _, p in ipairs(Players:GetPlayers()) do -- other players never block the blink, only the map does
			if p ~= lp and p.Character then ignore[#ignore + 1] = p.Character end
		end
		params.FilterDescendantsInstances = ignore
		params.RespectCanCollide = true
		local look = cam.CFrame.LookVector
		local aim = Workspace:Raycast(cam.CFrame.Position, look * 300, params)
		local target = aim and aim.Position or (cam.CFrame.Position + look * 300)
		-- the game sends the server a direction only, never the aim distance, so the preview goes the full Distance along the
		-- flat aim direction. Keeping the Y also stops a downward camera from pushing the character into the ground.
		local want = target - root.Position
		local flat = Vector3.new(want.X, 0, want.Z)
		if flat.Magnitude < 0.5 then flat = Vector3.new(look.X, 0, look.Z) end
		if flat.Magnitude < 0.5 then flat = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z) end
		if flat.Magnitude < 0.05 then return false end
		flat = flat.Unit
		local dist = cfg.Distance
		local wall = Workspace:Raycast(root.Position, flat * (dist + cfg.WallPad), params)
		if wall then dist = math.max(0, (wall.Position - root.Position).Magnitude - cfg.WallPad) end
		if dist < 1 then return false end
		last = now
		local from = root.Position
		local to = Vector3.new(from.X + flat.X * dist, from.Y, from.Z + flat.Z * dist)
		root.CFrame = CFrame.new(to) * root.CFrame.Rotation
		if flight.MarkTravel then pcall(flight.MarkTravel) end -- tell other script users (beacon state 6)
		FORK.travelFx(root, from, to, FORK.color(tool), false) -- same blink (and 0.25s hide) other script users draw
		return true
	end

	connect(UIS.InputBegan, function(input) -- gameProcessed is ignored on purpose: the game's own bound T action sinks the key
		if input.KeyCode ~= cfg.Key or UIS:GetFocusedTextBox() then return end
		pcall(travel)
	end)
	flight.ForkTravel = travel -- also callable from the executor

	-- touch. On phones the game's own "Travel" button (ContextActionUtility: an ImageButton "LightningTravelButton" under TouchGui's JumpButton)
	-- calls only the game's onTravelAction, which fires LightningTravelEvent and never produces KeyCode T, so the preview travel above never ran.
	-- Its press now also runs travel(); travel() itself does nothing unless a Transformed PREVIEW fork is held, so a real fork keeps the server travel only.
	do
		local hookedButtons = setmetatable({}, { __mode = "k" })
		local function hookTravelButton(b)
			if hookedButtons[b] or b.Name ~= "LightningTravelButton" or not b:IsA("GuiButton") then return end
			hookedButtons[b] = true
			connect(b.InputBegan, function(input)
				local t = input.UserInputType
				if t ~= Enum.UserInputType.Touch and t ~= Enum.UserInputType.MouseButton1 then return end
				if input.UserInputState ~= Enum.UserInputState.Begin then return end
				pcall(travel)
			end)
		end
		local pg = lp:FindFirstChildOfClass("PlayerGui")
		if pg then
			for _, d in ipairs(pg:GetDescendants()) do hookTravelButton(d) end
			connect(pg.DescendantAdded, hookTravelButton)
		end
	end

	-- ownership gate. A client cannot prove ownership; it can only tell a real tool (no WP_Preview attribute) from a preview clone.
	-- The server stays the validator: it only accepts RunawaySwing / HitRunawayEvent from a tool it granted. Nothing here fires a remote.
	function FORK.OwnedFork()
		local t = realTool("LightningFork")
		if t and t.Parent and t:IsA("Tool") and not t:GetAttribute(PREVIEW_ATTR) then return t end
		return nil
	end
	function flight.CatchGate() -- returns ok, reason, tool
		if heldPreview() then return false, "preview in hand" end
		local owned = FORK.OwnedFork()
		if not owned then return false, "no real LightningFork" end
		local ch = lp.Character
		if not (ch and owned.Parent == ch) then return false, "real fork not in hand" end
		if owned:GetAttribute("Inspecting") == true then return false, "inspecting" end
		return true, "ok", owned
	end
end

-- ===== Final Candy Cane shoot sound + dual-gun animation =====
-- Passive multiplayer sync: cane FX below key off replicated signals (projectile bursts, TwirlAt/DashAt attributes, PistolDash velocity) and are recreated locally per client, so any other script user sees/hears your cane FX at your cane -- and you see/hears theirs. Nothing is fired to the server.
-- Sound: the tier-3 cane's shot replaces the game's V3Launch whoosh (9114659666, muted whenever it spawns) with 102903185855295 (5.06s), trimmed per shot (~0.8s); triggered by the game's muzzle BurstVfx, like the shot itself.
-- Animation: each dual-pistol shot gets a side-coloured spinning candy streak at that gun's muzzle, a tracer to the impact BurstVfx, a recoil kick and an FOV punch; the firing side's shoulder kicks up in a muzzle-climb and the SnowPistol model flips/rolls with it (PreSimulation, Base/Written cache).
-- Magnet is deliberately untouched: the game's Transformed gate on the held tier>=2 cane is left to its own inspect/twirl transform.
local CANE_SHOOT_ID = "rbxassetid://102903185855295"
local caneRandom = Random.new()
local CANE_LAUNCH_ID = "rbxassetid://9114659666"
local caneSndProjFolder, caneSndTerrainAtt
local caneLastShot, caneFovBusy = nil, false
local caneShotAt = setmetatable({}, { __mode = "k" }) -- character -> last shot time (idle inactivity gate)
local caneKick = nil
local caneJointCache = setmetatable({}, { __mode = "k" })

local function muteCaneLaunch()
	for _, root in ipairs({ Workspace.Terrain, Workspace:FindFirstChild("Projectiles") }) do
		if root then
			for _, d in ipairs(root:GetDescendants()) do
				if d:IsA("Sound") and d.SoundId == CANE_LAUNCH_ID then d.Volume = 0 d:Stop() end
			end
		end
	end
end

local function playCaneShot(cf)
	local host = Instance.new("Part")
	host.Name = "WP_CaneShotSnd"
	host.Shape = Enum.PartType.Ball
	host.Size = Vector3.new(0.2, 0.2, 0.2)
	host.CFrame = cf
	host.Anchored, host.CanCollide, host.CanTouch, host.CanQuery, host.Massless = true, false, false, false, true
	host.Transparency = 1
	host.Parent = Workspace
	local sounds = {}
	for _, mix in ipairs({ { CANE_SHOOT_ID, 0.85 } }) do
		local s = Instance.new("Sound")
		s.SoundId = mix[1]
		s.Volume = mix[2]
		s.RollOffMode = Enum.RollOffMode.Inverse
		s.RollOffMinDistance = 5
		s.MaxDistance = 300
		s.Parent = host
		s:Play()
		sounds[#sounds + 1] = s
	end
	task.spawn(function() -- trim: fade out and stop at ~0.8s so rapid fire does not stack the full assets
		task.wait(0.55)
		for _, s in ipairs(sounds) do
			if s.Parent then pcall(function() TweenService:Create(s, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Volume = 0 }):Play() end) end
		end
		task.wait(0.3)
		for _, s in ipairs(sounds) do
			if s.Parent then s:Stop() end
		end
	end)
	Debris:AddItem(host, 1.2)
end

-- Impact only: clone the game's HitBlaster attachment, re-emit its Specs emitters (pink glitters, life 1-2s) at a multiple of EmitCount, plus its Star emitter shrunk to 35% (small twinkling stars, never the big flare; "blue star 1" excluded). No new particle types; lifetimes stay the game's own.
-- The game's own Star/Shockwave at impact are stripped elsewhere (the big flare is replaced by its sound, canePinkSound); at the muzzle no pink burst is added and pink emitters are stripped, so nothing pink spawns in the hand.
local function caneIsPink(d)
	local c = d.Color.Keypoints[1] and d.Color.Keypoints[1].Value
	return c and c.R > 0.9 and c.G > 0.3 and c.G < 0.55 and c.B > 0.6
end

local function caneColorIsGreen(d)
	local c = d.Color.Keypoints[1] and d.Color.Keypoints[1].Value
	return c and c.G > c.R + 0.1 and c.G > c.B + 0.1
end

-- left-gun color swap: pink particles -> game green, green sparks -> game pink; right gun unchanged
local function caneSwapColor(d, toGreen)
	local kps = {}
	for _, kp in ipairs(d.Color.Keypoints) do
		local c = kp.Value
		if toGreen and c.R > 0.9 and c.G > 0.3 and c.G < 0.55 and c.B > 0.6 then
			c = Color3.new(0.27, 0.78, 0.43)
		elseif not toGreen and c.G > c.R + 0.1 and c.G > c.B + 0.1 then
			c = Color3.new(1, 0.41, 0.71)
		end
		kps[#kps + 1] = ColorSequenceKeypoint.new(kp.Time, c)
	end
	d.Color = ColorSequence.new(kps)
end

local function caneSwapBlastColor(d) -- Blast blues -> mint greens (swap G/B on blue-dominant stops); white unchanged
	local kps = {}
	for _, kp in ipairs(d.Color.Keypoints) do
		local c = kp.Value
		if c.B > c.G and c.G > c.R then
			c = Color3.new(c.R, c.B, c.G)
		end
		kps[#kps + 1] = ColorSequenceKeypoint.new(kp.Time, c)
	end
	d.Color = ColorSequence.new(kps)
end

local function caneCandySwapColor(d) -- candy flare left-gun swap: R<->G per stop (pink/orange stops -> greens, mint stop -> pink, white/gray unchanged)
	local kps = {}
	for _, kp in ipairs(d.Color.Keypoints) do
		local c = kp.Value
		if c.R ~= c.G then
			c = Color3.new(c.G, c.R, c.B)
		end
		kps[#kps + 1] = ColorSequenceKeypoint.new(kp.Time, c)
	end
	d.Color = ColorSequence.new(kps)
end

local function caneStripBurst(inst, impactOnly, side)
	for _, d in ipairs(inst:GetDescendants()) do
		local wasPink = d:IsA("ParticleEmitter") and caneIsPink(d)
		if impactOnly and side and side < 0 and d:IsA("ParticleEmitter") then
			if wasPink then caneSwapColor(d, true) elseif caneColorIsGreen(d) then caneSwapColor(d, false) end
		end
		if impactOnly and wasPink and d.Name == "Shockwave" then
			d.Lifetime = NumberRange.new(d.Lifetime.Min * 4, d.Lifetime.Max * 4) -- small impact circle lingers as a ripple
			d.Brightness = 12 -- readable next to the candy flash (template was 5, too dim to see)
		end
		if wasPink then
			if not impactOnly or d.Name == "Star" or d.Name == "blue star 1" or d.Name == "7" or d.Name == "Spark" then
				d.Rate = 0
				d.Enabled = false
				d:SetAttribute("EmitCount", 0)
				d.Transparency = NumberSequence.new(1)
				d.Size = NumberSequence.new(0)
			end
		end
	end
end

-- No global star strip: the game's original impact explosion stays vanilla. Only stacked older copies' star clones are swept (cleanupOldCaneFx).
local function canePinkBurst(cf, folderName, templateName, mult, side)
	local effects = RS:FindFirstChild("Effects")
	local folder = effects and effects:FindFirstChild(folderName)
	local src = folder and folder:FindFirstChild(templateName)
	if not src then return end
	local host = Instance.new("Part")
	host.Name = "WP_CanePinkBurst"
	host.Shape = Enum.PartType.Ball
	host.Size = Vector3.new(0.2, 0.2, 0.2)
	host.CFrame = cf
	host.Anchored, host.CanCollide, host.CanTouch, host.CanQuery, host.Massless = true, false, false, false, true
	host.Transparency = 1
	host.Parent = Workspace
	local att = src:Clone()
	att.Parent = host
	local life = 0
	for _, d in ipairs(att:GetDescendants()) do
		if d:IsA("ParticleEmitter") then
			if caneIsPink(d) and d.Name == "Specs" then
				if side and side < 0 then caneSwapColor(d, true) end
				d.Enabled = true
				local count = tonumber(d:GetAttribute("EmitCount")) or 8
				pcall(function() d:Emit(math.max(1, math.ceil(count * mult))) end)
				life = math.max(life, d.Lifetime.Max)
			elseif caneIsPink(d) and d.Name == "Star" then
				-- little stars alongside the glitters: the Star emitter shrunk to 35% so they twinkle small and fade fast (its own short life), never the big flare (blue star 1 stays excluded: even shrunk it is ~3 studs)
				local scaled = {}
				for _, kp in ipairs(d.Size.Keypoints) do scaled[#scaled + 1] = NumberSequenceKeypoint.new(kp.Time, kp.Value * 0.35, kp.Envelope * 0.35) end
				d.Size = NumberSequence.new(scaled)
				d.Lifetime = NumberRange.new(1.2, 2.0) -- linger like the Specs glitters (instead of the original 0.4-0.6s)
				if side and side < 0 then caneSwapColor(d, true) end
				d.Enabled = true
				local count = tonumber(d:GetAttribute("EmitCount")) or 8
				pcall(function() d:Emit(math.max(1, math.ceil(count * 1.5))) end)
				life = math.max(life, d.Lifetime.Max)
			else
				d:Destroy()
			end
		elseif d:IsA("Sound") then
			d:Destroy()
		end
	end
	Debris:AddItem(host, life + 0.4)
end

-- BIG FLARE SLOT (impact only): the game's full-size HitBlaster Star flare is stripped by caneStripBurst and replaced by its sound (canePinkSound).
-- That slot plays the Candy2026Effect death effect (Knife VS Gun Duels) rebuilt verbatim from the embedded dump below: all 94 emitters with every property/curve/attribute, emitted per EmitCount/EmitDelay at the impact CFrame.
-- Visual only (no DeatheffectHit sound); scaled 0.32x, except the spinning Wave rings (Shockwave1/2, CircleThing1/2, ExpandingCircleNyght1) at 0.7x with a second emit. No life tuning, no emitter skips.
local caneCandyFlare
do
	local DebrisSvc = game:GetService("Debris")
	local HttpService = game:GetService("HttpService")
	local DATA_JSON = [==[{"config":{"sounds":["DeathEffects/Candy2026Effect/DeatheffectHit"],"template":"Candy2026Effect","position":"Torso","part":"FXPart","count":1,"behavior":"Burst"},"gameId":7108384194,"sound":{"playbackSpeed":1,"path":"SoundService.Sounds.DeathEffects.Candy2026Effect.DeatheffectHit","rollOffMaxDistance":10000,"volume":1,"soundId":"rbxassetid://135460063456064","looped":false,"rollOffMinDistance":10},"sourcePlace":120700541929930,"fxPart":{"cframe":{"rot":[1,0,0,0,1,0,0,0,1],"pos":[1000.7559814453125,118,-1241.333984375]},"canQuery":false,"canCollide":false,"color":[0.6392157077789307,0.6352941393852234,0.6470588445663452],"class":"Part","canTouch":false,"reflectance":0,"castShadow":true,"transparency":1,"name":"FXPart","anchored":true,"attributes":[],"material":"Plastic","children":[{"rotation":[-0,0,-0],"visible":false,"attributes":[],"position":[0,0,0],"cframe":{"rot":[1,0,0,0,1,0,0,0,1],"pos":[0,0,0]},"class":"Attachment","children":[{"class":"ParticleEmitter","flipbookStartRandom":true,"timeScale":1,"attributes":{"EmitDelay":0.10159744408945687,"TimeScale_End":1,"TimeScale_Duration":0.06773162939297126,"EmitCount":1,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":0.005158276297152042,"max":0.005158276297152042},"brightness":5,"enabled":false,"flipbookMode":"Loop","rotSpeed":{"min":0,"max":0},"rate":1.4764150381088257,"velocityInheritance":0,"name":"Glow1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":1},{"e":0,"t":0.05000000074505806,"v":0.5},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":0,"max":0},"lightInfluence":0,"rotationRange":{"min":0,"max":0},"lifetime":{"min":0.13546326756477357,"max":0.13546326756477357},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.10000000149011612,"v":5.971676349639893},{"e":0,"t":0.20000000298023225,"v":7.858734130859375},{"e":0,"t":0.30000001192092898,"v":9.065093994140625},{"e":0,"t":0.4000000059604645,"v":9.914231300354004},{"e":0,"t":0.5,"v":10.531045913696289},{"e":0,"t":0.6000000238418579,"v":10.979012489318848},{"e":0,"t":0.699999988079071,"v":11.2951078414917},{"e":0,"t":0.800000011920929,"v":11.502408027648926},{"e":0,"t":0.8999999761581421,"v":11.615586280822754},{"e":0,"t":1,"v":11.645949363708496},{"e":0,"t":1,"v":11.645949363708496}],"zOffset":0.800000011920929,"texture":"rbxassetid://12160798454","orientation":"FacingCamera","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":0},{"class":"ParticleEmitter","flipbookStartRandom":true,"timeScale":1,"attributes":{"EmitDelay":0.20319488817891374,"TimeScale_End":1,"TimeScale_Duration":0.06773162939297126,"EmitCount":1,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":0.005158276297152042,"max":0.005158276297152042},"brightness":5,"enabled":false,"flipbookMode":"Loop","rotSpeed":{"min":0,"max":0},"rate":1.4764150381088257,"velocityInheritance":0,"name":"Glow2","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":1},{"e":0,"t":0.05000000074505806,"v":0.9300000071525574},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":0,"max":0},"lightInfluence":0,"rotationRange":{"min":0,"max":0},"lifetime":{"min":0.6773163080215454,"max":0.6773163080215454},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":10.869553565979004},{"e":0,"t":1,"v":10.869553565979004}],"zOffset":0.10000000149011612,"texture":"rbxassetid://12160798454","orientation":"FacingCamera","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":true,"timeScale":1,"attributes":{"EmitDelay":0.216741214057508,"TimeScale_End":1,"TimeScale_Duration":0.06773162939297126,"EmitCount":1,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":0.0014230343513190747,"max":0.0014230343513190747},"brightness":10,"enabled":false,"flipbookMode":"Loop","rotSpeed":{"min":0,"max":0},"rate":3.691037654876709,"velocityInheritance":0,"name":"Glow3","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.10000000149011612,"v":0.49223199486732485},{"e":0,"t":0.20000000298023225,"v":1.6741864681243897},{"e":0,"t":0.30000001192092898,"v":3.0928356647491457},{"e":0,"t":0.4000000059604645,"v":4.447231292724609},{"e":0,"t":0.5,"v":5.602423667907715},{"e":0,"t":0.6000000238418579,"v":6.5186076164245609},{"e":0,"t":0.699999988079071,"v":7.197717189788818},{"e":0,"t":0.800000011920929,"v":7.656946182250977},{"e":0,"t":0.8999999761581421,"v":7.917462348937988},{"e":0,"t":1,"v":8}],"transparencySeq":[{"e":0,"t":0,"v":1},{"e":0,"t":0.05000000074505806,"v":0.5},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":0,"max":0},"lightInfluence":0,"rotationRange":{"min":90,"max":90},"lifetime":{"min":0.20319490134716035,"max":0.20319490134716035},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":1.552793264389038},{"e":0,"t":0.523762047290802,"v":1.1894396543502808},{"e":0,"t":1,"v":0}],"zOffset":0,"texture":"rbxassetid://12160798454","orientation":"FacingCamera","acceleration":[0,0,0],"emissionDirection":"Right","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":true,"timeScale":1,"attributes":{"EmitDelay":0.10159744408945687,"TimeScale_End":1,"TimeScale_Duration":0.06773162939297126,"EmitCount":1,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":0.11737942695617676,"max":0.11737942695617676},"brightness":15,"enabled":false,"flipbookMode":"Loop","rotSpeed":{"min":0,"max":0},"rate":36.910377502441409,"velocityInheritance":0,"name":"GlowRing1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":1},{"e":0,"t":0.22352801263332368,"v":0.715999960899353},{"e":0,"t":0.4095280170440674,"v":0.8926666378974915},{"e":0,"t":0.6717620491981506,"v":0.9893332719802856},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":0,"max":0},"lightInfluence":0,"rotationRange":{"min":0,"max":0},"lifetime":{"min":0.5418530702590942,"max":0.5418530702590942},"children":[],"spreadAngle":[-360,360],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":36.910377502441409,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.10000000149011612,"v":3.6021249294281008},{"e":0,"t":0.20000000298023225,"v":5.092104911804199},{"e":0,"t":0.30000001192092898,"v":6.120848178863525},{"e":0,"t":0.4000000059604645,"v":6.881519317626953},{"e":0,"t":0.5,"v":7.453245162963867},{"e":0,"t":0.6000000238418579,"v":7.8786845207214359},{"e":0,"t":0.699999988079071,"v":8.184368133544922},{"e":0,"t":0.800000011920929,"v":8.388360023498536},{"e":0,"t":0.8999999761581421,"v":8.5037260055542},{"e":0,"t":1,"v":8.540362358093262}],"zOffset":1.2999999523162842,"texture":"http://www.roblox.com/asset/?id=13450667463","orientation":"FacingCamera","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":true,"timeScale":1,"attributes":{"EmitDelay":0.10159744408945687,"TimeScale_End":1,"TimeScale_Duration":0.06773162939297126,"EmitCount":1,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":0.0011650200467556716,"max":0.0011650200467556716},"brightness":10,"enabled":false,"flipbookMode":"Loop","rotSpeed":{"min":0,"max":0},"rate":1.4764150381088257,"velocityInheritance":0,"name":"GlowRing2","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0.25},{"e":0,"t":0.20000000298023225,"v":1},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":0,"max":0},"lightInfluence":0,"rotationRange":{"min":0,"max":0},"lifetime":{"min":0.6773163080215454,"max":0.6773163080215454},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.10000000149011612,"v":6.800673484802246},{"e":0,"t":0.20000000298023225,"v":8.717073440551758},{"e":0,"t":0.30000001192092898,"v":9.84090518951416},{"e":0,"t":0.4000000059604645,"v":10.561905860900879},{"e":0,"t":0.5,"v":11.032474517822266},{"e":0,"t":0.6000000238418579,"v":11.332484245300293},{"e":0,"t":0.699999988079071,"v":11.511512756347657},{"e":0,"t":0.800000011920929,"v":11.604701042175293},{"e":0,"t":0.8999999761581421,"v":11.64050006866455},{"e":0,"t":1,"v":11.645949363708496},{"e":0,"t":1,"v":11.645949363708496}],"zOffset":1.2000000476837159,"texture":"rbxassetid://13348146849","orientation":"FacingCamera","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":0.6499999761581421,"attributes":{"EmitDelay":0.10159744408945687,"TimeScale_End":0.6499999761581421,"TimeScale_Duration":0.06773162939297126,"EmitCount":5,"EmitDuration":0,"TimeScale_Start":0.6499999761581421},"speed":{"min":0,"max":0},"brightness":5,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":-14.764150619506836,"max":14.764150619506836},"rate":1.4764150381088257,"velocityInheritance":0,"name":"Impact1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0.8500000238418579},{"e":0,"t":0.10000000149011612,"v":0.921984076499939},{"e":0,"t":0.20000000298023225,"v":0.9456621408462524},{"e":0,"t":0.30000001192092898,"v":0.9612757563591003},{"e":0,"t":0.4000000059604645,"v":0.9726473689079285},{"e":0,"t":0.5,"v":0.981249988079071},{"e":0,"t":0.6000000238418579,"v":0.9878283739089966},{"e":0,"t":0.699999988079071,"v":0.9928098917007446},{"e":0,"t":0.800000011920929,"v":0.996448814868927},{"e":0,"t":0.8999999761581421,"v":0.9988740086555481},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":30,"max":30},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.10159745067358017,"max":0.10159745067358017},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"None","sizeSeq":[{"e":0.6167555451393127,"t":0,"v":0},{"e":0.6167555451393127,"t":0.10000000149011612,"v":5.623563766479492},{"e":0.6167555451393127,"t":0.20000000298023225,"v":7.473350524902344},{"e":0.6167555451393127,"t":0.30000001192092898,"v":8.69312572479248},{"e":0.6167555451393127,"t":0.4000000059604645,"v":9.581501960754395},{"e":0.6167555451393127,"t":0.5,"v":10.253560066223145},{"e":0.6167555451393127,"t":0.6000000238418579,"v":10.767477035522461},{"e":0.6167555451393127,"t":0.699999988079071,"v":11.156645774841309},{"e":0.6167555451393127,"t":0.800000011920929,"v":11.440923690795899},{"e":0.6167555451393127,"t":0.8999999761581421,"v":11.630388259887696},{"e":0.6167555451393127,"t":1,"v":11.718353271484375}],"zOffset":1,"texture":"rbxassetid://15112965255","orientation":"FacingCamera","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":true,"timeScale":1,"attributes":{"EmitDelay":0.10159744408945687,"TimeScale_End":1,"TimeScale_Duration":0.06773162939297126,"EmitCount":1,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":0.11737942695617676,"max":0.11737942695617676},"brightness":3,"enabled":false,"flipbookMode":"Loop","rotSpeed":{"min":0,"max":0},"rate":36.910377502441409,"velocityInheritance":0,"name":"RainbowRing1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0.6026666164398193},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":0,"max":0},"lightInfluence":0,"rotationRange":{"min":0,"max":0},"lifetime":{"min":0.5418530702590942,"max":0.5418530702590942},"children":[],"spreadAngle":[-360,360],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":36.910377502441409,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.10000000149011612,"v":4.697451114654541},{"e":0,"t":0.20000000298023225,"v":7.174999713897705},{"e":0,"t":0.30000001192092898,"v":9.046340942382813},{"e":0,"t":0.4000000059604645,"v":10.511147499084473},{"e":0,"t":0.5,"v":11.658797264099121},{"e":0,"t":0.6000000238418579,"v":12.54103946685791},{"e":0,"t":0.699999988079071,"v":13.19206428527832},{"e":0,"t":0.800000011920929,"v":13.636373519897461},{"e":0,"t":0.8999999761581421,"v":13.892520904541016},{"e":0,"t":1,"v":13.975140571594239}],"zOffset":1.2999999523162842,"texture":"rbxassetid://17719943256","orientation":"FacingCamera","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.216741214057508,"TimeScale_End":1,"TimeScale_Duration":0.06773162939297126,"EmitCount":15,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":51.582763671875,"max":103.16552734375},"brightness":7,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":73.82075500488281,"velocityInheritance":0,"name":"Shards1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":30,"max":30},"lightInfluence":0,"rotationRange":{"min":0,"max":0},"lifetime":{"min":0.16932907700538636,"max":0.2709265351295471},"children":[],"spreadAngle":[-360,360],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":8.120283126831055,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":0},{"e":2.4456489086151125,"t":0.04859999939799309,"v":2.6203386783599855},{"e":0,"t":1,"v":0}],"zOffset":2,"texture":"rbxassetid://7046374898","orientation":"VelocityParallel","acceleration":[0,0,0],"emissionDirection":"Front","lightEmission":0.4000000059604645},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.216741214057508,"TimeScale_End":1,"TimeScale_Duration":0.06773162939297126,"EmitCount":15,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":51.582763671875,"max":103.16552734375},"brightness":10,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":73.82075500488281,"velocityInheritance":0,"name":"Shards2","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":30,"max":30},"lightInfluence":0,"rotationRange":{"min":0,"max":0},"lifetime":{"min":0.16932907700538636,"max":0.2709265351295471},"children":[],"spreadAngle":[-360,360],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":8.120283126831055,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":0},{"e":2.4456489086151125,"t":0.04859999939799309,"v":2.6203386783599855},{"e":0,"t":1,"v":0}],"zOffset":2,"texture":"rbxassetid://7046374898","orientation":"VelocityParallel","acceleration":[0,0,0],"emissionDirection":"Front","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.216741214057508,"TimeScale_End":1,"TimeScale_Duration":0.06773162939297126,"EmitCount":15,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":77.37415313720703,"max":128.9569091796875},"brightness":7,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":73.82075500488281,"velocityInheritance":0,"name":"Shards3","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0.10000000149011612,"t":0,"v":1.2999999523162842},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":30,"max":30},"lightInfluence":0,"rotationRange":{"min":90,"max":90},"lifetime":{"min":0.16932907700538636,"max":0.6773163080215454},"children":[],"spreadAngle":[-360,360],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":8.120283126831055,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":0},{"e":1.1645948886871338,"t":0.04859999939799309,"v":1.552793264389038},{"e":0,"t":1,"v":0}],"zOffset":2,"texture":"rbxassetid://10439119562","orientation":"VelocityParallel","acceleration":[0,0,0],"emissionDirection":"Front","lightEmission":0.4000000059604645},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.216741214057508,"TimeScale_End":1,"TimeScale_Duration":0.06773162939297126,"EmitCount":15,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":77.37415313720703,"max":128.9569091796875},"brightness":10,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":73.82075500488281,"velocityInheritance":0,"name":"Shards4","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0.10000000149011612,"t":0,"v":1.2999999523162842},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":30,"max":30},"lightInfluence":0,"rotationRange":{"min":90,"max":90},"lifetime":{"min":0.16932907700538636,"max":0.6773163080215454},"children":[],"spreadAngle":[-360,360],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":8.120283126831055,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":0},{"e":1.1645948886871338,"t":0.04859999939799309,"v":1.552793264389038},{"e":0,"t":1,"v":0}],"zOffset":2,"texture":"rbxassetid://10439119562","orientation":"VelocityParallel","acceleration":[0,0,0],"emissionDirection":"Front","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.216741214057508,"TimeScale_End":1,"TimeScale_Duration":0.06773162939297126,"EmitCount":15,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":77.37415313720703,"max":103.16552734375},"brightness":7,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":73.82075500488281,"velocityInheritance":0,"name":"Shards5","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":30,"max":30},"lightInfluence":0,"rotationRange":{"min":90,"max":90},"lifetime":{"min":0.23028753697872163,"max":0.6773163080215454},"children":[],"spreadAngle":[-360,360],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":10.334905624389649,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":0},{"e":0.5240676999092102,"t":0.04859999939799309,"v":1.0481353998184205},{"e":0,"t":1,"v":0}],"zOffset":2,"texture":"rbxassetid://10439119562","orientation":"VelocityParallel","acceleration":[0,0,0],"emissionDirection":"Front","lightEmission":0.4000000059604645},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.216741214057508,"TimeScale_End":1,"TimeScale_Duration":0.06773162939297126,"EmitCount":15,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":77.37415313720703,"max":103.16552734375},"brightness":10,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":73.82075500488281,"velocityInheritance":0,"name":"Shards6","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":30,"max":30},"lightInfluence":0,"rotationRange":{"min":90,"max":90},"lifetime":{"min":0.23028753697872163,"max":0.6773163080215454},"children":[],"spreadAngle":[-360,360],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":10.334905624389649,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":0},{"e":0.5240676999092102,"t":0.04859999939799309,"v":1.0481353998184205},{"e":0,"t":1,"v":0}],"zOffset":2,"texture":"rbxassetid://10439119562","orientation":"VelocityParallel","acceleration":[0,0,0],"emissionDirection":"Front","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0,"TimeScale_End":1,"TimeScale_Duration":0.06773162939297126,"EmitCount":1,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":0.18085259199142457,"max":0.18085259199142457},"brightness":5,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":22.14622688293457,"velocityInheritance":0,"name":"Star1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0.185333251953125},{"e":0,"t":0.1397620290517807,"v":-0.23466674983501435},{"e":0,"t":0.3157620131969452,"v":0.01866658590734005},{"e":0,"t":1,"v":-0.25}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":0,"max":0},"lifetime":{"min":0.06773163378238678,"max":0.06773163378238678},"children":[],"spreadAngle":[360,360],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":14.764150619506836,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":0,"t":0,"v":16.977384567260743},{"e":0,"t":0.10776202380657196,"v":12.721718788146973},{"e":0,"t":0.23976202309131623,"v":8.966939926147461},{"e":0,"t":0.33176201581954958,"v":6.7429962158203129},{"e":0,"t":0.4357620179653168,"v":5.052799701690674},{"e":0,"t":0.5297620296478272,"v":3.273644208908081},{"e":0,"t":0.6000000238418579,"v":3.1004889011383058},{"e":0,"t":0.699999988079071,"v":2.153137445449829},{"e":0,"t":0.800000011920929,"v":1.3250658512115479},{"e":0,"t":0.8999999761581421,"v":0.6048189401626587},{"e":0,"t":1,"v":1.783004677236022e-7},{"e":0,"t":1,"v":0}],"zOffset":3,"texture":"rbxassetid://12758468376","orientation":"FacingCamera","acceleration":[0,0,0],"emissionDirection":"Back","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.10159744408945687,"TimeScale_End":1,"TimeScale_Duration":0.06773162939297126,"EmitCount":1,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":0.229256734251976,"max":0.229256734251976},"brightness":10,"enabled":false,"flipbookMode":"Loop","rotSpeed":{"min":-472.45281982421877,"max":472.45281982421877},"rate":22.14622688293457,"velocityInheritance":0,"name":"Star2","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.2709265351295471,"max":0.2709265351295471},"children":[],"spreadAngle":[360,360],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":14.764150619506836,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.046825990080833438,"v":13.22332763671875},{"e":0,"t":0.1488259881734848,"v":14.780320167541504},{"e":0,"t":0.25082600116729739,"v":15.558819770812989},{"e":0,"t":0.3508259952068329,"v":15.836853981018067},{"e":0.7787514328956604,"t":0.47082599997520449,"v":16.29270362854004},{"e":0,"t":0.5937620401382446,"v":14.26996898651123},{"e":0,"t":0.895762026309967,"v":0},{"e":0,"t":1,"v":0}],"zOffset":0.8999999761581421,"texture":"rbxassetid://8535194548","orientation":"FacingCamera","acceleration":[0,0,0],"emissionDirection":"Back","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.216741214057508,"TimeScale_End":1,"TimeScale_Duration":0.06773162939297126,"EmitCount":15,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":45.85135269165039,"max":68.77702331542969},"brightness":10,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":73.82075500488281,"velocityInheritance":0,"name":"Stars1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.19900000095367433,"v":0},{"e":0,"t":0.19953595101833344,"v":1},{"e":0,"t":0.3549883961677551,"v":1},{"e":0,"t":0.35600000619888308,"v":0},{"e":0,"t":0.5989999771118164,"v":0},{"e":0,"t":0.6009280681610107,"v":1},{"e":0,"t":0.7969837188720703,"v":1},{"e":0,"t":0.8039442896842957,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":30,"max":30},"lightInfluence":0,"rotationRange":{"min":90,"max":90},"lifetime":{"min":0.23028753697872163,"max":0.745047926902771},"children":[],"spreadAngle":[-360,360],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":10.334905624389649,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":0},{"e":1.0869553089141846,"t":0.04859999939799309,"v":1.552793264389038},{"e":0,"t":1,"v":0}],"zOffset":2,"texture":"rbxassetid://8535194548","orientation":"FacingCamera","acceleration":[0,0,0],"emissionDirection":"Front","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.216741214057508,"TimeScale_End":1,"TimeScale_Duration":0.06773162939297126,"EmitCount":15,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":45.85135269165039,"max":68.77702331542969},"brightness":10,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":73.82075500488281,"velocityInheritance":0,"name":"Stars2","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.19900000095367433,"v":0},{"e":0,"t":0.19953595101833344,"v":1},{"e":0,"t":0.3549883961677551,"v":1},{"e":0,"t":0.35600000619888308,"v":0},{"e":0,"t":0.5989999771118164,"v":0},{"e":0,"t":0.6009280681610107,"v":1},{"e":0,"t":0.7969837188720703,"v":1},{"e":0,"t":0.8039442896842957,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":30,"max":30},"lightInfluence":0,"rotationRange":{"min":90,"max":90},"lifetime":{"min":0.23028753697872163,"max":0.745047926902771},"children":[],"spreadAngle":[-360,360],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":10.334905624389649,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":0},{"e":1.0869553089141846,"t":0.04859999939799309,"v":1.552793264389038},{"e":0,"t":1,"v":0}],"zOffset":2,"texture":"rbxassetid://8535194548","orientation":"FacingCamera","acceleration":[0,0,0],"emissionDirection":"Front","lightEmission":1}],"name":"1st"},{"rotation":[-0,0,-0],"visible":false,"attributes":[],"position":[0,-3,0],"cframe":{"rot":[1,0,0,0,1,0,0,0,1],"pos":[0,-3,0]},"class":"Attachment","children":[{"rotation":[-0,0,-0],"visible":false,"attributes":[],"position":[-0.000030517578125,-0.000030517578125,0],"cframe":{"rot":[1,0,0,0,1,0,0,0,1],"pos":[-0.000030517578125,-0.000030517578125,0]},"class":"Attachment","children":[{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0,"EmitCount":2,"EmitDuration":0,"TimeScale_Duration":0.1},"speed":{"min":0.015208750031888485,"max":0.015208750031888485},"brightness":1,"enabled":false,"flipbookMode":"Loop","rotSpeed":{"min":50,"max":110},"rate":15,"velocityInheritance":0,"name":"Shockwave1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.125,"v":0.3628652095794678},{"e":0,"t":0.25,"v":0.6019112467765808},{"e":0,"t":0.375,"v":0.7434819340705872},{"e":0,"t":0.5,"v":0.8316745758056641},{"e":0,"t":0.625,"v":0.8916570544242859},{"e":0,"t":0.75,"v":0.9358928203582764},{"e":0,"t":0.875,"v":0.9708195924758911},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-500,"max":500},"lifetime":{"min":0.30000001192092898,"max":0.30000001192092898},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"None","sizeSeq":[{"e":3.041749954223633,"t":0,"v":7.60437536239624},{"e":3.041749954223633,"t":0.0714285746216774,"v":11.376136779785157},{"e":3.041749954223633,"t":0.1428571492433548,"v":13.388395309448243},{"e":3.041749954223633,"t":0.2142857164144516,"v":14.507485389709473},{"e":3.041749954223633,"t":0.2857142984867096,"v":15.204107284545899},{"e":3.041749954223633,"t":0.3571428656578064,"v":15.67061996459961},{"e":3.041749954223633,"t":0.4285714328289032,"v":15.996816635131836},{"e":3.041749954223633,"t":0.5,"v":16.23039436340332},{"e":3.041749954223633,"t":0.5714285969734192,"v":16.399267196655275},{"e":3.041749954223633,"t":0.6428571343421936,"v":16.5209903717041},{"e":3.041749954223633,"t":0.7142857313156128,"v":16.607240676879884},{"e":3.041749954223633,"t":0.7857142686843872,"v":16.666114807128908},{"e":3.041749954223633,"t":0.8571428656578064,"v":16.703439712524415},{"e":3.041749954223633,"t":0.9285714030265808,"v":16.72352409362793},{"e":3.041749954223633,"t":1,"v":16.729623794555665},{"e":3.041749954223633,"t":1,"v":16.729623794555665}],"zOffset":0,"texture":"rbxassetid://101944037578157","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0,"EmitCount":3,"EmitDuration":0,"TimeScale_Duration":0.1},"speed":{"min":0.020113572478294374,"max":0.020113572478294374},"brightness":15,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":-15,"max":15},"rate":5,"velocityInheritance":0,"name":"CircleThing1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-500,"max":500},"lifetime":{"min":0.4000000059604645,"max":0.800000011920929},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":0.7604374885559082,"t":0,"v":12.166999816894532},{"e":0.7604374885559082,"t":0.125,"v":14.321399688720704},{"e":0.7604374885559082,"t":0.25,"v":15.819175720214844},{"e":0.7604374885559082,"t":0.375,"v":16.130428314208986},{"e":0.7604374885559082,"t":0.5,"v":16.27235984802246},{"e":0.7604374885559082,"t":0.625,"v":16.384702682495118},{"e":0.7604374885559082,"t":0.75,"v":16.494211196899415},{"e":0.7604374885559082,"t":0.875,"v":16.6084041595459},{"e":0.7604374885559082,"t":1,"v":16.729623794555665},{"e":0.7604374885559082,"t":1,"v":16.729623794555665}],"zOffset":0,"texture":"rbxassetid://132655351701548","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0,"EmitCount":1,"EmitDuration":0,"TimeScale_Duration":0.1},"speed":{"min":0.015208750031888485,"max":0.015208750031888485},"brightness":5,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":-15,"max":15},"rate":5,"velocityInheritance":0,"name":"CircleThing2","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-500,"max":500},"lifetime":{"min":0.30000001192092898,"max":0.30000001192092898},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":0,"t":0,"v":1},{"e":0,"t":1,"v":10}],"zOffset":0,"texture":"rbxassetid://98172526327042","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0,"EmitCount":2,"EmitDuration":0,"TimeScale_Duration":0.1},"speed":{"min":0.015208750031888485,"max":0.015208750031888485},"brightness":1,"enabled":false,"flipbookMode":"Loop","rotSpeed":{"min":50,"max":110},"rate":15,"velocityInheritance":0,"name":"Shockwave2","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.125,"v":0.3628652095794678},{"e":0,"t":0.25,"v":0.6019112467765808},{"e":0,"t":0.375,"v":0.7434819340705872},{"e":0,"t":0.5,"v":0.8316745758056641},{"e":0,"t":0.625,"v":0.8916570544242859},{"e":0,"t":0.75,"v":0.9358928203582764},{"e":0,"t":0.875,"v":0.9708195924758911},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-500,"max":500},"lifetime":{"min":0.30000001192092898,"max":0.30000001192092898},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"None","sizeSeq":[{"e":3.041749954223633,"t":0,"v":7.60437536239624},{"e":3.041749954223633,"t":0.0714285746216774,"v":11.376136779785157},{"e":3.041749954223633,"t":0.1428571492433548,"v":13.388395309448243},{"e":3.041749954223633,"t":0.2142857164144516,"v":14.507485389709473},{"e":3.041749954223633,"t":0.2857142984867096,"v":15.204107284545899},{"e":3.041749954223633,"t":0.3571428656578064,"v":15.67061996459961},{"e":3.041749954223633,"t":0.4285714328289032,"v":15.996816635131836},{"e":3.041749954223633,"t":0.5,"v":16.23039436340332},{"e":3.041749954223633,"t":0.5714285969734192,"v":16.399267196655275},{"e":3.041749954223633,"t":0.6428571343421936,"v":16.5209903717041},{"e":3.041749954223633,"t":0.7142857313156128,"v":16.607240676879884},{"e":3.041749954223633,"t":0.7857142686843872,"v":16.666114807128908},{"e":3.041749954223633,"t":0.8571428656578064,"v":16.703439712524415},{"e":3.041749954223633,"t":0.9285714030265808,"v":16.72352409362793},{"e":3.041749954223633,"t":1,"v":16.729623794555665},{"e":3.041749954223633,"t":1,"v":16.729623794555665}],"zOffset":0,"texture":"rbxassetid://74646536158556","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1}],"name":"Wave"},{"rotation":[-0,0,-0],"visible":false,"attributes":[],"position":[-0.000030517578125,-0.000030517578125,0],"cframe":{"rot":[1,0,0,0,1,0,0,0,1],"pos":[-0.000030517578125,-0.000030517578125,0]},"class":"Attachment","children":[{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0,"EmitCount":1,"EmitDuration":0,"TimeScale_Duration":0.1},"speed":{"min":0.015208750031888485,"max":0.015208750031888485},"brightness":1,"enabled":false,"flipbookMode":"Loop","rotSpeed":{"min":0,"max":0},"rate":1,"velocityInheritance":0,"name":"Glow1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.4518919587135315,"v":0},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":0,"max":0},"lifetime":{"min":0.25,"max":0.25},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":53.230621337890628},{"e":0,"t":1,"v":53.230621337890628}],"zOffset":0,"texture":"rbxassetid://100266169071867","orientation":"FacingCamera","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0,"EmitCount":1,"EmitDuration":0,"TimeScale_Duration":0.1},"speed":{"min":0.035178765654563907,"max":0.035178765654563907},"brightness":5,"enabled":false,"flipbookMode":"Loop","rotSpeed":{"min":0,"max":0},"rate":1,"velocityInheritance":0,"name":"Flash1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-500,"max":500},"lifetime":{"min":0.4000000059604645,"max":0.4000000059604645},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":34.055599212646487},{"e":0,"t":0.13989196717739106,"v":0},{"e":0,"t":1,"v":0}],"zOffset":0,"texture":"rbxassetid://111860403979918","orientation":"FacingCamera","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0,"EmitCount":1,"EmitDuration":0,"TimeScale_Duration":0.1},"speed":{"min":0.026600200682878495,"max":0.026600200682878495},"brightness":15,"enabled":false,"flipbookMode":"Loop","rotSpeed":{"min":0,"max":0},"rate":50,"velocityInheritance":0,"name":"ParticleEmitter2","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":-1},{"e":0,"t":1,"v":-1}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-45,"max":-45},"lifetime":{"min":0.10000000149011612,"max":0.4000000059604645},"children":[],"spreadAngle":[5,-5],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":15,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":39.900299072265628},{"e":0,"t":0.25189197063446047,"v":0},{"e":0,"t":1,"v":0}],"zOffset":0,"texture":"rbxassetid://120017021171270","orientation":"FacingCamera","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0,"TimeScale_End":1,"TimeScale_Duration":0.17136420686769864,"EmitCount":15,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":13.42989730834961,"max":31.336454391479493},"brightness":5,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":87.5328598022461,"velocityInheritance":0,"name":"Ambers1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-500,"max":500},"lifetime":{"min":1.7136420011520386,"max":1.7136420011520386},"children":[],"spreadAngle":[100,-100],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":5.8355255126953129,"flipbookLayout":"Grid8x8","sizeSeq":[{"e":0,"t":0,"v":1.7744297981262208},{"e":0,"t":1,"v":0}],"zOffset":1.0099999904632569,"texture":"rbxassetid://17226939594","orientation":"FacingCamera","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0,"TimeScale_End":1,"TimeScale_Duration":0.17136420686769864,"EmitCount":1,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":0.0022383180912584068,"max":0.0022383180912584068},"brightness":5,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":0.583552360534668,"velocityInheritance":0,"name":"Crack1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":0,"max":0},"lifetime":{"min":1.7136420011520386,"max":1.7136420011520386},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":0,"t":0,"v":9.58918285369873},{"e":0,"t":1,"v":9.58918285369873}],"zOffset":0,"texture":"rbxassetid://133348460606413","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0,"TimeScale_End":1,"TimeScale_Duration":0.17136420686769864,"EmitCount":5,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":1.0212599039077759,"max":5.106301784515381},"brightness":5,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":-145.88812255859376,"max":145.88812255859376},"rate":8.753288269042969,"velocityInheritance":0,"name":"Crescent2","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-500,"max":500},"lifetime":{"min":1.1995495557785035,"max":1.7136420011520386},"children":[],"spreadAngle":[10,-10],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":2.9177627563476564,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":2.333432912826538,"t":0,"v":2.91679048538208},{"e":2.333432912826538,"t":0.10000000149011612,"v":4.989376544952393},{"e":2.333432912826538,"t":0.20000000298023225,"v":5.664859294891357},{"e":2.333432912826538,"t":0.30000001192092898,"v":5.982486248016357},{"e":2.333432912826538,"t":0.4000000059604645,"v":6.151825428009033},{"e":2.333432912826538,"t":0.5,"v":6.248246669769287},{"e":2.333432912826538,"t":0.6000000238418579,"v":6.3061842918396},{"e":2.333432912826538,"t":0.699999988079071,"v":6.343632698059082},{"e":2.333432912826538,"t":0.800000011920929,"v":6.370830059051514},{"e":2.333432912826538,"t":0.8999999761581421,"v":6.393966197967529},{"e":2.333432912826538,"t":1,"v":6.416937828063965},{"e":2.333432912826538,"t":1,"v":6.416937828063965}],"zOffset":2,"texture":"rbxassetid://17069553420","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":0.550000011920929,"attributes":{"EmitDelay":0,"TimeScale_End":0.550000011920929,"TimeScale_Duration":0.08260572162585828,"EmitCount":2,"EmitDuration":0,"TimeScale_Start":0.550000011920929},"speed":{"min":0.0022825768683105709,"max":0.0022825768683105709},"brightness":5,"enabled":false,"flipbookMode":"Loop","rotSpeed":{"min":0,"max":0},"rate":2.4211394786834719,"velocityInheritance":0,"name":"Flare1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0.6000001430511475},{"e":0,"t":0.45348837971687319,"v":-1.8375002145767213},{"e":0,"t":1,"v":3}],"transparencySeq":[{"e":0,"t":0,"v":1},{"e":0,"t":0.5,"v":0},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":0,"max":0},"lifetime":{"min":0.12390857934951782,"max":0.12390857934951782},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.4767441749572754,"v":8.60276985168457},{"e":0,"t":1,"v":0}],"zOffset":-1,"texture":"rbxassetid://122881636456623","orientation":"FacingCameraWorldUp","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0,"TimeScale_End":1,"TimeScale_Duration":0.17136420686769864,"EmitCount":1,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":0.22383181750774384,"max":0.22383181750774384},"brightness":5,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":2.9177627563476564,"velocityInheritance":0,"name":"Impact5","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0.5},{"e":0,"t":1,"v":0.5}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":90,"max":90},"lifetime":{"min":0.7711387872695923,"max":0.7711387872695923},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":0,"t":0,"v":7.671352386474609},{"e":0,"t":1,"v":7.671352386474609}],"zOffset":2,"texture":"rbxassetid://16879949189","orientation":"VelocityParallel","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0,"TimeScale_End":1,"TimeScale_Duration":0.07121039587586753,"EmitCount":8,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":0.0037302705459296705,"max":0.0037302705459296705},"brightness":1,"enabled":false,"flipbookMode":"Loop","rotSpeed":{"min":70.21446228027344,"max":168.5147705078125},"rate":0,"velocityInheritance":0,"name":"ParticleEmitter3","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0.12568306922912599,"t":0,"v":0.23750001192092896},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.4272622764110565,"max":0.854524552822113},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"None","sizeSeq":[{"e":3.568216562271118,"t":0,"v":3.56821870803833},{"e":3.171750068664551,"t":1,"v":23.391645431518556}],"zOffset":0.009999999776482582,"texture":"rbxassetid://18324838775","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":0.5},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0,"TimeScale_End":1,"TimeScale_Duration":0.07121039587586753,"EmitCount":3,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":0.0037302705459296705,"max":0.0037302705459296705},"brightness":3,"enabled":false,"flipbookMode":"Loop","rotSpeed":{"min":0,"max":0},"rate":0,"velocityInheritance":0,"name":"ParticleEmitter4","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.03560519590973854,"max":0.10681556910276413},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"None","sizeSeq":[{"e":3.3039042949676515,"t":0,"v":12.026217460632325},{"e":0,"t":1,"v":0}],"zOffset":5,"texture":"rbxassetid://16892346551","orientation":"FacingCamera","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":0.5},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0,"TimeScale_End":1,"TimeScale_Duration":0.07121039587586753,"EmitCount":3,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":0.0037302705459296705,"max":0.0037302705459296705},"brightness":5,"enabled":false,"flipbookMode":"Loop","rotSpeed":{"min":0,"max":0},"rate":0,"velocityInheritance":0,"name":"ParticleEmitter5","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.03560519590973854,"max":0.07121039181947708},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"None","sizeSeq":[{"e":5.8148722648620609,"t":0,"v":14.669342041015625},{"e":0,"t":1,"v":0}],"zOffset":0.20000000298023225,"texture":"rbxassetid://16892346551","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":0.5},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0,"TimeScale_End":1,"TimeScale_Duration":0.07121039587586753,"EmitCount":15,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":14.974878311157227,"max":29.949756622314454},"brightness":5,"enabled":false,"flipbookMode":"Loop","rotSpeed":{"min":0,"max":0},"rate":0,"velocityInheritance":0,"name":"ParticleEmitter6","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.16521145403385163,"max":0.9912686347961426},"children":[],"spreadAngle":[-360,360],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":5.617157936096191,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":0},{"e":0.9549562335014343,"t":0.20049811899662019,"v":3.5015056133270265},{"e":0,"t":1,"v":0}],"zOffset":5,"texture":"rbxassetid://17062454564","orientation":"FacingCamera","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1}],"name":"ImpactStuff"},{"rotation":[-0,0,-0],"visible":false,"attributes":[],"position":[0,0,0],"cframe":{"rot":[1,0,0,0,1,0,0,0,1],"pos":[0,0,0]},"class":"Attachment","children":[{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":0.949999988079071,"attributes":{"EmitDelay":0,"EmitType":"attribute","TimeScale_End":0.949999988079071,"TimeScale_Duration":0.1,"EmitCount":2,"EmitDuration":0,"TimeScale_Start":0.949999988079071},"speed":{"min":3.0674402713775636,"max":30.674407958984376},"brightness":20,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":25,"velocityInheritance":0,"name":"Circle1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.125,"max":0.36500000953674319},"children":[],"spreadAngle":[2,2],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":7,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":5.836320877075195,"t":0,"v":0},{"e":5.836320877075195,"t":0.10000000149011612,"v":11.648207664489746},{"e":5.836320877075195,"t":0.20000000298023225,"v":16.199920654296876},{"e":5.836320877075195,"t":0.30000001192092898,"v":19.54793930053711},{"e":5.836320877075195,"t":0.4000000059604645,"v":22.24962615966797},{"e":5.836320877075195,"t":0.5,"v":24.516244888305665},{"e":5.836320877075195,"t":0.6000000238418579,"v":26.449522018432618},{"e":5.836320877075195,"t":0.699999988079071,"v":28.099821090698243},{"e":5.836320877075195,"t":0.800000011920929,"v":29.481557846069337},{"e":5.836320877075195,"t":0.8999999761581421,"v":30.56156349182129},{"e":5.836320877075195,"t":1,"v":31.127050399780275}],"zOffset":2,"texture":"rbxassetid://14687560696","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":0.25},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":0.6499999761581421,"attributes":{"EmitDelay":0,"TimeScale_End":0.6499999761581421,"TimeScale_Duration":0.1,"EmitCount":2,"EmitDuration":0,"TimeScale_Start":0.6499999761581421},"speed":{"min":8.152819633483887,"max":16.305639266967775},"brightness":1,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":8,"velocityInheritance":0,"name":"Circle2","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.10419681668281555,"v":0.5772358179092407},{"e":0,"t":0.20115773379802705,"v":0.7886179089546204},{"e":0,"t":0.3023872673511505,"v":0.863070547580719},{"e":0,"t":0.41379308700561526,"v":0.9004149436950684},{"e":0,"t":0.5132625699043274,"v":0.9294605851173401},{"e":0,"t":0.6087533235549927,"v":0.954356849193573},{"e":0,"t":0.7161803841590881,"v":0.9751037359237671},{"e":0,"t":0.7984084486961365,"v":0.9875518679618836},{"e":0,"t":0.8999999761581421,"v":0.9924934506416321},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.17499999701976777,"max":0.35499998927116396},"children":[],"spreadAngle":[25,25],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.10000000149011612,"v":11.735774040222168},{"e":0,"t":0.20000000298023225,"v":19.054241180419923},{"e":0,"t":0.30000001192092898,"v":24.697702407836915},{"e":0,"t":0.4000000059604645,"v":29.36923599243164},{"e":0,"t":0.5,"v":33.37641143798828},{"e":0,"t":0.6000000238418579,"v":36.884429931640628},{"e":0,"t":0.699999988079071,"v":39.99125289916992},{"e":0,"t":0.800000011920929,"v":42.75613021850586},{"e":0,"t":0.8999999761581421,"v":45.20852279663086},{"e":0,"t":1,"v":47.323055267333987}],"zOffset":0,"texture":"rbxassetid://17006200673","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":0.699999988079071,"attributes":{"EmitDelay":0,"TimeScale_End":0.699999988079071,"TimeScale_Duration":0.1,"EmitCount":2,"EmitDuration":0,"TimeScale_Start":0.699999988079071},"speed":{"min":13.75,"max":125.00000762939453},"brightness":2,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":8,"velocityInheritance":0,"name":"Crescent1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.09985528141260147,"v":0.47560977935791018},{"e":0,"t":0.19826337695121766,"v":0.6910569071769714},{"e":0,"t":0.3010130226612091,"v":0.8292683362960815},{"e":0,"t":0.41379308700561526,"v":0.9004149436950684},{"e":0,"t":0.5132625699043274,"v":0.9294605851173401},{"e":0,"t":0.6087533235549927,"v":0.954356849193573},{"e":0,"t":0.7161803841590881,"v":0.9751037359237671},{"e":0,"t":0.7984084486961365,"v":0.9875518679618836},{"e":0,"t":0.8999999761581421,"v":0.9924934506416321},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.30000001192092898,"max":0.550000011920929},"children":[],"spreadAngle":[5,5],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":13,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.10000000149011612,"v":7.647690773010254},{"e":0,"t":0.20000000298023225,"v":12.41681957244873},{"e":0,"t":0.30000001192092898,"v":16.09441566467285},{"e":0,"t":0.4000000059604645,"v":19.13864517211914},{"e":0,"t":0.5,"v":21.749948501586915},{"e":0,"t":0.6000000238418579,"v":24.035968780517579},{"e":0,"t":0.699999988079071,"v":26.060548782348634},{"e":0,"t":0.800000011920929,"v":27.862306594848634},{"e":0,"t":0.8999999761581421,"v":29.460424423217775},{"e":0,"t":1,"v":30.8383731842041}],"zOffset":0,"texture":"rbxassetid://17388445951","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":0.44999998807907107,"attributes":{"EmitDelay":0,"TimeScale_End":0.44999998807907107,"TimeScale_Duration":0.1,"EmitCount":2,"EmitDuration":0,"TimeScale_Start":0.44999998807907107},"speed":{"min":3.749999523162842,"max":7.499999046325684},"brightness":1,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":-215,"max":155},"rate":10,"velocityInheritance":0,"name":"ExpandingCircleNyght1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0.0325203537940979,"t":0,"v":0.6463414430618286},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.15000000596046449,"max":0.15000000596046449},"children":[],"spreadAngle":[5,5],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.3333333432674408,"v":16.432287216186525},{"e":0,"t":0.6666666865348816,"v":23.863136291503908},{"e":0,"t":1,"v":28.032812118530275},{"e":0,"t":1,"v":28.032812118530275}],"zOffset":0.75,"texture":"rbxassetid://108828046934039","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":0},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":0.6700000166893005,"attributes":{"EmitDelay":0,"TimeScale_End":0.6700000166893005,"TimeScale_Duration":0.1,"EmitCount":1,"EmitDuration":0,"TimeScale_Start":0.6700000166893005},"speed":{"min":0.002749355509877205,"max":0.002749355509877205},"brightness":10,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":8,"velocityInheritance":0,"name":"FlipbookEnergyShockwave1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.19826337695121766,"v":0.04065042734146118},{"e":0,"t":0.40086829662323,"v":0.09756100177764893},{"e":0,"t":0.59913170337677,"v":0.26829272508621218},{"e":0,"t":0.7988422513008118,"v":0.7195122241973877},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.5,"max":0.5},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":36.36500930786133}],"zOffset":1,"texture":"rbxassetid://12844593455","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":0},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":0.8999999761581421,"attributes":{"EmitDelay":0,"TimeScale_End":0.8999999761581421,"TimeScale_Duration":0.1,"EmitCount":6,"EmitDuration":0,"TimeScale_Start":0.8999999761581421},"speed":{"min":2.731968879699707,"max":13.659847259521485},"brightness":6,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":500,"max":500},"rate":25,"velocityInheritance":0,"name":"Gradient1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0.772357702255249},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.25,"max":0.44999998807907107},"children":[],"spreadAngle":[7,-7],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":3,"flipbookLayout":"None","sizeSeq":[{"e":5.778355598449707,"t":0,"v":0},{"e":5.778355598449707,"t":0.10000000149011612,"v":11.648077011108399},{"e":5.778355598449707,"t":0.20000000298023225,"v":16.09934425354004},{"e":5.778355598449707,"t":0.30000001192092898,"v":18.736541748046876},{"e":5.778355598449707,"t":0.4000000059604645,"v":20.43320083618164},{"e":5.778355598449707,"t":0.5,"v":21.5429630279541},{"e":5.778355598449707,"t":0.6000000238418579,"v":22.254798889160158},{"e":5.778355598449707,"t":0.699999988079071,"v":22.687931060791017},{"e":5.778355598449707,"t":0.800000011920929,"v":22.92839241027832},{"e":5.778355598449707,"t":0.8999999761581421,"v":23.04724884033203},{"e":5.778355598449707,"t":1,"v":23.113422393798829}],"zOffset":0,"texture":"rbxassetid://12930502465","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":0.25},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":0.6000000238418579,"attributes":{"EmitDelay":0,"TimeScale_End":0.6000000238418579,"TimeScale_Duration":0.1,"EmitCount":9,"EmitDuration":0,"TimeScale_Start":0.6000000238418579},"speed":{"min":33.75,"max":63.75},"brightness":0.6000000238418579,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":15,"velocityInheritance":0,"name":"GreyishSmoke1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0.4390243887901306},{"e":0,"t":0.092619389295578,"v":0.5406504273414612},{"e":0,"t":0.20000000298023225,"v":0.6377474665641785},{"e":0,"t":0.30000001192092898,"v":0.7418384552001953},{"e":0,"t":0.4000000059604645,"v":0.817649245262146},{"e":0,"t":0.5,"v":0.875},{"e":0,"t":0.6000000238418579,"v":0.9188560247421265},{"e":0,"t":0.699999988079071,"v":0.9520660042762756},{"e":0,"t":0.800000011920929,"v":0.9763253331184387},{"e":0,"t":0.8999999761581421,"v":0.9924934506416321},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.5249999761581421,"max":1.899999976158142},"children":[],"spreadAngle":[4,360],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":4.5,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.10000000149011612,"v":2.3171699047088625},{"e":0,"t":0.20000000298023225,"v":4.060840129852295},{"e":0,"t":0.30000001192092898,"v":5.352718353271484},{"e":0,"t":0.4000000059604645,"v":6.309473514556885},{"e":0,"t":0.5,"v":7.024314880371094},{"e":0,"t":0.6000000238418579,"v":7.56595516204834},{"e":0,"t":0.699999988079071,"v":7.9834980964660648},{"e":0,"t":0.800000011920929,"v":8.311766624450684},{"e":0,"t":0.8999999761581421,"v":8.575586318969727},{"e":0,"t":1,"v":8.792824745178223}],"zOffset":0,"texture":"rbxassetid://16172858603","orientation":"FacingCamera","acceleration":[0,0,0],"emissionDirection":"Front","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":0.6499999761581421,"attributes":{"EmitDelay":0,"TimeScale_End":0.6499999761581421,"TimeScale_Duration":0.1,"EmitCount":1,"EmitDuration":0,"TimeScale_Start":0.6499999761581421},"speed":{"min":0.534671425819397,"max":0.534671425819397},"brightness":1,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":4,"velocityInheritance":0,"name":"Impact1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0.7427386045455933},{"e":0,"t":0.057029176503419879,"v":0.7925311326980591},{"e":0,"t":0.12334217131137848,"v":0.8257261514663696},{"e":0,"t":0.20291776955127717,"v":0.8547717928886414},{"e":0,"t":0.2851458787918091,"v":0.8838174343109131},{"e":0,"t":0.3872678875923157,"v":0.908713698387146},{"e":0,"t":0.49602121114730837,"v":0.9336099624633789},{"e":0,"t":0.5928381681442261,"v":0.9502074718475342},{"e":0,"t":0.7824933528900147,"v":0.9917012453079224},{"e":0,"t":0.9018567204475403,"v":1},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.5,"max":0.5},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.30191081762313845,"v":12.829468727111817},{"e":0,"t":0.6025477647781372,"v":20.611278533935548},{"e":0,"t":1,"v":26.079570770263673}],"zOffset":0,"texture":"rbxassetid://10358044068","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":0.949999988079071,"attributes":{"BaseEmitCount":9.450000000000001,"BaseRate":4.050000190734863,"TimeScale_End":0.949999988079071,"EmitDelay":0,"TimeScale_Duration":0.1,"EmitCount":3,"TimeScale_Start":0.949999988079071,"EmitDuration":0},"speed":{"min":0.025853633880615236,"max":0.025853633880615236},"brightness":5,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":5,"velocityInheritance":1,"name":"Impact2","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":11.679803848266602,"max":11.679803848266602},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.09000000357627869,"max":0.09000000357627869},"children":[],"spreadAngle":[6,6],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":7.636689186096191},{"e":0,"t":0.10000000149011612,"v":15.89338207244873},{"e":0,"t":0.20000000298023225,"v":21.65587043762207},{"e":0,"t":0.30000001192092898,"v":26.000320434570314},{"e":0,"t":0.4000000059604645,"v":29.3869686126709},{"e":0,"t":0.5,"v":32.061031341552737},{"e":0,"t":0.6000000238418579,"v":34.16875457763672},{"e":0,"t":0.699999988079071,"v":35.801700592041019},{"e":0,"t":0.800000011920929,"v":37.01490783691406},{"e":0,"t":0.8999999761581421,"v":37.82917785644531},{"e":0,"t":1,"v":38.18345260620117}],"zOffset":0.75,"texture":"rbxassetid://16892282672","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0,"TimeScale_End":1,"TimeScale_Duration":0.1,"EmitCount":8,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":0.0002969293564092368,"max":0.0002969293564092368},"brightness":55,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":55,"velocityInheritance":0,"name":"Impact3","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":1},{"e":0,"t":1,"v":1}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.05400000140070915,"max":0.08399999886751175},"children":[],"spreadAngle":[200,200],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":24.112075805664064},{"e":0,"t":0.09640523046255112,"v":24.112075805664064},{"e":0,"t":0.1944444477558136,"v":23.936073303222658},{"e":0,"t":0.2598039209842682,"v":21.648061752319337},{"e":0,"t":0.3153594732284546,"v":18.128049850463868},{"e":0,"t":0.4019607901573181,"v":13.728046417236329},{"e":0,"t":0.5016340017318726,"v":7.920024871826172},{"e":0,"t":0.5980392098426819,"v":3.3440122604370119},{"e":0,"t":0.7009804248809815,"v":1.5840048789978028},{"e":0,"t":0.8006535768508911,"v":0.7040040493011475},{"e":0,"t":0.8970588445663452,"v":0.35200202465057375},{"e":0,"t":1,"v":0}],"zOffset":0.699999988079071,"texture":"rbxassetid://16892332741","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Back","lightEmission":0},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0,"TimeScale_End":1,"TimeScale_Duration":0.1,"EmitCount":8,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":0.0006756914081051946,"max":0.0006756914081051946},"brightness":55,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":55,"velocityInheritance":0,"name":"Impact4","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":1},{"e":0,"t":1,"v":1}],"transparencySeq":[{"e":0,"t":0,"v":1},{"e":0,"t":0.49927639961242678,"v":0.642276406288147},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.05400000140070915,"max":0.06400000303983689},"children":[],"spreadAngle":[200,200],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":54.86934280395508},{"e":0,"t":0.09640523046255112,"v":54.86934280395508},{"e":0,"t":0.1944444477558136,"v":54.46883773803711},{"e":0,"t":0.2598039209842682,"v":49.26225280761719},{"e":0,"t":0.3153594732284546,"v":41.25212860107422},{"e":0,"t":0.4019607901573181,"v":31.239486694335939},{"e":0,"t":0.5016340017318726,"v":18.022777557373048},{"e":0,"t":0.5980392098426819,"v":7.609621047973633},{"e":0,"t":0.7009804248809815,"v":3.60455584526062},{"e":0,"t":0.8006535768508911,"v":1.6020288467407227},{"e":0,"t":0.8970588445663452,"v":0.8010144233703613},{"e":0,"t":1,"v":0}],"zOffset":0.5,"texture":"rbxassetid://16892332741","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Back","lightEmission":0},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":0.800000011920929,"attributes":{"EmitDelay":0,"TimeScale_End":0.800000011920929,"TimeScale_Duration":0.1,"EmitCount":2,"EmitDuration":0,"TimeScale_Start":0.800000011920929},"speed":{"min":13.75,"max":125.00000762939453},"brightness":1,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":8,"velocityInheritance":0,"name":"New1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.09985528141260147,"v":0.47560977935791018},{"e":0,"t":0.19826337695121766,"v":0.6910569071769714},{"e":0,"t":0.3010130226612091,"v":0.8292683362960815},{"e":0,"t":0.41379308700561526,"v":0.9004149436950684},{"e":0,"t":0.5132625699043274,"v":0.9294605851173401},{"e":0,"t":0.6087533235549927,"v":0.954356849193573},{"e":0,"t":0.7161803841590881,"v":0.9751037359237671},{"e":0,"t":0.7984084486961365,"v":0.9875518679618836},{"e":0,"t":0.8999999761581421,"v":0.9924934506416321},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.30000001192092898,"max":0.6000000238418579},"children":[],"spreadAngle":[5,5],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":10,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.10000000149011612,"v":7.647690773010254},{"e":0,"t":0.20000000298023225,"v":12.41681957244873},{"e":0,"t":0.30000001192092898,"v":16.09441566467285},{"e":0,"t":0.4000000059604645,"v":19.13864517211914},{"e":0,"t":0.5,"v":21.749948501586915},{"e":0,"t":0.6000000238418579,"v":24.035968780517579},{"e":0,"t":0.699999988079071,"v":26.060548782348634},{"e":0,"t":0.800000011920929,"v":27.862306594848634},{"e":0,"t":0.8999999761581421,"v":29.460424423217775},{"e":0,"t":1,"v":30.8383731842041}],"zOffset":0,"texture":"rbxassetid://12922845759","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":0.699999988079071,"attributes":{"EmitDelay":0,"TimeScale_End":0.699999988079071,"TimeScale_Duration":0.1,"EmitCount":2,"EmitDuration":0,"TimeScale_Start":0.699999988079071},"speed":{"min":13.75,"max":125.00000762939453},"brightness":2,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":-350,"max":300},"rate":8,"velocityInheritance":0,"name":"New2","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.09985528141260147,"v":0.47560977935791018},{"e":0,"t":0.19826337695121766,"v":0.6910569071769714},{"e":0,"t":0.3010130226612091,"v":0.8292683362960815},{"e":0,"t":0.41379308700561526,"v":0.9004149436950684},{"e":0,"t":0.5132625699043274,"v":0.9294605851173401},{"e":0,"t":0.6087533235549927,"v":0.954356849193573},{"e":0,"t":0.7161803841590881,"v":0.9751037359237671},{"e":0,"t":0.7984084486961365,"v":0.9875518679618836},{"e":0,"t":0.8999999761581421,"v":0.9924934506416321},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.30000001192092898,"max":0.550000011920929},"children":[],"spreadAngle":[5,5],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":10,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.10000000149011612,"v":7.647690773010254},{"e":0,"t":0.20000000298023225,"v":12.41681957244873},{"e":0,"t":0.30000001192092898,"v":16.09441566467285},{"e":0,"t":0.4000000059604645,"v":19.13864517211914},{"e":0,"t":0.5,"v":21.749948501586915},{"e":0,"t":0.6000000238418579,"v":24.035968780517579},{"e":0,"t":0.699999988079071,"v":26.060548782348634},{"e":0,"t":0.800000011920929,"v":27.862306594848634},{"e":0,"t":0.8999999761581421,"v":29.460424423217775},{"e":0,"t":1,"v":30.8383731842041}],"zOffset":0,"texture":"rbxassetid://7265755321","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":0.8999999761581421,"attributes":{"EmitDelay":0,"TimeScale_End":0.8999999761581421,"TimeScale_Duration":0.1,"EmitCount":3,"EmitDuration":0,"TimeScale_Start":0.8999999761581421},"speed":{"min":7.927180767059326,"max":15.854361534118653},"brightness":5,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":8,"velocityInheritance":0,"name":"New3","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.09985528141260147,"v":0.47560977935791018},{"e":0,"t":0.19826337695121766,"v":0.6910569071769714},{"e":0,"t":0.3010130226612091,"v":0.8292683362960815},{"e":0,"t":0.41379308700561526,"v":0.9004149436950684},{"e":0,"t":0.5132625699043274,"v":0.9294605851173401},{"e":0,"t":0.6087533235549927,"v":0.954356849193573},{"e":0,"t":0.7161803841590881,"v":0.9751037359237671},{"e":0,"t":0.7984084486961365,"v":0.9875518679618836},{"e":0,"t":0.8999999761581421,"v":0.9924934506416321},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.4000000059604645,"max":0.800000011920929},"children":[],"spreadAngle":[5,5],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.10000000149011612,"v":5.477975368499756},{"e":0,"t":0.20000000298023225,"v":8.894064903259278},{"e":0,"t":0.30000001192092898,"v":11.52829360961914},{"e":0,"t":0.4000000059604645,"v":13.708852767944336},{"e":0,"t":0.5,"v":15.579306602478028},{"e":0,"t":0.6000000238418579,"v":17.216764450073243},{"e":0,"t":0.699999988079071,"v":18.666955947875978},{"e":0,"t":0.800000011920929,"v":19.957534790039064},{"e":0,"t":0.8999999761581421,"v":21.102256774902345},{"e":0,"t":1,"v":22.08926773071289}],"zOffset":0,"texture":"rbxassetid://13580336752","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":0.8999999761581421,"attributes":{"EmitDelay":0,"TimeScale_End":0.8999999761581421,"TimeScale_Duration":0.1,"EmitCount":3,"EmitDuration":0,"TimeScale_Start":0.8999999761581421},"speed":{"min":4.349884510040283,"max":8.699769020080567},"brightness":2,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":8,"velocityInheritance":0,"name":"New4","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.09696092456579209,"v":0.5691057443618774},{"e":0,"t":0.19971056282520295,"v":0.7560975551605225},{"e":0,"t":0.3010130226612091,"v":0.8495935201644898},{"e":0,"t":0.41379308700561526,"v":0.9004149436950684},{"e":0,"t":0.5132625699043274,"v":0.9294605851173401},{"e":0,"t":0.6087533235549927,"v":0.954356849193573},{"e":0,"t":0.7161803841590881,"v":0.9751037359237671},{"e":0,"t":0.7984084486961365,"v":0.9875518679618836},{"e":0,"t":0.8999999761581421,"v":0.9924934506416321},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.14499999582767487,"max":0.23499999940395356},"children":[],"spreadAngle":[20,20],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.10000000149011612,"v":6.261547088623047},{"e":0,"t":0.20000000298023225,"v":10.166272163391114},{"e":0,"t":0.30000001192092898,"v":13.177305221557618},{"e":0,"t":0.4000000059604645,"v":15.669767379760743},{"e":0,"t":0.5,"v":17.807771682739259},{"e":0,"t":0.6000000238418579,"v":19.67945098876953},{"e":0,"t":0.699999988079071,"v":21.33707618713379},{"e":0,"t":0.800000011920929,"v":22.812259674072267},{"e":0,"t":0.8999999761581421,"v":24.120723724365236},{"e":0,"t":1,"v":25.248918533325197}],"zOffset":0,"texture":"rbxassetid://6569118042","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0,"TimeScale_End":1,"TimeScale_Duration":0.1,"EmitCount":3,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":31.768360137939454,"max":31.768360137939454},"brightness":25,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":-215,"max":155},"rate":8,"velocityInheritance":0,"name":"OutwardNoiseShockwave1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.502170741558075,"v":0},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.07999999821186066,"max":0.07999999821186066},"children":[],"spreadAngle":[-360,360],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":29.670318603515626}],"zOffset":0.75,"texture":"rbxassetid://92991665171281","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":0},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":0.699999988079071,"attributes":{"EmitDelay":0,"TimeScale_End":0.699999988079071,"TimeScale_Duration":0.1,"EmitCount":1,"EmitDuration":0,"TimeScale_Start":0.699999988079071},"speed":{"min":0.002180136274546385,"max":0.002180136274546385},"brightness":20,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":8,"velocityInheritance":0,"name":"OutwardNoiseShockwave2","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.697539746761322,"v":0},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.4000000059604645,"max":0.4000000059604645},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":28.83609962463379}],"zOffset":1,"texture":"rbxassetid://92991665171281","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":0},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0,"TimeScale_End":1,"TimeScale_Duration":0.1,"EmitCount":10,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":0.00020319069153629243,"max":0.00020319069153629243},"brightness":555,"enabled":false,"flipbookMode":"Loop","rotSpeed":{"min":0,"max":0},"rate":20,"velocityInheritance":0,"name":"ParticleEmitter1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":1},{"e":0,"t":1,"v":1}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.03999999910593033,"max":0.03999999910593033},"children":[],"spreadAngle":[25,25],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":16.50004768371582},{"e":0,"t":0.09640523046255112,"v":16.50004768371582},{"e":0,"t":0.1944444477558136,"v":16.37961196899414},{"e":0,"t":0.2598039209842682,"v":14.813911437988282},{"e":0,"t":0.3153594732284546,"v":12.405147552490235},{"e":0,"t":0.4019607901573181,"v":9.394190788269043},{"e":0,"t":0.5016340017318726,"v":5.419724464416504},{"e":0,"t":0.5980392098426819,"v":2.2883288860321047},{"e":0,"t":0.7009804248809815,"v":1.0839447975158692},{"e":0,"t":0.8006535768508911,"v":0.4817545413970947},{"e":0,"t":0.8970588445663452,"v":0.24087727069854737},{"e":0,"t":1,"v":0}],"zOffset":1.100000023841858,"texture":"rbxassetid://15153511168","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":0},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":0.6000000238418579,"attributes":{"EmitDelay":0,"TimeScale_End":0.6000000238418579,"TimeScale_Duration":0.1,"EmitCount":1,"EmitDuration":0,"TimeScale_Start":0.6000000238418579},"speed":{"min":0.027504470199346544,"max":0.027504470199346544},"brightness":10,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":4,"velocityInheritance":0,"name":"ShiningGreyscaledRipple1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":1},{"e":0,"t":0.19681620597839356,"v":0},{"e":0,"t":0.5007236003875732,"v":0},{"e":0,"t":0.6989869475364685,"v":0.5},{"e":0,"t":0.842257559299469,"v":0.8292683362960815},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.32499998807907107,"max":0.32499998807907107},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.30191081762313845,"v":18.48098373413086},{"e":0,"t":0.6025477647781372,"v":29.690773010253908},{"e":0,"t":1,"v":37.567909240722659}],"zOffset":0,"texture":"rbxassetid://106176780591471","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":0.9300000071525574,"attributes":{"EmitDelay":0,"TimeScale_End":0.9300000071525574,"TimeScale_Duration":0.1,"EmitCount":12,"EmitDuration":0,"TimeScale_Start":0.9300000071525574},"speed":{"min":175.9229736328125,"max":293.2049865722656},"brightness":20,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":250,"velocityInheritance":-0.04500000178813934,"name":"SidewaysSpec1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":1},{"e":0,"t":1,"v":1}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":90,"max":90},"lifetime":{"min":0.17499999701976777,"max":0.42500001192092898},"children":[],"spreadAngle":[130,130],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":15,"flipbookLayout":"None","sizeSeq":[{"e":5.110525608062744,"t":0,"v":6.914239883422852},{"e":1.3527861833572388,"t":0.19475899636745454,"v":2.4049532413482668},{"e":0,"t":0.5092319846153259,"v":0.7515478134155273},{"e":0,"t":1,"v":0}],"zOffset":1,"texture":"rbxassetid://101253048007742","orientation":"VelocityParallel","acceleration":[0,-60,0],"emissionDirection":"Top","lightEmission":-1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":0.6000000238418579,"attributes":{"EmitDelay":0,"TimeScale_End":0.6000000238418579,"TimeScale_Duration":0.1,"EmitCount":1,"EmitDuration":0,"TimeScale_Start":0.6000000238418579},"speed":{"min":0.025480886921286584,"max":0.025480886921286584},"brightness":10,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":4,"velocityInheritance":0,"name":"Smallrealisticenergyburst1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.299565851688385,"v":0},{"e":0,"t":0.4963820278644562,"v":0},{"e":0,"t":0.7047756910324097,"v":0.4186992049217224},{"e":0,"t":0.8986974954605103,"v":0.7560975551605225},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.30000001192092898,"max":0.30000001192092898},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.30191081762313845,"v":17.121292114257814},{"e":0,"t":0.6025477647781372,"v":27.506332397460939},{"e":0,"t":1,"v":34.80393600463867}],"zOffset":0,"texture":"rbxassetid://16509892607","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0,"TimeScale_End":1,"TimeScale_Duration":0.1,"EmitCount":12,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":111.24359893798828,"max":287.08026123046877},"brightness":9,"enabled":false,"flipbookMode":"Loop","rotSpeed":{"min":0,"max":0},"rate":250,"velocityInheritance":-0.04500000178813934,"name":"Sparks1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":1},{"e":0,"t":1,"v":1}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0.25,"rotationRange":{"min":90,"max":90},"lifetime":{"min":0.125,"max":0.30000001192092898},"children":[],"spreadAngle":[130,130],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":19,"flipbookLayout":"None","sizeSeq":[{"e":6.1004557609558109,"t":0,"v":8.253556251525879},{"e":1.6148265600204468,"t":0.19475899636745454,"v":2.870802879333496},{"e":0,"t":0.5092319846153259,"v":0.8971257209777832},{"e":0,"t":1,"v":0}],"zOffset":1,"texture":"rbxassetid://6967099425","orientation":"VelocityParallel","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":-1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":0.949999988079071,"attributes":{"BaseEmitCount":9.450000000000001,"BaseRate":4.050000190734863,"TimeScale_End":0.949999988079071,"EmitDelay":0,"TimeScale_Duration":0.1,"EmitCount":5,"TimeScale_Start":0.949999988079071,"EmitDuration":0},"speed":{"min":0.030386971309781076,"max":0.030386971309781076},"brightness":55,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":5,"velocityInheritance":1,"name":"SparksFast1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0.5,"t":0,"v":0},{"e":0.5,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":1},{"e":0,"t":0.15000000596046449,"v":0},{"e":0,"t":0.75,"v":0},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":11.679803848266602,"max":11.679803848266602},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.13500000536441804,"max":0.2150000035762787},"children":[],"spreadAngle":[10,10],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":0,"t":0,"v":8.975752830505371},{"e":0,"t":0.10000000149011612,"v":18.68022346496582},{"e":0,"t":0.20000000298023225,"v":25.45315170288086},{"e":0,"t":0.30000001192092898,"v":30.55937957763672},{"e":0,"t":0.4000000059604645,"v":34.539859771728519},{"e":0,"t":0.5,"v":37.68281173706055},{"e":0,"t":0.6000000238418579,"v":40.160118103027347},{"e":0,"t":0.699999988079071,"v":42.07938766479492},{"e":0,"t":0.800000011920929,"v":43.50533676147461},{"e":0,"t":0.8999999761581421,"v":44.46238327026367},{"e":0,"t":1,"v":44.87877655029297}],"zOffset":0.75,"texture":"rbxassetid://13778611432","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":-5},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":0.75,"attributes":{"EmitDelay":0,"TimeScale_End":0.75,"TimeScale_Duration":0.1,"EmitCount":9,"EmitDuration":0,"TimeScale_Start":0.75},"speed":{"min":55.02988815307617,"max":97.48151397705078},"brightness":1,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":15,"velocityInheritance":0,"name":"StylizedSmoke1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0.7398374080657959},{"e":0,"t":0.0965147465467453,"v":0.7850877046585083},{"e":0,"t":0.2989276349544525,"v":0.8245614171028137},{"e":0,"t":0.3981233239173889,"v":0.8552631735801697},{"e":0,"t":0.5,"v":0.8859649300575256},{"e":0,"t":0.6000000238418579,"v":0.9188560247421265},{"e":0,"t":0.699999988079071,"v":0.9520660042762756},{"e":0,"t":0.800000011920929,"v":0.9763253331184387},{"e":0,"t":0.8999999761581421,"v":0.9924934506416321},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.5550000071525574,"max":2.1500000953674318},"children":[],"spreadAngle":[0,360],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":8,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.10000000149011612,"v":2.881243944168091},{"e":0,"t":0.20000000298023225,"v":5.049379348754883},{"e":0,"t":0.30000001192092898,"v":6.655742645263672},{"e":0,"t":0.4000000059604645,"v":7.845400333404541},{"e":0,"t":0.5,"v":8.734259605407715},{"e":0,"t":0.6000000238418579,"v":9.407752990722657},{"e":0,"t":0.699999988079071,"v":9.926936149597168},{"e":0,"t":0.800000011920929,"v":10.335118293762207},{"e":0,"t":0.8999999761581421,"v":10.663159370422364},{"e":0,"t":1,"v":10.933280944824219}],"zOffset":0,"texture":"rbxassetid://82615786879266","orientation":"FacingCamera","acceleration":[0,0,0],"emissionDirection":"Front","lightEmission":0},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":0.699999988079071,"attributes":{"EmitDelay":0,"TimeScale_End":0.699999988079071,"TimeScale_Duration":0.1,"EmitCount":1,"EmitDuration":0,"TimeScale_Start":0.699999988079071},"speed":{"min":0.02846626192331314,"max":0.02846626192331314},"brightness":15,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":2,"velocityInheritance":0,"name":"WebShockwave1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.5007236003875732,"v":0},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.10000000149011612,"max":0.10000000149011612},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.07820513099431992,"v":7.671464920043945},{"e":0,"t":0.20769231021404267,"v":14.831501007080079},{"e":0,"t":0.4987179636955261,"v":23.781539916992189},{"e":0,"t":1,"v":31.708723068237306}],"zOffset":1,"texture":"rbxassetid://13795445083","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":0},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":0.800000011920929,"attributes":{"EmitDelay":0,"TimeScale_End":0.800000011920929,"TimeScale_Duration":0.1,"EmitCount":2,"EmitDuration":0,"TimeScale_Start":0.800000011920929},"speed":{"min":1.4102421998977662,"max":1.4102421998977662},"brightness":24,"enabled":false,"flipbookMode":"Loop","rotSpeed":{"min":0,"max":0},"rate":15,"velocityInheritance":0,"name":"Wind1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":1},{"e":0,"t":0.08592776954174042,"v":1},{"e":0,"t":0.11083436757326126,"v":1},{"e":0,"t":0.2988792061805725,"v":0.4312499761581421},{"e":0,"t":0.41718554496765139,"v":0.8062499761581421},{"e":0,"t":0.5242839455604553,"v":0.856249988079071},{"e":0,"t":0.6924034357070923,"v":0.875},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":0,"max":50},"lifetime":{"min":0.05000000074505806,"max":0.15000000596046449},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.18051299452781678,"v":6.367936611175537},{"e":0,"t":1,"v":21.016782760620118}],"zOffset":0.009999999776482582,"texture":"rbxassetid://15833134916","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":0},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":0.800000011920929,"attributes":{"EmitDelay":0,"TimeScale_End":0.800000011920929,"TimeScale_Duration":0.1,"EmitCount":2,"EmitDuration":0,"TimeScale_Start":0.800000011920929},"speed":{"min":1.964266300201416,"max":1.964266300201416},"brightness":5,"enabled":false,"flipbookMode":"Loop","rotSpeed":{"min":0,"max":0},"rate":15,"velocityInheritance":0,"name":"Wind2","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":1},{"e":0,"t":0.09291200339794159,"v":0.8322979807853699},{"e":0,"t":0.18880300223827363,"v":0.48447200655937197},{"e":0,"t":0.2507439851760864,"v":0.6397519707679749},{"e":0,"t":0.360929012298584,"v":0.7888200283050537},{"e":0,"t":0.48302599787712099,"v":0.9068319797515869},{"e":0,"t":0.6021440029144287,"v":0.9440990090370178},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":0,"max":50},"lifetime":{"min":0.20000000298023225,"max":0.6000000238418579},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.18051299452781678,"v":7.391356468200684},{"e":0,"t":1,"v":24.394485473632814}],"zOffset":0.009999999776482582,"texture":"rbxassetid://11820076505","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":0},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":0.8500000238418579,"attributes":{"EmitDelay":0,"TimeScale_End":0.8500000238418579,"TimeScale_Duration":0.1,"EmitCount":2,"EmitDuration":0,"TimeScale_Start":0.8500000238418579},"speed":{"min":2.175996780395508,"max":2.175996780395508},"brightness":5,"enabled":false,"flipbookMode":"Loop","rotSpeed":{"min":0,"max":0},"rate":15,"velocityInheritance":0,"name":"Wind3","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0.8373984098434448},{"e":0,"t":0.09696092456579209,"v":0.7642276287078857},{"e":0,"t":0.19536902010440827,"v":0.4268292784690857},{"e":0,"t":0.26917511224746706,"v":0.5569105744361877},{"e":0,"t":0.379160612821579,"v":0.7357723712921143},{"e":0,"t":0.484804630279541,"v":0.8739837408065796},{"e":0,"t":0.6021440029144287,"v":0.9440990090370178},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.30000001192092898,"max":0.6000000238418579},"children":[],"spreadAngle":[-360,360],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.18051299452781678,"v":8.188077926635743},{"e":0,"t":1,"v":27.023990631103517}],"zOffset":0.009999999776482582,"texture":"rbxassetid://11820076505","orientation":"VelocityParallel","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":0},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":0.699999988079071,"attributes":{"EmitDelay":0,"TimeScale_End":0.699999988079071,"TimeScale_Duration":0.1,"EmitCount":1,"EmitDuration":0,"TimeScale_Start":0.699999988079071},"speed":{"min":0.0022443560883402826,"max":0.0022443560883402826},"brightness":25,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":8,"velocityInheritance":0,"name":"backgroundremoved1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.5007236003875732,"v":0},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.125,"max":0.125},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":29.685510635375978}],"zOffset":1,"texture":"rbxassetid://14050611407","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":0},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":0.949999988079071,"attributes":{"EmitDelay":0,"EmitType":"attribute","TimeScale_End":0.949999988079071,"TimeScale_Duration":0.1,"EmitCount":3,"EmitDuration":0,"TimeScale_Start":0.949999988079071},"speed":{"min":2.8069865703582765,"max":28.069868087768556},"brightness":15,"enabled":false,"flipbookMode":"Loop","rotSpeed":{"min":300,"max":700},"rate":25,"velocityInheritance":0,"name":"BeanCrescent1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.560782253742218,"v":0},{"e":0,"t":0.7278012633323669,"v":0},{"e":0,"t":0.8070824146270752,"v":0.6875},{"e":0,"t":0.8752642869949341,"v":0.831250011920929},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.10000000149011612,"max":0.32499998807907107},"children":[],"spreadAngle":[-10,10],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":5,"flipbookLayout":"None","sizeSeq":[{"e":4.253363132476807,"t":0,"v":5.6711506843566898},{"e":4.253363132476807,"t":0.10000000149011612,"v":11.602004051208496},{"e":4.253363132476807,"t":0.20000000298023225,"v":13.898544311523438},{"e":4.253363132476807,"t":0.30000001192092898,"v":15.578392028808594},{"e":4.253363132476807,"t":0.4000000059604645,"v":16.92695426940918},{"e":4.253363132476807,"t":0.5,"v":18.052396774291993},{"e":4.253363132476807,"t":0.6000000238418579,"v":19.006803512573243},{"e":4.253363132476807,"t":0.699999988079071,"v":19.8159122467041},{"e":4.253363132476807,"t":0.800000011920929,"v":20.48720932006836},{"e":4.253363132476807,"t":0.8999999761581421,"v":21.004358291625978},{"e":4.253363132476807,"t":1,"v":21.26681900024414}],"zOffset":1,"texture":"rbxassetid://14002915397","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":0.25}],"name":"1"}],"name":"End"},{"rotation":[-0,0,-0],"visible":false,"attributes":[],"position":[0,0,0],"cframe":{"rot":[1,0,0,0,1,0,0,0,1],"pos":[0,0,0]},"class":"Attachment","children":[{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.05668449197860964,"EmitType":"attribute","TimeScale_End":1,"TimeScale_Duration":0.02310705405497462,"EmitCount":10,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":0.008915087208151818,"max":0.008915087208151818},"brightness":25,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":151.46890258789063,"velocityInheritance":0,"name":"Charge","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":1},{"e":0,"t":0.22076788544654847,"v":0.9668508172035217},{"e":0,"t":0.4005235731601715,"v":0.9558011293411255},{"e":0,"t":0.6259351968765259,"v":1},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-180,"max":180},"lifetime":{"min":0.04621410742402077,"max":0.04621410742402077},"children":[],"spreadAngle":[720,720],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":30.206769943237306},{"e":0,"t":0.10000000149011612,"v":25.199451446533204},{"e":0,"t":0.20000000298023225,"v":20.639911651611329},{"e":0,"t":0.30000001192092898,"v":16.45805549621582},{"e":0,"t":0.4000000059604645,"v":12.652448654174805},{"e":0,"t":0.5,"v":9.242700576782227},{"e":0,"t":0.6000000238418579,"v":6.263495922088623},{"e":0,"t":0.699999988079071,"v":3.7651352882385256},{"e":0,"t":0.800000011920929,"v":1.8172833919525147},{"e":0,"t":0.8999999761581421,"v":0.5165259838104248},{"e":0,"t":1,"v":0}],"zOffset":4.03391170501709,"texture":"http://www.roblox.com/asset/?id=14704600122","orientation":"VelocityParallel","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":0},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.05668449197860964,"TimeScale_End":1,"TimeScale_Duration":0.03041941293313115,"EmitCount":5,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":0.028775935992598535,"max":0.028775935992598535},"brightness":8.609999656677246,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":45.293643951416019,"velocityInheritance":0,"name":"Bezier","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0.5},{"e":0,"t":1,"v":0.5}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":0.3936588764190674,"max":0.3936588764190674},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.11591030657291413,"max":0.19318382441997529},"children":[],"spreadAngle":[360,360],"warpContent":"rbxassetid://109051681185542","lockedToPart":true,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"Grid8x8","sizeSeq":[{"e":3.250964641571045,"t":0,"v":8.66923999786377},{"e":3.250964641571045,"t":1,"v":8.66923999786377}],"zOffset":2.5,"texture":"rbxassetid://14044631587","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":0.6499999761581421},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.05668449197860964,"TimeScale_End":1,"TimeScale_Duration":0.02310705405497462,"EmitCount":1,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":0,"max":0},"brightness":10,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":-43.27682876586914,"max":43.27682876586914},"rate":51.93218994140625,"velocityInheritance":0,"name":"ParticleEmitter","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":40,"max":40},"lightInfluence":0,"rotationRange":{"min":-1000,"max":1000},"lifetime":{"min":0.23107056319713593,"max":0.23107056319713593},"children":[],"spreadAngle":[-1000,1000],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":4.327682971954346,"flipbookLayout":"Grid8x8","sizeSeq":[{"e":4.177268028259277,"t":0,"v":6.126657009124756},{"e":0,"t":1,"v":0}],"zOffset":1.5,"texture":"rbxassetid://15011464541","orientation":"FacingCamera","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":0.10000000149011612},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.05668449197860964,"TimeScale_End":1,"TimeScale_Duration":0.02310705405497462,"EmitCount":0,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":0.06834115087985993,"max":0.06834115087985993},"brightness":3.890000104904175,"enabled":false,"flipbookMode":"Loop","rotSpeed":{"min":0,"max":0},"rate":30.29378318786621,"velocityInheritance":0,"name":"ParticleEmitter","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.23447401821613313,"v":-0.07499980926513672},{"e":0,"t":0.536121666431427,"v":0.03750014305114746},{"e":0,"t":0.8453738689422607,"v":-0.11250019073486328},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":1},{"e":0,"t":0.1916426420211792,"v":0.688524603843689},{"e":0,"t":0.30547550320625307,"v":0},{"e":0,"t":0.7233428955078125,"v":0},{"e":0,"t":0.8645532727241516,"v":0.6830601096153259},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":55,"max":55},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.09242821484804154,"max":0.1386423259973526},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":true,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":0,"t":0,"v":5.263877868652344},{"e":0,"t":1,"v":5.263877868652344}],"zOffset":3,"texture":"http://www.roblox.com/asset/?id=16225387272","orientation":"FacingCamera","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":0.44999998807907107},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.05668449197860964,"TimeScale_End":1,"TimeScale_Duration":0.02310705405497462,"EmitCount":3,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":1.101424217224121,"max":1.101424217224121},"brightness":1,"enabled":false,"flipbookMode":"Loop","rotSpeed":{"min":2163.841064453125,"max":4327.68212890625},"rate":108.19207000732422,"velocityInheritance":0,"name":"Rings","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.505315363407135,"v":0},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.023107053712010385,"max":0.11553528159856796},"children":[],"spreadAngle":[-180,180],"warpContent":"rbxassetid://109051681185542","lockedToPart":true,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"None","sizeSeq":[{"e":3.980884552001953,"t":0,"v":5.971325397491455},{"e":3.980884552001953,"t":1,"v":5.971325397491455}],"zOffset":1.5,"texture":"rbxassetid://9710656101","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.05668449197860964,"TimeScale_End":1,"TimeScale_Duration":0.02310705405497462,"EmitCount":0,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":0.494963675737381,"max":0.494963675737381},"brightness":6.614999771118164,"enabled":false,"flipbookMode":"Loop","rotSpeed":{"min":0,"max":0},"rate":151.46890258789063,"velocityInheritance":0,"name":"Rays","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0.3350253701210022},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.0693211629986763,"max":0.1386423259973526},"children":[],"spreadAngle":[65,65],"warpContent":"rbxassetid://109051681185542","lockedToPart":true,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":0},{"e":3.538439989089966,"t":1,"v":20.346044540405275}],"zOffset":1.5,"texture":"rbxassetid://9742976067","orientation":"VelocityParallel","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":0.800000011920929},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.05668449197860964,"TimeScale_End":1,"TimeScale_Duration":0.02310705405497462,"EmitCount":15,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":0.0378822460770607,"max":0.0378822460770607},"brightness":8.609999656677246,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":59.627071380615237,"velocityInheritance":0,"name":"Bezier","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0.5},{"e":0,"t":1,"v":0.5}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":0.3936588764190674,"max":0.3936588764190674},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.08804725855588913,"max":0.14674539864063264},"children":[],"spreadAngle":[360,360],"warpContent":"rbxassetid://109051681185542","lockedToPart":true,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"Grid8x8","sizeSeq":[{"e":3.250964641571045,"t":0,"v":8.66923999786377},{"e":3.250964641571045,"t":1,"v":8.66923999786377}],"zOffset":2.5,"texture":"rbxassetid://14044631587","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":0.6499999761581421},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.05668449197860964,"TimeScale_End":1,"TimeScale_Duration":0.02310705405497462,"EmitCount":20,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":0.17501956224441529,"max":0.17501956224441529},"brightness":10,"enabled":false,"flipbookMode":"Loop","rotSpeed":{"min":2163.841064453125,"max":2163.841064453125},"rate":43.27682876586914,"velocityInheritance":0.20000000298023225,"name":"squash","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":1},{"e":0.059281401336193088,"t":0.20064100623130799,"v":0.8687499761581421},{"e":0.07439780235290528,"t":0.25320500135421755,"v":0.5625},{"e":0,"t":0.4019230008125305,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":0,"max":0},"lifetime":{"min":0.0693211629986763,"max":0.16174937784671784},"children":[],"spreadAngle":[360,-360],"warpContent":"rbxassetid://109051681185542","lockedToPart":true,"detailContent":"rbxassetid://122825750317644","drag":21.63841438293457,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":14.0018310546875},{"e":0,"t":1,"v":0}],"zOffset":1.5,"texture":"rbxassetid://1851669703","orientation":"FacingCamera","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.05668449197860964,"TimeScale_End":1,"TimeScale_Duration":0.02310705405497462,"EmitCount":0,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":17.350801467895509,"max":63.61961364746094},"brightness":4.175000190734863,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":86.55365753173828,"velocityInheritance":0,"name":"Aura2","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":0,"max":360},"lifetime":{"min":0.07856398075819016,"max":0.12708880007266999},"children":[],"spreadAngle":[360,360],"warpContent":"rbxassetid://109051681185542","lockedToPart":true,"detailContent":"rbxassetid://122825750317644","drag":21.63841438293457,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":0.5846831798553467,"t":0,"v":0.5846831798553467},{"e":1.304173469543457,"t":0.09302325546741486,"v":2.2552073001861574},{"e":1.3637927770614625,"t":0.3720930218696594,"v":3.4245734214782717},{"e":1.5034723281860352,"t":1,"v":4.5104146003723148}],"zOffset":-0.15433990955352784,"texture":"rbxassetid://13569137853","orientation":"FacingCamera","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":0.10000000149011612},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":0.550000011920929,"attributes":{"EmitDelay":0.05668449197860964,"EmitType":"attribute","TimeScale_End":0.550000011920929,"TimeScale_Duration":0.02310705405497462,"EmitCount":25,"EmitDuration":0,"TimeScale_Start":0.550000011920929},"speed":{"min":0.004368296824395657,"max":0.004368296824395657},"brightness":7.090000152587891,"enabled":false,"flipbookMode":"Loop","rotSpeed":{"min":865.5365600585938,"max":1514.68896484375},"rate":108.19207000732422,"velocityInheritance":0,"name":"Spec","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":1},{"e":0,"t":0.1109936535358429,"v":0.7875000238418579},{"e":0,"t":0.20718815922737122,"v":0},{"e":0,"t":0.4270613193511963,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.0693211629986763,"max":0.09242821484804154},"children":[],"spreadAngle":[-360,360],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":30.29378318786621,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":25.23462677001953},{"e":0,"t":0.10000000149011612,"v":21.051528930664064},{"e":0,"t":0.20000000298023225,"v":17.242517471313478},{"e":0,"t":0.30000001192092898,"v":13.749000549316407},{"e":0,"t":0.4000000059604645,"v":10.569807052612305},{"e":0,"t":0.5,"v":7.721314907073975},{"e":0,"t":0.6000000238418579,"v":5.23250150680542},{"e":0,"t":0.699999988079071,"v":3.145378828048706},{"e":0,"t":0.800000011920929,"v":1.5181524753570557},{"e":0,"t":0.8999999761581421,"v":0.43150392174720766},{"e":0,"t":1,"v":0}],"zOffset":1.1449596881866456,"texture":"rbxassetid://12718549958","orientation":"VelocityParallel","acceleration":[0,0,0],"emissionDirection":"Right","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.05668449197860964,"TimeScale_End":1,"TimeScale_Duration":0.02310705405497462,"EmitCount":1,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":0.1428234875202179,"max":0.1428234875202179},"brightness":12,"enabled":false,"flipbookMode":"Loop","rotSpeed":{"min":1921.4912109375,"max":1921.4912109375},"rate":194.7457275390625,"velocityInheritance":0,"name":"Crescents1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":1},{"e":0,"t":0.5012469291687012,"v":0.78125},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.03466058149933815,"max":0.04621410742402077},"children":[],"spreadAngle":[180,180],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":0},{"e":3.300231456756592,"t":0.15000000596046449,"v":6.600462913513184},{"e":6.600462913513184,"t":1,"v":16.50115203857422}],"zOffset":2.7091050148010256,"texture":"rbxassetid://16897191960","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":0},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0,"EmitCount":15,"EmitDuration":0,"TimeScale_Duration":0.06956521739130434},"speed":{"min":17.96875,"max":21.562498092651368},"brightness":3,"enabled":false,"flipbookMode":"Random","rotSpeed":{"min":0,"max":0},"rate":10.781249046325684,"velocityInheritance":0,"name":"x_Hand_Drawn_Shards()1","colorSeq":[{"b":0.9921568632125855,"t":0,"g":0.9921568632125855,"r":0.9921568632125855},{"b":0.9921568632125855,"t":1,"g":0.9921568632125855,"r":0.9921568632125855}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":1},{"e":0,"t":0.10000000149011612,"v":1},{"e":0,"t":0.5,"v":0},{"e":0,"t":0.8999999761581421,"v":1},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":12,"max":12},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.20000000298023225,"max":2},"children":[],"spreadAngle":[90,90],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":4.000000476837158,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":0,"t":0,"v":0.6407586932182312},{"e":0,"t":1,"v":0.6407586932182312}],"zOffset":0.10000000149011612,"texture":"rbxassetid://72923698899221","orientation":"FacingCamera","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":0}],"name":"Attachment"},{"rotation":[-0,0,-0],"visible":false,"attributes":[],"position":[0,0,0],"cframe":{"rot":[1,0,0,0,1,0,0,0,1],"pos":[0,0,0]},"class":"Attachment","children":[{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"TimeScale_Start":1,"EmitType":"attribute","TimeScale_End":1,"EmitDuration":0,"TimeScale_Duration":0.05668449197860964,"EmitCount":6,"_lemonadeUniqueId":"FVPDXFbNFVPD","EmitDelay":0.11336898395721931},"speed":{"min":29.221031188964845,"max":70.13050079345703},"brightness":20,"enabled":false,"flipbookMode":"Random","rotSpeed":{"min":0,"max":0},"rate":937.6392822265625,"velocityInheritance":0,"name":"stars","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":1.3716000318527222,"max":1.3716000318527222},"lightInfluence":0,"rotationRange":{"min":0,"max":0},"lifetime":{"min":0.056684497743844989,"max":0.2834224998950958},"children":[],"spreadAngle":[360,360],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":8.289745330810547,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":0.0005216941935941577},{"e":1.4885625839233399,"t":0.07570202648639679,"v":0.8335950970649719},{"e":0,"t":0.25550898909568789,"v":0.0005216941935941577},{"e":2.679413318634033,"t":0.34970203042030337,"v":1.4290201663970948},{"e":0,"t":0.49570202827453616,"v":0.05954250693321228},{"e":1.7267321348190308,"t":0.5917020440101624,"v":0.9526801109313965},{"e":0.17902204394340516,"t":0.6764820218086243,"v":0.7707569003105164},{"e":3.782771348953247,"t":0.6977020502090454,"v":2.679413318634033},{"e":0.34534338116645815,"t":0.8097020387649536,"v":0.47634005546569826},{"e":0.06812956184148789,"t":0.8911204934120178,"v":0.06812956184148789},{"e":0.6906867623329163,"t":0.9492600560188294,"v":0.6906867623329163},{"e":0,"t":1,"v":0.0005216941935941577}],"zOffset":0,"texture":"rbxassetid://17391818367","orientation":"FacingCamera","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":-0.4000000059604645},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.11336898395721931,"EmitCount":4,"EmitDuration":0,"TimeScale_Duration":0.028342245989304815},"speed":{"min":39.214683532714847,"max":39.214683532714847},"brightness":4,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":317.5471496582031},"rate":7.05660343170166,"velocityInheritance":0,"name":"Chromatic Slash 1","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.061699651181697848,"v":0.8264840245246887},{"e":0,"t":0.2293364405632019,"v":0.913241982460022},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.5668449997901917,"max":0.5668449997901917},"children":[],"spreadAngle":[15,15],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":14.11320686340332,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":0,"t":0,"v":1.5560052394866944},{"e":0,"t":0.10000000149011612,"v":10.652220726013184},{"e":0,"t":0.20000000298023225,"v":13.474392890930176},{"e":0,"t":0.30000001192092898,"v":14.269551277160645},{"e":0,"t":0.4000000059604645,"v":14.602177619934082},{"e":0,"t":0.5,"v":14.760184288024903},{"e":0,"t":0.6000000238418579,"v":14.8372220993042},{"e":0,"t":0.699999988079071,"v":14.873248100280762},{"e":0,"t":0.800000011920929,"v":14.888091087341309},{"e":0,"t":0.8999999761581421,"v":14.892631530761719},{"e":0,"t":1,"v":14.893184661865235}],"zOffset":0,"texture":"rbxassetid://115619822404280","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.11336898395721931,"TimeScale_End":1,"Size_Start":60,"Size_Curve":{"bytes":[0,0,0,0,0,0,128,63,0,0,0,0,0,0,128,63,0,0,128,63,0,0,0,0,0,0,128,63,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]},"Size_End":0,"EmitDuration":0,"TimeScale_Duration":0.05668449197860964,"EmitCount":1,"_lemonadeUniqueId":"f7Ijg6aqf7Ij","TimeScale_Start":1},"speed":{"min":0.05216461047530174,"max":0.05216461047530174},"brightness":35,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":0,"velocityInheritance":0,"name":"flashes","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":1},{"e":0,"t":1,"v":1}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":1.159999966621399,"max":1.159999966621399},"lightInfluence":0,"rotationRange":{"min":0,"max":0},"lifetime":{"min":0.06235293671488762,"max":0.06235293671488762},"children":[],"spreadAngle":[360,360],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":3.06962251663208,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":11.379323959350586},{"e":0,"t":1,"v":0}],"zOffset":0,"texture":"rbxassetid://17062452486","orientation":"FacingCameraWorldUp","acceleration":[0,0,0],"emissionDirection":"Front","lightEmission":-0.5},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.1558823529411765,"EmitCount":1,"EmitDuration":0,"TimeScale_Duration":0.0737246153341426},"speed":{"min":0.002599132712930441,"max":0.002599132712930441},"brightness":10,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":13.56398868560791,"max":13.56398868560791},"rate":0,"velocityInheritance":0,"name":"Cartoony Shards Impact","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.18431152403354646,"max":0.18431152403354646},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":1,"t":0,"v":5},{"e":1,"t":0.10000000149011612,"v":5.641791343688965},{"e":1,"t":0.20000000298023225,"v":6.24819278717041},{"e":1,"t":0.30000001192092898,"v":6.81496524810791},{"e":1,"t":0.4000000059604645,"v":7.336882591247559},{"e":1,"t":0.5,"v":7.807379245758057},{"e":1,"t":0.6000000238418579,"v":8.218029022216797},{"e":1,"t":0.699999988079071,"v":8.557779312133789},{"e":1,"t":0.800000011920929,"v":8.811971664428711},{"e":1,"t":0.8999999761581421,"v":8.962203979492188},{"e":1,"t":1,"v":9},{"e":1,"t":1,"v":9}],"zOffset":1.100000023841858,"texture":"rbxassetid://131725470525741","orientation":"FacingCamera","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":0},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.11336898395721931,"TimeScale_End":1,"Size_Start":60,"Size_Curve":{"bytes":[0,0,0,0,0,0,128,63,0,0,0,0,0,0,128,63,0,0,128,63,0,0,0,0,0,0,128,63,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]},"Size_End":0,"EmitDuration":0,"TimeScale_Duration":0.05668449197860964,"EmitCount":3,"_lemonadeUniqueId":"jIfpfvO0jIfp","TimeScale_Start":1},"speed":{"min":0.05216461047530174,"max":0.05216461047530174},"brightness":35,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":0,"velocityInheritance":0,"name":"flashes","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0.5},{"e":0,"t":1,"v":0.5}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":1.159999966621399,"max":1.159999966621399},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.06235293671488762,"max":0.06235293671488762},"children":[],"spreadAngle":[360,360],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":3.06962251663208,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":11.379323959350586},{"e":0,"t":1,"v":0}],"zOffset":0,"texture":"rbxassetid://17391818367","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":-0.5},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.11336898395721931,"TimeScale_End":1,"TimeScale_Duration":0.05668449197860964,"EmitCount":1,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":0.003738746978342533,"max":0.003738746978342533},"brightness":1,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":0,"velocityInheritance":0,"name":"Basic Blurry Spec","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.022673798725008966,"max":0.022673798725008966},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":31.789339065551759},{"e":0,"t":0.10000000149011612,"v":34.512325286865237},{"e":0,"t":0.20000000298023225,"v":37.0829963684082},{"e":0,"t":0.30000001192092898,"v":39.48373031616211},{"e":0,"t":0.4000000059604645,"v":41.692848205566409},{"e":0,"t":0.5,"v":43.68320083618164},{"e":0,"t":0.6000000238418579,"v":45.420135498046878},{"e":0,"t":0.699999988079071,"v":46.858150482177737},{"e":0,"t":0.800000011920929,"v":47.93681335449219},{"e":0,"t":0.8999999761581421,"v":48.579063415527347},{"e":0,"t":1,"v":48.74363327026367},{"e":0,"t":1,"v":48.74363327026367}],"zOffset":9,"texture":"rbxassetid://77024587778878","orientation":"FacingCamera","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"TimeScale_Start":1,"TimeScale_End":1,"EmitDuration":0,"TimeScale_Duration":0.05668449197860964,"EmitCount":1,"_lemonadeUniqueId":"IdFO6vXRIdFO","EmitDelay":0.11336898395721931},"speed":{"min":0.05828225240111351,"max":0.05828225240111351},"brightness":0.09000000357627869,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":5.898983955383301,"velocityInheritance":0,"name":"air","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0.16249996423721314},{"e":0,"t":0.023404255509376527,"v":0.31874996423721316},{"e":0,"t":0.07092198729515076,"v":0.4937499761581421},{"e":0,"t":0.13120566308498383,"v":0.6187499761581421},{"e":0,"t":0.20780141651630402,"v":0.7437499761581421},{"e":0,"t":0.27900001406669619,"v":0.800000011920929},{"e":0,"t":1,"v":0.800000011920929}],"flipbookFramerate":{"min":5.981202125549316,"max":5.981202125549316},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.23143088817596436,"max":0.23143088817596436},"children":[],"spreadAngle":[360,360],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":43.20943832397461,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":0,"t":0,"v":0.0020483580883592369},{"e":0,"t":0.012056737206876278,"v":1.8502626419067383},{"e":0,"t":0.040425531566143039,"v":4.31727933883667},{"e":0,"t":0.08723404258489609,"v":7.2982563972473148},{"e":0,"t":0.13333332538604737,"v":9.76527214050293},{"e":0,"t":0.17872339487075807,"v":12.026702880859375},{"e":0,"t":0.2280000001192093,"v":13.157418251037598},{"e":0,"t":1,"v":13.157418251037598}],"zOffset":0,"texture":"rbxassetid://71615994682305","orientation":"VelocityParallel","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.1558823529411765,"TimeScale_End":1,"TimeScale_Duration":0.0737246153341426,"EmitCount":2,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":0.0013563992688432336,"max":0.0013563992688432336},"brightness":5,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":6.781994342803955,"velocityInheritance":0,"name":"CirclesFlipBook6","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-25,"max":25},"lifetime":{"min":0.7372460961341858,"max":1.1058690547943116},"children":[],"spreadAngle":[25,25],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.10000000149011612,"v":6.258129119873047},{"e":0,"t":0.20000000298023225,"v":7.825987815856934},{"e":0,"t":0.30000001192092898,"v":8.678655624389649},{"e":0,"t":0.4000000059604645,"v":9.190112113952637},{"e":0,"t":0.5,"v":9.505473136901856},{"e":0,"t":0.6000000238418579,"v":9.70000171661377},{"e":0,"t":0.699999988079071,"v":9.819467544555664},{"e":0,"t":0.800000011920929,"v":9.894877433776856},{"e":0,"t":0.8999999761581421,"v":9.949051856994629},{"e":0,"t":1,"v":10}],"zOffset":1,"texture":"rbxassetid://132233428079987","orientation":"FacingCamera","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":-0.5},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.11336898395721931,"TimeScale_End":1,"Size_Start":5,"Size_Curve":{"bytes":[0,0,0,0,0,0,128,63,167,97,94,62,176,77,180,62,18,250,21,63,96,223,149,61,0,0,128,63,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]},"Size_End":75,"EmitDuration":0,"TimeScale_Duration":0.05668449197860964,"EmitCount":3,"_lemonadeUniqueId":"0jhNhNfz0jhN","TimeScale_Start":1},"speed":{"min":0.07200876623392105,"max":0.07200876623392105},"brightness":1,"enabled":false,"flipbookMode":"Loop","rotSpeed":{"min":0,"max":0},"rate":14.519760131835938,"velocityInheritance":0,"name":"airWaves","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.1820448935031891,"v":0.637499988079071},{"e":0,"t":0.4551122486591339,"v":0.887499988079071},{"e":0,"t":0.7281795740127564,"v":0.9312499761581421},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":2.429999828338623,"max":2.429999828338623},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.4534759819507599,"max":0.4534759819507599},"children":[],"spreadAngle":[360,360],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":0.9482768774032593},{"e":0,"t":0.02961748093366623,"v":2.05814790725708},{"e":0,"t":0.061942122876644137,"v":3.1435859203338625},{"e":0,"t":0.09708213806152344,"v":4.200689315795898},{"e":0,"t":0.13512368500232697,"v":5.225184917449951},{"e":0,"t":0.17612387239933015,"v":6.2125115394592289},{"e":0,"t":0.22010573744773866,"v":7.157934665679932},{"e":0,"t":0.26704826951026919,"v":8.056694984436036},{"e":0,"t":0.31688329577445986,"v":8.904228210449219},{"e":0,"t":0.36949363350868227,"v":9.696352005004883},{"e":0,"t":0.4247129261493683,"v":10.429532051086426},{"e":0,"t":0.48233580589294436,"v":11.10101318359375},{"e":0,"t":0.5421248078346252,"v":11.708999633789063},{"e":0,"t":0.6038224697113037,"v":12.252662658691407},{"e":0,"t":0.6671642661094666,"v":12.732158660888672},{"e":0,"t":0.7318897247314453,"v":13.148480415344239},{"e":0,"t":0.7977513074874878,"v":13.503365516662598},{"e":0,"t":0.8645216226577759,"v":13.799105644226075},{"e":0,"t":0.9319972991943359,"v":14.038385391235352},{"e":0,"t":1,"v":14.224143981933594}],"zOffset":0,"texture":"rbxassetid://74868500807594","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.11336898395721931,"TimeScale_End":1,"TimeScale_Duration":0.05668449197860964,"EmitCount":1,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":0.0027611004188656809,"max":0.0027611004188656809},"brightness":0.30000001192092898,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":0,"velocityInheritance":0,"name":"Basic Blurry Spec","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.3967914283275604,"max":0.3967914283275604},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":23.47673797607422},{"e":0,"t":0.10000000149011612,"v":25.487674713134767},{"e":0,"t":0.20000000298023225,"v":27.386159896850587},{"e":0,"t":0.30000001192092898,"v":29.159101486206056},{"e":0,"t":0.4000000059604645,"v":30.79056167602539},{"e":0,"t":0.5,"v":32.260459899902347},{"e":0,"t":0.6000000238418579,"v":33.54319763183594},{"e":0,"t":0.699999988079071,"v":34.605167388916019},{"e":0,"t":0.800000011920929,"v":35.40179443359375},{"e":0,"t":0.8999999761581421,"v":35.876094818115237},{"e":0,"t":1,"v":35.99763488769531},{"e":0,"t":1,"v":35.99763488769531}],"zOffset":4,"texture":"rbxassetid://77024587778878","orientation":"FacingCamera","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":0.75,"attributes":{"EmitDelay":0.11336898395721931,"EmitCount":15,"EmitDuration":0,"TimeScale_Duration":0.028342245989304815},"speed":{"min":0.004445930011570454,"max":0.004445930011570454},"brightness":1,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":-148.15480041503907,"max":148.15480041503907},"rate":370.38702392578127,"velocityInheritance":0,"name":"Circ","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0.54666668176651,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":1},{"e":0,"t":0.20930999517440797,"v":0.8899999856948853},{"e":0,"t":0.3353100121021271,"v":0.9566666483879089},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":1.0497599840164185,"max":1.0497599840164185},"lightInfluence":0.5,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.04251337796449661,"max":0.1417112499475479},"children":[],"spreadAngle":[30,30],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":4.200216293334961,"t":0,"v":6.668592929840088},{"e":4.200216293334961,"t":0.0833333358168602,"v":9.478922843933106},{"e":4.200216293334961,"t":0.1666666716337204,"v":12.16356372833252},{"e":4.200216293334961,"t":0.25,"v":14.710527420043946},{"e":4.200216293334961,"t":0.3333333432674408,"v":17.105600357055665},{"e":4.200216293334961,"t":0.4166666567325592,"v":19.331758499145509},{"e":4.200216293334961,"t":0.5,"v":21.368303298950197},{"e":4.200216293334961,"t":0.5833333134651184,"v":23.189619064331056},{"e":4.200216293334961,"t":0.6666666865348816,"v":24.763500213623048},{"e":4.200216293334961,"t":0.75,"v":26.048919677734376},{"e":4.200216293334961,"t":0.8333333134651184,"v":26.993738174438478},{"e":4.200216293334961,"t":0.9166666865348816,"v":27.537803649902345},{"e":4.200216293334961,"t":1,"v":27.669673919677736},{"e":4.200216293334961,"t":1,"v":27.669673919677736}],"zOffset":6,"texture":"rbxassetid://16660006021","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Bottom","lightEmission":0.10000000149011612},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.1558823529411765,"EmitCount":2,"EmitDuration":0,"TimeScale_Duration":0.0737246153341426},"speed":{"min":0.002599132712930441,"max":0.002599132712930441},"brightness":3,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":13.56398868560791,"max":13.56398868560791},"rate":0,"velocityInheritance":0,"name":"Cartoony Shards Impact","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.18431152403354646,"max":0.25803619623184206},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":1,"t":0,"v":5},{"e":1,"t":0.10000000149011612,"v":5.641791343688965},{"e":1,"t":0.20000000298023225,"v":6.24819278717041},{"e":1,"t":0.30000001192092898,"v":6.81496524810791},{"e":1,"t":0.4000000059604645,"v":7.336882591247559},{"e":1,"t":0.5,"v":7.807379245758057},{"e":1,"t":0.6000000238418579,"v":8.218029022216797},{"e":1,"t":0.699999988079071,"v":8.557779312133789},{"e":1,"t":0.800000011920929,"v":8.811971664428711},{"e":1,"t":0.8999999761581421,"v":8.962203979492188},{"e":1,"t":1,"v":9},{"e":1,"t":1,"v":9}],"zOffset":0.8999999761581421,"texture":"rbxassetid://131725470525741","orientation":"FacingCamera","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":0},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"TimeScale_Start":1,"TimeScale_End":1,"EmitDuration":0,"TimeScale_Duration":0.05668449197860964,"EmitCount":15,"_lemonadeUniqueId":"iGraltYOiGra","EmitDelay":0.11336898395721931},"speed":{"min":26.482341766357423,"max":97.10152435302735},"brightness":14,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":35.28302001953125,"velocityInheritance":0,"name":"sparks","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":90,"max":90},"lifetime":{"min":0.1983957141637802,"max":0.4534759819507599},"children":[],"spreadAngle":[360,360],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":10.584905624389649,"flipbookLayout":"None","sizeSeq":[{"e":1.1960992813110352,"t":0,"v":1.1960992813110352},{"e":0,"t":1,"v":0.00033400196116417646}],"zOffset":0,"texture":"rbxassetid://7246982406","orientation":"VelocityParallel","acceleration":[0,-24.347557067871095,0],"emissionDirection":"Left","lightEmission":-0.30000001192092898},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"TimeScale_Start":1,"TimeScale_End":1,"EmitDuration":0,"TimeScale_Duration":0.05668449197860964,"EmitCount":12,"_lemonadeUniqueId":"jBx7LQXfjBx7","EmitDelay":0.11336898395721931},"speed":{"min":13.231961250305176,"max":46.31186294555664},"brightness":25,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":171.47547912597657,"max":285.7924499511719},"rate":30.7278995513916,"velocityInheritance":0,"name":"specs","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":1.148240566253662,"max":1.148240566253662},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.3401070237159729,"max":0.8502674102783203},"children":[],"spreadAngle":[360,360],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":5.715848922729492,"flipbookLayout":"None","sizeSeq":[{"e":0.23325319588184358,"t":0,"v":0.7230608463287354},{"e":0,"t":1,"v":0.0005087824538350105}],"zOffset":0,"texture":"rbxassetid://16171528032","orientation":"FacingCamera","acceleration":[0,-8.263511657714844,0],"emissionDirection":"Top","lightEmission":-1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.11336898395721931,"TimeScale_End":1,"TimeScale_Duration":0.05668449197860964,"EmitCount":1,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":0.0021008611656725408,"max":0.0021008611656725408},"brightness":1,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":0,"velocityInheritance":0,"name":"Basic Hit","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.056684497743844989,"max":0.056684497743844989},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":0,"t":0,"v":17.862943649291993},{"e":0,"t":0.10000000149011612,"v":19.39303970336914},{"e":0,"t":0.20000000298023225,"v":20.837543487548829},{"e":0,"t":0.30000001192092898,"v":22.186553955078126},{"e":0,"t":0.4000000059604645,"v":23.427865982055665},{"e":0,"t":0.5,"v":24.546295166015626},{"e":0,"t":0.6000000238418579,"v":25.522306442260743},{"e":0,"t":0.699999988079071,"v":26.330354690551759},{"e":0,"t":0.800000011920929,"v":26.936477661132814},{"e":0,"t":0.8999999761581421,"v":27.2973690032959},{"e":0,"t":1,"v":27.38983917236328},{"e":0,"t":1,"v":27.38983917236328}],"zOffset":2.9000000953674318,"texture":"rbxassetid://14379750639","orientation":"FacingCamera","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.11336898395721931,"TimeScale_End":1,"TimeScale_Duration":0.05668449197860964,"EmitCount":1,"EmitDuration":0,"TimeScale_Start":1},"speed":{"min":420.1723327636719,"max":420.1723327636719},"brightness":1,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":0,"velocityInheritance":0,"name":"Arrow Impact","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":1.2999999523162842},{"e":0,"t":1,"v":-3}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"flipbookFramerate":{"min":1,"max":1},"lightInfluence":0,"rotationRange":{"min":180,"max":180},"lifetime":{"min":0.056684497743844989,"max":0.056684497743844989},"children":[],"spreadAngle":[0,0],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":26.462263107299806,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":0,"t":0,"v":27.38983917236328},{"e":0,"t":0.10000000149011612,"v":26.05101203918457},{"e":0,"t":0.20000000298023225,"v":24.78707504272461},{"e":0,"t":0.30000001192092898,"v":23.606689453125},{"e":0,"t":0.4000000059604645,"v":22.520511627197267},{"e":0,"t":0.5,"v":21.54189682006836},{"e":0,"t":0.6000000238418579,"v":20.68790054321289},{"e":0,"t":0.699999988079071,"v":19.980857849121095},{"e":0,"t":0.800000011920929,"v":19.45049476623535},{"e":0,"t":0.8999999761581421,"v":19.13471221923828},{"e":0,"t":1,"v":19.053800582885743},{"e":0,"t":1,"v":19.053800582885743}],"zOffset":5.599999904632568,"texture":"rbxassetid://109178973854401","orientation":"FacingCameraWorldUp","acceleration":[0,0,0],"emissionDirection":"Bottom","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"TimeScale_Start":1,"TimeScale_End":1,"EmitDuration":0,"TimeScale_Duration":0.05668449197860964,"EmitCount":2,"_lemonadeUniqueId":"H9RMh4WCH9RM","EmitDelay":0.11336898395721931},"speed":{"min":66.91615295410156,"max":234.20645141601563},"brightness":0.05000000074505806,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":7.314741611480713,"velocityInheritance":0,"name":"air","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0.5249998569488525,"t":1,"v":0.7875001430511475}],"transparencySeq":[{"e":0,"t":0,"v":0.16249996423721314},{"e":0,"t":0.023404255509376527,"v":0.31874996423721316},{"e":0,"t":0.07092198729515076,"v":0.4937499761581421},{"e":0,"t":0.13120566308498383,"v":0.6187499761581421},{"e":0,"t":0.20780141651630402,"v":0.7437499761581421},{"e":0,"t":0.27900001406669619,"v":0.800000011920929},{"e":0,"t":1,"v":0.800000011920929}],"flipbookFramerate":{"min":4.823550224304199,"max":4.823550224304199},"lightInfluence":0,"rotationRange":{"min":90,"max":90},"lifetime":{"min":0.13538014888763429,"max":0.1990884393453598},"children":[],"spreadAngle":[360,360],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":34.84632873535156,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":0,"t":0,"v":0.0007758931606076658},{"e":0,"t":0.012056737206876278,"v":0.7008568048477173},{"e":0,"t":0.040425531566143039,"v":1.6353329420089722},{"e":0,"t":0.08723404258489609,"v":2.7644901275634767},{"e":0,"t":0.13333332538604737,"v":3.698967218399048},{"e":0,"t":0.17872339487075807,"v":4.555570125579834},{"e":0,"t":0.2280000001192093,"v":4.9838714599609379},{"e":0,"t":1,"v":4.9838714599609379}],"zOffset":0,"texture":"rbxassetid://82029518693714","orientation":"VelocityParallel","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.11336898395721931,"TimeScale_End":1,"Size_Curve":{"bytes":[0,0,0,0,0,0,128,63,0,0,0,0,74,139,242,62,160,117,191,60,194,136,232,189,0,0,128,63,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]},"Size_End":100,"EmitDuration":0,"TimeScale_Duration":0.05668449197860964,"EmitCount":2,"_lemonadeUniqueId":"wQVBxRSWwQVB","TimeScale_Start":1},"speed":{"min":0.05828225240111351,"max":0.05828225240111351},"brightness":0.09000000357627869,"enabled":false,"flipbookMode":"OneShot","rotSpeed":{"min":0,"max":0},"rate":5.898983955383301,"velocityInheritance":0,"name":"air","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0.16249996423721314},{"e":0,"t":0.023404255509376527,"v":0.31874996423721316},{"e":0,"t":0.07092198729515076,"v":0.4937499761581421},{"e":0,"t":0.13120566308498383,"v":0.6187499761581421},{"e":0,"t":0.20780141651630402,"v":0.7437499761581421},{"e":0,"t":0.27900001406669619,"v":0.800000011920929},{"e":0,"t":1,"v":0.800000011920929}],"flipbookFramerate":{"min":5.981202125549316,"max":5.981202125549316},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.23143088817596436,"max":0.23143088817596436},"children":[],"spreadAngle":[360,360],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":43.20943832397461,"flipbookLayout":"Grid4x4","sizeSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.0005901398253627121,"v":2.0122158527374269},{"e":0,"t":0.0034580689389258625,"v":4.023055076599121},{"e":0,"t":0.010317235253751278,"v":6.02739143371582},{"e":0,"t":0.02307242527604103,"v":8.012484550476075},{"e":0,"t":0.04382406175136566,"v":9.952513694763184},{"e":0,"t":0.07461237907409668,"v":11.80280876159668},{"e":0,"t":0.11674771457910538,"v":13.500283241271973},{"e":0,"t":0.1700032651424408,"v":14.97980785369873},{"e":0,"t":0.23250219225883485,"v":16.201644897460939},{"e":0,"t":0.30161628127098086,"v":17.1648006439209},{"e":0,"t":0.3749849498271942,"v":17.89609146118164},{"e":0,"t":0.45091089606285097,"v":18.432071685791017},{"e":0,"t":0.5283105969429016,"v":18.807600021362306},{"e":0,"t":0.6065175533294678,"v":19.05194664001465},{"e":0,"t":0.6851308345794678,"v":19.188369750976564},{"e":0,"t":0.7639053463935852,"v":19.23512077331543},{"e":0,"t":0.8426949381828308,"v":19.206439971923829},{"e":0,"t":0.9214103817939758,"v":19.11358642578125},{"e":0,"t":1,"v":18.965539932250978}],"zOffset":0,"texture":"rbxassetid://71615994682305","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1},{"class":"ParticleEmitter","flipbookStartRandom":false,"timeScale":1,"attributes":{"EmitDelay":0.11336898395721931,"TimeScale_End":1,"Size_Start":5,"Size_Curve":{"bytes":[0,0,0,0,0,0,128,63,167,97,94,62,176,77,180,62,18,250,21,63,96,223,149,61,0,0,128,63,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]},"Size_End":75,"EmitDuration":0,"TimeScale_Duration":0.05668449197860964,"EmitCount":3,"_lemonadeUniqueId":"E3b7gvqyE3b7","TimeScale_Start":1},"speed":{"min":0.0003345806326251477,"max":0.0003345806326251477},"brightness":1,"enabled":false,"flipbookMode":"Loop","rotSpeed":{"min":0,"max":0},"rate":14.519760131835938,"velocityInheritance":0,"name":"airWaves","colorSeq":[{"b":0.30980393290519717,"t":0,"g":0.6509804129600525,"r":0.9921568632125855},{"b":0.9019607901573181,"t":0.17820069193840028,"g":0.32549020648002627,"r":0.9921568632125855},{"b":0.3648827075958252,"t":0.6782007217407227,"g":0.598726212978363,"r":0.9921568632125855},{"b":0.9058823585510254,"t":0.887543261051178,"g":0.9921568632125855,"r":0.5568627715110779},{"b":0.615686297416687,"t":1,"g":0.3607843220233917,"r":0.9921569228172302}],"squashSeq":[{"e":0,"t":0,"v":0},{"e":0,"t":1,"v":0}],"transparencySeq":[{"e":0,"t":0,"v":0},{"e":0,"t":0.1820448935031891,"v":0.637499988079071},{"e":0,"t":0.4551122486591339,"v":0.887499988079071},{"e":0,"t":0.7281795740127564,"v":0.9312499761581421},{"e":0,"t":1,"v":1}],"flipbookFramerate":{"min":2.429999828338623,"max":2.429999828338623},"lightInfluence":0,"rotationRange":{"min":-360,"max":360},"lifetime":{"min":0.4534759819507599,"max":0.4534759819507599},"children":[],"spreadAngle":[360,360],"warpContent":"rbxassetid://109051681185542","lockedToPart":false,"detailContent":"rbxassetid://122825750317644","drag":0,"flipbookLayout":"None","sizeSeq":[{"e":0,"t":0,"v":0.9482768774032593},{"e":0,"t":0.02961748093366623,"v":2.05814790725708},{"e":0,"t":0.061942122876644137,"v":3.1435859203338625},{"e":0,"t":0.09708213806152344,"v":4.200689315795898},{"e":0,"t":0.13512368500232697,"v":5.225184917449951},{"e":0,"t":0.17612387239933015,"v":6.2125115394592289},{"e":0,"t":0.22010573744773866,"v":7.157934665679932},{"e":0,"t":0.26704826951026919,"v":8.056694984436036},{"e":0,"t":0.31688329577445986,"v":8.904228210449219},{"e":0,"t":0.36949363350868227,"v":9.696352005004883},{"e":0,"t":0.4247129261493683,"v":10.429532051086426},{"e":0,"t":0.48233580589294436,"v":11.10101318359375},{"e":0,"t":0.5421248078346252,"v":11.708999633789063},{"e":0,"t":0.6038224697113037,"v":12.252662658691407},{"e":0,"t":0.6671642661094666,"v":12.732158660888672},{"e":0,"t":0.7318897247314453,"v":13.148480415344239},{"e":0,"t":0.7977513074874878,"v":13.503365516662598},{"e":0,"t":0.8645216226577759,"v":13.799105644226075},{"e":0,"t":0.9319972991943359,"v":14.038385391235352},{"e":0,"t":1,"v":14.224143981933594}],"zOffset":0,"texture":"rbxassetid://74868500807594","orientation":"VelocityPerpendicular","acceleration":[0,0,0],"emissionDirection":"Top","lightEmission":1}],"name":"Attachment1"}],"size":[0.5,0.5,0.5]},"effectName":"Candy2026Effect"}]==]
	local DATA = nil
	local template = nil

	local function numberRange(t)
		return NumberRange.new(t.min, t.max)
	end
	local function numberSequence(t)
		local keypoints = {}
		for _, kp in ipairs(t) do
			table.insert(keypoints, NumberSequenceKeypoint.new(kp.t, kp.v, kp.e or 0))
		end
		return NumberSequence.new(keypoints)
	end
	local function colorSequence(t)
		local keypoints = {}
		for _, kp in ipairs(t) do
			table.insert(keypoints, ColorSequenceKeypoint.new(kp.t, Color3.new(kp.r, kp.g, kp.b)))
		end
		return ColorSequence.new(keypoints)
	end
	local function cframeOf(t)
		local r = t.rot
		if #r == 9 then
			return CFrame.new(t.pos[1], t.pos[2], t.pos[3], r[1], r[2], r[3], r[4], r[5], r[6], r[7], r[8], r[9])
		end
		return CFrame.new(t.pos[1], t.pos[2], t.pos[3])
	end
	local function contentFromUri(uri)
		if Content.fromUriString then
			return Content.fromUriString(uri)
		end
		if Content.fromUri then
			return Content.fromUri(uri)
		end
		if Content.fromAssetId then
			local id = tonumber(string.match(uri, "(%d+)"))
			if id then
				return Content.fromAssetId(id)
			end
		end
		return nil
	end
	local function applyAttributes(inst, attributes)
		for name, value in pairs(attributes) do
			if type(value) == "table" and type(value.bytes) == "table" then
				local bytes = {}
				for i, b in ipairs(value.bytes) do
					bytes[i] = string.char(b)
				end
				inst:SetAttribute(name, table.concat(bytes))
			else
				inst:SetAttribute(name, value)
			end
		end
	end
	local function build(node)
		if node.class == "Part" then
			local n = node
			local part = Instance.new("Part")
			part.Name = node.name
			part.Size = Vector3.new(n.size[1], n.size[2], n.size[3])
			part.Color = Color3.new(n.color[1], n.color[2], n.color[3])
			part.Transparency = n.transparency
			part.Material = Enum.Material[n.material]
			part.Anchored = n.anchored
			part.CanCollide = n.canCollide
			part.CanQuery = n.canQuery
			part.CanTouch = n.canTouch
			part.CastShadow = n.castShadow
			part.Reflectance = n.reflectance
			part.CFrame = cframeOf(n.cframe)
			applyAttributes(part, node.attributes)
			for _, child in ipairs(node.children) do
				build(child).Parent = part
			end
			return part
		elseif node.class == "Attachment" then
			local n = node
			local attachment = Instance.new("Attachment")
			attachment.Name = node.name
			attachment.CFrame = cframeOf(n.cframe)
			if n.visible ~= nil then
				attachment.Visible = n.visible
			end
			applyAttributes(attachment, node.attributes)
			for _, child in ipairs(node.children) do
				build(child).Parent = attachment
			end
			return attachment
		elseif node.class == "ParticleEmitter" then
			local n = node
			local emitter = Instance.new("ParticleEmitter")
			emitter.Name = node.name
			emitter.Enabled = n.enabled
			emitter.Rate = n.rate
			emitter.Texture = n.texture
			emitter.Lifetime = numberRange(n.lifetime)
			emitter.Speed = numberRange(n.speed)
			emitter.SpreadAngle = Vector2.new(n.spreadAngle[1], n.spreadAngle[2])
			emitter.Acceleration = Vector3.new(n.acceleration[1], n.acceleration[2], n.acceleration[3])
			emitter.Drag = n.drag
			emitter.LockedToPart = n.lockedToPart
			emitter.EmissionDirection = Enum.NormalId[n.emissionDirection]
			emitter.LightEmission = n.lightEmission
			emitter.LightInfluence = n.lightInfluence
			emitter.Orientation = Enum.ParticleOrientation[n.orientation]
			emitter.ZOffset = n.zOffset
			emitter.TimeScale = n.timeScale
			emitter.Brightness = n.brightness
			emitter.Rotation = numberRange(n.rotationRange)
			emitter.RotSpeed = numberRange(n.rotSpeed)
			local velocityInheritance = n.velocityInheritance
			emitter.VelocityInheritance = if typeof(velocityInheritance) == "number"
				then velocityInheritance
				elseif typeof(velocityInheritance) == "table" then velocityInheritance.min
				else 0
			emitter.FlipbookFramerate = numberRange(n.flipbookFramerate)
			emitter.FlipbookLayout = Enum.ParticleFlipbookLayout[n.flipbookLayout]
			emitter.FlipbookMode = Enum.ParticleFlipbookMode[n.flipbookMode]
			if n.flipbookStartRandom ~= nil then
				emitter.FlipbookStartRandom = n.flipbookStartRandom
			end
			if n.detailContent then
				pcall(function()
					local c = contentFromUri(n.detailContent)
					if c then
						emitter.DetailContent = c
					end
				end)
			end
			if n.warpContent then
				pcall(function()
					local c = contentFromUri(n.warpContent)
					if c then
						emitter.WarpContent = c
					end
				end)
			end
			emitter.Size = numberSequence(n.sizeSeq)
			emitter.Transparency = numberSequence(n.transparencySeq)
			emitter.Color = colorSequence(n.colorSeq)
			emitter.Squash = numberSequence(n.squashSeq)
			applyAttributes(emitter, node.attributes)
			return emitter
		end
		error("caneCandyFlare: unsupported class " .. tostring(node.class))
	end

	caneCandyFlare = function(cf, side)
		if template == nil then
			local ok, built = pcall(function()
				if not DATA then
					DATA = HttpService:JSONDecode(DATA_JSON)
				end
				return build(DATA.fxPart)
			end)
			template = if ok then built else false
		end
		if not template then
			return
		end
		local host = template:Clone()
		host.Name = "WP_CaneCandyFlare"
		host.Anchored = true
		host.CanCollide = false
		host.CanQuery = false
		host.CanTouch = false
		host.CFrame = cf
		host.Parent = workspace
		for _, emitter in ipairs(host:GetDescendants()) do
			if emitter:IsA("ParticleEmitter") then
				local sizeScale = (emitter.Name == "CircleThing1" or emitter.Name == "CircleThing2" or emitter.Name == "ExpandingCircleNyght1") and 0.7 or 0.32
				local hideFx = emitter.Name == "CircleThing1" or emitter.Name == "CircleThing2" or emitter.Name == "Circle1" or emitter.Name == "Circle2" or emitter.Name == "ExpandingCircleNyght1" or emitter.Name == "FlipbookEnergyShockwave1" or emitter.Name == "OutwardNoiseShockwave1" or emitter.Name == "OutwardNoiseShockwave2" or emitter.Name == "WebShockwave1" or emitter.Name == "backgroundremoved1" or emitter.Name == "Rings" or emitter.Name == "CirclesFlipBook6" or emitter.Name == "airWaves" or emitter.Name == "Circ" -- ugly impact circles removed ; smokes restored
				local scaledSize = {}
				for _, kp in ipairs(emitter.Size.Keypoints) do scaledSize[#scaledSize + 1] = NumberSequenceKeypoint.new(kp.Time, kp.Value * sizeScale, kp.Envelope * sizeScale) end
				emitter.Size = NumberSequence.new(scaledSize)
				if sizeScale ~= 0.32 then emitter.Lifetime = NumberRange.new(emitter.Lifetime.Min * 7, emitter.Lifetime.Max * 7) end -- rings last longer with the stars
				if side and side < 0 then caneCandySwapColor(emitter) end
				local emitCount = emitter:GetAttribute("EmitCount")
				local emitDelay = emitter:GetAttribute("EmitDelay")
				local emitDuration = emitter:GetAttribute("EmitDuration")
				local delay = if typeof(emitDelay) == "number" and emitDelay == emitDelay
					then math.clamp(emitDelay, 0, 30)
					else 0
				local duration = if typeof(emitDuration) == "number" and emitDuration == emitDuration
					then math.clamp(emitDuration, 0, 30)
					else 0
				local function fire()
					if typeof(emitCount) == "number" and emitCount == emitCount then
						emitter:Emit(math.floor(math.clamp(emitCount, 0, 10000)))
					elseif duration <= 0 then
						emitter:Emit()
					end
					if duration > 0 then
						emitter.Enabled = true
						task.delay(duration, function()
							emitter.Enabled = false
						end)
					end
				end
				if not hideFx then
					if delay > 0 then
						task.delay(delay, fire)
					else
						fire()
					end
				end
				if sizeScale ~= 0.32 and not hideFx then -- spinning Wave rings: second, larger emit on top of the burst
					if delay > 0 then
						task.delay(delay, fire)
					else
						fire()
					end
				end
			end
		end
		DebrisSvc:AddItem(host, 6.2)
	end
end

-- chromatic stars: candy star textures with the rainbow sequence, lingering 2.0-3.4s
-- like the Specs glitters; added on bullet impacts (HitBlaster) and explosions/pistol impacts
-- (impactExtra). Left gun gets the same R<->G stop swap as the candy flare.
local function caneChromaStars(cf, side)
	local host = Instance.new("Part")
	host.Name = "WP_CaneChromaStars"
	host.Shape = Enum.PartType.Ball
	host.Size = Vector3.new(0.2, 0.2, 0.2)
	host.CFrame = cf
	host.Anchored, host.CanCollide, host.CanTouch, host.CanQuery, host.Massless = true, false, false, false, true
	host.Transparency = 1
	host.Parent = Workspace
	local function ringAtt(angleDeg, radius) -- oriented so emitter Top (+Y) points radially outward: stars spread away from the circle like the other impact particles
		local a = Instance.new("Attachment")
		local rad = math.rad(angleDeg)
		local radial = Vector3.new(math.cos(rad), 0, math.sin(rad))
		local tangent = Vector3.new(-math.sin(rad), 0, math.cos(rad))
		a.CFrame = CFrame.new(radial * radius) * CFrame.fromMatrix(Vector3.new(0, 1, 0), tangent, radial)
		a.Parent = host
		return a
	end
	local rainbow = {
		ColorSequenceKeypoint.new(0, Color3.new(0.99, 0.65, 0.31)),
		ColorSequenceKeypoint.new(0.178, Color3.new(0.99, 0.33, 0.90)),
		ColorSequenceKeypoint.new(0.678, Color3.new(0.99, 0.60, 0.36)),
		ColorSequenceKeypoint.new(0.888, Color3.new(0.56, 0.99, 0.91)),
		ColorSequenceKeypoint.new(1, Color3.new(0.99, 0.36, 0.62)),
	}
	local function star(tex, sizePeak, lifeMin, lifeMax, speedMin, speedMax, rotMin, rotMax, brightness, zoff, count, drag, parent)
		local e = Instance.new("ParticleEmitter")
		e.Texture = tex
		e.Lifetime = NumberRange.new(lifeMin, lifeMax)
		e.Speed = NumberRange.new(speedMin, speedMax)
		e.SpreadAngle = Vector2.new(75, 75)
		e.EmissionDirection = Enum.NormalId.Top
		e.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.1, sizePeak),
			NumberSequenceKeypoint.new(0.7, sizePeak),
			NumberSequenceKeypoint.new(1, sizePeak * 0.35),
		})
		e.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.15, 0),
			NumberSequenceKeypoint.new(0.75, 0.35),
			NumberSequenceKeypoint.new(1, 1),
		})
		e.Color = ColorSequence.new(rainbow)
		e.RotSpeed = NumberRange.new(rotMin, rotMax)
		e.Brightness = brightness
		e.ZOffset = zoff
		e.Drag = drag
		e.Orientation = Enum.ParticleOrientation.FacingCamera
		if side and side < 0 then caneCandySwapColor(e) end
		e.Enabled = false
		e.Parent = parent
		e:Emit(count)
	end
	-- stars sit OUTSIDE the impact shockwave circle (ring radius ~7), not at its center
	for i = 0, 1 do
		star("rbxassetid://8535194548", 2.2, 2.2, 3.4, 0.2, 0.2, -472, 472, 10, 0.9, 1, 1, ringAtt(i * 180, 8.5))
	end
	for i = 0, 11 do
		star("rbxassetid://8535194548", 1.4, 2.2, 3.4, 6, 14, -120, 120, 10, 2, 1, 1.2, ringAtt(i * 30, 8.5))
	end
	for i = 0, 7 do
		star("rbxassetid://17391818367", 1.1, 2.0, 3.0, 4, 10, -200, 200, 20, 0, 1, 1.2, ringAtt(i * 45 + 22, 8.5))
	end
	Debris:AddItem(host, 4.2)
end

local caneToolNear -- forward-declared below (passive sync helper)
connect(Workspace.DescendantAdded, function(d)
	if d:IsA("Sound") and d.SoundId == "rbxassetid://9119923655" then d:Destroy() end
end)
-- Impact sound 104543934291536 (5.19s): the 2s linger covers asset 0-2.2s in two overlapping segments, fading at the end. Sounds are parented at the impact point with Inverse rolloff (MaxDistance 300), so volume follows each listener's distance to the impact.
local function canePinkSound(cf, lingerSecs)
	local host = Instance.new("Part")
	host.Name = "WP_CanePinkSnd"
	host.Shape = Enum.PartType.Ball
	host.Size = Vector3.new(0.2, 0.2, 0.2)
	host.CFrame = cf
	host.Anchored, host.CanCollide, host.CanTouch, host.CanQuery, host.Massless = true, false, false, false, true
	host.Transparency = 1
	host.Parent = Workspace
	local soundParent = host
	local function seg(offset, delaySecs, holdSecs, assetId, volume, pitch)
		local s = Instance.new("Sound")
		s.SoundId = assetId or "rbxassetid://104543934291536"
		s.Volume = volume or 4.0
		s.PlaybackSpeed = pitch or caneRandom:NextNumber(0.97, 1.05)
		s.RollOffMode = Enum.RollOffMode.Inverse
		s.RollOffMinDistance = 5
		s.MaxDistance = 300
		s.TimePosition = offset
		s.Parent = soundParent
		Debris:AddItem(s, delaySecs + holdSecs + 0.5)
		task.spawn(function()
			if delaySecs > 0 then task.wait(delaySecs) end
			if not s.Parent then return end
			s:Play()
			task.wait(math.max(0, holdSecs - 0.3))
			if s.Parent then
				pcall(function() TweenService:Create(s, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Volume = 0 }):Play() end)
				task.wait(0.35)
				if s.Parent then s:Stop() end
			end
		end)
	end
	seg(0, 0, lingerSecs * 0.55)
	seg(lingerSecs * 0.55, lingerSecs * 0.45, lingerSecs * 0.55)
	seg(0, 0, lingerSecs, "rbxassetid://95572878545202", 3.0, 0.68) -- flare/impact sound (replaces 9116408908): whole 1.36s asset played at vol 3.0, pitched 0.68x so it completes across the ~2s flare window, fading as the flare disappears
	Debris:AddItem(host, lingerSecs + 0.3)
end

-- inspect animation sound design: the tier-3 inspect (TwirlAt timeline: DropAt/LandAt/SinkEnd/RiseAt/TopAt/CatchAt/Seconds, guns rise and twirl) is silent in the game, so each beat gets a layered game-library sound.
-- Beats (event-driven from the actual V3Sink/V3Rise bursts so they cannot drift from the visuals; TopAt/RiseAt/CatchAt gaps read live from MeleeWeaponConfig.CandyCane.v3.Inspect): on V3Sink (cane lands, the big ice ring appears) -- ground-impact crunch+boom plus the ice-appear shine (rbxassetid://120052762591633, 3.11s trimmed to ~1.2s); on V3Rise (guns appear/rise, light burst) -- gun-appear sound rbxassetid://81348956678463 (1.0s trimmed to ~0.9s), shine dings delayed to TopAt (+a second sparkle) right after that light, then a gun-spin at CatchAt (rbxassetid://75771404463835 alone at vol 7.0, a dedicated 0.64s spin sound spanning the twirl).
local caneInspectTimes = { DropAt = 0.55, LandAt = 0.8, SinkEnd = 1.45, RiseAt = 1.75, TopAt = 2.25, CatchAt = 2.6, Seconds = 3.15, TwirlSeconds = 0.5 }
pcall(function()
	local cfg = require(RS.Modules.MeleeWeaponConfig).CandyCane.v3.Inspect
	for k in pairs(caneInspectTimes) do
		if tonumber(cfg[k]) then caneInspectTimes[k] = tonumber(cfg[k]) end
	end
end)

local function caneBeatSound(tool, id, volume, pitch, holdSecs, offsetSecs)
	local ownerChar = tool and tool.Parent
	if not tool or not ownerChar or not ownerChar:IsA("Model") then return end
	local parent = tool:FindFirstChild("Handle") or ownerChar:FindFirstChild("HumanoidRootPart")
	if not parent then return end
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = volume
	s.PlaybackSpeed = pitch
	s.RollOffMode = Enum.RollOffMode.Inverse
	s.RollOffMinDistance = 5
	s.MaxDistance = 60 -- inspect/dash/spin beats are cane-local sounds: silent beyond 60 studs for everyone (explosions carry to 300)
	if offsetSecs and offsetSecs > 0 then s.TimePosition = offsetSecs end
	s.Parent = parent
	s:Play()
	task.spawn(function()
		task.wait(math.max(0, holdSecs - 0.25))
		if s.Parent then
			pcall(function() TweenService:Create(s, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Volume = 0 }):Play() end)
			task.wait(0.3)
			if s.Parent then s:Stop() end
		end
	end)
	Debris:AddItem(s, holdSecs + 0.5)
end

-- V3 inspect catch flip: the flip launches the moment the cane lands (LandAt) and touches down exactly as the twirled guns are caught (CatchAt), playing the backflip emote's launch->landing segment compressed into the LandAt..CatchAt window. Speed = segment / window (read live from caneInspectTimes), so the landing hits CatchAt exactly instead of drifting. Segment times measured from the inner clip's keyframes (crouch-launch ~0.35s .. touchdown ~6.73s; full clip is a 9.08s slow-mo flip). The track plays on the local Animator at Action3 (non-looped), so it replicates to every other client natively and is never stopped by the remote flight normalizer (which only stops foreign Action4 loops); the catch spin sound at CatchAt is already passive-synced to other script users by caneInspectBurstSound below.
local CANE_FLIP = { Id = 86617727183442, FallbackInner = "rbxassetid://83263981931146", Start = 0.35, Stop = 6.73 }
local caneFlipInnerId, caneFlipToken = nil, 0
local caneFlipCache = setmetatable({}, { __mode = "k" }) -- animator -> preloaded flip track (loaded at TwirlAt detection, long before CatchAt, so it is ready in time)
task.spawn(function() -- the asset ID is an emote wrapper holding the playable Animation (same pattern as resolveEmote); fall back to the verified inner ID
	local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. CANE_FLIP.Id) end)
	local a = ok and type(objs) == "table" and objs[1] or nil
	if a and typeof(a) == "Instance" and a:IsA("Animation") and a.AnimationId ~= "" then caneFlipInnerId = a.AnimationId end
	if a and typeof(a) == "Instance" then a:Destroy() end
	if not caneFlipInnerId then caneFlipInnerId = CANE_FLIP.FallbackInner end
end)
local function scheduleCaneFlip(tw)
	if not caneFlipInnerId then return end
	caneFlipToken += 1
	local token = caneFlipToken
	local landAt, catchAt = caneInspectTimes.LandAt, caneInspectTimes.CatchAt
	local remain = landAt - (Workspace:GetServerTimeNow() - tw) -- flip launches the moment the cane lands
	if remain < 0.05 then return end
	local ch = lp.Character
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	local animator = hum and hum:FindFirstChildOfClass("Animator")
	if not animator then return end
	local tr = caneFlipCache[animator]
	if not tr then
		local a = Instance.new("Animation")
		a.AnimationId = caneFlipInnerId
		local okL, loaded = pcall(function() return animator:LoadAnimation(a) end)
		a:Destroy()
		if not (okL and loaded) then return end
		tr = loaded
		caneFlipCache[animator] = tr
	end
	local window = math.max(catchAt - landAt, 0.1)
	local speed = math.clamp((CANE_FLIP.Stop - CANE_FLIP.Start) / window, 0.1, 20) -- segment stretched over exactly LandAt..CatchAt: touchdown hits the gun catch
	task.delay(remain, function()
		if destroyed or token ~= caneFlipToken then return end
		local tool = lp.Character and lp.Character:FindFirstChild("CandyCane")
		if not tool or (tonumber(tool:GetAttribute("CaneTier")) or 0) < 3 or tonumber(tool:GetAttribute("TwirlAt")) ~= tw then return end
		if not tr or not animator.Parent then return end
		pcall(function()
			tr.Looped = false
			tr.Priority = Enum.AnimationPriority.Action3
			tr:Play(0.06, 1, speed)
			tr.TimePosition = CANE_FLIP.Start
		end)
		task.delay(window + 0.08, function() pcall(function() if tr.IsPlaying then tr:Stop(0.12) end end) end)
	end)
end

-- event-driven (not timeline-scheduled, so it cannot drift from the visuals): fired from onCaneMuzzle when the actual V3Sink/V3Rise bursts spawn during an inspect (a V3Rise outside an inspect is the T-dash burst: mute the default dash sound and play the slide asset instead)
local caneSlideSound

-- passive sync (like the fork's): detect another script user's cane by its replicated bursts/attributes and play their FX locally at their cane
caneToolNear = function(pos, maxDist)
	local best, bestD
	for _, p in ipairs(Players:GetPlayers()) do
		local ch = p.Character
		local t = ch and ch:FindFirstChild("CandyCane")
		if t and (tonumber(t:GetAttribute("CaneTier")) or 0) >= 3 then
			local anchor = t:FindFirstChild("Handle") or (ch and ch:FindFirstChild("HumanoidRootPart"))
			if anchor then
				local d = (anchor.Position - pos).Magnitude
				if (not maxDist or d <= maxDist) and (not bestD or d < bestD) then best, bestD = t, d end
			end
		end
	end
	return best
end

local function caneInspectBurstSound(kind, pos)
	-- a burst only counts for a cane within 25 studs of it; falling back to MY cane made every far dash play the slide sound on my own cane (loud from anywhere)
	local tool
	if pos then tool = caneToolNear(pos, 25) else tool = lp.Character and lp.Character:FindFirstChild("CandyCane") end
	if not tool or (tonumber(tool:GetAttribute("CaneTier")) or 0) < 3 then return end
	local tw = tonumber(tool:GetAttribute("TwirlAt"))
	local inspectAge = tw and (Workspace:GetServerTimeNow() - tw) or 999
	if kind == "rise" and inspectAge > caneInspectTimes.Seconds then
		if caneSlideSound then caneSlideSound(tool) end
		return
	end
	if inspectAge > caneInspectTimes.Seconds then return end
	if kind == "sink" then
		caneBeatSound(tool, "rbxassetid://73476685787770", 0.8, 0.9, 0.8)
		caneBeatSound(tool, "rbxassetid://5540424854", 0.3, 1.3, 0.9)
		caneBeatSound(tool, "rbxassetid://120052762591633", 0.7, 1.0, 1.2) -- ice-appear sound, synced to the sink burst / ice ring appearing at landing
	elseif kind == "rise" then
		caneBeatSound(tool, "rbxassetid://81348956678463", 1.2, 1.0, 0.9) -- gun-appear sound, synced to the V3Rise burst as the guns rise into view (1.0s asset trimmed to ~0.9s)
		local topDelay = math.max(0.1, caneInspectTimes.TopAt - caneInspectTimes.RiseAt)
		task.delay(topDelay, function() caneBeatSound(tool, "rbxassetid://138323438407619", 0.85, 1.5, 0.5) end)
		task.delay(topDelay + 0.12, function() caneBeatSound(tool, "rbxassetid://138323438407619", 0.7, 1.9, 0.4) end)
		local catchDelay = math.max(topDelay, caneInspectTimes.CatchAt - caneInspectTimes.RiseAt)
		task.delay(catchDelay, function() caneBeatSound(tool, "rbxassetid://75771404463835", 7.0, 1.0, 0.65) end) -- gun-spin sound alone, loud (0.64s asset, spans the whole twirl; the framing pops were removed -- they read as bottle taps)
	end
end

-- ice slide sound: the T-dash slide (cane Dash.Key=T), triggered by the PistolDash LinearVelocity appearing on the HumanoidRootPart, the V3Hit spray bursts along the dash path, and the dash's own V3Rise burst (see caneInspectBurstSound). The game's default dash sound plays alongside it (mixed, not muted). rbxassetid://109189140522273 (3.57s, quiet asset so played loud at vol 2.2) played from 1.5s for ~0.9s over the 0.5s dash + recover, deduped to once per dash.
local caneLastSlideAt = -10
caneSlideSound = function(toolArg)
	local tool = toolArg -- explicit tool only: a nil tool used to fall back to MY cane, so a dasher without a tier-3 cane made my cane play the loud slide
	if not tool or (tonumber(tool:GetAttribute("CaneTier")) or 0) < 3 then return end
	local lpHrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
	local ownerHrp = tool.Parent and tool.Parent:FindFirstChild("HumanoidRootPart")
	if lpHrp and ownerHrp and (ownerHrp.Position - lpHrp.Position).Magnitude > 60 then return end -- far dash: no sound at all, and it must not use up the 1s dedupe window of a nearby dash
	local now = os.clock()
	if now - caneLastSlideAt < 1 then return end
	caneLastSlideAt = now
	if lpHrp and ownerHrp then -- only boost nearby dashes: far players' dash sounds must stay quiet
		for _, d in ipairs(Workspace:GetDescendants()) do -- boost the game's default dash sound (mixed under the slide asset)
			if d:IsA("Sound") and d.SoundId == "rbxassetid://9114157695" and d.IsPlaying then
				local spos = nil
				local anc = d.Parent
				while anc and anc ~= Workspace do
					if anc:IsA("BasePart") then spos = anc.Position break end
					anc = anc.Parent
				end
				if not spos or (spos - lpHrp.Position).Magnitude <= 60 then d.Volume = 1.6 d.MaxDistance = 60 end
			end
		end
	end
	caneBeatSound(tool, "rbxassetid://109189140522273", 2.2, 1.0, 0.9, 1.5) -- asset's real slide sound starts ~1.5s in (user-confirmed), so skip the early seconds
end

task.spawn(function()
	local wasDashing = setmetatable({}, { __mode = "k" })
	while not destroyed do
		for _, p in ipairs(Players:GetPlayers()) do
			local ch = p.Character
			local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
			local dash = hrp and hrp:FindFirstChild("PistolDash")
			if dash and not wasDashing[p] then caneSlideSound(ch and ch:FindFirstChild("CandyCane")) end
			wasDashing[p] = dash ~= nil
		end
		task.wait(0.05)
	end
end)

-- floating cane sound + cinematic: when the inspect starts, the cane copy lifts and floats at the hold position in front of the player; rbxassetid://93294174569068 (6.41s) trimmed to ~1.1s over the float/drop, and your own inspect gets the fork's InspectCamera cinematic (front low angle, slow push-in and drift, UI hidden, camera handed back at the end) for the inspect duration
task.spawn(function()
	local lastTwirlAt = setmetatable({}, { __mode = "k" })
	while not destroyed do
		for _, p in ipairs(Players:GetPlayers()) do
			local tool = p.Character and p.Character:FindFirstChild("CandyCane")
			if tool and tool:IsA("Tool") and (tonumber(tool:GetAttribute("CaneTier")) or 0) >= 3 then
				local tw = tonumber(tool:GetAttribute("TwirlAt"))
				if tw and tw ~= lastTwirlAt[p] then
					local fresh = Workspace:GetServerTimeNow() - tw < 1
					lastTwirlAt[p] = tw
					if fresh then
						caneBeatSound(tool, "rbxassetid://93294174569068", 0.8, 1.0, 1.1)
						if p == lp and env.InspectCamera and not (flight.IsFlying and flight.IsFlying()) then
							pcall(function() env.InspectCamera.Run(caneInspectTimes.Seconds + 0.5) end)
						end
						if p == lp then scheduleCaneFlip(tw) end -- backflip from LandAt (cane landing) to CatchAt on my Animator (replicates to other script users); the catch spin sound is synced separately via the V3Rise burst above
					end
				end
			end
		end
		task.wait(0.05)
	end
end)

local function caneShotAnim(cf)
	if destroyed then return end
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local side = 1
	local shooterChar, shooterDist = nil, math.huge
	for _, p in ipairs(Players:GetPlayers()) do -- shooter = character whose hand the muzzle is closest to (passive sync: works for other script users' shots too)
		local ch = p.Character
		if ch then
			local hR = ch:FindFirstChild("RightHand")
			local hL = ch:FindFirstChild("LeftHand")
			if hR and hL then
				local dR = (cf.Position - hR.Position).Magnitude
				local dL = (cf.Position - hL.Position).Magnitude
				local dmin = math.min(dR, dL)
				if dmin < shooterDist then shooterDist = dmin shooterChar = ch side = dL < dR and -1 or 1 end
			end
		end
	end
	local color = side > 0 and Color3.fromRGB(255, 120, 140) or Color3.fromRGB(69, 199, 110)
	caneLastShot = { pos = cf.Position, at = os.clock(), color = color, side = side }
	if shooterChar and shooterDist <= 5 then caneKick = { side = side, at = os.clock(), char = shooterChar } end
	if shooterChar then caneShotAt[shooterChar] = os.clock() end
	local p = Instance.new("Part")
	p.Name = "WP_CaneShotAnim"
	p.Shape = Enum.PartType.Block
	p.Size = Vector3.new(1.7, 0.22, 0.22)
	p.CFrame = cf
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = true, false, false, false, true
	p.Material = Enum.Material.Neon
	p.Color = color
	p.Transparency = 0.25
	p.CastShadow = false
	p.Parent = Workspace
	pcall(function()
		TweenService:Create(p, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CFrame = cf * CFrame.Angles(0, 0, side * 6.283), Transparency = 1 }):Play()
	end)
	Debris:AddItem(p, 0.35)
	if hrp and shooterChar == char then hrp.AssemblyLinearVelocity = hrp.AssemblyLinearVelocity - hrp.CFrame.LookVector * 2.2 end
	local cam = Workspace.CurrentCamera
	if cam and shooterChar == char and not caneFovBusy then
		caneFovBusy = true
		local base = cam.FieldOfView
		task.spawn(function()
			pcall(function() TweenService:Create(cam, TweenInfo.new(0.07), { FieldOfView = base + 5 }):Play() end)
			task.wait(0.09)
			pcall(function() TweenService:Create(cam, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { FieldOfView = base }):Play() end)
			task.wait(0.2)
			caneFovBusy = false
		end)
	end
end

-- firing-arm animation: while a kick is active, add a muzzle-climb offset to that side's shoulder joint Transform and flip/roll that side's SnowPistol model.
-- Applied on PreSimulation (fires after Stepped, before physics, regardless of connection order): the game re-poses the left arm absolutely every Stepped (liftArm Lerp to Angles(90deg)) and PivotTos the guns there, so any kick applied on Stepped/RenderStep gets erased before physics on the left side -- that is why the left gun never moved while the right did. PreSimulation lands after the game's writes and before the solver. The Base/Written cache (same pattern as the game's u82) stops any accumulation if a joint is not rewritten. Verified in probes: PreSimulation +X offset raises the left hand ~0.64 studs, Stepped/RenderStep offsets do not move it at all.
do
	local KICK_LEN = 0.38
	local function applyKick()
		local kick = caneKick
		if not kick then return end
		local age = os.clock() - kick.at
		if age > KICK_LEN then caneKick = nil return end
		local env = math.sin(math.pi * math.clamp(age / KICK_LEN, 0, 1))
		local char = kick.char
		if not char or char.Parent ~= Workspace then return end
		local side = kick.side
		local armName = side > 0 and "RightUpperArm" or "LeftUpperArm"
		local jointName = side > 0 and "RightShoulder" or "LeftShoulder"
		local arm = char:FindFirstChild(armName)
		local joint = arm and arm:FindFirstChild(jointName)
		if joint and (joint:IsA("AnimationConstraint") or joint:IsA("Motor6D")) then
			local cur = joint.Transform
			local base = cur
			local rec = caneJointCache[joint]
			if rec and (cur.Position - rec.written.Position).Magnitude < 0.0001 and (cur.LookVector - rec.written.LookVector).Magnitude < 0.0001 then base = rec.base end
			local written = base * CFrame.Angles(0.95 * env, 0, 0)
			joint.Transform = written
			caneJointCache[joint] = { base = base, written = written }
		end
		local folder = Workspace:FindFirstChild("CandyCaneV3Local")
		local gun = char == lp.Character and folder and folder:FindFirstChild(side > 0 and "SnowPistolRight" or "SnowPistolLeft")
		if gun then pcall(function() gun:PivotTo(gun:GetPivot() * CFrame.new(0, 0, 0.45 * env) * CFrame.Angles(0.7 * env, 0, side * 1.4 * env)) end) end
	end
	connect(RunService.PreSimulation, function()
		if not destroyed then applyKick() end
	end)
end

local cleanupOldCaneFx -- forward-declared: defined below, also called from the idle PreSimulation handler above it
-- Idle gun flourish: after 10s of inactivity (moving or shooting resets the timer and stops it at once; paused mid-inspect) with a tier-3 cane equipped, transformed and guns out, plays one 7s cycle, then rests 10s before repeating while still inactive.
-- Each gun in turn is tossed spinning into the air (1440deg over 1.0s at constant angular speed, 2.3-stud toss) and lands with a settle bounce. The whole body moves with it: arms raise the gun, waist twists/leans through inspect->throw->catch, neck tracks the gun, hips/knees crouch at the catch; a gentle sway remains between phases.
-- Phase sounds fire on cycle-time crossings: throw whoosh + spin asset (pitch 0.9, trimmed to end before the catch) at toss launch.
-- Applied on PreSimulation after the game's gun placement, so it resets cleanly each frame; also applies to other players' guns on this client (passive sync). Offsets use a Base/Written cache, are restored when the idle stops, and blend out over 0.35s instead of snapping back.
do
	local idleCache = setmetatable({}, { __mode = "k" })
	local idlePrev = setmetatable({}, { __mode = "k" }) -- gun model -> last cycle time, for phase-crossing sounds
	local function idleOffset(joint, off)
		local cur = joint.Transform
		local base = cur
		local rec = idleCache[joint]
		if rec and (cur.Position - rec.w.Position).Magnitude < 0.0001 and (cur.LookVector - rec.w.LookVector).Magnitude < 0.0001 then base = rec.b end
		local w = base * off
		joint.Transform = w
		idleCache[joint] = { b = base, w = w }
	end
	local function idleRestore(joint)
		local rec = joint and idleCache[joint]
		if rec then idleCache[joint] = nil pcall(function() joint.Transform = rec.b end) end
	end
	local function idleJoint(j)
		return j and (j:IsA("AnimationConstraint") or j:IsA("Motor6D"))
	end
	local idleLastActive = setmetatable({}, { __mode = "k" })
	local idleFadeStart = setmetatable({}, { __mode = "k" }) -- character -> os.clock() when the idle stopped; offsets blend out over 0.35s instead of snapping back
	local idleWasActive = setmetatable({}, { __mode = "k" })
	local idleCycleStart = setmetatable({}, { __mode = "k" }) -- character -> os.clock() when the current flourish cycle began (7s play, then 10s rest, repeating while inactive)
	connect(RunService.PreSimulation, function()
		if destroyed then return end
		for _, p in ipairs(Players:GetPlayers()) do -- cheap pop-only sweep (full cleanup runs on Heartbeat): stacked copies' catch pops are parented to the cane Handle
			local h = p.Character and p.Character:FindFirstChild("CandyCane") and p.Character.CandyCane:FindFirstChild("Handle")
			if h then
				for _, d in ipairs(h:GetChildren()) do
					if d:IsA("Sound") and d.SoundId == "rbxassetid://9119923655" then d:Destroy() end
				end
			end
		end
		local t = os.clock()
		local folder = Workspace:FindFirstChild("CandyCaneV3Local")
		for _, p in ipairs(Players:GetPlayers()) do
			local ch = p.Character
			local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
			local tool = ch and ch:FindFirstChild("CandyCane")
			local tw = tool and tonumber(tool:GetAttribute("TwirlAt"))
			local inspecting = tw and (Workspace:GetServerTimeNow() - tw) <= caneInspectTimes.Seconds
			local active = hrp and tool and (tonumber(tool:GetAttribute("CaneTier")) or 0) >= 3 and tool:GetAttribute("Transformed") == true and tool:GetAttribute("GunsOut") == true and not inspecting
			local torso = ch and ch:FindFirstChild("UpperTorso")
			local waist = torso and torso:FindFirstChild("Waist")
			local headPart = ch and ch:FindFirstChild("Head")
			local neck = headPart and headPart:FindFirstChild("Neck")
			local armR = ch and ch:FindFirstChild("RightUpperArm")
			local armL = ch and ch:FindFirstChild("LeftUpperArm")
			local foreR = ch and ch:FindFirstChild("RightLowerArm")
			local foreL = ch and ch:FindFirstChild("LeftLowerArm")
			local legR = ch and ch:FindFirstChild("RightUpperLeg")
			local legL = ch and ch:FindFirstChild("LeftUpperLeg")
			local shinR = ch and ch:FindFirstChild("RightLowerLeg")
			local shinL = ch and ch:FindFirstChild("LeftLowerLeg")
			local shR = armR and armR:FindFirstChild("RightShoulder")
			local shL = armL and armL:FindFirstChild("LeftShoulder")
			local elR = foreR and foreR:FindFirstChild("RightElbow")
			local elL = foreL and foreL:FindFirstChild("LeftElbow")
			local hipR = legR and legR:FindFirstChild("RightHip")
			local hipL = legL and legL:FindFirstChild("LeftHip")
			local kneeR = shinR and shinR:FindFirstChild("RightKnee")
			local kneeL = shinL and shinL:FindFirstChild("LeftKnee")
			local cycNow, resting = nil, false
			if active then
				local hum = ch:FindFirstChildOfClass("Humanoid")
				if (hrp.AssemblyLinearVelocity.Magnitude > 3) or (hum and hum.MoveDirection.Magnitude > 0.1) then idleLastActive[ch] = t end
				if idleLastActive[ch] == nil and caneShotAt[ch] == nil then idleLastActive[ch] = t end
				local lastAct = math.max(idleLastActive[ch] or -999, caneShotAt[ch] or -999)
				active = (t - lastAct) >= 10
				if active then
					if not idleCycleStart[ch] then idleCycleStart[ch] = t end
					cycNow = (t - idleCycleStart[ch]) % 17
					if cycNow >= 7 then active = false resting = true end
				else
					idleCycleStart[ch] = nil
				end
			end
			if idleWasActive[ch] and not active and not idleFadeStart[ch] then idleFadeStart[ch] = t end
			idleWasActive[ch] = active
			local envMul, fading = 1, false
			if not active and idleFadeStart[ch] then
				local fe = (t - idleFadeStart[ch]) / 0.35
				if fe >= 1 then idleFadeStart[ch] = nil else envMul = 1 - fe fading = true end
			end
			local ctBase = cycNow or (fading and idleCycleStart[ch] and ((t - idleCycleStart[ch]) % 17)) or 0
			if not active and not fading then
				if not resting then idleCycleStart[ch] = nil end
				if waist then idleRestore(waist) end
				if neck then idleRestore(neck) end
				if shR then idleRestore(shR) end
				if shL then idleRestore(shL) end
				if elR then idleRestore(elR) end
				if elL then idleRestore(elL) end
				if hipR then idleRestore(hipR) end
				if hipL then idleRestore(hipL) end
				if kneeR then idleRestore(kneeR) end
				if kneeL then idleRestore(kneeL) end
			else
				if folder then
					for _, g in ipairs(folder:GetChildren()) do
						if g:IsA("Model") then
							local pivot = g:GetPivot()
							if (pivot.Position - hrp.Position).Magnitude < 14 then
								local isRight = string.find(g.Name, "Right") ~= nil
								local ct = (ctBase + (isRight and 0 or 3.5)) % 7
								local prevCt = idlePrev[g]
								idlePrev[g] = ct
								if prevCt ~= nil and active then
									local function crossed(thr)
										if ct >= prevCt then return prevCt < thr and ct >= thr and (ct - prevCt) < 0.5 end
										return false
									end
									if crossed(1.0) then
										caneBeatSound(tool, "rbxassetid://9114157695", 0.8, 1.15, 0.45)
										caneBeatSound(tool, "rbxassetid://75771404463835", 3.0, 0.9, 0.8, 0) -- throwing spin sound, ends before the catch (no catch sound)
									end
								end
								local y, roll, pitch, yaw = math.sin(t * 2) * 0.05, 0, 0, 0
								if ct < 1 then
									roll = 0 -- inspect phase: no roll
									pitch = math.sin(ct * math.pi) * 0.7
									yaw = math.sin(ct * math.pi) * 0.8 -- inspect: turn the gun sideways in the raised hand
									y = y + math.sin(ct * math.pi) * 0.25
								elseif ct < 2.0 then
									local u = (ct - 1) / 1.0
									y = y + math.sin(u * math.pi) * 2.3
									roll = 6.283 + u * 25.133
									pitch = math.sin(u * math.pi) * 0.5
								elseif ct < 2.6 then
									local u = (ct - 2.0) / 0.6
									y = y + math.abs(math.sin(u * 9)) * (1 - u) * 0.12
								end
								pcall(function() g:PivotTo(pivot * CFrame.new(0, y * envMul, 0) * CFrame.Angles(pitch * envMul, (math.sin(t * 1.2) * 0.12 + yaw) * envMul, roll * envMul)) end)
							end
						end
					end
				end
				-- whole-body flourish pose: inspect = lean in, raise gun, head down at it; throw = twist,
				-- lean back, throwing arm extends up tracking the spin; catch = crouch absorb (waist dip + knees)
				local cyclePos = ctBase % 7
				local bodySide = cyclePos < 3.5 and 1 or -1
				local bodyCt = cyclePos < 3.5 and cyclePos or cyclePos - 3.5
				local inspectEnv, throwEnv, catchEnv, throwRaise = 0, 0, 0, 0
				local shThrowPitch, elThrowPitch, shOtherPitch, elOtherPitch = 0, 0, 0, 0
				if bodyCt < 1 then
					local r = math.sin(math.min(bodyCt / 0.5, 1) * math.pi * 0.5)
					inspectEnv = math.sin(bodyCt * math.pi)
					shThrowPitch = 0.6 * r
					elThrowPitch = 0.7 * r
					shOtherPitch = 0.25 * r
					elOtherPitch = 0.35 * r
				elseif bodyCt < 2.0 then
					local u = bodyCt - 1
					throwEnv = math.sin(u * math.pi)
					throwRaise = math.sin(u * math.pi * 0.5)
					shThrowPitch = 0.6 + 0.5 * throwRaise
					elThrowPitch = 0.7 - 0.55 * throwRaise
					shOtherPitch = 0.25 - 0.45 * throwRaise
					elOtherPitch = 0.35 + 0.1 * throwRaise
				elseif bodyCt < 2.6 then
					local u = (bodyCt - 2.0) / 0.6
					catchEnv = math.sin(u * math.pi)
					throwRaise = 1 - u
					shThrowPitch = 1.1 * (1 - u)
					elThrowPitch = 0.15 * (1 - u) + 0.45 * catchEnv
					shOtherPitch = -0.2 * (1 - u) + 0.15 * catchEnv
					elOtherPitch = 0.45 * (1 - u) + 0.25 * catchEnv
				end
				local shThrow = bodySide > 0 and shR or shL
				local elThrow = bodySide > 0 and elR or elL
				local shOther = bodySide > 0 and shL or shR
				local elOther = bodySide > 0 and elL or elR
				if idleJoint(waist) then
					idleOffset(waist, CFrame.new(0, -0.08 * catchEnv * envMul, 0) * CFrame.Angles(
						(math.sin(t * 1.4) * 0.06 + 0.25 * inspectEnv - 0.15 * throwEnv + 0.20 * catchEnv) * envMul,
						(math.sin(t * 0.9) * 0.16 + bodySide * (0.20 * inspectEnv + 0.30 * throwEnv)) * envMul,
						(math.sin(t * 1.1) * 0.05 + bodySide * 0.08 * throwEnv) * envMul))
				end
				if idleJoint(neck) then
					idleOffset(neck, CFrame.Angles((0.35 * inspectEnv - 0.40 * throwEnv + 0.30 * catchEnv) * envMul, bodySide * (0.20 * inspectEnv + 0.30 * throwRaise) * envMul, 0))
				end
				if idleJoint(shThrow) then
					idleOffset(shThrow, CFrame.Angles(shThrowPitch * envMul, 0, 0))
				end
				if idleJoint(elThrow) then
					idleOffset(elThrow, CFrame.Angles(elThrowPitch * envMul, 0, 0))
				end
				if idleJoint(shOther) then
					idleOffset(shOther, CFrame.Angles(shOtherPitch * envMul, 0, 0))
				end
				if idleJoint(elOther) then
					idleOffset(elOther, CFrame.Angles(elOtherPitch * envMul, 0, 0))
				end
				if idleJoint(hipR) then idleOffset(hipR, CFrame.Angles(0.12 * catchEnv * envMul, 0, 0)) end
				if idleJoint(hipL) then idleOffset(hipL, CFrame.Angles(0.12 * catchEnv * envMul, 0, 0)) end
				if idleJoint(kneeR) then idleOffset(kneeR, CFrame.Angles(-0.18 * catchEnv * envMul, 0, 0)) end
				if idleJoint(kneeL) then idleOffset(kneeL, CFrame.Angles(-0.18 * catchEnv * envMul, 0, 0)) end
			end
		end
	end)
end

local function caneTracer(toPos)
	local last = caneLastShot
	if not last or os.clock() - last.at > 1.2 then return end
	caneLastShot = nil
	local len = (toPos - last.pos).Magnitude
	if len < 1 then return end
	local p = Instance.new("Part")
	p.Name = "WP_CaneTracer"
	p.Shape = Enum.PartType.Block
	p.Size = Vector3.new(0.14, 0.14, len)
	p.CFrame = CFrame.lookAt((last.pos + toPos) / 2, toPos)
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = true, false, false, false, true
	p.Material = Enum.Material.Neon
	p.Color = last.color
	p.Transparency = 0.3
	p.CastShadow = false
	p.Parent = Workspace
	pcall(function()
		TweenService:Create(p, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1 }):Play()
	end)
	Debris:AddItem(p, 0.3)
	canePinkBurst(CFrame.new(toPos), "CandyGun", "HitBlaster", 3, last.side)
end

-- sweep leftover hosts from older stacked copies of this script (executing the file twice stacks copies; only the newest is reachable via WeaponPreview.Destroy, older ones keep spawning their FX until the client restarts)
cleanupOldCaneFx = function()
	for _, c in ipairs(Workspace:GetChildren()) do
		if c.Name == "WP_CaneDust" or c.Name == "WP_CaneShotFx" then c:Destroy()
		elseif c.Name == "WP_CanePinkSnd" and #c:GetChildren() == 0 then c:Destroy()
		elseif c.Name == "WP_CanePinkBurst" then
			for _, d in ipairs(c:GetDescendants()) do
				local bad = d.Name == "Shockwave" or d.Name == "blue star 1"
				if not bad and d.Name == "Star" and d:IsA("ParticleEmitter") then
					local mx = 0
					for _, kp in ipairs(d.Size.Keypoints) do mx = math.max(mx, kp.Value + kp.Envelope) end
					bad = mx > 1.0 -- full-size stars are stacked-copy flares; our current little stars are shrunk to 35% (max ~0.62) and survive
				end
				if bad then c:Destroy() break end
			end
		end
	end
	for _, p in ipairs(Players:GetPlayers()) do -- pop sounds (9119923655) exist nowhere in the current file; any on a cane Handle come from stacked older copies
		local tool = p.Character and p.Character:FindFirstChild("CandyCane")
		local handle = tool and tool:FindFirstChild("Handle")
		if handle then
			for _, d in ipairs(handle:GetChildren()) do
				if d:IsA("Sound") and d.SoundId == "rbxassetid://9119923655" then d:Destroy() end
			end
		end
	end
end

connect(RunService.Heartbeat, cleanupOldCaneFx)

local function onCaneMuzzle(inst)
	if destroyed or not inst or not inst:IsA("BasePart") or inst.Name ~= "BurstVfx" then return end
	local kind = nil
	for _, d in ipairs(inst:GetDescendants()) do
		if d.Name == "V3Sink" then caneInspectBurstSound("sink", inst.CFrame.Position) return
		elseif d.Name == "V3Rise" then caneInspectBurstSound("rise", inst.CFrame.Position) return
		elseif d.Name == "V3Hit" then caneSlideSound(caneToolNear(inst.CFrame.Position, 25)) return
		elseif d.Name == "V3BlasterMuzzle" or d.Name == "V3Muzzle" then kind = "muzzle" break
		elseif d.Name == "HitBlaster" then kind = "impact"
		elseif (d.Name == "HitPistol" or d.Name == "Blast") and kind ~= "impact" then kind = "impactExtra" end
	end
	cleanupOldCaneFx()
	if kind == "muzzle" then
		caneStripBurst(inst, false)
		muteCaneLaunch()
		playCaneShot(inst.CFrame)
		caneShotAnim(inst.CFrame)
	elseif kind == "impact" then
		local impactSide = caneLastShot and os.clock() - caneLastShot.at <= 1.2 and caneLastShot.side or 1
		caneStripBurst(inst, true, impactSide)
		canePinkSound(inst.CFrame, 2.0)
		caneCandyFlare(inst.CFrame, impactSide)
		caneChromaStars(inst.CFrame, impactSide)
		caneTracer(inst.CFrame.Position)
	elseif kind == "impactExtra" then
		-- HitPistol impacts + Blast explosions: left gun only, recolor only (no strip/sound/flare/tracer changes); right gun stays vanilla
		local impactSide = caneLastShot and os.clock() - caneLastShot.at <= 1.2 and caneLastShot.side or 1
		if impactSide < 0 then
			for _, d in ipairs(inst:GetDescendants()) do
				if d:IsA("ParticleEmitter") then
					if d.Parent and d.Parent.Name == "Blast" then caneSwapBlastColor(d) elseif caneIsPink(d) then caneSwapColor(d, true) elseif caneColorIsGreen(d) then caneSwapColor(d, false) end
				end
			end
		end
		for _, d in ipairs(inst:GetDescendants()) do -- HitPistol shockwave circle: same bigger/longer ripple as HitBlaster (both guns)
			if d:IsA("ParticleEmitter") and d.Name == "Shockwave" and d.Parent and d.Parent.Name == "HitPistol" then
				d.Lifetime = NumberRange.new(d.Lifetime.Min * 4, d.Lifetime.Max * 4)
				d.Brightness = 12
			end
		end
		caneChromaStars(inst.CFrame, impactSide)
	end
end

local function watchShootSound()
	local f = Workspace:FindFirstChild("Projectiles")
	if f and f ~= caneSndProjFolder then
		caneSndProjFolder = f
		connect(f.ChildAdded, onCaneMuzzle)
	end
	local att = Workspace.Terrain:FindFirstChild("Attachment")
	if att and att ~= caneSndTerrainAtt then
		caneSndTerrainAtt = att
		connect(att.ChildAdded, function(c) -- the game's launch sound lands here; silence it before/just as it plays
			if c:IsA("Sound") and c.SoundId == CANE_LAUNCH_ID then c.Volume = 0 c:Stop() end
		end)
	end
end

watchShootSound()

-- ===== Top1Bat swing animation (replicated to everyone; FX/SFX later = script users only) =====
-- When the real Top1Bat swings, the stock swing pose is replaced by emote 75981039646929, tuned below.
-- Measured live (2026-12-21, R15): the supplied id is an emote wrapper -- LoadAnimation(wrapper) gives
-- Length 0 and plays nothing; game:GetObjects(wrapper) resolves the playable inner AnimationId (fallback
-- literal below, re-resolved here at load). The inner clip is 4.00s, looped, with NO "Hit" marker.
-- Stock Top1Bat swing (Tool.Animation 76610074501575): 0.40s, Action2, "Hit" marker at TimePosition 0.25
-- (~0.19s after the press); MeleeWeapon's Activated handler fires RunawaySwing, plays it, and locks 0.5s.
-- SPEED TUNING: whip segment Start..Stop below is 0.80 clip-seconds; at Speed 2.0 it lasts 0.40s real time
-- = the stock Length. Clip contact (~1.20, hand-velocity peak 1.0..1.45) lands (1.20-Start)/Speed ~= 0.18s
-- after the press ~= the stock Hit elapsed, so the visible contact matches the game's hit moment, and the
-- 0.5s cooldown (unchanged) leaves the same 0.1s recovery gap as stock. Live-tune via
-- getgenv().WeaponPreview.Flight.BatSwing (Start/Stop/Speed/FadeIn/FadeOut/Priority).
-- REPLICATION: the new track is played on YOUR OWN Animator, so the server replicates it to every player,
-- script user or not -- that is how stock swings (and this script's fork inspect/flight poses) already show
-- to everyone. The stock track is NOT stopped: it is dropped to weight 0.001 (invisible) the instant it
-- starts, which keeps its "Hit" marker firing onSwingHit (worker-wake / boss / runaway logic unchanged).
-- FX/SFX (later, script-users only): effects and sounds do NOT replicate through the Animator, so they must
-- be recreated locally on each script user's client. The hooks are ready: local swings stamp
-- BatSwing.LastSwingAt, and the remote watcher below stamps BatSwing.LastRemoteSwing[player] when this
-- inner track replicates onto another player (only script users ever produce that track). Add the FX/SFX
-- spawns at those two stamps; nothing spawns any FX/SFX yet, and the stock Swing sound is left untouched.
-- DEFAULT STANDING IDLE (stance layer, re-enabled) + RANDOM IDLE: bundle 31261514737780
-- "Sword Animation Pack" (AssetService:GetBundleDetailsAsync -> IdleAnimation item -> R15Anim folder;
-- fallback inner literal below measured live). Its Animation1 "Swordsman Idle" (2.00s authored loop,
-- upright, sword hand held up/out, poses match at loop ends) is the default while "just standing"
-- (real Top1Bat held, grounded (FloorMaterial ~= Air, Running/Landed state), no move input, near-zero
-- horizontal velocity, no swing in progress/recovery): the watcher loops the full clip segment
-- [StanceLoopStart, StanceLoopStop]. (The bundle's Animation2 "Swordsman Special Idle" 6s sequence is
-- NOT used.) The kneel clip 124086078507690 (inner 9.96s looped static kneel) plays
-- RANDOMLY on top: a countdown in [IdleMinDelay, IdleMaxDelay] seconds of standing runs, on expiry the
-- stance fades out and the kneel loops for a random hold in [IdleMinHold, IdleMaxHold], then fades back
-- to the stance with a fresh countdown. Moving, jumping, unequipping or swinging cancels both instantly
-- (and resets the countdown). All on your own Animator -- everyone sees them, like the swing. Knobs on BatSwing.
-- LOCO (Top1Bat only): bundle 153765526151 "Heavy Sword Animation Pack" (via AssetService
-- :GetBundleDetailsAsync, re-resolved at load; fallback inner ids below measured live -- Walk 1.00s /
-- Run 0.92s / Jump 0.667s / Fall 0.667s / Climb 2.00s, all authored looped Action). Only Walk/Run/Climb/
-- Jump/Fall are used (bundle Idle/Swim deliberately ignored). While the real Top1Bat is held: grounded +
-- moving blends Walk<->Run by horizontal speed (speed-scaled by LocoWalkRefSpeed/LocoRunRefSpeed),
-- Jumping plays Jump, Freefall plays Fall, Climbing plays Climb (speed by |vy|/LocoClimbRefSpeed). All
-- on your own Animator at LocoPriority (above default Animate locomotion), so everyone sees them; swings
-- stop them instantly and unequipping Top1Bat restores the stock Animate locomotion.
-- GRIP (bat vs head): the Heavy Sword clips raise the sword hand beside the head; at the authored grip
-- the 4.1-stud bat shaft passed through the head box in stance/walk/run/jump/fall/climb on a dummy
-- (kneel cleared). GripMainOffset (rotZ-45 + Tx0.4, post-multiplied on the grip weld C0) clears all of
-- those (dummy worst-case +0.28..+0.49 outside the head box; Swing still grazes head briefly either
-- way); GripKneelOffset is identity because the kneel pose clears at authored grip. Avatar-dependent:
-- narrower torso = hand closer to head = worse piercing -- tune BatSwing.Grip*Offset CFrames live.
-- Authored grip is restored on Destroy.
-- GOLD SHINE (script users only, NEVER replicated): golden overlay clones of the bat parts (Foil gold,
-- shimmering transparency) + a gold PointLight + BlinkSpark sparkles with periodic glint bursts, all
-- created locally on each script user's client (star sparkles from the CrownStars template retinted
-- gold -- NOT BlinkSpark, whose sprite is a lightning bolt). Your own real Top1Bat gets it whenever held; another
-- player gets it on their Top1Bat only after this client sees one of this script's replicated tracks on
-- them (default idle / loco / swing / kneel inners -- a vanilla swing never produces those), so
-- non-script players never see it and your bat's real Color/Material are never touched (client-created
-- clones do not replicate). Knobs: BatSwing.Gold*.
local BatSwing = {
	ToolName = "Top1Bat",
	WrapperId = "75981039646929", -- supplied emote asset id
	InnerId = "99194621595763", -- playable inner AnimationId (GetObjects(wrapper).AnimationId), re-resolved at load
	OrigSwingId = "76610074501575", -- Top1Bat's stock Tool.Animation (its Hit marker/cooldown stay with the game)
	Start = 0.85, -- whip segment of the 4.00s inner clip: hand velocity <3 studs/s before 0.85, peaks 1.0..1.45, settles by ~1.65
	Stop = 1.65,
	Speed = 2.0, -- (Stop-Start)/Speed = 0.40s = stock swing Length (see tuning note above)
	FadeIn = 0.05,
	FadeOut = 0.10,
	Priority = Enum.AnimationPriority.Action2, -- stock swing's authored priority
	StanceWrapperId = "31261514737780", -- Sword Animation Pack bundle id (its IdleAnimation item supplies the default standing idle)
	StanceInnerId = "137746879738843", -- playable inner AnimationId (bundle Idle item Animation1 "Swordsman Idle"), re-resolved at load
	StanceSpeed = 1,
	StanceFadeIn = 0.25,
	StanceFadeOut = 0.15,
	StancePriority = Enum.AnimationPriority.Action2,
	StanceLoopStart = 0, -- full 2.00s Swordsman Idle clip (poses match at loop ends, seamless)
	StanceLoopStop = 1.9, -- watcher loops TimePosition back to StanceLoopStart here
	StanceResolved = false,
	StanceEnabled = true, -- default standing idle layer on (was the removed 118358952881306 stance; set false for stock idle)
	GripAuthoredC0 = CFrame.new(-0.090, -0.222, -0.016) * CFrame.Angles(-math.pi / 2, 0, 0), -- measured authored RightGrip C0 (capture validation: a captured C0 far from this was already rewritten, trust this instead)
	GripMainOffset = CFrame.new(), -- REVERTED to authored grip (offset bat looked wrong in-hand); Angles(0,0,rad(-45))*CFrame.new(0.4,0,0) was the head-clearance offset
	GripKneelOffset = CFrame.new(), -- identity: authored grip
	GripSwingOffset = CFrame.new(), -- identity: authored grip (reverted)
	GoldEnabled = true,
	GoldColor = Color3.fromRGB(255, 183, 24),
	GoldTransparency = 0.5, -- overlay clone transparency baseline (shimmer swings +-GoldShimmer around it; lower = more solid shiny gold)
	GoldShimmer = 0.08,
	GoldSparkleRate = 2,
	GoldBurst = 3, -- particles per periodic glint
	GoldReflectance = 0.3,
	GoldLightRange = 6,
	GoldLightBrightness = 0.35,
	LocoBundleId = "153765526151", -- Heavy Sword Animation Pack (Walk/Run/Jump/Fall/Climb only; Idle/Swim ignored)
	LocoIds = { Walk = "106444485147891", Run = "92497014011625", Jump = "76710259819467", Fall = "89591221590550", Climb = "89627916397767" }, -- playable inners, re-resolved from the bundle at load
	LocoItems = { Walk = "81475764284764", Run = "108967948123867", Jump = "104045264415449", Fall = "102096211470705", Climb = "76054266483347" }, -- bundle catalog items (fallback)
	LocoPriority = Enum.AnimationPriority.Action2,
	LocoFadeIn = 0.12,
	LocoFadeOut = 0.12,
	LocoMoveSpeed = 1.5, -- grounded horizontal speed above this counts as moving (Walk/Run instead of stance)
	LocoWalkMaxSpeed = 8, -- at/below: Walk; blend Walk->Run across LocoWalkMaxSpeed..LocoRunFullSpeed
	LocoRunFullSpeed = 16,
	LocoWalkRefSpeed = 8, -- Walk playback speed = horizSpeed / this (clamped 0.4..2.5)
	LocoRunRefSpeed = 16, -- Run playback speed = horizSpeed / this (clamped 0.4..2.5)
	LocoClimbRefSpeed = 8, -- Climb playback speed = |verticalSpeed| / this (clamped 0.4..2.5)
	LocoResolved = false,
	IdleWrapperId = "124086078507690", -- supplied random-kneel-idle emote asset id
	IdleInnerId = "108313166344264", -- playable inner AnimationId (GetObjects(wrapper).AnimationId), re-resolved at load
	IdleSpeed = 1,
	IdleFadeIn = 0.25, -- blend down into the kneel pose from the default idle
	IdleFadeOut = 0.15, -- blend back to locomotion on move/jump/unequip
	IdlePriority = Enum.AnimationPriority.Action2,
	IdleMoveSpeed = 1.5, -- studs/s horizontal velocity above this counts as not standing still
	IdleMinDelay = 10, -- random seconds of standing still before the idle plays (next trigger: IdleMinDelay..IdleMaxDelay)
	IdleMaxDelay = 25,
	IdleMinHold = 6, -- random seconds the idle keeps playing once triggered (looped)
	IdleMaxHold = 12,
	IdleResolved = false,
	InnerResolved = false,
	LastSwingAt = 0, -- os.clock() of the last local swing (future local FX/SFX hook)
	LastRemoteSwing = setmetatable({}, { __mode = "k" }), -- Player -> os.clock() (future script-users-only FX/SFX hook)
	-- runaway fling (local, script users only): a bat Hit-marker box hit on an IsRunaway ClientNPCs model (the game's own check in MeleeWeapon.onSwingHit); these knobs are SHARED with VIPPan (PanSwing below)
	FlingEnabled = true,
	FlingHitSoundId = "rbxassetid://122606974402688", -- bonk on connect (0.47s, measured live)
	FlingHitSoundVolume = 1,
	FlingMuteStockHit = true, -- stop the bat's stock Hit sound (MeleeWeapon.playHitFeedback) on a runaway connect, so only the bonk above plays; worker/boss hits keep it
	FlingSpeed = 95, -- horizontal launch speed, studs/s (far + silly; airtime ~1s at FlingGravity -> ~90 studs)
	FlingUp = 54, -- vertical launch speed, studs/s
	FlingGravity = 118, -- ballistic gravity while flung, studs/s^2 (below Workspace.Gravity 196.2 for a floatier, farther arc)
	FlingSpin = 540, -- tumble, degrees/s about the side axis at launch
	FlingMaxTime = 1.8, -- airborne cap before settling in place (no ground found)
	FlingSettleTime = 0.5, -- lying-still hold after landing/bounce, before returning
	FlingReturnTime = 0.5, -- blend back onto the server route after settling (original model only)
	FlingGhostOnDestroy = true, -- if the server despawns the runaway mid-flight (caught), a local ghost clone finishes the arc and fades
	FlingStats = { hits = 0, ghosts = 0, returns = 0 },
}
flight.BatSwing = BatSwing -- also reachable as getgenv().WeaponPreview.Flight.BatSwing
-- VIPPan runaway fling (script users only): same far fling + ragdoll tumble as Top1Bat, in BOTH forms -- but the
-- pan's DEFAULT sound is left exactly alone on the swinger's side: no bonk is added there and the stock
-- Handle.Hit clang is never muted (unlike the bat). Other script users replaying the fling DO hear pan's own
-- clang at the NPC (host follows it, FlingRemoteSound) -- the game's clang only plays on the swinger's client.
-- Measured live: VIPPan's Tool.Animation is the same stock swing asset as Top1Bat's (76610074501575, "Hit" marker
-- at 0.233s, verified from its KeyframeSequence), MeleeWeapon loads it and connects onSwingHit for every melee tool
-- (box 8x6x10 at HRP*CFrame.new(0,0,-4), IsRunaway in ClientNPCs), and Transformed only changes walk speed
-- (equippedWalkSpeed 22 -> transformedWalkSpeed 26) -- swing/marker/box are identical Transformed or not, so one
-- handler below covers both forms (it only reads Transformed for stats). The fling engine, speed knobs and
-- BatSwing.FlingStats live with the bat (shared): launch still requires BatSwing.FlingEnabled. This table only adds
-- pan gates/stats; set PanSwing.FlingEnabled=false to turn the pan fling off alone.
local PanSwing = {
	ToolName = "VIPPan",
	OrigSwingId = "76610074501575", -- VIPPan's stock Tool.Animation (same asset Top1Bat uses)
	HitAt = 0.233, -- "Hit" marker time in that clip (0.2333 from the KeyframeSequence; used by the remote watcher)
	CatchWait = 0.6, -- remote watcher: seconds to wait for the game's catch (IsRunaway -> false) after a replicated swing
	FlingEnabled = true, -- pan gate (launch also checks BatSwing.FlingEnabled)
	FlingSilent = true, -- LOCAL pan launches add NO sound (no bonk/bounce thud) and never mute the stock pan Hit; set false to use the bat bonk locally too
	FlingRemoteSound = true, -- OTHER script users replaying a pan fling hear pan's OWN clang at the NPC (sound host follows it, both forms -- same Handle.Hit); swinger side stays silent/untouched
	FlingHitSoundId = "rbxassetid://122799994528543", -- VIPPan stock Handle.Hit (measured on template: vol .5, min10/max10000); fallback when the swinger's actual Hit sound isn't readable on this client
	FlingHitSoundVolume = 1, -- replay clang volume (stock .5 at inverse falloff is near-silent at fling-watch distance)
	FlingHitSoundRange = 160, -- replay clang RollOffMaxDistance (same NPC-host pattern as the bat bonk)
	LastSwingAt = 0, -- os.clock() of the last local VIPPan swing seen by the pan watcher
	FlingStats = { swings = 0, markerHits = 0, hits = 0, transformedHits = 0, untransformedHits = 0 }, -- hits = swings whose marker launched >=1 runaway
	RemoteFlingStats = { swings = 0, launches = 0, caught = 0 },
}
flight.PanSwing = PanSwing -- also reachable as getgenv().WeaponPreview.Flight.PanSwing
local batTracks = setmetatable({}, { __mode = "k" }) -- Animator -> { track, token, watched }
local function batRecFor(animator)
	local r = batTracks[animator]
	if not r then
		r = { token = 0 }
		batTracks[animator] = r
	end
	return r
end
local batGripOrig = setmetatable({}, { __mode = "k" }) -- grip Weld -> { C0, C1 } authored grip captured on first apply per weld instance
local function batGripWeld(ch)
	local rh = ch and (ch:FindFirstChild("RightHand") or ch:FindFirstChild("Right Arm"))
	if not rh then return nil end
	for _, d in ipairs(rh:GetChildren()) do
		if (d:IsA("Motor6D") or d:IsA("Weld")) and d.Part1 and d.Part1.Name == "Handle" then return d end
	end
	return nil
end
local function applyBatGrip(ch, mode)
	if not (ch and ch.Parent) then return end
	local tool = ch:FindFirstChild(BatSwing.ToolName)
	if not tool or tool:GetAttribute(PREVIEW_ATTR) then return end
	local weld = batGripWeld(ch)
	if not weld then return end
	local orig = batGripOrig[weld]
	if not orig then
		local captured = weld.C0
		local trusted = (captured.Position - BatSwing.GripAuthoredC0.Position).Magnitude < 0.05
			and math.abs(captured.LookVector:Dot(BatSwing.GripAuthoredC0.LookVector)) > 0.999
		orig = { C0 = trusted and captured or BatSwing.GripAuthoredC0, C1 = weld.C1 }
		batGripOrig[weld] = orig
	end
	local off = mode == "Kneel" and BatSwing.GripKneelOffset or (mode == "Swing" and BatSwing.GripSwingOffset or BatSwing.GripMainOffset)
	if typeof(off) ~= "CFrame" then return end
	local desired = orig.C0 * off
	if (weld.C0.Position - desired.Position).Magnitude > 0.001 or weld.C0.LookVector:Dot(desired.LookVector) < 0.9999 then
		weld.C0 = desired
	end
end
local function restoreBatGrips()
	for weld, orig in pairs(batGripOrig) do
		if weld.Parent then pcall(function() weld.C0, weld.C1 = orig.C0, orig.C1 end) end
	end
end
local batGoldRecords = setmetatable({}, { __mode = "k" }) -- Tool -> { parts={overlay clones}, emitter, light, phase, nextGlint } (local clones only, never replicated)
local stopAllFlings -- assigned by the runaway-fling block below (after BatSwing.StopAll in file order); StopAll calls it when present
function BatSwing.StopAll()
	if stopAllFlings then pcall(stopAllFlings) end
	restoreBatGrips()
	for tool, rec in pairs(batGoldRecords) do
		batGoldRecords[tool] = nil
		for _, ov in ipairs(rec.parts or {}) do if ov.Parent then ov:Destroy() end end
	end
	for _, r in pairs(batTracks) do
		r.token += 1
		if r.track then pcall(function() r.track:Stop(0) end) end
		if r.idleTrack then pcall(function() r.idleTrack:Stop(0) end) end
		if r.stanceTrack then pcall(function() r.stanceTrack:Stop(0) end) end
		if r.locoTracks then for _, tr in pairs(r.locoTracks) do pcall(function() tr:Stop(0) end) end end
	end
end
local function stopBatStance(animator, fade)
	local r = animator and batTracks[animator]
	if not r or not r.stanceTrack then return end
	local tr = r.stanceTrack
	local okP, playing = pcall(function() return tr.IsPlaying end)
	if okP and playing then pcall(function() tr:Stop(fade or BatSwing.StanceFadeOut) end) end
end
local function loadBatStanceTrack(animator, r)
	local tr = r.stanceTrack
	if tr then
		local okLen, len = pcall(function() return tr.Length end)
		if okLen and type(len) == "number" and len > 0 then return tr end
		pcall(function() tr:Destroy() end)
		r.stanceTrack = nil
	end
	if r.stanceFailAt and os.clock() - r.stanceFailAt < 2 then return nil end -- asset failed moments ago: retry at most every 2s
	local a = Instance.new("Animation")
	a.AnimationId = "rbxassetid://" .. BatSwing.StanceInnerId
	local okL, ntr = pcall(function() return animator:LoadAnimation(a) end)
	a:Destroy()
	if not okL or not ntr then r.stanceFailAt = os.clock() return nil end
	local okLen2, len2 = pcall(function() return ntr.Length end)
	if not okLen2 or len2 == 0 then
		pcall(function() ntr:Destroy() end)
		r.stanceFailAt = os.clock()
		return nil
	end
	r.stanceTrack = ntr
	return ntr
end
local function stopBatIdle(animator, fade)
	local r = animator and batTracks[animator]
	if not r then return end
	r.idleNextAt, r.idleUntil = nil, nil -- cancels any pending random trigger / running hold too
	if not r.idleTrack then return end
	local tr = r.idleTrack
	local okP, playing = pcall(function() return tr.IsPlaying end)
	if okP and playing then pcall(function() tr:Stop(fade or BatSwing.IdleFadeOut) end) end
end
local function loadBatIdleTrack(animator, r)
	local tr = r.idleTrack
	if tr then
		local okLen, len = pcall(function() return tr.Length end)
		if okLen and type(len) == "number" and len > 0 then return tr end
		pcall(function() tr:Destroy() end)
		r.idleTrack = nil
	end
	if r.idleFailAt and os.clock() - r.idleFailAt < 2 then return nil end -- asset failed moments ago: retry at most every 2s
	local a = Instance.new("Animation")
	a.AnimationId = "rbxassetid://" .. BatSwing.IdleInnerId
	local okL, ntr = pcall(function() return animator:LoadAnimation(a) end)
	a:Destroy()
	if not okL or not ntr then r.idleFailAt = os.clock() return nil end
	local okLen2, len2 = pcall(function() return ntr.Length end)
	if not okLen2 or len2 == 0 then
		pcall(function() ntr:Destroy() end)
		r.idleFailAt = os.clock()
		return nil
	end
	r.idleTrack = ntr
	return ntr
end
local function stopBatLocoExcept(animator, keepA, keepB, fade)
	local r = animator and batTracks[animator]
	if not r or not r.locoTracks then return end
	for slot, tr in pairs(r.locoTracks) do
		if slot ~= keepA and slot ~= keepB then
			local okP, playing = pcall(function() return tr.IsPlaying end)
			if okP and playing then pcall(function() tr:Stop(fade or BatSwing.LocoFadeOut) end) end
		end
	end
end
local function loadBatLocoTrack(animator, r, slot)
	if not r.locoTracks then r.locoTracks = {} end
	local tr = r.locoTracks[slot]
	if tr then
		local okLen, len = pcall(function() return tr.Length end)
		if okLen and type(len) == "number" and len > 0 then return tr end
		pcall(function() tr:Destroy() end)
		r.locoTracks[slot] = nil
	end
	if not r.locoFailAt then r.locoFailAt = {} end
	if r.locoFailAt[slot] and os.clock() - r.locoFailAt[slot] < 2 then return nil end -- retry at most every 2s per slot
	local idNum = BatSwing.LocoIds[slot]
	if not idNum then return nil end
	local a = Instance.new("Animation")
	a.AnimationId = "rbxassetid://" .. idNum
	local okL, ntr = pcall(function() return animator:LoadAnimation(a) end)
	a:Destroy()
	if not okL or not ntr then r.locoFailAt[slot] = os.clock() return nil end
	local okLen2, len2 = pcall(function() return ntr.Length end)
	if not okLen2 or len2 == 0 then
		pcall(function() ntr:Destroy() end)
		r.locoFailAt[slot] = os.clock()
		return nil
	end
	r.locoTracks[slot] = ntr
	return ntr
end
local function playBatLocoSlot(animator, r, slot, weight, speed)
	local tr = loadBatLocoTrack(animator, r, slot)
	if not tr then return nil end
	local okP, playing = pcall(function() return tr.IsPlaying end)
	if okP and playing then
		pcall(function() tr:AdjustWeight(weight, 0.1) end)
		pcall(function() tr:AdjustSpeed(speed) end)
	else
		tr.Priority = BatSwing.LocoPriority
		tr.Looped = true
		tr:Play(BatSwing.LocoFadeIn, weight, speed) -- own Animator: replicates to every player
	end
	return tr
end
task.spawn(function() -- wrapper -> inner, best effort (direct wrapper playback is Length 0)
	local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. BatSwing.WrapperId) end)
	if ok and type(objs) == "table" then
		for _, o in ipairs(objs) do
			if typeof(o) == "Instance" and o:IsA("Animation") and o.AnimationId ~= "" then
				local num = o.AnimationId:match("(%d+)%s*$")
				if num then BatSwing.InnerId = num end
				break
			end
		end
	end
	BatSwing.InnerResolved = true
	local pa = Instance.new("Animation") -- preload once so the first swing's track has its Length immediately
	pa.AnimationId = "rbxassetid://" .. BatSwing.InnerId
	pcall(function() game:GetService("ContentProvider"):PreloadAsync({ pa }) end)
	pa:Destroy()
end)
task.spawn(function() -- idle wrapper -> inner, best effort (direct wrapper playback is Length 0)
	local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. BatSwing.IdleWrapperId) end)
	if ok and type(objs) == "table" then
		for _, o in ipairs(objs) do
			if typeof(o) == "Instance" and o:IsA("Animation") and o.AnimationId ~= "" then
				local num = o.AnimationId:match("(%d+)%s*$")
				if num then BatSwing.IdleInnerId = num end
				break
			end
		end
	end
	BatSwing.IdleResolved = true
	local pa = Instance.new("Animation") -- preload once so the first idle start has its Length immediately
	pa.AnimationId = "rbxassetid://" .. BatSwing.IdleInnerId
	pcall(function() game:GetService("ContentProvider"):PreloadAsync({ pa }) end)
	pa:Destroy()
end)
task.spawn(function() -- stance bundle -> Idle1 inner, best effort (fallback literal already measured)
	local foundIdle1 = false
	local okSvc, svc = pcall(function() return game:GetService("AssetService") end)
	if okSvc and svc then
		local okD, details = pcall(function() return svc:GetBundleDetailsAsync(tonumber(BatSwing.StanceWrapperId)) end)
		if okD and type(details) == "table" and type(details.Items) == "table" then
			for _, item in ipairs(details.Items) do
				if item.AssetType == "IdleAnimation" and item.Id then
					local okO, objs = pcall(function() return game:GetObjects("rbxassetid://" .. tostring(item.Id)) end)
					if okO and type(objs) == "table" then
						for _, o in ipairs(objs) do
							for _, d in ipairs(o:GetDescendants()) do
								if d:IsA("Animation") and d.AnimationId ~= "" then
									local num = d.AnimationId:match("(%d+)%s*$")
									if num and d.Name == "Animation1" then
										BatSwing.StanceInnerId = num
										foundIdle1 = true
									elseif num and not foundIdle1 then
										BatSwing.StanceInnerId = num -- first descendant as fallback for this item
									end
								end
							end
							o:Destroy()
						end
					end
				end
			end
		end
	end
	BatSwing.StanceResolved = true
	local pa = Instance.new("Animation") -- preload once so the first stance start has its Length immediately
	pa.AnimationId = "rbxassetid://" .. BatSwing.StanceInnerId
	pcall(function() game:GetService("ContentProvider"):PreloadAsync({ pa }) end)
	pa:Destroy()
end)
task.spawn(function() -- bundle -> slot inner ids (Heavy Sword Animation Pack), best effort; BatSwing.LocoIds fallbacks already measured
	local slotByType = { WalkAnimation = "Walk", RunAnimation = "Run", JumpAnimation = "Jump", FallAnimation = "Fall", ClimbAnimation = "Climb" }
	local preload = {}
	local function queuePreload(idNum)
		local pa = Instance.new("Animation")
		pa.AnimationId = "rbxassetid://" .. idNum
		preload[#preload + 1] = pa
	end
	local okSvc, svc = pcall(function() return game:GetService("AssetService") end)
	if okSvc and svc then
		local okD, details = pcall(function() return svc:GetBundleDetailsAsync(tonumber(BatSwing.LocoBundleId)) end)
		if okD and type(details) == "table" and type(details.Items) == "table" then
			for _, item in ipairs(details.Items) do
				local slot = slotByType[item.AssetType]
				if slot and item.Id then
					BatSwing.LocoItems[slot] = tostring(item.Id)
					local okO, objs = pcall(function() return game:GetObjects("rbxassetid://" .. tostring(item.Id)) end)
					if okO and type(objs) == "table" then
						for _, o in ipairs(objs) do
							for _, d in ipairs(o:GetDescendants()) do
								if d:IsA("Animation") and d.AnimationId ~= "" then
									local num = d.AnimationId:match("(%d+)%s*$")
									if num then BatSwing.LocoIds[slot] = num queuePreload(num) end
								end
							end
							o:Destroy()
						end
					end
				end
			end
		end
	end
	BatSwing.LocoResolved = true
	if #preload == 0 then for _, idNum in pairs(BatSwing.LocoIds) do queuePreload(idNum) end end
	if #preload > 0 then
		pcall(function() game:GetService("ContentProvider"):PreloadAsync(preload) end)
		for _, pa in ipairs(preload) do pa:Destroy() end
	end
end)
local function playBatSwing(animator)
	local r = batRecFor(animator)
	local tr = r.track
	local usable = false
	if tr then
		local okLen, len = pcall(function() return tr.Length end)
		usable = okLen and type(len) == "number" and len > 0
	end
	if not usable then
		if tr then pcall(function() tr:Destroy() end) r.track = nil end
		tr = nil
		local a = Instance.new("Animation")
		a.AnimationId = "rbxassetid://" .. BatSwing.InnerId
		local okL, ntr = pcall(function() return animator:LoadAnimation(a) end)
		a:Destroy()
		if not okL or not ntr then return false end
		local okLen2, len2 = pcall(function() return ntr.Length end)
		if not okLen2 or len2 == 0 then -- asset did not load on this rig/client: give up on this swing (caller keeps the stock pose)
			pcall(function() ntr:Destroy() end)
			return false
		end
		tr, r.track = ntr, ntr
	end
	r.token += 1
	local token = r.token
	pcall(function() tr:Stop(0) end)
	tr.Priority = BatSwing.Priority
	tr.Looped = false
	tr:Play(BatSwing.FadeIn, 1, BatSwing.Speed) -- own Animator: replicates to every player
	tr.TimePosition = BatSwing.Start -- segment entry (Play has no start-time arg; setting it right after works, verified live)
	BatSwing.LastSwingAt = os.clock()
	local window = (BatSwing.Stop - BatSwing.Start) / math.max(BatSwing.Speed, 0.01)
	task.delay(window, function()
		if destroyed or r.token ~= token then return end
		pcall(function() if tr.IsPlaying then tr:Stop(BatSwing.FadeOut) end end)
	end)
	stopBatIdle(animator, 0.05) -- the swing owns the pose from here; the idle watcher's random countdown restarts after recovery
	stopBatStance(animator, 0.05)
	stopBatLocoExcept(animator, nil, nil, 0.05)
	applyBatGrip(r.char, "Swing")
	return true
end
-- ===== Top1Bat runaway hit: bonk sound + far fling + ragdoll tumble (script users only) =====
-- Trigger: the stock swing track's "Hit" marker (kept firing at weight 0.001, see above), with the game's own
-- hit test replicated from MeleeWeapon.onSwingHit: box 8x6x10 at HRP*CFrame.new(0,0,-4) over workspace.ClientNPCs,
-- Model with IsRunaway == true (set by NPCClientController.beginRunaway). Only a real (or WP_BatGive clone) Top1Bat swing counts.
-- Why kinematic: a runaway is a client clone whose HumanoidRootPart beginRunaway Anchored, and NPCClientController's
-- Heartbeat PivotToRoots it onto the server route (NPCRoute.Sample) EVERY frame -- a physics impulse would be snapped
-- straight back. So the fling integrates its own ballistic arc and, in a BindToRenderStep (after that Heartbeat pivot,
-- before the frame draws), PivotToRoots the model onto the fling pose instead (same formula as NPCRoute.PivotToRoot).
-- Ragdoll read: all animator weights are held at 0 during the flight (their run/sit tracks restored on return), skinned
-- limb Bones get a flailing pose, R15 AnimationConstraints are released so the ball-socket limbs flop, and the whole
-- model tumbles. Landing is a ground raycast (one small bounce), then a lying settle, then a smooth blend back onto
-- wherever the route pivot put it this frame. If the server despawns the model mid-flight (caught), a ghost clone made
-- at launch finishes the same arc and fades out -- the far flight is never cut short. A ghost whose original despawns after
-- landing fades immediately (no visible corpse lingering at the landing spot), and ghost billboards/decals are stripped.
-- The stock bat Hit sound is stopped on a runaway connect (same marker, right after the game's handler plays it). Nothing replicates; other script users replay it (see BatSwing.RemoteSwing).
local batFlingActive = {} -- original Model -> rec (rec.subject switches to the ghost clone if the original is destroyed)
BatSwing.FlingActive = batFlingActive -- live introspection/debug: Model -> rec (pos/vel/phase/cf while a fling runs)
do -- sweep Workspace-rooted leftovers from a previous copy that died mid-fling (its StopAll normally gets these first)
	for _, d in ipairs(Workspace:GetChildren()) do
		if d.Name == "WP_BatFlingGhost" or d.Name == "WP_BatHitSndHost" then d:Destroy() end
	end
end
local batMarkerHooked = setmetatable({}, { __mode = "k" }) -- stock swing AnimationTrack -> true (Hit marker hooked once per track)
local batHitSndTemplate -- lazy Sound template (SoundService), cloned per hit like WP_BatSwingSfx below
local batFlingBound = false
local BAT_FLING_BIND = "WP_BatRunawayFling"
local batR15LimbNames = { Head = true, RightUpperArm = true, RightLowerArm = true, RightHand = true, LeftUpperArm = true, LeftLowerArm = true, LeftHand = true, RightUpperLeg = true, RightLowerLeg = true, RightFoot = true, LeftUpperLeg = true, LeftLowerLeg = true, LeftFoot = true }
local batBoneFlailNames = { Head = 0.35, RightUpperArm = 0.55, LeftUpperArm = 0.55, RightLowerArm = 0.85, LeftLowerArm = 0.85, RightHand = 0.7, LeftHand = 0.7, RightUpperLeg = 0.5, LeftUpperLeg = 0.5, RightLowerLeg = 0.8, LeftLowerLeg = 0.8, RightFoot = 0.6, LeftFoot = 0.6 }
local function batFlingSubjectHRP(rec)
	local m = rec.subject
	return m and (m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart) or nil
end
local function batPivotToRoot(model, rootCF) -- NPCRoute.PivotToRoot replicated (require would also work; inline keeps load order simple)
	local hrp = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
	if not hrp then return end
	pcall(function() model:PivotTo(rootCF * (hrp.CFrame:ToObjectSpace(model:GetPivot()))) end)
end
local function batFlingRestoreTracks(rec)
	if rec.tracksRestored then return end
	rec.tracksRestored = true
	for _, e in ipairs(rec.tracks or {}) do
		if e.tr then pcall(function() e.tr:AdjustWeight(e.w, 0) end) end
	end
end
local function batFlingCleanup(rec, restore)
	if batFlingActive[rec.model] == rec then batFlingActive[rec.model] = nil end
	if rec.destroyConn then pcall(function() rec.destroyConn:Disconnect() end) rec.destroyConn = nil end
	if restore then batFlingRestoreTracks(rec) end
	for part, canCollide in pairs(rec.collideOrig or {}) do
		if part.Parent then pcall(function() part.CanCollide = canCollide end) end
	end
	for constraint, enabled in pairs(rec.constraintOrig or {}) do
		if constraint.Parent then pcall(function() constraint.Enabled = enabled end) end
	end
	for bone, cf in pairs(rec.boneBase or {}) do
		if bone.Parent then pcall(function() bone.Transform = cf end) end
	end
	if rec.anchoredOrig ~= nil and rec.hrpsubject and rec.hrpsubject.Parent then
		pcall(function() rec.hrpsubject.Anchored = rec.anchoredOrig end) -- hand physics ownership back (runaways were anchored all along)
	end
	if rec.ghost then pcall(function() rec.ghost:Destroy() end) end -- also destroys a never-parented snapshot clone
	rec.ghost = nil
	if rec.isGhost and rec.subject then pcall(function() rec.subject:Destroy() end) rec.subject = nil end -- the swapped-in ghost itself (fade end / StopAll)
	if rec.host and rec.host.Parent then rec.host:Destroy() end
	rec.host = nil
	if not next(batFlingActive) and batFlingBound then
		batFlingBound = false
		pcall(function() RunService:UnbindFromRenderStep(BAT_FLING_BIND) end)
	end
end
stopAllFlings = function()
	local recs = {} -- snapshot first: cleanup deletes from batFlingActive, which must not disturb the traversal
	for _, rec in pairs(batFlingActive) do recs[#recs + 1] = rec end
	for _, rec in ipairs(recs) do batFlingCleanup(rec, true) end
	table.clear(batFlingActive)
	if batFlingBound then
		batFlingBound = false
		pcall(function() RunService:UnbindFromRenderStep(BAT_FLING_BIND) end)
	end
end
local function batHitSndPlayOn(host, pitch, volScale)
	if not host then return end
	if not batHitSndTemplate then
		local okT, tpl = pcall(function()
			local t = Instance.new("Sound")
			t.Name = "WP_BatHitSfx"
			t.SoundId = BatSwing.FlingHitSoundId or "rbxassetid://122606974402688"
			t.RollOffMode = Enum.RollOffMode.Inverse
			t.RollOffMinDistance = 8
			t.RollOffMaxDistance = 160
			t.Parent = game:GetService("SoundService")
			return t
		end)
		batHitSndTemplate = okT and tpl or nil
	end
	if not batHitSndTemplate then return end
	local s = batHitSndTemplate:Clone()
	s.Volume = (tonumber(BatSwing.FlingHitSoundVolume) or 1) * (volScale or 1)
	s.PlaybackSpeed = pitch or 1
	s.Parent = host
	s:Play()
	Debris:AddItem(s, 2)
end
local panHitSndTemplate -- lazy Sound template (SoundService), cloned per remote pan replay (pan's OWN Hit id, both forms)
local function panHitSndPlayOn(host, soundId, volume)
	if not host then return end
	if not panHitSndTemplate then
		local okT, tpl = pcall(function()
			local t = Instance.new("Sound")
			t.Name = "WP_PanHitSfx"
			t.SoundId = PanSwing.FlingHitSoundId or "rbxassetid://122799994528543"
			t.RollOffMode = Enum.RollOffMode.Inverse
			t.RollOffMinDistance = 8
			t.RollOffMaxDistance = PanSwing.FlingHitSoundRange or 160
			t.Parent = game:GetService("SoundService")
			return t
		end)
		panHitSndTemplate = okT and tpl or nil
	end
	if not panHitSndTemplate then return end
	local s = panHitSndTemplate:Clone()
	if soundId and soundId ~= "" then s.SoundId = soundId end
	s.Volume = tonumber(volume) or PanSwing.FlingHitSoundVolume or 1
	s.PlaybackSpeed = 1 -- pan's default clang at its default speed (no pitch randomization, unlike the bat bonk)
	s.Parent = host
	s:Play()
	Debris:AddItem(s, 2)
end
local function batFlingCollectRagdoll(rec, model)
	rec.tracks, rec.tracksRestored = {}, false
	local hum = model:FindFirstChildOfClass("Humanoid")
	local animator = hum and hum:FindFirstChildOfClass("Animator")
	if animator then
		rec.animator = animator
		for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
			local okW, w = pcall(function() return tr.Weight end)
			rec.tracks[#rec.tracks + 1] = { tr = tr, w = okW and type(w) == "number" and w or 1 }
		end
	end
	rec.constraintOrig, rec.collideOrig, rec.boneBase, rec.bones = {}, {}, {}, {}
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("AnimationConstraint") then
			rec.constraintOrig[d] = d.Enabled
			pcall(function() d.Enabled = false end) -- release the ball sockets: limbs flop under the tumble
		elseif d:IsA("Bone") then
			rec.boneBase[d] = d.Transform
			local amp = batBoneFlailNames[d.Name]
			if amp then rec.bones[#rec.bones + 1] = { bone = d, base = d.Transform, amp = amp, phase = math.random() * 6.283 } end
		elseif d:IsA("BasePart") and batR15LimbNames[d.Name] and not d.CanCollide then
			rec.collideOrig[d] = false
			pcall(function() d.CanCollide = true end) -- limbs are collision-off on NPC templates (removeCollisions); on for the landing thud
		end
	end
end
local batFlingStep -- forward (defined below; bound by name at launch)
local function batFlingEnsureBound()
	if batFlingBound then return end
	pcall(function()
		RunService:BindToRenderStep(BAT_FLING_BIND, Enum.RenderPriority.Last.Value, function(dt) batFlingStep(dt) end)
		batFlingBound = true
	end)
end
batFlingStep = function(dt)
	if destroyed then return end
	dt = math.min(tonumber(dt) or 0.016, 0.05)
	local keys = {} -- snapshot: cleanup inside the loop deletes from batFlingActive
	for model in pairs(batFlingActive) do keys[#keys + 1] = model end
	for _, model in ipairs(keys) do
		local rec = batFlingActive[model]
		if rec then
			local subject = rec.subject
			if not subject or not subject.Parent then
				if rec.ghost then -- original despawned mid-flight: the ghost clone takes over seamlessly
					rec.subject, rec.ghost = rec.ghost, nil
					rec.isGhost = true
					rec.subject.Parent = Workspace
					pcall(function() rec.subject.Name = "WP_BatFlingGhost" end)
					BatSwing.FlingStats.ghosts += 1
					local gh = rec.subject:FindFirstChild("HumanoidRootPart") or rec.subject.PrimaryPart
					rec.hrpsubject, rec.anchoredOrig = gh, true
					rec.tracks, rec.bones, rec.boneBase, rec.constraintOrig, rec.collideOrig = {}, {}, {}, {}, {}
					if gh then
						for _, d in ipairs(rec.subject:GetDescendants()) do
							if d:IsA("Bone") then
								local amp = batBoneFlailNames[d.Name]
								if amp then rec.bones[#rec.bones + 1] = { bone = d, base = d.Transform, amp = amp, phase = math.random() * 6.283 } end
							end
						end
					end
					subject = rec.subject
					if rec.phase == "settle" or rec.phase == "return" then
						rec.phase, rec.tPhase = "fade", 0 -- already landed when the catch landed: vanish now, no lingering body at the landing spot
					end
				else
					batFlingCleanup(rec, false)
					subject = nil
				end
			end
			if subject and subject.Parent then
				local hrp = batFlingSubjectHRP(rec)
				local routeCF = hrp and hrp.CFrame or nil -- the controller's Heartbeat pivot this frame (our blend-back target; render step runs after Heartbeat)
				rec.t += dt
				if rec.phase == "fly" then
					rec.vel = Vector3.new(rec.vel.X, rec.vel.Y - (BatSwing.FlingGravity or 118) * dt, rec.vel.Z)
					rec.pos = rec.pos + rec.vel * dt
					rec.angle += rec.spin * dt
					local params = RaycastParams.new()
					params.FilterType = Enum.RaycastFilterType.Exclude
					local ignore = { lp.Character }
					local npcFolder = Workspace:FindFirstChild("ClientNPCs")
					if npcFolder then ignore[#ignore + 1] = npcFolder end
					if rec.host then ignore[#ignore + 1] = rec.host end
					if rec.ghost then ignore[#ignore + 1] = rec.ghost end
					if rec.isGhost then ignore[#ignore + 1] = rec.subject end
					params.FilterDescendantsInstances = ignore
					params.RespectCanCollide = true
					local flatVel = Vector3.new(rec.vel.X, 0, rec.vel.Z)
					if flatVel.Magnitude > 0.01 then -- wall check: bounce off big structural parts only (furniture within arm's reach must not eat the launch)
						local wall = Workspace:Raycast(rec.pos, flatVel.Unit * 2, params)
						local bigWall = false
						if wall and wall.Instance then
							local okB, isBig = pcall(function()
								local p = wall.Instance
								return p:IsA("BasePart") and (p.Size.X > 6 or p.Size.Y > 6 or p.Size.Z > 6)
							end)
							bigWall = okB and isBig or false
						end
						if wall and bigWall and wall.Normal.Y < 0.4 and (wall.Position - rec.pos).Magnitude < 1.6 then
							rec.pos = Vector3.new(wall.Position.X, rec.pos.Y, wall.Position.Z) - flatVel.Unit * 1.5
							local vn = flatVel.Unit:Dot(wall.Normal)
							local refl = flatVel - wall.Normal * (2 * vn)
							rec.vel = Vector3.new(refl.X * 0.35, rec.vel.Y, refl.Z * 0.35)
							rec.spin *= 0.5
						end
					end
					local ground = Workspace:Raycast(rec.pos + Vector3.new(0, 4, 0), Vector3.new(0, -60, 0), params)
					if ground and rec.vel.Y <= 0 and ground.Position.Y < rec.pos.Y and rec.pos.Y - rec.landH <= ground.Position.Y + 0.02 then -- descending only: never "land" on a tabletop while rising past it
						if rec.vel.Y < -28 and rec.bounces < 1 then -- one satisfying bounce
							rec.bounces += 1
							rec.pos = Vector3.new(rec.pos.X, ground.Position.Y + rec.landH, rec.pos.Z)
							rec.vel = Vector3.new(rec.vel.X * 0.5, -rec.vel.Y * 0.32, rec.vel.Z * 0.5)
							rec.spin *= 0.45
							if rec.host and not rec.noBounceSound then batHitSndPlayOn(rec.host, 0.62, 0.55) end
						else
							rec.pos = Vector3.new(rec.pos.X, ground.Position.Y + rec.landH, rec.pos.Z)
							rec.vel = Vector3.zero
							rec.phase, rec.tPhase = "settle", 0
						end
					elseif rec.t >= (BatSwing.FlingMaxTime or 1.8) then
						rec.vel = Vector3.zero
						rec.phase, rec.tPhase = "settle", 0
					end
					rec.cf = CFrame.new(rec.pos) * CFrame.fromAxisAngle(rec.axis, rec.angle) * rec.baseRot
				elseif rec.phase == "settle" then
					rec.tPhase += dt
					local lying = CFrame.new(rec.pos) * CFrame.lookAt(Vector3.zero, rec.dir).Rotation * CFrame.Angles(-math.pi / 2, 0, 0)
					rec.cf = rec.cf:Lerp(lying, 1 - math.exp(-7 * dt))
					local settleDur = rec.isGhost and math.min(BatSwing.FlingSettleTime or 0.5, 0.15) or (BatSwing.FlingSettleTime or 0.5)
					if rec.tPhase >= settleDur then
						if rec.isGhost then
							rec.phase, rec.tPhase = "fade", 0
						else
							rec.phase, rec.tPhase = "return", 0
							rec.fromCF = rec.cf
							batFlingRestoreTracks(rec) -- run animation resumes for the swoop back
						end
					end
				elseif rec.phase == "return" then
					rec.tPhase += dt
					local a = math.clamp(rec.tPhase / math.max(BatSwing.FlingReturnTime or 0.5, 0.01), 0, 1)
					a = a * a * (3 - 2 * a)
					if routeCF then rec.cf = rec.fromCF:Lerp(routeCF, a) end
					if a >= 1 then
						BatSwing.FlingStats.returns += 1
						batFlingCleanup(rec, true)
						subject = nil
					end
				elseif rec.phase == "fade" then
					rec.tPhase += dt
					local a = math.clamp(rec.tPhase / 0.35, 0, 1)
					for _, e in ipairs(rec.ghostFade or {}) do
						if e.part.Parent then pcall(function() e.part.Transparency = math.min(1, e.t0 + (1 - e.t0) * a) end) end
					end
					if a >= 1 then batFlingCleanup(rec, false) subject = nil end
				end
				if subject and subject.Parent and batFlingActive[model] == rec then
					batPivotToRoot(subject, rec.cf)
					if rec.host and hrp then pcall(function() rec.host.CFrame = hrp.CFrame end) end
					-- ragdoll visuals: hold every animator track at weight 0 (fly/settle) and flail skinned bones
					if not rec.tracksRestored and rec.animator and rec.animator.Parent then
						for _, tr in ipairs(rec.animator:GetPlayingAnimationTracks()) do
							pcall(function() tr:AdjustWeight(0, 0) end)
						end
					end
					local flailAmp = rec.phase == "fly" and 1 or math.exp(-3 * (rec.tPhase or 0))
					if flailAmp > 0.02 then
						for _, b in ipairs(rec.bones or {}) do
							if b.bone.Parent then
								local s = math.sin(rec.t * 13 + b.phase) * b.amp * flailAmp
								local c = math.cos(rec.t * 11 + b.phase * 1.7) * b.amp * 0.7 * flailAmp
								pcall(function() b.bone.Transform = b.base * CFrame.Angles(s, c, s * 0.6) end)
							end
						end
					end
				end
			end
		end
	end
end
local function batFlingLaunch(model, dirFlat, opts) -- opts.silent = true: no bonk host/sound at all (VIPPan: its default Hit sound stays untouched)
	if not BatSwing.FlingEnabled or destroyed then return false end
	if not (model and model:IsA("Model") and model.Parent) then return false end
	local hrp = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
	if not hrp or not hrp:IsA("BasePart") then return false end
	local ch = lp.Character
	local root = ch and ch:FindFirstChild("HumanoidRootPart")
	local dir = Vector3.zero
	if typeof(dirFlat) == "Vector3" then dir = Vector3.new(dirFlat.X, 0, dirFlat.Z) end
	if dir.Magnitude < 0.01 and root then dir = hrp.Position - root.Position dir = Vector3.new(dir.X, 0, dir.Z) end
	if dir.Magnitude < 0.01 and root then dir = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z) end
	if dir.Magnitude < 0.01 then dir = Vector3.new(0, 0, -1) end
	dir = dir.Unit
	if batFlingActive[model] then batFlingCleanup(batFlingActive[model], true) end -- re-hit mid-fling: relaunch from the current pose
	local baseCF = hrp.CFrame
	local side = Vector3.new(-dir.Z, 0, dir.X)
	local jitter = (math.random() - 0.5) * 8
	local speedScale = 0.92 + math.random() * 0.16
	local vel = dir * ((BatSwing.FlingSpeed or 95) * speedScale) + side * jitter + Vector3.new(0, BatSwing.FlingUp or 54, 0)
	local landH = 2.2
	do
		local okR, route = pcall(function() return require(RS.Modules.NPCRoute) end)
		if okR and route and route.GetRootGroundOffset then
			local okO, off = pcall(route.GetRootGroundOffset, model)
			if okO and type(off) == "number" and off > 0 then landH = math.max(1.2, off * 0.75) end
		end
	end
	local rec = {
		model = model, subject = model, isGhost = false,
		pos = baseCF.Position, vel = vel, cf = baseCF, baseRot = baseCF.Rotation,
		dir = dir, axis = side, angle = 0, spin = math.rad(BatSwing.FlingSpin or 540) * (0.85 + math.random() * 0.3),
		landH = landH, phase = "fly", t = 0, tPhase = 0, bounces = 0,
	}
	rec.anchoredOrig = hrp.Anchored
	rec.hrpsubject = hrp
	pcall(function() hrp.Anchored = true end) -- kinematic subject: Humanoid physics must not pull it off the arc between pivots
	batFlingCollectRagdoll(rec, model)
	if BatSwing.FlingGhostOnDestroy then -- snapshot now, while the model still exists (swap-in point is its Destroying)
		local okC, ghost = pcall(function() return model:Clone() end)
		if okC and ghost then
			rec.ghost = ghost
			rec.ghostFade = {}
			for _, d in ipairs(ghost:GetDescendants()) do
				if d:IsA("LuaSourceContainer") then d:Destroy()
				elseif d:IsA("BasePart") then
					rec.ghostFade[#rec.ghostFade + 1] = { part = d, t0 = d.Transparency }
					d.Anchored = true
				elseif d:IsA("BillboardGui") then
					d.Enabled = false -- a fading part's billboard (name/emoji) would hover on after the body goes
				elseif d:IsA("Decal") or d:IsA("Texture") then
					d.Transparency = 1 -- decals/textures render even on a Transparency-1 part (floating face)
				end
			end
		end
	end
	do -- sound host: follows the subject through the flight (and survives a model despawn); skipped for silent launches (local VIPPan). opts.panSound: replay pan's own clang at the NPC instead of the bonk (remote VIPPan)
		if opts and opts.silent and not opts.panSound then
			-- no host, no bonk, no bounce thud (rec.host stays nil; every host use below is nil-guarded)
		else
		local host = Instance.new("Part")
		host.Name = "WP_BatHitSndHost"
		host.Shape = Enum.PartType.Ball
		host.Size = Vector3.new(0.2, 0.2, 0.2)
		host.CFrame = baseCF
		host.Anchored, host.CanCollide, host.CanTouch, host.CanQuery, host.Massless = true, false, false, false, true
		host.Transparency = 1
		host.Parent = Workspace
		rec.host = host
		Debris:AddItem(host, 4)
		if opts and opts.panSound then
			rec.noBounceSound = true -- pan clang only at launch; landing stays silent (no bat bounce thud)
			panHitSndPlayOn(host, opts.panSound.id, opts.panSound.volume)
		else
			batHitSndPlayOn(host, 0.95 + math.random() * 0.13, 1)
		end
		end
	end
	rec.destroyConn = connect(model.Destroying, function() end) -- marker only: the step's Parent check swaps in the ghost next frame (one pivot writer per frame)
	batFlingActive[model] = rec
	batFlingEnsureBound()
	BatSwing.FlingStats.hits += 1
	return true
end
BatSwing.FlingModel = batFlingLaunch -- manual/test hook: BatSwing.FlingModel(clientNPCModel [, dirFlat])
local function batStopStockHitSound(ch)
	if not BatSwing.FlingMuteStockHit then return end
	local tool = ch and ch:FindFirstChild(BatSwing.ToolName)
	local handle = tool and tool:FindFirstChild("Handle")
	local s = handle and handle:FindFirstChild("Hit") -- the sound MeleeWeapon.playHitFeedback plays on any connect
	if s and s:IsA("Sound") then
		pcall(function() s:Stop() end)
		task.defer(function() if s.Parent then pcall(function() s:Stop() end) end end) -- in case the game's handler ordering flipped and it plays right after us
	end
end
local function onBatHitMarker(ch)
	if destroyed or not BatSwing.FlingEnabled then return end
	local tool = ch and ch:FindFirstChild(BatSwing.ToolName)
	if not tool or tool:GetAttribute(PREVIEW_ATTR) then return end -- real Top1Bat (WP_BatGive clone has no preview attr: also fires, locally only)
	local root = ch:FindFirstChild("HumanoidRootPart")
	local folder = Workspace:FindFirstChild("ClientNPCs")
	if not (root and folder) then return end
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { folder }
	local seen = {}
	local launchedAny = false
	for _, part in ipairs(Workspace:GetPartBoundsInBox(root.CFrame * CFrame.new(0, 0, -4), Vector3.new(8, 6, 10), params)) do
		local m = part:FindFirstAncestorOfClass("Model")
		if m and m.Parent == folder and not seen[m] and m:GetAttribute("IsRunaway") == true then
			seen[m] = true
			local hrp = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
			if batFlingLaunch(m, hrp and (hrp.Position - root.Position) or nil) then launchedAny = true end
		end
	end
	if launchedAny then batStopStockHitSound(ch) end -- only the stock bonk on a runaway connect; boss/worker hits keep theirs
end
local function hookBatHitMarker(track, ch)
	if not track or batMarkerHooked[track] then return end
	batMarkerHooked[track] = true
	local okS, sig = pcall(function() return track:GetMarkerReachedSignal("Hit") end)
	if okS and sig then connect(sig, function() onBatHitMarker(ch) end) end
end
-- ===== VIPPan runaway hit: same fling as Top1Bat, Transformed and untransformed (script users only) =====
-- Sound: the pan's default Hit sound is NEVER touched here -- no mute, and (FlingSilent) no bonk added on top.
-- The game's own playHitFeedback plays the stock clang on the swinger's client exactly as with any other hit;
-- other script users replaying THIS fling hear pan's own clang at the NPC instead (see PanSwing.RemoteSwing).
-- Trigger is the pan swing track's own "Hit" marker, with the game's own hit test from MeleeWeapon.onSwingHit
-- (box 8x6x10 at HRP*CFrame.new(0,0,-4) over workspace.ClientNPCs, IsRunaway == true) -- identical for both forms,
-- Transformed only changes walk speed there. Unlike the bat, the stock pose is left alone (the pan has no replacement
-- swing track): this watcher only hooks the marker, it never touches weights, so the game's swing plays untouched.
-- Only a real (non-preview) VIPPan held counts; the Transformed attribute is read for stats only, never gated on.
PanSwing.FlingModel = function(model, dirFlat) return batFlingLaunch(model, dirFlat, { silent = PanSwing.FlingSilent }) end -- manual/test hook, silent like real pan hits
local panMarkerHooked = setmetatable({}, { __mode = "k" }) -- stock swing AnimationTrack -> true (Hit marker hooked once per track)
local function onPanHitMarker(ch)
	if destroyed or not PanSwing.FlingEnabled or not BatSwing.FlingEnabled then return end
	local tool = ch and ch:FindFirstChild(PanSwing.ToolName)
	if not tool or tool:GetAttribute(PREVIEW_ATTR) then return end -- real VIPPan only
	PanSwing.FlingStats.markerHits += 1
	local root = ch:FindFirstChild("HumanoidRootPart")
	local folder = Workspace:FindFirstChild("ClientNPCs")
	if not (root and folder) then return end
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { folder }
	local seen = {}
	local launchedAny = false
	for _, part in ipairs(Workspace:GetPartBoundsInBox(root.CFrame * CFrame.new(0, 0, -4), Vector3.new(8, 6, 10), params)) do
		local m = part:FindFirstAncestorOfClass("Model")
		if m and m.Parent == folder and not seen[m] and m:GetAttribute("IsRunaway") == true then
			seen[m] = true
			local hrp = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
			if batFlingLaunch(m, hrp and (hrp.Position - root.Position) or nil, { silent = PanSwing.FlingSilent }) then launchedAny = true end
		end
	end
	if launchedAny then
		PanSwing.FlingStats.hits += 1
		if tool:GetAttribute("Transformed") == true then PanSwing.FlingStats.transformedHits += 1 else PanSwing.FlingStats.untransformedHits += 1 end
		-- default pan Hit sound deliberately left alone: no mute here, no bonk added (see block header)
	end
end
local function hookPanHitMarker(track, ch)
	if not track or panMarkerHooked[track] then return end
	panMarkerHooked[track] = true
	local okS, sig = pcall(function() return track:GetMarkerReachedSignal("Hit") end)
	if okS and sig then connect(sig, function() onPanHitMarker(ch) end) end
end
local function onPanAnimPlayed(ch)
	return function(track)
		if destroyed then return end
		local anim = track and track.Animation
		if not anim or not anim.AnimationId:find(PanSwing.OrigSwingId, 1, true) then return end
		local tool = ch:FindFirstChild(PanSwing.ToolName)
		if not tool or tool:GetAttribute(PREVIEW_ATTR) then return end -- real VIPPan only; stock pose untouched (no weight change here)
		PanSwing.LastSwingAt = os.clock()
		PanSwing.FlingStats.swings += 1
		hookPanHitMarker(track, ch) -- runaway fling at the same Hit moment the game fires HitRunawayEvent
	end
end
local panAnimWatched = setmetatable({}, { __mode = "k" }) -- Animator -> true (hooked once; a second onCharacter call must not double-count swings)
local function watchPanAnimator(char)
	task.spawn(function()
		local hum = char:WaitForChild("Humanoid", 10)
		local animator = hum and (hum:FindFirstChildOfClass("Animator") or hum:WaitForChild("Animator", 5))
		if not animator or destroyed or panAnimWatched[animator] then return end
		panAnimWatched[animator] = true
		connect(animator.AnimationPlayed, onPanAnimPlayed(char))
	end)
end

-- local: the game's own stock swing track starting IS the swing trigger, so this stays 1:1 with
-- MeleeWeapon's RunawaySwing + 0.5s cooldown (a Tool.Activated hook would also fire during cooldown).
local function onBatAnimPlayed(animator, ch)
	return function(track)
		if destroyed then return end
		local anim = track and track.Animation
		if not anim or not anim.AnimationId:find(BatSwing.OrigSwingId, 1, true) then return end
		local tool = ch:FindFirstChild(BatSwing.ToolName)
		if not tool or tool:GetAttribute(PREVIEW_ATTR) then return end -- real Top1Bat only
		if playBatSwing(animator) then -- only hide the stock pose once the bat track is actually playing
			pcall(function() track:AdjustWeight(0.001, 0) end) -- hide the stock pose, keep its Hit marker (verified live: marker still fires)
			hookBatHitMarker(track, ch) -- runaway bonk/fling at the same Hit moment the game fires HitRunawayEvent
		end
	end
end
local function watchBatAnimator(char)
	task.spawn(function()
		local hum = char:WaitForChild("Humanoid", 10)
		local animator = hum and (hum:FindFirstChildOfClass("Animator") or hum:WaitForChild("Animator", 5))
		if not animator or destroyed then return end
		local r = batRecFor(animator)
		r.char = char
		if r.watched then return end
		r.watched = true
		connect(animator.AnimationPlayed, onBatAnimPlayed(animator, char))
	end)
end
-- idle watcher: 20Hz scan of the local character only. Wanted = real Top1Bat held + grounded standing
-- (no move input, ~no horizontal velocity, Running/Landed state) + no swing playing or in recovery.
-- While wanted, the default standing idle (Swordsman Idle) plays underneath and a random countdown runs to the next kneel trigger; the kneel then loops for a random hold and
-- fades out (fresh countdown after). Anything else (walking, jumping, unequip, respawn, swing) cancels
-- the pending trigger/hold and fades back out to the default animations.
local function batIdleRand(a, b)
	a, b = tonumber(a) or 0, tonumber(b) or 0
	if b < a then b = a end
	return a + math.random() * (b - a)
end
local batIdleScanT = 0
connect(RunService.Heartbeat, function(dt)
	if destroyed then return end
	batIdleScanT += dt or 0
	if batIdleScanT < 0.05 then return end
	batIdleScanT = 0
	local ch = lp.Character
	if not ch then return end
	local hum = ch:FindFirstChildOfClass("Humanoid")
	local animator = hum and hum:FindFirstChildOfClass("Animator")
	if not (hum and animator and hum.Health > 0) then return end
	local r = batRecFor(animator)
	local tool = ch:FindFirstChild(BatSwing.ToolName)
	local want = tool ~= nil and not tool:GetAttribute(PREVIEW_ATTR)
	if want then
		local root = ch:FindFirstChild("HumanoidRootPart")
		local st = hum:GetState()
		local vel = root and root.AssemblyLinearVelocity or Vector3.zero
		local swingPlaying = false
		if r.track then
			local okP, pl = pcall(function() return r.track.IsPlaying end)
			swingPlaying = okP and pl or false
		end
		want = root ~= nil
			and hum.FloorMaterial ~= Enum.Material.Air
			and (st == Enum.HumanoidStateType.Running or st == Enum.HumanoidStateType.Landed)
			and hum.MoveDirection.Magnitude < 0.05
			and Vector3.new(vel.X, 0, vel.Z).Magnitude < math.max(BatSwing.IdleMoveSpeed or 1.5, 0.01)
			and not swingPlaying
			and os.clock() - (BatSwing.LastSwingAt or 0) > 0.55
	end
	local idlePlaying = false
	if r.idleTrack then
		local okP, pl = pcall(function() return r.idleTrack.IsPlaying end)
		idlePlaying = okP and pl or false
	end
	local stancePlaying = false
	if r.stanceTrack then
		local okP, pl = pcall(function() return r.stanceTrack.IsPlaying end)
		stancePlaying = okP and pl or false
	end
	if want then
		local now = os.clock()
		applyBatGrip(ch, idlePlaying and "Kneel" or "Main") -- bat head-clearance per pose (kneel pose needs authored grip)
		if idlePlaying then -- random kneel owns the pose: stance stays off underneath
			if stancePlaying then stopBatStance(animator, BatSwing.StanceFadeOut) end
			if r.idleUntil and now >= r.idleUntil then -- random hold finished: fade out, next trigger gets a fresh random countdown
				stopBatIdle(animator, BatSwing.IdleFadeOut)
				r.idleNextAt = now + batIdleRand(BatSwing.IdleMinDelay, BatSwing.IdleMaxDelay)
			end
		else
			-- default standing idle underneath (Swordsman Idle full clip looped manually; see StanceLoopStart/Stop).
			-- The random kneel countdown below still runs and plays on top of it.
			if stancePlaying and BatSwing.StanceEnabled then
				local okT, tp = pcall(function() return r.stanceTrack.TimePosition end)
				if okT and tp >= (BatSwing.StanceLoopStop or 9.85) then
					pcall(function() r.stanceTrack.TimePosition = BatSwing.StanceLoopStart or 0 end)
				end
			elseif BatSwing.StanceEnabled then
				local str = loadBatStanceTrack(animator, r)
				if str then
					str.Priority = BatSwing.StancePriority
					str.Looped = false -- settled segment is looped manually (TimePosition reset above)
					str:Play(BatSwing.StanceFadeIn, 1, BatSwing.StanceSpeed) -- own Animator: replicates to every player
					str.TimePosition = BatSwing.StanceLoopStart or 0
				end
			elseif stancePlaying then
				stopBatStance(animator, BatSwing.StanceFadeOut)
			end
			if not r.idleNextAt then r.idleNextAt = now + batIdleRand(BatSwing.IdleMinDelay, BatSwing.IdleMaxDelay) end
			if now >= r.idleNextAt then
				local tr = loadBatIdleTrack(animator, r)
				if tr then
					stopBatStance(animator, BatSwing.StanceFadeOut) -- kneel takes over from the stance
					tr.Priority = BatSwing.IdlePriority
					tr.Looped = true
					tr:Play(BatSwing.IdleFadeIn, 1, BatSwing.IdleSpeed) -- own Animator: replicates to every player
					r.idleUntil = now + batIdleRand(BatSwing.IdleMinHold, BatSwing.IdleMaxHold)
					r.idleNextAt = nil
				else
					r.idleNextAt = now + 2 -- asset failed to load: retry in a bit instead of every scan
				end
			end
		end
	else
		r.idleNextAt, r.idleUntil = nil, nil -- no longer just standing: cancel pending trigger, running hold and stance
		if idlePlaying then stopBatIdle(animator, BatSwing.IdleFadeOut) end
		if stancePlaying then stopBatStance(animator, BatSwing.StanceFadeOut) end
	end
end)
-- loco watcher: 20Hz scan, local character only, real Top1Bat held only. Drives the bundle Walk/Run
-- blend, Jump, Fall and Climb by Humanoid state/speed; anything else (standing -> stance/idle watcher
-- above, swinging, swimming, unequip) stops every loco track back to the stock Animate locomotion.
local batLocoScanT = 0
local function batLocoSmooth(x)
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end
connect(RunService.Heartbeat, function(dt)
	if destroyed then return end
	batLocoScanT += dt or 0
	if batLocoScanT < 0.05 then return end
	batLocoScanT = 0
	local ch = lp.Character
	if not ch then return end
	local hum = ch:FindFirstChildOfClass("Humanoid")
	local animator = hum and hum:FindFirstChildOfClass("Animator")
	if not (hum and animator and hum.Health > 0) then return end
	local r = batRecFor(animator)
	local tool = ch:FindFirstChild(BatSwing.ToolName)
	if not tool or tool:GetAttribute(PREVIEW_ATTR) then
		stopBatLocoExcept(animator, nil, nil, BatSwing.LocoFadeOut)
		return
	end
	local root = ch:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local swingPlaying = false
	if r.track then
		local okP, pl = pcall(function() return r.track.IsPlaying end)
		swingPlaying = okP and pl or false
	end
	if swingPlaying or os.clock() - (BatSwing.LastSwingAt or 0) <= 0.55 then
		stopBatLocoExcept(animator, nil, nil, BatSwing.LocoFadeOut) -- swing owns the pose (also stopped instantly in playBatSwing)
		return
	end
	local st = hum:GetState()
	local vel = root.AssemblyLinearVelocity
	local horiz = Vector3.new(vel.X, 0, vel.Z).Magnitude
	if st == Enum.HumanoidStateType.Climbing then
		applyBatGrip(ch, "Main")
		stopBatLocoExcept(animator, "Climb", nil, BatSwing.LocoFadeOut)
		playBatLocoSlot(animator, r, "Climb", 1, math.clamp(math.abs(vel.Y) / math.max(BatSwing.LocoClimbRefSpeed or 8, 0.01), 0.4, 2.5))
	elseif st == Enum.HumanoidStateType.Jumping then
		applyBatGrip(ch, "Main")
		stopBatLocoExcept(animator, "Jump", nil, BatSwing.LocoFadeOut)
		playBatLocoSlot(animator, r, "Jump", 1, 1)
	elseif st == Enum.HumanoidStateType.Freefall or st == Enum.HumanoidStateType.FallingDown then
		applyBatGrip(ch, "Main")
		stopBatLocoExcept(animator, "Fall", nil, BatSwing.LocoFadeOut)
		playBatLocoSlot(animator, r, "Fall", 1, 1)
	elseif (st == Enum.HumanoidStateType.Running or st == Enum.HumanoidStateType.Landed)
		and hum.FloorMaterial ~= Enum.Material.Air
		and horiz > math.max(BatSwing.LocoMoveSpeed or 1.5, 0.01) then
		applyBatGrip(ch, "Main")
		stopBatLocoExcept(animator, "Walk", "Run", BatSwing.LocoFadeOut)
		local runW = batLocoSmooth((horiz - (BatSwing.LocoWalkMaxSpeed or 8)) / math.max((BatSwing.LocoRunFullSpeed or 16) - (BatSwing.LocoWalkMaxSpeed or 8), 0.01))
		playBatLocoSlot(animator, r, "Walk", math.max(1 - runW, 0.001), math.clamp(horiz / math.max(BatSwing.LocoWalkRefSpeed or 8, 0.01), 0.4, 2.5))
		playBatLocoSlot(animator, r, "Run", math.max(runW, 0.001), math.clamp(horiz / math.max(BatSwing.LocoRunRefSpeed or 16, 0.01), 0.4, 2.5))
	else
		stopBatLocoExcept(animator, nil, nil, BatSwing.LocoFadeOut) -- standing (stance/idle watcher), swimming, seated, etc.
	end
end)
-- gold shine watcher: local clones only (never replicated -- script users only). Local player: attach
-- whenever the real Top1Bat is held. Other players: attach only after this client sees one of this
-- script's replicated tracks on them (see GOLD comment above). Shimmer/light/glints update every frame.
local function batScriptTrackPlaying(animator)
	if not animator then return false end
	local ids = { BatSwing.StanceInnerId, BatSwing.IdleInnerId, BatSwing.InnerId }
	for _, idNum in pairs(BatSwing.LocoIds) do ids[#ids + 1] = idNum end
	for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
		local anim = tr.Animation
		if anim then
			for _, idNum in ipairs(ids) do
				if idNum and anim.AnimationId:find(tostring(idNum), 1, true) then return true end
			end
		end
	end
	return false
end
local function attachBatGold(tool)
	if not BatSwing.GoldEnabled or not tool or batGoldRecords[tool] then return end
	local rec = { parts = {}, phase = math.random() * 6.283, nextGlint = os.clock() + 1 + math.random() * 3 }
	local mainOv = nil
	for _, part in ipairs(tool:GetDescendants()) do
		if part:IsA("BasePart") and (part.Name == "Cylinder" or part.Name == "Cylinder.001" or part.Name == "Handle") then
			local ov = part:Clone()
			ov.Name = "WPGoldBat"
			for _, d in ipairs(ov:GetDescendants()) do
				if d:IsA("BaseScript") or d:IsA("Sound") then d:Destroy() end
			end
			ov.Size = part.Size * 1.05
			ov.Color = BatSwing.GoldColor
			ov.Material = Enum.Material.Foil
			ov.Reflectance = BatSwing.GoldReflectance or 0.3
			ov.Transparency = BatSwing.GoldTransparency or 0.38
			ov.Anchored = false
			ov.CanCollide, ov.CanTouch, ov.CanQuery, ov.Massless, ov.CastShadow = false, false, false, true, false
			ov.CFrame = part.CFrame
			local w = Instance.new("Weld")
			w.Part0, w.Part1 = part, ov
			w.C0 = part.CFrame:Inverse() * ov.CFrame
			w.C1 = CFrame.new()
			w.Parent = ov
			ov.Parent = tool
			rec.parts[#rec.parts + 1] = ov
			if part.Name == "Cylinder" then mainOv = ov end
		end
	end
	if #rec.parts == 0 then return end
	mainOv = mainOv or rec.parts[1]
	do
		local att = Instance.new("Attachment")
		att.Parent = mainOv
		local li = Instance.new("PointLight")
		li.Color = BatSwing.GoldColor
		li.Range = BatSwing.GoldLightRange or 9
		li.Brightness = BatSwing.GoldLightBrightness or 0.6
		li.Shadows = false
		li.Parent = att
		rec.light = li
	end
	do
		-- star sparkles, NOT BlinkSpark (its sprite is a lightning bolt -- retinting it gold still reads as lightning)
		local fx = RS:FindFirstChild("Effects")
		local function findEm(parent, name)
			local e = parent and parent:FindFirstChild(name, true)
			return (e and e:IsA("ParticleEmitter")) and e or nil
		end
		local src = findEm(fx and fx:FindFirstChild("VIPCrown"), "CrownStars")
			or findEm(fx and fx:FindFirstChild("SailorSpatula"), "Star30")
			or findEm(fx and fx:FindFirstChild("LightningFork"), "BlinkSpark")
		if src then
			local em = src:Clone()
			em.Color = ColorSequence.new(BatSwing.GoldColor)
			em.Rate = BatSwing.GoldSparkleRate or 3
			em.Lifetime = NumberRange.new(0.7, 1.2)
			em.Speed = NumberRange.new(0.4, 1.2)
			em.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.85), NumberSequenceKeypoint.new(1, 0) })
			em.Enabled = true
			em.Parent = mainOv
			rec.emitter = em
		end
	end
	batGoldRecords[tool] = rec
end
local batGoldScanT = 0
connect(RunService.Heartbeat, function(dt)
	if destroyed then return end
	if not BatSwing.GoldEnabled then
		for tool, rec in pairs(batGoldRecords) do
			batGoldRecords[tool] = nil
			for _, ov in ipairs(rec.parts or {}) do if ov.Parent then ov:Destroy() end end
		end
		return
	end
	local now = os.clock()
	for tool, rec in pairs(batGoldRecords) do
		if not tool.Parent then
			batGoldRecords[tool] = nil
		else
			local shimmer = math.clamp((BatSwing.GoldTransparency or 0.38) + (BatSwing.GoldShimmer or 0.22) * math.sin(now * 2.2 + rec.phase), 0.05, 0.9)
			for _, ov in ipairs(rec.parts) do if ov.Parent then ov.Transparency = shimmer end end
			if rec.light and rec.light.Parent then rec.light.Brightness = (BatSwing.GoldLightBrightness or 0.6) * (0.75 + 0.25 * math.sin(now * 2.2 + rec.phase + 1)) end
			if rec.emitter and rec.emitter.Parent and now >= (rec.nextGlint or 0) then
				rec.nextGlint = now + 1.2 + math.random() * 1.6
				pcall(function() rec.emitter:Emit(BatSwing.GoldBurst or 3) end)
			end
		end
	end
	batGoldScanT += dt or 0
	if batGoldScanT < 0.15 then return end
	batGoldScanT = 0
	local lch = lp.Character
	if lch then
		local tl = lch:FindFirstChild(BatSwing.ToolName)
		if tl and not tl:GetAttribute(PREVIEW_ATTR) then attachBatGold(tl) end
	end
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= lp and p.Character then
			local t = p.Character:FindFirstChild(BatSwing.ToolName)
			if t and not t:GetAttribute(PREVIEW_ATTR) then
				if BatSwing.ScriptUsers and BatSwing.ScriptUsers[p] then
					attachBatGold(t)
				else
					local hum = p.Character:FindFirstChildOfClass("Humanoid")
					local animator = hum and hum:FindFirstChildOfClass("Animator")
					if animator and batScriptTrackPlaying(animator) then
						if not BatSwing.ScriptUsers then BatSwing.ScriptUsers = setmetatable({}, { __mode = "k" }) end
						BatSwing.ScriptUsers[p] = true
						attachBatGold(t)
					end
				end
			end
		end
	end
end)
-- ===== runaway fling as seen by the other script users =====
-- Nothing is sent: runaways are the same ClientNPCs models (Name = NpcId) on every client, and a script user's
-- bat-swing track replicates, so each viewer runs the fling (bonk + ragdoll) itself. A catch confirmed by the game
-- (IsRunaway turning false right after the swing) covers the case where replication lag makes the box miss here.
do
	local runService = game:GetService("RunService")
	local HIT_AT = 0.233 -- "Hit" marker time in the stock swing 76610074501575 (read from its KeyframeSequence)
	local CATCH_UNTIL = HIT_AT + 0.6 -- wait this long for the server's catch (uncalibrated)
	local flungAt = setmetatable({}, { __mode = "k" })
	local swingAt = setmetatable({}, { __mode = "k" })
	BatSwing.RemoteFlingStats = { swings = 0, launches = 0, caught = 0 }

	local function runawaysIn(folder, cf, size)
		local params = OverlapParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = { folder }
		local found = {}
		for _, part in ipairs(workspace:GetPartBoundsInBox(cf, size, params)) do
			local m = part:FindFirstAncestorOfClass("Model")
			if m and m.Parent == folder and m:GetAttribute("IsRunaway") == true then found[m] = true end
		end
		return found
	end

	BatSwing.RemoteSwing = function(p)
		if not BatSwing.FlingEnabled or os.clock() - (swingAt[p] or 0) < 0.3 then return end
		swingAt[p] = os.clock()
		BatSwing.RemoteFlingStats.swings += 1
		local owner = getgenv().WeaponPreview
		task.spawn(function()
			local started = os.clock()
			local near, hitTested = {}, false
			local function launch(m, from)
				near[m] = nil
				local active = BatSwing.FlingActive
				if (active and active[m]) or os.clock() - (flungAt[m] or 0) < 1 then return end
				local hrp = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
				if hrp and BatSwing.FlingModel(m, hrp.Position - from) then
					flungAt[m] = os.clock()
					BatSwing.RemoteFlingStats.launches += 1
				end
			end
			while getgenv().WeaponPreview == owner and BatSwing.FlingEnabled do
				local elapsed = os.clock() - started
				local ch = p.Character
				local root = ch and ch:FindFirstChild("HumanoidRootPart")
				local folder = workspace:FindFirstChild("ClientNPCs")
				if elapsed > CATCH_UNTIL or not (root and folder) then return end
				if not hitTested then
					-- wider than the hit box: these only fling if the game then reports them caught
					for m in pairs(runawaysIn(folder, root.CFrame * CFrame.new(0, 0, -8), Vector3.new(16, 8, 24))) do near[m] = true end
				end
				for m in pairs(near) do
					if m.Parent ~= folder then
						near[m] = nil
					elseif m:GetAttribute("IsRunaway") ~= true then
						BatSwing.RemoteFlingStats.caught += 1
						launch(m, root.Position)
					end
				end
				if not hitTested and elapsed >= HIT_AT then
					hitTested = true
					-- same box as MeleeWeapon.onSwingHit, around the swinger
					for m in pairs(runawaysIn(folder, root.CFrame * CFrame.new(0, 0, -4), Vector3.new(8, 6, 10))) do launch(m, root.Position) end
				end
				runService.Heartbeat:Wait()
			end
		end)
	end
end

-- ===== VIPPan runaway fling as seen by the other script users =====
-- Nothing is sent (same as the bat): runaways are the same ClientNPCs models on every client, so each script user
-- replays the fling itself (ragdoll + pan's own clang at the NPC, since the game's clang only plays on the
-- swinger's client) when it
-- launches. The trigger differs from the bat: VIPPan has no
-- script-only swing track, so the signal is the stock swing track (76610074501575, played on the swinger's own
-- Animator by the game, so it replicates to everyone) STARTING while that player holds a real VIPPan -- in either
-- form, Transformed is not checked. A vanilla VIPPan owner's connecting swing therefore also replays here; that is
-- intentional, the launch below is only ever confirmed by the game's own box/catch (same tests as the bat remote).
do
	local runService = game:GetService("RunService")
	local HIT_AT = PanSwing.HitAt -- "Hit" marker time in the stock swing (same clip as the bat's)
	local CATCH_UNTIL = HIT_AT + PanSwing.CatchWait -- wait this long for the server's catch (uncalibrated, as the bat's)
	local flungAt = setmetatable({}, { __mode = "k" })
	local swingAt = setmetatable({}, { __mode = "k" })

	local function runawaysIn(folder, cf, size)
		local params = OverlapParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = { folder }
		local found = {}
		for _, part in ipairs(workspace:GetPartBoundsInBox(cf, size, params)) do
			local m = part:FindFirstAncestorOfClass("Model")
			if m and m.Parent == folder and m:GetAttribute("IsRunaway") == true then found[m] = true end
		end
		return found
	end

	PanSwing.RemoteSwing = function(p)
		if not PanSwing.FlingEnabled or os.clock() - (swingAt[p] or 0) < 0.3 then return end
		swingAt[p] = os.clock()
		PanSwing.RemoteFlingStats.swings += 1
		local owner = getgenv().WeaponPreview
		task.spawn(function()
			local started = os.clock()
			local near, hitTested = {}, false
			local function launch(m, from)
				near[m] = nil
				local active = BatSwing.FlingActive
				if (active and active[m]) or os.clock() - (flungAt[m] or 0) < 1 then return end
				local hrp = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
				if not hrp then return end
				-- other script users hear the pan's OWN clang at the NPC (the game's clang only plays on the
				-- swinger's client and fades with distance): read the swinger's actual Hit sound when present
				-- (same sound in both forms), fall back to PanSwing's measured id. Local hits stay silent.
				local panSound, hitSnd
				if PanSwing.FlingRemoteSound then
					local ch2 = p.Character
					local tool2 = ch2 and ch2:FindFirstChild(PanSwing.ToolName)
					local handle2 = tool2 and tool2:FindFirstChild("Handle")
					hitSnd = handle2 and handle2:FindFirstChild("Hit")
					panSound = { id = (hitSnd and hitSnd:IsA("Sound") and hitSnd.SoundId) or PanSwing.FlingHitSoundId, volume = PanSwing.FlingHitSoundVolume }
				end
				local opts = panSound and { panSound = panSound } or { silent = PanSwing.FlingSilent }
				if batFlingLaunch(m, hrp.Position - from, opts) then
					flungAt[m] = os.clock()
					PanSwing.RemoteFlingStats.launches += 1
					if panSound and hitSnd and hitSnd:IsA("Sound") and hitSnd.Parent then
						-- viewer-local only: stop the replicated clang so it doesn't double with the replay at the NPC
						pcall(function() hitSnd:Stop() end)
						task.defer(function() if hitSnd.Parent then pcall(function() hitSnd:Stop() end) end end)
					end
				end
			end
			while getgenv().WeaponPreview == owner and PanSwing.FlingEnabled do
				local elapsed = os.clock() - started
				local ch = p.Character
				local root = ch and ch:FindFirstChild("HumanoidRootPart")
				local folder = workspace:FindFirstChild("ClientNPCs")
				if elapsed > CATCH_UNTIL or not (root and folder) then return end
				if not hitTested then
					-- wider than the hit box: these only fling if the game then reports them caught
					for m in pairs(runawaysIn(folder, root.CFrame * CFrame.new(0, 0, -8), Vector3.new(16, 8, 24))) do near[m] = true end
				end
				for m in pairs(near) do
					if m.Parent ~= folder then
						near[m] = nil
					elseif m:GetAttribute("IsRunaway") ~= true then
						PanSwing.RemoteFlingStats.caught += 1
						launch(m, root.Position)
					end
				end
				if not hitTested and elapsed >= HIT_AT then
					hitTested = true
					-- same box as MeleeWeapon.onSwingHit, around the swinger
					for m in pairs(runawaysIn(folder, root.CFrame * CFrame.new(0, 0, -4), Vector3.new(8, 6, 10))) do launch(m, root.Position) end
				end
				runService.Heartbeat:Wait()
			end
		end)
	end
end

-- remote (future FX/SFX): a script user's bat-swing track replicating onto their character is the ONLY
-- swing signal a vanilla Top1Bat never produces, so keying future FX off it keeps them script-users only.
-- For now this only stamps LastRemoteSwing; it spawns nothing.
local function watchBatRemotePlayer(p)
	if p == lp then return end
	local function watchChar(ch)
		task.spawn(function()
			local hum = ch:WaitForChild("Humanoid", 10)
			local animator = hum and (hum:FindFirstChildOfClass("Animator") or hum:WaitForChild("Animator", 5))
			if not animator or destroyed then return end
			local function onTrack(track)
				if destroyed then return end
				local anim = track and track.Animation
				if anim and anim.AnimationId:find(BatSwing.InnerId, 1, true) then
					BatSwing.LastRemoteSwing[p] = os.clock() -- FUTURE: spawn this swing's FX/SFX here (local to this client only)
				end
			end
			for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do pcall(onTrack, tr) end
			connect(animator.AnimationPlayed, function(track)
				onTrack(track)
				local anim = track and track.Animation
				if not destroyed and anim and anim.AnimationId:find(BatSwing.InnerId, 1, true) then BatSwing.RemoteSwing(p) end
			end)
		end)
	end
	connect(p.CharacterAdded, watchChar)
	if p.Character then watchChar(p.Character) end
end
connect(Players.PlayerAdded, watchBatRemotePlayer)
for _, p in ipairs(Players:GetPlayers()) do watchBatRemotePlayer(p) end

-- remote VIPPan watcher: another player's stock swing track replicating while they hold a real VIPPan (either form)
-- IS the pan swing signal (see the PanSwing.RemoteSwing block above). Local swings are handled by the marker hook.
local function watchPanRemotePlayer(p)
	if p == lp then return end
	local function watchChar(ch)
		task.spawn(function()
			local hum = ch:WaitForChild("Humanoid", 10)
			local animator = hum and (hum:FindFirstChildOfClass("Animator") or hum:WaitForChild("Animator", 5))
			if not animator or destroyed then return end
			connect(animator.AnimationPlayed, function(track)
				if destroyed then return end
				local anim = track and track.Animation
				if not (anim and anim.AnimationId:find(PanSwing.OrigSwingId, 1, true)) then return end
				local tool = ch:FindFirstChild(PanSwing.ToolName)
				if not tool or tool:GetAttribute(PREVIEW_ATTR) then return end -- real VIPPan held (Transformed or not)
				PanSwing.RemoteSwing(p)
			end)
		end)
	end
	connect(p.CharacterAdded, watchChar)
	if p.Character then watchChar(p.Character) end
end
connect(Players.PlayerAdded, watchPanRemotePlayer)
for _, p in ipairs(Players:GetPlayers()) do watchPanRemotePlayer(p) end

-- ===== start (no GUI) =====
local function onCharacter(char)
	watchAnimator(char)
	watchBatAnimator(char)
	watchPanAnimator(char)
end

local function destroy()
	if destroyed then return end
	destroyed = true
	if flight.BatSwing and flight.BatSwing.StopAll then pcall(flight.BatSwing.StopAll) end
	if flight.Destroy then pcall(flight.Destroy) end
	if env.InspectCamera then env.InspectCamera.Stop() end
	removePreviews(true)
	for _, c in ipairs(conns) do c:Disconnect() end
	table.clear(conns)
	if env.WeaponPreview == api then env.WeaponPreview = nil end
end

api = {
	Destroy = destroy,
	List = function() return { FORK_NAME } end,
	Give = function() return givePreview() ~= nil end,
	Equip = function(label)
		if label ~= nil and label ~= FORK_NAME then return false, "only the Lightning Fork is available" end
		local hum = humanoid()
		if not hum then return false, "no character" end
		local tool = realTool(FORK_NAME) or givePreview()
		if not tool then return false, "Lightning Fork not available" end
		hum:EquipTool(tool)
		return true, "equipped " .. FORK_NAME
	end,
	Form = function(label, transformed)
		local held = heldPreview()
		if not held or held:GetAttribute(KEY_ATTR) ~= (label or FORK_NAME) then return false, "not holding the preview fork" end
		return applyForm(held, transformed)
	end,
	Remove = function() removePreviews() end,
	Flight = flight,
}
env.WeaponPreview = api

if lp.Character then onCharacter(lp.Character) end
connect(lp.CharacterAdded, onCharacter)

-- the fork goes into the Backpack right away, and is put back whenever it is missing (respawn, or the game clearing the Backpack)
task.spawn(function()
	while not destroyed do
		local hum = humanoid()
		if hum and hum.Health > 0 and backpack() then pcall(givePreview) pcall(watchShootSound) pcall(cleanupOldCaneFx) end
		task.wait(1)
	end
end)

-- ===== Top1Bat swing sound (script users only) =====
-- Each script user's client creates the sound itself when it sees the bat-swing track (BatSwing.InnerId) on a
-- player, so players without this script never hear it. The stock Swing sound is muted locally on script users' bats.
;(function()
	local env = getgenv()
	if env.WP_BatSfx then env.WP_BatSfx.Destroy() end
	local owner = env.WeaponPreview
	local bat = owner and owner.Flight and owner.Flight.BatSwing
	if not bat then return end

	local Players = game:GetService("Players")
	local Debris = game:GetService("Debris")
	local lp = Players.LocalPlayer

	bat.SwingSoundId = bat.SwingSoundId or "rbxassetid://106174494950802"
	bat.SwingSoundVolume = bat.SwingSoundVolume or 0.8
	bat.SwingSoundRange = bat.SwingSoundRange or 80
	if bat.MuteStockSwing == nil then bat.MuteStockSwing = true end
	bat.ScriptUsers = bat.ScriptUsers or setmetatable({}, { __mode = "k" })

	local template = Instance.new("Sound")
	template.Name = "WP_BatSwingSfx"
	template.SoundId = bat.SwingSoundId
	template.RollOffMode = Enum.RollOffMode.InverseTapered
	template.RollOffMinDistance = 10
	template.Parent = game:GetService("SoundService")

	local conns, watched = {}, setmetatable({}, { __mode = "k" })
	local muted = setmetatable({}, { __mode = "k" }) -- stock Sound -> volume before muting
	local lastPlayed = setmetatable({}, { __mode = "k" })
	local api = { Plays = 0 }
	local function connect(signal, fn)
		conns[#conns + 1] = signal:Connect(fn)
	end

	local function batOf(p)
		local tool = p.Character and p.Character:FindFirstChild(bat.ToolName)
		if tool and not tool:GetAttribute("WP_Preview") then return tool end
		return nil
	end

	local function muteStock(tool)
		local s = tool:FindFirstChild("Swing")
		-- only once the replacement has loaded, so a failed asset never leaves the swing silent
		if not (bat.MuteStockSwing and template.IsLoaded and s and s:IsA("Sound")) then return end
		if s.Volume > 0 then
			muted[s] = s.Volume
			s.Volume = 0
		end
	end

	local function playSwing(p)
		local tool = batOf(p)
		local handle = tool and tool:FindFirstChild("Handle")
		if not handle then return end
		if os.clock() - (lastPlayed[p] or 0) < 0.2 then return end
		lastPlayed[p] = os.clock()
		muteStock(tool)
		local s = template:Clone()
		s.Volume = bat.SwingSoundVolume
		s.RollOffMaxDistance = bat.SwingSoundRange
		s.Parent = handle
		s:Play()
		Debris:AddItem(s, 4)
		api.Plays += 1
	end

	local function watchCharacter(p, char)
		task.spawn(function()
			local hum = char:WaitForChild("Humanoid", 10)
			local animator = hum and (hum:FindFirstChildOfClass("Animator") or hum:WaitForChild("Animator", 5))
			if not animator or watched[animator] or env.WP_BatSfx ~= api then return end
			watched[animator] = true
			connect(animator.AnimationPlayed, function(track)
				local anim = track.Animation
				if not (anim and anim.AnimationId:find(bat.InnerId, 1, true)) then return end
				if p ~= lp then bat.ScriptUsers[p] = true end
				playSwing(p)
			end)
		end)
	end

	local function watchPlayer(p)
		connect(p.CharacterAdded, function(char) watchCharacter(p, char) end)
		if p.Character then watchCharacter(p, p.Character) end
	end

	function api.Destroy()
		for _, c in ipairs(conns) do c:Disconnect() end
		table.clear(conns)
		for s, volume in pairs(muted) do
			if s.Parent then s.Volume = volume end
		end
		template:Destroy()
		if env.WP_BatSfx == api then env.WP_BatSfx = nil end
	end
	env.WP_BatSfx = api

	connect(Players.PlayerAdded, watchPlayer)
	for _, p in ipairs(Players:GetPlayers()) do watchPlayer(p) end

	connect(game:GetService("RunService").Heartbeat, function()
		if env.WeaponPreview ~= owner then api.Destroy() return end
		for _, p in ipairs(Players:GetPlayers()) do
			if p == lp or bat.ScriptUsers[p] then
				local tool = batOf(p)
				if tool then muteStock(tool) end
			end
		end
	end)
end)()

-- ===== Top1Bat for script users who do not own one =====
-- The bat is a client clone: the server never gets it, so it cannot hit anything. Other script users cannot receive
-- that clone, so each viewer builds its own copy on a character that plays this script's bat tracks and has no bat.
;(function()
	local env = getgenv()
	if env.WP_BatGive then env.WP_BatGive.Destroy() end
	local owner = env.WeaponPreview
	local bat = owner and owner.Flight and owner.Flight.BatSwing
	if not bat then return end

	local Players = game:GetService("Players")
	local RS = game:GetService("ReplicatedStorage")
	local lp = Players.LocalPlayer
	local NAME = bat.ToolName
	local CLONE, GHOST = "WP_BatClone", "WP_BatGhost" -- not WP_Preview: the bat code must treat the clone as a real bat

	local api = { Paused = false }
	local ghosts = {} -- Player -> { model, char, seen }

	local function template()
		local folder = RS:FindFirstChild("Tools")
		local t = folder and folder:FindFirstChild(NAME, true)
		return (t and t:IsA("Tool")) and t or nil
	end

	local function strip(inst) -- the game's ClientPanHandler would fire server remotes for a tool the server never gave
		for _, d in ipairs(inst:GetDescendants()) do
			if d:IsA("LuaSourceContainer") then d:Destroy() end
		end
	end

	-- the owned bat gets its speed from ClientPanHandler (MeleeWeapon.setup), which strip() removes from the clone
	local function equippedSpeed()
		local ok, speed = pcall(function()
			return require(RS.Modules.MeleeWeaponConfig)[NAME].equippedWalkSpeed
		end)
		return ok and type(speed) == "number" and speed or 24
	end

	local function setWalkSpeed(speed)
		local char = lp.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed = speed end
	end

	local function dropClone(t) -- Destroy can disconnect Unequipped before it runs, so reset the speed here
		if t.Parent == lp.Character then setWalkSpeed(16) end
		t:Destroy()
	end

	function api.MakeTool()
		local src = template()
		if not src then return nil end
		local tool = src:Clone()
		strip(tool)
		tool:SetAttribute(CLONE, true)
		tool.Equipped:Connect(function() setWalkSpeed(equippedSpeed()) end)
		tool.Unequipped:Connect(function() setWalkSpeed(16) end) -- stock unequip value
		local readyAt = 0
		tool.Activated:Connect(function()
			local char = tool.Parent
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local animator = hum and hum:FindFirstChildOfClass("Animator")
			local anim = tool:FindFirstChild("Animation")
			if not (animator and anim and hum.Health > 0) or os.clock() < readyAt then return end
			readyAt = os.clock() + 0.5 -- stock cooldown
			-- playing the stock track is what triggers the script's bat swing, the same as with an owned bat
			local track = animator:LoadAnimation(anim)
			track:Play()
			local sound = tool:FindFirstChild("Swing")
			if sound and sound:IsA("Sound") then sound:Play() end
		end)
		return tool
	end

	local function sync()
		local bp = lp:FindFirstChildOfClass("Backpack")
		local char = lp.Character
		if not (bp and char) or api.Paused then return end
		local real, clones = false, {}
		for _, holder in ipairs({ bp, char }) do
			for _, t in ipairs(holder:GetChildren()) do
				if t.Name == NAME and t:IsA("Tool") then
					if t:GetAttribute(CLONE) then table.insert(clones, t) else real = true end
				end
			end
		end
		if real then
			for _, t in ipairs(clones) do dropClone(t) end
		elseif #clones == 0 then
			local tool = api.MakeTool()
			if tool then tool.Parent = bp end
		end
	end

	-- Walk/Run/Jump/Fall and the idle clips are public packs, so ids the avatar's own Animate script uses do not count
	local function playsBatTrack(char, animator)
		local ids = {}
		for _, id in ipairs({ bat.InnerId, bat.IdleInnerId, bat.StanceInnerId }) do ids[tostring(id)] = true end
		for _, id in pairs(bat.LocoIds) do ids[tostring(id)] = true end
		local animate = char:FindFirstChild("Animate")
		if animate then
			for _, d in ipairs(animate:GetDescendants()) do
				if d:IsA("Animation") then ids[d.AnimationId:match("%d+") or ""] = nil end
			end
		end
		for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
			local anim = track.Animation
			if anim and ids[anim.AnimationId:match("%d+") or ""] then return true end
		end
		return false
	end

	local function dropGhost(p)
		local g = ghosts[p]
		if g then g.model:Destroy() ghosts[p] = nil end
	end

	function api.MakeGhost(char)
		local src = template()
		local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
		if not (src and hand) then return nil end
		local tool = src:Clone()
		strip(tool)
		local model = Instance.new("Model")
		model.Name = NAME
		model:SetAttribute(GHOST, true)
		for _, c in ipairs(tool:GetChildren()) do c.Parent = model end
		local grip = tool.Grip
		tool:Destroy()
		local handle = model:FindFirstChild("Handle")
		if not handle then model:Destroy() return nil end
		for _, d in ipairs(model:GetDescendants()) do
			if d:IsA("BasePart") then
				d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery, d.Massless = false, false, false, false, true
			end
		end
		local att = hand:FindFirstChild("RightGripAttachment")
		local weld = Instance.new("Weld")
		weld.Name = "WP_GhostGrip"
		weld.Part0, weld.Part1 = hand, handle
		weld.C0 = att and att.CFrame or bat.GripAuthoredC0
		weld.C1 = grip
		weld.Parent = handle
		model.Parent = char
		return model
	end

	local conn
	local scanAt, syncAt = 0, os.clock() + 2
	conn = game:GetService("RunService").Heartbeat:Connect(function()
		if env.WeaponPreview ~= owner then api.Destroy() return end
		local now = os.clock()
		if now >= syncAt then syncAt = now + 1 sync() end
		if now < scanAt then return end
		scanAt = now + 0.15
		for p in pairs(ghosts) do
			if p.Parent ~= Players then dropGhost(p) end
		end
		for _, p in ipairs(Players:GetPlayers()) do
			local char = p ~= lp and p.Character
			if not char then continue end
			local g = ghosts[p]
			if g and (g.char ~= char or g.model.Parent ~= char) then dropGhost(p) g = nil end
			local hum = char:FindFirstChildOfClass("Humanoid")
			local animator = hum and hum:FindFirstChildOfClass("Animator")
			local realBat = char:FindFirstChild(NAME)
			if realBat and realBat:IsA("Tool") then
				dropGhost(p)
			elseif animator and playsBatTrack(char, animator) then
				if not g then
					local model = api.MakeGhost(char)
					if model then
						g = { model = model, char = char }
						ghosts[p] = g
					end
				end
				if g then g.seen = now end
			elseif g and now - g.seen > 0.6 then
				dropGhost(p)
			end
		end
	end)

	function api.Destroy()
		conn:Disconnect()
		for p in pairs(ghosts) do dropGhost(p) end
		for _, holder in ipairs({ lp:FindFirstChildOfClass("Backpack"), lp.Character }) do
			for _, t in ipairs(holder:GetChildren()) do
				if t:GetAttribute(CLONE) then dropClone(t) end
			end
		end
		if env.WP_BatGive == api then env.WP_BatGive = nil end
	end
	env.WP_BatGive = api
end)()
