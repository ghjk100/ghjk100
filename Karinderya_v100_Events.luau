local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")

local env = (getgenv and getgenv()) or _G
if env.KarinderyaWorkers then
    pcall(env.KarinderyaWorkers.Destroy or env.KarinderyaWorkers.StopAll)
end

if env.KarinderyaAngpao and env.KarinderyaAngpao.Stop then
    pcall(env.KarinderyaAngpao.Stop)
end

for _, standaloneName in ipairs({"AutoCarol", "CarollingAutoPerfect"}) do
    local standalone = env[standaloneName]
    if type(standalone) == "table" and type(standalone.Destroy) == "function" then
        pcall(standalone.Destroy)
    end
end

local generation = (env.KarinderyaWorkersGeneration or 0) + 1
env.KarinderyaWorkersGeneration = generation
local function isStale()
    return env.KarinderyaWorkersGeneration ~= generation
end

local CONFIG = {
    AutoStart = false,
    Reroll = {
        Enabled = false,

        Roles = {Dishwasher = true},
        Rarity = "Mythical",

        StopWhenPresent = true,
        AutoHire = true,
        MaxRolls = 200,
        MaxRollCost = 20000,
        MinCashReserve = 0,
        RollDelayMin = 0.6,
        RollDelayMax = 1.2,
        SettleWait = 0.6,
        MaxErrors = 5,
        MaxUnchangedRolls = 4,
        WatchPoll = 4,
        EmptyPoolPoll = 3,
        HireRetryDelay = 15,
        PauseRetryDelay = 20,
    },
    WakeBot = {
        Enabled = true,
        WeaponName = "Pan",
        StandDistance = 3,
        PollInterval = 0.25,
        SwingGap = 0.6,
        MaxSwingsPerWorker = 6,
        WakeConfirmTimeout = 1.2,
        ReturnToOrigin = true,
        SkipSeconds = 15,
    },
    Angpao = {
        Enabled = true,
        Mode = "teleport",
        FolderName = "AngpaoLocal",
        NamePattern = "^Angpao%d+$",
        MoveSpeed = 150,
        SpeedJitter = 0.2,
        StandOffset = Vector3.new(0, 3, 0),
        SettleTime = 0.25,
        MaxSettleTime = 0.8,
        SendCollect = true,
        ConfirmTimeout = 0.15,
        MaxSends = 10,
        ReturnToOrigin = true,
        MaxSessionSeconds = 2.0,
        SessionGap = 0.05,
        MovementTimeout = 8,
        IdlePoll = 0.1,
        SkipSeconds = 20,
        MaxStepDt = 0.1,
    },
    Plot = {
        Mode = "own",
        Active = "own",
        SliceSeconds = 30,
    },
    Calm = {
        Enabled = true,
        ReturnDelay = 4.0,
        ChainRadius = 6,
        LandOnFloor = true,
        AngpaoBatch = 3,
        AngpaoNear = 30,
        AngpaoSession = 60,
    },
    Shop = {
        CallTimeout = 10,
        BuyDelay = 0.15,
        MaxWait = 60,
        RetryDelay = 10,
        PoorPoll = 10,

        Paints = {Selected = false, Items = {}},
        Materials = {Selected = false, Items = {}},
        Tables = {Selected = false, Items = {}},
        Chairs = {Selected = false, Items = {}},
    },
    Trident = {
        Enabled = true,
        Scope = "all",
        WeaponName = "FinalTrident",
        ChosenWeapon = nil, -- explicit UI pick: used for catching instead of the throw/swing preferences below
        Mode = "auto",
        SwingWeaponName = "Pan",
        SwingStandBehind = 2.5,
        SwingGap = 0.6,
        SwingSettle = 0.2,
        SwingTick = 0.05,
        SwingMaxSeconds = 20,
        ThrowSpeed = 65,
        AimSafetyAngleDeg = 4,
        Teleport = true,

        WaitPosition = nil,
        StandDistance = 18,
        ThrowRange = 50,
        SettleAfterTeleport = 0.7,
        ReleaseTimeout = 1.4,
        ThrowRetryDelay = 0.15,
        MaxSpamSeconds = 25,
        WaitForRunawaySeconds = 30,
        PollInterval = 0.15,
        ReturnToOrigin = true,
        RestorePreviousTool = true,
        SkipSeconds = 10,
        LineOfSight = true,
        RepickAfterMisses = 3,
        ThrowThroughNpc = false,
        ReleaseLead = 0.4,
        ObstructedFraction = 0.7,
        AutoUseHeld = true,
        AutoFallbackOwned = true, -- Auto with nothing usable held: use owned weapons (plan) before the Pan fallback
        FallbackWeaponName = "Pan",
    },
    Kitchen = {
        Enabled = true,
        AssignCustomers = true,
        DeliverFood = true,
        CounterPoll = 1.0,
        AssignRetryDelay = 2.0,
        AssignReplyTimeout = 2.0,
        BatchWindow = 3.0,
        MaxDishWait = 4.0,
        ReadyMargin = 0.25,
        ReadyGrace = 1.0,
        SettleTime = 0.15,
        FireGap = 0.05,
        StandOffset = Vector3.new(0, 3, 0),
        PromptReach = 4.5,
        MaxPasses = 3,
        TripCooldown = 1.5,
        MovementTimeout = 4,
        PollInterval = 0.1,
        ReturnToOrigin = true,
        MaxSettleTime = 0.8,
        NaturalStand = true,
        HomeOnRefuse = true,
        HomeRetries = 2,
        LandOnFloor = true,
        StayIfInReach = true,
        InPlaceRetries = 1,
        ServeSkipSeconds = 4,
        HomeWait = 0.35,
    },
    Softdrink = {
        Enabled = true,
        GiveGap = 0.25,
        ReplyTimeout = 5,
        RetryDelay = 0.8,
        MaxRetryDelay = 4,
        Poll = 0.25,
    },
    Ihaw = {
        Enabled = true,
        Ingredient = "IhawBundle",
        StandOffset = Vector3.new(0, 3, 0),
        SettleTime = 0.2,
        FireGap = 0.1,
        ConfirmTimeout = 1.5,
        Linger = 2.0,
        MaxCooksPerTrip = 8,
        MovementTimeout = 4,
        RetryDelay = 2.0,
        Poll = 0.5,
        ReturnToOrigin = true,
    },
    PutoBumbong = {
        Enabled = true,
        Ingredient = "PutoBumbongBundle",
        -- Shared Bibingka/Puto stall: cook whichever item the prompt asks for.
        Expansion = "Extension6",
        Model = "BibingkaPutoBumbong",
        StandOffset = Vector3.new(0, 3, 0),
        SettleTime = 0.2,
        FireGap = 0.1,
        ConfirmTimeout = 1.5,
        Linger = 2.0,
        MaxCooksPerTrip = 8,
        MovementTimeout = 4,
        RetryDelay = 2.0,
        Poll = 0.5,
        ReturnToOrigin = true,
    },
    Fishball = {
        Enabled = true,
        Ingredient = "FishballBundle",
        Expansion = "Extension7",
        Model = "Fishballan",
        StandOffset = Vector3.new(0, 3, 0),
        SettleTime = 0.2,
        FireGap = 0.1,
        ConfirmTimeout = 1.5,
        Linger = 2.0,
        MaxCooksPerTrip = 8,
        MovementTimeout = 4,
        RetryDelay = 2.0,
        Poll = 0.5,
        ReturnToOrigin = true,
    },
    DiscordNotify = {
        Enabled = true,
        WebhookUrl = "https://discord.com/api/webhooks/1585544260105535568/Op6497it8xEdst7EE9fwfJeU24AHN_nKzUU6Sk3oCfIkXZ78X67m8wsZR9YkZ0FN-Fmo", -- paste your Discord channel webhook URL here (keep it secret)
        NotifyGoblin = true,
        NotifyAngpao = true,
        PingEveryone = true, -- ping @everyone on every alert (in message content, not the embed)
        PollSeconds = 0.5,
        CooldownSeconds = 120,
        ReArmSeconds = 15,
    },
    ManualCook = {
        Enabled = true,
        RefillBelow = 5,
        UseSilog = true,
        KaninMin = 10,
        RiceBelow = 20,
        RiceSeconds = 20,

        RiceCamera = {Enabled = true, Back = 6.5, Height = 4.0, Settle = 0.25},
        CookCooldown = 1.0,
        Poll = 0.3,
        MovementTimeout = 5,
        ActionGap = 0.15,
        StirGap = 0.4,
        CookStirGap = 0.45,
        CookExactHeat = true,
        StepStall = 6.0,
        MaxSessionSeconds = 200,
        CarryTimeout = 15,
        StoveStandDistance = 3,
        StoveFallback = "slot1",
        StartRetryDelay = 6.0,
        Scoop = true,
        Bussing = true,
        Rice = true, -- auto cook rice task: runs alone, starts as soon as the cooker is available
        LugawMulti = 6,
        PlateCarryMax = 999, -- effectively infinite carry (demand/reserved still bound scooping)
        BatchCarry = true, -- scoop every needed dish type first, then serve all held plates in one trip
        DirtyCarryMax = 10,
        ScoopFailCooldown = 12,
        ServeGap = 0.1,
    },
    SantaGift = {
        Enabled = true,
        MinGifts = 1,
        StandOffset = Vector3.new(0, 3, 0),
        SettleTime = 0.2,
        FireGap = 0.08,
        ConfirmTimeout = 1.0,
        TextSettle = 0.5,
        MaxClaimsPerTrip = 10,
        MovementTimeout = 6,
        RetryDelay = 1.5,
        Poll = 0.25,
        ReturnToOrigin = true,
        TrackAngpao = true,
        BurstFires = 1,
        FurnitureAuditOnStart = true,
    },
    AssignFilter = {
        AssignAll = false,
        SelectedOnly = false,
        Templates = {},
    },
    Grocery = {
        Enabled = true,

        All = true,

        Items = {},
        BuyAtPercent = 50,
        MinCashReserve = 0,
        MaxUnitsPerBuy = 20,
        MaxConcurrent = 3,
        ReplyTimeout = 5,
        RetryDelay = 1.5,
        MaxRetryDelay = 15,
        SettleLock = 2,
        Poll = 1.0,
    },
    Garbage = {
        Enabled = true,
        StandOffset = Vector3.new(0, 3, 0),
        SettleTime = 0.2,
        ArriveMargin = 0.5,
        PromptTimeout = 1.5,
        ConfirmTimeout = 1.0,
        MaxBagsPerTrip = 8,
        MaxMisses = 2,
        MovementTimeout = 4,
        RetryDelay = 2.0,
        Poll = 0.5,
        ReturnToOrigin = true,
    },
    Wash = {
        Enabled = true,
        StandOffset = Vector3.new(0, 3, 0),

        StandPose = {Offset = Vector3.new(-3.79, 0.59, -0.08)},

        AimSettle = 0.25,

        Camera = {Enabled = true, Back = 6.5, Height = 3.0, Side = 2.2, FocusAhead = 1.5, FocusUp = 0.8, MinDistance = 3.5, TweenIn = 0.35},
        SettleTime = 0.2,
        BeginConfirm = 1.0,
        MaxBeginAttempts = 4,
        StartDelay = 0.25, -- wash as soon as the sink has dishes (was 4.0: felt like it never started)
        HoldPoll = 0.1,
        MaxWashSeconds = 120,
        ProgressTimeout = 3.0,
        MaxStalls = 6,
        MovementTimeout = 4,
        RetryDelay = 2.0,
        Poll = 0.25,
        ReturnToOrigin = true,
    },
    Carol = {
        Enabled = true,
        StandOffset = Vector3.new(0, 3, 0),
        SettleTime = 0.4,
        MaxPromptAttempts = 4,
        StartWait = 1.5,
        ResultWait = 15,
        MaxSongSeconds = 90,
        AfterSongWait = 1.0,
        FailCooldown = 20,
        NoStartCooldown = 30,
        GuardRadius = 5,
        MovementTimeout = 30,
        Poll = 1.0,
        ReturnToOrigin = true,
    },
    Events = {
        Xmas = {
            Enabled = true,
            WeaponName = "CandyCane",
            Twirl = false,             -- cane V2/V3 twirl buff; OFF = never re-trigger it (was the transform spam)
            MaxTargetsPerShot = 5,     -- gun: max goblins one shot can splash-hit; shooting spots are scored up to this
            CornerMargin = 55,         -- stand this far past the goblin bounding-box corners when shooting
            GunReplan = 0.75,          -- seconds between shooting-spot scans
            LaneRotateSeconds = 5,     -- roam lanes: move to an equally good lane after this long on one lane
            GunMoveMargin = 60,        -- score gain needed before teleporting to a new shooting spot
            MinShootDistance = 20,     -- prefer an aim cluster at least this far away (tiebreak bonus only)
            PreferCaneV2 = true,
            Method = "auto",
            Region = "game",

            Rings = {10, 20, 40, 80, 160},
            MinSamples = 8,
            ProbeEvery = 8,
            AutoTune = true,
            SwingInterval = 0.5,
            MinInterval = 0.5,     -- game's swing cadence is 0.5s; faster swing remotes are just rejected
            MaxInterval = 1.0,
            VerdictSample = 6,
            HitDelays = {0.35, 0.2, 0},
            NativeInterval = 0.5,
            ShootV3 = true,
            ShootInterval = 0.45,
            ShootRange = 160,
            SplashRadius = 7,
            Reach = 10,
            MaxHitsPerSwing = 60,
            FollowSpeed = 60,
            FollowTeleportDistance = 40,
            SettleTime = 0.25,
            TreeWeight = 1.5,
            TreeNear = 30,
            MovementTimeout = 3,
            EndGrace = 3,
            IdlePoll = 0.4,
            ReturnToOrigin = true,
        },
    },
    AdminAbuse = {

        Rain = {
            Enabled = false,
            StandOffset = Vector3.new(0, 3, 0),
            ClusterRadius = 11,
            ResendGap = 0.12,
            StallSeconds = 0.7,
            AttemptSeconds = 2.5,
            RepickDelay = 2.5,
            MaxSessionSeconds = 4,
            ActiveSessionSeconds = 20,
            SessionGap = 0.05,
            MovementTimeout = 8,
            IdlePoll = 0.1,
            ResyncSeconds = 4,
            ReturnToOrigin = true,
        },
        Double = {
            Enabled = false,
            Poll = 1,
            SettleAfterUse = 1.5,
        },

        Gift = {
            Enabled = true,
            StandOffset = Vector3.new(0, 3, 0),
            ClusterRadius = 11,
            ResendGap = 0.12,
            StallSeconds = 0.7,
            AttemptSeconds = 2.5,
            RepickDelay = 2.5,
            MaxSessionSeconds = 4,
            ActiveSessionSeconds = 20,
            SessionGap = 0.2,
            MovementTimeout = 8,
            IdlePoll = 0.25,
            ResyncSeconds = 4,
            ReturnToOrigin = true,
            ConfirmFallbackExtra = 4,
        },

        Piso = {
            Enabled = true,
            MaxPrice = 99,
            CallTimeout = 5,
            BuyDelay = 0.25,
            MaxFailuresPerItem = 2,
            InactivePoll = 10,
            RetryDelay = 15,
            MaxWait = 20,
        },

        ShopDeals = {
            Enabled = true,
            MaxPrice = 99,
            CallTimeout = 5,
            BuyDelay = 0.2,
            MaxFailuresPerItem = 2,
            RetryDelay = 15,
            MaxWait = 20,
        },

        MerchantDeals = {
            Enabled = true,
            MaxPrice = 99,
            CallTimeout = 5,
            BuyDelay = 0.2,
            MaxFailuresPerItem = 2,
            InactivePoll = 10,
            RetryDelay = 15,
            MaxWait = 20,
        },
    },
    SyncGuard = {
        Enabled = true,
        HidePopups = true,
        ExtraPerReject = 0.06,
        MaxExtra = 0.35,
        DecayPerSecond = 0.4,
        BumpGap = 0.3,
        Backoff = 0.12,
        MaxRejects = 6,
    },
    UI = {
        Enabled = true,
        Library = (env and env.KarinderyaUILibrary) or "windui", -- phone/Delta: getgenv().KarinderyaUILibrary="builtin" skips the GitHub WindUI fetch
        ToggleKey = Enum.KeyCode.RightShift,
        StartVisible = true,
    },
    AntiAFK = {
        Enabled = true,
        Interval = 120,           -- timer BACKUP cadence; primary reset is the Idled event
        NudgeOnIdled = true,
        FallbackInput = true,     -- legacy: fallback now only fires if the primary nudge fails
    },
}

local LocalPlayer = Players.LocalPlayer
local rng = Random.new()
local startedAt = os.clock()
local stats = {
    log = {},
    reroll = {rolls = 0, spent = 0, hires = 0, hired = false, status = "idle", found = nil, seenRarities = {}, seenRoles = {}},
    wake = {woken = 0, failed = 0, status = "idle"},
    angpao = {collected = 0, skipped = 0, status = "idle"},
    trident = {thrown = 0, swings = 0, caught = 0, failed = 0, ignored = 0, status = "idle", trace = {}},
    kitchen = {assigned = 0, rejected = 0, collected = 0, served = 0, trips = 0, failed = 0, status = "idle", assignStatus = "idle", serveStatus = "idle"},
    softdrink = {given = 0, failed = 0, status = "idle", last = ""},
    ihaw = {cooked = 0, failed = 0, status = "idle", last = ""},
    putobumbong = {cooked = 0, failed = 0, status = "idle", last = ""},
    fishball = {cooked = 0, failed = 0, status = "idle", last = ""},
    discordNotify = {goblin = false, angpao = false, sent = 0, failed = 0, status = "idle", last = ""},
    manualcook = {cooked = 0, failed = 0, served = 0, scooped = 0, bussed = 0, riceCooked = 0, status = "idle", last = "", cooking = false, tasks = false, rice = false},
    santaGift = {claimed = 0, failed = 0, status = "idle", last = "", angpao = 0},
    grocery = {bought = 0, spent = 0, failed = 0, status = "idle", last = ""},
    garbage = {thrown = 0, failed = 0, trucks = 0, status = "idle"},
    wash = {trips = 0, washed = 0, failed = 0, status = "idle", counterSeen = false},
    carol = {songs = 0, notes = 0, perfect = 0, good = 0, reward = 0, failed = 0, status = "idle", last = ""},
    antiAfk = {nudges = 0, status = "off"},
}

local function log(msg)
    stats.log[#stats.log + 1] = string.format("[%.1f] %s", os.clock() - startedAt, msg)
    if #stats.log > 60 then
        table.remove(stats.log, 1)
    end
    print("[KarinderyaWorkers] " .. msg)
end

local Remotes = ReplicatedStorage:WaitForChild("Remotes", 15)

stats.syncGuard = (function()
    local SG = CONFIG.SyncGuard
    local guard = {rejected = 0, hidden = 0, lastAt = 0, extra = 0, hidePopups = SG.HidePopups, byOwner = {}}
    local extraStamp, bumpAt = os.clock(), 0
    local conns = {}

    local function isSyncNotice(text)
        return type(text) == "string" and string.find(string.lower(text), "still syncing", 1, true) ~= nil
    end

    function guard.Extra()
        local now = os.clock()
        guard.extra = math.max(0, guard.extra - (now - extraStamp) * SG.DecayPerSecond)
        extraStamp = now
        return guard.extra
    end

    function guard.RejectedSince(clock)
        return guard.lastAt >= clock
    end

    local function onRejected()
        local now = os.clock()
        guard.rejected += 1
        guard.lastAt = now

        local owner = guard.OwnerProbe and guard.OwnerProbe() or "no lock holder"
        guard.byOwner[owner] = (guard.byOwner[owner] or 0) + 1
        if now - bumpAt >= SG.BumpGap then
            bumpAt = now
            guard.Extra()
            guard.extra = math.min(SG.MaxExtra, guard.extra + SG.ExtraPerReject)
        end
    end

    guard.tp = {at = 0, owner = "none", dist = 0, count = 0}
    local TELEPORT_JUMP = 12

    function guard.Destroy()
        for _, connection in ipairs(conns) do
            pcall(function()
                connection:Disconnect()
            end)
        end
        conns = {}
    end

    local lastPos
    local cachedChar, cachedRoot
    table.insert(conns, game:GetService("RunService").Heartbeat:Connect(function()
        local character = LocalPlayer.Character
        local root = cachedRoot
        if character ~= cachedChar or not root or root.Parent ~= character then
            cachedChar = character
            root = character and character:FindFirstChild("HumanoidRootPart") or nil
            cachedRoot = root
            lastPos = nil
        end
        if not root then
            return
        end
        local pos = root.Position
        if lastPos and (pos - lastPos).Magnitude > TELEPORT_JUMP then
            local tp = guard.tp
            tp.at, tp.dist, tp.count = os.clock(), (pos - lastPos).Magnitude, tp.count + 1
            tp.owner = guard.OwnerProbe and guard.OwnerProbe() or "no lock holder"
        end
        lastPos = pos
    end))
    task.spawn(function()
        local folder = Remotes:WaitForChild("Notification", 15)
        local notify = folder and folder:WaitForChild("Notify", 15)
        if notify and not isStale() then
            table.insert(conns, notify.OnClientEvent:Connect(function(text)
                if isSyncNotice(text) then
                    onRejected()
                end
            end))
        end
    end)
    task.spawn(function()
        local gui = LocalPlayer:WaitForChild("PlayerGui", 15):WaitForChild("NotificationGui", 15)
        local frames = gui and gui:WaitForChild("Frames", 15)
        local list = frames and frames:WaitForChild("Notifications", 15)
        if list and not isStale() then
            table.insert(conns, list.ChildAdded:Connect(function(child)
                if guard.hidePopups and child:IsA("TextLabel") and isSyncNotice(child.Text) then
                    guard.hidden += 1
                    task.defer(function()
                        pcall(function()
                            child:Destroy()
                        end)
                    end)
                end
            end))
        end
    end)
    return guard
end)()

local WorkerRemotes = Remotes:WaitForChild("WorkerRemotes", 10)
local RollWorker = WorkerRemotes:WaitForChild("RollWorker", 10)
local HireWorker = WorkerRemotes:WaitForChild("HireWorker", 10)
local GetWaitingWorkers = WorkerRemotes:WaitForChild("GetWaitingWorkers", 10)
local WorkerConfig = require(ReplicatedStorage:WaitForChild("Modules", 10):WaitForChild("WorkerConfig", 10))
local CounterRemotes = Remotes:WaitForChild("CounterRemotes", 10)
local GetCounterInfo = CounterRemotes:WaitForChild("GetCounterInfo", 10)
local AssignNPC = CounterRemotes:WaitForChild("AssignNPC", 10)
local CounterActionResult = CounterRemotes:WaitForChild("CounterActionResult", 10)
local CounterSnapshot = CounterRemotes:WaitForChild("CounterSnapshot", 10)
local KitchenRemotes = Remotes:WaitForChild("KitchenRemotes", 10)
local StoveCookingStarted = KitchenRemotes:WaitForChild("StoveCookingStarted", 10)
local StoveCookingFinished = KitchenRemotes:WaitForChild("StoveCookingFinished", 10)
local NPCRemotes = Remotes:WaitForChild("NPCRemotes", 10)
local NPCArrivedAtSpot1 = NPCRemotes:WaitForChild("NPCArrivedAtSpot1", 10)
local NPCDespawned = NPCRemotes:WaitForChild("NPCDespawned", 10)
local SoftdrinkOrdersUpdated = NPCRemotes:WaitForChild("SoftdrinkOrdersUpdated", 10)
local GiveSoftdrink = Remotes:WaitForChild("ShopRemotes", 10):WaitForChild("GiveSoftdrink", 10)
local WorkerShiftEnded = WorkerRemotes:WaitForChild("WorkerShiftEnded", 10)
local WorkerAppeared = WorkerRemotes:WaitForChild("WorkerAppeared", 10)
local WorkerDisappeared = WorkerRemotes:WaitForChild("WorkerDisappeared", 10)
local okFood, FoodConfig = pcall(function()
    return require(ReplicatedStorage:WaitForChild("Modules", 10):WaitForChild("FoodConfig", 10))
end)

local movementOwner = nil
local movementQueue = {}
local movementTicket = 0
local MOVEMENT_PRIORITY = {adminrain = -2, xmas = -1, angpao = 0, admingift = 0, wash = 1, trident = 2, manualcook = 3}
local MOVEMENT_DEFAULT_TIMEOUT = 10

stats.movementYield = {
    heldAt = 0,
    reacquireBlock = {},
    waitSince = {}, -- per-owner first-wait timestamp for queue aging (anti-starvation)
}

stats.eventLock = {
    rainOn = false, giftOn = false, xmasOn = false,
    rainAttr = "GiftRainRunning", giftAttr = "SantaSleighRunning", goblinFolder = "ProtectXmasGoblins",
}
function stats.eventLock.State()
    local E = stats.eventLock
    local rain = E.rainOn and Workspace:GetAttribute(E.rainAttr) == true
    local goblin = false
    if E.xmasOn then

        local now = os.clock()
        if E._gobAt and now - E._gobAt < 0.15 then
            goblin = E._gobCache == true
        else
            local folder = Workspace:FindFirstChild(E.goblinFolder)
            if folder then
                for _, child in ipairs(folder:GetChildren()) do
                    if child:IsA("Model") then
                        goblin = true
                        break
                    end
                end
            end
            E._gobAt, E._gobCache = now, goblin
        end
    end
    local gift = E.giftOn and Workspace:GetAttribute(E.giftAttr) == true
    return rain, goblin, gift
end

function stats.eventLock.Blocks(owner)
    local rain, goblin, gift = stats.eventLock.State()
    if rain then
        return owner ~= "adminrain" and "rain" or nil
    end
    if goblin then
        return owner ~= "xmas" and "goblin" or nil
    end
    if gift then
        return owner ~= "admingift" and "gift" or nil
    end
    return nil
end
function stats.eventLock.Active()
    local rain, goblin, gift = stats.eventLock.State()
    return rain or goblin or gift
end
stats.syncGuard.OwnerProbe = function()
    return movementOwner
end

local function effectivePriority(waiter, now)
    -- Anti-starvation aging: a waiter gains one priority level every 2s of
    -- waiting (tracked per owner across reacquire retries, so back-to-back
    -- high-priority loops like the angpao collector cannot starve manualcook
    -- forever). Capped at -3 (admin rain level).
    local since = stats.movementYield.waitSince[waiter.owner] or waiter.enqueuedAt or now
    local aged = waiter.priority - math.floor(math.max(0, now - since) / 2)
    return math.max(-3, aged)
end

local function isNextInLine(waiter)
    local now = os.clock()
    local myEff = effectivePriority(waiter, now)
    for _, other in ipairs(movementQueue) do
        if other ~= waiter and other.expires > now then
            local otherEff = effectivePriority(other, now)
            if otherEff < myEff
                or (otherEff == myEff and other.ticket < waiter.ticket) then
                return false
            end
        end
    end
    return true
end

local function acquireMovement(owner, timeout)
    if movementOwner == owner then
        return true
    end
    timeout = timeout or MOVEMENT_DEFAULT_TIMEOUT
    local blockedUntil = stats.movementYield.reacquireBlock[owner] or 0
    if os.clock() < blockedUntil then
        task.wait(blockedUntil - os.clock())
    end

    local hardWaited = 0
    while hardWaited < timeout and stats.eventLock.Blocks(owner) do
        local step = math.min(0.1, timeout - hardWaited)
        task.wait(step)
        hardWaited += step
    end
    if stats.eventLock.Blocks(owner) then
        return false
    end
    movementTicket += 1
    local waiter = {
        owner = owner,
        priority = MOVEMENT_PRIORITY[owner] or 4,
        ticket = movementTicket,
        expires = os.clock() + timeout + 1,
        enqueuedAt = os.clock(),
    }
    do
        local since = stats.movementYield.waitSince[owner]
        if not since or os.clock() - since > 30 then
            stats.movementYield.waitSince[owner] = waiter.enqueuedAt -- fresh aging window
        end
    end
    movementQueue[#movementQueue + 1] = waiter
    local waited = 0
    local granted = false
    while true do
        if not movementOwner and isNextInLine(waiter) then
            granted = true
            break
        end
        if waited >= timeout then
            break
        end
        task.wait(0.05)
        waited += 0.05
    end
    local index = table.find(movementQueue, waiter)
    if index then
        table.remove(movementQueue, index)
    end
    if granted then
        movementOwner = owner
        stats.movementYield.heldAt = os.clock()
        stats.movementYield.waitSince[owner] = nil
    end
    return granted
end

local function releaseMovement(owner, yieldBackoff)
    if movementOwner == owner then
        movementOwner = nil
        if yieldBackoff then
            stats.movementYield.reacquireBlock[owner] = os.clock() + yieldBackoff
        end
        if owner ~= "angpao" and owner ~= "calm" and stats.calm then
            stats.calm.lastRelease = os.clock()
        end
    end
end

local function movementHasWaiters(exceptOwner)
    local now = os.clock()
    for _, waiter in ipairs(movementQueue) do
        if waiter.owner ~= exceptOwner and waiter.expires > now then
            return true
        end
    end
    return false
end

function stats.movementYield.hasUrgentWaiters(owner)
    local myPriority = MOVEMENT_PRIORITY[owner] or 4
    local now = os.clock()
    for _, waiter in ipairs(movementQueue) do
        if waiter.owner ~= owner and waiter.expires > now and (waiter.priority or 4) < myPriority then
            return true
        end
    end
    return false
end

function stats.movementYield.hasWaiter(waiterOwner)
    local now = os.clock()
    for _, waiter in ipairs(movementQueue) do
        if waiter.owner == waiterOwner and waiter.expires > now then
            return true
        end
    end
    return false
end

function stats.movementYield.shouldYield(owner, toPriority)
    if movementOwner == owner and stats.eventLock.Blocks(owner) then
        return true
    end
    if movementOwner ~= owner or os.clock() - stats.movementYield.heldAt < 1.5 then
        return false
    end
    local threshold = toPriority or ((MOVEMENT_PRIORITY[owner] or 4) - 1)
    local now = os.clock()
    for _, waiter in ipairs(movementQueue) do
        if waiter.owner ~= owner and waiter.expires > now and (waiter.priority or 4) <= threshold then
            return true
        end
    end
    return false
end

local RARITY_RANK = {Common = 1, Rare = 2, Steamer = 3, Epic = 4, Legendary = 5, Mythical = 6, Secret = 7}

local function getCash()
    local leaderstats = LocalPlayer:FindFirstChild("leaderstats")
    local cash = leaderstats and leaderstats:FindFirstChild("Cash")
    return cash and cash.Value or nil
end

local function rarityOf(candidate)
    local ok, data = pcall(WorkerConfig.GetWorkerData, candidate.Template)
    if ok and type(data) == "table" and data.Rarity then
        return data.Rarity, data
    end
    local fallback = WorkerConfig.Workers and WorkerConfig.Workers[candidate.Template]
    return fallback and fallback.Rarity or nil, fallback
end

local function describe(candidate)
    return string.format("%s (%s, %s) wage=%s speed=%s sleep=%s%%",
        tostring(candidate.Name), tostring(candidate.Template), tostring(rarityOf(candidate)),
        tostring(candidate.Wage), tostring(candidate.Speed), tostring(candidate.SleepChance))
end

local function fetchPool()
    local ok, plot, list, roles, version = pcall(function()
        return GetWaitingWorkers:InvokeServer()
    end)
    if not ok then
        return nil, tostring(plot)
    end
    if type(list) ~= "table" then
        return nil, "unexpected GetWaitingWorkers response"
    end

    local function noteRole(value)
        if type(value) ~= "string" then
            return
        end
        value = string.match(value, "^%s*(.-)%s*$") or value
        if value ~= "" then
            stats.reroll.seenRoles[value] = true
        end
    end
    if type(roles) == "table" then
        for key, value in pairs(roles) do
            if type(key) == "string" then
                noteRole(key)
            end
            if type(value) == "string" then
                noteRole(value)
            elseif type(value) == "table" then
                noteRole(value.Role or value.RoleName or value.Job or value.Position)
            end
        end
    end
    for _, candidate in ipairs(list) do
        local rarity, data = rarityOf(candidate)
        if rarity then
            stats.reroll.seenRarities[rarity] = true
        end
        if type(data) == "table" then
            noteRole(data.Role or data.RoleName or data.Job or data.Position)
            if type(data.Roles) == "table" then
                for key, value in pairs(data.Roles) do
                    if value then
                        noteRole(key)
                    end
                    if type(value) == "table" then
                        noteRole(value.Role or value.RoleName or value.Job or value.Position or value.Name)
                    else
                        noteRole(value)
                    end
                end
            end
        end
    end
    return {list = list, roles = type(roles) == "table" and roles or {}, version = version}
end

local function poolSignature(pool)
    local names = {}
    for _, c in ipairs(pool.list) do
        names[#names + 1] = tostring(c.Name)
    end
    table.sort(names)
    return tostring(pool.version) .. "|" .. table.concat(names, ",")
end

local function pickTarget(pool, rarity)
    if type(rarity) ~= "string" or rarity == "" then
        return nil
    end
    local wanted = string.lower(rarity)
    local best
    local function better(candidate)
        if best == nil then
            return true
        end
        local candidateSleep = tonumber(candidate.SleepChance) or 0
        local bestSleep = tonumber(best.SleepChance) or 0
        if candidateSleep ~= bestSleep then
            return candidateSleep < bestSleep
        end
        return (tonumber(candidate.Speed) or 0) > (tonumber(best.Speed) or 0)
    end
    for _, c in ipairs(pool.list) do
        local candidateRarity = rarityOf(c)
        if candidateRarity and string.lower(tostring(candidateRarity)) == wanted and better(c) then
            best = c
        end
    end
    return best
end

local function countFilledRoles(roles)
    local n = 0
    for _, filled in pairs(roles) do
        if filled then
            n += 1
        end
    end
    return n
end

local rerollRunning = false
local rerollRun = 0
local rerollWake = false
local rerollConns = {}

local function rerollActive(run)
    return rerollRunning and run == rerollRun and not isStale()
end

local function setRerollStatus(run, text)
    if rerollActive(run) then
        stats.reroll.status = text
    end
end

local function disconnectRerollEvents()
    for _, connection in ipairs(rerollConns) do
        pcall(function()
            connection:Disconnect()
        end)
    end
    rerollConns = {}
end

local function connectRerollEvents()
    disconnectRerollEvents()
    for _, remote in ipairs({WorkerShiftEnded, WorkerAppeared, WorkerDisappeared}) do
        rerollConns[#rerollConns + 1] = remote.OnClientEvent:Connect(function()
            rerollWake = true
        end)
    end
end

local function rerollSleep(run, seconds)
    local waited = 0
    while rerollActive(run) and not rerollWake and waited < seconds do
        task.wait(0.25)
        waited += 0.25
    end
    rerollWake = false
end

local function tryHire(pool, target, role)
    if type(role) ~= "string" or role == "" then
        return false
    end
    if pool.roles[role] then
        log("Not hiring: role " .. role .. " is already filled")
        return false
    end
    if countFilledRoles(pool.roles) >= (WorkerConfig.MaxHiredWorkers or 3) then
        log("Not hiring: hired worker limit reached")
        return false
    end
    local ok, success, message = pcall(function()
        return HireWorker:InvokeServer(target.Name, role)
    end)
    if ok and success then
        stats.reroll.hired = true
        log("Hired " .. describe(target) .. " as " .. role .. ": " .. tostring(message))
        return true
    end
    log("Hire failed: " .. tostring(ok and message or success))
    return false
end

local function finishReroll(run, status)
    if run ~= rerollRun then
        return
    end
    stats.reroll.status = status
    rerollRunning = false
    disconnectRerollEvents()
    log("Reroll stopped: " .. status .. " (rolls=" .. stats.reroll.rolls .. ", spent=" .. stats.reroll.spent .. ", hires=" .. stats.reroll.hires .. ")")
end

local function rerollLoop(run)
    local R = CONFIG.Reroll
    local poolErrors, rollErrors, unchanged = 0, 0, 0
    local cycleRolls = 0
    local rolledFrom = nil
    local doneSignature = nil
    local wasBusy = nil

    local function selectedRoles()
        local list = {}
        for role, on in pairs(type(R.Roles) == "table" and R.Roles or {}) do
            if on == true and type(role) == "string" and role ~= "" then
                list[#list + 1] = role
            end
        end
        table.sort(list)
        return list
    end

    stats.reroll.status = "starting"
    local roles = selectedRoles()
    log("Reroll watcher started: rarity=" .. tostring(R.Rarity) .. ", roles=" .. (#roles > 0 and table.concat(roles, ", ") or "none") .. ", stopWhenPresent=" .. tostring(R.StopWhenPresent))
    while rerollActive(run) do
        roles = selectedRoles()
        if type(R.Rarity) ~= "string" or R.Rarity == "" then
            finishReroll(run, "stopped: no rarity selected")
            return
        end
        local rarityRank = RARITY_RANK[R.Rarity]
        if not rarityRank then
            local lower = string.lower(tostring(R.Rarity))
            for key, value in pairs(RARITY_RANK) do
                if string.lower(key) == lower then
                    rarityRank = value
                    break
                end
            end
        end
        if not rarityRank then
            finishReroll(run, "stopped: " .. tostring(R.Rarity) .. " is not in the normal worker roll pool")
            return
        end
        if #roles == 0 then
            finishReroll(run, "stopped: no roles ticked")
            return
        end
        local pool, poolErr = fetchPool()
        if not pool then
            poolErrors += 1
            log("Pool read failed: " .. tostring(poolErr))
            if poolErrors >= R.MaxErrors then
                finishReroll(run, "stopped: too many errors")
                return
            end
            setRerollStatus(run, "pool read failed")
            rerollSleep(run, 1.5)
        else
            poolErrors = 0

            local filled = {}
            for key, value in pairs(pool.roles) do
                if value and type(key) == "string" then
                    filled[string.lower(key)] = true
                elseif type(value) == "string" then
                    filled[string.lower(value)] = true
                end
            end
            local freeRoles = {}
            for _, role in ipairs(roles) do
                if not filled[string.lower(role)] then
                    freeRoles[#freeRoles + 1] = role
                end
            end
            if #freeRoles == 0 then
                if wasBusy ~= true then
                    log("Reroll: all ticked roles are on shift, watching for a shift to end")
                end
                wasBusy = true
                cycleRolls, unchanged, rolledFrom, doneSignature = 0, 0, nil, nil
                setRerollStatus(run, "watching " .. #roles .. " role" .. (#roles == 1 and "" or "s"))
                rerollSleep(run, R.WatchPoll)
            else
                if wasBusy == true then
                    log("Reroll: a ticked role is free again, checking the pool")
                end
                wasBusy = false
                local signature = poolSignature(pool)
                local target = pickTarget(pool, R.Rarity)
                local satisfied
                if R.StopWhenPresent then
                    satisfied = target ~= nil
                else
                    satisfied = #pool.list > 0 and target == nil
                end
                if #pool.list == 0 then
                    rolledFrom = nil
                    setRerollStatus(run, "no workers to hire")
                    rerollSleep(run, R.EmptyPoolPoll)
                elseif countFilledRoles(pool.roles) >= (WorkerConfig.MaxHiredWorkers or 3) then
                    setRerollStatus(run, "worker limit reached")
                    rerollSleep(run, R.WatchPoll)
                elseif satisfied and R.AutoHire and target then
                    local role = freeRoles[1]
                    stats.reroll.found = describe(target)
                    log("Found: " .. stats.reroll.found .. " -> " .. role)
                    if tryHire(pool, target, role) then
                        stats.reroll.hires += 1
                        cycleRolls, unchanged, rolledFrom, doneSignature = 0, 0, nil, nil
                        setRerollStatus(run, "hired " .. tostring(target.Template) .. " as " .. role)
                        rerollSleep(run, 1)
                    else
                        setRerollStatus(run, "hire failed, retrying")
                        rerollSleep(run, R.HireRetryDelay)
                    end
                elseif satisfied then
                    if signature ~= doneSignature then
                        doneSignature = signature
                        if target then
                            stats.reroll.found = describe(target)
                            log("Found: " .. stats.reroll.found)
                        end
                    end
                    setRerollStatus(run, "goal reached (" .. tostring(R.Rarity) .. " ready)")
                    rerollSleep(run, R.WatchPoll)
                else
                    if rolledFrom ~= nil then
                        if signature == rolledFrom then
                            unchanged += 1
                            if unchanged >= R.MaxUnchangedRolls then
                                finishReroll(run, "stopped: pool did not change after " .. unchanged .. " rolls")
                                return
                            end
                        else
                            unchanged = 0
                        end
                        rolledFrom = nil
                    end
                    if cycleRolls >= R.MaxRolls then
                        finishReroll(run, "stopped: MaxRolls reached")
                        return
                    end
                    local okCost, _, _, cost = pcall(function()
                        return RollWorker:InvokeServer("GetCost")
                    end)
                    cost = okCost and tonumber(cost) or nil
                    local cash = getCash()
                    if not cost then
                        rollErrors += 1
                        log("Roll cost read failed")
                        if rollErrors >= R.MaxErrors then
                            finishReroll(run, "stopped: could not read roll cost")
                            return
                        end
                        setRerollStatus(run, "roll cost unreadable")
                        rerollSleep(run, 1.5)
                    elseif cost > R.MaxRollCost then
                        setRerollStatus(run, "paused: roll cost " .. cost)
                        rerollSleep(run, R.PauseRetryDelay)
                    elseif not cash or cash - cost < R.MinCashReserve then
                        setRerollStatus(run, "paused: Cash reserve")
                        rerollSleep(run, R.PauseRetryDelay)
                    else
                        local okRoll, success, message = pcall(function()
                            return RollWorker:InvokeServer("Roll")
                        end)
                        if okRoll and success then
                            rollErrors = 0
                            stats.reroll.rolls += 1
                            stats.reroll.spent += cost
                            cycleRolls += 1
                            rolledFrom = signature
                            setRerollStatus(run, "rolling " .. cycleRolls .. " for " .. tostring(R.Rarity))
                        else
                            rollErrors += 1
                            log("Roll failed: " .. tostring(okRoll and message or success))
                            if rollErrors >= R.MaxErrors then
                                finishReroll(run, "stopped: too many errors")
                                return
                            end
                        end
                        task.wait(R.SettleWait + rng:NextNumber(R.RollDelayMin, R.RollDelayMax))
                    end
                end
            end
        end
    end
end

local wakeRunning = false
local knownWorkers = {}
local skipUntil = {}
local descendantConn

local function isWorkerModel(inst)
    return inst:IsA("Model") and inst:GetAttribute("IsWorker") == true
end

local function scanWorkers()
    for _, d in ipairs(Workspace:GetDescendants()) do
        if isWorkerModel(d) then
            knownWorkers[d] = true
        end
    end
    for model in pairs(knownWorkers) do
        if not model:IsDescendantOf(Workspace) then
            knownWorkers[model] = nil
            skipUntil[model] = nil
        end
    end
end

local function getModelRoot(model)
    return model.PrimaryPart
        or model:FindFirstChild("HumanoidRootPart")
        or model:FindFirstChildWhichIsA("BasePart", true)
end

local function getCharacterParts()

    local character = LocalPlayer.Character
    local cache = stats.charParts
    if cache and cache.character == character and cache.root.Parent == character
        and cache.humanoid.Parent == character and cache.humanoid.Health > 0 then
        return cache.character, cache.humanoid, cache.root
    end
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if humanoid and humanoid.Health > 0 and root then
        stats.charParts = {character = character, humanoid = humanoid, root = root}
        return character, humanoid, root
    end
    stats.charParts = nil
    return nil
end

local function ensureWeapon(character, humanoid)
    local W = CONFIG.WakeBot
    local equipped = character:FindFirstChild(W.WeaponName)
    if equipped and equipped:IsA("Tool") then
        return equipped
    end
    local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
    local inBag = backpack and backpack:FindFirstChild(W.WeaponName)
    if inBag and inBag:IsA("Tool") then
        humanoid:EquipTool(inBag)
        task.wait(0.4)
        local nowEquipped = character:FindFirstChild(W.WeaponName)
        if nowEquipped and nowEquipped:IsA("Tool") then
            return nowEquipped
        end
    end
    return nil
end

stats.calm = (function()
    local calm = {pending = false, home = nil, leftAt = nil, root = nil, at = 0, lastRelease = 0,
        deferred = 0, returned = 0, dropped = 0, landed = 0, hovered = 0, watching = false}

    local function put(root, cf)
        root.CFrame = cf
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end

    function calm.Flush(force)
        if not calm.pending then
            return false
        end
        local C = CONFIG.Calm
        local _, _, root = getCharacterParts()
        if not (root and root == calm.root and root.Parent and calm.home and calm.leftAt) then
            calm.pending = false
            return false
        end
        if (root.Position - calm.leftAt).Magnitude > C.ChainRadius then
            calm.pending = false
            calm.dropped += 1
            return false
        end
        if not acquireMovement("calm", 1.5) then
            return false
        end
        local moved = false
        local _, _, again = getCharacterParts()
        local home, leftAt = calm.home, calm.leftAt
        if calm.pending and again == root and home and leftAt and (root.Position - leftAt).Magnitude <= C.ChainRadius
            and (force or os.clock() - calm.at >= C.ReturnDelay) then
            calm.pending = false
            put(root, home)
            calm.returned += 1
            moved = true
            task.wait(CONFIG.Kitchen.SettleTime + stats.syncGuard.Extra())
        end
        releaseMovement("calm")
        return moved
    end

    local function watch()
        if calm.watching then
            return
        end
        calm.watching = true
        task.spawn(function()
            while calm.pending and not isStale() do
                task.wait(0.2)
                if not calm.pending then
                    break
                end
                if movementOwner ~= nil or movementHasWaiters() then
                    calm.at = os.clock()
                elseif os.clock() - calm.at >= CONFIG.Calm.ReturnDelay then
                    pcall(calm.Flush)
                end
            end
            calm.watching = false
        end)
    end

    function calm.Return(root, origin)
        local C = CONFIG.Calm
        if not (C and C.Enabled) then
            put(root, origin)
            return
        end
        local chained = calm.pending and calm.root == root and calm.leftAt ~= nil
            and (origin.Position - calm.leftAt).Magnitude <= C.ChainRadius
        local home = chained and calm.home or origin
        if (root.Position - home.Position).Magnitude <= 1.5 then
            calm.pending = false
            return
        end
        calm.home = home
        calm.root = root
        calm.leftAt = root.Position
        calm.at = os.clock()
        calm.pending = true
        calm.deferred += 1
        watch()
    end

    function calm.Land(goal, character, anchor, reach)
        local C = CONFIG.Calm
        local nav = stats.kitchenNav
        if not (C and C.Enabled and C.LandOnFloor and nav and nav.LandFor) then
            return goal
        end
        local ok, spot = pcall(nav.LandFor, goal, character)
        if ok and spot and not (anchor and reach and (spot - anchor).Magnitude > reach) then
            calm.landed += 1
            return spot
        end
        calm.hovered += 1
        return goal
    end

    return calm
end)()

local function teleportTo(root, pos, lookAt)
    root.CFrame = CFrame.lookAt(pos, lookAt)
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
end

local function wakeWorker(model)
    local W = CONFIG.WakeBot
    local character, humanoid, root = getCharacterParts()
    if not character then
        return false
    end
    local previousTool = character:FindFirstChildWhichIsA("Tool")
    local tool = ensureWeapon(character, humanoid)
    if not tool then
        log("Wake skipped: no " .. W.WeaponName .. " equipped or in the Backpack")
        return false
    end
    local origin = root.CFrame
    local woke = false
    for _ = 1, W.MaxSwingsPerWorker do
        if not wakeRunning or not model:IsDescendantOf(Workspace) then
            break
        end
        if model:GetAttribute("IsSleeping") ~= true then
            woke = true
            break
        end
        local workerRoot = getModelRoot(model)
        if not workerRoot then
            break
        end
        local workerPos = workerRoot.Position
        local away = Vector3.new(origin.Position.X - workerPos.X, 0, origin.Position.Z - workerPos.Z)
        local direction = away.Magnitude > 0.1 and away.Unit or Vector3.new(0, 0, 1)
        local standPos = Vector3.new(workerPos.X, workerPos.Y, workerPos.Z) + direction * W.StandDistance
        if (root.Position - standPos).Magnitude > 1.5 then
            teleportTo(root, standPos, Vector3.new(workerPos.X, standPos.Y, workerPos.Z))
        end
        tool:Activate()
        local waited = 0
        while waited < W.WakeConfirmTimeout and model:GetAttribute("IsSleeping") == true do
            task.wait(0.05)
            waited += 0.05
        end
        if model:GetAttribute("IsSleeping") ~= true then
            woke = true
            break
        end
        task.wait(math.max(0, W.SwingGap - waited))
    end
    if W.ReturnToOrigin and not isStale() then
        local _, _, nowRoot = getCharacterParts()
        if nowRoot then
            stats.calm.Return(nowRoot, origin)
        end
    end
    -- put back whatever tool was displaced (e.g. spatula from scooping)
    -- instead of leaving the wake weapon equipped for the next feature
    if previousTool and previousTool ~= tool and previousTool.Parent and humanoid.Parent then
        pcall(function()
            humanoid:EquipTool(previousTool)
        end)
    end
    return woke
end

local function nearestSleeper(fromPos)
    local now = os.clock()
    local best, bestDist
    for model in pairs(knownWorkers) do
        if not model:IsDescendantOf(Workspace) then
            knownWorkers[model] = nil
            skipUntil[model] = nil
        elseif model:GetAttribute("IsSleeping") == true then
            local blocked = skipUntil[model]
            if not blocked or blocked <= now then
                local part = getModelRoot(model)
                if part then
                    local dist = (part.Position - fromPos).Magnitude
                    if not bestDist or dist < bestDist then
                        best, bestDist = model, dist
                    end
                end
            end
        end
    end
    return best
end

local function wakeLoop()
    local W = CONFIG.WakeBot
    stats.wake.status = "running"
    log("Wake bot started (weapon=" .. W.WeaponName .. ")")

    while wakeRunning do
        local _, _, root = getCharacterParts()
        if root then
            local sleeper = nearestSleeper(root.Position)
            if sleeper and acquireMovement("wake", 5) then
                local ok, woke = pcall(wakeWorker, sleeper)
                releaseMovement("wake")
                if ok and woke then
                    stats.wake.woken += 1
                elseif wakeRunning or not ok then
                    if not ok then
                        warn("[KarinderyaWorkers] wake error: " .. tostring(woke))
                    end
                    stats.wake.failed += 1
                    skipUntil[sleeper] = os.clock() + W.SkipSeconds
                end
            end
        end
        task.wait(W.PollInterval)
    end
    stats.wake.status = "stopped"
    log("Wake bot stopped. woken=" .. stats.wake.woken .. " failed=" .. stats.wake.failed)
end

local angpaoRunning = false
local angpaoLoopAlive = false

local function placeKeepingRotation(root, pos)
    local rotation = root.CFrame - root.CFrame.Position
    root.CFrame = CFrame.new(pos) * rotation
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
end

local angpaoLoop
do
    local skip = setmetatable({}, {__mode = "k"})
    local collectRemote = nil

    local function alive(part)
        return part.Parent ~= nil and part:IsDescendantOf(Workspace)
    end

    local function getCollectRemote()
        if collectRemote and collectRemote.Parent then
            return collectRemote
        end
        local shop = Remotes:FindFirstChild("ChristmasShopRemotes")
        local remote = shop and shop:FindFirstChild("CollectAngpao")
        collectRemote = (remote and remote:IsA("RemoteEvent")) and remote or nil
        return collectRemote
    end

    local function nearest(fromPos, maxDist)
        local A = CONFIG.Angpao
        local folder = Workspace:FindFirstChild(A.FolderName)
        if not folder then
            return nil
        end
        local now = os.clock()
        local best, bestDist
        for _, child in ipairs(folder:GetChildren()) do
            if child:IsA("BasePart") and child.Name:match(A.NamePattern) then
                local blockedUntil = skip[child]
                if not blockedUntil or blockedUntil <= now then
                    local dist = (child.Position - fromPos).Magnitude
                    if (not maxDist or dist <= maxDist) and (not bestDist or dist < bestDist) then
                        best, bestDist = child, dist
                    end
                end
            end
        end
        return best
    end

    local seen = setmetatable({}, {__mode = "k"})
    local flushNext = false

    local function ready(fromPos)
        local A, C = CONFIG.Angpao, CONFIG.Calm
        flushNext = false
        if not (C and C.Enabled) or (C.AngpaoBatch or 0) <= 0 then
            flushNext = true
            return nearest(fromPos) ~= nil
        end
        local folder = Workspace:FindFirstChild(A.FolderName)
        if not folder then
            return false
        end
        local now = os.clock()
        local near, far, oldest = 0, 0, 0
        for _, child in ipairs(folder:GetChildren()) do
            if child:IsA("BasePart") and child.Name:match(A.NamePattern) then
                local blockedUntil = skip[child]
                if not blockedUntil or blockedUntil <= now then
                    local first = seen[child]
                    if not first then
                        seen[child] = now
                        first = now
                    end
                    if (child.Position - fromPos).Magnitude <= C.AngpaoNear then
                        near += 1
                    else
                        far += 1
                        oldest = math.max(oldest, now - first)
                    end
                end
            end
        end

        flushNext = true
        return (near + far) > 0
    end

    local function moveTo(root, goal, hopSpeed)
        local A = CONFIG.Angpao
        if A.Mode ~= "tween" then
            placeKeepingRotation(root, goal)
            return true
        end
        while angpaoRunning and not isStale() and root.Parent do
            local dt = math.min(task.wait(), A.MaxStepDt)
            local delta = goal - root.Position
            local stepLen = hopSpeed * dt
            if delta.Magnitude <= stepLen then
                placeKeepingRotation(root, goal)
                return true
            end
            placeKeepingRotation(root, root.Position + delta.Unit * stepLen)
        end
        return false
    end

    local function pickup(root, target, hopSpeed)
        local A = CONFIG.Angpao
        local id = tonumber(target.Name:match("(%d+)$"))
        if not moveTo(root, stats.calm.Land(target.Position + A.StandOffset, root.Parent, target.Position, 8), hopSpeed) then
            return false
        end
        local remote = (A.SendCollect and id) and getCollectRemote() or nil

        task.wait(0.05)
        local clusterIds = {}
        if remote then
            local folder = Workspace:FindFirstChild(A.FolderName)
            if folder then
                for _, child in ipairs(folder:GetChildren()) do
                    if child ~= target and child:IsA("BasePart") and alive(child) then
                        local cid = tonumber(child.Name:match("(%d+)$"))
                        if cid and (child.Position - root.Position).Magnitude <= 11 then
                            clusterIds[#clusterIds + 1] = cid
                        end
                    end
                end
            end
        end
        local guard, SG = stats.syncGuard, CONFIG.SyncGuard
        local sends, rejects = 0, 0
        while sends < A.MaxSends do
            if not alive(target) then
                return true
            end
            if not angpaoRunning or isStale() or not root.Parent then
                return not alive(target)
            end
            local sentAt = os.clock()
            if remote then
                remote:FireServer(id)
                if sends == 0 and rejects == 0 then
                    for _, cid in ipairs(clusterIds) do
                        remote:FireServer(cid)
                    end
                end
            end
            local rejected = false
            local deadline = sentAt + A.ConfirmTimeout
            while os.clock() < deadline do
                if not alive(target) then
                    return true
                end
                if not angpaoRunning or isStale() or not root.Parent then
                    return not alive(target)
                end
                if remote and guard.RejectedSince(sentAt) then
                    rejected = true
                    break
                end
                task.wait()
            end
            if not rejected and remote and guard.RejectedSince(sentAt) then
                rejected = true
            end
            if rejected then

                rejects += 1
                if rejects > SG.MaxRejects then
                    break
                end
                task.wait(SG.Backoff + guard.Extra())
            else
                sends += 1
            end
        end
        return not alive(target)
    end

    local function session(flush)
        local A = CONFIG.Angpao
        local _, _, root = getCharacterParts()
        if not root then
            return 0, 0
        end
        local origin = root.CFrame
        local startedAt = os.clock()
        local collected, failed = 0, 0
        while angpaoRunning and not isStale() do
            local C = CONFIG.Calm
            local limit = (flush and C.Enabled and C.AngpaoBatch > 0 and C.AngpaoSession) or A.MaxSessionSeconds
            if collected + failed > 0 and (os.clock() - startedAt >= limit or stats.movementYield.hasUrgentWaiters("angpao") or stats.movementYield.hasWaiter("manualcook") or stats.eventLock.Blocks("angpao")) then
                break
            end
            local _, _, nowRoot = getCharacterParts()
            if nowRoot ~= root then
                return collected, failed
            end
            local target = nearest(root.Position, (not flush) and CONFIG.Calm.AngpaoNear or nil)
            if not target then
                break
            end
            local hopSpeed = A.MoveSpeed * (1 + rng:NextNumber(-A.SpeedJitter, A.SpeedJitter))
            local ok, picked = pcall(pickup, root, target, hopSpeed)
            if ok and picked then
                collected += 1
                stats.angpao.collected += 1
            else
                if not ok then
                    warn("[KarinderyaWorkers] angpao error: " .. tostring(picked))
                end
                failed += 1
                stats.angpao.skipped += 1
                skip[target] = os.clock() + A.SkipSeconds
            end
        end
        if A.ReturnToOrigin and not isStale() then
            local _, _, finalRoot = getCharacterParts()
            if finalRoot == root then
                stats.calm.Return(root, origin)
            end
        end
        return collected, failed
    end

    function angpaoLoop()
        local A = CONFIG.Angpao
        angpaoLoopAlive = true
        stats.angpao.status = "running"
        log("Angpao collector started (mode=" .. A.Mode .. ", short turns, before the kitchen work, returns to origin=" .. tostring(A.ReturnToOrigin) .. ")")
        while angpaoRunning and not isStale() do
            local _, _, root = getCharacterParts()
            if not root then
                task.wait(0.5)
            elseif not ready(root.Position) then
                task.wait(A.IdlePoll)
            elseif acquireMovement("angpao", A.MovementTimeout) then
                stats.angpao.status = "collecting"
                local ok, collected, failed = pcall(session, flushNext)
                releaseMovement("angpao")
                stats.angpao.status = "running"
                if not ok then
                    warn("[KarinderyaWorkers] angpao error: " .. tostring(collected))
                    task.wait(0.5)
                elseif collected + failed > 0 then
                    task.wait(A.SessionGap)
                else
                    task.wait(0.05)
                end
            else
                task.wait(0.05)
            end
        end
        angpaoLoopAlive = false
        stats.angpao.status = "stopped"
        log("Angpao collector stopped. collected=" .. stats.angpao.collected .. " skipped=" .. stats.angpao.skipped)
    end
end

local tridentRunning = false
local tridentSkip = {}
local runawaySamples = {}

local OPEN_RAY = 15
local ROOF_RAY = 40
local ROOF_PENALTY = 60
local REPOSITION_GAP = 1.5
local SETTLE_MAX_SPEED = 1

local aimState = env.KarinderyaAimState
if not aimState then
    aimState = {point = nil, reads = 0, spoofExecutor = false, hooked = false}
    env.KarinderyaAimState = aimState
end

local function installMouseHook()
    if aimState.hooked then
        return true
    end
    if type(hookmetamethod) ~= "function" or type(checkcaller) ~= "function" then
        return false, "hookmetamethod or checkcaller is missing in this executor"
    end
    local mouse = LocalPlayer:GetMouse()
    local original
    local function handler(self, key)
        local point = aimState.point
        if point and key == "Hit" and rawequal(self, mouse) and (aimState.spoofExecutor or not checkcaller()) then
            aimState.reads += 1
            return CFrame.new(point)
        end
        return original(self, key)
    end
    original = hookmetamethod(game, "__index", type(newcclosure) == "function" and newcclosure(handler) or handler)
    aimState.hooked = true
    return true
end

local function runawayAlive(model)
    return model.Parent ~= nil and model:IsDescendantOf(Workspace) and model:GetAttribute("IsRunaway") == true
end

local function sampleRunaway(model)
    local part = getModelRoot(model)
    if not part then
        return
    end
    local now = os.clock()
    local sample = runawaySamples[model]
    if not sample then
        runawaySamples[model] = {pos = part.Position, time = now, vel = Vector3.zero}
        return
    end
    local dt = now - sample.time
    if dt >= 0.03 then
        local instant = (part.Position - sample.pos) / dt
        if instant.Magnitude > 60 then
            instant = Vector3.zero
        end
        sample.vel = sample.vel:Lerp(instant, 0.5)
        sample.pos = part.Position
        sample.time = now
    end
end

local function computeAim(model, part, handlePos, speed)
    local T = CONFIG.Trident
    local position = part.Position
    local sample = runawaySamples[model]
    local velocity = sample and sample.vel or Vector3.zero
    local distance = (position - handlePos).Magnitude
    local lead = velocity * (distance / speed)
    local maxOffset = distance * math.tan(math.rad(T.AimSafetyAngleDeg))
    if lead.Magnitude > maxOffset then
        lead = lead.Unit * maxOffset
    end
    return position + lead
end

local function findHeldTool(character)
    for _, child in ipairs(character:GetChildren()) do
        if child:IsA("Tool") then
            return child
        end
    end
    return nil
end

local function equipToolByName(character, humanoid, name)
    local function realChild(container)
        if not container then
            return nil
        end
        for _, child in ipairs(container:GetChildren()) do
            if child:IsA("Tool") and child.Name == name and child:GetAttribute("WP_Preview") ~= true then
                return child
            end
        end
        return nil
    end
    local equipped = realChild(character)
    if equipped then
        return equipped
    end
    local inBag = realChild(LocalPlayer:FindFirstChildOfClass("Backpack"))
    if not inBag then

        for _ = 1, 8 do
            task.wait(0.1)
            equipped = realChild(character)
            if equipped then
                return equipped
            end
            inBag = realChild(LocalPlayer:FindFirstChildOfClass("Backpack"))
            if inBag then
                break
            end
        end
    end
    if not inBag then
        return nil
    end
    for _ = 1, 3 do
        humanoid:EquipTool(inBag)
        local waited = 0
        while waited < 1 and not realChild(character) do
            task.wait(0.05)
            waited += 0.05
        end
        task.wait(0.5)
        local nowEquipped = realChild(character)
        if nowEquipped then
            return nowEquipped
        end
        humanoid:UnequipTools()
        task.wait(0.2)
    end
    log("Could not equip " .. name .. " after 3 attempts")
    return nil
end

local function unequipAllTools(humanoid)
    if not (humanoid and humanoid.Parent) then
        return
    end
    pcall(function()
        humanoid:UnequipTools()
    end)
    local waited = 0
    while waited < 0.5 do
        local character = LocalPlayer.Character
        if not character or not findHeldTool(character) then
            return
        end
        task.wait(0.05)
        waited += 0.05
    end
end

local function findToolBySuffix(suffix)
    suffix = string.lower(tostring(suffix or ""))
    if suffix == "" then
        return nil
    end
    local function scan(container)
        if not container then
            return nil
        end
        for _, tool in ipairs(container:GetChildren()) do
            if tool:IsA("Tool") and tool:GetAttribute("WP_Preview") ~= true
                and string.sub(string.lower(tool.Name), -#suffix) == suffix then
                return tool
            end
        end
        return nil
    end
    return scan(LocalPlayer.Character) or scan(LocalPlayer:FindFirstChildOfClass("Backpack"))
end

-- Catch flow, step 1: unequip EVERYTHING first, then equip the chosen weapon.
local function smartEquipWeapon(character, humanoid, weaponName)
    local previousTool = findHeldTool(character)
    if previousTool and previousTool.Name == weaponName and previousTool:GetAttribute("WP_Preview") ~= true then
        -- already holding the right weapon (e.g. Auto-held mode): no churn
        return previousTool, previousTool
    end
    unequipAllTools(humanoid)
    local tool = equipToolByName(character, humanoid, weaponName)
    return tool, previousTool
end

local function throwRaycastParams(character)
    local ignore = {character}
    local npcs = Workspace:FindFirstChild("ClientNPCs")
    if npcs then
        ignore[#ignore + 1] = npcs
    end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = ignore
    return params
end

local function pickOpenSpot(character, target, fromPos)
    local T = CONFIG.Trident
    local params = throwRaycastParams(character)
    local aimHeight = Vector3.new(0, 1.5, 0)
    local best, bestScore, fallback
    for step = 0, 15 do
        local direction = CFrame.Angles(0, math.rad(step * 22.5), 0).LookVector
        local pos = target + direction * T.StandDistance
        fallback = fallback or pos
        local eye = pos + aimHeight
        if not Workspace:Raycast(eye, (target + aimHeight) - eye, params) then
            local score = 0
            for k = 0, 7 do
                local ray = CFrame.Angles(0, math.rad(k * 45), 0).LookVector * OPEN_RAY
                local hit = Workspace:Raycast(eye, ray, params)
                score += hit and hit.Distance or OPEN_RAY
            end
            if Workspace:Raycast(eye, Vector3.new(0, ROOF_RAY, 0), params) then
                score -= ROOF_PENALTY
            end
            score -= (pos - fromPos).Magnitude * 0.05
            if not bestScore or score > bestScore then
                best, bestScore = pos, score
            end
        end
    end
    return best or fallback
end

local function settle(hrp)
    task.wait(CONFIG.Trident.SettleAfterTeleport)
    local waited = 0
    while waited < 1 and hrp.AssemblyLinearVelocity.Magnitude > SETTLE_MAX_SPEED do
        task.wait(0.05)
        waited += 0.05
    end
end

local function moveToThrowSpot(character, hrp, model)
    local T = CONFIG.Trident
    local part = getModelRoot(model)
    if not part then
        return false
    end
    local target = part.Position
    local spot = T.WaitPosition or pickOpenSpot(character, target, hrp.Position)
    hrp.CFrame = CFrame.lookAt(spot, Vector3.new(target.X, spot.Y, target.Z))
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    settle(hrp)
    return true
end

local RW = {INSPECT_TIMEOUT = 9, GROUND_RAY = 40}

function RW.config(moduleName)
    local ok, cfg = pcall(function()
        return require(ReplicatedStorage.Modules[moduleName])
    end)
    return ok and type(cfg) == "table" and cfg or {}
end

function RW.info(name)
    local melee = RW.config("MeleeWeaponConfig")[name]
    local thrown = RW.config("ThrowWeaponConfig")[name]
    local info = {name = name, canSwing = false, canThrow = false}
    if melee and not melee.throwOnly then
        info.canSwing = true
        if melee.throwWhenTransformed then
            info.swingForm = false
        elseif melee.throwWhenNormal then
            info.swingForm = true
        end
    end

    if thrown and not thrown.consumable then
        info.canThrow = true
        if thrown.gunForm then
            -- Gun forms (e.g. SnowPistol = transformed tier-3 CandyCane) are
            -- shot with Activate/aim, same throw path; excluding them here
            -- made catchRunaway reject the held candy gun as "badweapon".
            info.isGun = true
            info.throwForm = true
        elseif thrown.throwWhenTransformed then
            info.throwForm = true
        elseif thrown.meleeWhenTransformed then
            info.throwForm = false
        end
    end
    info.dual = info.swingForm ~= nil or info.throwForm ~= nil
    return info
end

function RW.restoreTaskTool(character, humanoid, previousTool, weaponTool)
    -- Catch flow, step 2 (smart restore): put back the tool the active tasks
    -- actually need (Pan while cooking, Spatula while scoop/buss tasks run,
    -- WakeBot weapon while it runs), else the previously held tool. If the
    -- catch weapon itself is that task tool (e.g. swinging with the Pan),
    -- it simply stays equipped.
    if CONFIG.Trident.RestorePreviousTool == false then
        return weaponTool
    end
    local charNow, humNow = getCharacterParts()
    character, humanoid = charNow or character, humNow or humanoid
    if not (character and humanoid and humanoid.Parent) then
        return nil
    end
    local function tryEquip(tool)
        if not tool then
            return nil
        end
        if tool == weaponTool then
            return tool
        end
        if findHeldTool(character) == tool then
            return tool
        end
        humanoid:EquipTool(tool)
        local waited = 0
        while waited < 0.6 do
            if findHeldTool(character) == tool then
                return tool
            end
            task.wait(0.05)
            waited += 0.05
        end
        return nil
    end
    local mc = stats.manualcook
    if mc.cooking then
        local t = tryEquip(findToolBySuffix("Pan"))
        if t then
            return t
        end
    end
    if mc.tasks then
        local t = tryEquip(findToolBySuffix("Spatula"))
        if t then
            return t
        end
    end
    if wakeRunning then
        local t = tryEquip(findToolBySuffix(CONFIG.WakeBot.WeaponName or "Pan"))
        if t then
            return t
        end
    end
    if previousTool and previousTool ~= weaponTool and previousTool.Parent then
        local t = tryEquip(previousTool)
        if t then
            return t
        end
    end
    unequipAllTools(humanoid)
    return nil
end

function RW.handleOf(tool, root)
    return tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart", true) or root
end

function RW.pressInspect()
    if RW.vim == nil then
        local ok, service = pcall(function()
            return game:GetService("VirtualInputManager")
        end)
        RW.vim = ok and service or false
    end
    if RW.vim then
        local ok = pcall(function()
            RW.vim:SendKeyEvent(true, Enum.KeyCode.Y, false, game)
            task.wait(0.05)
            RW.vim:SendKeyEvent(false, Enum.KeyCode.Y, false, game)
        end)
        if ok then
            return true
        end
    end
    if type(keypress) == "function" and type(keyrelease) == "function" then
        local ok = pcall(function()
            keypress(0x59)
            task.wait(0.05)
            keyrelease(0x59)
        end)
        return ok
    end
    return false
end

function RW.ensureForm(tool, wantTransformed)
    if wantTransformed == nil then
        return true
    end
    local function current()
        return tool:GetAttribute("Transformed") == true
    end
    if current() == wantTransformed then
        return true
    end
    -- Already mid-transform: pressing inspect again toggles it straight back. Wait it out.
    if tool:GetAttribute("Inspecting") == true then
        local started = os.clock()
        while os.clock() - started < RW.INSPECT_TIMEOUT and tool:GetAttribute("Inspecting") == true do
            if isStale() then
                return false, "stale"
            end
            task.wait(0.1)
        end
        if current() == wantTransformed then
            return true
        end
        return false, "the weapon is still changing form"
    end
    -- Cooldown: never re-press within 10s of the last press on this tool.
    RW.lastInspectPress = RW.lastInspectPress or {}
    if os.clock() - (RW.lastInspectPress[tool] or 0) < 10 then
        return false, "transform was pressed <10s ago, waiting for the form to settle"
    end

    if wantTransformed == false and current() then
        local character = tool.Parent
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if humanoid and humanoid.Parent then
            humanoid:UnequipTools()
            task.wait(0.3)
            if isStale() then
                return false, "stale"
            end
            if humanoid.Parent and tool.Parent then
                humanoid:EquipTool(tool)
            end
            local started = os.clock()
            while os.clock() - started < 2 do
                if tool.Parent == character and not current() then
                    task.wait(0.4)
                    return true
                end
                task.wait(0.05)
            end
        end
    end
    RW.lastInspectPress[tool] = os.clock()
    if not RW.pressInspect() then
        return false, "could not send the inspect key"
    end
    local started = os.clock()
    while os.clock() - started < RW.INSPECT_TIMEOUT do
        if isStale() then
            return false, "stale"
        end
        if current() == wantTransformed and tool:GetAttribute("Inspecting") ~= true then
            task.wait(0.3)
            return true
        end
        task.wait(0.1)
    end
    if current() == wantTransformed then
        return true
    end
    return false, "the weapon did not change form"
end

function RW.sightParams(character, target)
    local ignore = {character, target}
    local projectiles = Workspace:FindFirstChild("Projectiles")
    if projectiles then
        ignore[#ignore + 1] = projectiles
    end
    local npcs = Workspace:FindFirstChild("ClientNPCs")
    if npcs then
        for _, other in ipairs(npcs:GetChildren()) do
            if other ~= target and other:GetAttribute("IsRunaway") == true then
                ignore[#ignore + 1] = other
            end
        end
    end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = ignore
    return params, npcs
end

RW.DEFAULT_RELEASE_LOCAL = Vector3.new(1.39, -0.47, -3.05)

function RW.localOffsets(weaponName)
    local store = aimState.releaseLocal
    local learned = store and weaponName and store[weaponName]
    if learned then
        return {learned}
    end
    local base = RW.DEFAULT_RELEASE_LOCAL
    return {base, base + Vector3.new(0, 0.6, 0), base - Vector3.new(0, 0.6, 0)}
end

function RW.throwOrigins(rootCFrame, weaponName)
    local list = {}
    for _, offset in ipairs(RW.localOffsets(weaponName)) do
        list[#list + 1] = rootCFrame:PointToWorldSpace(offset)
    end
    return list
end

function RW.throwOriginsAt(pos, targetPos, weaponName)
    local flat = Vector3.new(targetPos.X - pos.X, 0, targetPos.Z - pos.Z)
    local cf = flat.Magnitude > 0.1 and CFrame.lookAt(pos, pos + flat) or CFrame.new(pos)
    return RW.throwOrigins(cf, weaponName)
end

function RW.sight(params, npcs, fromPos, targetPos, aimPoint, predictedPos)
    local origins = typeof(fromPos) == "table" and fromPos or {fromPos}
    local points = {targetPos, aimPoint}
    if predictedPos then
        points[#points + 1] = predictedPos
    end
    local sawWall, sawNpc = false, false
    for _, origin in ipairs(origins) do
        for _, point in ipairs(points) do
            local delta = point - origin
            if delta.Magnitude > 0.05 then
                local hit = Workspace:Raycast(origin, delta, params)
                if hit then
                    local model = hit.Instance:FindFirstAncestorOfClass("Model")
                    if model and npcs and model:IsDescendantOf(npcs) then
                        sawNpc = true
                    else
                        sawWall = true
                    end
                end
            end
        end
    end
    if sawWall then
        return "wall"
    end
    if sawNpc then
        return "npc"
    end
    return "clear"
end

function RW.pickSpot(character, target, targetPos, velocity, fromPos, reach, weaponName)
    local T = CONFIG.Trident
    local sightParams, npcs = RW.sightParams(character, target)
    local ignore = {character}
    if npcs then
        ignore[#ignore + 1] = npcs
    end
    local projectiles = Workspace:FindFirstChild("Projectiles")
    if projectiles then
        ignore[#ignore + 1] = projectiles
    end
    local groundParams = RaycastParams.new()
    groundParams.FilterType = Enum.RaycastFilterType.Exclude
    groundParams.FilterDescendantsInstances = ignore
    local overlap = OverlapParams.new()
    overlap.FilterType = Enum.RaycastFilterType.Exclude
    overlap.FilterDescendantsInstances = ignore

    local predicted = targetPos + velocity * 0.6
    local maxRadius = math.max(6, reach - 4)
    local radii = {T.StandDistance, T.StandDistance * 0.55, T.StandDistance * 1.5, maxRadius}
    local best, bestScore
    local seen = {}
    for _, wanted in ipairs(radii) do
        local radius = math.clamp(wanted, 6, maxRadius)
        local key = math.floor(radius * 2)
        if not seen[key] then
            seen[key] = true
            for step = 0, 15 do
                local direction = CFrame.Angles(0, math.rad(step * 22.5), 0).LookVector
                local flat = targetPos + direction * radius
                local down = Workspace:Raycast(Vector3.new(flat.X, targetPos.Y + 8, flat.Z), Vector3.new(0, -RW.GROUND_RAY, 0), groundParams)
                if down and down.Normal.Y > 0.6 then
                    local pos = Vector3.new(flat.X, down.Position.Y + 3, flat.Z)
                    local solid = false
                    for _, part in ipairs(Workspace:GetPartBoundsInBox(CFrame.new(pos), Vector3.new(2.2, 4.6, 2.2), overlap)) do
                        if part.CanCollide then
                            solid = true
                            break
                        end
                    end
                    if not solid then
                        local eye = pos + Vector3.new(0, 1.5, 0)
                        local origins = RW.throwOriginsAt(pos, targetPos, weaponName)
                        local sight = RW.sight(sightParams, npcs, origins, targetPos, targetPos, predicted)
                        if sight ~= "wall" then
                            local score = sight == "clear" and 100 or 40
                            if RW.sight(sightParams, npcs, origins, predicted, predicted) == "clear" then
                                score += 25
                            end
                            local open = 0
                            for k = 0, 7 do
                                local ray = CFrame.Angles(0, math.rad(k * 45), 0).LookVector * OPEN_RAY
                                local hit = Workspace:Raycast(eye, ray, groundParams)
                                open += hit and hit.Distance or OPEN_RAY
                            end
                            score += open * 0.15
                            if Workspace:Raycast(eye, Vector3.new(0, ROOF_RAY, 0), groundParams) then
                                score -= ROOF_PENALTY
                            end
                            score -= math.abs(radius - T.StandDistance) * 0.5
                            score -= (pos - fromPos).Magnitude * 0.02
                            if not bestScore or score > bestScore then
                                best, bestScore = pos, score
                            end
                        end
                    end
                end
            end
        end
    end
    return best, bestScore
end

local function catchRunaway(model, weaponName)
    local T = CONFIG.Trident
    weaponName = weaponName or T.WeaponName
    local character, humanoid, hrp = getCharacterParts()
    if not character then
        return "failed"
    end
    local info = RW.info(weaponName)
    if not info.canThrow then
        log("Throw: " .. weaponName .. " cannot be thrown at runaways")
        return "badweapon"
    end
    local throwCfg = RW.config("ThrowWeaponConfig")[weaponName]
    local speed = throwCfg and throwCfg.speed or T.ThrowSpeed
    local throwGap = (throwCfg and throwCfg.cooldown or 1) + 0.1
    local wantForm = info.throwForm
    local reach = math.min(T.ThrowRange, 58)
    -- SnowPistol is a config key, not a Tool: the gun is the CandyCane
    -- tool in transformed form. Equipping by the config key unequipped
    -- the held cane and then found no "SnowPistol" tool to shoot with.
    local equipName = (throwCfg and throwCfg.toolName and throwCfg.toolName ~= weaponName and throwCfg.toolName)
        or (weaponName == "SnowPistol" and "CandyCane" or weaponName)

    local tool, previousTool = smartEquipWeapon(character, humanoid, equipName)
    if not tool then
        log("Trident: " .. weaponName .. " is not in the Character or Backpack")
        return "notool"
    end
    if equipName == "CandyCane" and (tonumber(tool:GetAttribute("CaneTier")) or 0) >= 3 then
        wantForm = true -- tier-3 cane is only a gun transformed; convert a backpack cane too
    end
    local handle = RW.handleOf(tool, hrp)
    local formOk, formErr = RW.ensureForm(tool, wantForm)
    if not formOk then
        log("Throw: " .. weaponName .. " could not switch to its throwing form (" .. tostring(formErr) .. ")")
        RW.restoreTaskTool(character, humanoid, previousTool, tool)
        return "badform"
    end

    local function isCandyGun()
        return tool.Name == "CandyCane" and (tonumber(tool:GetAttribute("CaneTier")) or 0) >= 3
            and tool:GetAttribute("Transformed") == true
    end
    if isCandyGun() then
        -- Keyed as CandyCane/SnowPistol either way, the gun's own config
        -- carries the shot speed/cooldown for aim lead and fire gap.
        local gunCfg = RW.config("ThrowWeaponConfig")["SnowPistol"]
        if gunCfg then
            speed = tonumber(gunCfg.speed) or speed
            throwGap = (tonumber(gunCfg.cooldown) or 1) + 0.1
        end
    end

    local origin = hrp.CFrame
    local threwAny = false
    local caught = false
    local outcome = nil
    local startedAt = os.clock()
    local function addTrace(text)
        local trace = stats.trident.trace
        trace[#trace + 1] = string.format("[%.1f] %s", os.clock() - startedAt, text)
        if #trace > 24 then
            table.remove(trace, 1)
        end
    end

    local lastMove = -math.huge
    local waitStart = os.clock()
    local spamStart = nil
    local misses, noSpot, npcMoves = 0, 0, 0
    local forceMove = false
    local useWaitSpot = T.WaitPosition ~= nil

    aimState.releaseLocal = aimState.releaseLocal or {}
    local shot, shotConn = nil, nil
    local projectilesFolder = Workspace:FindFirstChild("Projectiles")
    if projectilesFolder then
        shotConn = projectilesFolder.ChildAdded:Connect(function(child)
            if child.Name == "ImpactVfx" then
                return
            end
            local bullet = child:IsA("BasePart") and child or child:FindFirstChildWhichIsA("BasePart", true)
            local _, _, shotRoot = getCharacterParts()
            if not (bullet and shotRoot) then
                return
            end
            local start = bullet.Position
            if (start - shotRoot.Position).Magnitude > 8 then
                return
            end
            local record = {start = start, last = start, ended = false}
            shot = record
            local localOffset = shotRoot.CFrame:PointToObjectSpace(start)
            if localOffset.Magnitude < 8 then
                aimState.releaseLocal[weaponName] = localOffset
            end
            task.spawn(function()
                while bullet.Parent and not record.ended do
                    record.last = bullet.Position
                    task.wait()
                end

                local targetPart = getModelRoot(model)
                record.gap = targetPart and (targetPart.Position - record.last).Magnitude or 0
                record.ended = true
            end)
        end)
    end

    local function reposition(reason)
        lastMove = os.clock()
        local part = getModelRoot(model)
        local _, _, root = getCharacterParts()
        if not (part and root) then
            return false
        end
        if useWaitSpot then
            useWaitSpot = false
            moveToThrowSpot(character, root, model)
            addTrace("moved to WaitPosition (" .. reason .. ")")
            return true
        end
        local sample = runawaySamples[model]
        local velocity = sample and Vector3.new(sample.vel.X, 0, sample.vel.Z) or Vector3.zero
        local spot = RW.pickSpot(character, model, part.Position, velocity, root.Position, reach, weaponName)
        if not spot then
            addTrace("no clear throwing spot found (" .. reason .. ")")
            return false
        end
        root.CFrame = CFrame.lookAt(spot, Vector3.new(part.Position.X, spot.Y, part.Position.Z))
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        settle(root)
        addTrace("moved to a clear spot (" .. reason .. ")")
        return true
    end

    while tridentRunning do
        if not runawayAlive(model) then
            caught = threwAny
            break
        end
        if stats.eventLock.Blocks("trident") then
            outcome = "yielded"
            break
        end
        if RW.lockBroken() then
            outcome = "retarget"
            break
        end
        local _, _, currentRoot = getCharacterParts()
        local part = getModelRoot(model)
        if not currentRoot or not part then
            break
        end
        sampleRunaway(model)

        if T.Teleport and useWaitSpot then
            reposition("wait spot")
            waitStart = os.clock()
            continue
        end
        if tool.Parent ~= character then
            tool = equipToolByName(character, humanoid, equipName)
            if not tool then
                if shotConn then
                    shotConn:Disconnect()
                end
                return "notool"
            end
            handle = RW.handleOf(tool, currentRoot)
            if not RW.ensureForm(tool, wantForm) then
                outcome = "badform"
                break
            end
            continue
        end
        if forceMove then
            forceMove = false
            if T.Teleport then
                reposition("no hit after several throws")
                continue
            end
        end

        do
            local flatDir = Vector3.new(part.Position.X - currentRoot.Position.X, 0, part.Position.Z - currentRoot.Position.Z)
            if flatDir.Magnitude > 0.5 and currentRoot.CFrame.LookVector:Dot(flatDir.Unit) < 0.99 then
                currentRoot.CFrame = CFrame.lookAt(currentRoot.Position, currentRoot.Position + flatDir)
                task.wait(0.05)
            end
        end
        local handlePos = handle.Position
        local distance = (part.Position - handlePos).Magnitude
        local aimPoint = computeAim(model, part, handlePos, speed)
        local sight = "clear"
        if T.LineOfSight and distance <= reach then
            local params, npcs = RW.sightParams(character, model)
            local sample = runawaySamples[model]
            local velocity = sample and sample.vel or Vector3.zero
            local predicted = part.Position + velocity * (T.ReleaseLead or 0.4)
            sight = RW.sight(params, npcs, RW.throwOrigins(currentRoot.CFrame, weaponName), part.Position, aimPoint, predicted)
        end

        local blocked = sight == "wall" or (sight == "npc" and not (T.ThrowThroughNpc == true and npcMoves >= 2))
        if distance > reach or blocked then
            if os.clock() - waitStart > T.WaitForRunawaySeconds then
                addTrace("gave up waiting for a throwable position")
                break
            end
            local wantMove = T.Teleport and os.clock() - lastMove > REPOSITION_GAP and (blocked or not T.WaitPosition) and not (sight == "npc" and npcMoves >= 2)
            if wantMove then
                if reposition(blocked and ("path blocked by " .. sight) or "out of range") then
                    noSpot = 0
                    if sight == "npc" then
                        npcMoves += 1
                    end
                else
                    noSpot += 1
                    if noSpot >= 2 then
                        addTrace("no clear throwing spot around the runaway")
                        outcome = "blocked"
                        break
                    end
                end
            else
                task.wait(0.1)
            end
            continue
        end
        waitStart = os.clock()
        noSpot = 0

        spamStart = spamStart or os.clock()
        if os.clock() - spamStart > ((stats.manualcook.cooking) and math.min(T.MaxSpamSeconds, 12) or T.MaxSpamSeconds) then
            addTrace("MaxSpamSeconds reached")
            break
        end
        if (weaponName == "SnowPistol" or isCandyGun()) and tool:GetAttribute("GunsOut") ~= true then
            task.wait(0.1)
            continue
        end

        shot = nil
        local readsBefore = aimState.reads
        aimState.point = aimPoint
        local attemptStart = os.clock()
        tool:Activate()
        while tridentRunning and os.clock() - attemptStart < T.ReleaseTimeout and aimState.reads == readsBefore do
            local livePart = getModelRoot(model)
            if livePart then
                sampleRunaway(model)
                aimState.point = computeAim(model, livePart, handle.Position, speed)
            end
            if not runawayAlive(model) then
                break
            end
            task.wait()
        end
        local released = aimState.reads > readsBefore
        addTrace(string.format("throw: dist=%.1f sight=%s released=%s waited=%.2fs alive=%s",
            distance, sight, tostring(released), os.clock() - attemptStart, tostring(runawayAlive(model))))
        task.wait(0.05)
        aimState.point = nil

        if released then
            threwAny = true
            stats.trident.thrown += 1
            misses += 1
            task.wait(math.max(0, throwGap - (os.clock() - attemptStart)))

            if T.LineOfSight and shot and shot.ended and runawayAlive(model) then
                local flew = (shot.last - shot.start).Magnitude
                if flew < distance * (T.ObstructedFraction or 0.7) - 2 and (shot.gap or 99) > 4 then
                    addTrace(string.format("projectile stopped after %.1f of %.1f studs: obstacle, picking a new spot", flew, distance))
                    forceMove = true
                    misses = 0
                end
            end
            if T.LineOfSight and misses >= T.RepickAfterMisses and runawayAlive(model) then
                misses = 0
                forceMove = true
            end
        else
            stats.trident.ignored += 1
            task.wait(T.ThrowRetryDelay)
        end
    end
    aimState.point = nil
    if shotConn then
        shotConn:Disconnect()
    end

    if isStale() then
        return caught and "caught" or outcome or "failed"
    end
    local _, _, finalRoot = getCharacterParts()
    if finalRoot and T.ReturnToOrigin then
        stats.calm.Return(finalRoot, origin)
    end
    RW.restoreTaskTool(character, humanoid, previousTool, tool)
    return caught and "caught" or outcome or "failed"
end

local function listRunawayWeapons(mode)
    local function check(name)
        local info = RW.info(name)
        if mode == "swing" then
            return info.canSwing
        elseif mode == "throw" then
            return info.canThrow
        end
        return info.canSwing or info.canThrow
    end
    local names, seen = {}, {}
    local function scan(container)
        if not container then
            return
        end
        for _, tool in ipairs(container:GetChildren()) do
            if tool:IsA("Tool") and not seen[tool.Name] and check(tool.Name) then
                seen[tool.Name] = true
                names[#names + 1] = tool.Name
            end
        end
    end
    scan(LocalPlayer.Character)
    scan(LocalPlayer:FindFirstChildOfClass("Backpack"))
    table.sort(names)
    return names
end

local function swingAtRunaway(model, weaponName)
    local T = CONFIG.Trident
    weaponName = weaponName or T.SwingWeaponName
    local info = RW.info(weaponName)
    if not info.canSwing then
        log("Swing: " .. weaponName .. " cannot swing (it only throws)")
        return "badweapon"
    end
    local character, humanoid, hrp = getCharacterParts()
    if not character then
        return "failed"
    end
    local tool, previousTool = smartEquipWeapon(character, humanoid, weaponName)
    if not tool then
        log("Swing: " .. weaponName .. " is not in the Character or Backpack")
        return "notool"
    end
    local formOk, formErr = RW.ensureForm(tool, info.swingForm)
    if not formOk then
        log("Swing: " .. weaponName .. " could not switch to its swinging form (" .. tostring(formErr) .. ")")
        RW.restoreTaskTool(character, humanoid, previousTool, tool)
        return "badform"
    end

    local origin = hrp.CFrame
    local startedAt = os.clock()
    local swungAny, caught, positioned = false, false, false
    local retarget = false
    local nextSwing = 0
    local lookDir = nil
    local lastPartPos, lastPartAt = nil, nil
    local rawSpeed = 0
    local airSince = nil
    -- while cooking is active, keep the catch trip short so cooking resumes
    -- right away (the session is parked, not discarded, at pan-safe yields)
    local swingBudget = (stats.manualcook and stats.manualcook.cooking) and math.min(T.SwingMaxSeconds, 12) or T.SwingMaxSeconds
    local flingCount = 0
    local flingCounted = false
    local groundParams = RaycastParams.new()
    groundParams.FilterType = Enum.RaycastFilterType.Exclude
    local function runawayGrounded(part)
        local ignore = {}
        if character then
            ignore[#ignore + 1] = character
        end
        local npcs = Workspace:FindFirstChild("ClientNPCs")
        if npcs then
            ignore[#ignore + 1] = npcs
        end
        groundParams.FilterDescendantsInstances = ignore
        local hit = Workspace:Raycast(part.Position + Vector3.new(0, 2, 0), Vector3.new(0, -6, 0), groundParams)
        return hit ~= nil and hit.Normal.Y > 0.6
    end
    local function addTrace(text)
        local trace = stats.trident.trace
        trace[#trace + 1] = string.format("[%.1f] %s", os.clock() - startedAt, text)
        if #trace > 24 then
            table.remove(trace, 1)
        end
    end

    while tridentRunning do
        if not runawayAlive(model) then
            caught = swungAny
            break
        end
        if stats.eventLock.Blocks("trident") then
            retarget = true
            break
        end
        if RW.lockBroken() then
            retarget = true
            break
        end
        local _, _, root = getCharacterParts()
        local part = getModelRoot(model)
        if not root or not part then
            break
        end
        local now = os.clock()
        if now - startedAt > swingBudget then
            addTrace("SwingMaxSeconds reached")
            break
        end
        if tool.Parent ~= character then
            tool = equipToolByName(character, humanoid, weaponName)
            if not tool then
                return "notool"
            end
        end

        sampleRunaway(model)
        local sample = runawaySamples[model]
        local velocity = sample and sample.vel or Vector3.zero
        -- Never chase/swing an airborne or flung runaway: teleporting after
        -- a flying body every tick also trips the game's movement sync
        -- ("still syncing" rejects), so swings register from a stale server
        -- position and never land. Wait for it to land instead. Raw speed is
        -- measured here because sampleRunaway clamps >60 to 0.
        if lastPartPos and lastPartAt then
            local dtRaw = now - lastPartAt
            if dtRaw >= 0.03 then
                rawSpeed = ((part.Position - lastPartPos) / dtRaw).Magnitude
                if rawSpeed > 55 and not flingCounted then
                    flingCounted = true
                    flingCount += 1
                elseif rawSpeed <= 55 then
                    flingCounted = false
                end
                lastPartPos, lastPartAt = part.Position, now
            end
        else
            lastPartPos, lastPartAt = part.Position, now
            rawSpeed = 0
        end
        if flingCount >= 4 then
            -- hits keep launching it instead of catching: stop after the
            -- fourth launch, skip it, and get back to cooking right away
            -- (a landed hit launches it 55+ studs, so no distance leash --
            -- the airborne wait + this count + the time budget bound it)
            addTrace("runaway flung 4 times, giving up this encounter")
            tridentSkip[model] = os.clock() + T.SkipSeconds
            retarget = true
            break
        end
        if not runawayGrounded(part) or rawSpeed > 55 then
            airSince = airSince or now
            if now - airSince > 6 then
                addTrace("runaway airborne/flung too long, giving up this encounter")
                tridentSkip[model] = os.clock() + T.SkipSeconds
                retarget = true
                break
            end
            task.wait(T.SwingTick)
            continue
        end
        airSince = nil
        local flat = Vector3.new(velocity.X, 0, velocity.Z)
        if flat.Magnitude > 1 then
            lookDir = flat.Unit
        elseif not lookDir then
            local toward = Vector3.new(part.Position.X - root.Position.X, 0, part.Position.Z - root.Position.Z)
            lookDir = toward.Magnitude > 0.1 and toward.Unit or root.CFrame.LookVector
        end
        -- Teleport only when actually out of place, settle for movement
        -- sync (incl. the sync guard's extra delay), then swing in the SAME
        -- iteration if still in reach. Gating the swing on being near the
        -- stand spot at iteration start starves it: a moving runaway has
        -- always left that spot by the time settling finishes
        -- (teleport -> settle -> moved -> teleport forever, never swinging).
        -- Lead the stand spot by the settle time ONLY: at Activate the
        -- target should be ~SwingStandBehind ahead (bot behind it, no
        -- collision fling), drifting to ~+4 by hit-marker time (+0.234s,
        -- measured on the bat) -- still inside the hit box (1 behind..9
        -- ahead). Leading by settle+marker overshoots INTO the target's
        -- path (dist ~0.3 observed) and launches it on contact.
        local settleTime = T.SwingSettle + stats.syncGuard.Extra()
        local predicted = part.Position + velocity * settleTime
        local standPos = Vector3.new(predicted.X, part.Position.Y, predicted.Z) - lookDir * T.SwingStandBehind
        if (root.Position - standPos).Magnitude > 2 then
            root.CFrame = CFrame.lookAt(standPos, standPos + lookDir)
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            if not positioned then
                positioned = true
                addTrace("moved behind the runaway")
            end
            task.wait(settleTime)
            -- refresh target state after settling before deciding to swing
            local _, _, rootAfter = getCharacterParts()
            local partAfter = getModelRoot(model)
            if rootAfter then
                root = rootAfter
            end
            if partAfter then
                part = partAfter
            end
            sampleRunaway(model)
            local sampleAfter = runawaySamples[model]
            velocity = sampleAfter and sampleAfter.vel or velocity
            if lastPartPos and lastPartAt then
                local dtAfter = os.clock() - lastPartAt
                if dtAfter >= 0.03 then
                    rawSpeed = ((part.Position - lastPartPos) / dtAfter).Magnitude
                    lastPartPos, lastPartAt = part.Position, os.clock()
                end
            end
            now = os.clock()
        else
            local flatLook = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
            if flatLook.Magnitude > 0.1 and flatLook.Unit:Dot(lookDir) < 0.85 then
                root.CFrame = CFrame.lookAt(root.Position, root.Position + lookDir)
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
            end
        end
        if now >= nextSwing and rawSpeed < 40 and runawayGrounded(part) and (root.Position - part.Position).Magnitude <= 6 then
            nextSwing = now + T.SwingGap
            swungAny = true
            stats.trident.swings += 1
            tool:Activate()
            addTrace(string.format("swing: dist=%.1f alive=%s", (part.Position - root.Position).Magnitude, tostring(runawayAlive(model))))
            -- linger: freeze through the whole swing window (hit marker at
            -- ~0.24s, game swing cooldown 0.5s) before any further teleport
            -- moves the character out of its own hit registration
            task.wait(0.5)
        end
        task.wait(T.SwingTick)
    end

    if isStale() then
        return caught and "caught" or "failed"
    end
    local _, _, finalRoot = getCharacterParts()
    if finalRoot and T.ReturnToOrigin then
        stats.calm.Return(finalRoot, origin)
    end
    RW.restoreTaskTool(character, humanoid, previousTool, tool)
    return caught and "caught" or (retarget and "retarget") or "failed"
end

function RW.plan()
    local T = CONFIG.Trident
    local owned = {}
    local function scan(container)
        if container then
            for _, tool in ipairs(container:GetChildren()) do
                if tool:IsA("Tool") and not owned[tool.Name] and not RW.isPreview(tool) then
                    owned[tool.Name] = tool
                end
            end
        end
    end
    scan(LocalPlayer.Character)
    scan(LocalPlayer:FindFirstChildOfClass("Backpack"))
    local throwList, swingList = {}, {}
    local throwConfig = RW.config("ThrowWeaponConfig")
    for name, tool in pairs(owned) do
        local info = RW.info(name)
        local speed = throwConfig[name] and throwConfig[name].speed or 0
        if info.canThrow or info.canSwing then
            if info.dual then
                local transformed = tool:GetAttribute("Transformed") == true
                if info.canThrow then
                    throwList[#throwList + 1] = {name = name, speed = speed, flip = info.throwForm ~= nil and info.throwForm ~= transformed}
                end
                if info.canSwing then
                    swingList[#swingList + 1] = {name = name, speed = speed, flip = info.swingForm ~= nil and info.swingForm ~= transformed}
                end
            else
                if info.canThrow then
                    throwList[#throwList + 1] = {name = name, speed = speed, flip = false}
                end
                if info.canSwing then
                    swingList[#swingList + 1] = {name = name, speed = speed, flip = false}
                end
            end
        end
    end
    local function pick(list, preferred)
        local best, bestScore
        for _, entry in ipairs(list) do
            local score = (entry.flip and 0 or 1000) + (entry.name == preferred and 500 or 0) + entry.speed
            if not bestScore or score > bestScore then
                best, bestScore = entry.name, score
            end
        end
        return best
    end
    return {throw = pick(throwList, T.ChosenWeapon or T.WeaponName), swing = pick(swingList, T.ChosenWeapon or T.SwingWeaponName)}
end

function RW.roleOf(tool)
    if tool.Name == "CandyCane" and (tonumber(tool:GetAttribute("CaneTier")) or 0) >= 3 and tool:GetAttribute("Transformed") == true then
        local info = RW.info("SnowPistol")
        info.throwKey = "SnowPistol"
        return "throw", info
    end
    local info = RW.info(tool.Name)
    local transformed = tool:GetAttribute("Transformed") == true
    local throwOk = info.canThrow and (info.throwForm == nil or info.throwForm == transformed)
    local swingOk = info.canSwing and (info.swingForm == nil or info.swingForm == transformed)
    if throwOk and swingOk then
        return aimState.hooked and "throw" or "swing", info
    elseif throwOk then
        return "throw", info
    elseif swingOk then
        return "swing", info
    end
    return nil, info
end

function RW.useHeld()
    return CONFIG.Trident.AutoUseHeld ~= false
end

function RW.isPreview(tool)
    return tool ~= nil and tool:GetAttribute("WP_Preview") == true
end

function RW.held()
    local character = LocalPlayer.Character
    local tool = character and findHeldTool(character)
    if not tool then
        return nil, "equip a weapon in your hand", "none"
    end
    if tool:GetAttribute("Inspecting") == true then
        return nil, tool.Name .. " is changing form", "inspecting"
    end
    local role, info = RW.roleOf(tool)
    if not role then
        if info.canThrow or info.canSwing then
            return nil, tool.Name .. " is in a form that cannot catch runaways", "norole"
        end
        return nil, tool.Name .. " cannot catch runaways", "norole"
    end
    return {tool = tool, name = tool.Name, role = role, throwKey = info.throwKey, transformed = tool:GetAttribute("Transformed") == true, preview = RW.isPreview(tool) or nil}
end

function RW.lockBroken()
    local lock = RW.lock
    if not lock then
        return false
    end
    if lock.preview then

        local previewTool = lock.tool
        local parent = previewTool.Parent
        if not (parent and (parent == LocalPlayer.Character or parent == LocalPlayer:FindFirstChildOfClass("Backpack"))) then
            return true
        end
        local current = LocalPlayer.Character and findHeldTool(LocalPlayer.Character)
        if current and current ~= previewTool and (current:GetAttribute("WP_Preview") == true or current.Name ~= lock.standIn) then
            return true
        end
        return false
    end
    local character = LocalPlayer.Character
    if not (character and lock.tool.Parent == character) then
        return true
    end
    return lock.tool:GetAttribute("Inspecting") == true or RW.roleOf(lock.tool) ~= lock.role
end

function RW.standIn(role, likeName)
    local T = CONFIG.Trident
    local owned, names = {}, {}
    local function scan(container)
        if container then
            for _, tool in ipairs(container:GetChildren()) do
                if tool:IsA("Tool") and not RW.isPreview(tool) and not owned[tool.Name] then
                    owned[tool.Name] = tool
                    names[#names + 1] = tool.Name
                end
            end
        end
    end
    scan(LocalPlayer.Character)
    scan(LocalPlayer:FindFirstChildOfClass("Backpack"))
    table.sort(names)
    local throwConfig = RW.config("ThrowWeaponConfig")
    local likeSpeed = throwConfig[likeName] and throwConfig[likeName].speed
    local best, bestScore
    for _, name in ipairs(names) do
        local info = RW.info(name)
        local can, needForm
        if role == "throw" then
            can, needForm = info.canThrow, info.throwForm
        else
            can, needForm = info.canSwing, info.swingForm
        end
        if can then
            local transformed = owned[name]:GetAttribute("Transformed") == true
            local score = (needForm ~= nil and needForm ~= transformed) and 0 or 1000
            if name == likeName then
                score += 2000
            end
            if role ~= "throw" and name == T.FallbackWeaponName then
                score += 300
            end
            local speed = throwConfig[name] and throwConfig[name].speed
            if role == "throw" and likeSpeed and speed then
                score += 200 - math.min(200, math.abs(speed - likeSpeed))
            end
            if not bestScore or score > bestScore then
                best, bestScore = name, score
            end
        end
    end
    return best
end

function RW.standInFor(held)
    local T = CONFIG.Trident
    if held.role == "throw" and aimState.hooked then
        local name = RW.standIn("throw", held.name)
        if name then
            return name, "throw"
        end
    end
    return RW.standIn("swing", held.name) or T.FallbackWeaponName or T.SwingWeaponName, "swing"
end

function RW.catchAuto(model)
    local T = CONFIG.Trident
    if RW.useHeld() then
        local held, why, kind = RW.held()
        if held then
            if held.preview then
                local standName, standRole = RW.standInFor(held)
                stats.trident.status = "Auto: " .. held.name .. " (" .. held.role .. ") -> " .. standRole .. " with " .. tostring(standName)
                RW.lock = {tool = held.tool, role = held.role, preview = true, standIn = standName}
                local previewResult
                if standRole == "throw" then
                    previewResult = catchRunaway(model, standName)
                else
                    previewResult = swingAtRunaway(model, standName)
                end
                RW.lock = nil
                return previewResult
            end
            if held.role == "throw" and not aimState.hooked then
                return "nohook"
            end
            RW.lock = {tool = held.tool, role = held.role}
            local result
            if held.role == "throw" then
                result = catchRunaway(model, held.throwKey or held.name)
            else
                result = swingAtRunaway(model, held.name)
            end
            RW.lock = nil
            return result
        end
        if kind == "inspecting" then
            stats.trident.status = "Auto: " .. why
            return "nohold"
        end
        if not T.AutoFallbackOwned and kind ~= "preview" then
            return swingAtRunaway(model, T.FallbackWeaponName or T.SwingWeaponName)
        end
    end
    -- Explicit UI pick (ChosenWeapon) wins over the throw/swing preferences:
    -- e.g. picking a swing-only bat must swing the bat, not throw the
    -- FinalTrident just because throw is tried first in the plan below.
    local chosen = T.ChosenWeapon
    if chosen and table.find(listRunawayWeapons("auto"), chosen) then
        local info = RW.info(chosen)
        if info.canThrow and aimState.hooked then
            local r = catchRunaway(model, chosen)
            if r == "caught" then
                return r
            end
            if r ~= "notool" and r ~= "badweapon" then
                if info.canSwing and tridentRunning and runawayAlive(model) then
                    return swingAtRunaway(model, chosen)
                end
                return r
            end
        elseif info.canSwing then
            local r = swingAtRunaway(model, chosen)
            if r ~= "notool" and r ~= "badweapon" then
                return r
            end
        end
        -- chosen unusable right now (throw-only without hook, equip failed):
        -- fall through to the normal plan below
    end
    local plan = RW.plan()
    if not plan.throw and not plan.swing then
        -- No usable owned catch weapon: Pan is the last resort only, not
        -- the first choice in Auto mode. Returns "notool" itself if unowned.
        return swingAtRunaway(model, T.FallbackWeaponName or T.SwingWeaponName)
    end
    local result = "failed"
    if plan.throw and aimState.hooked then
        result = catchRunaway(model, plan.throw)
        if result == "caught" then
            return result
        end
    end
    if plan.swing and tridentRunning and runawayAlive(model) then
        return swingAtRunaway(model, plan.swing)
    end
    if result == "notool" or result == "badweapon" then
        result = "failed"
    end
    return result
end

local function tridentLoop()
    local T = CONFIG.Trident
    local stopReason
    stats.trident.status = "running"
    log("Trident auto-catch started")
    local ownPlots, ownPlotsStamp = {}, -math.huge
    local function inScope(model)
        local scope = T.Scope
        if scope ~= "own" and scope ~= "own_hired" then
            return true
        end
        local now = os.clock()
        if now - ownPlotsStamp > 1 then
            ownPlotsStamp = now
            ownPlots = {}
            local userId = LocalPlayer.UserId
            for _, plot in ipairs(Workspace:GetChildren()) do
                if plot:GetAttribute("Owner") == userId then
                    ownPlots[plot.Name] = true
                end
            end
        end
        local plotName = model:GetAttribute("NPCPlotName")
        if plotName == nil then
            return false
        end
        if ownPlots[plotName] then
            return true
        end
        return scope == "own_hired" and plotName == LocalPlayer:GetAttribute("WorkPlot")
    end
    while tridentRunning do
        local _, _, root = getCharacterParts()
        local folder = Workspace:FindFirstChild("ClientNPCs")
        local best, bestDistance
        if folder then
            for _, model in ipairs(folder:GetChildren()) do
                if model:IsA("Model") and model:GetAttribute("IsRunaway") == true and inScope(model) then
                    sampleRunaway(model)
                    local blocked = tridentSkip[model]
                    if root and (not blocked or blocked <= os.clock()) then
                        local part = getModelRoot(model)
                        if part then
                            local distance = (part.Position - root.Position).Magnitude
                            if not bestDistance or distance < bestDistance then
                                best, bestDistance = model, distance
                            end
                        end
                    end
                end
            end
        end
        for model in pairs(runawaySamples) do
            if not model.Parent then
                runawaySamples[model] = nil
                tridentSkip[model] = nil
            end
        end
        local heldReady = true
        if best and T.Mode == "auto" and RW.useHeld() then
            local held, why, kind = RW.held()
            if kind == "inspecting" then
                heldReady = false
                stats.trident.status = "Auto: " .. why
            elseif tostring(stats.trident.status):sub(1, 6) == "Auto: " then
                stats.trident.status = "running"
            end
        end
        if best and heldReady and acquireMovement("trident", 3) then
            local mode = (T.Mode == "swing" or T.Mode == "auto") and T.Mode or "throw"
            local weaponName = mode == "swing" and T.SwingWeaponName or (mode == "auto" and (T.FallbackWeaponName or T.SwingWeaponName) or T.WeaponName)
            local ok, result
            if mode == "swing" then
                ok, result = pcall(swingAtRunaway, best, T.SwingWeaponName)
            elseif mode == "auto" then
                ok, result = pcall(RW.catchAuto, best)
            elseif aimState.hooked then
                ok, result = pcall(catchRunaway, best, T.WeaponName)
            else
                ok, result = true, "nohook"
            end
            releaseMovement("trident")
            RW.lock = nil
            aimState.point = nil
            if ok and result == "caught" then
                stats.trident.caught += 1
            elseif ok and result == "notool" then
                stopReason = "no " .. weaponName .. " in inventory"
                tridentRunning = false
            elseif ok and result == "badweapon" then
                stopReason = weaponName .. " cannot be used in " .. mode .. " mode"
                tridentRunning = false
            elseif ok and result == "nohook" then
                stats.trident.status = "throw mode needs hookmetamethod (missing here); switch to swing"
                tridentSkip[best] = os.clock() + T.SkipSeconds
            elseif ok and (result == "retarget" or result == "nohold" or result == "yielded") then

            elseif tridentRunning or not ok then
                if not ok then
                    warn("[KarinderyaWorkers] trident error: " .. tostring(result))
                end
                stats.trident.failed += 1
                tridentSkip[best] = os.clock() + T.SkipSeconds
            end
        end
        task.wait(T.PollInterval)
    end
    aimState.point = nil
    stats.trident.status = stopReason or "stopped"
    log("Trident auto-catch stopped. thrown=" .. stats.trident.thrown .. " caught=" .. stats.trident.caught .. " failed=" .. stats.trident.failed)
end

local kitchenRunning = false
local assignRunning, serveRunning = false, false
local assignRun, serveRun = 0, 0
local assignConns, serveConns = {}, {}
local counterDirty = true
local pendingAssign = nil
local cookJobs = {}
local dishSeen = setmetatable({}, {__mode = "k"})
local npcBlocked = {}
local nextTripAt = 0
local cachedPlot = nil
local promptSet, promptPlot, promptConns = {}, nil, {}
local kitchenStatus = {assign = "", deliver = ""}
local deliveryAvailable = type(fireproximityprompt) == "function"

local function refreshKitchenStatus()
    if assignRunning then
        stats.kitchen.assignStatus = kitchenStatus.assign ~= "" and kitchenStatus.assign or "running"
    end
    if serveRunning then
        stats.kitchen.serveStatus = kitchenStatus.deliver ~= "" and kitchenStatus.deliver or "waiting for dishes"
    end
    if serveRunning and kitchenStatus.deliver ~= "" then
        stats.kitchen.status = kitchenStatus.deliver
    elseif assignRunning and kitchenStatus.assign ~= "" then
        stats.kitchen.status = kitchenStatus.assign
    elseif kitchenRunning then
        stats.kitchen.status = "running"
    end
end

local function setAssignStatus(text)
    kitchenStatus.assign = text
    refreshKitchenStatus()
end

local function setDeliverStatus(text)
    kitchenStatus.deliver = text
    refreshKitchenStatus()
end

local function assignActive(run)
    return assignRunning and run == assignRun and not isStale()
end

local function serveActive(run)
    return serveRunning and run == serveRun and not isStale()
end

local function getPlot()
    local hired = CONFIG.Plot.Mode == "hired" or (CONFIG.Plot.Mode == "both" and CONFIG.Plot.Active == "hired")
    local workPlot = hired and LocalPlayer:GetAttribute("WorkPlot") or nil
    local userId = LocalPlayer.UserId
    local cached = cachedPlot
    if cached and cached.Parent == Workspace then
        if hired then
            if workPlot ~= nil and cached.Name == workPlot then
                return cached
            end
        elseif cached:GetAttribute("Owner") == userId then
            return cached
        end
    end
    cachedPlot = nil
    for _, child in ipairs(Workspace:GetChildren()) do
        if string.find(child.Name, "^Karenderya") then
            local match
            if hired then
                match = workPlot ~= nil and child.Name == workPlot
            else
                match = child:GetAttribute("Owner") == userId
            end
            if match then
                cachedPlot = child
                return child
            end
        end
    end
    return nil
end

local function unbindPrompts()
    for _, connection in ipairs(promptConns) do
        pcall(function()
            connection:Disconnect()
        end)
    end
    promptConns = {}
    promptSet = {}
    promptPlot = nil
end

local function bindPrompts(plot)
    if promptPlot == plot then
        return
    end
    unbindPrompts()
    promptPlot = plot
    for _, descendant in ipairs(plot:GetDescendants()) do
        if descendant:IsA("ProximityPrompt") then
            promptSet[descendant] = true
        end
    end
    promptConns[#promptConns + 1] = plot.DescendantAdded:Connect(function(descendant)
        if descendant:IsA("ProximityPrompt") then
            promptSet[descendant] = true
        end
    end)
    promptConns[#promptConns + 1] = plot.DescendantRemoving:Connect(function(descendant)
        promptSet[descendant] = nil
    end)
end

local function promptPosition(prompt)
    local parent = prompt.Parent
    if parent and parent:IsA("BasePart") then
        return parent.Position
    elseif parent and parent:IsA("Attachment") then
        return parent.WorldPosition
    elseif parent and parent:IsA("Model") then
        return parent:GetPivot().Position
    end
    return nil
end

stats.kitchenNav = (function()
    local nav = {floorStops = 0, fallbackStops = 0, homeTrips = 0, homeOk = 0, homeFail = 0, last = "",
        landStops = 0, hoverStops = 0, stayStops = 0, inPlaceTries = 0, inPlaceOk = 0, inPlaceFail = 0, skipped = 0,
        lastMove = 0, serveSkip = setmetatable({}, {__mode = "k"})}
    local RADII = {2, 3, 4, 5}
    local ANGLES = 16
    local BODY = Vector3.new(1.8, 4.2, 1.8)
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    rayParams.RespectCanCollide = true
    local boxParams = OverlapParams.new()
    boxParams.FilterType = Enum.RaycastFilterType.Exclude
    boxParams.RespectCanCollide = true

    local function refreshIgnore()
        local list = {}
        for _, player in ipairs(Players:GetPlayers()) do
            if player.Character then
                list[#list + 1] = player.Character
            end
        end
        local npcs = Workspace:FindFirstChild("ClientNPCs")
        if npcs then
            list[#list + 1] = npcs
        end
        rayParams.FilterDescendantsInstances = list
        boxParams.FilterDescendantsInstances = list
    end

    local function rootHeight(character)
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if humanoid and root then
            return humanoid.HipHeight + root.Size.Y / 2
        end
        return 3
    end

    local function floorSpot(x, z, levelY, height)
        local hit = Workspace:Raycast(Vector3.new(x, levelY + 0.6, z), Vector3.new(0, -12, 0), rayParams)
        if not hit or hit.Normal.Y < 0.7 then
            return nil
        end
        local drop = levelY - hit.Position.Y
        if drop < 1 or drop > 7 then
            return nil
        end
        local spot = Vector3.new(x, hit.Position.Y + height, z)
        if #Workspace:GetPartBoundsInBox(CFrame.new(spot), BODY, boxParams) > 0 then
            return nil
        end
        return spot, hit
    end

    function nav.StandFor(stop, character)
        if not CONFIG.Kitchen.NaturalStand then
            return nil
        end
        local first = stop.prompts[1]
        if not first or first:GetAttribute("TableAction") ~= "GetFood" then
            return nil
        end
        local points, sum, reach = {}, Vector3.zero, math.huge
        for _, prompt in ipairs(stop.prompts) do
            local pos = prompt.Parent and promptPosition(prompt)
            if pos then
                points[#points + 1] = pos
                sum += pos
                reach = math.min(reach, prompt.MaxActivationDistance)
            end
        end
        if #points == 0 then
            return nil
        end
        local center = sum / #points
        local height = rootHeight(character)
        refreshIgnore()
        local best, bestScore
        for _, radius in ipairs(RADII) do
            for i = 0, ANGLES - 1 do
                local angle = i / ANGLES * math.pi * 2
                local spot, hit = floorSpot(center.X + math.cos(angle) * radius, center.Z + math.sin(angle) * radius, center.Y, height)
                if spot then
                    local covered = 0
                    for _, pos in ipairs(points) do
                        if (pos - spot).Magnitude <= reach - 1 then
                            covered += 1
                        end
                    end
                    if covered > 0 then

                        local score = covered * 1000 - radius * 10
                        if string.find(string.lower(hit.Instance.Name), "kitchen", 1, true) then
                            score += 200
                        end
                        if not bestScore or score > bestScore then
                            best, bestScore = spot, score
                        end
                    end
                end
            end
        end
        if not best then
            nav.fallbackStops += 1
            return nil
        end
        nav.floorStops += 1
        return CFrame.lookAt(best, Vector3.new(center.X, best.Y, center.Z))
    end

    function nav.Home(character)
        local plot = getPlot()
        local folder = plot and plot:FindFirstChild("Spawn")
        local part = folder and (folder:FindFirstChild("Spawn") or folder:FindFirstChildWhichIsA("BasePart", true))
        if not part or not part:IsA("BasePart") then
            return nil
        end
        refreshIgnore()
        local hit = Workspace:Raycast(part.Position + Vector3.new(0, 3, 0), Vector3.new(0, -8, 0), rayParams)
        local top = hit and hit.Position.Y or (part.Position.Y + part.Size.Y / 2)
        return CFrame.new(part.Position.X, top + rootHeight(character), part.Position.Z)
    end

    function nav.Place(root, cf)
        root.CFrame = cf
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        nav.lastMove = os.clock()
    end

    function nav.LandFor(position, character)
        if not CONFIG.Kitchen.LandOnFloor then
            return nil
        end
        local ok, result = pcall(function()
            refreshIgnore()
            local hit = Workspace:Raycast(position, Vector3.new(0, -14, 0), rayParams)
            if not hit or hit.Normal.Y < 0.7 then
                return nil
            end
            local drop = position.Y - hit.Position.Y
            if drop < 1 or drop > 12 then
                return nil
            end
            return Vector3.new(position.X, hit.Position.Y + rootHeight(character), position.Z)
        end)
        if ok and result then
            nav.landStops += 1
            return result
        end
        nav.hoverStops += 1
        return nil
    end

    function nav.Grounded(character)
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid then
            return false
        end
        local state = humanoid:GetState()
        return state ~= Enum.HumanoidStateType.Freefall and state ~= Enum.HumanoidStateType.Jumping
            and state ~= Enum.HumanoidStateType.Flying and state ~= Enum.HumanoidStateType.Dead
    end

    function nav.SettleLeft()
        local tp = stats.syncGuard.tp
        local last = math.max(nav.lastMove, tp and tp.at or 0)
        return nav.Settle() - (os.clock() - last)
    end

    function nav.Settle()
        local K = CONFIG.Kitchen
        local base = K.SettleTime
        local ok, ping = pcall(function()
            return LocalPlayer:GetNetworkPing()
        end)
        if ok and type(ping) == "number" and ping == ping then
            base = math.clamp(ping * 1.25 + 0.05, K.SettleTime, math.max(K.SettleTime, K.MaxSettleTime or 0.8))
        end
        return base + stats.syncGuard.Extra()
    end

    function nav.WaitRefusal(sentAt, fired)
        local guard = stats.syncGuard
        local ok, ping = pcall(function()
            return LocalPlayer:GetNetworkPing()
        end)
        local window = math.clamp(((ok and type(ping) == "number" and ping == ping) and ping or 0.05) * 2 + 0.15, 0.25, 0.6)
        local deadline = sentAt + window
        while true do
            if guard.RejectedSince(sentAt) then
                return true
            end
            local pending = false
            for _, prompt in ipairs(fired) do
                if prompt.Parent and prompt.Enabled then
                    pending = true
                    break
                end
            end
            if not pending or os.clock() >= deadline then
                return guard.RejectedSince(sentAt)
            end
            task.wait()
        end
    end

    return nav
end)()

local function inspectHands(character)
    local food, blocker = 0, nil
    for _, child in ipairs(character:GetChildren()) do
        if child:IsA("Accessory") then
            if child:GetAttribute("IsFood") then
                food += 1
            elseif child:GetAttribute("IsDirty") then
                blocker = "a dirty dish"
            elseif child:GetAttribute("IsSoftdrink") then
                blocker = "a softdrink"
            elseif child:GetAttribute("IsGarbage") then
                blocker = "garbage"
            end
        end
    end
    return food, blocker
end

local function currentHands()
    local character = LocalPlayer.Character
    if not character then
        return 0, nil
    end
    return inspectHands(character)
end

local function readyDishes(plot)
    local list = {}
    local serve = plot:FindFirstChild("Serve")
    if not serve then
        return list
    end
    for _, slot in ipairs(serve:GetChildren()) do
        if slot:IsA("BasePart") then
            for _, dish in ipairs(slot:GetChildren()) do
                if dish:IsA("Model") and string.find(dish.Name, "^Cooked_") then
                    local prompt = dish:FindFirstChildWhichIsA("ProximityPrompt", true)
                    if prompt and prompt.Enabled and prompt:GetAttribute("TableAction") == "GetFood" then
                        list[#list + 1] = {model = dish, prompt = prompt}
                        if not dishSeen[dish] then
                            dishSeen[dish] = os.clock()
                        end
                    end
                end
            end
        end
    end
    return list
end

local function enabledServePrompts()
    local list = {}
    local now = os.clock()
    local parked = stats.kitchenNav.serveSkip
    for prompt in pairs(promptSet) do
        if prompt.Parent and prompt.Enabled and prompt:GetAttribute("TableAction") == "Serve" then
            local until_ = parked[prompt]
            if not until_ or until_ <= now then
                list[#list + 1] = prompt
            end
        end
    end
    return list
end

local function planStops(prompts, startPos)
    local K = CONFIG.Kitchen
    local remaining = {}
    for _, prompt in ipairs(prompts) do
        local pos = promptPosition(prompt)
        if pos then
            remaining[#remaining + 1] = {prompt = prompt, pos = pos}
        end
    end
    local stops, cursor = {}, startPos
    while #remaining > 0 do
        local bestIndex, bestDist
        for i, item in ipairs(remaining) do
            local dist = (item.pos - cursor).Magnitude
            if not bestDist or dist < bestDist then
                bestIndex, bestDist = i, dist
            end
        end
        local anchor = remaining[bestIndex].pos
        local stop = {position = anchor + K.StandOffset, prompts = {}}
        local i = 1
        while i <= #remaining do
            if (remaining[i].pos - anchor).Magnitude <= K.PromptReach then
                stop.prompts[#stop.prompts + 1] = remaining[i].prompt
                table.remove(remaining, i)
            else
                i += 1
            end
        end
        stops[#stops + 1] = stop
        cursor = anchor
    end
    return stops
end

local function visitStops(stops, run)
    local K = CONFIG.Kitchen
    local nav = stats.kitchenNav
    for _, stop in ipairs(stops) do
        if not serveActive(run) then
            return
        end
        local character, _, root = getCharacterParts()
        if not root then
            return
        end

        local standCF = nav.StandFor(stop, character)

        local landPos = (not standCF) and nav.LandFor(stop.position, character) or nil
        local function goToStop(target)
            if standCF then
                nav.Place(target, standCF)
            else
                placeKeepingRotation(target, landPos or stop.position)
                nav.lastMove = os.clock()
            end
        end

        local function inReach(rootNow)
            local any = false
            for _, prompt in ipairs(stop.prompts) do
                if prompt.Parent and prompt.Enabled then
                    local pos = promptPosition(prompt)
                    if not pos or (pos - rootNow.Position).Magnitude > prompt.MaxActivationDistance - 1.5 then
                        return false
                    end
                    any = true
                end
            end
            return any
        end

        local function fireAll(rootNow)
            local sentAt, fired = nil, {}
            for _, prompt in ipairs(stop.prompts) do
                local pos = promptPosition(prompt)

                if prompt.Parent and prompt.Enabled and pos
                    and (pos - rootNow.Position).Magnitude <= prompt.MaxActivationDistance - 0.5 then
                    sentAt = sentAt or os.clock()
                    fireproximityprompt(prompt)
                    fired[#fired + 1] = prompt
                    task.wait(K.FireGap)
                end
            end
            return sentAt, fired
        end

        local stay = CONFIG.Kitchen.StayIfInReach and inReach(root) and nav.Grounded(character)
        if stay then
            nav.stayStops += 1
            local left = nav.SettleLeft()
            if left > 0 then
                task.wait(left)
            end
        else
            goToStop(root)
            task.wait(nav.Settle())
        end
        local _, _, settledRoot = getCharacterParts()
        if not settledRoot then
            return
        end
        local sentAt, fired = fireAll(settledRoot)
        if K.HomeOnRefuse or (K.InPlaceRetries or 0) > 0 then

            local attempt, inPlace, gaveUp = 0, 0, false
            while sentAt and serveActive(run) and nav.WaitRefusal(sentAt, fired) do
                local _, _, hereRoot = getCharacterParts()
                if not hereRoot then
                    return
                end
                local pending = false
                for _, prompt in ipairs(stop.prompts) do
                    if prompt.Parent and prompt.Enabled then
                        pending = true
                        break
                    end
                end
                if not pending then
                    break
                end
                if inPlace < (K.InPlaceRetries or 0) and inReach(hereRoot) then
                    inPlace += 1
                    nav.inPlaceTries += 1
                    task.wait(math.max(K.HomeWait or 0.35, nav.Settle()))
                    local _, _, againRoot = getCharacterParts()
                    if not againRoot then
                        return
                    end
                    sentAt, fired = fireAll(againRoot)
                elseif not K.HomeOnRefuse or attempt >= (K.HomeRetries or 2) then
                    gaveUp = true
                    break
                else
                    attempt += 1
                    nav.homeTrips += 1
                    local homeCharacter, _, homeRoot = getCharacterParts()
                    if not homeRoot then
                        return
                    end
                    local homeCF = nav.Home(homeCharacter)
                    if homeCF then
                        nav.Place(homeRoot, homeCF)
                    end
                    task.wait(math.max(K.HomeWait or 0.35, nav.Settle()))
                    local _, _, backRoot = getCharacterParts()
                    if not backRoot then
                        return
                    end
                    goToStop(backRoot)
                    task.wait(nav.Settle())
                    local _, _, resendRoot = getCharacterParts()
                    if not resendRoot then
                        return
                    end
                    sentAt, fired = fireAll(resendRoot)
                end
            end
            if inPlace > 0 then
                if gaveUp or attempt > 0 then
                    nav.inPlaceFail += 1
                else
                    nav.inPlaceOk += 1
                end
            end
            if attempt > 0 then
                if gaveUp then
                    nav.homeFail += 1
                else
                    nav.homeOk += 1
                end
            end
            if attempt > 0 or inPlace > 0 then
                nav.last = string.format("%s after %d in-place retry(ies) and %d home trip(s)", gaveUp and "still refused" or "went through", inPlace, attempt)
                log("Serve: \"Movement is still syncing\" -> " .. nav.last)
            end
        end
    end
end

local function collectDecision(dishes, now)
    local K = CONFIG.Kitchen
    local oldest = 0
    for _, dish in ipairs(dishes) do
        oldest = math.max(oldest, now - (dishSeen[dish.model] or now))
    end
    if oldest >= K.MaxDishWait then
        return true
    end
    local finishing = {}
    for _, job in pairs(cookJobs) do
        local remaining = job.readyAt - now
        if remaining <= K.BatchWindow and remaining > -K.ReadyGrace then
            finishing[#finishing + 1] = job.readyAt
        end
    end
    table.sort(finishing)
    local target
    for _, readyAt in ipairs(finishing) do
        if (readyAt + K.ReadyMargin - now) + oldest <= K.MaxDishWait then
            target = readyAt
        else
            break
        end
    end
    if target then
        return false, math.max(0, target + K.ReadyMargin - now)
    end
    return true
end

local function deliveryTrip(plot, run)
    local K = CONFIG.Kitchen
    local _, _, root = getCharacterParts()
    if not root then
        return 0, 0, 0
    end
    local origin = root.CFrame
    local heldStart = currentHands()
    local heldAfterPickup = heldStart

    for _ = 1, K.MaxPasses do
        if not serveActive(run) then
            break
        end
        local dishes = readyDishes(plot)
        if #dishes == 0 then
            break
        end
        local _, blocker = currentHands()
        if blocker then
            setDeliverStatus("hands busy: " .. blocker)
            break
        end
        local prompts = {}
        for _, dish in ipairs(dishes) do
            prompts[#prompts + 1] = dish.prompt
        end
        local _, _, nowRoot = getCharacterParts()
        if not nowRoot then
            break
        end
        visitStops(planStops(prompts, nowRoot.Position), run)
        task.wait(0.1)
        heldAfterPickup = currentHands()
    end

    local heldEnd = heldAfterPickup
    for _ = 1, K.MaxPasses do
        if not serveActive(run) then
            break
        end
        heldEnd = currentHands()
        if heldEnd == 0 then
            break
        end
        local prompts = enabledServePrompts()
        if #prompts == 0 then
            break
        end
        local _, _, nowRoot = getCharacterParts()
        if not nowRoot then
            break
        end
        setDeliverStatus("serving " .. heldEnd)
        visitStops(planStops(prompts, nowRoot.Position), run)
        task.wait(0.15)
        heldEnd = currentHands()
    end

    if heldEnd > 0 and serveActive(run) and (K.ServeSkipSeconds or 0) > 0 then
        local nav = stats.kitchenNav
        for _, prompt in ipairs(enabledServePrompts()) do
            nav.serveSkip[prompt] = os.clock() + K.ServeSkipSeconds
            nav.skipped += 1
        end
    end

    if K.ReturnToOrigin and not isStale() then
        local _, _, finalRoot = getCharacterParts()
        if finalRoot then
            stats.calm.Return(finalRoot, origin)
        end
    end
    return math.max(0, heldAfterPickup - heldStart), math.max(0, heldAfterPickup - heldEnd), heldEnd
end

local function deliveryLoop(run)
    local K = CONFIG.Kitchen
    while serveActive(run) do
        local plot = getPlot()
        if not plot or not deliveryAvailable or plot:GetAttribute("ManualMode") == true then

            setDeliverStatus(plot and plot:GetAttribute("ManualMode") == true and "manual mode" or "")
            task.wait(0.5)
        else
            bindPrompts(plot)
            local now = os.clock()
            for stove, job in pairs(cookJobs) do
                if not stove.Parent or now > job.readyAt + 10 then
                    cookJobs[stove] = nil
                end
            end
            local character = getCharacterParts()
            if not character then
                setDeliverStatus("")
            elseif now >= nextTripAt then
                local dishes = readyDishes(plot)
                local held, blocker = inspectHands(character)
                local canServe = held > 0 and #enabledServePrompts() > 0
                local go = false
                if canServe then
                    go = true
                elseif #dishes > 0 and blocker then
                    setDeliverStatus("hands busy: " .. blocker)
                elseif #dishes > 0 then
                    local decision, waitFor = collectDecision(dishes, now)
                    go = decision
                    if not decision then
                        setDeliverStatus(string.format("waiting %.1fs for more dishes", waitFor))
                    end
                else
                    setDeliverStatus("")
                end
                if go then
                    if acquireMovement("kitchen", K.MovementTimeout) then
                        setDeliverStatus("collecting")
                        local tripStart = os.clock()
                        local ok, collected, served, heldEnd = pcall(deliveryTrip, plot, run)
                        releaseMovement("kitchen")
                        setDeliverStatus("")
                        if ok then
                            stats.kitchen.collected += collected
                            stats.kitchen.served += served
                            stats.kitchen.trips += 1
                            if collected + served > 0 then
                                log(string.format("Kitchen trip: collected %d, served %d in %.1fs", collected, served,
                                    os.clock() - tripStart))
                            end
                            if collected + served == 0 or heldEnd > 0 then
                                nextTripAt = os.clock() + K.TripCooldown
                            end
                        else
                            warn("[KarinderyaWorkers] kitchen trip error: " .. tostring(collected))
                            stats.kitchen.failed += 1
                            nextTripAt = os.clock() + K.TripCooldown
                        end
                    end
                end
            end
            task.wait(K.PollInterval)
        end
    end
end

local function missingIngredients(order)
    local missing = {}
    local recipe = okFood and type(FoodConfig) == "table" and FoodConfig[order]
    local required = type(recipe) == "table" and recipe.RequiredIngredients
    local bag = LocalPlayer:FindFirstChild("Ingredients")
    if type(required) ~= "table" or not bag then
        return missing
    end
    for _, name in ipairs(required) do
        local stock = bag:FindFirstChild(name)
        if not stock or stock.Value <= 0 then
            missing[#missing + 1] = tostring(name)
        end
    end
    return missing
end

local function requestAssign(run, front, seat)
    local K = CONFIG.Kitchen
    local request = {id = HttpService:GenerateGUID(false), npc = front.NpcId, replied = false}
    pendingAssign = request
    AssignNPC:FireServer({Slot = seat.Slot, Seat = seat.Seat, NpcId = front.NpcId}, request.id)
    local waited = 0
    while not request.replied and waited < K.AssignReplyTimeout and assignActive(run) do
        task.wait(0.03)
        waited += 0.03
    end
    if pendingAssign == request then
        pendingAssign = nil
    end
    if not request.replied then
        return false, "no answer from the server", 0
    end
    return request.success, request.message, request.retry or 0
end

local function assignLoop(run)
    local K = CONFIG.Kitchen

    local MANUAL_MEAL_NEEDS = {
        LugawPlain = {"Lugaw"},
        LugawGoto = {"Lugaw", "LagaGoto", "LagaItlog"},
        HotSilog = {"Sinangag", "PritongItlog", "SilogHotdog", "Kanin"},
        BacSilog = {"Sinangag", "PritongItlog", "SilogBacon", "Kanin"},
        BangSilog = {"Sinangag", "PritongItlog", "SilogBangus", "Kanin"},
        HungSilog = {"Sinangag", "PritongItlog", "SilogHungarian", "Kanin"},
        PorkSilog = {"Sinangag", "PritongItlog", "SilogPorkchop", "Kanin"},
    }
    local rejectRemote = CounterRemotes:FindFirstChild("RejectNPC")
    local function filterRejects(front)
        local F = CONFIG.AssignFilter
        if not F or F.AssignAll == true or F.SelectedOnly ~= true then
            return false
        end
        local tpl = front.TemplateName
        if not tpl then
            return false
        end
        return not (F.Templates and F.Templates[tpl] == true)
    end
    local function requestReject(run, front)
        if not rejectRemote then
            return false, "RejectNPC remote not found"
        end
        local request = {id = HttpService:GenerateGUID(false), npc = front.NpcId, replied = false}
        pendingAssign = request
        rejectRemote:FireServer(front.NpcId, request.id)
        local waited = 0
        while not request.replied and waited < K.AssignReplyTimeout and assignActive(run) do
            task.wait(0.03)
            waited += 0.03
        end
        if pendingAssign == request then
            pendingAssign = nil
        end
        if not request.replied then
            return false, "no answer from the server"
        end
        return request.success, request.message
    end
    local lastCheck = 0
    local lastError = 0
    while assignActive(run) do
        local now = os.clock()
        if counterDirty or now - lastCheck >= K.CounterPoll then
            counterDirty = false
            lastCheck = now
            local ok, front, seats = pcall(function()
                return GetCounterInfo:InvokeServer()
            end)
            if not ok then
                if now - lastError > 5 then
                    lastError = now
                    log("Counter read failed: " .. tostring(front))
                end
            elseif type(front) ~= "table" or not front.NpcId then
                setAssignStatus("waiting for customers")
            elseif npcBlocked[front.NpcId] and npcBlocked[front.NpcId] > now then

            elseif CONFIG.AssignFilter.AssignAll ~= true and CONFIG.AssignFilter.SelectedOnly ~= true then
                setAssignStatus("assign disabled (enable Assign all or Assign selected only)")
            elseif filterRejects(front) then
                local okR, msgR = requestReject(run, front)
                if okR then
                    stats.kitchen.rejected += 1
                    setAssignStatus("rejected " .. tostring(front.TemplateName))
                    counterDirty = true
                else
                    npcBlocked[front.NpcId] = now + K.AssignRetryDelay
                    setAssignStatus("reject refused: " .. tostring(msgR or "unknown"))
                end
            elseif type(seats) ~= "table" or #seats == 0 then
                setAssignStatus("waiting: no free seat")
            else
                local mealMissing = nil
                local plotNow = getPlot()
                if plotNow and plotNow:GetAttribute("ManualMode") == true then
                    local need = MANUAL_MEAL_NEEDS[front.Order]
                    if need then
                        local displayNow = plotNow:FindFirstChild("ManualDisplay")
                        local stockNow = {}
                        if displayNow then
                            for _, part in ipairs(displayNow:GetChildren()) do
                                local dishName = part:GetAttribute("TrayDish")
                                if dishName then
                                    stockNow[dishName] = tonumber(part:GetAttribute("TrayServings")) or 0
                                end
                            end
                        end
                        for _, dishName in ipairs(need) do
                            if (stockNow[dishName] or 0) <= 0 then
                                mealMissing = dishName
                                break
                            end
                        end
                    end
                end
                if mealMissing then
                    setAssignStatus("waiting: no " .. tostring(front.Order) .. " on display")
                    npcBlocked[front.NpcId] = now + K.AssignRetryDelay
                else
                    local missing = missingIngredients(front.Order)
                    if #missing > 0 then
                        setAssignStatus("missing " .. table.concat(missing, ", "))
                        npcBlocked[front.NpcId] = now + K.AssignRetryDelay
                    else
                        local seat = seats[1]
                        local hold = stats.layoutHold
                        if hold and next(hold) and type(stats.seatHeld) == "function" then
                            stats.layoutSeatSample = pcall(function() return HttpService:JSONEncode(seats[1]) end) and HttpService:JSONEncode(seats[1]) or "?"
                            for _, candidate in ipairs(seats) do
                                if not stats.seatHeld(candidate, hold) then
                                    seat = candidate
                                    break
                                end
                            end
                        end
                        local success, message, retry = requestAssign(run, front, seat)
                        if success then
                            stats.kitchen.assigned += 1
                            setAssignStatus("seated " .. tostring(front.Order))
                            counterDirty = true
                            if retry > 0 then
                                task.wait(retry)
                            end
                        else
                            npcBlocked[front.NpcId] = os.clock() + K.AssignRetryDelay
                            setAssignStatus("refused: " .. tostring(message or "unknown"))
                            log("Assign refused for " .. tostring(front.Order) .. ": " .. tostring(message))
                        end
                    end
                end
            end
            for npcId, until_ in pairs(npcBlocked) do
                if until_ <= now then
                    npcBlocked[npcId] = nil
                end
            end
        end
        task.wait(K.PollInterval)
    end
end

local function connectAssignEvents()
    assignConns[#assignConns + 1] = CounterActionResult.OnClientEvent:Connect(function(result)
        local request = pendingAssign
        if type(result) == "table" and request and result.RequestId == request.id and result.NpcId == request.npc then
            request.replied = true
            request.success = result.Success == true
            request.message = result.Message
            local retryAt = tonumber(result.RetryAt)
            request.retry = retryAt and math.clamp(retryAt - Workspace:GetServerTimeNow(), 0, 0.5)
                or math.clamp(tonumber(result.RetryAfter) or 0, 0, 0.5)
        end
        counterDirty = true
    end)
    assignConns[#assignConns + 1] = CounterSnapshot.OnClientEvent:Connect(function()
        counterDirty = true
    end)
    assignConns[#assignConns + 1] = NPCArrivedAtSpot1.OnClientEvent:Connect(function(_, owner)
        if owner == LocalPlayer.UserId then
            counterDirty = true
        end
    end)
    assignConns[#assignConns + 1] = NPCDespawned.OnClientEvent:Connect(function()
        counterDirty = true
    end)
end

local function connectServeEvents()
    serveConns[#serveConns + 1] = StoveCookingStarted.OnClientEvent:Connect(function(stove, food, seconds)
        local plot = getPlot()
        if typeof(stove) == "Instance" and plot and stove:IsDescendantOf(plot) and tonumber(seconds) then
            local now = os.clock()
            cookJobs[stove] = {food = tostring(food), readyAt = now + tonumber(seconds)}
        end
    end)
    serveConns[#serveConns + 1] = StoveCookingFinished.OnClientEvent:Connect(function(stove)
        if typeof(stove) == "Instance" then
            cookJobs[stove] = nil
        end
    end)
end

local softdrinkRunning = false
local softdrinkRun = 0
local softdrinkConns = {}
local softOrders = {}
local softOrdersAt = 0
local softState = {}
local softWake = false

local function softdrinkActive(run)
    return softdrinkRunning and run == softdrinkRun and not isStale()
end

local function setSoftdrinkStatus(run, text)
    if softdrinkActive(run) then
        stats.softdrink.status = text
    end
end

local function softStock(flavor)
    local bag = LocalPlayer:FindFirstChild("Ingredients")
    local value = bag and bag:FindFirstChild(flavor)
    return value and tonumber(value.Value) or 0
end

local function softBackoff(state)
    local S = CONFIG.Softdrink
    return math.min(S.RetryDelay * 2 ^ math.max(0, state.failures - 1), S.MaxRetryDelay)
end

local function giveSoftdrinkOnce(run, flavor)
    local S = CONFIG.Softdrink
    local state = softState[flavor]

    local heldDrinks = 0
    local characterNow = LocalPlayer.Character
    if characterNow then
        for _, child in ipairs(characterNow:GetChildren()) do
            if child:IsA("Accessory") and child:GetAttribute("IsSoftdrink") then
                heldDrinks += 1
            end
        end
    end
    if heldDrinks >= 5 then
        state.nextTry = os.clock() + 2
        return
    end

    if characterNow then
        for _, child in ipairs(characterNow:GetChildren()) do
            if child:IsA("Accessory") and child:GetAttribute("IsFood") then
                state.nextTry = os.clock() + 0.5
                return
            end
            -- No Pan deferral: the Pan is equipped for nearly a whole manual
            -- cook session, so deferring on it made drinks wait minutes.
            -- A softdrink accessory coexists with the equipped Pan (the cook
            -- session's own interleave gives held drinks with Pan in hand);
            -- ManualCook serves the held drink at its next safe moment.
        end
    end

    -- No ManualCook-status gate here: in manual mode that status reads
    -- "cooking ..." almost permanently, which starved softdrinks forever.
    -- The real gates are the hands checks above (food accessory, drink cap);
    -- ManualCook's own serve turns hand held drinks to the NPC.
    local token = {}
    state.call = token
    state.sentAt = os.clock()
    local ok, success, message = pcall(function()
        return GiveSoftdrink:InvokeServer(flavor)
    end)
    if isStale() then
        return
    end
    local current = state.call == token
    if current then
        state.call = nil
    end
    if ok and success then
        stats.softdrink.given += 1
        stats.softdrink.last = tostring(message)
        if current then
            state.failures = 0
            state.nextTry = os.clock() + S.GiveGap
        end

        softOrders["seed:" .. flavor] = nil
    elseif current then
        stats.softdrink.failed += 1
        state.failures += 1
        state.nextTry = os.clock() + softBackoff(state)
        local reason = tostring(ok and message or success)
        stats.softdrink.last = flavor .. ": " .. reason
        log("Give " .. flavor .. " refused: " .. reason)
    end
    softWake = true
end

local function softdrinkLoop(run)
    local S = CONFIG.Softdrink
    while softdrinkActive(run) do
        local now = os.clock()
        local counts = {}
        for _, flavor in pairs(softOrders) do
            counts[flavor] = (counts[flavor] or 0) + 1
        end
        local plot = getPlot()
        local blocked = plot ~= nil and plot:GetAttribute("SoftdrinkReady") == false
        local giving, empty, waiting = {}, {}, false
        -- Nearest waiting NPC first (flavors were hash-order random before).
        local orderedFlavors = {}
        for flavor in pairs(counts) do
            orderedFlavors[#orderedFlavors + 1] = flavor
        end
        do
            local _, _, rootNow = getCharacterParts()
            local npcsFolder = Workspace:FindFirstChild("ClientNPCs")
            local function nearestDist(flavor)
                if not (rootNow and npcsFolder) then
                    return math.huge
                end
                local best = math.huge
                for npcId, pendingFlavor in pairs(softOrders) do
                    if pendingFlavor == flavor and not string.match(npcId, "^seed:") then
                        local npc = npcsFolder:FindFirstChild(npcId)
                        local part = npc and getModelRoot(npc)
                        if part then
                            best = math.min(best, (part.Position - rootNow.Position).Magnitude)
                        end
                    end
                end
                return best
            end
            table.sort(orderedFlavors, function(a, b)
                return nearestDist(a) < nearestDist(b)
            end)
        end
        for _, flavor in ipairs(orderedFlavors) do
            local state = softState[flavor]
            if not state then
                state = {call = nil, sentAt = 0, nextTry = 0, failures = 0}
                softState[flavor] = state
            end
            if state.call and now - state.sentAt >= S.ReplyTimeout then
                state.call = nil
                state.failures += 1
                state.nextTry = now + softBackoff(state)
                stats.softdrink.failed += 1
                stats.softdrink.last = flavor .. ": no answer"
                log("Give " .. flavor .. ": no answer from the server")
            end
            if not blocked then
                if softStock(flavor) < 1 then
                    empty[#empty + 1] = flavor
                elseif state.call then
                    giving[#giving + 1] = flavor
                elseif now >= state.nextTry and (softOrdersAt > state.sentAt or now - state.sentAt >= S.GiveGap) then
                    giving[#giving + 1] = flavor
                    task.spawn(giveSoftdrinkOnce, run, flavor)
                else
                    waiting = true
                end
            end
        end
        if blocked then
            setSoftdrinkStatus(run, "chiller not ready")
        elseif next(counts) == nil then
            setSoftdrinkStatus(run, "waiting for orders")
        elseif #giving > 0 then
            setSoftdrinkStatus(run, "giving " .. table.concat(giving, ", "))
        elseif #empty > 0 then
            setSoftdrinkStatus(run, "out of " .. table.concat(empty, ", "))
        elseif waiting then
            setSoftdrinkStatus(run, "retrying")
        end
        local waited = 0
        while softdrinkActive(run) and not softWake and waited < S.Poll do
            task.wait(0.02)
            waited += 0.02
        end
        softWake = false
    end
end

local function seedSoftdrinkOrders()
    pcall(function()
        local scrolling = LocalPlayer.PlayerGui.GUI.Frames.SoftDrinks.Scrolling
        for _, entry in ipairs(scrolling:GetChildren()) do
            local buttons = entry:FindFirstChild("Buttons")
            local give = buttons and buttons:FindFirstChild("Give")
            if give and give.Visible and LocalPlayer:FindFirstChild("Ingredients")
                and LocalPlayer.Ingredients:FindFirstChild(entry.Name) then
                softOrders["seed:" .. entry.Name] = entry.Name
            end
        end
    end)
end

local function connectSoftdrinkEvents()
    softdrinkConns[#softdrinkConns + 1] = SoftdrinkOrdersUpdated.OnClientEvent:Connect(function(list)
        local orders = {}
        if type(list) == "table" then
            for npcId, flavor in pairs(list) do
                if type(flavor) == "string" then
                    orders[tostring(npcId)] = flavor
                end
            end
        end
        softOrders = orders
        softOrdersAt = os.clock()
        softWake = true
    end)
end

local api = {Config = CONFIG, Stats = stats, AntiAFK = {}, Reroll = {}, WakeBot = {}, Angpao = {}, Trident = {}, Kitchen = {}, Assign = {}, Serve = {}, Softdrink = {}, Ihaw = {}, PutoBumbong = {}, Fishball = {}, DiscordNotify = {}, ManualCook = {}, Grocery = {}, Garbage = {}, Wash = {}, Carol = {}}

function api.Reroll.Start()
    if rerollRunning then
        return
    end
    rerollRunning = true
    rerollRun += 1
    rerollWake = false
    connectRerollEvents()
    task.spawn(rerollLoop, rerollRun)
end

function api.Reroll.Stop()
    if rerollRunning then
        rerollRunning = false
        disconnectRerollEvents()
        stats.reroll.status = "stopped by user"
    end
end

function api.WakeBot.Start()
    if wakeRunning then
        return
    end
    wakeRunning = true
    scanWorkers()
    descendantConn = Workspace.DescendantAdded:Connect(function(inst)
        if inst:IsA("Model") then
            task.defer(function()
                if isWorkerModel(inst) then
                    knownWorkers[inst] = true
                end
            end)
        end
    end)
    task.spawn(wakeLoop)
end

function api.WakeBot.Stop()
    wakeRunning = false
    if descendantConn then
        descendantConn:Disconnect()
        descendantConn = nil
    end
end

function api.AntiAFK.Nudge(tag)
    -- Primary: Infinite Yield Button2Down/Up hold, VERIFIED by InputBegan (silent
    -- no-op methods fall through to the next instead of falsely succeeding).
    --  fallbacks: touch TAP (phone) / capture+click (PC), then key tap
    --  PC: one right-click; controller captured once at Start, and no held keys at
    --      all (the old code ALSO tapped LeftShift every nudge, and re-capturing the
    --      controller every 30s could swallow real movement input time to time).
    local uis = game:GetService("UserInputService")
    local touchOnly = uis.TouchEnabled and not uis.KeyboardEnabled
    local function attempt(fn, arg)
        local seen = 0
        local conn = uis.InputBegan:Connect(function()
            seen += 1
        end)
        local okCall = pcall(fn, arg)
        task.wait(0.08)
        conn:Disconnect()
        if okCall and seen > 0 then
            api.AntiAFK._lastInputAt = os.clock()
            return true
        end
        return false
    end
    local ok = attempt(function()
        local vu = game:GetService("VirtualUser")
        local cam = Workspace.CurrentCamera
        local cf = cam and cam.CFrame or CFrame.new()
        api.AntiAFK._btn2Cf = cf
        vu:Button2Down(Vector2.new(0, 0), cf)
        api.AntiAFK._btn2Down = true
        task.wait(tag == "idled" and 1 or 0.3)
        vu:Button2Up(Vector2.new(0, 0), cf)
        api.AntiAFK._btn2Down = false
    end)
    if not ok and touchOnly then
        local cam = Workspace.CurrentCamera
        local tapX = math.floor((cam and cam.ViewportSize.X or 800) * 0.5)
        local tapY = math.floor((cam and cam.ViewportSize.Y or 600) * 0.35)
        local function tryTouch(extra4)
            local vim = game:GetService("VirtualInputManager")
            api.AntiAFK._touchX, api.AntiAFK._touchY = tapX, tapY
            if extra4 == nil then
                vim:SendTouchEvent(tapX, tapY, true)
                api.AntiAFK._touchDown = true
                task.wait(0.05)
                vim:SendTouchEvent(tapX, tapY, false)
            else
                vim:SendTouchEvent(tapX, tapY, true, extra4)
                api.AntiAFK._touchDown = true
                task.wait(0.05)
                vim:SendTouchEvent(tapX, tapY, false, extra4)
            end
            api.AntiAFK._touchDown = false
        end
        ok = attempt(tryTouch)
        if not ok then
            ok = attempt(tryTouch, true)
        end
        if not ok then
            ok = attempt(function()
                game:GetService("VirtualUser"):ClickButton1(Vector2.new(tapX, tapY))
            end)
        end
        if not ok then
            -- Last resort for executors that only inject keys: a key tap still counts
            -- as user input for the idle timer.
            ok = attempt(function()
                local vim = game:GetService("VirtualInputManager")
                vim:SendKeyEvent(true, Enum.KeyCode.LeftShift, false, game)
                api.AntiAFK._shiftDown = true
                task.wait(0.03)
                vim:SendKeyEvent(false, Enum.KeyCode.LeftShift, false, game)
                api.AntiAFK._shiftDown = false
            end)
        end
        if not ok then
            -- Mobile executors like Delta expose global keypress/keyrelease even when
            -- VirtualInputManager touch/mouse injection is stubbed out.
            ok = attempt(function()
                if type(keypress) ~= "function" or type(keyrelease) ~= "function" then
                    error("no keypress global")
                end
                keypress(0x10)
                api.AntiAFK._shiftDown = true
                task.wait(0.03)
                keyrelease(0x10)
                api.AntiAFK._shiftDown = false
            end)
        end
    elseif not ok then
        ok = attempt(function()
            local vu = game:GetService("VirtualUser")
            if not api.AntiAFK._captured then
                vu:CaptureController()
                api.AntiAFK._captured = true
            end
            vu:ClickButton2(Vector2.new())
        end)
        if not ok then
            ok = attempt(function()
                local vim = game:GetService("VirtualInputManager")
                vim:SendKeyEvent(true, Enum.KeyCode.LeftShift, false, game)
                api.AntiAFK._shiftDown = true
                task.wait(0.03)
                vim:SendKeyEvent(false, Enum.KeyCode.LeftShift, false, game)
                api.AntiAFK._shiftDown = false
            end)
        end
        if not ok then
            ok = attempt(function()
                if type(keypress) ~= "function" or type(keyrelease) ~= "function" then
                    error("no keypress global")
                end
                keypress(0x10)
                api.AntiAFK._shiftDown = true
                task.wait(0.03)
                keyrelease(0x10)
                api.AntiAFK._shiftDown = false
            end)
        end
    end
    if ok then
        stats.antiAfk.nudges += 1
        stats.antiAfk.status = "active (" .. tostring(tag or "timer") .. ")"
    else
        stats.antiAfk.status = "failed"
        log("Anti-AFK nudge failed (" .. tostring(tag or "timer") .. ")")
    end
    return ok
end

function api.AntiAFK.Start()
    local a = api.AntiAFK
    if a.running then
        return
    end
    a.running = true
    a._captured = false
    a._touchDown = false
    a._btn2Down = false
    a._shiftDown = false
    a._lastInputAt = os.clock()
    if a.inputConn then
        a.inputConn:Disconnect()
    end
    a.inputConn = game:GetService("UserInputService").InputBegan:Connect(function()
        a._lastInputAt = os.clock()
    end)
    stats.antiAfk.status = "watching"
    if CONFIG.AntiAFK.NudgeOnIdled ~= false then
        a.conn = LocalPlayer.Idled:Connect(function()
            if a.running then
                api.AntiAFK.Nudge("idled")
            end
        end)
    end
    a.thread = task.spawn(function()
        while a.running and not isStale() do
            local interval = math.max(tonumber(CONFIG.AntiAFK.Interval) or 120, 5)
            task.wait(interval)
            if not (a.running and not isStale()) then
                break
            end
            -- Backup only: skip while genuinely active (recent input of any kind),
            -- so a nudge hold can never interrupt real movement/camera.
            if os.clock() - (a._lastInputAt or 0) >= interval * 0.75 then
                api.AntiAFK.Nudge("timer")
            end
        end
    end)
    log("Anti-AFK active (interval " .. tostring(CONFIG.AntiAFK.Interval or 120) .. "s)")
end

function api.AntiAFK.Stop()
    local a = api.AntiAFK
    if a._touchDown then
        -- Never leave a phantom finger down: that freezes phone movement input.
        pcall(function()
            game:GetService("VirtualInputManager"):SendTouchEvent(a._touchX or 0, a._touchY or 0, false)
        end)
        a._touchDown = false
    end
    if a._mouseDown then
        pcall(function()
            game:GetService("VirtualInputManager"):SendMouseButtonEvent(a._mouseX or 0, a._mouseY or 0, Enum.UserInputType.MouseButton1, false, false)
        end)
        a._mouseDown = false
    end
    if a._shiftDown then
        pcall(function()
            game:GetService("VirtualInputManager"):SendKeyEvent(false, Enum.KeyCode.LeftShift, false, game)
        end)
        if type(keyrelease) == "function" then
            pcall(keyrelease, 0x10)
        end
        a._shiftDown = false
    end
    if a._btn2Down then
        pcall(function()
            local cam = Workspace.CurrentCamera
            game:GetService("VirtualUser"):Button2Up(Vector2.new(0, 0), a._btn2Cf or (cam and cam.CFrame or CFrame.new()))
        end)
        a._btn2Down = false
    end
    if a.inputConn then
        a.inputConn:Disconnect()
        a.inputConn = nil
    end
    a._captured = false
    if not a.running then
        return
    end
    a.running = false
    if a.conn then
        a.conn:Disconnect()
        a.conn = nil
    end
    a.thread = nil
    stats.antiAfk.status = "stopped"
end

function api.AntiAFK.IsRunning()
    return api.AntiAFK.running == true
end

function api.Angpao.Start()
    if angpaoRunning then
        return
    end
    angpaoRunning = true

    if not angpaoLoopAlive then
        task.spawn(angpaoLoop)
    end
end

function api.MovementState()
    local waiting = {}
    for _, waiter in ipairs(movementQueue) do
        waiting[#waiting + 1] = waiter.owner
    end
    return {owner = movementOwner, waiting = waiting}
end

function api.Angpao.Stop()
    angpaoRunning = false
end

function api.Trident.Start()
    if tridentRunning then
        return
    end
    local ok, err = installMouseHook()
    if not ok and CONFIG.Trident.Mode == "throw" then
        stats.trident.status = "unavailable: " .. tostring(err)
        log("Trident cannot start: " .. tostring(err))
        return
    end
    tridentRunning = true
    task.spawn(tridentLoop)
end

function api.Trident.Stop()
    tridentRunning = false
    aimState.point = nil
end

function api.Softdrink.Start()
    if softdrinkRunning then
        return
    end
    softdrinkRunning = true
    softdrinkRun += 1
    softOrders, softOrdersAt, softState, softWake = {}, 0, {}, true
    stats.softdrink.status = "running"
    seedSoftdrinkOrders()
    connectSoftdrinkEvents()
    log("Auto softdrinks started")
    task.spawn(softdrinkLoop, softdrinkRun)
end

function api.Softdrink.Stop()
    if not softdrinkRunning then
        return
    end
    softdrinkRunning = false
    for _, connection in ipairs(softdrinkConns) do
        pcall(function()
            connection:Disconnect()
        end)
    end
    softdrinkConns = {}
    softOrders, softState = {}, {}
    stats.softdrink.status = "stopped by user"
    log("Auto softdrinks stopped. given=" .. stats.softdrink.given .. " failed=" .. stats.softdrink.failed)
end

local function syncKitchenState()
    kitchenRunning = assignRunning or serveRunning
    if kitchenRunning then
        refreshKitchenStatus()
    end
end

function api.Assign.Start()
    if assignRunning then
        return
    end
    assignRunning = true
    assignRun += 1
    local run = assignRun
    kitchenStatus.assign = ""
    counterDirty = true
    npcBlocked = {}
    pendingAssign = nil
    stats.kitchen.assignStatus = "running"
    syncKitchenState()
    connectAssignEvents()
    log("Auto assign started")
    task.spawn(assignLoop, run)
end

function api.Assign.Stop()
    if not assignRunning then
        return
    end
    assignRunning = false
    for _, connection in ipairs(assignConns) do
        pcall(function()
            connection:Disconnect()
        end)
    end
    assignConns = {}
    pendingAssign = nil
    stats.kitchen.assignStatus = "stopped by user"
    syncKitchenState()
    if not kitchenRunning then
        stats.kitchen.status = "stopped by user"
    end
    log("Auto assign stopped. seated=" .. stats.kitchen.assigned)
end

function api.Serve.Start()
    if serveRunning then
        return
    end
    if not deliveryAvailable then
        stats.kitchen.serveStatus = "needs fireproximityprompt (missing in this executor)"
        log("Auto serve: fireproximityprompt is missing in this executor, so serving cannot run")
        return
    end
    serveRunning = true
    serveRun += 1
    local run = serveRun
    kitchenStatus.deliver = ""
    nextTripAt = 0
    cookJobs = {}
    stats.kitchen.serveStatus = "waiting for dishes"
    syncKitchenState()
    connectServeEvents()
    log("Auto serve started")
    task.spawn(deliveryLoop, run)
end

function api.Serve.Stop()
    if not serveRunning then
        return
    end
    serveRunning = false
    for _, connection in ipairs(serveConns) do
        pcall(function()
            connection:Disconnect()
        end)
    end
    serveConns = {}
    cookJobs = {}
    unbindPrompts()
    stats.kitchen.serveStatus = "stopped by user"
    syncKitchenState()
    if not kitchenRunning then
        stats.kitchen.status = "stopped by user"
    end
    log("Auto serve stopped. served=" .. stats.kitchen.served)
end

function api.Kitchen.Start()
    api.Assign.Start()
    api.Serve.Start()
end

function api.Kitchen.Stop()
    api.Serve.Stop()
    api.Assign.Stop()
end

function api.Trident.SetWaitPosition(position)
    if position == nil then
        local _, _, root = getCharacterParts()
        if not root then
            return nil
        end
        position = root.Position
    end
    CONFIG.Trident.WaitPosition = position
    log(string.format("Trident wait position set to %.1f, %.1f, %.1f", position.X, position.Y, position.Z))
    return position
end

function api.Trident.ClearWaitPosition()
    CONFIG.Trident.WaitPosition = nil
    log("Trident wait position cleared (auto-picking open spots)")
end

function api.Trident.GetScope()
    return CONFIG.Trident.Scope
end

function api.Trident.SetScope(scope)
    if scope ~= "own" and scope ~= "own_hired" and scope ~= "all" then
        return false
    end
    CONFIG.Trident.Scope = scope
    log("Runaway catching scope: " .. scope)
    return true
end

function api.Trident.GetMode()
    return CONFIG.Trident.Mode
end

function api.Trident.SetMode(mode)
    if mode ~= "throw" and mode ~= "swing" and mode ~= "auto" then
        return false
    end
    CONFIG.Trident.Mode = mode
    log("Runaway catching mode: " .. mode)
    return true
end

function api.Trident.GetWeapon(mode)
    mode = mode or CONFIG.Trident.Mode
    return mode == "swing" and CONFIG.Trident.SwingWeaponName or CONFIG.Trident.WeaponName
end

function api.Trident.SetWeapon(name, mode)
    mode = mode or CONFIG.Trident.Mode
    if type(name) ~= "string" or name == "" then
        return false
    end
    if mode == "auto" then
        local info = RW.info(name)
        if not (info.canThrow or info.canSwing) then
            return false
        end
        if info.canThrow then
            CONFIG.Trident.WeaponName = name
        end
        if info.canSwing then
            CONFIG.Trident.SwingWeaponName = name
        end
    elseif mode == "swing" then
        CONFIG.Trident.SwingWeaponName = name
    else
        CONFIG.Trident.WeaponName = name
    end
    CONFIG.Trident.ChosenWeapon = name
    log("Runaway weapon (" .. mode .. "): " .. name)
    return true
end

function api.Trident.ListWeapons(mode)
    return listRunawayWeapons(mode or CONFIG.Trident.Mode)
end

function api.Trident.WeaponTable()
    local names, seen = {}, {}
    for _, moduleName in ipairs({"MeleeWeaponConfig", "ThrowWeaponConfig"}) do
        for name in pairs(RW.config(moduleName)) do
            if not seen[name] then
                seen[name] = true
                names[#names + 1] = name
            end
        end
    end
    table.sort(names)
    local rows = {}
    for _, name in ipairs(names) do
        local info = RW.info(name)
        local note
        if not info.canSwing and not info.canThrow then
            local thrown = RW.config("ThrowWeaponConfig")[name]
            if thrown and thrown.consumable then
                note = "consumable (not used)"
            elseif thrown and thrown.gunForm then
                note = "candy gun form (not supported)"
            else
                note = "not usable"
            end
        end
        rows[#rows + 1] = {name = name, swing = info.canSwing, throw = info.canThrow, swingForm = info.swingForm, throwForm = info.throwForm, note = note}
    end
    return rows
end

function api.Trident.PreviewPlan()
    return RW.plan()
end

function api.Trident.PreviewHeld()
    local held, why = RW.held()
    if not held then
        return nil, why
    end
    local result = {name = held.name, role = held.role, transformed = held.transformed}
    if held.preview then
        local standName, standRole = RW.standInFor(held)
        result.preview, result.standIn, result.standInRole = true, standName, standRole
    end
    return result
end

function api.Trident.GetAutoUseHeld()
    return RW.useHeld()
end

function api.Trident.SetAutoUseHeld(on)
    CONFIG.Trident.AutoUseHeld = on == true
    log("Auto follows the held weapon: " .. tostring(on == true))
    return true
end

function api.Trident.GetAutoFallbackOwned()
    return CONFIG.Trident.AutoFallbackOwned == true
end

function api.Trident.SetAutoFallbackOwned(on)
    CONFIG.Trident.AutoFallbackOwned = on == true
    log("Auto falls back to owned weapons when nothing is held: " .. tostring(on == true))
    return true
end

function api.Trident.TestInspect(weaponName)
    if not acquireMovement("trident-inspect", 5) then
        return false, "busy"
    end
    local character, humanoid = getCharacterParts()
    weaponName = weaponName or CONFIG.Trident.WeaponName
    local tool = character and equipToolByName(character, humanoid, weaponName)
    if not tool then
        releaseMovement("trident-inspect")
        return false, "no " .. weaponName .. " to test with"
    end
    local sent = RW.pressInspect()
    local began = false
    local startedAt = os.clock()
    while sent and os.clock() - startedAt < 3 do
        if tool:GetAttribute("Inspecting") == true then
            began = true
            break
        end
        task.wait(0.05)
    end
    if began then
        RW.pressInspect()
        task.wait(0.6)
    end
    if humanoid.Parent then
        humanoid:UnequipTools()
    end
    releaseMovement("trident-inspect")
    return began, sent and (began and "the inspect key reached the game" or "key sent but Inspecting never turned on") or "could not send the key"
end

function api.Trident.TestForm(weaponName, wantTransformed, keepEquipped)
    if not acquireMovement("trident-inspect", 5) then
        return false, "busy"
    end
    local character, humanoid = getCharacterParts()
    weaponName = weaponName or CONFIG.Trident.WeaponName
    local tool = character and equipToolByName(character, humanoid, weaponName)
    if not tool then
        releaseMovement("trident-inspect")
        return false, "no " .. weaponName .. " to test with"
    end
    local startedAt = os.clock()
    local ok, err = RW.ensureForm(tool, wantTransformed)
    local report = string.format("%.1fs, Transformed=%s", os.clock() - startedAt, tostring(tool:GetAttribute("Transformed") == true))
    if not keepEquipped and humanoid.Parent then
        humanoid:UnequipTools()
    end
    releaseMovement("trident-inspect")
    return ok, err, report
end

function api.Trident.TestSpot(targetModel)
    local character, _, root = getCharacterParts()
    local folder = Workspace:FindFirstChild("ClientNPCs")
    if not (character and folder) then
        return nil, "no character or ClientNPCs"
    end
    local bestModel, bestDistance
    for _, model in ipairs(folder:GetChildren()) do
        local part = model:IsA("Model") and getModelRoot(model)
        if part then
            local distance = (part.Position - root.Position).Magnitude
            if not bestDistance or distance < bestDistance then
                bestModel, bestDistance = model, distance
            end
        end
    end
    if typeof(targetModel) == "Instance" and targetModel:IsA("Model") and getModelRoot(targetModel) then
        bestModel = targetModel
    end
    if not bestModel then
        return nil, "no NPC to use as a target"
    end
    local part = getModelRoot(bestModel)
    local params, npcs = RW.sightParams(character, bestModel)
    local here = RW.sight(params, npcs, root.Position + Vector3.new(0, 1.5, 0), part.Position, part.Position)
    local reach = math.min(CONFIG.Trident.ThrowRange, 58)
    local spot = RW.pickSpot(character, bestModel, part.Position, Vector3.zero, root.Position, reach)
    local there = spot and RW.sight(params, npcs, spot + Vector3.new(0, 1.5, 0), part.Position, part.Position)
    return {target = bestModel.Name, distance = (part.Position - root.Position).Magnitude, sightFromHere = here, spot = spot, sightFromSpot = there}
end

function api.Trident.TestThrow()
    local okHook, hookErr = installMouseHook()
    if not okHook then
        return false, hookErr
    end
    if not acquireMovement("trident-test", 5) then
        return false, "busy"
    end
    local character, humanoid, hrp = getCharacterParts()
    if not character then
        releaseMovement("trident-test")
        return false, "no character"
    end
    local tool = equipToolByName(character, humanoid, CONFIG.Trident.WeaponName)
    if not tool then
        releaseMovement("trident-test")
        return false, "no " .. CONFIG.Trident.WeaponName
    end
    local readsBefore = aimState.reads
    aimState.point = hrp.Position + hrp.CFrame.LookVector * 30
    tool:Activate()
    local startedAt = os.clock()
    while os.clock() - startedAt < 1.6 and aimState.reads == readsBefore do
        task.wait()
    end
    local released = aimState.reads > readsBefore
    task.wait(0.05)
    aimState.point = nil
    releaseMovement("trident-test")
    return released, released and "the throw read the spoofed aim point" or "no throw was released"
end

do
    local okIngredients, IngredientsConfig = pcall(function()
        return require(ReplicatedStorage:WaitForChild("Modules", 10):WaitForChild("IngredientsConfig", 10))
    end)
    local okExpansion, ExpansionConfig = pcall(function()
        return require(ReplicatedStorage:WaitForChild("Modules", 10):WaitForChild("ExpansionConfig", 10))
    end)
    local BuyIngredient = Remotes:WaitForChild("ShopRemotes", 10):WaitForChild("BuyIngredient", 10)

    local function heldSoftdrinks(key)
        local character = LocalPlayer.Character
        local count = 0
        if character then
            for _, child in ipairs(character:GetChildren()) do
                if child:IsA("Accessory") and child:GetAttribute("IsSoftdrink")
                    and (child:GetAttribute("Flavor") or child.Name) == key then
                    count += 1
                end
            end
        end
        return count
    end

    local function ingredientStock(key)
        local bag = LocalPlayer:FindFirstChild("Ingredients")
        local value = bag and bag:FindFirstChild(key)
        local stock = value and tonumber(value.Value) or 0
        local config = okIngredients and IngredientsConfig[key] or nil
        if config and config.Category == "Softdrinks" then
            stock += heldSoftdrinks(key)
        end
        return stock
    end

    local function ingredientCap(config)
        if not okExpansion then
            return nil
        end
        local plot = getPlot()
        local ok, cap = pcall(function()
            return ExpansionConfig.GetStockCap(config, ExpansionConfig.IsRepairedOnPlot(plot, "Fridge2"),
                ExpansionConfig.IsRepairedOnPlot(plot, "Chiller2"))
        end)
        return ok and tonumber(cap) or nil
    end

    local ihawRunning = false
    local ihawRun = 0
    local ihawConns = {}
    local ihawWake = false
    local ihawBound = nil

    local function ihawActive(run)
        return ihawRunning and run == ihawRun and not isStale()
    end

    local function setIhawStatus(run, text)
        if ihawActive(run) then
            stats.ihaw.status = text
        end
    end

    local function findGrillPrompt()
        local plot = getPlot()
        local extension = plot and plot:FindFirstChild("Extension3")
        local grill = extension and extension:FindFirstChild("Grill")
        local part = grill and grill:FindFirstChild("PromptPart")
        local prompt = part and part:FindFirstChild("Get")
        if prompt and prompt:IsA("ProximityPrompt") and part:IsA("BasePart") then
            return prompt, part
        end
        return nil
    end

    local function unbindIhaw()
        for _, connection in ipairs(ihawConns) do
            pcall(function()
                connection:Disconnect()
            end)
        end
        ihawConns = {}
        ihawBound = nil
    end

    local function bindIhaw(prompt)
        if ihawBound == prompt then
            return
        end
        unbindIhaw()
        ihawBound = prompt
        if prompt then
            ihawConns[1] = prompt:GetPropertyChangedSignal("Enabled"):Connect(function()
                ihawWake = true
            end)
        end
    end

    local function ihawTrip(run, prompt, part)
        local I = CONFIG.Ihaw
        local _, _, root = getCharacterParts()
        if not root then
            return 0, 0
        end
        local origin = root.CFrame
        local cooks, misses, misplaced = 0, 0, 0
        local lastCook = os.clock()
        while ihawActive(run) and cooks < I.MaxCooksPerTrip and prompt.Parent do
            if not prompt.Enabled then

                if os.clock() - lastCook >= I.Linger then
                    break
                end
                task.wait(0.05)
            elseif ingredientStock(I.Ingredient) < 1 then
                break
            else
                local _, _, current = getCharacterParts()
                if not current then
                    break
                end

                local reach = prompt.MaxActivationDistance - 1.5
                if (current.Position - part.Position).Magnitude > reach then
                    placeKeepingRotation(current, stats.calm.Land(part.Position + I.StandOffset, current.Parent, part.Position, reach))
                    task.wait(I.SettleTime + stats.syncGuard.Extra())
                end
                local _, _, settled = getCharacterParts()
                if not settled then
                    break
                end
                if (part.Position - settled.Position).Magnitude > prompt.MaxActivationDistance - 0.5 then
                    misplaced += 1
                    if misplaced >= 3 then
                        break
                    end
                else
                    local stockBefore = ingredientStock(I.Ingredient)
                    local action = prompt.ActionText
                    fireproximityprompt(prompt)
                    local waited = 0
                    while waited < I.ConfirmTimeout and prompt.Parent and prompt.Enabled
                        and ingredientStock(I.Ingredient) >= stockBefore do
                        task.wait(0.03)
                        waited += 0.03
                    end
                    if not prompt.Enabled or ingredientStock(I.Ingredient) < stockBefore then
                        cooks += 1
                        stats.ihaw.cooked += 1
                        stats.ihaw.last = action
                        lastCook = os.clock()
                    else
                        misses += 1
                        if misses >= 2 then
                            break
                        end
                    end
                    task.wait(I.FireGap)
                end
            end
        end
        if I.ReturnToOrigin and not isStale() then
            local _, _, finalRoot = getCharacterParts()
            if finalRoot then
                stats.calm.Return(finalRoot, origin)
            end
        end
        return cooks, misses
    end

    local function ihawLoop(run)
        local I = CONFIG.Ihaw
        local nextTry = 0
        stats.ihaw.status = "running"
        log("Auto ihaw started")
        while ihawActive(run) do
            local prompt, part = findGrillPrompt()
            bindIhaw(prompt)
            if not deliveryAvailable then
                setIhawStatus(run, "unavailable: fireproximityprompt is missing")
            elseif not prompt then
                setIhawStatus(run, "no grill found (Extension3)")
            elseif not getCharacterParts() then
                setIhawStatus(run, "no character")
            elseif not prompt.Enabled then
                setIhawStatus(run, "waiting for customers")
            elseif os.clock() < nextTry then
                setIhawStatus(run, "retrying")
            elseif ingredientStock(I.Ingredient) < 1 then
                setIhawStatus(run, "out of " .. I.Ingredient)
                nextTry = os.clock() + I.RetryDelay
            elseif acquireMovement("ihaw", I.MovementTimeout) then
                setIhawStatus(run, "cooking " .. tostring(prompt.ActionText))
                local ok, cooks, misses = pcall(ihawTrip, run, prompt, part)
                releaseMovement("ihaw")
                if not ok then
                    warn("[KarinderyaWorkers] ihaw error: " .. tostring(cooks))
                    stats.ihaw.failed += 1
                    nextTry = os.clock() + I.RetryDelay
                elseif misses > 0 and cooks == 0 then
                    stats.ihaw.failed += 1
                    nextTry = os.clock() + I.RetryDelay
                    setIhawStatus(run, "the grill ignored the trigger")
                else
                    setIhawStatus(run, "waiting for customers")
                end
            end
            local waited = 0
            while ihawActive(run) and not ihawWake and waited < I.Poll do
                task.wait(0.05)
                waited += 0.05
            end
            ihawWake = false
        end
    end

    function api.Ihaw.Start()
        if ihawRunning then
            return
        end
        ihawRunning = true
        ihawRun += 1
        ihawWake = true
        task.spawn(ihawLoop, ihawRun)
    end

    function api.Ihaw.Stop()
        if not ihawRunning then
            return
        end
        ihawRunning = false
        unbindIhaw()
        stats.ihaw.status = "stopped by user"
        log("Auto ihaw stopped. cooked=" .. stats.ihaw.cooked .. " failed=" .. stats.ihaw.failed)
    end

    function api.Ihaw.IsRunning()
        return ihawRunning
    end

    -- Bibingka & puto bumbong stall (Extension6): same prompt-cook family as
    -- ihaw. The shared prompt flips its ActionText to the demanded item
    -- (Bibingka or Puto Bumbong); cook whichever it asks for. Standalone loop:
    -- it runs on its own toggle in both Simple and Manual mode, without
    -- needing Serve/ManualCook/etc. Movement is serialized by acquireMovement.
    -- IIFE like SantaGift below: this chunk is at Luau's 200-local limit, so
    -- keep these locals inside their own function.
    api.PutoBumbong = (function()
        local module = {}
    local okStall, StallConfig = pcall(function()
        return require(ReplicatedStorage:WaitForChild("Modules", 10):WaitForChild("StallConfig", 10))
    end)
    local stallCfg = okStall and type(StallConfig) == "table" and StallConfig.Stalls and StallConfig.Stalls.PutoBumbong or nil
    local putoRunning = false
    local putoRun = 0
    local putoConns = {}
    local putoWake = false
    local putoBound = nil

    local function putoActive(run)
        return putoRunning and run == putoRun and not isStale()
    end

    local function setPutoStatus(run, text)
        if putoActive(run) then
            stats.putobumbong.status = text
        end
    end

    local function putoIngredient()
        return (stallCfg and stallCfg.Ingredient) or CONFIG.PutoBumbong.Ingredient
    end

    local function findPutoPrompt()
        local plot = getPlot()
        local expansionName = (stallCfg and stallCfg.Expansion) or CONFIG.PutoBumbong.Expansion
        local modelName = (stallCfg and stallCfg.Model) or CONFIG.PutoBumbong.Model
        local extension = plot and plot:FindFirstChild(expansionName)
        local station = extension and extension:FindFirstChild(modelName)
        local part = station and station:FindFirstChild("CookPrompt")
        local prompt = part and part:FindFirstChild("Cook")
        if prompt and prompt:IsA("ProximityPrompt") and part:IsA("BasePart") then
            return prompt, part
        end
        return nil
    end

    local function isPutoDemand(prompt)
        -- Prompt Enabled = an order is waiting (Bibingka or Puto Bumbong).
        -- Filtering by ActionText starved the loop forever on Bibingka.
        return prompt ~= nil and prompt.Parent ~= nil and prompt.Enabled == true
    end

    local function unbindPuto()
        for _, connection in ipairs(putoConns) do
            pcall(function()
                connection:Disconnect()
            end)
        end
        putoConns = {}
        putoBound = nil
    end

    local function bindPuto(prompt)
        if putoBound == prompt then
            return
        end
        unbindPuto()
        putoBound = prompt
        if prompt then
            putoConns[1] = prompt:GetPropertyChangedSignal("Enabled"):Connect(function()
                putoWake = true
            end)
            putoConns[2] = prompt:GetPropertyChangedSignal("ActionText"):Connect(function()
                putoWake = true
            end)
        end
    end

    local function putoTrip(run, prompt, part)
        local P = CONFIG.PutoBumbong
        local ingredient = putoIngredient()
        local _, _, root = getCharacterParts()
        if not root then
            return 0, 0
        end
        local origin = root.CFrame
        local cooks, misses, misplaced = 0, 0, 0
        local lastCook = os.clock()
        while putoActive(run) and cooks < P.MaxCooksPerTrip and prompt.Parent do
            if not isPutoDemand(prompt) then
                if os.clock() - lastCook >= P.Linger then
                    break
                end
                task.wait(0.05)
            elseif ingredientStock(ingredient) < 1 then
                break
            else
                local _, _, current = getCharacterParts()
                if not current then
                    break
                end

                local reach = prompt.MaxActivationDistance - 1.5
                if (current.Position - part.Position).Magnitude > reach then
                    placeKeepingRotation(current, stats.calm.Land(part.Position + P.StandOffset, current.Parent, part.Position, reach))
                    task.wait(P.SettleTime + stats.syncGuard.Extra())
                end
                local _, _, settled = getCharacterParts()
                if not settled then
                    break
                end
                if (part.Position - settled.Position).Magnitude > prompt.MaxActivationDistance - 0.5 then
                    misplaced += 1
                    if misplaced >= 3 then
                        break
                    end
                else
                    local stockBefore = ingredientStock(ingredient)
                    local action = prompt.ActionText
                    fireproximityprompt(prompt)
                    local waited = 0
                    -- Firing consumes one bundle at once; the prompt may also
                    -- flip to the next demanded item or disable. Stock drop is
                    -- the primary confirmation, text/disable counts as fired.
                    while waited < P.ConfirmTimeout and prompt.Parent
                        and ingredientStock(ingredient) >= stockBefore
                        and prompt.Enabled and prompt.ActionText == action do
                        task.wait(0.03)
                        waited += 0.03
                    end
                    if ingredientStock(ingredient) < stockBefore or not prompt.Enabled or prompt.ActionText ~= action then
                        cooks += 1
                        stats.putobumbong.cooked += 1
                        stats.putobumbong.last = action
                        lastCook = os.clock()
                    else
                        misses += 1
                        if misses >= 2 then
                            break
                        end
                    end
                    task.wait(P.FireGap)
                end
            end
        end
        if P.ReturnToOrigin and not isStale() then
            local _, _, finalRoot = getCharacterParts()
            if finalRoot then
                stats.calm.Return(finalRoot, origin)
            end
        end
        return cooks, misses
    end

    local function putoLoop(run)
        local P = CONFIG.PutoBumbong
        local ingredient = putoIngredient()
        local nextTry = 0
        stats.putobumbong.status = "running"
        log("Auto puto bumbong started")
        while putoActive(run) do
            local prompt, part = findPutoPrompt()
            bindPuto(prompt)
            if not deliveryAvailable then
                setPutoStatus(run, "unavailable: fireproximityprompt is missing")
            elseif not prompt then
                setPutoStatus(run, "no puto bumbong stall found (" .. tostring((stallCfg and stallCfg.Expansion) or P.Expansion) .. ")")
            elseif not getCharacterParts() then
                setPutoStatus(run, "no character")
            elseif not isPutoDemand(prompt) then
                setPutoStatus(run, "waiting for an order")
            elseif os.clock() < nextTry then
                setPutoStatus(run, "retrying")
            elseif ingredientStock(ingredient) < 1 then
                setPutoStatus(run, "out of " .. ingredient)
                nextTry = os.clock() + P.RetryDelay
            elseif acquireMovement("putobumbong", P.MovementTimeout) then
                setPutoStatus(run, "cooking " .. tostring(prompt.ActionText))
                local ok, cooks, misses = pcall(putoTrip, run, prompt, part)
                releaseMovement("putobumbong")
                if not ok then
                    warn("[KarinderyaWorkers] puto bumbong error: " .. tostring(cooks))
                    stats.putobumbong.failed += 1
                    nextTry = os.clock() + P.RetryDelay
                elseif misses > 0 and cooks == 0 then
                    stats.putobumbong.failed += 1
                    nextTry = os.clock() + P.RetryDelay
                    setPutoStatus(run, "the stall ignored the trigger")
                else
                    setPutoStatus(run, "waiting for an order")
                end
            end
            local waited = 0
            while putoActive(run) and not putoWake and waited < P.Poll do
                task.wait(0.05)
                waited += 0.05
            end
            putoWake = false
        end
    end

    function module.Start()
        if putoRunning then
            return
        end
        putoRunning = true
        putoRun += 1
        putoWake = true
        task.spawn(putoLoop, putoRun)
    end

    function module.Stop()
        if not putoRunning then
            return
        end
        putoRunning = false
        unbindPuto()
        stats.putobumbong.status = "stopped by user"
        log("Auto puto bumbong stopped. cooked=" .. stats.putobumbong.cooked .. " failed=" .. stats.putobumbong.failed)
    end

    function module.IsRunning()
        return putoRunning
    end

        return module
    end)()

    -- Fishballan stall (Extension7): same prompt-cook family as puto. One
    -- shared prompt flips its ActionText to the demanded item (Fish Ball /
    -- Kwek-Kwek / Kikyam / Hotdog); cook whichever it asks for while Enabled.
    -- Standalone loop like puto: own toggle in both Simple and Manual mode.
    api.Fishball = (function()
        local module = {}
    local okStall, StallConfig = pcall(function()
        return require(ReplicatedStorage:WaitForChild("Modules", 10):WaitForChild("StallConfig", 10))
    end)
    local stallCfg = okStall and type(StallConfig) == "table" and StallConfig.Stalls and StallConfig.Stalls.Fishballan or nil
    local fishRunning = false
    local fishRun = 0
    local fishConns = {}
    local fishWake = false
    local fishBound = nil

    local function fishActive(run)
        return fishRunning and run == fishRun and not isStale()
    end

    local function setFishStatus(run, text)
        if fishActive(run) then
            stats.fishball.status = text
        end
    end

    local function fishIngredient()
        return (stallCfg and stallCfg.Ingredient) or CONFIG.Fishball.Ingredient
    end

    local function findFishPrompt()
        local plot = getPlot()
        local expansionName = (stallCfg and stallCfg.Expansion) or CONFIG.Fishball.Expansion
        local modelName = (stallCfg and stallCfg.Model) or CONFIG.Fishball.Model
        local extension = plot and plot:FindFirstChild(expansionName)
        local station = extension and extension:FindFirstChild(modelName)
        local part = station and station:FindFirstChild("CookPrompt")
        local prompt = part and part:FindFirstChild("Cook")
        if prompt and prompt:IsA("ProximityPrompt") and part:IsA("BasePart") then
            return prompt, part
        end
        return nil
    end

    local function isFishDemand(prompt)
        -- Prompt Enabled = an order is waiting (any fishballan item).
        return prompt ~= nil and prompt.Parent ~= nil and prompt.Enabled == true
    end

    local function unbindFish()
        for _, connection in ipairs(fishConns) do
            pcall(function()
                connection:Disconnect()
            end)
        end
        fishConns = {}
        fishBound = nil
    end

    local function bindFish(prompt)
        if fishBound == prompt then
            return
        end
        unbindFish()
        fishBound = prompt
        if prompt then
            fishConns[1] = prompt:GetPropertyChangedSignal("Enabled"):Connect(function()
                fishWake = true
            end)
            fishConns[2] = prompt:GetPropertyChangedSignal("ActionText"):Connect(function()
                fishWake = true
            end)
        end
    end

    local function fishTrip(run, prompt, part)
        local F = CONFIG.Fishball
        local ingredient = fishIngredient()
        local _, _, root = getCharacterParts()
        if not root then
            return 0, 0
        end
        local origin = root.CFrame
        local cooks, misses, misplaced = 0, 0, 0
        local lastCook = os.clock()
        while fishActive(run) and cooks < F.MaxCooksPerTrip and prompt.Parent do
            if not isFishDemand(prompt) then
                if os.clock() - lastCook >= F.Linger then
                    break
                end
                task.wait(0.05)
            elseif ingredientStock(ingredient) < 1 then
                break
            else
                local _, _, current = getCharacterParts()
                if not current then
                    break
                end

                local reach = prompt.MaxActivationDistance - 1.5
                if (current.Position - part.Position).Magnitude > reach then
                    placeKeepingRotation(current, stats.calm.Land(part.Position + F.StandOffset, current.Parent, part.Position, reach))
                    task.wait(F.SettleTime + stats.syncGuard.Extra())
                end
                local _, _, settled = getCharacterParts()
                if not settled then
                    break
                end
                if (part.Position - settled.Position).Magnitude > prompt.MaxActivationDistance - 0.5 then
                    misplaced += 1
                    if misplaced >= 3 then
                        break
                    end
                else
                    local stockBefore = ingredientStock(ingredient)
                    local action = prompt.ActionText
                    fireproximityprompt(prompt)
                    local waited = 0
                    -- Firing consumes one bundle at once; the prompt may also
                    -- flip to the next demanded item or disable. Stock drop is
                    -- the primary confirmation, text/disable counts as fired.
                    while waited < F.ConfirmTimeout and prompt.Parent
                        and ingredientStock(ingredient) >= stockBefore
                        and prompt.Enabled and prompt.ActionText == action do
                        task.wait(0.03)
                        waited += 0.03
                    end
                    if ingredientStock(ingredient) < stockBefore or not prompt.Enabled or prompt.ActionText ~= action then
                        cooks += 1
                        stats.fishball.cooked += 1
                        stats.fishball.last = action
                        lastCook = os.clock()
                    else
                        misses += 1
                        if misses >= 2 then
                            break
                        end
                    end
                    task.wait(F.FireGap)
                end
            end
        end
        if F.ReturnToOrigin and not isStale() then
            local _, _, finalRoot = getCharacterParts()
            if finalRoot then
                stats.calm.Return(finalRoot, origin)
            end
        end
        return cooks, misses
    end

    local function fishLoop(run)
        local F = CONFIG.Fishball
        local ingredient = fishIngredient()
        local nextTry = 0
        stats.fishball.status = "running"
        log("Auto fishballan started")
        while fishActive(run) do
            local prompt, part = findFishPrompt()
            bindFish(prompt)
            if not deliveryAvailable then
                setFishStatus(run, "unavailable: fireproximityprompt is missing")
            elseif not prompt then
                setFishStatus(run, "no fishballan stall found (" .. tostring((stallCfg and stallCfg.Expansion) or F.Expansion) .. ")")
            elseif not getCharacterParts() then
                setFishStatus(run, "no character")
            elseif not isFishDemand(prompt) then
                setFishStatus(run, "waiting for an order")
            elseif os.clock() < nextTry then
                setFishStatus(run, "retrying")
            elseif ingredientStock(ingredient) < 1 then
                setFishStatus(run, "out of " .. ingredient)
                nextTry = os.clock() + F.RetryDelay
            elseif acquireMovement("fishball", F.MovementTimeout) then
                setFishStatus(run, "cooking " .. tostring(prompt.ActionText))
                local ok, cooks, misses = pcall(fishTrip, run, prompt, part)
                releaseMovement("fishball")
                if not ok then
                    warn("[KarinderyaWorkers] fishballan error: " .. tostring(cooks))
                    stats.fishball.failed += 1
                    nextTry = os.clock() + F.RetryDelay
                elseif misses > 0 and cooks == 0 then
                    stats.fishball.failed += 1
                    nextTry = os.clock() + F.RetryDelay
                    setFishStatus(run, "the stall ignored the trigger")
                else
                    setFishStatus(run, "waiting for an order")
                end
            end
            local waited = 0
            while fishActive(run) and not fishWake and waited < F.Poll do
                task.wait(0.05)
                waited += 0.05
            end
            fishWake = false
        end
    end

    function module.Start()
        if fishRunning then
            return
        end
        fishRunning = true
        fishRun += 1
        fishWake = true
        task.spawn(fishLoop, fishRun)
    end

    function module.Stop()
        if not fishRunning then
            return
        end
        fishRunning = false
        unbindFish()
        stats.fishball.status = "stopped by user"
        log("Auto fishballan stopped. cooked=" .. stats.fishball.cooked .. " failed=" .. stats.fishball.failed)
    end

    function module.IsRunning()
        return fishRunning
    end

        return module
    end)()

    -- Discord webhook alerts for the goblin (Protect Xmas) event and admin Ang Pao Rain.
    -- Rising-edge only, with re-arm debounce + per-type cooldown so wave
    -- flicker does not spam. Webhook URL: Config.DiscordNotify.WebhookUrl,
    -- or getgenv().KarinderyaDiscordWebhook set before loading.
    api.DiscordNotify = (function()
        local module = {}
        local running = false
        local runId = 0

        local function webhookUrl()
            local envUrl = env.KarinderyaDiscordWebhook
            if type(envUrl) == "string" and envUrl ~= "" then
                return envUrl
            end
            local url = CONFIG.DiscordNotify.WebhookUrl
            return type(url) == "string" and url ~= "" and url or nil
        end

        local function httpRequestFn()
            if type(request) == "function" then
                return request
            end
            if type(http) == "table" and type(http.request) == "function" then
                return http.request
            end
            if type(syn) == "table" and type(syn.request) == "function" then
                return syn.request
            end
            return nil
        end

        local function postToDiscord(title, description, color)
            local S = stats.discordNotify
            local url = webhookUrl()
            if not url then
                S.failed += 1
                S.last = "no webhook URL set"
                log("Discord notify: no webhook URL set (Config.DiscordNotify.WebhookUrl)")
                return false, "no webhook URL set"
            end
            local req = httpRequestFn()
            if not req then
                S.failed += 1
                S.last = "no HTTP request function in executor"
                log("Discord notify: executor has no request/http_request function")
                return false, S.last
            end
            local payload = {
                embeds = {{title = title, description = description, color = color}},
            }
            if CONFIG.DiscordNotify.PingEveryone == true then
                -- Mentions inside embeds never ping; @everyone must be in content.
                payload.content = "@everyone"
                payload.allowed_mentions = {parse = {"everyone"}}
            end
            local body = HttpService:JSONEncode(payload)
            local ok, res = pcall(req, {Url = url, Method = "POST", Headers = {["Content-Type"] = "application/json"}, Body = body})
            if not ok then
                S.failed += 1
                S.last = tostring(res)
                log("Discord notify failed: " .. tostring(res))
                return false, tostring(res)
            end
            local code = type(res) == "table" and (res.StatusCode or res.Status) or nil
            if code == 200 or code == 204 then
                S.sent += 1
                S.last = title
                return true, code
            end
            S.failed += 1
            S.last = "HTTP " .. tostring(code)
            log("Discord notify failed: HTTP " .. tostring(code))
            return false, code
        end

        function module.Test()
            if not webhookUrl() then
                return false, "no webhook URL set: paste it into Config.DiscordNotify.WebhookUrl or set getgenv().KarinderyaDiscordWebhook before loading"
            end
            return postToDiscord("KarinderyaWorkers test", "Discord event notifications are connected. Goblin and angpao alerts will arrive here.", 3447003)
        end

        local function goblinActive()
            local folderName = (stats.eventLock and stats.eventLock.goblinFolder) or "ProtectXmasGoblins"
            local folder = Workspace:FindFirstChild(folderName) or Workspace:FindFirstChild("ProtectXmasGoblins")
            if not folder then
                return false
            end
            for _, child in ipairs(folder:GetChildren()) do
                if child:IsA("Model") then
                    return true
                end
            end
            return false
        end

        local function angpaoActive()
            -- Admin-triggered Ang Pao Rain only. AngpaoLocal parts are ambient
            -- Christmas spawns that wave continuously -- alerting on those
            -- fired "event started" with no rain active.
            return Workspace:GetAttribute(stats.eventLock.rainAttr or "GiftRainRunning") == true
        end

        local function notifyLoop(run)
            local C = CONFIG.DiscordNotify
            local S = stats.discordNotify
            S.status = "running"
            log("Discord event notify started (goblin=" .. tostring(C.NotifyGoblin) .. ", angpao=" .. tostring(C.NotifyAngpao) .. ")")
            local kinds = {
                goblin = {isOn = goblinActive, active = false, inactiveAt = nil, lastSent = 0,
                    title = "Goblin event started", desc = "Goblins are attacking the Christmas tree in Karinderya.", color = 15158332},
                angpao = {isOn = angpaoActive, active = false, inactiveAt = nil, lastSent = 0,
                    title = "Ang Pao Rain started", desc = "Admin Ang Pao Rain is active.", color = 16766720},
            }
            while running and run == runId and not isStale() do
                local now = os.clock()
                for name, kind in pairs(kinds) do
                    local okNow, onNow = pcall(kind.isOn)
                    onNow = okNow and onNow == true
                    S[name] = onNow
                    if onNow then
                        kind.inactiveAt = nil
                        if not kind.active then
                            kind.active = true
                            local wanted = name == "goblin" and C.NotifyGoblin == true or C.NotifyAngpao == true
                            if wanted and now - kind.lastSent >= (C.CooldownSeconds or 120) then
                                kind.lastSent = now
                                task.spawn(postToDiscord, kind.title, kind.desc, kind.color)
                            end
                        end
                    elseif kind.active then
                        kind.inactiveAt = kind.inactiveAt or now
                        if now - kind.inactiveAt >= (C.ReArmSeconds or 15) then
                            kind.active = false
                            kind.inactiveAt = nil
                        end
                    end
                end
                task.wait(math.max(0.25, tonumber(C.PollSeconds) or 1))
            end
            S.status = "stopped by user"
        end

        function module.Start()
            if running then
                return true
            end
            if not webhookUrl() then
                stats.discordNotify.status = "no webhook URL set"
                log("Discord notify: no webhook URL set - paste your Discord webhook URL into Config.DiscordNotify.WebhookUrl, then toggle again")
                return false
            end
            running = true
            runId += 1
            task.spawn(notifyLoop, runId)
            return true
        end

        function module.Stop()
            if not running then
                return
            end
            running = false
            stats.discordNotify.status = "stopped by user"
            log("Discord event notify stopped. sent=" .. stats.discordNotify.sent .. " failed=" .. stats.discordNotify.failed)
        end

        function module.IsRunning()
            return running
        end

        return module
    end)()

    api.SantaGift = (function()
        local module = {}
        local giftRunning = false
        local giftRun = 0
        local giftConn = nil
        local giftOpened = 0

        local function giftActive(run)
            return giftRunning and run == giftRun and not isStale()
        end

        local function setGiftStatus(run, text)
            if giftActive(run) then
                stats.santaGift.status = text
            end
        end

        local function giftDisconnect()
            if giftConn then
                pcall(function()
                    giftConn:Disconnect()
                end)
                giftConn = nil
            end
        end

        local function findGiftPrompt()
            local plot = getPlot()
            local folder = plot and plot:FindFirstChild("SantaGifts")
            local part = folder and folder:FindFirstChild("OpenGiftAnchor")
            local prompt = part and part:FindFirstChild("OpenSantaGift")
            if prompt and prompt:IsA("ProximityPrompt") and part:IsA("BasePart") then
                return prompt, part
            end
            return nil
        end

        local function giftCount(prompt)
            local text = string.match(prompt.ObjectText, "%((%d+)%)")
            return text and tonumber(text) or nil
        end

        local function belongsToOther(prompt)
            local owner = prompt:GetAttribute("SantaGiftOwner")
            return owner ~= nil and owner ~= LocalPlayer.UserId
        end

        local function giftTrip(run, prompt, part)
            local G = CONFIG.SantaGift
            local _, _, root = getCharacterParts()
            if not root then
                return 0, 0
            end
            local origin = root.CFrame
            local claims, misses, misplaced = 0, 0, 0
            while giftActive(run) and claims < G.MaxClaimsPerTrip and prompt.Parent and part.Parent do
                local count = giftCount(prompt)
                if not prompt.Enabled or (count ~= nil and count < 1) then
                    break
                end
                local _, _, current = getCharacterParts()
                if not current then
                    break
                end

                local reach = prompt.MaxActivationDistance - 1.5
                if (current.Position - part.Position).Magnitude > reach then
                    placeKeepingRotation(current, stats.calm.Land(part.Position + G.StandOffset, current.Parent, part.Position, reach))
                    task.wait(G.SettleTime + stats.syncGuard.Extra())
                end
                local _, _, settled = getCharacterParts()
                if not settled then
                    break
                end
                if (part.Position - settled.Position).Magnitude > prompt.MaxActivationDistance - 0.5 then
                    misplaced += 1
                    if misplaced >= 3 then
                        break
                    end
                else
                    local openedBefore = giftOpened
                    for _ = 1, math.max(1, math.floor(G.BurstFires or 1)) do fireproximityprompt(prompt) end
                    local waited = 0
                    while waited < G.ConfirmTimeout and giftOpened == openedBefore and prompt.Parent do
                        task.wait(0.03)
                        waited += 0.03
                    end
                    if giftOpened > openedBefore then
                        claims += 1

                        local settleWait = 0
                        while count ~= nil and settleWait < G.TextSettle and prompt.Parent and giftCount(prompt) == count do
                            task.wait(0.03)
                            settleWait += 0.03
                        end
                    else
                        misses += 1
                        if misses >= 2 then
                            break
                        end
                    end
                    task.wait(G.FireGap)
                end
            end
            if G.ReturnToOrigin and not isStale() then
                local _, _, finalRoot = getCharacterParts()
                if finalRoot then
                    stats.calm.Return(finalRoot, origin)
                end
            end
            return claims, misses
        end

        local function giftLoop(run)
            local G = CONFIG.SantaGift
            local nextTry = 0
            stats.santaGift.status = "running"
            log("Auto Santa gift started")
            while giftActive(run) do
                local prompt, part = findGiftPrompt()
                if not deliveryAvailable then
                    setGiftStatus(run, "unavailable: fireproximityprompt is missing")
                elseif not prompt then
                    setGiftStatus(run, "waiting for gifts")
                elseif belongsToOther(prompt) then
                    setGiftStatus(run, "these gifts belong to another player")
                elseif not getCharacterParts() then
                    setGiftStatus(run, "no character")
                elseif not prompt.Enabled or (giftCount(prompt) or 1) < G.MinGifts then
                    setGiftStatus(run, "waiting for gifts")
                elseif os.clock() < nextTry then
                    setGiftStatus(run, "retrying")
                elseif acquireMovement("santagift", G.MovementTimeout) then
                    setGiftStatus(run, "opening gifts")
                    local ok, claims, misses = pcall(giftTrip, run, prompt, part)
                    releaseMovement("santagift")
                    if not ok then
                        warn("[KarinderyaWorkers] santa gift error: " .. tostring(claims))
                        stats.santaGift.failed += 1
                        nextTry = os.clock() + G.RetryDelay
                    elseif misses > 0 and claims == 0 then
                        stats.santaGift.failed += 1
                        nextTry = os.clock() + G.RetryDelay
                        setGiftStatus(run, "the gift ignored the trigger")
                    else
                        setGiftStatus(run, "waiting for gifts")
                    end
                end
                task.wait(G.Poll)
            end
            if isStale() then
                giftDisconnect()
            end
        end

        function module.FurnitureReport()
            local plot = getPlot()
            if not plot then return "furniture audit: no plot found" end
            local function loadCfg(modName)
                local ok, cfg = pcall(function()
                    return require(game:GetService("ReplicatedStorage"):WaitForChild("Modules", 10):WaitForChild(modName, 10))
                end)
                return ok and cfg or nil
            end
            local TC, CC = loadCfg("TableConfig"), loadCfg("ChairConfig")
            local function starsOf(cfg, key)
                if type(cfg) ~= "table" then return nil end
                local c = nil
                if type(cfg.Get) == "function" then local ok, got = pcall(cfg.Get, key); if ok then c = got end end
                if c == nil then c = cfg[key] end
                return type(c) == "table" and type(c.Stars) == "number" and c.Stars or nil
            end
            local tCount, tStars, cCount, cStars = 0, 0, 0, 0
            local names = {}
            for _, d in ipairs(plot:GetDescendants()) do
                if d.Name == "CurrentTable" and d:IsA("Folder") then
                    for _, ch in ipairs(d:GetChildren()) do
                        tCount += 1
                        local s = starsOf(TC, ch.Name)
                        if s then tStars += s end
                        names[#names + 1] = "T:" .. ch.Name .. "(" .. tostring(s or "?") .. "*)"
                    end
                elseif d.Name == "CurrentChair" and d:IsA("Folder") then
                    for _, ch in ipairs(d:GetChildren()) do
                        cCount += 1
                        local s = starsOf(CC, ch.Name)
                        if s then cStars += s end
                        names[#names + 1] = "C:" .. ch.Name .. "(" .. tostring(s or "?") .. "*)"
                    end
                end
            end
            local text = string.format("furniture audit: %d table(s) %d stars, %d chair(s) %d stars | %s", tCount, tStars, cCount, cStars, table.concat(names, ", "))
            log(text)
            return text
        end

        function module.Start()
            if giftRunning then
                return
            end
            if CONFIG.SantaGift.FurnitureAuditOnStart then pcall(module.FurnitureReport) end
            local event = Remotes:FindFirstChild("SantaGiftOpened")
            if not (event and event:IsA("RemoteEvent")) then
                stats.santaGift.status = "unavailable: SantaGiftOpened remote not found"
                log("Auto Santa gift not started: SantaGiftOpened remote not found")
                return
            end
            giftRunning = true
            giftRun += 1
            giftDisconnect()
            giftConn = event.OnClientEvent:Connect(function(_, reward)
                giftOpened += 1
                stats.santaGift.claimed += 1
                if type(reward) == "table" then
                    stats.santaGift.last = "+" .. tostring(reward.Amount) .. " " .. tostring(reward.Name)
                    if CONFIG.SantaGift.TrackAngpao and type(reward.Amount) == "number" then
                        local nm = tostring(reward.Name):lower()
                        if nm:find("angpao", 1, true) or nm:find("ampao", 1, true) then
                            stats.santaGift.angpao += reward.Amount
                        end
                    end
                end
            end)
            task.spawn(giftLoop, giftRun)
        end

        function module.Stop()
            if not giftRunning then
                return
            end
            giftRunning = false
            giftDisconnect()
            stats.santaGift.status = "stopped by user"
            log("Auto Santa gift stopped. claimed=" .. stats.santaGift.claimed .. " failed=" .. stats.santaGift.failed)
        end

        function module.IsRunning()
            return giftRunning
        end

        return module
    end)()

    local groceryRunning = false
    local groceryRun = 0
    local groceryConns = {}
    local groceryWatched = {}
    local groceryWake = false
    local groceryState = {}
    local groceryInflight = 0
    local groceryReported = {}

    local function groceryActive(run)
        return groceryRunning and run == groceryRun and not isStale()
    end

    local function setGroceryStatus(run, text)
        if groceryActive(run) then
            stats.grocery.status = text
        end
    end

    local function groceryBackoff(state)
        local G = CONFIG.Grocery
        return math.min(G.RetryDelay * 2 ^ math.max(0, state.failures - 1), G.MaxRetryDelay)
    end

    local function groceryKeys()
        local G = CONFIG.Grocery
        local keys = {}
        if not okIngredients then
            return keys
        end
        for key, config in pairs(IngredientsConfig) do
            if type(config) == "table" then
                local wanted = G.Items[key]
                if wanted == nil then
                    wanted = G.All == true
                end
                if wanted then
                    keys[#keys + 1] = key
                end
            end
        end
        table.sort(keys)
        for key, wanted in pairs(G.Items) do
            if wanted and not IngredientsConfig[key] and not groceryReported[key] then
                groceryReported[key] = true
                log("Grocery: " .. tostring(key) .. " is not in IngredientsConfig")
            end
        end
        return keys
    end

    local function groceryUnlocked(config)
        local needed = config.RequiresExpansion
        if not needed or not okExpansion then
            return true
        end
        local ok, repaired = pcall(ExpansionConfig.IsRepairedOnPlot, getPlot(), needed)
        return ok and repaired == true
    end

    local function watchGroceryStock(keys)
        local bag = LocalPlayer:FindFirstChild("Ingredients")
        if not bag then
            return
        end
        for _, key in ipairs(keys) do
            if not groceryWatched[key] then
                local value = bag:FindFirstChild(key)
                if value and value:IsA("ValueBase") then
                    groceryWatched[key] = true
                    groceryConns[#groceryConns + 1] = value.Changed:Connect(function()
                        groceryWake = true
                    end)
                end
            end
        end
    end

    local function buyIngredientOnce(run, key, config, units, stockAtSend, cap)
        local G = CONFIG.Grocery
        local state = groceryState[key]
        local token = {}
        state.call = token
        state.sentAt = os.clock()
        local ok, success, message = pcall(function()
            return BuyIngredient:InvokeServer(key, units, "Cash")
        end)
        if run == groceryRun then
            groceryInflight = math.max(0, groceryInflight - 1)
        end
        if isStale() then
            return
        end
        local current = state.call == token
        if current then
            state.call = nil
        end
        if ok and success then
            local yield = math.max(1, tonumber(config.YieldAmount) or 1)
            local gained = math.min(units * yield, math.max(0, cap - stockAtSend))
            stats.grocery.bought += units
            stats.grocery.spent += math.ceil(gained / yield * (tonumber(config.Cost) or 0))
            stats.grocery.last = string.format("%dx %s", units, key)
            if current then
                state.failures = 0
                state.nextTry = 0
                state.lockStock = stockAtSend
                state.lockUntil = os.clock() + G.SettleLock
            end
        elseif current then
            stats.grocery.failed += 1
            state.failures += 1
            state.nextTry = os.clock() + groceryBackoff(state)
            local reason = tostring(ok and message or success)
            stats.grocery.last = key .. ": " .. reason
            log("Buy " .. key .. " refused: " .. reason)
        end
        groceryWake = true
    end

    local function groceryLoop(run)
        local G = CONFIG.Grocery
        local lockedReported = {}
        stats.grocery.status = "running"
        log("Auto grocery started (refill at or below " .. G.BuyAtPercent .. "%)")
        while groceryActive(run) do
            local keys = groceryKeys()
            watchGroceryStock(keys)
            local now = os.clock()
            local lowestKey, lowestPercent
            local buying = {}
            local due = {}
            local poor = false
            for _, key in ipairs(keys) do
                local config = IngredientsConfig[key]
                if not groceryUnlocked(config) then
                    if not lockedReported[key] then
                        lockedReported[key] = true
                        log("Grocery: " .. key .. " skipped, " .. tostring(config.RequiresExpansion) .. " is not repaired")
                    end
                else
                    lockedReported[key] = nil
                    local cap = ingredientCap(config)
                    local stock = ingredientStock(key)
                    if cap and cap > 0 then
                        local percent = stock / cap * 100
                        if not lowestPercent or percent < lowestPercent then
                            lowestKey, lowestPercent = key, percent
                        end
                        local state = groceryState[key]
                        if not state then
                            state = {call = nil, sentAt = 0, nextTry = 0, failures = 0, lockStock = nil, lockUntil = 0}
                            groceryState[key] = state
                        end
                        if state.call and now - state.sentAt >= G.ReplyTimeout then
                            state.call = nil
                            state.failures += 1
                            state.nextTry = now + groceryBackoff(state)
                            stats.grocery.failed += 1
                            stats.grocery.last = key .. ": no answer"
                            log("Buy " .. key .. ": no answer from the server")
                        end
                        if state.call then
                            buying[#buying + 1] = key
                        elseif percent <= G.BuyAtPercent and now >= state.nextTry
                            and not (state.lockStock == stock and now < state.lockUntil) then
                            due[#due + 1] = {key = key, config = config, cap = cap, stock = stock, percent = percent, state = state}
                        end
                    end
                end
            end

            table.sort(due, function(a, b)
                if a.percent ~= b.percent then
                    return a.percent < b.percent
                end
                return a.key < b.key
            end)
            local cash = getCash()
            local budget = (cash or 0) - G.MinCashReserve
            for _, item in ipairs(due) do
                if groceryInflight >= G.MaxConcurrent then
                    break
                end
                local yield = math.max(1, tonumber(item.config.YieldAmount) or 1)
                local cost = math.max(1, tonumber(item.config.Cost) or 1)
                local units = math.min(math.max(1, math.ceil((item.cap - item.stock) / yield)), G.MaxUnitsPerBuy)
                units = math.min(units, math.floor(budget / cost))
                if units >= 1 then
                    budget -= units * cost
                    groceryInflight += 1
                    buying[#buying + 1] = item.key .. " x" .. units
                    task.spawn(buyIngredientOnce, run, item.key, item.config, units, item.stock, item.cap)
                else
                    poor = true
                    item.state.nextTry = now + G.RetryDelay
                end
            end
            if #buying > 0 then
                setGroceryStatus(run, "buying " .. table.concat(buying, ", "))
            elseif poor then
                setGroceryStatus(run, "not enough cash")
            elseif lowestKey then
                setGroceryStatus(run, string.format("lowest %s %d%% (%d items)", lowestKey, math.floor(lowestPercent), #keys))
            else
                setGroceryStatus(run, "nothing to watch")
            end
            local waited = 0
            while groceryActive(run) and not groceryWake and waited < G.Poll do
                task.wait(0.05)
                waited += 0.05
            end
            groceryWake = false
        end
    end

    function api.Grocery.Start()
        if groceryRunning then
            return
        end
        groceryRunning = true
        groceryRun += 1
        groceryState, groceryWatched, groceryWake, groceryInflight, groceryReported = {}, {}, true, 0, {}
        task.spawn(groceryLoop, groceryRun)
    end

    function api.Grocery.Stop()
        if not groceryRunning then
            return
        end
        groceryRunning = false
        for _, connection in ipairs(groceryConns) do
            pcall(function()
                connection:Disconnect()
            end)
        end
        groceryConns = {}
        stats.grocery.status = "stopped by user"
        log("Auto grocery stopped. bought=" .. stats.grocery.bought .. " spent=" .. stats.grocery.spent)
    end

    function api.Grocery.IsRunning()
        return groceryRunning
    end
end

;(function()
    local okCookCfg, CookCfg = pcall(function()
        return require(ReplicatedStorage:WaitForChild("Modules", 10):WaitForChild("ManualCookingConfig", 10))
    end)
    okCookCfg = okCookCfg and type(CookCfg) == "table" and type(CookCfg.Recipes) == "table"

    local CookingRemotes = Remotes:WaitForChild("CookingRemotes", 10)
    local CookStart = CookingRemotes:WaitForChild("Start", 10)
    local CookAction = CookingRemotes:WaitForChild("Action", 10)
    local CookState = CookingRemotes:WaitForChild("State", 10)

    local cooksRunning = false -- the shared manual loop is alive (cook and/or scoop+buss tasks)
    local cookEnabled = false -- only the cook branches run while this is true; scoop/buss can keep the loop alive without it
    local cooksRun = 0
    local cooksWake = false
    local cooksConn = nil

    local npcsWake = Workspace:FindFirstChild("ClientNPCs")
    if npcsWake then
        npcsWake.ChildAdded:Connect(function()
            cooksWake = true
        end)
    end
    local sessionState = nil
    local sessionEnded = nil
    local sessionOpen = false
    local stepKey = nil
    local stepProg = nil
    local stepAt = 0
    local stirAt = 0
    local lastActionAt = 0
    local lastAckAt = 0
    local pendingFire = nil -- {kind, fingerprint, at} awaiting server ack for Add/Chop/Pour
    local lastEquipTry = 0
    local stallAbort = nil
    local menuOutputs = {}

    local function cooksActive(run)
        return cooksRunning and run == cooksRun and not isStale()
    end

    local function setCookStatus(run, text)
        if cooksActive(run) then
            stats.manualcook.status = text
        end
    end

    local function hasSuffix(name, suffix)
        name, suffix = string.lower(name), string.lower(suffix)
        return #name >= #suffix and name:sub(-#suffix) == suffix
    end

    local function isCookTool(tool)
        if not (tool and tool:IsA("Tool")) then
            return false
        end
        local cookTools = CookCfg and CookCfg.Tools and CookCfg.Tools.Cook
        for _, suffix in ipairs((cookTools and cookTools.Suffixes) or {"Pan"}) do
            if hasSuffix(tool.Name, suffix) then
                return true
            end
        end
        return false
    end

    local function heldCookTool()
        local character = LocalPlayer.Character
        if not character then
            return nil
        end
        for _, child in ipairs(character:GetChildren()) do
            if isCookTool(child) then
                return child
            end
        end
        return nil
    end

    local function forceUnequipAll()
        local _, humanoidNow = getCharacterParts()
        if not humanoidNow then
            return
        end
        pcall(function()
            humanoidNow:UnequipTools()
        end)
        local function toolsHeld()
            local chCheck = LocalPlayer.Character
            if chCheck then
                for _, child in ipairs(chCheck:GetChildren()) do
                    if child:IsA("Tool") then
                        return true
                    end
                end
            end
            return false
        end
        local waited0 = 0
        while toolsHeld() and waited0 < 0.3 do
            task.wait(0.05)
            waited0 += 0.05
        end
        local chNow = LocalPlayer.Character
        local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
        if chNow and bp then
            for _, child in ipairs(chNow:GetChildren()) do
                if child:IsA("Tool") then
                    pcall(function()
                        child.Parent = bp
                    end)
                end
            end
            local waited1 = 0
            while toolsHeld() and waited1 < 0.2 do
                task.wait(0.05)
                waited1 += 0.05
            end
        end
    end

    local function equipCookTool()
        local held = heldCookTool()
        if held then
            return held
        end
        local character, humanoid = getCharacterParts()
        local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
        if not (character and humanoid and backpack) then
            return nil
        end
        local function tryEquip()
            for _, child in ipairs(backpack:GetChildren()) do
                if isCookTool(child) then
                    humanoid:EquipTool(child)
                    task.wait(0.35)
                    return heldCookTool()
                end
            end
            return nil
        end
        local equipped = tryEquip()
        if equipped then
            return equipped
        end
        forceUnequipAll()
        local _, humanoidRetry = getCharacterParts()
        if humanoidRetry then
            humanoid = humanoidRetry
        end
        return tryEquip()
    end

    local function stoveSlot()
        local plot = getPlot()
        local kitchen = plot and plot:FindFirstChild("KitchenPlot1")
        if not kitchen then
            return nil
        end
        if CookCfg and type(CookCfg.StoveSlot) == "function" then
            local ok, slot = pcall(CookCfg.StoveSlot, plot)
            if ok and typeof(slot) == "Instance" and slot:IsDescendantOf(kitchen) then
                return slot
            end
        end
        local fallback = kitchen:FindFirstChild(CONFIG.ManualCook.StoveFallback)
        if fallback then
            return fallback
        end
        for _, child in ipairs(kitchen:GetChildren()) do
            if string.match(string.lower(child.Name), "^slots?%d") and child:FindFirstChild("Spawn") then
                return child
            end
        end
        return nil
    end

    local function placeGrounded(point)
        local character, humanoid, root = getCharacterParts()
        if not (root and humanoid) then
            return false
        end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {character}
        local hit = Workspace:Raycast(Vector3.new(point.X, point.Y + 8, point.Z), Vector3.new(0, -20, 0), params)
        local groundY = hit and hit.Position.Y or point.Y
        local rootHeight = humanoid.HipHeight + root.Size.Y / 2
        placeKeepingRotation(root, Vector3.new(point.X, groundY + rootHeight, point.Z))
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        task.wait(CONFIG.Kitchen.SettleTime + stats.syncGuard.Extra())
        return true
    end

    local function standNearPart(part, radius)
        if not part then
            return false
        end
        local character = LocalPlayer.Character
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {character}
        radius = radius or 3
        for i = 0, 7 do
            local angle = i / 8 * math.pi * 2
            local probe = part.Position + Vector3.new(math.cos(angle), 0, math.sin(angle)) * radius
            local down = Workspace:Raycast(Vector3.new(probe.X, part.Position.Y + 8, probe.Z), Vector3.new(0, -20, 0), params)
            if down and down.Normal.Y > 0.6 then
                local up = Workspace:Raycast(Vector3.new(probe.X, down.Position.Y + 1.5, probe.Z), Vector3.new(0, 7, 0), params)
                if not up then
                    return placeGrounded(Vector3.new(probe.X, down.Position.Y + 1, probe.Z))
                end
            end
        end
        return false
    end

    local function goToStove()
        local slot = stoveSlot()
        local _, _, root = getCharacterParts()
        if not (slot and root) then
            return false
        end
        local spawnPart = slot:FindFirstChild("Spawn") or slot:FindFirstChild("PromptPart")
        local promptPart = slot:FindFirstChild("PromptPart") or spawnPart
        if not spawnPart then
            return false
        end
        local dir = promptPart.Position - spawnPart.Position
        dir = Vector3.new(dir.X, 0, dir.Z)
        if dir.Magnitude < 0.01 then
            dir = Vector3.new(0, 0, -1)
        else
            dir = dir.Unit
        end
        return placeGrounded(spawnPart.Position + dir * CONFIG.ManualCook.StoveStandDistance)
    end

    local function manualDisplay()
        local plot = getPlot()
        return plot and plot:FindFirstChild("ManualDisplay")
    end

    local function displayStock(dish)
        local display = manualDisplay()
        if not display then
            return nil
        end
        local total, found = 0, false
        for _, part in ipairs(display:GetChildren()) do
            if part:GetAttribute("TrayDish") == dish then
                total += tonumber(part:GetAttribute("TrayServings")) or 0
                found = true
            end
        end
        return found and total or 0
    end

    local function outputsOf(menuKey)
        local list = menuOutputs[menuKey]
        if list then
            return list
        end
        list = {}
        local recipe = CookCfg and CookCfg.Recipes[menuKey]
        if recipe and type(recipe.Stages) == "table" then
            for _, stage in ipairs(recipe.Stages) do
                if stage.Output then
                    list[#list + 1] = stage.Output
                end
            end
        end
        menuOutputs[menuKey] = list
        return list
    end

    local function menuStock(menuKey)
        local lowest = nil
        for _, dish in ipairs(outputsOf(menuKey)) do
            local stock = displayStock(dish) or 0
            if lowest == nil or stock < lowest then
                lowest = stock
            end
        end
        return lowest or 0
    end

    local function kaninStock()
        local display = manualDisplay()
        local pot = display and display:FindFirstChild("RicePot")
        if pot and pot:GetAttribute("TrayDish") == "Kanin" then
            return tonumber(pot:GetAttribute("TrayServings")) or 0
        end
        return 0
    end

    local function riceCooker()
        local display = manualDisplay()
        local tableModel = display and display:FindFirstChild("RiceTable")
        local promptAt = tableModel and tableModel:FindFirstChild("PromptAt")
        return promptAt and promptAt:FindFirstChild("CookerPrompt")
    end

    local function riceCooking()
        local display = manualDisplay()
        local pot = display and display:FindFirstChild("RicePot")
        return pot ~= nil and pot:GetAttribute("CookerStage") == "Cooking"
    end

    local function stepOf(state)
        if type(state) ~= "table" or not okCookCfg then
            return nil
        end
        local recipe = CookCfg.Recipes[state.Dish]
        local stage = recipe and recipe.Stages and recipe.Stages[state.Stage]
        return stage and stage.Steps and stage.Steps[state.StageStep]
    end

    local function stepItems(state, step)
        local list = {}
        local source = (step and step.Items) or state.Items
        if type(source) == "table" then
            for _, item in ipairs(source) do
                list[#list + 1] = item
            end
        elseif type(source) == "string" then
            list[1] = source
        end
        if #list == 0 then
            local single = (step and step.Item) or state.Item
            if single then
                list[1] = single
            end
        end
        return list
    end

    local function onCookState(state, tag)
        if not cooksRunning then
            return
        end
        if type(state) ~= "table" then
            sessionState = nil
            sessionEnded = tostring(tag)
            sessionOpen = false
            return
        end
        sessionState = state
    end

    local function stateFingerprint(state)
        if type(state) ~= "table" then
            return ""
        end
        local function tbl(t)
            if type(t) ~= "table" then
                return "-"
            end
            local parts = {}
            for k, v in pairs(t) do
                parts[#parts + 1] = tostring(k) .. "=" .. tostring(v)
            end
            table.sort(parts)
            return table.concat(parts, ",")
        end
        return tostring(state.Stage) .. ":" .. tostring(state.StageStep) .. ":" .. tbl(state.Added) .. ":" .. tbl(state.Chops) .. ":" .. tostring(state.StirCount)
    end

    local function cookTick()
        local state = sessionState
        if type(state) ~= "table" then
            return false
        end
        local step = stepOf(state)
        local kind = state.Kind or (step and step.Kind)
        local now = os.clock()
        local key = tostring(state.Stage) .. ":" .. tostring(state.StageStep) .. ":" .. tostring(kind)
        if key ~= stepKey then
            stepKey = key
            stepProg = {add = 1, chop = 1, stir = 0, heat = nil, heatAt = 0, pour = false}
            stepAt = now
            stirAt = 0
            lastAckAt = now
            pendingFire = nil
        end
        local prog = stepProg
        if not prog then
            return false
        end
        if not heldCookTool() and now - lastEquipTry > 1 then
            lastEquipTry = now
            equipCookTool()
        end

        -- Ack pacing for Add/Chop/Pour: only advance prog when the server
        -- state actually changes (Added/Chops/step). Fires landing in the
        -- post-teleport sync window are silently rejected; counting them
        -- burned the step and stalled until the StepStall reset.
        if pendingFire then
            if stateFingerprint(state) ~= pendingFire.fingerprint then
                if pendingFire.kind == "Add" then
                    prog.add += 1
                elseif pendingFire.kind == "Chop" then
                    prog.chop += 1
                elseif pendingFire.kind == "Pour" then
                    prog.pour = true
                end
                lastAckAt = now
                pendingFire = nil
            elseif now - pendingFire.at >= 1.0 then
                pendingFire = nil -- timeout: refire same index below
            end
        end

        if not pendingFire and kind == "Add" then
            -- Same authoritative approach as Chop: state.Added records which
            -- items are already in the pot (item -> true), so a rejected or
            -- double-acked Add never desyncs which item we fire next.
            local items = stepItems(state, step)
            local added = (type(state.Added) == "table" and state.Added) or {}
            local nextItem = nil
            if next(added) ~= nil then
                for _, item in ipairs(items) do
                    if not added[item] then
                        nextItem = item
                        break
                    end
                end
            elseif prog.add <= #items then
                nextItem = items[prog.add]
            end
            if nextItem then
                CookAction:FireServer("Add", nextItem)
                pendingFire = {kind = "Add", fingerprint = stateFingerprint(state), at = now}
                lastActionAt = now
                return true
            end
        elseif not pendingFire and kind == "Chop" then
            -- Drive Chop directly from server state.Chops (authoritative per
            -- item tap counts). Counting our own fires drifted whenever a tap
            -- was rejected/double-acked, so Stage 3:1 (Garlic/Onion/Ginger,
            -- 4 taps each) could ask for the wrong item and stall forever.
            local items = stepItems(state, step)
            local taps = (step and step.Taps) or state.Taps or 1
            local chops = (type(state.Chops) == "table" and state.Chops) or {}
            local nextItem = nil
            for _, item in ipairs(items) do
                if (tonumber(chops[item]) or 0) < taps then
                    nextItem = item
                    break
                end
            end
            if nextItem then
                CookAction:FireServer("Chop", nextItem)
                pendingFire = {kind = "Chop", fingerprint = stateFingerprint(state), at = now}
                lastActionAt = now
                return true
            end
        elseif kind == "Heat" then
            local level = (step and step.Level) or state.Level or 0
            local curHeat = tonumber(state.Heat)
            if prog.heat ~= level or (curHeat ~= nil and curHeat ~= level and now - (prog.heatAt or 0) > 0.5) then
                prog.heat = level
                prog.heatAt = now
                CookAction:FireServer("Heat", level)
                lastActionAt = now
                return true
            end
        elseif kind == "Stir" then
            local needed = (step and step.Amount) or state.Amount or 1
            -- Server StirCount is per-step and authoritative; resync instead
            -- of counting our own fires (rejected fires must not dead-end).
            prog.stir = math.max(0, tonumber(state.StirCount) or prog.stir or 0)
            if prog.stir < needed and now >= stirAt then
                stirAt = now + CONFIG.ManualCook.StirGap
                CookAction:FireServer("Stir")
                lastActionAt = now
                return true
            end
        elseif kind == "Cook" then
            local minHeat = (step and step.MinHeat) or state.MinHeat or 2

            local exactHeat = CONFIG.ManualCook.CookExactHeat ~= false
            local curHeat = tonumber(state.Heat)
            local heatMismatch = curHeat ~= nil and (curHeat < minHeat or (exactHeat and curHeat ~= minHeat))
            if prog.heat ~= minHeat or (heatMismatch and now - (prog.heatAt or 0) > 2.5) then
                prog.heat = minHeat
                prog.heatAt = now
                CookAction:FireServer("Heat", minHeat)
                lastActionAt = now
                return true
            end
            if state.NoStir ~= true and now >= stirAt then
                stirAt = now + CONFIG.ManualCook.CookStirGap
                CookAction:FireServer("Stir")
                lastActionAt = now
                return true
            end
        elseif not pendingFire and kind == "Pour" then
            if not prog.pour then
                CookAction:FireServer("Pour")
                pendingFire = {kind = "Pour", fingerprint = stateFingerprint(state), at = now}
                lastActionAt = now
                return true
            end
        end

        local stallRef = (kind == "Add" or kind == "Chop" or kind == "Pour") and lastAckAt or lastActionAt
        if now - stepAt > CONFIG.ManualCook.StepStall and now - stallRef > 2.5 then
            if kind == "Add" or kind == "Chop" then
                -- e.g. Add Kanin with rice stock out: abort cleanly so the main
                -- loop cooks rice / restarts instead of looping this step forever.
                stallAbort = "stalled at " .. kind .. " step (" .. tostring(state.Stage) .. ":" .. tostring(state.StageStep) .. " " .. tostring(state.Text or (step and step.Text) or "") .. ")"
            else
                stepAt = now
                stepProg = {add = 1, chop = 1, stir = 0, heat = nil, heatAt = 0, pour = false}
                stirAt = 0
                pendingFire = nil
                lastAckAt = now
            end
        end
        return false
    end

    -- After any trip away from the stove (park/interleave/teleport back):
    -- clear the pending ack so the current step re-fires at the stove, and
    -- restart stall timers. Prog counters are ack-paced now (only advance
    -- on server state change), so they stay truthful across trips; stir
    -- resyncs from the server's per-step StirCount.
    local function refreshStepAfterTrip()
        local now = os.clock()
        stepAt = now
        lastActionAt = now
        lastAckAt = now
        pendingFire = nil
        if stepProg and type(sessionState) == "table" then
            stepProg.stir = math.max(0, tonumber(sessionState.StirCount) or stepProg.stir or 0)
        end
    end

    local function startSession(key)
        sessionState = nil
        sessionEnded = nil
        stepKey = nil
        stepProg = nil
        stallAbort = nil
        sessionOpen = false
        pcall(function()
            CookAction:FireServer("Discard")
        end)
        task.wait(0.4)
        local ok, started, reason = pcall(function()
            return CookStart:InvokeServer(key)
        end)
        if not ok then
            return false, tostring(started)
        end
        if started ~= true then
            return false, tostring(reason or started)
        end
        sessionOpen = true
        return true
    end

    local counterTurn, counterDishPrompt, promptReach, standAndWaitShown, tryGiveSoftdrink, heldSoftdrinkAccessory, sinkHasDishes
    local bussTurn, findDirtyPrompt, heldDirtyAccessory
    local cookKaninLoop, lockRiceCamera, unlockRiceCamera

    local function runSession(run, key)
        local MC = CONFIG.ManualCook
        local budget = MC.MaxSessionSeconds
        local recipe = CookCfg and CookCfg.Recipes[key]
        if recipe and type(recipe.Stages) == "table" then
            local seconds = 15
            for _, stage in ipairs(recipe.Stages) do
                for _, step in ipairs(stage.Steps or {}) do
                    seconds += (tonumber(step.Seconds) or 0) + 1.5
                end
            end
            if MC.CookExactHeat ~= false then seconds = 15 + (seconds - 15) * 1.6 end
            budget = math.max(budget, seconds)
        end
        local started, why = startSession(key)
        if not started then
            return false, why
        end
        local deadline = os.clock() + budget

        local function panStirBusy()
            local st = sessionState
            if type(st) ~= "table" or st.NoStir == true then return false end
            local s = stepOf(st)
            local kind = st.Kind or (s and s.Kind)
            return kind == "Cook" or kind == "Stir"
        end
        local function panBusy()
            -- Busy = the pan needs attention now. Serve/buss/rice interleaves and
            -- movement yields must not park a hot pan: burn builds after a grace
            -- window by heat level (game Burn config: grace 10/7/4s at heat 1/2/3,
            -- then scorch 3/6/11 per sec, x1.6 dry). Old gate only covered Cook
            -- steps, so hot Stir/Add steps could sit unattended for 10-40s.
            local st = sessionState
            if type(st) ~= "table" then return false end
            local s = stepOf(st)
            local kind = st.Kind or (s and s.Kind)
            if st.NoStir == true then
                return (tonumber(st.Heat) or 0) > 0 and kind ~= "Pour"
            end
            if kind == "Cook" or kind == "Stir" then
                return true
            end
            return (tonumber(st.Heat) or 0) > 0
        end
        local lastGuard = 0
        local lastRiceTry = -45
        local stallKey, stallTries = nil, 0
        while cooksActive(run) and sessionOpen do
            -- Only an active admin event (rain / goblin / gift) may pull the
            -- movement lock away mid-session. Previously we ALSO yielded to
            -- trident waiters and the washer at "pan-safe" moments: during
            -- MenuLugaw Stage 3 Chop (heat 0) that ping-ponged release ->
            -- reacquire every ~8s, starving cookTick so no Chop fires ever
            -- landed and the server discarded the idle session. Those lower-
            -- priority features now simply wait between sessions.
            local yieldUrgent = stats.movementYield.shouldYield("manualcook", -1)
            if yieldUrgent then
                local heatNow = type(sessionState) == "table" and tonumber(sessionState.Heat) or 0
                local parkCap = heatNow >= 3 and 4 or heatNow == 2 and 7 or 10
                releaseMovement("manualcook", 1.5)
                local pauseStarted = os.clock()
                setCookStatus(run, "stepped aside for event; keeping the pan")
                while cooksActive(run) and sessionOpen and os.clock() - pauseStarted < parkCap do
                    local dt = task.wait(0.1)
                    deadline += dt -- trip time does not eat the cooking budget
                    if stats.eventLock.Blocks("manualcook") == nil and movementOwner == nil then
                        break
                    end
                end
            end

            -- Never leave the session running without the movement lock, and
            -- never abandon a live session just because reacquire failed once:
            -- keep waiting (budget frozen) until we can return to the stove or
            -- the server itself ends the session. Old "return false, yielded"
            -- made cookLoop call startSession -> Discard -> restart at LagaItlog.
            if movementOwner ~= "manualcook" then
                local beforeWait = os.clock()
                local got = acquireMovement("manualcook", MC.MovementTimeout)
                deadline += os.clock() - beforeWait
                if not got then
                    if sessionOpen then
                        setCookStatus(run, "waiting to return to the pan")
                    end
                    task.wait(0.1)
                    continue
                end
                equipCookTool()
                goToStove()
                refreshStepAfterTrip()
                setCookStatus(run, "cooking " .. key)
            end

            if os.clock() >= deadline then
                break
            end
            if stepKey ~= stallKey then
                stallKey = stepKey
                stallTries = 0
            end
            local acted = cookTick()
            if stallAbort then
                local why = stallAbort
                stallAbort = nil
                stallTries += 1
                if stallTries <= 12 and sessionOpen then
                    -- Transient stall (trip away, rejected actions): re-fire
                    -- the step instead of discarding the whole dish.
                    log("Manual cook: retrying stalled step (" .. why .. ")")
                    equipCookTool()
                    goToStove()
                    refreshStepAfterTrip()
                    deadline += 0.5 -- retry time does not eat the cooking budget
                else
                    pcall(function()
                        CookAction:FireServer("Discard")
                    end)
                    sessionOpen = false
                    return false, why
                end
            end

            if os.clock() - lastGuard >= 1.0 then
                lastGuard = os.clock()
                if not heldCookTool() then
                    equipCookTool()
                end
                local slot = stoveSlot()
                local _, _, root = getCharacterParts()
                local spawnPart = slot and (slot:FindFirstChild("Spawn") or slot:FindFirstChild("PromptPart"))
                if root and spawnPart and (root.Position - spawnPart.Position).Magnitude > 12 then
                    goToStove()
                    refreshStepAfterTrip()
                end

                if sessionOpen and not panBusy() and (counterDishPrompt() or heldSoftdrinkAccessory()) then
                    local tripStarted = os.clock()
                    if heldSoftdrinkAccessory() then
                        pcall(tryGiveSoftdrink, run)
                    end
                    if counterDishPrompt() and CONFIG.ManualCook.Scoop then
                        local yOk, yDone = pcall(counterTurn, run)
                        if not yOk then
                            warn("[KarinderyaWorkers] cook interleave error: " .. tostring(yDone))
                        end
                    end
                    equipCookTool()
                    goToStove()
                    refreshStepAfterTrip()
                    deadline += os.clock() - tripStarted
                end

                if sessionOpen and not panBusy() and (heldDirtyAccessory() or (CONFIG.ManualCook.Bussing and findDirtyPrompt())) then
                    local tripStarted = os.clock()
                    setCookStatus(run, "bussing dirty dishes")
                    for _ = 1, 2 do
                        local bOk, bDone = pcall(bussTurn, run)
                        if not bOk then
                            warn("[KarinderyaWorkers] buss interleave error: " .. tostring(bDone))
                            break
                        end
                        if not bDone then
                            break
                        end
                    end
                    equipCookTool()
                    goToStove()
                    refreshStepAfterTrip()
                    deadline += os.clock() - tripStarted
                    setCookStatus(run, "cooking " .. key)
                end

                if sessionOpen and not panStirBusy() and (((type(sessionState) == "table" and tonumber(sessionState.Heat)) or 0) <= 1) and key == "MenuSilog" and not riceCooking()
                    and (kaninStock() < (MC.RiceBelow or 20) or (riceCooker() and riceCooker().Enabled))
                    and os.clock() - lastRiceTry >= 45 then
                    local ricePrompt = riceCooker()
                    if ricePrompt and ricePrompt.Enabled then
                        local tripStarted = os.clock()
                        setCookStatus(run, "cooking rice during silog")
                        lockRiceCamera(ricePrompt)
                        local yOk, yDone, yWhy = pcall(cookKaninLoop, run, ricePrompt, MC, 25)
                        unlockRiceCamera()
                        if not yOk then
                            warn("[KarinderyaWorkers] rice-during-silog error: " .. tostring(yDone))
                            lastRiceTry = os.clock()
                        elseif yDone == false and yWhy == "yielded" then
                            lastRiceTry = os.clock() - 40
                        else
                            if yDone == false then
                                log("Manual cook: rice during silog did not start (" .. tostring(yWhy) .. "), resuming pan")
                            end
                            lastRiceTry = os.clock()
                        end
                        equipCookTool()
                        goToStove()
                        refreshStepAfterTrip()
                        deadline += os.clock() - tripStarted
                        setCookStatus(run, "cooking " .. key)
                    end
                end
            end
            task.wait(acted and MC.ActionGap or 0.1)
        end
        if sessionOpen then
            pcall(function()
                CookAction:FireServer("Discard")
            end)
            task.wait(0.5)
            sessionOpen = false
            return false, "session timeout"
        end
        return true, sessionEnded
    end

    local function hasCarriedPot()
        local character = LocalPlayer.Character
        return character ~= nil and character:FindFirstChild("CarriedKaldero") ~= nil
    end

    local function tryPutDown(prompt, point)
        if not prompt.Enabled then
            return false
        end
        if not placeGrounded(point) then
            return false
        end
        local hold = tonumber(prompt.HoldDuration) or 0.3
        pcall(function()
            prompt:InputHoldBegin()
        end)
        task.wait(math.max(0.1, hold) + 0.15)
        pcall(function()
            prompt:InputHoldEnd()
        end)
        task.wait(0.4)
        return not hasCarriedPot()
    end

    local function putDownPot(run)
        local MC = CONFIG.ManualCook
        local deadline = os.clock() + MC.CarryTimeout
        while cooksActive(run) and os.clock() < deadline do
            if not hasCarriedPot() then
                return true
            end
            local display = manualDisplay()
            local holder = display and display:FindFirstChild("Kaldero")
            local prompt = holder and holder:FindFirstChild("PutDownPrompt")
            local marker = holder and (holder:FindFirstChild("KalderoMarker") or holder)
            if not (prompt and marker) then
                return false, "no display"
            end
            for _, offset in ipairs({
                Vector3.new(3, 1, 0), Vector3.new(-3, 1, 0),
                Vector3.new(0, 1, 3), Vector3.new(0, 1, -3),
            }) do
                if tryPutDown(prompt, marker.Position + offset) then
                    return true
                end
                if not hasCarriedPot() then
                    return true
                end
            end

            if standNearPart(marker, 3) then
                local hold = tonumber(prompt.HoldDuration) or 0.3
                pcall(function()
                    prompt:InputHoldBegin()
                end)
                task.wait(math.max(0.1, hold) + 0.15)
                pcall(function()
                    prompt:InputHoldEnd()
                end)
                task.wait(0.4)
                if not hasCarriedPot() then
                    return true
                end
            end
            task.wait(0.3)
        end
        return false, "carry timeout"
    end

    local standAtPoint, promptWorldPosition

    local riceSavedCamera = nil
    local riceCamLastPose = nil

    function lockRiceCamera(prompt)
        local camera = Workspace.CurrentCamera
        local point = promptWorldPosition(prompt)
        if not camera or not point then
            return false
        end
        local RC = CONFIG.ManualCook.RiceCamera
        if type(RC) == "table" and RC.Enabled == false then
            return false
        end
        local back = (type(RC) == "table" and RC.Back) or 6.5
        local height = (type(RC) == "table" and RC.Height) or 4.0
        local cf = nil
        local _, _, root = getCharacterParts()
        if root then
            local flat = Vector3.new(point.X - root.Position.X, 0, point.Z - root.Position.Z)
            local dir = flat.Magnitude > 0.1 and flat.Unit or root.CFrame.LookVector
            dir = Vector3.new(dir.X, 0, dir.Z)
            if dir.Magnitude < 0.1 then
                dir = Vector3.new(0, 0, -1)
            end
            local from = root.Position - dir * back + Vector3.new(0, height, 0)
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            local ignore = {}
            if LocalPlayer.Character then
                ignore[#ignore + 1] = LocalPlayer.Character
            end
            local npcs = Workspace:FindFirstChild("ClientNPCs")
            if npcs then
                ignore[#ignore + 1] = npcs
            end
            params.FilterDescendantsInstances = ignore
            local origin = root.Position + Vector3.new(0, 2, 0)
            local offset = from - origin
            if offset.Magnitude > 0.1 then
                local hit = Workspace:Raycast(origin, offset + offset.Unit * 0.6, params)
                if hit then
                    from = origin + offset.Unit * math.max(1.5, (hit.Position - origin).Magnitude - 0.6)
                end
            end
            cf = CFrame.lookAt(from, point + Vector3.new(0, 0.5, 0))
        else
            cf = CFrame.lookAt(point + Vector3.new(0, 4, 8), point)
        end
        local fresh = false
        if not riceSavedCamera then
            riceSavedCamera = {type = camera.CameraType == Enum.CameraType.Scriptable and Enum.CameraType.Custom or camera.CameraType, cframe = camera.CFrame}
            fresh = true
        end
        if not riceCamLastPose or (cf.Position - riceCamLastPose.Position).Magnitude > 0.5 then
            fresh = true
        end
        riceCamLastPose = cf
        camera.CameraType = Enum.CameraType.Scriptable
        camera.CFrame = cf
        return fresh
    end

    function unlockRiceCamera()
        local saved = riceSavedCamera
        riceSavedCamera = nil
        riceCamLastPose = nil
        local camera = Workspace.CurrentCamera
        if saved and camera then
            camera.CFrame = saved.cframe
            camera.CameraType = saved.type
        end
    end

    function cookKaninLoop(run, prompt, MC, maxSeconds)
        local deadline = os.clock() + MC.RiceSeconds + 90
        if maxSeconds then
            deadline = math.min(deadline, os.clock() + maxSeconds)
        end
        local lastPress = 0
        local lastStageSeen = nil
        local pressesSinceChange = 0
        while cooksActive(run) and os.clock() < deadline do
            -- rice has no pan to burn: yield to washer/runaway catch freely
            if stats.movementYield.shouldYield("manualcook", 2) then
                return false, "yielded"
            end
            local display = manualDisplay()
            local pot = display and display:FindFirstChild("RicePot")
            local stage = pot and pot:GetAttribute("CookerStage")
            if stage ~= lastStageSeen then
                lastStageSeen = stage
                pressesSinceChange = 0
            end
            if stage == nil and kaninStock() > 0 then
                return true
            end
            if stage == "Cooking" then

                return true, "cooking"
            elseif prompt.Enabled and os.clock() - lastPress >= 0.6 then

                local point = promptWorldPosition(prompt)
                standAndWaitShown(prompt, 0.5)
                if pressesSinceChange >= 2 then
                    standAtPoint(point, true, promptReach(prompt))
                end
                local _, _, rootNow = getCharacterParts()
                if rootNow and point then
                    rootNow.CFrame = CFrame.lookAt(rootNow.Position, Vector3.new(point.X, rootNow.Position.Y, point.Z))
                    rootNow.AssemblyLinearVelocity = Vector3.zero
                    rootNow.AssemblyAngularVelocity = Vector3.zero
                end
                if lockRiceCamera(prompt) then

                    local RC = CONFIG.ManualCook.RiceCamera
                    task.wait((type(RC) == "table" and RC.Settle) or 0.25)
                end
                pcall(function()
                    prompt:InputHoldBegin()
                end)
                task.wait(math.max(0.2, tonumber(prompt.HoldDuration) or 0) + 0.35)
                pcall(function()
                    prompt:InputHoldEnd()
                end)
                pressesSinceChange += 1
                lastPress = os.clock()
                task.wait(0.4)
            else
                task.wait(0.4)
            end
        end
        if kaninStock() > 0 then
            return true
        end
        return false, "rice timeout"
    end

    local function cookKanin(run)
        local MC = CONFIG.ManualCook
        local prompt = riceCooker()
        if not prompt then
            return false, "no rice cooker"
        end
        lockRiceCamera(prompt)
        local ok, r1, r2 = pcall(cookKaninLoop, run, prompt, MC)
        unlockRiceCamera()
        if not ok then
            error(r1, 0)
        end
        if r1 == true and r2 == "cooking" then
            log("Rice cooker: the rice is cooking on its own, not waiting for it")
        end
        return r1, r2
    end

    local lastMealCooked = nil -- updated on every successful MenuSilog/MenuLugaw cook; drives meal alternation in decidePlan

    local function cookTurn(run, plan)
        if plan == "Kanin" then
            local kaninBefore = kaninStock()
            local okKanin, kaninErr = cookKanin(run)
            if okKanin and (tostring(kaninErr) == "cooking" or kaninStock() > kaninBefore) then
                stats.manualcook.riceCooked += 1
                stats.manualcook.last = "Kanin"
            end
            return okKanin, kaninErr
        end
        if not equipCookTool() then
            return false, "no pan"
        end
        if not goToStove() then
            return false, "no stove"
        end
        local ok, result = runSession(run, plan)
        if not ok then
            return false, tostring(result)
        end

        if hasCarriedPot() or tostring(result) == "carry" then
            local waitUntil = os.clock() + 2.0
            while not hasCarriedPot() and os.clock() < waitUntil do
                task.wait(0.05)
            end
            if hasCarriedPot() then
                local done, carryErr = putDownPot(run)
                if not done then
                    return false, "carry: " .. tostring(carryErr)
                end
            end
        end
        stats.manualcook.cooked += 1
        stats.manualcook.last = plan
        if plan == "MenuSilog" or plan == "MenuLugaw" then
            lastMealCooked = plan
        end
        return true
    end

    local trayFullUntil = 0
    local waitingDish

    -- Stockpile mode: Auto cook (manual) is the ONLY manual feature active
    -- (serve dish / pickup dirty off, washer off). Then cooking never idles
    -- on the refill thresholds: it keeps cooking the lowest-stock menu to
    -- build up tray stock until the game itself refuses ("empty trays" ->
    -- trayFullUntil pause in the loop). With any of the others on, the
    -- normal threshold behavior below applies.
    local function stockpileOnly()
        return cookEnabled
            and CONFIG.ManualCook.Scoop ~= true
            and CONFIG.ManualCook.Bussing ~= true
            and not (api.Wash.IsRunning and api.Wash.IsRunning())
    end

    local function decidePlan()
        local MC = CONFIG.ManualCook
        if not okCookCfg then
            return nil
        end
        if os.clock() < trayFullUntil then
            return nil
        end
        if not MC.UseSilog then
            if stockpileOnly() or menuStock("MenuLugaw") < MC.RefillBelow then
                return "MenuLugaw"
            end
            return nil
        end
        local kanin = kaninStock()
        local silogStock = menuStock("MenuSilog")
        -- Auto cook rice: start a batch as soon as the cooker is available
        -- and no kanin is ready, instead of waiting for silog demand/stock.
        if MC.Rice == true and kanin == 0 and not riceCooking() then
            local ricePrompt = riceCooker()
            if ricePrompt and ricePrompt.Enabled then
                return "Kanin"
            end
        end
        if stockpileOnly() then
            local display = manualDisplay()
            local pot = display and display:FindFirstChild("RicePot")
            local stage = pot and pot:GetAttribute("CookerStage")
            if kanin < MC.KaninMin and stage ~= "Cooking" then
                return "Kanin"
            end
            if kanin < MC.KaninMin then
                return "MenuLugaw" -- rice is cooking; lugaw needs no kanin
            end
            -- Strict alternation Lugaw -> Silog -> Lugaw... (tracked on each
            -- successful cook in cookTurn). Stock comparison must NOT pick
            -- here: menuStock(MenuSilog) is the minimum across all its
            -- component dishes, so one component sitting at 0 made Silog
            -- win every comparison and Lugaw never cooked.
            if lastMealCooked == "MenuLugaw" then
                return "MenuSilog"
            end
            return "MenuLugaw"
        end
        if kanin < MC.KaninMin then

            local display = manualDisplay()
            local pot = display and display:FindFirstChild("RicePot")
            local stage = pot and pot:GetAttribute("CookerStage")
            local demand = silogStock < MC.RefillBelow
            if not demand then
                local plotNow = getPlot()
                local npcs = Workspace:FindFirstChild("ClientNPCs")
                if plotNow and npcs then
                    for _, model in ipairs(npcs:GetChildren()) do
                        if model:GetAttribute("NPCPlotName") == plotNow.Name then
                            local order = model:GetAttribute("Order")
                            if order == "HotSilog" or order == "BacSilog" or order == "BangSilog"
                                or order == "HungSilog" or order == "PorkSilog" then
                                demand = true
                                break
                            end
                        end
                    end
                end
            end

            if demand and stage ~= "Cooking" then
                return "Kanin"
            end
        end
        local lugawStockN = menuStock("MenuLugaw")
        local silogLow = silogStock < MC.RefillBelow and kanin >= MC.KaninMin
        local lugawLow = lugawStockN < MC.RefillBelow
        if silogLow and lugawLow then
            -- both meals low: alternate (silog-first alone could starve lugaw:
            -- silog stock is the min across components and may stay < RefillBelow)
            return lastMealCooked == "MenuLugaw" and "MenuSilog" or "MenuLugaw"
        end
        if silogLow then
            return "MenuSilog"
        end
        if lugawLow then
            return "MenuLugaw"
        end

        if not waitingDish() then
            local silogLow2 = silogStock < 10 and kanin >= MC.KaninMin
            local lugawLow2 = lugawStockN < 10
            if silogLow2 and lugawLow2 then
                return lastMealCooked == "MenuLugaw" and "MenuSilog" or "MenuLugaw"
            end
            if silogLow2 then
                return "MenuSilog"
            end
            if lugawLow2 then
                return "MenuLugaw"
            end
        end
        return nil
    end

    -- Standalone rice task (Auto cook rice toggle): cook as soon as the
    -- cooker is available and no kanin is ready. kanin==0 is the trigger
    -- because cookKaninLoop treats any tray kanin as done (no top-up press).
    local function ricePlan()
        local MC = CONFIG.ManualCook
        if MC.Rice ~= true then
            return nil
        end
        if os.clock() < trayFullUntil then
            return nil
        end
        if kaninStock() ~= 0 or riceCooking() then
            return nil
        end
        local prompt = riceCooker()
        if not (prompt and prompt.Enabled) then
            return nil
        end
        return "Kanin"
    end

    local ORDER_DISH = {
        LugawPlain = "Lugaw", LugawGoto = "Lugaw",
        HotSilog = "SilogHotdog", BacSilog = "SilogBacon",
        HungSilog = "SilogHungarian", BangSilog = "SilogBangus",
        PorkSilog = "SilogPorkchop",
    }
    local ORDER_FOR_DISH = {
        SilogHotdog = "HotSilog", SilogBacon = "BacSilog",
        SilogHungarian = "HungSilog", SilogBangus = "BangSilog",
        SilogPorkchop = "PorkSilog",
    }

    local FRONT_NEEDS = {
        LugawPlain = {"Lugaw"},
        LugawGoto = {"Lugaw", "LagaGoto", "LagaItlog"},
        HotSilog = {"Sinangag", "PritongItlog", "SilogHotdog", "Kanin"},
        BacSilog = {"Sinangag", "PritongItlog", "SilogBacon", "Kanin"},
        BangSilog = {"Sinangag", "PritongItlog", "SilogBangus", "Kanin"},
        HungSilog = {"Sinangag", "PritongItlog", "SilogHungarian", "Kanin"},
        PorkSilog = {"Sinangag", "PritongItlog", "SilogPorkchop", "Kanin"},
    }
    local scoopFailAt = {}
    local lastBussAt = 0
    local frontOrderCache = nil
    local frontCacheAt = 0
    local lastBussScanAt = 0
    local dirtyPromptCache = nil
    local lastPlateAttemptAt = 0
    local lastServePromptAt = 0
    local heldSinceAt = 0
    local cupSinceAt = 0

    local function heldFoodAccessory()
        local character = LocalPlayer.Character
        if not character then
            return nil
        end
        for _, child in ipairs(character:GetChildren()) do
            if child:IsA("Accessory") and child:GetAttribute("IsFood") then
                return child
            end
        end
        return nil
    end

    local function heldFoodCount()
        local character = LocalPlayer.Character
        local count = 0
        if character then
            for _, child in ipairs(character:GetChildren()) do
                if child:IsA("Accessory") and child:GetAttribute("IsFood") then
                    count += 1
                end
            end
        end
        return count
    end

    local function heldFoodCountFor(orderKey)
        local character = LocalPlayer.Character
        local count = 0
        if character then
            for _, child in ipairs(character:GetChildren()) do
                if child:IsA("Accessory") and child:GetAttribute("IsFood") and child:GetAttribute("OrderKey") == orderKey then
                    count += 1
                end
            end
        end
        return count
    end

    local diningRoots

    local function plateTargetId(child)
        local tidChild = child:FindFirstChild("TargetNPCId")
        if tidChild and tidChild.Value then
            return tostring(tidChild.Value)
        end
        local tid = child:GetAttribute("TargetNPCId")
        return tid and tostring(tid) or nil
    end

    local function plateIsDead(child)
        local tid = plateTargetId(child)
        if not tid then
            return false
        end
        local npcs = Workspace:FindFirstChild("ClientNPCs")
        if not npcs then
            return false
        end
        if not npcs:FindFirstChild(tid) then
            return true
        end
        local plot = getPlot()
        if plot then
            for _, root in ipairs(diningRoots(plot)) do
                for _, tableModel in ipairs(root:GetChildren()) do
                    if tableModel:GetAttribute("OccupiedBy1") == tid then
                        return tableModel:GetAttribute("FoodServed1") == true
                    end
                    if tableModel:GetAttribute("OccupiedBy2") == tid then
                        return tableModel:GetAttribute("FoodServed2") == true
                    end
                end
            end
        end
        return false
    end

    local function allHeldPlatesDead()
        local character = LocalPlayer.Character
        if not character then
            return false
        end
        local anyFood = false
        for _, child in ipairs(character:GetChildren()) do
            if child:IsA("Accessory") and child:GetAttribute("IsFood") then
                anyFood = true
                if not plateIsDead(child) then
                    return false
                end
            end
        end
        return anyFood
    end

    local highlightCache = {}
    local highlightCacheAt = 0
    local function highlightedDrinkers()
        if os.clock() - highlightCacheAt < 0.75 then
            return highlightCache
        end
        highlightCacheAt = os.clock()
        local fresh = {}
        local npcs = Workspace:FindFirstChild("ClientNPCs")
        if npcs then
            for _, model in ipairs(npcs:GetChildren()) do
                for _, child in ipairs(model:GetChildren()) do
                    if child:IsA("Highlight") then
                        fresh[model.Name] = true
                        break
                    end
                end
            end
        end
        highlightCache = fresh
        return highlightCache
    end

    local function heldTargetIds()
        local targets = {}
        local character = LocalPlayer.Character
        if character then
            for _, child in ipairs(character:GetChildren()) do
                if child:IsA("Accessory") and (child:GetAttribute("IsSoftdrink") or child:GetAttribute("IsFood")) then
                    if not (child:GetAttribute("IsFood") and plateIsDead(child)) then
                        local tid = plateTargetId(child)
                        if tid then
                            targets[tid] = true
                        end
                    end
                end
            end
        end
        return targets
    end

    local function heldForHighlighted()
        local highlighted = highlightedDrinkers()
        if next(highlighted) == nil then
            return false
        end
        for tid in pairs(heldTargetIds()) do
            if highlighted[tid] then
                return true
            end
        end
        return false
    end

    local function plateBlocksCook()
        if heldFoodAccessory() then
            if allHeldPlatesDead() then
                return false
            end

            return not (os.clock() - heldSinceAt > 120 and os.clock() - lastServePromptAt > 120)
        end
        local characterNow = LocalPlayer.Character
        if characterNow then
            for _, child in ipairs(characterNow:GetChildren()) do
                if child:IsA("Accessory") and child:GetAttribute("IsSoftdrink") then

                    local limit = 45
                    local tid = child:GetAttribute("TargetNPCId")
                    if tid and highlightedDrinkers()[tostring(tid)] then
                        limit = 60
                    elseif tid then

                        local npcs2 = Workspace:FindFirstChild("ClientNPCs")
                        if npcs2 and npcs2:FindFirstChild(tostring(tid)) then
                            limit = 90
                        end
                    end
                    return os.clock() - cupSinceAt <= limit
                end
            end
        end
        return false
    end

    local function handBlockerName()
        local character = LocalPlayer.Character
        if not character then
            return "no character"
        end
        for _, child in ipairs(character:GetChildren()) do
            if child:IsA("Accessory") and (child:GetAttribute("IsSoftdrink") or child:GetAttribute("IsDirty") or child:GetAttribute("IsGarbage")) then
                return child.Name
            end
        end
        return nil
    end

    function heldSoftdrinkAccessory()
        local character = LocalPlayer.Character
        if not character then
            return nil
        end
        for _, child in ipairs(character:GetChildren()) do
            if child:IsA("Accessory") and child:GetAttribute("IsSoftdrink") then
                return child
            end
        end
        return nil
    end

    local function isScoopTool(tool)
        if not (tool and tool:IsA("Tool")) then
            return false
        end
        local scoopTools = CookCfg and CookCfg.Tools and CookCfg.Tools.Scoop
        for _, suffix in ipairs((scoopTools and scoopTools.Suffixes) or {"Spatula"}) do
            if hasSuffix(tool.Name, suffix) then
                return true
            end
        end
        return false
    end

    local function heldScoopTool()
        local character = LocalPlayer.Character
        if not character then
            return nil
        end
        for _, child in ipairs(character:GetChildren()) do
            if isScoopTool(child) then
                return child
            end
        end
        return nil
    end

    local function equipScoopTool()
        local held = heldScoopTool()
        if held then
            return held
        end
        local character, humanoid = getCharacterParts()
        local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
        if not (character and humanoid and backpack) then
            return nil
        end
        local function tryEquip()
            for _, child in ipairs(backpack:GetChildren()) do
                if isScoopTool(child) then
                    humanoid:EquipTool(child)
                    local waited = 0
                    while not heldScoopTool() and waited < 0.35 do
                        task.wait(0.05)
                        waited += 0.05
                    end
                    return heldScoopTool()
                end
            end
            return nil
        end
        local equipped = tryEquip()
        if equipped then
            return equipped
        end
        forceUnequipAll()
        local _, humanoidRetry = getCharacterParts()
        if humanoidRetry then
            humanoid = humanoidRetry
        end
        return tryEquip()
    end

    local function trayPartForDish(dish)
        local display = manualDisplay()
        if not display then
            return nil
        end
        for _, part in ipairs(display:GetChildren()) do
            if part:GetAttribute("TrayDish") == dish then
                return part
            end
        end
        return nil
    end

    local function scoopPromptOf(part)
        local displayFood = part and part:FindFirstChild("DisplayFood")
        local food = displayFood and displayFood:FindFirstChild("Food")
        return food and food:FindFirstChild("ScoopPrompt")
    end

    function promptWorldPosition(prompt)
        local parent = prompt and prompt.Parent
        if parent and parent:IsA("BasePart") then
            return parent.Position
        elseif parent and parent:IsA("Attachment") then
            return parent.WorldPosition
        elseif parent and parent:IsA("Model") then
            return parent:GetPivot().Position
        end
        return nil
    end

    function standAtPoint(point, loose, reachMax)
        if not point then
            return false
        end
        local character, humanoid, root = getCharacterParts()
        if not (character and humanoid and root) then
            return false
        end
        if (root.Position - point).Magnitude < (reachMax or 3.4) then
            return true
        end
        local rootHeight = humanoid.HipHeight + root.Size.Y / 2
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {character}
        local function floorSpotAt(probe)
            local originY = loose and (point.Y + 12) or (point.Y + 3)
            local down = Workspace:Raycast(Vector3.new(probe.X, originY, probe.Z), Vector3.new(0, loose and -25 or -13, 0), params)

            if down and down.Position.Y > point.Y - 1.0 then
                local under = Workspace:Raycast(Vector3.new(probe.X, down.Position.Y - 0.5, probe.Z), Vector3.new(0, loose and -25 or -13, 0), params)
                if under and under.Normal.Y > 0.6 and (down.Position.Y - under.Position.Y) <= 4.5 then
                    down = under
                end
            end
            local maxFloorY = loose and (point.Y + 10) or (point.Y + 1.5)
            if not (down and down.Normal.Y > 0.6 and down.Position.Y <= maxFloorY and down.Position.Y >= point.Y - 10) then
                return nil
            end
            local up = Workspace:Raycast(Vector3.new(probe.X, down.Position.Y + 1.5, probe.Z), Vector3.new(0, 6, 0), params)
            if up then
                return nil
            end
            return Vector3.new(probe.X, down.Position.Y + rootHeight, probe.Z)
        end

        local chosen = nil
        for i = 0, 7 do
            local angle = i / 8 * math.pi * 2
            local probe = point + Vector3.new(math.cos(angle), 0, math.sin(angle)) * 3.2
            chosen = floorSpotAt(probe)
            if chosen then
                break
            end
        end
        if not chosen then
            local dir = Vector3.new(root.Position.X - point.X, 0, root.Position.Z - point.Z)
            if dir.Magnitude > 0.1 then
                chosen = floorSpotAt(point + dir.Unit * 3)
            end
        end
        if not chosen then
            return false
        end
        placeKeepingRotation(root, chosen)
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        task.wait(CONFIG.Kitchen.SettleTime + stats.syncGuard.Extra() + rng:NextNumber() * 0.05)
        return true
    end

    local function firePrompt(prompt)
        if not prompt then
            return false
        end
        local ok = pcall(function()
            fireproximityprompt(prompt)
        end)
        if not ok then
            pcall(function()
                prompt:InputHoldBegin()
            end)
            task.wait(math.max(0.15, tonumber(prompt.HoldDuration) or 0) + 0.25)
            pcall(function()
                prompt:InputHoldEnd()
            end)
        end
        task.wait(0.03 + rng:NextNumber() * 0.03)
        return true
    end

    local function fireHoldPrompt(prompt)
        if not prompt then
            return false
        end
        local hold = tonumber(prompt.HoldDuration) or 0
        pcall(function()
            prompt:InputHoldBegin()
        end)
        task.wait(math.min(2, hold + 0.35))
        pcall(function()
            prompt:InputHoldEnd()
        end)
        task.wait(0.3)
        return true
    end

    local diningCache = nil
    function diningRoots(plot)
        if diningCache then
            return diningCache
        end
        local roots = {}
        for _, descendant in ipairs(plot:GetDescendants()) do
            if string.match(descendant.Name, "^DiningPlot") then
                roots[#roots + 1] = descendant
            end
        end
        if #roots == 0 then
            roots[1] = plot
        end
        diningCache = roots
        return roots
    end

    function promptReach(prompt)
        local maxDist = prompt and tonumber(prompt.MaxActivationDistance)
        if not maxDist then
            return nil
        end
        return math.max(maxDist - 1.5, 3.4)
    end

    function standAndWaitShown(prompt, timeout)
        if not prompt then
            return false, false
        end
        local shown = false
        local conn = game:GetService("ProximityPromptService").PromptShown:Connect(function(p)
            if p == prompt then
                shown = true
            end
        end)
        local point = promptWorldPosition(prompt)
        local reach = promptReach(prompt)
        local _, _, rootNow = getCharacterParts()
        local inReach = reach ~= nil and rootNow ~= nil and point ~= nil and (rootNow.Position - point).Magnitude <= reach
        local stood = true
        if not inReach then
            stood = standAtPoint(point, nil, reach)
            if not stood then
                stood = standAtPoint(point, true, reach)
            end
        end
        local t = 0
        local waitMax = inReach and 0.15 or (timeout or 0.5)
        while not shown and t < waitMax do
            task.wait(0.02)
            t += 0.02
        end
        conn:Disconnect()
        return shown, stood
    end

    function tryGiveSoftdrink(run)
        if os.clock() < (scoopFailAt["GiveAny"] or 0) then
            return false
        end
        local disposeStartedAt = os.clock()
        if not heldSoftdrinkAccessory() then
            return true
        end

        local flavors, seenFlavors = {}, {}
        local heldTargets = {}
        local heldSoftCount = 0
        local characterNow = LocalPlayer.Character
        if characterNow then
            for _, d in ipairs(characterNow:GetChildren()) do
                if d:IsA("Accessory") and d:GetAttribute("IsSoftdrink") then
                    heldSoftCount += 1
                    local flavor = d:GetAttribute("Flavor") or string.match(d.Name, "^Softdrink_(.+)$")
                    if flavor and not seenFlavors[flavor] then
                        seenFlavors[flavor] = true
                        flavors[#flavors + 1] = flavor
                    end
                    local targetId = d:GetAttribute("TargetNPCId")
                    if targetId then
                        heldTargets[tostring(targetId)] = flavor
                    end
                end
            end
        end
        local trayFull = heldSoftCount >= 5
        local pendingCounts = {}
        for _, pendingFlavor in pairs(softOrders or {}) do
            pendingCounts[pendingFlavor] = (pendingCounts[pendingFlavor] or 0) + 1
        end
        local function countHeldCups()
            local n = 0
            local chCount = LocalPlayer.Character
            if chCount then
                for _, d in ipairs(chCount:GetChildren()) do
                    if d:IsA("Accessory") and d:GetAttribute("IsSoftdrink") then
                        n += 1
                    end
                end
            end
            return n
        end

        if not heldSoftdrinkAccessory() then
            return true
        end

        local plot = getPlot()
        if not plot then
            return false
        end
        local prompts = {}
        for _, root in ipairs(diningRoots(plot)) do
            for _, descendant in ipairs(root:GetDescendants()) do
                if descendant:IsA("ProximityPrompt") and (descendant.Enabled or heldFoodAccessory() or os.clock() - cupSinceAt > 12)
                    and descendant:GetAttribute("TableAction") == "GiveSoftdrink" then
                    local flavorMatch = false
                    local promptFlavor = string.match(tostring(descendant.ActionText or ""), "^Give%s+(.+)$")
                    if promptFlavor then
                        promptFlavor = string.gsub(promptFlavor, "%s+$", "")
                        for _, heldFlavor in ipairs(flavors) do
                            if heldFlavor == promptFlavor then
                                flavorMatch = true
                                break
                            end
                        end
                    end
                    local targetMatch = false
                    if next(heldTargets) ~= nil then
                        local ancestor = descendant.Parent
                        for _ = 1, 6 do
                            if not ancestor then
                                break
                            end
                            local okAttrs, attrs = pcall(function()
                                return ancestor:GetAttributes()
                            end)
                            if okAttrs and type(attrs) == "table" then
                                for _, attrValue in pairs(attrs) do
                                    if heldTargets[tostring(attrValue)] then
                                        targetMatch = true
                                        break
                                    end
                                end
                            end
                            if targetMatch then
                                break
                            end
                            ancestor = ancestor.Parent
                        end
                    end
                    if targetMatch or flavorMatch then
                        prompts[#prompts + 1] = {
                            prompt = descendant,
                            score = (targetMatch and 2 or 0) + (flavorMatch and 1 or 0),
                        }
                    end
                end
            end
        end
        table.sort(prompts, function(a, b)
            return a.score > b.score
        end)

        local targetOnly = #prompts > 0 and prompts[1].score >= 2
        local firedPrompts = 0
        local remaining = {}
        for _, entry in ipairs(prompts) do
            if not targetOnly or entry.score >= 2 then
                remaining[#remaining + 1] = entry
            end
        end
        while #remaining > 0 do
            if not cooksActive(run) or not heldSoftdrinkAccessory() then
                break
            end
            if firedPrompts >= math.max(heldSoftCount, 1) or os.clock() - disposeStartedAt > (trayFull and 14 or 10) then
                break
            end
            -- nearest first within the best score tier, from current position
            local _, _, rootNow = getCharacterParts()
            local bestScore = -1
            for _, entry in ipairs(remaining) do
                if entry.score > bestScore then
                    bestScore = entry.score
                end
            end
            local bestIdx, bestDist = 1, math.huge
            for idx, entry in ipairs(remaining) do
                if entry.score == bestScore then
                    local pos = promptWorldPosition(entry.prompt)
                    local dist = (rootNow and pos) and (rootNow.Position - pos).Magnitude or math.huge
                    if dist < bestDist then
                        bestDist = dist
                        bestIdx = idx
                    end
                end
            end
            local entry = table.remove(remaining, bestIdx)
            local prompt = entry.prompt
            if not prompt.Enabled then
                continue
            end
            firedPrompts += 1
            local promptPos = promptWorldPosition(prompt)
            local cupsBefore = countHeldCups()
            standAndWaitShown(prompt, 0.5)
            firePrompt(prompt)

            local pollT = 0
            while countHeldCups() >= cupsBefore and pollT < 0.35 and cooksActive(run) do
                task.wait(0.05)
                pollT += 0.05
            end
            if countHeldCups() >= cupsBefore and prompt.Enabled then

                standAtPoint(promptPos, true, promptReach(prompt))
                fireHoldPrompt(prompt)
            end
        end

        if heldSoftdrinkAccessory() and not trayFull and not heldFoodAccessory() then
            for _, flavor in ipairs(flavors) do
                if not heldSoftdrinkAccessory() or not cooksActive(run) then
                    break
                end
                if os.clock() - disposeStartedAt > 12 then
                    break
                end
                local want = pendingCounts[flavor] or 0
                if want <= 0 then
                    continue
                end
                if os.clock() < (scoopFailAt["Give:" .. flavor] or 0) then
                    continue
                end
                scoopFailAt["Give:" .. flavor] = os.clock() + 8
                local replied, succeeded = false, false
                task.spawn(function()
                    local okCall, successCall = pcall(function()
                        return GiveSoftdrink:InvokeServer(flavor)
                    end)
                    succeeded = okCall and successCall == true
                    replied = true
                end)
                local waited = 0
                while not replied and waited < 0.75 and cooksActive(run) do
                    task.wait(0.05)
                    waited += 0.05
                end
                task.wait(0.1)
                if replied and not succeeded then
                    break
                end
            end
        end
        local cleared = heldSoftdrinkAccessory() == nil
        if not cleared then
            local nowCount = 0
            local chEnd = LocalPlayer.Character
            if chEnd then
                for _, d in ipairs(chEnd:GetChildren()) do
                    if d:IsA("Accessory") and d:GetAttribute("IsSoftdrink") then
                        nowCount += 1
                    end
                end
            end
            if nowCount >= heldSoftCount then
                scoopFailAt["GiveAny"] = os.clock() + 4
            end

        end
        return cleared
    end

    local function serveHeldPlateInner(run)
        local plot = getPlot()
        if not plot then
            return false, 0
        end
        if allHeldPlatesDead() then
            return false, 0
        end
        local tried = {}
        local found = 0
        for _ = 1, math.min(24, math.max(2, heldFoodCount() + 1)) do
            if not cooksActive(run) or not heldFoodAccessory() then
                break
            end
            local prompts = {}
            for _, root in ipairs(diningRoots(plot)) do
                for _, descendant in ipairs(root:GetDescendants()) do
                    if descendant:IsA("ProximityPrompt") and (descendant.Enabled or heldSoftdrinkAccessory())
                        and descendant:GetAttribute("TableAction") == "Serve" then
                        prompts[#prompts + 1] = descendant
                    end
                end
            end
            if #prompts == 0 then
                break
            end

            local heldKeys = {}
            local chNow = LocalPlayer.Character
            if chNow then
                for _, child in ipairs(chNow:GetChildren()) do
                    if child:IsA("Accessory") and child:GetAttribute("IsFood") and not plateIsDead(child) then
                        heldKeys[tostring(child:GetAttribute("OrderKey"))] = true
                    end
                end
            end
            local npcsFolder = Workspace:FindFirstChild("ClientNPCs")
            local heldTargets = heldTargetIds()
            local highlighted = highlightedDrinkers()
            local function promptScore(prompt)
                local seat = prompt.Parent and string.match(prompt.Parent.Name, "^Serve(%d+)$")
                local seatNpcId = nil
                if seat then
                    local ancestor = prompt.Parent
                    for _ = 1, 6 do
                        if not ancestor then
                            break
                        end
                        local occId = ancestor:GetAttribute("OccupiedBy" .. seat)
                        if occId then
                            seatNpcId = tostring(occId)
                            break
                        end
                        ancestor = ancestor.Parent
                    end
                end

                if seatNpcId and heldTargets[seatNpcId] then
                    return highlighted[seatNpcId] and 4 or 3
                end
                local want = string.match(tostring(prompt.ActionText or ""), "^Serve%s+(.+)$")
                if want then
                    want = string.gsub(want, "%s+$", "")
                    if heldKeys[want] then
                        return 2
                    end
                end
                if seatNpcId and npcsFolder then
                    local npc = npcsFolder:FindFirstChild(seatNpcId)
                    if npc and heldKeys[tostring(npc:GetAttribute("Order"))] then
                        return 1
                    end
                end
                return 0
            end
            local matched = {}
            for _, prompt in ipairs(prompts) do
                local score = promptScore(prompt)
                if score > 0 then
                    matched[#matched + 1] = { prompt = prompt, score = score }
                end
            end
            table.sort(matched, function(a, b)
                return a.score > b.score
            end)
            local remaining = {}
            if #matched > 0 then
                for _, entry in ipairs(matched) do
                    remaining[#remaining + 1] = entry
                end
            else
                for _, prompt in ipairs(prompts) do
                    remaining[#remaining + 1] = {prompt = prompt, score = 0}
                end
            end
            found += #remaining
            while #remaining > 0 do
                if not cooksActive(run) or not heldFoodAccessory() then
                    break
                end
                -- Nearest first within the best score tier, recomputed after
                -- every hop (score-only order teleported floor-to-floor).
                local _, _, rootNow = getCharacterParts()
                local bestScore = -1
                for _, entry in ipairs(remaining) do
                    if entry.score > bestScore then
                        bestScore = entry.score
                    end
                end
                local bestIdx, bestDist = 1, math.huge
                for idx, entry in ipairs(remaining) do
                    if entry.score == bestScore then
                        local pos = promptWorldPosition(entry.prompt)
                        local dist = (rootNow and pos) and (rootNow.Position - pos).Magnitude or math.huge
                        if dist < bestDist then
                            bestDist = dist
                            bestIdx = idx
                        end
                    end
                end
                local prompt = table.remove(remaining, bestIdx).prompt
                tried[prompt] = true
                local beforeCount = heldFoodCount()
                standAndWaitShown(prompt, 0.5)
                firePrompt(prompt)

                local pollT = 0
                while heldFoodCount() >= beforeCount and pollT < 0.3 and cooksActive(run) do
                    task.wait(0.05)
                    pollT += 0.05
                end
                if heldFoodCount() >= beforeCount and prompt.Enabled then
                    standAtPoint(promptWorldPosition(prompt), true, promptReach(prompt))
                    fireHoldPrompt(prompt)
                end
            end
        end
        return heldFoodAccessory() == nil, found
    end

    local function serveHeldPlate(run)
        local ok, result, promptCount = xpcall(serveHeldPlateInner, function(err)
            return tostring(err) .. "\n" .. debug.traceback("", 2)
        end, run)
        if not ok then
            warn("[KarinderyaWorkers] serveHeldPlate traceback: " .. tostring(result))
            return false, 0
        end
        return result, promptCount
    end

    local lastCounterHighlighted = false
    local counterStackWorks = nil
    local counterStackFails = 0

    function counterDishPrompt()
        local plot = getPlot()
        local serveFolder = plot and plot:FindFirstChild("Serve")
        if not plot then
            return nil
        end

        local seatedOrders = {}
        local npcs = Workspace:FindFirstChild("ClientNPCs")
        if npcs then
            for _, model in ipairs(npcs:GetChildren()) do
                if model:GetAttribute("NPCPlotName") == plot.Name then
                    local hum = model:FindFirstChildOfClass("Humanoid")
                    if hum and (hum.Sit or hum:GetState() == Enum.HumanoidStateType.Seated) then
                        local order = model:GetAttribute("Order")
                        if order then
                            seatedOrders[order] = true
                        end
                    end
                end
            end
        end
        local function promptOf(dish)
            local prompt = dish:FindFirstChildWhichIsA("ProximityPrompt", true)
            local pos = prompt and promptWorldPosition(prompt)
            if prompt and prompt.Enabled and prompt:GetAttribute("TableAction") == "GetFood" and pos and pos.Y > 0 then
                return prompt
            end
            return nil
        end
        local candidates = {}
        if serveFolder then
            for _, slot in ipairs(serveFolder:GetChildren()) do
                for _, dish in ipairs(slot:GetChildren()) do
                    if dish:IsA("Model") and string.match(dish.Name, "^Cooked_") then
                        candidates[#candidates + 1] = dish
                    end
                end
            end
        end

        local manual = plot:FindFirstChild("ManualDisplay")
        if manual then
            for _, dish in ipairs(manual:GetDescendants()) do
                if dish:IsA("Model") and string.match(dish.Name, "^Cooked_") then
                    candidates[#candidates + 1] = dish
                end
            end
        end

        for _, dish in ipairs(candidates) do
            if dish:FindFirstChildWhichIsA("Highlight", true) then
                local prompt = promptOf(dish)
                if prompt then
                    lastCounterHighlighted = true
                    return prompt
                end
            end
        end
        lastCounterHighlighted = false
        for _, dish in ipairs(candidates) do
            local orderKey = dish:GetAttribute("OrderKey") or string.gsub(dish.Name, "^Cooked_", "")
            if seatedOrders[orderKey] then
                local prompt = promptOf(dish)
                if prompt then
                    return prompt
                end
            end
        end
        return nil
    end

    function counterTurn(run)
        forceUnequipAll()
        local prompt = counterDishPrompt()
        if not prompt then
            return false, "no counter dish"
        end

        local gained = 0
        local cap = CONFIG.ManualCook.PlateCarryMax or 6
        while cooksActive(run) and heldFoodCount() < cap do
            local beforeCount = heldFoodCount()
            local promptPos = promptWorldPosition(prompt)
            standAndWaitShown(prompt, 0.5)
            firePrompt(prompt)
            local pollT = 0
            while heldFoodCount() <= beforeCount and pollT < 0.3 and cooksActive(run) do
                task.wait(0.05)
                pollT += 0.05
            end

            if heldFoodCount() <= beforeCount and beforeCount == 0 and prompt.Enabled then
                standAtPoint(promptPos, true, promptReach(prompt))
                fireHoldPrompt(prompt)
                local pollT2 = 0
                while heldFoodCount() <= beforeCount and pollT2 < 0.3 and cooksActive(run) do
                    task.wait(0.05)
                    pollT2 += 0.05
                end
            end
            if heldFoodCount() <= beforeCount then
                if beforeCount > 0 then

                    counterStackFails += 1
                    if counterStackFails >= 2 then
                        counterStackWorks = false
                    end
                end
                break
            end
            gained += heldFoodCount() - beforeCount
            if beforeCount > 0 then
                counterStackWorks = true
                counterStackFails = 0
            end
            if counterStackWorks == false then
                break
            end
            -- Infinite carry removed the old cap-6 brake: bound counter
            -- scooping by seated demand for this dish so a batch does not
            -- drain the whole counter tray ahead of actual waiters.
            do
                local node, dishKey = prompt, nil
                for _ = 1, 6 do
                    if not node then
                        break
                    end
                    dishKey = node:GetAttribute("OrderKey") or dishKey
                    if node:IsA("Model") and string.match(node.Name, "^Cooked_") then
                        dishKey = dishKey or string.gsub(node.Name, "^Cooked_", "")
                        break
                    end
                    node = node.Parent
                end
                if dishKey then
                    local plotNow = getPlot()
                    local npcsNow = Workspace:FindFirstChild("ClientNPCs")
                    local demand = 0
                    if plotNow and npcsNow then
                        for _, model in ipairs(npcsNow:GetChildren()) do
                            if model:GetAttribute("NPCPlotName") == plotNow.Name and model:GetAttribute("Order") == dishKey then
                                local hum = model:FindFirstChildOfClass("Humanoid")
                                if hum and (hum.Sit or hum:GetState() == Enum.HumanoidStateType.Seated) then
                                    demand += 1
                                end
                            end
                        end
                    end
                    if demand > 0 and heldFoodCountFor(dishKey) >= demand then
                        break
                    end
                end
            end
            prompt = counterDishPrompt()
            if not prompt then
                break
            end
        end
        if gained <= 0 then
            scoopFailAt["Counter"] = os.clock() + 20
            return false, "counter pickup failed"
        end
        stats.manualcook.scooped += gained
        lastPlateAttemptAt = os.clock()
        local heldBeforeServe = heldFoodCount()
        local servedPlate, promptCount = serveHeldPlate(run)
        stats.manualcook.served += math.max(0, heldBeforeServe - heldFoodCount())
        if heldFoodCount() < heldBeforeServe then
            lastServePromptAt = os.clock()
        end
        return servedPlate, servedPlate and nil or "counter dish not served"
    end

    function waitingDish()
        local plot = getPlot()
        local npcs = plot and Workspace:FindFirstChild("ClientNPCs")
        if not npcs then
            return nil
        end
        local counts = {}
        for _, model in ipairs(npcs:GetChildren()) do
            local dish = ORDER_DISH[model:GetAttribute("Order")]
            if dish and model:GetAttribute("NPCPlotName") == plot.Name then
                local humanoid = model:FindFirstChildOfClass("Humanoid")
                if humanoid and (humanoid.Sit or humanoid:GetState() == Enum.HumanoidStateType.Seated) then
                    counts[dish] = (counts[dish] or 0) + 1
                end
            end
        end
        local function available(dish)
            if (counts[dish] or 0) <= 0 or os.clock() < (scoopFailAt[dish] or 0) then
                return false
            end

            local heldWanted = dish == "Lugaw"
                and (heldFoodCountFor("LugawPlain") + heldFoodCountFor("LugawGoto"))
                or heldFoodCountFor(ORDER_FOR_DISH[dish])
            if (counts[dish] or 0) - heldWanted <= 0 then
                return false
            end
            local part = trayPartForDish(dish)
            if not part then
                return false
            end
            if (tonumber(part:GetAttribute("TrayServings")) or 0) <= 0 then
                return false
            end

            return (tonumber(part:GetAttribute("TrayReserved")) or 0) > 0
        end
        if available("Lugaw") then
            return "Lugaw"
        end
        local best, bestCount = nil, 0
        for dish, count in pairs(counts) do
            if count > bestCount and available(dish) then
                best, bestCount = dish, count
            end
        end
        return best
    end

    local function seatedOrderCounts()
        local plot = getPlot()
        local npcs = plot and Workspace:FindFirstChild("ClientNPCs")
        local counts = {}
        if not npcs then
            return counts
        end
        local servedBy = {}
        for _, root in ipairs(diningRoots(plot)) do
            for _, tableModel in ipairs(root:GetChildren()) do
                if tableModel:GetAttribute("FoodServed1") == true and tableModel:GetAttribute("OccupiedBy1") then
                    servedBy[tostring(tableModel:GetAttribute("OccupiedBy1"))] = true
                end
                if tableModel:GetAttribute("FoodServed2") == true and tableModel:GetAttribute("OccupiedBy2") then
                    servedBy[tostring(tableModel:GetAttribute("OccupiedBy2"))] = true
                end
            end
        end
        for _, model in ipairs(npcs:GetChildren()) do
            if model:GetAttribute("NPCPlotName") == plot.Name and not servedBy[model.Name] then
                local order = model:GetAttribute("Order")
                if order then
                    local humanoid = model:FindFirstChildOfClass("Humanoid")
                    if humanoid and (humanoid.Sit or humanoid:GetState() == Enum.HumanoidStateType.Seated) then
                        counts[order] = (counts[order] or 0) + 1
                    end
                end
            end
        end
        return counts
    end

    local function serveTurn(run)
        local MC = CONFIG.ManualCook
        local held = heldFoodAccessory()
        -- Batch carry: if another dish type is still needed, keep scooping
        -- (fall through to the scoop path below) instead of serving now.
        -- Lugaw after non-lugaw plates must serve first (mixed-batch guard
        -- deeper in the scoop path rejects it).
        local batchScoopFirst = false
        if held and MC.BatchCarry == true and not heldSoftdrinkAccessory() then
            local nextDish = waitingDish()
            if nextDish then
                if nextDish ~= "Lugaw" then
                    batchScoopFirst = true
                else
                    local chBatch = LocalPlayer.Character
                    local allLugaw = chBatch ~= nil
                    if chBatch then
                        for _, child in ipairs(chBatch:GetChildren()) do
                            if child:IsA("Accessory") and child:GetAttribute("IsFood") then
                                local k = child:GetAttribute("OrderKey")
                                if k ~= "LugawPlain" and k ~= "LugawGoto" then
                                    allLugaw = false
                                    break
                                end
                            end
                        end
                    end
                    batchScoopFirst = allLugaw
                end
            end
        end
        if held and not batchScoopFirst then
            local servedPlate = false
            if os.clock() - lastPlateAttemptAt >= 1.5 then
                lastPlateAttemptAt = os.clock()
                local promptCount
                local heldBeforeServe = heldFoodCount()
                servedPlate, promptCount = serveHeldPlate(run)
                stats.manualcook.served += math.max(0, heldBeforeServe - heldFoodCount())
                if heldFoodCount() < heldBeforeServe then
                    lastServePromptAt = os.clock()
                end
                if servedPlate then
                    return true
                end
                if (promptCount or 0) == 0 and not heldSoftdrinkAccessory() then
                    return false, "plate not served"
                end
            end
            if allHeldPlatesDead() then
                return false, "dead plate held"
            end
            local key = held:GetAttribute("OrderKey")
            if key ~= "LugawPlain" and key ~= "LugawGoto" and not heldSoftdrinkAccessory() then
                return false, "plate not served"
            end

        end
        local blocker = handBlockerName()
        if blocker then
            if heldSoftdrinkAccessory() and tryGiveSoftdrink(run) then
                return true
            end
            return false, "hands busy: " .. blocker
        end
        if not held and MC.Scoop and counterDishPrompt() and (os.clock() >= (scoopFailAt["Counter"] or 0) or lastCounterHighlighted) then
            return counterTurn(run)
        end
        local dish = waitingDish()
        if not dish and held then
            dish = "Lugaw"
        end
        if not dish then
            return false, "no waiters"
        end

        if dish == "Lugaw" and heldFoodCount() > 0 then

            local chHeld2 = LocalPlayer.Character
            if chHeld2 then
                for _, child in ipairs(chHeld2:GetChildren()) do
                    if child:IsA("Accessory") and child:GetAttribute("IsFood") then
                        local heldKey = child:GetAttribute("OrderKey")
                        if heldKey ~= "LugawPlain" and heldKey ~= "LugawGoto" then
                            return false, "take the held plate first"
                        end
                    end
                end
            end
        end
        if dish ~= "Lugaw" and kaninStock() <= 0 then
            return false, "no kanin"
        end
        if os.clock() < (scoopFailAt[dish] or 0) then
            return false, "scoop cooldown: " .. dish
        end
        local part = trayPartForDish(dish)
        if not part then
            return false, "no tray: " .. dish
        end
        if (tonumber(part:GetAttribute("TrayServings")) or 0) <= 0 then
            return false, "empty tray: " .. dish
        end
        local prompt = scoopPromptOf(part)
        if not prompt then
            return false, "no scoop prompt: " .. dish
        end
        if not equipScoopTool() then
            return false, "no spatula"
        end
        local promptPos = promptWorldPosition(prompt)
        local _, stoodNow = standAndWaitShown(prompt, 0.5)
        local _, _, rootNow = getCharacterParts()
        if not stoodNow and not (rootNow and promptPos and (rootNow.Position - promptPos).Magnitude <= 4.5) then
            return false, "no stand: " .. dish
        end
        local reachNow = promptReach(prompt)
        if rootNow and promptPos and (not reachNow or (rootNow.Position - promptPos).Magnitude > reachNow) then
            standAtPoint(promptPos, nil, reachNow)
        end
        if not prompt.Enabled then
            task.wait(0.3)
        end

        local seatedCounts = seatedOrderCounts()
        local carryCap = MC.PlateCarryMax or MC.LugawMulti or 6
        local target = 1
        if dish == "Lugaw" then
            local demand = (seatedCounts.LugawPlain or 0) + (seatedCounts.LugawGoto or 0)
            if demand <= 0 then
                return false, "no seated lugaw waiter"
            end
            target = math.clamp(demand, 1, carryCap)
            local reserved = tonumber(part:GetAttribute("TrayReserved")) or 0
            if reserved <= 0 then
                return false, "no lugaw reservations"
            end
            target = math.min(target, reserved)
            target = math.max(target, heldFoodCount())
        else
            local orderKey = ORDER_FOR_DISH[dish]
            local remaining = orderKey and ((seatedCounts[orderKey] or 0) - heldFoodCountFor(orderKey)) or 0
            if not orderKey or remaining <= 0 then
                return false, "no seated waiter: " .. dish
            end
            local reserved = tonumber(part:GetAttribute("TrayReserved")) or 0
            if reserved <= 0 then
                return false, "no reservations: " .. dish
            end

            target = heldFoodCount() + math.min(remaining, reserved, math.max(0, carryCap - heldFoodCount()))
            if target <= heldFoodCount() then
                return false, "hands full"
            end
        end
        local gained = 0
        local attempts = 0
        local heldAtEntry = heldFoodCount()
        local consecutiveMiss = 0
        while heldFoodCount() < target and attempts < target + 2 and cooksActive(run) do
            attempts += 1
            if heldSoftdrinkAccessory() then
                break
            end
            local beforeCount = heldFoodCount()
            local beforeByKey = {}
            if dish == "Lugaw" then
                beforeByKey.LugawPlain = heldFoodCountFor("LugawPlain")
                beforeByKey.LugawGoto = heldFoodCountFor("LugawGoto")
            end
            standAtPoint(promptPos, nil, promptReach(prompt))
            firePrompt(prompt)
            local plateWaited = 0
            while heldFoodCount() <= beforeCount and plateWaited < 0.8 and cooksActive(run) do
                task.wait(0.05)
                plateWaited += 0.05
            end
            if heldFoodCount() <= beforeCount and gained > 0 then
                break
            end
            if heldFoodCount() <= beforeCount then
                pcall(function()
                    prompt:InputHoldBegin()
                end)
                task.wait(math.max(0.15, tonumber(prompt.HoldDuration) or 0) + 0.25)
                pcall(function()
                    prompt:InputHoldEnd()
                end)
                local gainWait = 0
                while heldFoodCount() <= beforeCount and gainWait < 0.5 and cooksActive(run) do
                    task.wait(0.05)
                    gainWait += 0.05
                end
            end
            local nowCount = heldFoodCount()
            if nowCount > beforeCount then
                gained += nowCount - beforeCount
                consecutiveMiss = 0
                stats.manualcook.scooped += nowCount - beforeCount
                if (tonumber(part:GetAttribute("TrayReserved")) or 0) <= 0 then
                    target = heldFoodCount()
                end
                if dish == "Lugaw" then

                    for _, key in ipairs({"LugawPlain", "LugawGoto"}) do
                        if heldFoodCountFor(key) > beforeByKey[key] and heldFoodCountFor(key) >= (seatedCounts[key] or 0) then
                            target = heldFoodCount()
                        end
                    end

                    if (tonumber(part:GetAttribute("TrayReserved")) or 0) <= 0 then
                        target = heldFoodCount()
                    end
                    local seenTargets, dupTarget = {}, false
                    local chGain = LocalPlayer.Character
                    if chGain then
                        for _, child in ipairs(chGain:GetChildren()) do
                            if child:IsA("Accessory") and child:GetAttribute("IsFood") then
                                local tid = plateTargetId(child)
                                if tid then
                                    if seenTargets[tid] then
                                        dupTarget = true
                                        break
                                    end
                                    seenTargets[tid] = true
                                end
                            end
                        end
                    end
                    if dupTarget then
                        target = heldFoodCount()
                    end
                end
            elseif dish ~= "Lugaw" then

                consecutiveMiss += 1
                if (gained > 0 or heldAtEntry > 0) and consecutiveMiss >= 2 then
                    break
                end
            else
                break
            end
        end
        if gained <= 0 then

            scoopFailAt[dish] = os.clock() + (heldFoodCount() > 0 and 15 or MC.ScoopFailCooldown)
            if heldFoodCount() <= 0 then
                return false, "scoop gave no plate: " .. dish
            end
        end
        stats.manualcook.last = dish
        lastPlateAttemptAt = os.clock()
        if MC.BatchCarry == true and waitingDish() then
            return true -- more dish types to scoop before serving
        end
        local heldBeforeServe = heldFoodCount()
        local servedPlate, promptCount = serveHeldPlate(run)
        stats.manualcook.served += math.max(0, heldBeforeServe - heldFoodCount())
        if heldFoodCount() < heldBeforeServe then
            lastServePromptAt = os.clock()
        end
        return servedPlate, servedPlate and nil or "plate not served: " .. dish
    end

    function heldDirtyAccessory()
        local character = LocalPlayer.Character
        if not character then
            return nil
        end
        for _, child in ipairs(character:GetChildren()) do
            if child:IsA("Accessory") and child:GetAttribute("IsDirty") then
                return child
            end
        end
        return nil
    end

    local function heldDirtyCount()
        local character = LocalPlayer.Character
        local count = 0
        if character then
            for _, child in ipairs(character:GetChildren()) do
                if child:IsA("Accessory") and child:GetAttribute("IsDirty") then
                    count += 1
                end
            end
        end
        return count
    end

    function findDirtyPrompt(exclude)
        local plot = getPlot()
        local _, _, root = getCharacterParts()
        if not (plot and root) then
            return nil
        end
        local best, bestDist = nil, math.huge
        for _, area in ipairs(diningRoots(plot)) do
            for _, descendant in ipairs(area:GetDescendants()) do
                if descendant:IsA("ProximityPrompt") and descendant.Enabled
                    and descendant:GetAttribute("TableAction") == "GetDirty"
                    and not (exclude and exclude[descendant]) then
                    local pos = promptWorldPosition(descendant)
                    if pos then
                        local dist = (pos - root.Position).Magnitude
                        if dist < 6 then
                            return descendant
                        end
                        if dist < bestDist then
                            best, bestDist = descendant, dist
                        end
                    end
                end
            end
        end
        return best
    end

    local function findDirtyPrompts()
        local plot = getPlot()
        local _, _, root = getCharacterParts()
        if not (plot and root) then
            return {}
        end
        local found = {}
        for _, area in ipairs(diningRoots(plot)) do
            for _, descendant in ipairs(area:GetDescendants()) do
                if descendant:IsA("ProximityPrompt") and descendant.Enabled
                    and descendant:GetAttribute("TableAction") == "GetDirty" then
                    local pos = promptWorldPosition(descendant)
                    if pos then
                        found[#found + 1] = { prompt = descendant, dist = (pos - root.Position).Magnitude }
                    end
                end
            end
        end
        table.sort(found, function(a, b)
            return a.dist < b.dist
        end)
        local prompts = {}
        for _, entry in ipairs(found) do
            prompts[#prompts + 1] = entry.prompt
        end
        return prompts
    end

    local function sinkWashSpot()
        local plot = getPlot()
        local sink = plot and plot:FindFirstChild("Sink")
        local inner = sink and sink:FindFirstChild("Sink")
        local part = inner and inner:FindFirstChild("PromptPart")
        if not part then
            return nil, nil
        end
        local pose = CONFIG.Wash.StandPose
        if typeof(pose) == "table" and typeof(pose.Offset) == "Vector3" then
            return part.CFrame:PointToWorldSpace(pose.Offset), part
        end
        return part.Position + CONFIG.Wash.StandOffset, part
    end

    function sinkHasDishes()
        local plot = getPlot()
        local sink = plot and plot:FindFirstChild("Sink")
        local inner = sink and sink:FindFirstChild("Sink")
        local part = inner and inner:FindFirstChild("PromptPart")
        local prompt = part and part:FindFirstChild("Wash")
        return prompt ~= nil and prompt:GetAttribute("HasDishes") == true
    end

    function bussTurn(run)
        local MC = CONFIG.ManualCook
        local carryMax = MC.DirtyCarryMax or 10
        local heldBefore = heldDirtyCount()
        if heldBefore == 0 then

            forceUnequipAll()
        end

        local failStreak = 0
        local triedPrompts = {}
        while heldDirtyCount() < carryMax and cooksActive(run) do
            -- Fresh nearest search from the *current* position each pickup
            -- (the old snapshot order teleported across the whole dining area).
            local prompt = findDirtyPrompt(triedPrompts)
            if not prompt then
                break
            end
            triedPrompts[prompt] = true
            local beforeCount = heldDirtyCount()
            standAtPoint(promptWorldPosition(prompt), nil, promptReach(prompt))
            firePrompt(prompt)
            local pickupWaited = 0
            while heldDirtyCount() <= beforeCount and pickupWaited < 0.35 and cooksActive(run) do
                task.wait(0.05)
                pickupWaited += 0.05
            end
            if heldDirtyCount() > beforeCount then
                failStreak = 0
            else
                failStreak += 1
                if failStreak >= 3 then
                    break
                end
            end
        end
        if heldDirtyCount() <= heldBefore and heldBefore == 0 then
            scoopFailAt["Dirty"] = os.clock() + 10
            return false, "pickup failed"
        end
        local spot, sinkPart = sinkWashSpot()
        local _, _, root = getCharacterParts()
        if not (spot and root) then
            return false, "no sink"
        end
        local carrying = heldDirtyCount()
        placeKeepingRotation(root, spot)
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        task.wait(CONFIG.Wash.SettleTime + stats.syncGuard.Extra())

        local depositWait = math.min(8, 1.5 + carrying * 0.4)
        local waited = 0
        while heldDirtyCount() > 0 and waited < depositWait and cooksActive(run) do
            task.wait(0.05)
            waited += 0.05
        end
        if heldDirtyCount() > 0 and cooksActive(run) then

            local washPrompt = sinkPart and sinkPart:FindFirstChild("Wash")
            if washPrompt then
                pcall(function()
                    washPrompt:InputHoldBegin()
                end)
                task.wait(0.9)
                pcall(function()
                    washPrompt:InputHoldEnd()
                end)
                local tailWaited = 0
                while heldDirtyCount() > 0 and tailWaited < 0.8 and cooksActive(run) do
                    task.wait(0.05)
                    tailWaited += 0.05
                end
            end
        end
        if heldDirtyCount() > 0 then

            local plot = getPlot()
            local sink = plot and plot:FindFirstChild("Sink")
            local putPrompt = nil
            if sink then
                for _, descendant in ipairs(sink:GetDescendants()) do
                    if descendant:IsA("ProximityPrompt") and descendant:GetAttribute("TableAction") == "PutDirty" then
                        putPrompt = descendant
                        break
                    end
                end
            end
            if putPrompt then
                standAtPoint(promptWorldPosition(putPrompt), nil, promptReach(putPrompt))
                firePrompt(putPrompt)
                local putWaited = 0
                while heldDirtyCount() > 0 and putWaited < 0.7 and cooksActive(run) do
                    task.wait(0.05)
                    putWaited += 0.05
                end
            end
        end
        local deposited = carrying - heldDirtyCount()
        if deposited <= 0 then
            scoopFailAt["Dirty"] = os.clock() + 20
            return false, "deposit failed"
        end
        stats.manualcook.bussed += deposited
        return true
    end

    local function cookLoop(run)
        local MC = CONFIG.ManualCook
        stats.manualcook.status = "running"
        log("Auto manual cooking started")
        local nextTry = 0
        local serveFailStreak, serveFailHeld, serveBlockedUntil = 0, -1, 0
        while cooksActive(run) do
            local plot = getPlot()
            if not plot then
                setCookStatus(run, "no karinderya")
            elseif plot:GetAttribute("ManualMode") ~= true then
                setCookStatus(run, "manual mode off")
            elseif os.clock() < nextTry then
                setCookStatus(run, "cooling down")
            else
                -- No between-turns re-equip here: tools are equipped at point
                -- of use (cookTurn -> Pan, serveTurn -> Spatula, session guard
                -- -> Pan). Re-equipping Pan every loop iteration just flip-
                -- flops against spatula/bussing turns and other features.
                if heldFoodAccessory() then
                    if heldSinceAt == 0 then
                        heldSinceAt = os.clock()
                    end
                else
                    heldSinceAt = 0
                end
                if heldSoftdrinkAccessory() then
                    if cupSinceAt == 0 then
                        cupSinceAt = os.clock()
                    end
                else
                    cupSinceAt = 0
                end
                if (heldFoodAccessory() or heldSoftdrinkAccessory()) and os.clock() - lastPlateAttemptAt >= 1.5 and os.clock() >= serveBlockedUntil and (not heldFoodAccessory() or not allHeldPlatesDead()) then

                    if acquireMovement("manualcook", MC.MovementTimeout) then
                        setCookStatus(run, "serving customer")
                        local ok, done, errMsg = pcall(serveTurn, run)
                        releaseMovement("manualcook")
                        if not ok then
                            warn("[KarinderyaWorkers] manual serve error: " .. tostring(done))
                        elseif not done then
                            setCookStatus(run, tostring(errMsg))
                            -- Unservable held plate(s) (e.g. the one remaining
                            -- customer's plate cannot be served): after 3
                            -- straight failures with unchanged hands, stop
                            -- preempting cooking for 60s and retry later.
                            local hc = heldFoodCount()
                            if hc > 0 then
                                if hc == serveFailHeld then
                                    serveFailStreak += 1
                                else
                                    serveFailHeld = hc
                                    serveFailStreak = 1
                                end
                                if serveFailStreak >= 3 then
                                    serveBlockedUntil = os.clock() + 60
                                    serveFailStreak = 0
                                    log("Manual serve: held plate(s) not servable right now; resuming other work, serving retries in 60s")
                                end
                            end
                        else
                            serveFailStreak = 0
                            serveBlockedUntil = 0
                        end
                        nextTry = os.clock() + MC.ServeGap
                    else
                        setCookStatus(run, "waiting for movement")
                    end
                else

                    local plan = cookEnabled and decidePlan() or nil
                    if plan and os.clock() < trayFullUntil then
                        plan = nil
                    end
                    -- A full sink no longer blocks cooking: the washer (priority 1)
                    -- takes the movement lock between cook turns and at pan-idle
                    -- yields, so cooking keeps running instead of stalling on
                    -- "waiting for stock" while the sink sits full.
                    local urgentCook = plan ~= nil and (plan == "Kanin" or menuStock(plan) <= 0)
                        and not plateBlocksCook()

                    local frontPlan = nil
                    if cookEnabled and not plateBlocksCook() and os.clock() >= trayFullUntil then
                        if os.clock() - frontCacheAt >= 5 then
                            frontCacheAt = os.clock()
                            local okF, frontInfo = pcall(function()
                                return GetCounterInfo:InvokeServer()
                            end)
                            frontOrderCache = (okF and type(frontInfo) == "table") and frontInfo.Order or nil
                        end
                        if frontOrderCache then
                            local needList = FRONT_NEEDS[frontOrderCache]
                            if needList then
                                local displayNow = manualDisplay()
                                local stockNow = {}
                                if displayNow then
                                    for _, part in ipairs(displayNow:GetChildren()) do
                                        local dishName = part:GetAttribute("TrayDish")
                                        if dishName then
                                            stockNow[dishName] = tonumber(part:GetAttribute("TrayServings")) or 0
                                        end
                                    end
                                end
                                local missingDish = nil
                                for _, dishName in ipairs(needList) do
                                    if (stockNow[dishName] or 0) <= 0 then
                                        missingDish = dishName
                                        break
                                    end
                                end

                                local kaninCooking = riceCooking()
                                if missingDish == "Kanin" then
                                    frontPlan = (not kaninCooking) and "Kanin" or nil
                                elseif missingDish then
                                    frontPlan = (frontOrderCache == "LugawPlain" or frontOrderCache == "LugawGoto") and "MenuLugaw" or "MenuSilog"
                                    if frontPlan == "MenuSilog" and kaninStock() < MC.KaninMin then

                                        frontPlan = (not kaninCooking) and "Kanin" or nil
                                    end
                                end
                            end
                        end
                    end
                    local serveDish = nil
                    if MC.Scoop and not heldFoodAccessory() and counterDishPrompt() and (os.clock() >= (scoopFailAt["Counter"] or 0) or lastCounterHighlighted) then
                        serveDish = "Counter"
                    elseif MC.Scoop and (not handBlockerName() or heldSoftdrinkAccessory()) then
                        serveDish = waitingDish()
                    end
                    if serveDish and urgentCook then

                        if plan == "MenuLugaw" and serveDish == "Lugaw" then
                            serveDish = nil
                        elseif plan ~= "MenuLugaw" and serveDish ~= "Lugaw" and serveDish ~= "Counter" then
                            serveDish = nil
                        end
                    end
                    if serveDish and heldSoftdrinkAccessory() and os.clock() < (scoopFailAt["GiveAny"] or 0) then
                        serveDish = nil
                    end
                    local heldNow = heldFoodAccessory()
                    if serveDish and heldNow then
                        local heldKey = heldNow:GetAttribute("OrderKey")
                        if heldKey ~= "LugawPlain" and heldKey ~= "LugawGoto" then
                            serveDish = nil
                        elseif serveDish ~= "Lugaw" then
                            serveDish = nil
                        end
                    end
                    local bussDue = false
                    if MC.Bussing then
                        if heldDirtyAccessory() and os.clock() >= (scoopFailAt["Dirty"] or 0) then
                            bussDue = true
                        elseif not heldFoodAccessory() and not handBlockerName() and os.clock() >= (scoopFailAt["Dirty"] or 0) then
                            if os.clock() - lastBussScanAt >= 0.5 then
                                lastBussScanAt = os.clock()
                                dirtyPromptCache = findDirtyPrompt()
                            end
                            if dirtyPromptCache then
                                bussDue = true
                            end
                        end
                    end
                    if bussDue and heldForHighlighted() then
                        bussDue = false
                    end
                    if bussDue then
                        serveDish = nil
                        urgentCook = false
                    end

                    if cookEnabled and frontPlan and not serveDish and not bussDue then
                        if acquireMovement("manualcook", MC.MovementTimeout) then
                            setCookStatus(run, frontPlan == "Kanin" and "cooking kanin" or ("cooking " .. frontPlan))
                            local ok, done, errMsg = pcall(cookTurn, run, frontPlan)
                            releaseMovement("manualcook")
                            if not ok then
                                warn("[KarinderyaWorkers] manual cook error: " .. tostring(done))
                                stats.manualcook.failed += 1
                                setCookStatus(run, "error")
                                nextTry = os.clock() + MC.StartRetryDelay
                            elseif tostring(errMsg) == "yielded" then

                                setCookStatus(run, "stepped aside, resuming")
                                nextTry = os.clock() + MC.CookCooldown
                            elseif not done then
                                stats.manualcook.failed += 1
                                setCookStatus(run, tostring(errMsg))
                                if string.find(tostring(errMsg), "empty trays") then
                                    trayFullUntil = os.clock() + 45
                                end
                                log("Manual cook failed: " .. tostring(errMsg))
                                nextTry = os.clock() + MC.StartRetryDelay
                            else
                                nextTry = os.clock() + MC.CookCooldown
                            end
                        else
                            setCookStatus(run, "waiting for movement")
                        end
                    elseif serveDish then
                        if acquireMovement("manualcook", math.max(MC.MovementTimeout, 8)) then
                            setCookStatus(run, heldSoftdrinkAccessory() and "giving softdrink" or (serveDish == "Counter" and "serving counter dish" or ("scooping " .. serveDish)))

                            local yielded = false
                            for _ = 1, 12 do
                                if stats.movementYield.shouldYield("manualcook", 2) then
                                    yielded = true
                                    break
                                end
                                local ok, done, errMsg = pcall(serveTurn, run)
                                if not ok then
                                    warn("[KarinderyaWorkers] manual serve error: " .. tostring(done))
                                    break
                                end
                                if not done then
                                    setCookStatus(run, tostring(errMsg))
                                    if serveDish ~= "Counter" and not string.match(tostring(errMsg), "^hands busy") and tostring(errMsg) ~= "plate not served" and tostring(errMsg) ~= "dead plate held" then
                                        scoopFailAt[serveDish] = os.clock() + 12
                                    end
                                    if not string.match(tostring(errMsg), "^hands busy") then
                                        log("Manual serve: " .. tostring(errMsg))
                                    end
                                    break
                                end
                                if heldSoftdrinkAccessory() or (not heldFoodAccessory() and not waitingDish()) then
                                    break
                                end
                                task.wait(0.05 + rng:NextNumber() * 0.1)
                            end
                            releaseMovement("manualcook", yielded and 0.25 or nil)
                            nextTry = os.clock() + MC.ServeGap
                        else
                            setCookStatus(run, "waiting for movement")
                        end
                    elseif bussDue then
                        if acquireMovement("manualcook", MC.MovementTimeout) then
                            setCookStatus(run, "bussing dirty dishes")
                            lastBussAt = os.clock()
                            for _ = 1, 2 do
                                local ok, done, errMsg = pcall(bussTurn, run)
                                if not ok then
                                    warn("[KarinderyaWorkers] bussing error: " .. tostring(done))
                                    break
                                end
                                if not done then
                                    setCookStatus(run, tostring(errMsg))
                                    break
                                end
                            end
                            releaseMovement("manualcook")
                            nextTry = os.clock() + MC.ServeGap
                        else
                            setCookStatus(run, "waiting for movement")
                        end
                    else
                        local plan = cookEnabled and decidePlan() or nil
                        if cookEnabled and plan and not plateBlocksCook() and not (heldSoftdrinkAccessory() and os.clock() >= (scoopFailAt["GiveAny"] or 0)) then
                            if acquireMovement("manualcook", MC.MovementTimeout) then
                                setCookStatus(run, plan == "Kanin" and "cooking kanin" or ("cooking " .. plan))
                            local ok, done, errMsg = pcall(cookTurn, run, plan)
                            releaseMovement("manualcook")
                            if not ok then
                                warn("[KarinderyaWorkers] manual cook error: " .. tostring(done))
                                stats.manualcook.failed += 1
                                setCookStatus(run, "error")
                                nextTry = os.clock() + MC.StartRetryDelay
                            elseif tostring(errMsg) == "yielded" then

                                setCookStatus(run, "stepped aside, resuming")
                                nextTry = os.clock() + MC.CookCooldown
                            elseif not done then
                                    stats.manualcook.failed += 1
                                    setCookStatus(run, tostring(errMsg))
                                    if string.find(tostring(errMsg), "empty trays") then
                                        trayFullUntil = os.clock() + 45
                                    end
                                    log("Manual cook failed: " .. tostring(errMsg))
                                    nextTry = os.clock() + MC.StartRetryDelay
                                else
                                    nextTry = os.clock() + MC.CookCooldown
                                end
                            else
                                setCookStatus(run, "waiting for movement")
                            end
                        elseif not cookEnabled and not plateBlocksCook() and not heldFoodAccessory() and ricePlan() == "Kanin" then
                            -- Auto cook rice alone (Auto cook toggle off): start
                            -- the batch as soon as the cooker is available.
                            if acquireMovement("manualcook", MC.MovementTimeout) then
                                setCookStatus(run, "cooking kanin")
                                local ok, done, errMsg = pcall(cookTurn, run, "Kanin")
                                releaseMovement("manualcook")
                                if not ok then
                                    warn("[KarinderyaWorkers] manual rice error: " .. tostring(done))
                                    stats.manualcook.failed += 1
                                    setCookStatus(run, "error")
                                    nextTry = os.clock() + MC.StartRetryDelay
                                elseif tostring(errMsg) == "yielded" then
                                    setCookStatus(run, "stepped aside, resuming")
                                    nextTry = os.clock() + MC.CookCooldown
                                elseif not done then
                                    stats.manualcook.failed += 1
                                    setCookStatus(run, tostring(errMsg))
                                    log("Manual cook failed: " .. tostring(errMsg))
                                    nextTry = os.clock() + MC.StartRetryDelay
                                else
                                    nextTry = os.clock() + MC.CookCooldown
                                end
                            else
                                setCookStatus(run, "waiting for movement")
                            end
                        elseif (MC.Scoop or MC.Bussing or (api.Softdrink.IsRunning and api.Softdrink.IsRunning())) and heldSoftdrinkAccessory() then

                            if acquireMovement("manualcook", MC.MovementTimeout) then
                                setCookStatus(run, "giving softdrink")
                                local ok, done, errMsg = pcall(serveTurn, run)
                                releaseMovement("manualcook")
                                if not ok then
                                    warn("[KarinderyaWorkers] manual serve error: " .. tostring(done))
                                elseif not done then
                                    setCookStatus(run, tostring(errMsg))
                                end
                                nextTry = os.clock() + MC.ServeGap
                            else
                                setCookStatus(run, "waiting for movement")
                            end
                        elseif handBlockerName() then
                            setCookStatus(run, "hands busy: " .. handBlockerName())
                        else
                            setCookStatus(run, os.clock() < trayFullUntil and "stockpiled (trays full)" or "waiting for stock")
                        end
                    end
                end
            end
            local waitTarget = MC.Poll
            if nextTry > os.clock() then
                waitTarget = math.min(MC.Poll, nextTry - os.clock())
            end
            local waited = 0
            while cooksActive(run) and not cooksWake and waited < waitTarget do
                task.wait(0.05)
                waited += 0.05
            end
            cooksWake = false
        end
    end

    local function spawnCookLoop(runId)
        task.spawn(function()
            local ok, err = pcall(cookLoop, runId)
            if not ok then
                warn("[KarinderyaWorkers] manual cook loop error: " .. tostring(err))
                task.wait(2)
                if cooksRunning and runId == cooksRun and not isStale() then
                    spawnCookLoop(runId)
                end
            end
        end)
    end

    local function ensureManualLoop()
        if cooksRunning then
            cooksWake = true
            return true
        end
        if not okCookCfg then
            log("Auto manual cooking unavailable: ManualCookingConfig did not load")
            return false
        end
        cooksRunning = true
        cooksRun += 1
        cooksWake = true
        if cooksConn then
            pcall(function()
                cooksConn:Disconnect()
            end)
        end
        cooksConn = CookState.OnClientEvent:Connect(onCookState)
        spawnCookLoop(cooksRun)
        return true
    end

    local function riceWanted()
        return CONFIG.ManualCook.Rice == true
    end

    local function tasksWanted()
        return CONFIG.ManualCook.Scoop == true or CONFIG.ManualCook.Bussing == true or riceWanted()
    end

    -- Published for other features (runaway catch smart tool restore).
    local function syncManualCookState()
        stats.manualcook.cooking = cookEnabled
        stats.manualcook.tasks = tasksWanted()
        stats.manualcook.rice = riceWanted()
    end

    function api.ManualCook.Start()
        cookEnabled = true
        ensureManualLoop()
        syncManualCookState()
    end

    -- Scoop (serve dish) / bussing (pick up dirty) tasks: keep the same loop
    -- alive WITHOUT cooking, so they run independently of the Auto cook toggle.
    function api.ManualCook.StartTasks()
        ensureManualLoop()
        syncManualCookState()
    end

    function api.ManualCook.StopTasks()
        syncManualCookState()
        if cookEnabled or tasksWanted() then
            return
        end
        api.ManualCook.Stop()
    end

    function api.ManualCook.IsCooking()
        return cooksRunning and cookEnabled
    end

    function api.ManualCook.IsTasksRunning()
        return cooksRunning and tasksWanted()
    end

    function api.ManualCook.IsRiceRunning()
        return cooksRunning and riceWanted()
    end

    function api.ManualCook.Stop()
        local wasCooking = cookEnabled
        cookEnabled = false
        syncManualCookState()
        if not cooksRunning then
            return
        end
        -- Serve/pickup tasks keep the loop alive on their own: stopping the
        -- cook toggle must not kill them (and vice versa).
        if tasksWanted() then
            if sessionOpen then
                pcall(function()
                    CookAction:FireServer("Discard")
                end)
                sessionOpen = false
            end
            cooksWake = true
            if wasCooking then
                log("Auto manual cooking stopped (tasks still running). cooked=" .. stats.manualcook.cooked .. " failed=" .. stats.manualcook.failed)
            end
            return
        end
        cooksRunning = false
        if cooksConn then
            pcall(function()
                cooksConn:Disconnect()
            end)
            cooksConn = nil
        end
        if sessionOpen then
            pcall(function()
                CookAction:FireServer("Discard")
            end)
            sessionOpen = false
        end
        stats.manualcook.status = "stopped by user"
        log("Auto manual cooking stopped. cooked=" .. stats.manualcook.cooked .. " failed=" .. stats.manualcook.failed)
    end

    function api.ManualCook.IsRunning()
        return cooksRunning
    end
end)()

do
    local CollectionService = game:GetService("CollectionService")
    local Modules = ReplicatedStorage:WaitForChild("Modules", 10)
    local okGarbage, GarbageConfig = pcall(function()
        return require(Modules:WaitForChild("GarbageConfig", 10))
    end)
    local okTime, TimeConfig = pcall(function()
        return require(Modules:WaitForChild("TimeConfig", 10))
    end)

    local garbageRunning = false
    local garbageRun = 0
    local garbageConns = {}
    local garbageWake = false

    local function garbageActive(run)
        return garbageRunning and run == garbageRun and not isStale()
    end

    local function setGarbageStatus(run, text)
        if garbageActive(run) then
            stats.garbage.status = text
        end
    end

    local function carrying()
        local character = LocalPlayer.Character
        local garbage, other = false, nil
        if character then
            for _, child in ipairs(character:GetChildren()) do
                if child:IsA("Accessory") then
                    if child:GetAttribute("IsGarbage") then
                        garbage = true
                    elseif child:GetAttribute("IsFood") then
                        other = "dishes"
                    elseif child:GetAttribute("IsDirty") then
                        other = "a dirty dish"
                    elseif child:GetAttribute("IsSoftdrink") then
                        other = "a softdrink"
                    end
                end
            end
        end
        return garbage, other
    end

    local function holdingGarbage()
        local garbage = carrying()
        return garbage
    end

    local function notHoldingGarbage()
        return not holdingGarbage()
    end

    local function truckState()
        local truck = Workspace:FindFirstChild("GarbageTruck")
        return truck, truck ~= nil and truck:GetAttribute("Leaving") ~= true
    end

    local function truckParked(truck)
        local start, duration = truck:GetAttribute("DriveStart"), truck:GetAttribute("DriveDuration")
        if type(start) ~= "number" or type(duration) ~= "number" then
            return true
        end
        local remaining = start + duration + CONFIG.Garbage.ArriveMargin - Workspace:GetServerTimeNow()
        if remaining <= 0 then
            return true
        end
        return false, remaining
    end

    local function bagsWaiting(plot)
        if okGarbage then
            return GarbageConfig.Bags(plot)
        end
        return math.clamp(math.floor(tonumber(plot:GetAttribute("GarbageBags")) or 0), 0, 5)
    end

    local function secondsUntilTruck()
        if not (okGarbage and okTime) then
            return nil
        end
        local start = ReplicatedStorage:GetAttribute("CycleStartTime")
        if type(start) ~= "number" then
            return nil
        end
        local elapsed = Workspace:GetServerTimeNow() - start
        if ReplicatedStorage:GetAttribute("IsNight") then
            local remaining = GarbageConfig.TRUCK_ARRIVES_AT - elapsed
            return remaining > 0 and remaining or nil
        end
        return TimeConfig.DAY_DURATION - elapsed + GarbageConfig.TRUCK_ARRIVES_AT
    end

    local function findGarbagePrompt(action, scope)
        for _, prompt in ipairs(CollectionService:GetTagged("GarbagePrompt")) do
            if prompt:IsA("ProximityPrompt") and prompt.Enabled and prompt:GetAttribute("GarbageAction") == action
                and (scope == nil or prompt:IsDescendantOf(scope)) then
                return prompt
            end
        end
        return nil
    end

    local function waitForPrompt(run, action, scope, timeout)
        local waited = 0
        while true do
            local prompt = findGarbagePrompt(action, scope)
            if prompt then
                return prompt
            end
            if waited >= timeout or not garbageActive(run) then
                return nil
            end
            task.wait(0.05)
            waited += 0.05
        end
    end

    local function waitFor(condition, timeout)
        local waited = 0
        while waited < timeout do
            if condition() then
                return true
            end
            task.wait(0.03)
            waited += 0.03
        end
        return condition()
    end

    local function standAt(prompt)
        local G = CONFIG.Garbage
        local position = promptPosition(prompt)
        local _, _, root = getCharacterParts()
        if not (position and root) then
            return false
        end
        if (root.Position - position).Magnitude > prompt.MaxActivationDistance - 1.5 then
            placeKeepingRotation(root, stats.calm.Land(position + G.StandOffset, root.Parent, position, prompt.MaxActivationDistance - 1.5))
            task.wait(G.SettleTime + stats.syncGuard.Extra())
        end
        local _, _, settled = getCharacterParts()
        local now = promptPosition(prompt)
        return settled ~= nil and now ~= nil and (settled.Position - now).Magnitude <= prompt.MaxActivationDistance - 0.5
    end

    local function garbageTrigger(prompt, done)
        local G = CONFIG.Garbage
        fireproximityprompt(prompt)
        if waitFor(done, G.ConfirmTimeout) then
            return true
        end
        if prompt.Parent and prompt.Enabled and prompt.HoldDuration > 0 then
            prompt:InputHoldBegin()
            task.wait(prompt.HoldDuration + 0.1)
            prompt:InputHoldEnd()
            return waitFor(done, G.ConfirmTimeout)
        end
        return false
    end

    local function putBack(run, plot)
        local G = CONFIG.Garbage
        local prompt = waitForPrompt(run, "PutBack", plot, G.PromptTimeout)
        if prompt and standAt(prompt) then
            return garbageTrigger(prompt, notHoldingGarbage)
        end
        return false
    end

    local function runBags(run, plot)
        local G = CONFIG.Garbage
        local thrown, misses = 0, 0
        for _ = 1, G.MaxBagsPerTrip do
            if not (garbageActive(run) and getCharacterParts()) then
                break
            end
            local _, open = truckState()
            local holding = holdingGarbage()
            if not open then
                break
            end
            if not holding then
                if bagsWaiting(plot) == 0 then
                    break
                end
                local pick = waitForPrompt(run, "PickUp", plot, G.PromptTimeout)
                if pick and standAt(pick) and garbageTrigger(pick, holdingGarbage) then
                    holding = true
                else
                    misses += 1
                    stats.garbage.failed += 1
                end
            end
            if holding then
                local throw = waitForPrompt(run, "Throw", nil, G.PromptTimeout)
                if throw and standAt(throw) and garbageTrigger(throw, notHoldingGarbage) then
                    thrown += 1
                    stats.garbage.thrown += 1
                else
                    misses += 1
                    stats.garbage.failed += 1
                end
            end
            if misses >= G.MaxMisses then
                break
            end
        end
        local _, open = truckState()
        if holdingGarbage() and (not open or misses >= G.MaxMisses) then
            putBack(run, plot)
        end
        return thrown, misses
    end

    local function garbageTrip(run, plot)
        local G = CONFIG.Garbage
        local _, _, root = getCharacterParts()
        if not root then
            return 0, 0
        end
        local origin = root.CFrame
        local ok, thrown, misses = pcall(runBags, run, plot)
        if G.ReturnToOrigin and not isStale() then
            local _, _, finalRoot = getCharacterParts()
            if finalRoot then
                stats.calm.Return(finalRoot, origin)
            end
        end
        if not ok then
            error(thrown, 0)
        end
        return thrown, misses
    end

    local function garbageLoop(run)
        local G = CONFIG.Garbage
        local nextTry = 0
        local lastTruck = nil
        stats.garbage.status = "running"
        log("Auto garbage started")
        while garbageActive(run) do
            local plot = getPlot()
            local truck, open = truckState()
            if truck ~= lastTruck then
                lastTruck = truck
                if truck then
                    stats.garbage.trucks += 1
                    log("Garbage truck arrived")
                end
            end
            local holding, blocker = carrying()
            if not deliveryAvailable then
                setGarbageStatus(run, "unavailable: fireproximityprompt is missing")
            elseif not plot then
                setGarbageStatus(run, "no plot")
            elseif not getCharacterParts() then
                setGarbageStatus(run, "no character")
            elseif os.clock() < nextTry then
                setGarbageStatus(run, "retrying")
            elseif not truck then
                local eta = secondsUntilTruck()
                if eta then
                    eta = math.floor(eta)
                    setGarbageStatus(run, string.format("waiting for the truck (~%dm %02ds)", eta // 60, eta % 60))
                else
                    setGarbageStatus(run, "waiting for the truck")
                end
            elseif open and not truckParked(truck) then
                local _, remaining = truckParked(truck)
                setGarbageStatus(run, string.format("truck is driving in (%ds)", math.ceil(remaining or 0)))
            elseif not (holding or (open and bagsWaiting(plot) > 0)) then
                setGarbageStatus(run, open and "truck here, no bags" or "truck is leaving")
            elseif blocker and not holding then
                setGarbageStatus(run, "waiting for free hands (" .. blocker .. ")")
            elseif acquireMovement("garbage", G.MovementTimeout) then
                setGarbageStatus(run, "collecting bags")
                local ok, thrown, misses = pcall(garbageTrip, run, plot)
                releaseMovement("garbage")
                if not ok then
                    warn("[KarinderyaWorkers] garbage error: " .. tostring(thrown))
                    stats.garbage.failed += 1
                    nextTry = os.clock() + G.RetryDelay
                elseif misses > 0 and thrown == 0 then
                    nextTry = os.clock() + G.RetryDelay
                    setGarbageStatus(run, "the truck or the bag ignored the trigger")
                else
                    setGarbageStatus(run, "truck here, no bags")
                end
            end
            local waited = 0
            while garbageActive(run) and not garbageWake and waited < G.Poll do
                task.wait(0.05)
                waited += 0.05
            end
            garbageWake = false
        end
    end

    function api.Garbage.Start()
        if garbageRunning then
            return
        end
        garbageRunning = true
        garbageRun += 1
        garbageWake = true
        garbageConns[#garbageConns + 1] = Workspace.ChildAdded:Connect(function(child)
            if child.Name == "GarbageTruck" then
                garbageWake = true
            end
        end)
        task.spawn(garbageLoop, garbageRun)
    end

    function api.Garbage.Stop()
        if not garbageRunning then
            return
        end
        garbageRunning = false
        for _, connection in ipairs(garbageConns) do
            pcall(function()
                connection:Disconnect()
            end)
        end
        garbageConns = {}
        stats.garbage.status = "stopped by user"
        log("Auto garbage stopped. thrown=" .. stats.garbage.thrown .. " failed=" .. stats.garbage.failed)
    end

    function api.Garbage.IsRunning()
        return garbageRunning
    end
end

do
    local COUNTER_ATTRIBUTE = "MayorsPermit_DishesWashed"

    local washRunning = false
    local washRun = 0
    local savedCamera = nil
    local camTween = nil

    local function washActive(run)
        return washRunning and run == washRun and not isStale()
    end

    local function setWashStatus(run, text)
        if washActive(run) then
            stats.wash.status = text
        end
    end

    local function findWash(plot)
        local sink = plot:FindFirstChild("Sink")
        local inner = sink and sink:FindFirstChild("Sink")
        local part = inner and inner:FindFirstChild("PromptPart")
        local prompt = part and part:FindFirstChild("Wash")
        if prompt and prompt:IsA("ProximityPrompt") and part:IsA("BasePart") then
            return prompt, part
        end
        return nil, nil
    end

    local function washReady(prompt)
        return prompt.Parent ~= nil and prompt.Enabled and prompt:GetAttribute("HasDishes") == true
    end

    local function returnCamera()
        local saved = savedCamera
        savedCamera = nil
        local camera = Workspace.CurrentCamera
        if saved and camera then
            camera.CFrame = saved.cframe
            camera.CameraType = saved.type
        end
    end

    local function placeAtSink(root, part)
        local pose = CONFIG.Wash.StandPose
        if typeof(pose) == "table" and typeof(pose.Offset) == "Vector3" then
            local pos = part.CFrame:PointToWorldSpace(pose.Offset)
            teleportTo(root, pos, Vector3.new(part.Position.X, pos.Y, part.Position.Z))
        else
            placeKeepingRotation(root, part.Position + CONFIG.Wash.StandOffset)
        end
    end

    local TweenService = game:GetService("TweenService")

    local function glideCamera(target, duration)
        local camera = Workspace.CurrentCamera
        if not camera then
            return
        end
        if not savedCamera then
            savedCamera = {type = camera.CameraType == Enum.CameraType.Scriptable and Enum.CameraType.Custom or camera.CameraType, cframe = camera.CFrame}
            camera.CameraType = Enum.CameraType.Scriptable
            if duration > 0 then
                camTween = TweenService:Create(camera, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {CFrame = target})
                camTween:Play()
                return
            end
        elseif camTween and camTween.PlaybackState == Enum.PlaybackState.Playing then
            return
        end
        camera.CameraType = Enum.CameraType.Scriptable
        camera.CFrame = target
    end

    local function returnWashCamera()
        if camTween then
            pcall(function()
                camTween:Cancel()
            end)
            camTween = nil
        end
        returnCamera()
    end

    local function shoulderShot(part)
        local C = CONFIG.Wash.Camera
        if type(C) ~= "table" or C.Enabled == false then
            return nil
        end
        local pose = CONFIG.Wash.StandPose
        local stand
        if typeof(pose) == "table" and typeof(pose.Offset) == "Vector3" then
            stand = part.CFrame:PointToWorldSpace(pose.Offset)
        else
            stand = part.Position + CONFIG.Wash.StandOffset
        end
        local flat = Vector3.new(part.Position.X - stand.X, 0, part.Position.Z - stand.Z)
        if flat.Magnitude < 0.1 then
            return nil
        end
        local dir = flat.Unit
        local right = dir:Cross(Vector3.yAxis)
        local focus = stand + dir * C.FocusAhead + Vector3.new(0, C.FocusUp, 0)
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        local ignore = {}
        if LocalPlayer.Character then
            ignore[#ignore + 1] = LocalPlayer.Character
        end
        local npcs = Workspace:FindFirstChild("ClientNPCs")
        if npcs then
            ignore[#ignore + 1] = npcs
        end
        params.FilterDescendantsInstances = ignore

        local function candidate(side, minDistance)
            local desired = stand - dir * C.Back + right * side + Vector3.new(0, C.Height, 0)
            local offset = desired - focus
            if offset.Magnitude < 0.1 then
                return nil
            end
            local pos = desired
            local hit = Workspace:Raycast(focus, offset + offset.Unit * 0.6, params)
            if hit then
                pos = focus + offset.Unit * math.max(0, (hit.Position - focus).Magnitude - 0.6)
            end
            if (pos - focus).Magnitude < minDistance then
                return nil
            end
            local cf = CFrame.lookAt(pos, focus)
            local toSink = part.Position - pos
            if toSink.Magnitude > 0.1 and cf.LookVector:Dot(toSink.Unit) > 0.85 then
                return cf
            end
            return nil
        end
        for _, side in ipairs({C.Side, -C.Side, 0}) do
            local cf = candidate(side, C.MinDistance)
            if cf then
                return cf
            end
        end

        for _, side in ipairs({C.Side, -C.Side, 0}) do
            local cf = candidate(side, 1.0)
            if cf then
                return cf
            end
        end
        return nil
    end

    local lastShoulderWarn = 0

    local function aimAtSink(part)
        local cf = shoulderShot(part)
        if not cf then
            if os.clock() - lastShoulderWarn > 10 then
                lastShoulderWarn = os.clock()
                log("Auto wash: shoulder camera shot unavailable here, not washing until it is back")
            end
            return nil
        end
        glideCamera(cf, CONFIG.Wash.Camera and CONFIG.Wash.Camera.TweenIn or 0)
        return cf
    end

    local function holdWash(run, prompt, part)
        local W = CONFIG.Wash
        local held = false
        local connections = {
            prompt.PromptButtonHoldBegan:Connect(function(player)
                if player == LocalPlayer then
                    held = true
                end
            end),
            prompt.PromptButtonHoldEnded:Connect(function(player)
                if player == LocalPlayer then
                    held = false
                end
            end),
        }
        local aimedPose = nil
        local failedBegins, everHeld = 0, false
        local stalls, lastCounter, lastProgress = 0, nil, os.clock()
        local spongeSeen, counterDeadLogged = false, false
        local startedAt = os.clock()

        local ok, result = pcall(function()
            while washActive(run) do
                local character, _, root = getCharacterParts()
                if not root then
                    return "no character"
                end
                if not washReady(prompt) then
                    return everHeld and "done" or "not ready"
                end
                if stats.eventLock.Blocks("wash") or stats.movementYield.hasUrgentWaiters("wash") or stats.movementYield.shouldYield("wash") then
                    return "yielded"

                end
                if os.clock() - startedAt > W.MaxWashSeconds then
                    return "timeout"
                end

                if (root.Position - part.Position).Magnitude > prompt.MaxActivationDistance - 1 then
                    placeAtSink(root, part)
                    task.wait(W.SettleTime + stats.syncGuard.Extra())
                end

                local pose = aimAtSink(part)
                if not pose and not held then
                    setWashStatus(run, "waiting for the camera")
                    task.wait(W.HoldPoll)
                    continue
                end
                if pose and pose ~= aimedPose then
                    aimedPose = pose
                    task.wait(math.max(W.AimSettle, (W.Camera and W.Camera.TweenIn or 0) + 0.05))
                end
                if held then

                    if not spongeSeen and character and character:FindFirstChild("Sponge") then
                        spongeSeen = true
                        lastProgress = os.clock()
                        if not stats.wash.counterSeen and not counterDeadLogged then
                            counterDeadLogged = true
                            log("Auto wash: dish counter (MayorsPermit_DishesWashed) is not moving here - trusting the sponge/hold instead of restarting it")
                        end
                    end
                    local counter = tonumber(LocalPlayer:GetAttribute(COUNTER_ATTRIBUTE))
                    if counter ~= nil and counter ~= lastCounter then
                        if lastCounter ~= nil and counter > lastCounter then
                            stats.wash.counterSeen = true
                        end
                        lastCounter = counter
                        lastProgress = os.clock()
                    end
                    if os.clock() - lastProgress > (W.ProgressTimeout or 3) then
                        if stats.wash.counterSeen or not spongeSeen then
                            stalls += 1
                            log("Auto wash: hold made no progress for " .. (W.ProgressTimeout or 3) .. "s, restarting it (" .. stalls .. ")")
                            pcall(function()
                                prompt:InputHoldEnd()
                            end)
                            held = false
                            spongeSeen = false
                            task.wait(0.2)
                            if stalls >= (W.MaxStalls or 6) then
                                return "never started"
                            end
                            if washReady(prompt) then
                                placeAtSink(root, part)
                                task.wait(W.SettleTime + stats.syncGuard.Extra())
                            end
                            lastProgress = os.clock()
                        else

                            lastProgress = os.clock()
                            task.wait(W.HoldPoll)
                        end
                    else
                        task.wait(W.HoldPoll)
                    end
                else

                    prompt:InputHoldBegin()
                    local waited = 0
                    while not held and waited < W.BeginConfirm and washActive(run) do
                        task.wait(0.03)
                        waited += 0.03
                    end
                    if held then
                        everHeld = true
                        failedBegins = 0
                        spongeSeen = false
                        lastCounter = tonumber(LocalPlayer:GetAttribute(COUNTER_ATTRIBUTE))
                        lastProgress = os.clock()
                    elseif washActive(run) then
                        prompt:InputHoldEnd()
                        failedBegins += 1
                        if failedBegins >= W.MaxBeginAttempts then
                            return "never started"
                        end
                    end
                end
            end
            return "stopped"
        end)
        pcall(function()
            prompt:InputHoldEnd()
        end)
        for _, connection in ipairs(connections) do
            connection:Disconnect()
        end
        if not ok then
            error(result, 0)
        end
        return result
    end

    local function washTrip(run, part, prompt)
        local W = CONFIG.Wash
        local _, _, root = getCharacterParts()
        if not root then
            return "no character"
        end
        local origin = root.CFrame
        local counterBefore = tonumber(LocalPlayer:GetAttribute(COUNTER_ATTRIBUTE))
        placeAtSink(root, part)
        task.wait(W.SettleTime + stats.syncGuard.Extra())
        local holdStartedAt = os.clock()
        local ok, result = pcall(holdWash, run, prompt, part)
        local holdSeconds = os.clock() - holdStartedAt
        if W.ReturnToOrigin and not isStale() then
            local _, _, finalRoot = getCharacterParts()
            if finalRoot then
                stats.calm.Return(finalRoot, origin)
            end
        end
        returnWashCamera()

        local counterAfter = tonumber(LocalPlayer:GetAttribute(COUNTER_ATTRIBUTE))
        if counterBefore and counterAfter and counterAfter > counterBefore then
            stats.wash.washed += counterAfter - counterBefore
            stats.wash.counterSeen = true
        elseif not stats.wash.counterSeen and result == "done" and prompt:GetAttribute("HasDishes") ~= true then
            local estimate = math.clamp(math.floor(math.max(holdSeconds - 1, 0) * 2.5 + 0.5), 1, 90)
            stats.wash.washed += estimate
        end
        if not ok then
            error(result, 0)
        end
        return result
    end

    local function washLoop(run)
        local W = CONFIG.Wash
        local nextTry = 0
        local readySince = nil
        stats.wash.status = "running"
        log("Auto wash started")
        while washActive(run) do
            local plot = getPlot()
            local prompt, part = nil, nil
            if plot then
                prompt, part = findWash(plot)
            end
            if not (prompt and washReady(prompt)) then
                readySince = nil
            end
            if not plot then
                setWashStatus(run, "no plot")
            elseif not prompt then
                setWashStatus(run, "no sink")
            elseif not getCharacterParts() then
                setWashStatus(run, "no character")
            elseif prompt:GetAttribute("HasDishes") ~= true then
                setWashStatus(run, "waiting for dishes")
            elseif not prompt.Enabled then
                setWashStatus(run, "waiting for free hands")
            elseif os.clock() < nextTry then
                setWashStatus(run, "retrying")
            else
                readySince = readySince or os.clock()
                if os.clock() - readySince < W.StartDelay then
                    setWashStatus(run, "dishes in the sink")
                elseif acquireMovement("wash", W.MovementTimeout) then
                    setWashStatus(run, "washing")
                    local ok, result = pcall(washTrip, run, part, prompt)
                    releaseMovement("wash", result == "yielded" and 0.3 or nil)

                    if result == "done" then
                        readySince = nil
                    end
                    if not ok then
                        warn("[KarinderyaWorkers] wash error: " .. tostring(result))
                        stats.wash.failed += 1
                        nextTry = os.clock() + W.RetryDelay
                        setWashStatus(run, "error, retrying")
                    elseif result == "done" then
                        stats.wash.trips += 1
                        setWashStatus(run, "waiting for dishes")
                    elseif result == "yielded" then
                        setWashStatus(run, "stepped aside for angpao/event, resuming after it")
                    elseif result == "never started" or result == "timeout" then
                        stats.wash.failed += 1
                        nextTry = os.clock() + W.RetryDelay
                        setWashStatus(run, "the sink ignored the hold (" .. result .. ")")
                    end
                else
                    setWashStatus(run, "waiting for the other features to stop moving")
                end
            end
            local waited = 0
            while washActive(run) and waited < W.Poll do
                task.wait(0.05)
                waited += 0.05
            end
        end
        returnWashCamera()
    end

    function api.Wash.Start()
        if washRunning then
            return
        end
        washRunning = true
        washRun += 1
        task.spawn(washLoop, washRun)
    end

    function api.Wash.Stop()
        if not washRunning then
            return
        end
        washRunning = false
        returnWashCamera()
        stats.wash.status = "stopped by user"
        log("Auto wash stopped. trips=" .. stats.wash.trips .. " washed=" .. stats.wash.washed .. " failed=" .. stats.wash.failed)
    end

    function api.Wash.IsRunning()
        return washRunning
    end
end

do
    local RunService = game:GetService("RunService")

    local carolRunning = false
    local carolRun = 0
    local carolConns = {}
    local carolEventsFor = nil
    local guardConn = nil
    local guardPosition = nil
    local song = {started = false, result = nil, notes = nil}
    local failedHouses = {}
    local tapRun = nil
    local gameTap = nil
    local frameStep = 1 / 60
    local carolModule = nil

    local function carolActive(run)
        return carolRunning and run == carolRun and not isStale()
    end

    local function setCarolStatus(run, text)
        if carolActive(run) then
            stats.carol.status = text
        end
    end

    local function resolveCarol()
        if carolModule then
            return carolModule
        end
        local modules = ReplicatedStorage:FindFirstChild("Modules")
        local configModule = modules and modules:FindFirstChild("AngpaoCarolConfig")
        local folder = Remotes:FindFirstChild("AngpaoCarol")
        local startRemote = folder and folder:FindFirstChild("Start")
        local tapRemote = folder and folder:FindFirstChild("Tap")
        local resultRemote = folder and folder:FindFirstChild("Result")
        if not (configModule and startRemote and tapRemote and resultRemote) then
            return nil
        end
        local ok, config = pcall(require, configModule)
        if not (ok and type(config) == "table" and type(config.Attr) == "table" and type(config.Rhythm) == "table"
            and type(config.FolderName) == "string" and type(config.HousePattern) == "string") then
            return nil
        end
        carolModule = {Config = config, Start = startRemote, Tap = tapRemote, Result = resultRemote}
        return carolModule
    end

    local function computeNoteTimes(data)
        if type(data) ~= "table" then
            return nil
        end
        local bpm, count = tonumber(data.Bpm), tonumber(data.Notes)
        local leadIn, start = tonumber(data.LeadIn), tonumber(data.Start)
        if not (bpm and bpm > 0 and count and count >= 1 and count <= 64 and leadIn and start) then
            return nil
        end
        local every = tonumber(data.NoteEvery) or 1
        local beat = 60 / bpm
        local notes = table.create(count)
        for i = 1, count do
            notes[i] = start + (leadIn + (i - 1) * every) * beat
        end
        return notes
    end

    local function shouldFireThisFrame(now, target, step)
        return now + step * 0.5 >= target
    end

    local function debugName(f)
        local ok, name = pcall(debug.info, f, "n")
        return ok and name or nil
    end

    local function debugSource(f)
        local ok, source = pcall(debug.info, f, "s")
        return ok and tostring(source) or ""
    end

    local function upvaluesOf(f)
        local ok, ups = pcall(debug.getupvalues, f)
        return ok and type(ups) == "table" and ups or nil
    end

    local function findGameTap(startRemote)
        if type(getconnections) ~= "function" then
            return nil
        end
        local okList, list = pcall(getconnections, startRemote.OnClientEvent)
        if not okList or type(list) ~= "table" then
            return nil
        end
        for _, connection in ipairs(list) do
            local handler = connection.Function
            if type(handler) == "function" and debugSource(handler):find("AngpaoCarolController", 1, true) then
                for _, up in pairs(upvaluesOf(handler) or {}) do
                    if type(up) == "function" and debugName(up) == "startSong" then
                        for _, up2 in pairs(upvaluesOf(up) or {}) do
                            if type(up2) == "function" and debugName(up2) == "tap" then
                                return up2
                            end
                        end
                    end
                end
            end
        end
        return nil
    end

    local function readGameSession()
        if type(gameTap) ~= "function" then
            return nil
        end
        for _, value in pairs(upvaluesOf(gameTap) or {}) do
            if type(value) == "table" and type(value.notes) == "table" and type(value.hits) == "table" then
                return value
            end
        end
        return nil
    end

    local function endTapRun()
        local run = tapRun
        if run and run.conn then
            run.conn:Disconnect()
            run.conn = nil
        end
    end

    local function sendTap(run, noteIndex)
        local session = readGameSession()
        if session and not session.over and type(session.notes[noteIndex]) == "number" then
            local lastTapBefore = session.lastTap
            local ok, err = pcall(gameTap, noteIndex)
            if not ok then
                gameTap = nil
                log("Auto carol: the game's tap() errored, using the remote instead: " .. tostring(err))
            end
            if session.lastTap ~= lastTapBefore then
                run.viaGame += 1
                run.devs[noteIndex] = session.lastTap - run.notes[noteIndex]
                return
            end
        end
        local stamp = Workspace:GetServerTimeNow()
        if pcall(function() run.module.Tap:FireServer(stamp, noteIndex) end) then
            run.viaRemote += 1
            run.devs[noteIndex] = stamp - run.notes[noteIndex]
        end
    end

    local function verifyAgainstGame(run)
        run.verified = true
        local session = readGameSession()
        if not session then
            return
        end
        local worst = 0
        for i, t in ipairs(run.notes) do
            local theirs = session.notes[i]
            if type(theirs) ~= "number" then
                worst = math.huge
                break
            end
            worst = math.max(worst, math.abs(theirs - t))
        end
        if worst > 0.005 then
            log(string.format("Auto carol: my note times differ from the game's by %.3fs, using the game's list", worst))
            run.notes = table.clone(session.notes)
        end
    end

    local function beginRun(module, notes, label, alreadyHit)
        endTapRun()
        local good = tonumber(module.Config.Rhythm.Good) or 0.2
        local run = {module = module, notes = notes, index = 1, devs = {}, label = label, verified = false, viaGame = 0, viaRemote = 0, late = 0}
        tapRun = run
        local now = Workspace:GetServerTimeNow()
        while run.index <= #notes and (now - notes[run.index] > good or (alreadyHit and alreadyHit[run.index])) do
            if not (alreadyHit and alreadyHit[run.index]) then
                run.late += 1
            end
            run.index += 1
        end
        run.conn = RunService.Heartbeat:Connect(function(dt)
            if tapRun ~= run or not carolRunning then
                return
            end
            frameStep += (math.clamp(dt, 0.004, 0.1) - frameStep) * 0.2
            local current = Workspace:GetServerTimeNow()
            while run.index <= #run.notes do
                local i = run.index
                if not shouldFireThisFrame(current, run.notes[i], frameStep) then
                    break
                end
                run.index += 1
                if not run.verified then
                    verifyAgainstGame(run)
                end
                if current - run.notes[i] > good then
                    run.late += 1
                else
                    sendTap(run, i)
                end
            end
            if run.index > #run.notes and run.conn then
                run.conn:Disconnect()
                run.conn = nil
            end
        end)
    end

    local function pickupRunningSong(module)
        local session = readGameSession()
        if session and not session.over then
            log("Auto carol: picked up a song that was already running at " .. tostring(session.house))
            beginRun(module, table.clone(session.notes), tostring(session.house), session.hits)
        end
    end

    local function onCarolStart(data)
        local module = carolModule
        if not (carolRunning and module) then
            return
        end
        song.started, song.result = true, nil
        song.notes = computeNoteTimes(data)
        gameTap = findGameTap(module.Start) or gameTap
        if not song.notes then
            log("Auto carol: the Start payload was not understood, no taps for this song")
            return
        end
        log(string.format("Auto carol: song at %s, %d notes, the game's tap() is %s", tostring(data.House), #song.notes,
            gameTap and "reachable" or "NOT reachable (remote only, the HUD will show MISS)"))
        beginRun(module, song.notes, tostring(data.House))
    end

    local function onCarolResult(data)
        local run = tapRun
        endTapRun()
        song.result = type(data) == "table" and data or {Ok = false}
        if type(data) ~= "table" then
            return
        end
        local summary = ""
        if run then
            local sent, sum, worst = 0, 0, 0
            for _, dev in pairs(run.devs) do
                sent += 1
                sum += dev
                worst = math.max(worst, math.abs(dev))
            end
            summary = string.format(" | taps %d (game %d, remote %d, late %d), deviation mean %+.0f ms, worst %.0f ms",
                sent, run.viaGame, run.viaRemote, run.late, sent > 0 and sum / sent * 1000 or 0, worst * 1000)
        end
        local S = stats.carol
        if data.Ok then
            S.songs += 1
            S.notes += tonumber(data.Notes) or 0
            S.perfect += tonumber(data.Perfect) or 0
            S.good += tonumber(data.Good) or 0
            S.reward += tonumber(data.Reward) or 0
            S.last = tostring(data.House) .. " +" .. tostring(data.Reward)
            log(string.format("Auto carol: %s +%s angpao, %s perfect, %s good of %s%s", tostring(data.House), tostring(data.Reward),
                tostring(data.Perfect), tostring(data.Good), tostring(data.Notes), summary))
        else
            log("Auto carol: the song ended without a reward: " .. tostring(data.Reason or "no details") .. summary)
        end
    end

    local function disconnectCarolEvents()
        for _, connection in ipairs(carolConns) do
            connection:Disconnect()
        end
        table.clear(carolConns)
        carolEventsFor = nil
    end

    local function ensureCarolEvents(module)
        if carolEventsFor == module.Start then
            return
        end
        disconnectCarolEvents()
        carolEventsFor = module.Start
        carolConns[#carolConns + 1] = module.Start.OnClientEvent:Connect(onCarolStart)
        carolConns[#carolConns + 1] = module.Result.OnClientEvent:Connect(onCarolResult)
        gameTap = findGameTap(module.Start) or gameTap
        pickupRunningSong(module)
    end

    local function finishedHouses(module)
        local set = {}
        for name in string.gmatch(tostring(LocalPlayer:GetAttribute(module.Config.Attr.Done) or ""), "[^,]+") do
            set[name] = true
        end
        return set
    end

    local function nextHouse(module, fromPosition)
        local folder = Workspace:FindFirstChild(module.Config.FolderName)
        if not folder then
            return nil
        end
        local done, best, bestDistance = finishedHouses(module), nil, math.huge
        for _, part in ipairs(folder:GetChildren()) do
            if part:IsA("BasePart") and part.Name:match(module.Config.HousePattern) and not done[part.Name]
                and (failedHouses[part.Name] or 0) < os.clock() then
                local prompt = part:FindFirstChild("CarolPrompt")
                if prompt and prompt:IsA("ProximityPrompt") then
                    local distance = (part.Position - fromPosition).Magnitude
                    if distance < bestDistance then
                        best, bestDistance = part, distance
                    end
                end
            end
        end
        return best
    end

    local function triggerPrompt(prompt, attempt)
        if attempt % 2 == 1 and type(fireproximityprompt) == "function" then
            pcall(fireproximityprompt, prompt)
        else
            prompt:InputHoldBegin()
            task.wait(prompt.HoldDuration + 0.15)
            prompt:InputHoldEnd()
        end
    end

    local function carolTurn(run, module, house)
        local C = CONFIG.Carol
        local prompt = house:FindFirstChild("CarolPrompt")
        local _, _, root = getCharacterParts()
        if not (prompt and root and house.Parent) then
            return "bahay vanished"
        end
        if finishedHouses(module)[house.Name] then
            return "already done"
        end
        local origin = root.CFrame
        song.started, song.result, song.notes = false, nil, nil
        guardPosition = stats.calm.Land(house.Position + C.StandOffset, root.Parent, house.Position, prompt.MaxActivationDistance - 1.5)
        env.AutoCarolBusy = true
        setCarolStatus(run, "going to " .. house.Name)
        placeKeepingRotation(root, guardPosition)
        task.wait(C.SettleTime + stats.syncGuard.Extra())

        local outcome
        for attempt = 1, C.MaxPromptAttempts do
            if song.started or not carolActive(run) or stats.eventLock.Blocks("carol") then
                break
            end
            if prompt.Enabled then
                triggerPrompt(prompt, attempt)
            end
            local waitedFrom = os.clock()
            while not song.started and carolActive(run) and not stats.eventLock.Blocks("carol") and os.clock() - waitedFrom < C.StartWait do
                task.wait(0.1)
            end
        end

        if song.started then
            setCarolStatus(run, "singing at " .. house.Name)
            local limit = C.MaxSongSeconds
            if song.notes and #song.notes > 0 then
                limit = math.max(10, song.notes[#song.notes] - Workspace:GetServerTimeNow() + C.ResultWait)
            end
            local startedWaiting = os.clock()
            while not song.result and carolActive(run) and not stats.eventLock.Blocks("carol") and os.clock() - startedWaiting < limit do
                task.wait(0.2)
            end
            if song.result and song.result.Ok then
                outcome = "done"
                setCarolStatus(run, string.format("%s done: +%s angpao", house.Name, tostring(song.result.Reward)))
            elseif song.result then
                outcome = "no reward"
                failedHouses[house.Name] = os.clock() + C.FailCooldown
            elseif stats.eventLock.Blocks("carol") then
                outcome = "yielded"
            elseif carolActive(run) then
                outcome = "no result"
                failedHouses[house.Name] = os.clock() + C.FailCooldown
            else
                outcome = "stopped"
            end
            local settleFrom = os.clock()
            while carolActive(run) and os.clock() - settleFrom < C.AfterSongWait do
                task.wait(0.1)
            end
        else
            outcome = stats.eventLock.Blocks("carol") and "yielded" or (carolActive(run) and "no start" or "stopped")
            if outcome == "no start" then
                failedHouses[house.Name] = os.clock() + C.NoStartCooldown
            end
        end

        guardPosition = nil
        if C.ReturnToOrigin and not isStale() then
            local _, _, finalRoot = getCharacterParts()
            if finalRoot then
                stats.calm.Return(finalRoot, origin)
            end
        end
        return outcome
    end

    local function carolLoop(run)
        local C = CONFIG.Carol
        stats.carol.status = "running"
        log("Auto carol started")
        while carolActive(run) do
            local module = resolveCarol()
            local _, _, root = getCharacterParts()
            if module then
                ensureCarolEvents(module)
            end
            if not module then
                setCarolStatus(run, "event remotes not found")
            elseif not root then
                setCarolStatus(run, "no character")
            elseif Workspace:GetAttribute(module.Config.Attr.Active) ~= true then
                setCarolStatus(run, "waiting for the event")
            elseif LocalPlayer:GetAttribute(module.Config.Attr.Singing) ~= nil then
                setCarolStatus(run, "a song is already running")
            else
                local house = nextHouse(module, root.Position)
                if not house then
                    setCarolStatus(run, "no bahay available")
                elseif acquireMovement("carol", C.MovementTimeout) then
                    if stats.movementYield.hasUrgentWaiters("carol") then

                        releaseMovement("carol")
                        setCarolStatus(run, "letting a higher-priority feature go first")
                        task.wait(0.5)
                    else
                        local ok, result = pcall(carolTurn, run, module, house)
                        guardPosition = nil
                        env.AutoCarolBusy = false
                        releaseMovement("carol")
                        if not ok then
                            warn("[KarinderyaWorkers] carol error: " .. tostring(result))
                            stats.carol.failed += 1
                            failedHouses[house.Name] = os.clock() + C.FailCooldown
                            setCarolStatus(run, "error, retrying")
                        elseif result == "no start" or result == "no reward" or result == "no result" then
                            stats.carol.failed += 1
                            log("Auto carol: " .. house.Name .. " gave nothing (" .. result .. ")")
                            setCarolStatus(run, house.Name .. ": " .. result)
                        end
                    end
                else
                    setCarolStatus(run, "waiting for the other features to stop moving")
                end
            end
            local waited = 0
            while carolActive(run) and waited < C.Poll do
                task.wait(0.05)
                waited += 0.05
            end
        end
    end

    function api.Carol.Start()
        if carolRunning then
            return
        end
        carolRunning = true
        carolRun += 1

        guardConn = RunService.Heartbeat:Connect(function()
            local position = guardPosition
            if not position then
                return
            end
            if stats.eventLock.Blocks("carol") then
                return
            end
            local _, _, root = getCharacterParts()
            if root and (root.Position - position).Magnitude > CONFIG.Carol.GuardRadius then
                root.AssemblyLinearVelocity = Vector3.zero
                root.CFrame = CFrame.new(position) * (root.CFrame - root.CFrame.Position)
            end
        end)
        task.spawn(carolLoop, carolRun)
    end

    function api.Carol.Stop()
        if not carolRunning then
            return
        end
        carolRunning = false
        if guardConn then
            guardConn:Disconnect()
            guardConn = nil
        end
        disconnectCarolEvents()
        endTapRun()
        guardPosition = nil
        env.AutoCarolBusy = false
        stats.carol.status = "stopped by user"
        log(string.format("Auto carol stopped. songs=%d perfect=%d/%d angpao=%d failed=%d", stats.carol.songs, stats.carol.perfect,
            stats.carol.notes, stats.carol.reward, stats.carol.failed))
    end

    function api.Carol.IsRunning()
        return carolRunning
    end

    function api.Carol.SelfTest()
        local results = {}
        local notes = computeNoteTimes({Bpm = 96, Notes = 12, LeadIn = 4, NoteEvery = 2, Start = 1000})
        results.noteFormula = notes ~= nil and math.abs(notes[1] - 1002.5) < 1e-9 and math.abs(notes[12] - 1016.25) < 1e-9
        results.rejectsBadPayload = computeNoteTimes({Bpm = 0}) == nil and computeNoteTimes(nil) == nil
        local random = Random.new(7)
        local worst = 0
        for _ = 1, 500 do
            local target = random:NextNumber(5, 6)
            local clock, estimate = random:NextNumber(0, 1), 1 / 60
            while clock <= target + 1 do
                local dt = random:NextNumber(0.006, 0.04)
                clock += dt
                estimate += (math.clamp(dt, 0.004, 0.1) - estimate) * 0.2
                if shouldFireThisFrame(clock, target, estimate) then
                    worst = math.max(worst, math.abs(clock - target))
                    break
                end
            end
        end
        results.worstFrameErrorMs = worst * 1000
        results.framePolicyOk = worst < 0.05
        results.ok = results.noteFormula and results.rejectsBadPayload and results.framePolicyOk
        return results
    end
end

api.Events = {Xmas = {}}
do
    local XC = CONFIG.Events.Xmas
    MOVEMENT_PRIORITY.xmas = -1

    local xmasRunning = false
    local xmasRun = 0
    local gameCfg = nil
    local forcedNative = false
    local delayIndex = 1
    local tuner = nil

    local function bestDelayIndex(landAt)
        local bestI, bestD = 1, math.huge
        for i, v in ipairs(XC.HitDelays) do
            local d = math.abs(v - (landAt or 0.35))
            if d < bestD then
                bestD, bestI = d, i
            end
        end
        return bestI
    end

    stats.xmas = {status = "idle", swings = 0, hitMsgs = 0, confirmed = 0, rejected = 0, jumps = 0, fights = 0, alive = 0, twirls = 0, shots = 0,
        boxNow = 0, maxBox = 0, interval = 0.5, path = "-", hitDelay = 0, last = "", rings = {}, gunShot = 0, gunInRange = 0, toolName = "", aimed = 0}
    for i = 1, #XC.Rings + 1 do
        stats.xmas.rings[i] = {n = 0, k = 0}
    end

    local BOX_HALF_X, BOX_HALF_Y, BOX_HALF_Z, BOX_FORWARD, BOX_MARGIN = 4, 3, 5, 4, 0.3

    local function boxCovers(px, py, pz, dx, dz, gx, gy, gz)
        local rx, rz = gx - (px + dx * BOX_FORWARD), gz - (pz + dz * BOX_FORWARD)
        local along = rx * dx + rz * dz
        local side = -rx * dz + rz * dx
        return math.abs(along) <= BOX_HALF_Z - BOX_MARGIN
            and math.abs(side) <= BOX_HALF_X - BOX_MARGIN
            and math.abs(gy - py) <= BOX_HALF_Y - BOX_MARGIN
    end

    local function scoreSpot(goblins, px, py, pz, dx, dz, mode, reach)
        local score, count = 0, 0
        for i = 1, #goblins do
            local g = goblins[i]
            local covered
            if mode == "radius" then
                local ex, ez = g.x - px, g.z - pz
                covered = ex * ex + ez * ez <= reach * reach and math.abs(g.y - py) <= 6
            else
                covered = boxCovers(px, py, pz, dx, dz, g.x, g.y, g.z)
            end
            if covered then
                score += g.w
                count += 1
            end
        end
        return score, count
    end

    local function planSpot(goblins, cur, opts)
        local mode, reach = opts.mode or "game", opts.reach or 10
        local curScore, curCount = 0, 0
        if cur then
            curScore, curCount = scoreSpot(goblins, cur.x, cur.y, cur.z, cur.dx, cur.dz, mode, reach)
        end
        local n = #goblins
        if n == 0 then
            return nil, curScore, curCount
        end
        local stride = math.max(1, math.ceil(n / (opts.maxAnchors or 60)))
        local dirs = mode == "radius" and 1 or 8
        local best = nil
        for i = 1, n, stride do
            local g = goblins[i]
            local sx, sy, sz, c = 0, 0, 0, 0
            for j = 1, n do
                local o = goblins[j]
                local ex, ez = o.x - g.x, o.z - g.z
                if ex * ex + ez * ez <= 36 then
                    sx += o.x
                    sy += o.y
                    sz += o.z
                    c += 1
                end
            end
            local centers = {{g.x, g.y, g.z}, {sx / c, sy / c, sz / c}}
            for _, ctr in ipairs(centers) do
                for d = 0, dirs - 1 do
                    local a = d * (2 * math.pi / 8)
                    local dx, dz = math.cos(a), math.sin(a)
                    local px, pz = ctr[1], ctr[3]
                    if mode ~= "radius" then
                        px -= dx * BOX_FORWARD
                        pz -= dz * BOX_FORWARD
                    end
                    local score, count = scoreSpot(goblins, px, ctr[2], pz, dx, dz, mode, reach)
                    local adjusted = score
                    if cur then
                        adjusted -= 1e-4 * math.sqrt((px - cur.x) ^ 2 + (pz - cur.z) ^ 2)
                    end
                    if not best or adjusted > best.adjusted then
                        best = {px = px, py = ctr[2], pz = pz, dx = dx, dz = dz, score = score, count = count, adjusted = adjusted}
                    end
                end
            end
        end
        return best, curScore, curCount
    end

    local function shouldJump(curScore, bestScore, gain)
        return bestScore > 0 and (curScore <= 0 or bestScore >= curScore + gain)
    end

    function api.Events.Xmas.ShootRangeFor(kind)
        if kind == "thrown" then
            return math.min(XC.ShootRange or 160, CONFIG.Trident.ThrowRange or 50)
        end
        return XC.ShootRange or 160
    end

    -- Long-range planner: scan the current spot, every corner/edge past the goblin
    -- bounding box, and a ring around the goblin centroid. Score = best one-shot
    -- splash cluster (capped at MaxTargetsPerShot) in range, then goblins in range,
    -- then a small far-away bonus, minus travel so a good current spot stays put.
    function api.Events.Xmas.PlanGunSpot(goblins, curPos, character, range)
        local n = #goblins
        if n == 0 or not curPos then
            return nil, 0, 0, 0
        end
        range = range or XC.ShootRange or 160
        local splash = XC.SplashRadius or 7
        local cap = math.max(1, XC.MaxTargetsPerShot or 5)
        local cluster = {}
        local minX, maxX, minZ, maxZ, sumX, sumY, sumZ = math.huge, -math.huge, math.huge, -math.huge, 0, 0, 0
        for i = 1, n do
            local g = goblins[i]
            local c = 0
            for j = 1, n do
                local o = goblins[j]
                local ex, ey, ez = o.x - g.x, o.y - g.y, o.z - g.z
                if ex * ex + ey * ey + ez * ez <= splash * splash then
                    c += 1
                end
            end
            cluster[i] = math.min(c, cap)
            if g.x < minX then minX = g.x end
            if g.x > maxX then maxX = g.x end
            if g.z < minZ then minZ = g.z end
            if g.z > maxZ then maxZ = g.z end
            sumX, sumY, sumZ = sumX + g.x, sumY + g.y, sumZ + g.z
        end
        local cx, cy, cz = sumX / n, sumY / n, sumZ / n
        local margin = XC.CornerMargin or 55
        local midX, midZ = (minX + maxX) / 2, (minZ + maxZ) / 2
        local raw = {{curPos.X, curPos.Y, curPos.Z, true}}
        for _, pt in ipairs({
            {minX - margin, minZ - margin}, {minX - margin, maxZ + margin},
            {maxX + margin, minZ - margin}, {maxX + margin, maxZ + margin},
            {midX, minZ - margin}, {midX, maxZ + margin},
            {minX - margin, midZ}, {maxX + margin, midZ},
        }) do
            raw[#raw + 1] = {pt[1], cy, pt[2]}
        end
        for _, radius in ipairs({45, 80, 115, 145}) do
            if radius <= range then
                for step = 0, 15 do
                    local a = step * (2 * math.pi / 16)
                    raw[#raw + 1] = {cx + math.cos(a) * radius, cy, cz + math.sin(a) * radius}
                end
            end
        end

        local groundParams = character and throwRaycastParams(character) or nil
        local function groundY(x, z)
            if not groundParams then
                return cy + 3
            end
            local hit = Workspace:Raycast(Vector3.new(x, cy + 12, z), Vector3.new(0, -60, 0), groundParams)
            if hit and hit.Normal.Y > 0.6 then
                return hit.Position.Y + 3
            end
            return nil
        end

        local function scoreAt(px, py, pz)
            local bestShot, inRange, weighted, aimI, aimDist = 0, 0, 0, nil, math.huge
            for i = 1, n do
                local g = goblins[i]
                local ex, ey, ez = g.x - px, g.y - py, g.z - pz
                local dist = math.sqrt(ex * ex + ey * ey + ez * ez)
                if dist <= range then
                    inRange += 1
                    weighted += g.w
                    if cluster[i] > bestShot or (cluster[i] == bestShot and dist < aimDist) then
                        bestShot, aimI, aimDist = cluster[i], i, dist
                    end
                end
            end
            local farBonus = 0
            if bestShot > 0 then
                farBonus = math.clamp(aimDist / math.max(1, XC.MinShootDistance or 20), 0, 3) * 8
            end
            return bestShot * 1000 + math.min(inRange, 25) * 10 + weighted * 2 + farBonus, bestShot, inRange, aimI
        end

        local best, curScore, curShot, curInRange = nil, 0, 0, 0
        for _, pt in ipairs(raw) do
            local px, py, pz = pt[1], pt[2], pt[3]
            local isCurrent = pt[4] == true
            if isCurrent then
                local s, shot, inR = scoreAt(px, py, pz)
                curScore, curShot, curInRange = s, shot, inR
                best = {pos = Vector3.new(px, py, pz), score = s, shot = shot, inRange = inR, isCurrent = true}
            else
                local gy = groundY(px, pz)
                if gy then
                    local s, shot, inR, aimI = scoreAt(px, gy, pz)
                    s -= math.sqrt((px - curPos.X) ^ 2 + (pz - curPos.Z) ^ 2) * 0.15
                    if s > best.score then
                        local aim = aimI and Vector3.new(goblins[aimI].x, goblins[aimI].y, goblins[aimI].z) or Vector3.new(cx, gy, cz)
                        best = {pos = Vector3.new(px, gy, pz), score = s, shot = shot, inRange = inR, aim = aim}
                    end
                end
            end
        end
        return best, curScore, curShot, curInRange
    end

    -- Lane roamer: cluster goblins by lane (20-stud proximity), pick the lane with the
    -- best one-shot splash count, and a ground spot 30-50 studs from that lane's
    -- centroid. Stays on the current lane while it is at least as good, rotates to an
    -- equally good lane every LaneRotateSeconds, and switches immediately when another
    -- lane's shot count beats the current lane's.
    function api.Events.Xmas.PlanLaneSpot(goblins, curPos, character, range, curLeader, laneSince, now, rotateSecs, treePos)
        local n = #goblins
        if n == 0 or not curPos then
            return nil
        end
        range = range or XC.ShootRange or 160
        local splash = XC.SplashRadius or 7
        local cap = math.max(1, XC.MaxTargetsPerShot or 5)
        local treeX, treeZ
        if treePos then
            treeX, treeZ = treePos.X, treePos.Z
        else
            local ax, az = 0, 0
            for i = 1, n do
                ax += goblins[i].x
                az += goblins[i].z
            end
            treeX, treeZ = ax / n, az / n
        end
        local splashN = {}
        for i = 1, n do
            local g = goblins[i]
            local c = 0
            for j = 1, n do
                local o = goblins[j]
                local ex, ey, ez = o.x - g.x, o.y - g.y, o.z - g.z
                if ex * ex + ey * ey + ez * ez <= splash * splash then
                    c += 1
                end
            end
            splashN[i] = math.min(c, cap)
        end
        local groups = {}
        for i = 1, n do
            local g = goblins[i]
            local placed = false
            for _, grp in ipairs(groups) do
                local dx, dz = g.x - grp.sx / grp.count, g.z - grp.sz / grp.count
                if dx * dx + dz * dz <= 400 then
                    grp.members[#grp.members + 1] = i
                    grp.sx += g.x
                    grp.sy += g.y
                    grp.sz += g.z
                    grp.count += 1
                    if splashN[i] > grp.shotN then
                        grp.shotN = splashN[i]
                        grp.leader = i
                    end
                    placed = true
                    break
                end
            end
            if not placed then
                groups[#groups + 1] = {members = {i}, sx = g.x, sy = g.y, sz = g.z, count = 1, shotN = splashN[i], leader = i}
            end
        end
        for _, grp in ipairs(groups) do
            local dx, dz = grp.sx / grp.count - curPos.X, grp.sz / grp.count - curPos.Z
            grp.dist = math.sqrt(dx * dx + dz * dz)
            local tx, tz = grp.sx / grp.count - treeX, grp.sz / grp.count - treeZ
            grp.treeDist = math.sqrt(tx * tx + tz * tz)
            grp.atTree = grp.treeDist <= 26
            grp.set = {}
            for _, mi in ipairs(grp.members) do
                grp.set[goblins[mi].model] = true
            end
        end
        table.sort(groups, function(a, b)
            if a.atTree ~= b.atTree then return a.atTree end
            if a.shotN ~= b.shotN then return a.shotN > b.shotN end
            if a.count ~= b.count then return a.count > b.count end
            return a.dist < b.dist
        end)
        local best = groups[1]
        local curGroup = nil
        if curLeader then
            for _, grp in ipairs(groups) do
                if grp.set[curLeader] then
                    curGroup = grp
                    break
                end
            end
        end
        local chosen = best
        if curGroup then
            if best.atTree and not curGroup.atTree then
                -- A lane reached the tree and is attacking it: switch immediately,
                -- even if the current walking lane has a bigger splash count.
                chosen = best
            elseif curGroup.shotN >= 3 then
                local expired = rotateSecs ~= nil and laneSince ~= nil and (now - laneSince) >= rotateSecs
                if curGroup.shotN >= best.shotN and not expired then
                    chosen = curGroup
                elseif expired and not curGroup.atTree then
                    local found = false
                    for _, grp in ipairs(groups) do
                        if grp ~= curGroup and grp.shotN >= curGroup.shotN then
                            chosen = grp
                            found = true
                            break
                        end
                    end
                    if not found then
                        chosen = curGroup
                    end
                elseif expired and curGroup.atTree then
                    -- Never rotate away from tree attackers on the timer; only a
                    -- better attacking lane (handled above) takes over.
                    chosen = curGroup
                end
            end
        end
        local cx, cy, cz = chosen.sx / chosen.count, chosen.sy / chosen.count, chosen.sz / chosen.count
        local leaderG = goblins[chosen.leader]
        local groundParams = character and throwRaycastParams(character) or nil
        local function groundY(x, z)
            if not groundParams then
                return cy + 3
            end
            local hit = Workspace:Raycast(Vector3.new(x, cy + 12, z), Vector3.new(0, -60, 0), groundParams)
            if hit and hit.Normal.Y > 0.6 then
                return hit.Position.Y + 3
            end
            return nil
        end
        local function scoreSpot(px, py, pz)
            local inR = 0
            for _, mi in ipairs(chosen.members) do
                local g = goblins[mi]
                local dx, dy, dz = g.x - px, g.y - py, g.z - pz
                if dx * dx + dy * dy + dz * dz <= range * range then
                    inR += 1
                end
            end
            local dx, dy, dz = leaderG.x - px, leaderG.y - py, leaderG.z - pz
            local aimDist = math.sqrt(dx * dx + dy * dy + dz * dz)
            if aimDist > range then
                return -1, inR
            end
            return inR * 100 - math.abs(aimDist - 35) * 0.5, inR
        end
        local bestSpot, bestScore = nil, -math.huge
        local function consider(px, py, pz, bonus)
            local s, inR = scoreSpot(px, py, pz)
            if s < 0 then
                return
            end
            s += bonus or 0
            if s > bestScore then
                bestScore = s
                bestSpot = {pos = Vector3.new(px, py, pz), inRange = inR}
            end
        end
        -- Preferred sector: IN FRONT of the group while it walks toward the tree;
        -- BEHIND the group (outside the ring, shooting toward the tree) once it has
        -- reached the tree. Side spots are fallback; the opposite sector is last resort.
        local toTreeX, toTreeZ = treeX - cx, treeZ - cz
        local distTree = math.sqrt(toTreeX * toTreeX + toTreeZ * toTreeZ)
        local atTree = distTree <= 26
        local prefX, prefZ = toTreeX, toTreeZ
        if atTree then
            prefX, prefZ = -toTreeX, -toTreeZ
        end
        local prefLen = math.sqrt(prefX * prefX + prefZ * prefZ)
        if prefLen < 0.1 then
            prefX, prefZ = leaderG.dirx or 1, leaderG.dirz or 0
            prefLen = math.sqrt(prefX * prefX + prefZ * prefZ)
            if prefLen < 0.1 then
                prefX, prefZ, prefLen = 1, 0, 1
            end
        end
        prefX, prefZ = prefX / prefLen, prefZ / prefLen
        local tanX, tanZ = -prefZ, prefX
        local relX, relZ = curPos.X - cx, curPos.Z - cz
        local relDist = math.sqrt(relX * relX + relZ * relZ)
        local relDot = relDist > 0.1 and ((relX * prefX + relZ * prefZ) / relDist) or 0
        local curBonus = (relDot > 0.5 and relDist >= 12 and relDist <= 70) and 120 or 30
        consider(curPos.X, curPos.Y, curPos.Z, curBonus)
        local function candAt(px, pz, bonus)
            local gy = groundY(px, pz)
            if gy then
                consider(px, gy, pz, bonus)
            end
        end
        candAt(cx + prefX * 30, cz + prefZ * 30, 40)
        candAt(cx + prefX * 50, cz + prefZ * 50, 40)
        candAt(cx + prefX * 35 + tanX * 15, cz + prefZ * 35 + tanZ * 15, 25)
        candAt(cx + prefX * 35 - tanX * 15, cz + prefZ * 35 - tanZ * 15, 25)
        candAt(cx + tanX * 35, cz + tanZ * 35, 10)
        candAt(cx - tanX * 35, cz - tanZ * 35, 10)
        -- Farthest front: anchored near the TREE on this lane's side (30-45 studs out).
        -- While walking this is the front-most point on the lane path; once the group
        -- stops at the ring it is exactly the behind-the-group spot, same place.
        local anchorX, anchorZ = prefX, prefZ
        if not atTree then
            anchorX, anchorZ = -prefX, -prefZ
        end
        local anchorBonus = atTree and 40 or 200
        candAt(treeX + anchorX * 30, treeZ + anchorZ * 30, anchorBonus)
        candAt(treeX + anchorX * 45, treeZ + anchorZ * 45, anchorBonus - 20)
        candAt(treeX + anchorX * 34 + tanX * 15, treeZ + anchorZ * 34 + tanZ * 15, anchorBonus - 50)
        candAt(treeX + anchorX * 34 - tanX * 15, treeZ + anchorZ * 34 - tanZ * 15, anchorBonus - 50)
        if not bestSpot then
            candAt(cx - prefX * 30, cz - prefZ * 30, 0)
            candAt(cx - tanX * 50, cz - tanZ * 50, 0)
        end
        if not bestSpot then
            bestSpot = {pos = curPos, inRange = 0}
        end
        return {
            pos = bestSpot.pos,
            aim = Vector3.new(leaderG.x, leaderG.y, leaderG.z),
            shot = chosen.shotN,
            inRange = bestSpot.inRange,
            leader = goblins[chosen.leader].model,
            set = chosen.set,
        }
    end

    local function ringOf(dist, rings)
        for i = 1, #rings do
            if dist <= rings[i] then
                return i
            end
        end
        return #rings + 1
    end

    local function ringState(ring, minSamples)
        if not ring or ring.n < minSamples then
            return "unknown"
        end
        local rate = ring.k / ring.n
        if rate >= 0.5 then
            return "open"
        end
        if rate < 0.15 then
            return "closed"
        end
        return "partial"
    end

    local function ringRecord(ring, ok)
        ring.n += 1
        if ok then
            ring.k += 1
        end
        if ring.n > 60 then
            ring.n /= 2
            ring.k /= 2
        end
    end

    local function newTuner(startInterval)
        return {interval = startInterval, phase = "probe", n = 0, k = 0, lastGood = nil}
    end

    local function tunerStep(t, ok, minI, maxI, sample)
        t.n += 1
        if ok then
            t.k += 1
        end
        if t.n < sample then
            return "hold"
        end
        local rate = t.k / t.n
        t.n, t.k = 0, 0
        if t.phase == "probe" then
            if rate >= 0.8 then
                t.lastGood = t.interval
                if t.interval <= minI + 1e-9 then
                    t.phase = "locked"
                    return "locked"
                end
                t.interval = math.max(minI, t.interval * 0.85)
                return "faster"
            end
            if t.lastGood then
                t.interval = t.lastGood
                t.phase = "locked"
                return "locked"
            end
            if t.interval >= maxI - 1e-9 then
                return "failing"
            end
            t.interval = math.min(maxI, t.interval * 1.4)
            return "slower"
        end
        if rate < 0.6 then
            t.phase = "probe"
            t.lastGood = nil
            t.interval = math.min(maxI, t.interval * 1.25)
            return "slower"
        end
        return "hold"
    end

    local function finite(n)
        return type(n) == "number" and n == n and n > -1e6 and n < 1e6
    end

    local function resolveXmas()
        if not gameCfg then
            local modules = ReplicatedStorage:FindFirstChild("Modules")
            local module = modules and modules:FindFirstChild("ProtectXmasConfig")
            if not module then
                return nil
            end
            local ok, cfg = pcall(require, module)
            if not ok or type(cfg) ~= "table" or type(cfg.LiveFolderName) ~= "string"
                or type(cfg.TargetAttribute) ~= "string" or type(cfg.RemotesName) ~= "string" then
                return nil
            end
            gameCfg = cfg
        end
        local remotes = Remotes:FindFirstChild(gameCfg.RemotesName)
        local hit = remotes and remotes:FindFirstChild("Hit")
        local npc = Remotes:FindFirstChild("NPCRemotes")
        local swing = npc and npc:FindFirstChild("RunawaySwing")
        if not (hit and hit:IsA("RemoteEvent") and swing and swing:IsA("RemoteEvent")) then
            return nil
        end
        local attr = type(gameCfg.Attr) == "table" and gameCfg.Attr or {}
        return {
            folder = Workspace:FindFirstChild(gameCfg.LiveFolderName),
            hit = hit,
            swing = swing,
            swingLandAt = tonumber(gameCfg.SwingLandAt) or 0.35,
            targetAttr = gameCfg.TargetAttribute,
            hpAttr = type(attr.HP) == "string" and attr.HP or "HP",
            treeAttr = type(attr.TreeCenter) == "string" and attr.TreeCenter or nil,
        }
    end

    local function treeCenter(r)
        if not r.treeAttr then
            return nil
        end
        local value = Workspace:GetAttribute(r.treeAttr)
        if typeof(value) ~= "Vector3" then
            value = ReplicatedStorage:GetAttribute(r.treeAttr)
        end
        if typeof(value) == "Vector3" then
            return value
        end
        return nil
    end

    local function collectGoblins(r)
        local list = {}
        if not r.folder then
            return list
        end
        local tree = treeCenter(r)
        for _, model in ipairs(r.folder:GetChildren()) do
            if model:IsA("Model") and model:GetAttribute(r.targetAttr) ~= nil then
                local hp = model:GetAttribute(r.hpAttr)
                local part = getModelRoot(model)
                if part and not (type(hp) == "number" and hp <= 0) then
                    local p = part.Position
                    if finite(p.X) and finite(p.Y) and finite(p.Z) then
                        local w = 1
                        if tree and (Vector3.new(p.X, 0, p.Z) - Vector3.new(tree.X, 0, tree.Z)).Magnitude <= XC.TreeNear then
                            w = XC.TreeWeight
                        end
                        list[#list + 1] = {x = p.X, y = p.Y, z = p.Z, w = w, model = model, hp = type(hp) == "number" and hp or nil, fy = p.Y - part.Size.Y * 0.5}
                    end
                end
            end
        end
        return list
    end

    local function lookOf(root)
        local look = root.CFrame.LookVector
        local len = math.sqrt(look.X * look.X + look.Z * look.Z)
        if len < 1e-3 then
            return 1, 0
        end
        return look.X / len, look.Z / len
    end

    local weaponKey, weaponTier, weaponLabel = XC.WeaponName, 1, XC.WeaponName
    local twirlRemote = nil

    local function findToolAnywhere(name)
        local character = LocalPlayer.Character
        local held = character and character:FindFirstChild(name)
        if held and held:IsA("Tool") then return held end
        local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
        local tool = backpack and backpack:FindFirstChild(name)
        if tool and tool:IsA("Tool") then return tool end
        return nil
    end

    function api.Events.Xmas.HeldTool(character)
        local t = character and findHeldTool(character)
        if t and t:GetAttribute("WP_Preview") == true then
            return nil
        end
        return t
    end

    -- "gun" = shoot from range, "thrown" = throw from range, "melee" = swing in a box.
    function api.Events.Xmas.WeaponKind(tool)
        if not tool then
            return "melee"
        end
        if tool:GetAttribute("GunsOut") == true then
            return "gun"
        end
        if tool.Name == "SnowPistol" then
            return "gun"
        end
        if tool.Name == "CandyCane" and (tonumber(tool:GetAttribute("CaneTier")) or 1) >= 3
            and tool:GetAttribute("Transformed") == true then
            return "gun"
        end
        local thrown = RW.config("ThrowWeaponConfig")[tool.Name]
        if thrown and thrown.gunForm then
            return "gun"
        end
        local info = RW.info(tool.Name)
        if info.canThrow and not info.canSwing then
            return "thrown"
        end
        return "melee"
    end

    function api.Events.Xmas.LabelFor(tool, tier)
        if tool.Name == "CandyCane" then
            if tier >= 3 then return "CandyCane V3 (twirl+drones)" end
            if tier == 2 then return "CandyCane V2 (orbit)" end
            return "CandyCane V1"
        end
        return tool.Name
    end

    -- Always the BEST CandyCane owned (highest tier, in hand or backpack).
    -- Pan fallback only when no cane is owned at all.
    function api.Events.Xmas.ResolveWeapon(character, humanoid)
        local tool, key = nil, "CandyCane"
        local bestTier = -1
        local function consider(t)
            if t and t:IsA("Tool") and t.Name == "CandyCane" and t:GetAttribute("WP_Preview") ~= true then
                local ct = tonumber(t:GetAttribute("CaneTier")) or 1
                if ct > bestTier then
                    bestTier = ct
                    tool = t
                end
            end
        end
        if character then
            for _, t in ipairs(character:GetChildren()) do
                consider(t)
            end
        end
        local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
        if backpack then
            for _, t in ipairs(backpack:GetChildren()) do
                consider(t)
            end
        end
        if not tool then
            for _, name in ipairs({"GoldenPan", "VIPPan", "DevPan", "GoldenSpatula", "Pan", "Spatula"}) do
                local t = findToolAnywhere(name)
                if t then tool, key = t, name; break end
            end
        end
        if not tool then
            return nil
        end
        if tool.Parent ~= character then
            humanoid:EquipTool(tool)
            task.wait(0.4)
            local nowHeld = character:FindFirstChild(tool.Name)
            if nowHeld and nowHeld:IsA("Tool") then
                tool = nowHeld
            end
        end
        local tier = 0
        if tool.Name == "CandyCane" then
            tier = tonumber(tool:GetAttribute("CaneTier")) or 1
        end
        weaponKey, weaponTier, weaponLabel = key, tier, api.Events.Xmas.LabelFor(tool, tier)
        stats.xmas.toolName = tool.Name
        return tool
    end

    local function pingSeconds()
        local ok, ping = pcall(function()
            return LocalPlayer:GetNetworkPing()
        end)
        if ok and finite(ping) then
            return math.clamp(ping, 0, 1)
        end
        return 0.1
    end

    local function currentPath()
        local method = XC.Method
        if method == "native" or (method == "auto" and forcedNative) then
            return "native"
        end
        return "fast"
    end

    local function advanceFallback()
        local S = stats.xmas
        if XC.Method ~= "auto" then
            S.last = "the server accepted no swings even at the slowest pace"
            return
        end
        if delayIndex < #XC.HitDelays then
            delayIndex += 1
            tuner = newTuner(XC.SwingInterval)
            S.last = string.format("no damage: Hit now sent %.2fs after the swing", XC.HitDelays[delayIndex])
        else
            forcedNative = true
            S.last = "no damage from the direct path: using the game's own swing"
        end
        log("Events: " .. S.last)
    end

    local function onVerdict(run, ok)
        local S = stats.xmas
        if ok then
            S.confirmed += 1
        else
            S.rejected += 1
        end
        if currentPath() ~= "fast" or not XC.AutoTune or not tuner then
            return
        end
        local result = tunerStep(tuner, ok, XC.MinInterval, XC.MaxInterval, XC.VerdictSample)
        S.interval = tuner.interval
        if result == "failing" and run == xmasRun then
            advanceFallback()
        end
    end

    local function scheduleVerdict(run, r, targets, wait)
        local before, ringOfModel = {}, {}
        local seen = 0
        for i = 1, #targets do
            if targets[i].hp ~= nil then
                before[targets[i].model] = targets[i].hp
                ringOfModel[targets[i].model] = targets[i].ring
                seen += 1
            end
        end
        if seen == 0 then
            return
        end
        task.delay(wait, function()
            if not (xmasRunning and run == xmasRun and not isStale()) then
                return
            end
            local tookCount, total = 0, 0
            for model, hp in pairs(before) do
                total += 1
                local took = false
                if not model:IsDescendantOf(Workspace) then
                    took = true
                else
                    local now = model:GetAttribute(r.hpAttr)
                    if type(now) == "number" and now < hp then
                        took = true
                    end
                end
                if took then
                    tookCount += 1
                end
                local ring = stats.xmas.rings[ringOfModel[model]]
                if ring then
                    ringRecord(ring, took)
                end
            end
            -- Majority, not any: one lucky HP drop out of 5 at high speed must not
            -- fool the tuner into thinking a too-fast pace is being accepted.
            onVerdict(run, total > 0 and tookCount * 2 >= total)
        end)
    end

    local function pickTargets(goblins, root, swingNumber)
        local pos = root.Position
        local dx, dz = lookOf(root)
        local list = {}
        local probe = swingNumber % XC.ProbeEvery == 0
        local probed = {}
        local leadT = (currentPath() == "native") and 0.35 or (XC.HitDelays[delayIndex] or 0.35)
        for i = 1, #goblins do
            local g = goblins[i]
            local ex, ez = g.x - pos.X, g.z - pos.Z
            local dist = math.sqrt(ex * ex + ez * ez)
            g.ring = ringOf(dist, XC.Rings)
            local covered
            if XC.Region == "radius" then
                covered = dist <= XC.Reach and math.abs(g.y - pos.Y) <= 6
            elseif XC.Region == "learn" then
                covered = ringState(stats.xmas.rings[g.ring], XC.MinSamples) ~= "closed"
                if not covered and probe and (probed[g.ring] or 0) < 3 then
                    probed[g.ring] = (probed[g.ring] or 0) + 1
                    covered = true
                end
            else
                local gx = g.x + (g.dirx or 0) * 10 * leadT
                local gz = g.z + (g.dirz or 0) * 10 * leadT
                covered = boxCovers(pos.X, pos.Y, pos.Z, dx, dz, gx, g.y, gz)
            end
            if covered then
                list[#list + 1] = g
            end
        end
        if #list > XC.MaxHitsPerSwing then
            table.sort(list, function(a, b)
                if a.w ~= b.w then
                    return a.w > b.w
                end
                return (a.hp or 20) < (b.hp or 20)
            end)
            for i = #list, XC.MaxHitsPerSwing + 1, -1 do
                list[i] = nil
            end
        end
        return list
    end

    -- Best aim point for one shot: goblin (lead-predicted) with the most neighbours
    -- inside the splash radius. Returns aim Vector3, splash count.
    function api.Events.Xmas.PickShotAim(goblins, pos, range, kind, toolName, onlySet)
        local speed = 170
        if kind == "thrown" then
            local cfg = RW.config("ThrowWeaponConfig")[toolName]
            speed = (cfg and tonumber(cfg.speed)) or 65
        elseif kind == "gun" then
            local thrownCfg = RW.config("ThrowWeaponConfig")
            local cfg = thrownCfg[toolName] or thrownCfg["SnowPistol"]
            speed = (cfg and tonumber(cfg.speed)) or 170
        end
        local preds = {}
        for i = 1, #goblins do
            local g = goblins[i]
            if onlySet and not onlySet[g.model] then
                continue
            end
            local dx, dy, dz = g.x - pos.X, g.y - pos.Y, g.z - pos.Z
            local dist = math.sqrt(dx * dx + dy * dy + dz * dz)
            if dist <= range then
                local lead = 10 * (dist / speed)
                preds[#preds + 1] = {x = g.x + (g.dirx or 0) * lead, y = g.y, z = g.z + (g.dirz or 0) * lead, fy = g.fy or (g.y - 2)}
            end
        end
        local splashR = XC.SplashRadius or 7
        local bestAim, bestN = nil, 0
        for i = 1, #preds do
            local c = preds[i]
            local cnt = 0
            for j = 1, #preds do
                local o = preds[j]
                local ex, ey, ez = o.x - c.x, o.y - c.y, o.z - c.z
                if ex * ex + ey * ey + ez * ez <= splashR * splashR then
                    cnt += 1
                end
            end
            if cnt > bestN then
                bestN = cnt
                bestAim = c
            end
        end
        if bestAim then
            -- Cluster shots aim at the aim goblin's FEET: the ground impact splash
            -- (radius 7) covers the group and lead error far better than a shot
            -- threaded through body center height. Lone targets still aim center.
            local aimY = bestN >= 2 and (bestAim.fy or bestAim.y) or bestAim.y
            return Vector3.new(bestAim.x, aimY, bestAim.z), bestN
        end
        return nil, 0
    end

    function api.Events.Xmas.RingText()
        local parts, from = {}, 0
        for i = 1, #XC.Rings + 1 do
            local ring = stats.xmas.rings[i]
            local to = XC.Rings[i]
            local label = to and string.format("%d-%d", from, to) or string.format("%d+", from)
            parts[#parts + 1] = string.format("%s: %s %d/%d", label, ringState(ring, XC.MinSamples), math.floor(ring.k + 0.5), math.floor(ring.n + 0.5))
            from = to or from
        end
        return table.concat(parts, " | ")
    end

    local function swingOnce(run, r, tool, targets)
        local S = stats.xmas
        S.swings += 1
        local path = currentPath()
        S.path = path
        local ping = pingSeconds()
        if path == "native" then
            tool:Activate()
            S.hitMsgs += #targets
            scheduleVerdict(run, r, targets, 0.45 + ping * 2)
            return
        end
        local delayS = XC.HitDelays[delayIndex] or 0
        S.hitDelay = delayS
        local guid = HttpService:GenerateGUID(false)
        r.swing:FireServer(weaponKey, guid)
        local function sendHits()
            if not (xmasRunning and run == xmasRun) then
                return
            end
            for i = 1, #targets do
                local model = targets[i].model
                if model.Parent then
                    r.hit:FireServer(model, "melee", weaponKey, guid)
                    S.hitMsgs += 1
                end
            end
        end
        if delayS <= 0 then
            sendHits()
        else
            task.delay(delayS, sendHits)
        end
        scheduleVerdict(run, r, targets, delayS + 0.35 + ping * 2)
    end

    local function xmasLoop(run)
        local S = stats.xmas
        local function active()
            return xmasRunning and run == xmasRun and not isStale()
        end
        local haveLock, origin, tool = false, nil, nil
        local emptySince = nil
        local nextSwing, settleUntil = 0, 0
        local nextShoot = 0

        local followTarget = nil
        local followDir = nil
        local followSince = 0
        local lastStepAt = os.clock()
        local planBest, planAt, planAdoptedAt = nil, 0, 0
        local planGunBest, planGunAt = nil, 0
        local laneLeader, laneSince, laneSet = nil, 0, nil
        local transforming, lastTransformTry = false, 0
        local gobCache, gobCacheAt = {}, 0
        local lastTwirlSent = 0
        local lastFollowPos = setmetatable({}, {__mode = "k"})

        local function finishFight()
            if haveLock then
                local _, humanoid, root = getCharacterParts()
                if XC.ReturnToOrigin and origin and root then
                    stats.calm.Return(root, origin)
                end
                releaseMovement("xmas")
                haveLock = false
            end
            origin, tool = nil, nil
        end

        log("Events: protect the tree started")
        while active() do
            local r = resolveXmas()
            if not r then
                S.status = "event remotes not found"
                task.wait(2)
                continue
            end
            if r.folder then
                stats.eventLock.goblinFolder = r.folder.Name
            end

            local goblins
            do
                local scanAt = os.clock()
                if scanAt - gobCacheAt >= 0.1 then
                    gobCache = collectGoblins(r)
                    gobCacheAt = scanAt
                    for _, g in ipairs(gobCache) do
                        local prev = lastFollowPos[g.model]
                        if prev then
                            local age = scanAt - prev.at
                            if age > 0.05 and age < 2 then
                                local move = Vector3.new(g.x - prev.pos.X, 0, g.z - prev.pos.Z)
                                if move.Magnitude > 0.05 and move.Magnitude / age > 0.5 then
                                    g.dirx, g.dirz = move.Unit.X, move.Unit.Z
                                else
                                    g.dirx, g.dirz = 0, 0
                                end
                            end
                        end
                        lastFollowPos[g.model] = {pos = Vector3.new(g.x, g.y, g.z), at = scanAt}
                    end
                end
                goblins = gobCache
            end
            S.alive = #goblins
            if #goblins == 0 then
                if haveLock then
                    emptySince = emptySince or os.clock()
                    if os.clock() - emptySince >= XC.EndGrace then
                        finishFight()
                        emptySince = nil
                    end
                else
                    S.status = "waiting for goblins (the event is not running)"
                end
                task.wait(XC.IdlePoll)
                continue
            end
            emptySince = nil

            if haveLock and stats.movementYield.shouldYield("xmas") then

                finishFight()
                S.status = "yielded to a rain"
                task.wait(0.5)
                continue
            end

            local character, humanoid, root = getCharacterParts()
            if not character then
                S.status = "no character"
                if haveLock then
                    releaseMovement("xmas")
                    haveLock, origin, tool = false, nil, nil
                end
                task.wait(0.5)
                continue
            end
            if not haveLock then
                S.status = "waiting for a movement turn"
                if not acquireMovement("xmas", XC.MovementTimeout) then
                    continue
                end
                haveLock = true
                origin = root.CFrame
                S.fights += 1
                nextSwing, settleUntil, nextShoot = 0, 0, 0
                followTarget, followDir = nil, nil
                followSince, lastStepAt = 0, os.clock()
                planBest, planAt, planAdoptedAt, lastTwirlSent = nil, 0, 0, 0
                planGunBest, planGunAt, tool = nil, 0, nil
                laneLeader, laneSince, laneSet = nil, 0, nil
                transforming, lastTransformTry = false, 0
                gobCache, gobCacheAt = {}, 0
                if not active() then
                    break
                end
            end
            if not tool or tool.Parent ~= character then
                tool = api.Events.Xmas.ResolveWeapon(character, humanoid)
                if not tool then
                    S.status = "no CandyCane or Pan in the Backpack"
                    task.wait(1)
                    continue
                end
                character, humanoid, root = getCharacterParts()
                if not root then
                    continue
                end
            end

            local kind = api.Events.Xmas.WeaponKind(tool)
            local ranged = XC.ShootV3 ~= false and (kind == "gun" or kind == "thrown")
            if ranged then
                S.path = kind
            end
            if tool.Name == "CandyCane" then
                local ct = tonumber(tool:GetAttribute("CaneTier")) or weaponTier
                if ct ~= weaponTier then
                    weaponTier = ct
                    weaponLabel = api.Events.Xmas.LabelFor(tool, ct)
                end
            end

            -- V3 cane: keep it transformed (gun form). Re-transforms after any
            -- interference (unequip by another feature/mechanic resets the form on
            -- re-equip). ensureForm itself never re-presses while Inspecting and
            -- respects its 10s press cooldown; attempts here are throttled to 2s.
            if tool.Name == "CandyCane" and weaponTier >= 3 and tool.Parent == character
                and tool:GetAttribute("Transformed") ~= true and tool:GetAttribute("Inspecting") ~= true
                and not transforming and os.clock() - lastTransformTry > 2 then
                transforming = true
                lastTransformTry = os.clock()
                local caneTool = tool
                task.spawn(function()
                    pcall(RW.ensureForm, caneTool, true)
                    transforming = false
                end)
            end

            -- Twirl is OFF by default. The old code fired it every 1-2s whenever TwirlAt
            -- was missing/flickered, re-triggering the transform animation non-stop even
            -- though the cane was already twirled/transformed. When enabled it only fires
            -- for a real cane, only on a real stale server timestamp, at most once per window.
            if XC.Twirl and tool.Name == "CandyCane" and weaponTier >= 2 and tool.Parent == character then
                local twWindow = weaponTier >= 3 and 3.15 or 3.8
                local tw = tool:GetAttribute("TwirlAt")
                if type(tw) == "number" and Workspace:GetServerTimeNow() - tw > twWindow - 0.5
                    and os.clock() - lastTwirlSent >= twWindow then
                    twirlRemote = twirlRemote or Remotes:FindFirstChild("CandyCaneTwirl")
                    if twirlRemote and pcall(function() twirlRemote:FireServer() end) then
                        lastTwirlSent = os.clock()
                        S.twirls = (S.twirls or 0) + 1
                    end
                end
            end

            local now = os.clock()
            local dt = math.clamp(now - lastStepAt, 0, 0.1)
            lastStepAt = now

            local curDirX, curDirZ = 0, 1
            if followDir then
                curDirX, curDirZ = followDir.X, followDir.Z
            end
            local cur = {x = root.Position.X, y = root.Position.Y, z = root.Position.Z, dx = curDirX, dz = curDirZ}

            if ranged then
                -- Roam lanes: TP to the best lane's shooting spot, shoot that lane's
                -- group as it walks, rotate to the next lane on the lane timer or
                -- immediately when another lane's shot count beats the current lane.
                if now - planGunAt >= (XC.GunReplan or 0.5) then
                    planGunAt = now
                    local cand = api.Events.Xmas.PlanLaneSpot(goblins, root.Position, character, api.Events.Xmas.ShootRangeFor(kind), laneLeader, laneSince, now, XC.LaneRotateSeconds or 5, treeCenter(r))
                    if cand then
                        S.gunShot, S.gunInRange = cand.shot, cand.inRange
                        if cand.leader ~= laneLeader then
                            laneLeader, laneSince, laneSet = cand.leader, now, cand.set
                        end
                        if (cand.pos - root.Position).Magnitude > 4 then
                            local aimP = cand.aim or cand.pos
                            teleportTo(root, cand.pos, Vector3.new(aimP.X, cand.pos.Y, aimP.Z))
                            local fd = Vector3.new(aimP.X - cand.pos.X, 0, aimP.Z - cand.pos.Z)
                            if fd.Magnitude > 0.1 then
                                followDir = fd.Unit
                            end
                            S.jumps += 1
                            settleUntil = now + XC.SettleTime + stats.syncGuard.Extra()
                        end
                    end
                end
            else
                if not planBest or now - planAt >= 0.1 then
                    local cand, curScore, curCount = planSpot(goblins, cur, {mode = "game", maxAnchors = 60})
                    if cand and (not planBest or curCount <= 0 or cand.score >= curScore + 1 or now - planAdoptedAt >= 0.5) then
                        planBest = cand
                        planAdoptedAt = now
                    end
                    planAt = now
                end
                local best = planBest
                if best then
                    local faceDx, faceDz = best.dx, best.dz
                    followDir = Vector3.new(faceDx, 0, faceDz)
                    local stand = Vector3.new(best.px, best.py, best.pz)
                    local facePoint = Vector3.new(best.px + faceDx * 10, best.py, best.pz + faceDz * 10)
                    local delta = stand - root.Position
                    if delta.Magnitude > (XC.FollowTeleportDistance or 40) then
                        teleportTo(root, stand, facePoint)
                        S.jumps += 1
                        settleUntil = now + XC.SettleTime + stats.syncGuard.Extra()
                    elseif delta.Magnitude > 0.05 then
                        local stepLen = (XC.FollowSpeed or 60) * math.max(dt, 0.01)
                        local newPos = delta.Magnitude <= stepLen and stand or root.Position + delta.Unit * stepLen
                        root.CFrame = CFrame.lookAt(newPos, Vector3.new(facePoint.X, newPos.Y, facePoint.Z))
                        root.AssemblyLinearVelocity = Vector3.zero
                        root.AssemblyAngularVelocity = Vector3.zero
                    end
                end
            end

            now = os.clock()
            if not ranged and now >= settleUntil and now >= nextSwing then
                local targets = pickTargets(goblins, root, S.swings)
                S.boxNow = #targets
                if #targets > S.maxBox then
                    S.maxBox = #targets
                end
                if #targets > 0 then
                    local path = currentPath()
                    local interval
                    if path == "native" then
                        interval = XC.NativeInterval
                    elseif XC.AutoTune and tuner then
                        interval = tuner.interval
                    else
                        interval = XC.SwingInterval
                    end
                    S.interval = interval
                    nextSwing = now + interval
                    swingOnce(run, r, tool, targets)
                end
            end

            if ranged and tool.Parent == character and now >= nextShoot and now >= settleUntil then
                local aim, bestN = api.Events.Xmas.PickShotAim(goblins, root.Position, api.Events.Xmas.ShootRangeFor(kind), kind, tool.Name, laneSet)
                if aim then
                    S.gunShot = bestN
                    local flat = Vector3.new(aim.X - root.Position.X, 0, aim.Z - root.Position.Z)
                    if flat.Magnitude > 0.5 then
                        root.CFrame = CFrame.lookAt(root.Position, root.Position + flat)
                    end
                    local cd = XC.ShootInterval or 0.45
                    local twCfgAll = RW.config("ThrowWeaponConfig")
                    local gunCfg = twCfgAll[tool.Name] or twCfgAll["SnowPistol"]
                    if gunCfg and tonumber(gunCfg.cooldown) then
                        cd = math.max(cd, tonumber(gunCfg.cooldown))
                    end
                    nextShoot = now + cd
                    local hooked = installMouseHook()
                    local readsBefore = aimState.reads
                    if hooked then
                        aimState.point = aim
                    end
                    if pcall(function() tool:Activate() end) then
                        S.shots = (S.shots or 0) + 1
                    end
                    if hooked then
                        -- Hold the spoofed aim point until the gun actually reads it
                        -- (same pattern as Trident throws). Clearing it instantly made
                        -- the gun fall back to the real mouse aim a frame later.
                        local shotStart = os.clock()
                        while xmasRunning and run == xmasRun and aimState.reads == readsBefore
                            and os.clock() - shotStart < 0.35 do
                            local na = api.Events.Xmas.PickShotAim(goblins, root.Position, api.Events.Xmas.ShootRangeFor(kind), kind, tool.Name, laneSet)
                            if na then
                                aimState.point = na
                            end
                            task.wait()
                        end
                        aimState.point = nil
                        if aimState.reads > readsBefore then
                            S.aimed = (S.aimed or 0) + 1
                            S._aimFails = 0
                        else
                            S._aimFails = (S._aimFails or 0) + 1
                            if S._aimFails >= 3 then
                                -- Hook flag claims installed but nothing reads it: force reinstall next shot.
                                aimState.hooked = false
                                S._aimFails = 0
                            end
                        end
                    end
                end
            end
            if now - (S._statusAt or 0) >= 0.25 then
                S._statusAt = now
                if ranged then
                    S.status = string.format("fighting (%s, %s): %d goblins, best shot hits %d, %d in range | shots %d aimed %d", weaponLabel, kind, S.alive, S.gunShot or 0, S.gunInRange or 0, S.shots or 0, S.aimed or 0)
                else
                    S.status = string.format("fighting (%s): %d goblins, %d in reach, %s swing every %.2fs | shots %d", weaponLabel, S.alive, S.boxNow, S.path, S.interval, S.shots or 0)
                end
            end
            task.wait(0.03)
        end
        finishFight()
        if not xmasRunning then
            S.status = "stopped by user"
        end
        log(string.format("Events: protect the tree stopped. fights=%d swings=%d confirmed=%d rejected=%d jumps=%d", S.fights, S.swings,
            S.confirmed, S.rejected, S.jumps))
    end

    function api.Events.Xmas.ListWeapons()
        local names, seen = {}, {}
        local function scan(container)
            if not container then
                return
            end
            for _, tool in ipairs(container:GetChildren()) do
                if tool:IsA("Tool") and tool:GetAttribute("WP_Preview") ~= true and not seen[tool.Name] then
                    seen[tool.Name] = true
                    names[#names + 1] = tool.Name
                end
            end
        end
        scan(LocalPlayer.Character)
        scan(LocalPlayer:FindFirstChildOfClass("Backpack"))
        table.sort(names)
        return names
    end

    function api.Events.Xmas.Start()
        if xmasRunning then
            return
        end
        xmasRunning = true
        xmasRun += 1
        stats.eventLock.xmasOn = true
        forcedNative = false
        delayIndex = bestDelayIndex(gameCfg and tonumber(gameCfg.SwingLandAt) or 0.35)
        tuner = newTuner(math.clamp(XC.SwingInterval, XC.MinInterval, XC.MaxInterval))
        stats.xmas.interval = tuner.interval
        stats.xmas.status = "starting"
        stats.xmas.last = ""
        task.spawn(xmasLoop, xmasRun)
    end

    function api.Events.Xmas.Stop()
        if not xmasRunning then
            return
        end
        xmasRunning = false
        stats.eventLock.xmasOn = false
        stats.xmas.status = "stopping"
        pcall(function()
            local camera = Workspace.CurrentCamera
            if camera and camera.CameraType == Enum.CameraType.Scriptable then
                camera.CameraType = Enum.CameraType.Custom
            end
        end)
    end

    function api.Events.Xmas.IsRunning()
        return xmasRunning
    end

    function api.Events.Xmas.ResetTuner()
        forcedNative = false
        delayIndex = bestDelayIndex(gameCfg and tonumber(gameCfg.SwingLandAt) or 0.35)
        tuner = newTuner(math.clamp(XC.SwingInterval, XC.MinInterval, XC.MaxInterval))
        stats.xmas.interval = tuner.interval
    end

    function api.Events.Xmas.SelfTest()
        local results = {}
        results.boxInside = boxCovers(0, 0, 0, 1, 0, 4, 0, 0) and boxCovers(0, 0, 0, 1, 0, 8.6, 0, 2.5) and not boxCovers(0, 0, 0, 1, 0, 8.8, 0, 2.5)
        results.boxEdges = (not boxCovers(0, 0, 0, 1, 0, 9.5, 0, 0)) and (not boxCovers(0, 0, 0, 1, 0, 4, 0, 4)) and (not boxCovers(0, 0, 0, 1, 0, 4, 5, 0))
        results.boxRotated = boxCovers(0, 0, 0, 0, 1, 0, 0, 4) and not boxCovers(0, 0, 0, 0, 1, 4, 0, 0)

        local cluster = {}
        for i = 1, 12 do
            cluster[#cluster + 1] = {x = 100 + (i % 4) * 1.5, y = 1, z = 50 + math.floor(i / 4) * 1.5, w = 1}
        end
        cluster[#cluster + 1] = {x = -80, y = 1, z = -80, w = 1}
        local best, curScore = planSpot(cluster, {x = 0, y = 1, z = 0, dx = 1, dz = 0}, {})
        results.plannerFindsCluster = best ~= nil and best.count >= 12 and curScore == 0 and shouldJump(curScore, best.score, 2)
        results.plannerStaysWhenGood = best ~= nil and not shouldJump(best.score, best.score, 2)
        local single = planSpot({{x = 5, y = 1, z = 5, w = 1}}, nil, {mode = "radius", reach = 10})
        results.radiusMode = single ~= nil and single.count == 1
        results.emptyList = (planSpot({}, nil, {})) == nil

        local gunCluster = {}
        for i = 1, 6 do
            gunCluster[#gunCluster + 1] = {x = 300 + (i % 3) * 2, y = 4, z = 180 + (i % 2) * 2, w = 1}
        end
        local gunBest, gunCurScore, gunCurShot = api.Events.Xmas.PlanGunSpot(gunCluster, Vector3.new(0, 4, 0), nil, 160)
        results.gunPlannerFindsSpot = gunBest ~= nil and gunBest.shot >= 5 and gunCurShot == 0 and gunBest.score > gunCurScore
        local gunStay, gunStayScore, gunStayShot = api.Events.Xmas.PlanGunSpot(gunCluster, Vector3.new(300, 4, 180), nil, 160)
        results.gunPlannerStaysWhenGood = gunStayShot >= 5 and gunStayScore >= gunBest.score - 60

        local laneGob, laneLeaderA = {}, nil
        for i = 1, 5 do
            local mA = {}
            if i == 1 then laneLeaderA = mA end
            laneGob[#laneGob + 1] = {x = 100 + (i % 3) * 2, y = 4, z = 50 + (i % 2) * 2, w = 1, model = mA}
        end
        for i = 1, 5 do
            laneGob[#laneGob + 1] = {x = -100 + (i % 3) * 2, y = 4, z = -50 + (i % 2) * 2, w = 1, model = {}}
        end
        local laneCand = api.Events.Xmas.PlanLaneSpot(laneGob, Vector3.new(0, 4, 0), nil, 160, nil, 0, 0, 5, Vector3.new(0, 4, 0))
        results.lanePlannerFindsGroup = laneCand ~= nil and laneCand.shot >= 5 and laneCand.pos ~= nil
        local laneCand2 = api.Events.Xmas.PlanLaneSpot(laneGob, Vector3.new(101, 4, 51), nil, 160, laneLeaderA, 0, 100, 5, Vector3.new(0, 4, 0))
        results.lanePlannerRotates = laneCand2 ~= nil and laneCand2.leader ~= laneLeaderA
        local laneFront = api.Events.Xmas.PlanLaneSpot(laneGob, Vector3.new(95, 4, 48), nil, 160, nil, 0, 0, 5, Vector3.new(0, 4, 0))
        results.laneFrontWhileWalking = laneFront ~= nil and laneFront.pos.X < 102 and laneFront.pos.Z < 52
        local ringGob = {}
        for i = 1, 5 do
            ringGob[#ringGob + 1] = {x = 16 + (i % 3) * 2, y = 4, z = (i % 2) * 2, w = 1, model = {}}
        end
        local laneBack = api.Events.Xmas.PlanLaneSpot(ringGob, Vector3.new(200, 4, 0), nil, 160, nil, 0, 0, 5, Vector3.new(0, 4, 0))
        results.laneBackAtTree = laneBack ~= nil and laneBack.pos.X > 18
        local laneTreeFront = api.Events.Xmas.PlanLaneSpot(laneGob, Vector3.new(200, 4, 200), nil, 160, nil, 0, 0, 5, Vector3.new(0, 4, 0))
        results.laneTreeAnchoredFront = laneTreeFront ~= nil
            and math.sqrt(laneTreeFront.pos.X ^ 2 + laneTreeFront.pos.Z ^ 2) <= 55
        local threatGob, threatLeaderRing = {}, nil
        for i = 1, 5 do
            local mm = {}
            if i == 1 then threatLeaderRing = mm end
            threatGob[#threatGob + 1] = {x = 100 + (i % 3) * 2, y = 4, z = 50 + (i % 2) * 2, w = 1, model = i == 1 and laneLeaderA or mm}
        end
        for i = 1, 3 do
            local mm = i == 1 and threatLeaderRing or {}
            threatGob[#threatGob + 1] = {x = 16 + (i % 2) * 2, y = 4, z = (i % 2) * 2, w = 1, model = mm}
        end
        local threatCand = api.Events.Xmas.PlanLaneSpot(threatGob, Vector3.new(101, 4, 51), nil, 160, laneLeaderA, 98, 100, 5, Vector3.new(0, 4, 0))
        results.laneThreatPriority = threatCand ~= nil and threatCand.leader == threatLeaderRing
        local feetAim, feetN = api.Events.Xmas.PickShotAim(
            {{x = 100, y = 10, z = 50, fy = 8, w = 1}, {x = 102, y = 10, z = 51, fy = 8, w = 1}, {x = 101, y = 10, z = 53, fy = 8, w = 1}},
            Vector3.new(90, 10, 50), 160, "gun", "CandyCane")
        results.feetAimForCluster = feetAim ~= nil and feetN >= 2 and feetAim.Y == 8
        local soloAim = api.Events.Xmas.PickShotAim(
            {{x = 100, y = 10, z = 50, fy = 8, w = 1}}, Vector3.new(90, 10, 50), 160, "gun", "CandyCane")
        results.centerAimForSolo = soloAim ~= nil and soloAim.Y == 10

        local rings = {10, 20, 40}
        results.ringBands = ringOf(5, rings) == 1 and ringOf(10, rings) == 1 and ringOf(25, rings) == 3 and ringOf(500, rings) == 4
        local band = {n = 0, k = 0}
        local unknownFirst = ringState(band, 8) == "unknown"
        for _ = 1, 10 do
            ringRecord(band, true)
        end
        local openNow = ringState(band, 8) == "open"
        local closing = {n = 0, k = 0}
        for _ = 1, 10 do
            ringRecord(closing, false)
        end
        results.ringStates = unknownFirst and openNow and ringState(closing, 8) == "closed"
        local fading = {n = 0, k = 0}
        for _ = 1, 200 do
            ringRecord(fading, false)
        end
        for _ = 1, 60 do
            ringRecord(fading, true)
        end
        results.ringCanReopen = ringState(fading, 8) ~= "closed"
        local sims = {}
        for _, cooldown in ipairs({0.3, 0.5, 0.15}) do
            local t = newTuner(0.5)
            local clock, lastAccepted, state = 0, -1e9, "hold"
            for _ = 1, 400 do
                local accepted = clock - lastAccepted >= cooldown
                if accepted then
                    lastAccepted = clock
                end
                state = tunerStep(t, accepted, 0.08, 1.0, 6)
                clock += t.interval
            end
            sims[#sims + 1] = t.interval >= cooldown - 1e-9 and t.interval <= cooldown * 1.2
        end
        results.tunerFindsCooldown = sims[1] and sims[2] and sims[3]
        local deaf = newTuner(0.5)
        local verdict
        for _ = 1, 200 do
            verdict = tunerStep(deaf, false, 0.08, 1.0, 6)
            if verdict == "failing" then
                break
            end
        end
        results.tunerReportsFailure = verdict == "failing"
        results.ok = results.boxInside and results.boxEdges and results.boxRotated and results.plannerFindsCluster
            and results.plannerStaysWhenGood and results.radiusMode and results.emptyList
            and results.gunPlannerFindsSpot and results.gunPlannerStaysWhenGood
            and results.lanePlannerFindsGroup and results.lanePlannerRotates
            and results.laneFrontWhileWalking and results.laneBackAtTree and results.laneTreeAnchoredFront
            and results.feetAimForCluster and results.centerAimForSolo and results.laneThreatPriority
            and results.tunerFindsCooldown
            and results.tunerReportsFailure and results.ringBands and results.ringStates and results.ringCanReopen
        return results
    end
end

api.AdminAbuse = (function()
    local AA = CONFIG.AdminAbuse
    local Modules = ReplicatedStorage:FindFirstChild("Modules")
    local module = {Rain = {}, Gift = {}, Double = {}, Piso = {}, ShopDeals = {}, MerchantDeals = {}}

    stats.adminRain = {collected = 0, skipped = 0, rejected = 0, hops = 0, standConsumed = 0, stallExits = 0, removedEvent = 0, syncDropped = 0, waiting = 0, status = "idle"}
    stats.adminGift = {collected = 0, skipped = 0, rejected = 0, hops = 0, standConsumed = 0, stallExits = 0, removedEvent = 0, syncDropped = 0, confirmed = 0, waiting = 0, status = "idle"}
    stats.adminDouble = {used = 0, status = "idle", active = false, count = 0}
    stats.adminPiso = {bought = 0, spent = 0, failed = 0, status = "idle", last = ""}
    stats.adminShop = {bought = 0, spent = 0, failed = 0, status = "idle", last = ""}
    stats.adminMerchant = {bought = 0, spent = 0, failed = 0, status = "idle", last = ""}

    local function invoke(remote, timeout, ...)
        local args = table.pack(...)
        local done, results = false, nil
        task.spawn(function()
            results = table.pack(pcall(function()
                return remote:InvokeServer(table.unpack(args, 1, args.n))
            end))
            done = true
        end)
        local deadline = os.clock() + timeout
        while not done and os.clock() < deadline do
            task.wait(0.05)
        end
        if not done then
            return false, "timed out"
        end
        return table.unpack(results, 1, results.n)
    end

    local function makeCollector(spec)
        local C = AA[spec.key]
        local S = spec.stats
        local self = {}
        local running, loopAlive, confirmAlive = false, false, false
        local gifts, giftCount = {}, 0
        local conns = {}
        local rewardTick = 0
        local remotes = nil
        local runningAttr = spec.runningAttr
        local clusterRadius = C.ClusterRadius
        local rollSeconds = 3
        local lastSync = 0
        local syncBusy = false
        local pendingRewards, pendingSince = 0, 0
        local confirmButton, lastClick = nil, 0

        local function resolve()
            if spec.remotesOverride then
                return spec.remotesOverride
            end
            local folder = Remotes:FindFirstChild(spec.remotes)
            if not folder then
                return nil
            end
            local function pick(name, class)
                local inst = folder:FindFirstChild(name)
                return (inst and inst:IsA(class)) and inst or nil
            end
            local found = {
                collect = pick("Collect", "RemoteEvent"),
                getGifts = pick("GetGifts", "RemoteFunction"),
                spawned = pick("Spawned", "RemoteEvent"),
                removed = pick("Removed", "RemoteEvent"),
                reward = pick("Reward", "RemoteEvent"),
                confirm = pick("Confirm", "RemoteEvent"),
            }
            if not (found.collect and found.getGifts and found.spawned and found.removed and found.reward) then
                return nil
            end
            return found
        end

        local function readGameConfig()
            local cfgModule = Modules and spec.configModule and Modules:FindFirstChild(spec.configModule)
            if not cfgModule then
                return
            end
            local ok, cfg = pcall(require, cfgModule)
            if not ok or type(cfg) ~= "table" then
                return
            end
            if type(cfg.RunningAttribute) == "string" then
                runningAttr = cfg.RunningAttribute

                if spec.owner == "adminrain" then
                    stats.eventLock.rainAttr = runningAttr
                elseif spec.owner == "admingift" then
                    stats.eventLock.giftAttr = runningAttr
                end
            end
            if type(cfg.RollSeconds) == "number" then
                rollSeconds = cfg.RollSeconds
            end
            if type(cfg.PickupRadius) == "number" then

                local reach = cfg.PickupRadius + (type(cfg.ServerPickupSlack) == "number" and cfg.ServerPickupSlack or 0)
                clusterRadius = math.max(cfg.PickupRadius - 1, math.min(C.ClusterRadius, reach - 2))
            end
        end

        local function eventLive()
            return Workspace:GetAttribute(runningAttr) == true
        end

        local function addRecord(record)
            if type(record) ~= "table" or type(record.Id) ~= "number" or typeof(record.Position) ~= "Vector3" then
                return
            end
            if gifts[record.Id] then
                return
            end
            gifts[record.Id] = {
                Id = record.Id,
                Pos = record.Position,
                LandAt = tonumber(record.LandAt) or 0,
                skipUntil = 0,
            }
            giftCount += 1
        end

        local function removeId(id, bySync)
            if gifts[id] then
                gifts[id] = nil
                giftCount -= 1
                if bySync then
                    S.syncDropped = (S.syncDropped or 0) + 1
                else
                    S.removedEvent = (S.removedEvent or 0) + 1
                end
            end
        end

        local function clearAll()
            S.removedEvent = (S.removedEvent or 0) + giftCount
            table.clear(gifts)
            giftCount = 0
        end

        local function sync()
            if syncBusy or not remotes then
                return
            end
            syncBusy = true
            local okRun, err = pcall(function()
                local ok, list = invoke(remotes.getGifts, 3)
                if not ok or type(list) ~= "table" then
                    return
                end
                local present = {}
                for _, record in ipairs(list) do
                    if type(record) == "table" and type(record.Id) == "number" then
                        present[record.Id] = true
                        addRecord(record)
                    end
                end
                for id in pairs(gifts) do
                    if not present[id] then
                        removeId(id, true)
                    end
                end
            end)
            syncBusy = false
            if not okRun then
                warn("[KarinderyaWorkers] " .. spec.label .. " sync error: " .. tostring(err))
            end
        end

        local function disconnectAll()
            for _, connection in ipairs(conns) do
                pcall(function()
                    connection:Disconnect()
                end)
            end
            table.clear(conns)
        end

        local function connectAll()
            disconnectAll()
            table.insert(conns, remotes.spawned.OnClientEvent:Connect(function(list)
                if type(list) ~= "table" then
                    return
                end
                for _, record in ipairs(list) do
                    addRecord(record)
                end
            end))
            table.insert(conns, remotes.removed.OnClientEvent:Connect(function(arg)
                if arg == "all" then
                    clearAll()
                elseif type(arg) == "table" then
                    for _, id in ipairs(arg) do
                        removeId(id)
                    end
                end
            end))
            table.insert(conns, remotes.reward.OnClientEvent:Connect(function()
                rewardTick += 1
                S.collected += 1
                if spec.autoConfirm then
                    pendingRewards += 1
                    if pendingRewards == 1 then
                        pendingSince = os.clock()
                    end
                end
            end))
            table.insert(conns, Workspace:GetAttributeChangedSignal(runningAttr):Connect(function()
                if Workspace:GetAttribute(runningAttr) == true then
                    task.spawn(sync)
                end
            end))
        end

        local function anyLanded()
            local serverNow = Workspace:GetServerTimeNow()
            local clock = os.clock()
            for _, gift in pairs(gifts) do
                if gift.LandAt <= serverNow and gift.skipUntil <= clock then
                    return true
                end
            end
            return false
        end

        local function bestStand(fromPos)
            local serverNow = Workspace:GetServerTimeNow()
            local clock = os.clock()
            local landed = {}
            for _, gift in pairs(gifts) do
                if gift.LandAt <= serverNow and gift.skipUntil <= clock then
                    landed[#landed + 1] = gift
                end
            end
            if #landed == 0 then
                return nil
            end
            local candidates = {}
            for _, gift in ipairs(landed) do
                candidates[#candidates + 1] = gift.Pos
            end
            local bestPos, bestSet, bestCount, bestOldest, bestDist
            for _, pos in ipairs(candidates) do
                local set, oldest = {}, math.huge
                for _, gift in ipairs(landed) do
                    if (gift.Pos - pos).Magnitude <= clusterRadius then
                        set[#set + 1] = gift
                        if gift.LandAt < oldest then
                            oldest = gift.LandAt
                        end
                    end
                end
                local dist = (pos - fromPos).Magnitude
                if not bestPos or #set > bestCount
                    or (#set == bestCount and (oldest < bestOldest or (oldest == bestOldest and dist < bestDist))) then
                    bestPos, bestSet, bestCount, bestOldest, bestDist = pos, set, #set, oldest, dist
                end
            end
            return bestPos, bestSet
        end

        local function pickupStand(root, centerPos, covered)
            placeKeepingRotation(root, stats.calm.Land(centerPos + C.StandOffset, root.Parent, centerPos, 8))
            task.wait()
            local guard = stats.syncGuard
            local deadline = os.clock() + (C.AttemptSeconds or 2.5)
            local stall = C.StallSeconds or 0.7
            local lastProgress = os.clock()
            local present = #covered
            local function recount()
                local n = 0
                for _, gift in ipairs(covered) do
                    if gifts[gift.Id] then
                        n += 1
                    end
                end
                return n
            end
            local stalled = false
            while present > 0 and running and not isStale() and root.Parent and os.clock() < deadline do
                if os.clock() - lastProgress >= stall then
                    stalled = true
                    break
                end
                local tickBefore = rewardTick
                local sentAt = os.clock()
                for _, gift in ipairs(covered) do
                    if gifts[gift.Id] then
                        remotes.collect:FireServer(gift.Id)
                    end
                end
                local rejected, paid = false, false
                local pollEnd = math.min(deadline, sentAt + (C.ResendGap or 0.12))
                while os.clock() < pollEnd do
                    if not running or isStale() or not root.Parent then
                        break
                    end
                    if guard.RejectedSince(sentAt) then
                        rejected = true
                        break
                    end
                    if rewardTick > tickBefore then
                        paid = true
                        break
                    end
                    if recount() < present then
                        break
                    end
                    task.wait()
                end
                local nowPresent = recount()
                if nowPresent < present then
                    present = nowPresent
                    lastProgress = os.clock()
                elseif paid then
                    lastProgress = os.clock()
                end
                if present == 0 then
                    break
                end
                if rejected or guard.RejectedSince(sentAt) then
                    S.rejected = (S.rejected or 0) + 1
                    task.wait(0.05)
                end
            end
            local consumed, leftover = 0, {}
            for _, gift in ipairs(covered) do
                if gifts[gift.Id] then
                    leftover[#leftover + 1] = gift
                else
                    consumed += 1
                end
            end
            S.standConsumed = (S.standConsumed or 0) + consumed
            if stalled then
                S.stallExits = (S.stallExits or 0) + 1
            end
            return consumed, leftover
        end

        local function session()
            local _, _, root = getCharacterParts()
            if not root then
                return 0, 0
            end
            local origin = root.CFrame
            local startedAt = os.clock()
            local collected, failed = 0, 0
            while running and not isStale() do

                local cap = eventLive() and (C.ActiveSessionSeconds or C.MaxSessionSeconds) or C.MaxSessionSeconds
                if collected + failed > 0 and os.clock() - startedAt >= cap then
                    break
                end
                local _, _, nowRoot = getCharacterParts()
                if nowRoot ~= root then
                    return collected, failed
                end

                local centerPos, covered = bestStand(root.Position)
                if not centerPos then
                    break
                end
                S.hops = (S.hops or 0) + 1
                local ok, consumedCount, leftover = pcall(pickupStand, root, centerPos, covered)
                if ok and type(consumedCount) == "number" then
                    collected += consumedCount
                    if leftover and #leftover > 0 then
                        failed += 1
                        S.skipped += #leftover
                        for _, gift in ipairs(leftover) do
                            gift.skipUntil = os.clock() + (C.RepickDelay or 2.5)
                        end
                    end
                else
                    if not ok then
                        warn("[KarinderyaWorkers] " .. spec.label .. " error: " .. tostring(consumedCount))
                    end
                    failed += 1
                    S.skipped += #covered
                    for _, gift in ipairs(covered) do
                        gift.skipUntil = os.clock() + (C.RepickDelay or 2.5)
                    end
                end
            end
            if C.ReturnToOrigin and not isStale() then
                local _, _, finalRoot = getCharacterParts()
                if finalRoot == root then
                    stats.calm.Return(root, origin)
                end
            end
            return collected, failed
        end

        local function loop()
            loopAlive = true
            S.status = "watching"
            log(spec.label .. " collector started")
            while running and not isStale() do
                local clock = os.clock()
                if clock - lastSync >= C.ResyncSeconds and (Workspace:GetAttribute(runningAttr) == true or giftCount > 0) then
                    lastSync = clock
                    task.spawn(sync)
                end
                S.waiting = giftCount
                local _, _, root = getCharacterParts()
                if not root then
                    task.wait(0.5)
                elseif not anyLanded() then
                    task.wait(C.IdlePoll)
                elseif acquireMovement(spec.owner, C.MovementTimeout) then
                    S.status = "collecting"
                    local ok, collected = pcall(session)
                    releaseMovement(spec.owner)
                    S.status = "watching"
                    if not ok then
                        warn("[KarinderyaWorkers] " .. spec.label .. " error: " .. tostring(collected))
                        task.wait(0.5)
                    else
                        task.wait(C.SessionGap)
                    end
                else
                    task.wait(0.05)
                end
            end
            loopAlive = false
            S.waiting = giftCount
            S.status = "stopped"
            log(spec.label .. " collector stopped. paid=" .. S.collected .. " skipped=" .. S.skipped)
        end

        local function findConfirmButton()
            if confirmButton and confirmButton.Parent then
                return confirmButton
            end
            local gui = LocalPlayer:FindFirstChild("PlayerGui")
            local found = gui and gui:FindFirstChild("GiftConfirm", true)
            confirmButton = (found and found:IsA("GuiButton")) and found or nil
            return confirmButton
        end

        local function pressButton(button)
            if type(getconnections) ~= "function" then
                return false
            end
            local ok, list = pcall(getconnections, button.Activated)
            if not ok or type(list) ~= "table" then
                return false
            end
            local pressed = false
            for _, connection in ipairs(list) do
                if pcall(connection.Fire, connection) then
                    pressed = true
                end
            end
            return pressed
        end

        local function confirmLoop()
            confirmAlive = true
            while running and not isStale() do
                task.wait(0.15)
                local button = findConfirmButton()
                if button and button.Visible then
                    if os.clock() - lastClick >= 0.35 and pressButton(button) then
                        lastClick = os.clock()
                        pendingRewards = math.max(0, pendingRewards - 1)
                        S.confirmed += 1
                    end
                elseif pendingRewards > 0 and remotes.confirm and os.clock() - pendingSince > rollSeconds + C.ConfirmFallbackExtra + (button and 5 or 0) then
                    remotes.confirm:FireServer()
                    pendingRewards -= 1
                    pendingSince = os.clock()
                    S.confirmed += 1
                end
            end
            confirmAlive = false
        end

        function self.Start()
            if running then
                return
            end
            local found = resolve()
            if not found then
                S.status = "remotes not found"
                log(spec.label .. ": remotes not found, collector not started")
                return
            end
            remotes = found
            readGameConfig()
            running = true

            if spec.owner == "adminrain" then
                stats.eventLock.rainOn = true
            elseif spec.owner == "admingift" then
                stats.eventLock.giftOn = true
            end
            pendingRewards = 0
            connectAll()
            task.spawn(sync)
            if not loopAlive then
                task.spawn(loop)
            end
            if spec.autoConfirm and not confirmAlive then
                task.spawn(confirmLoop)
            end
        end

        function self.Stop()
            if not running then
                return
            end
            running = false
            if spec.owner == "adminrain" then
                stats.eventLock.rainOn = false
            elseif spec.owner == "admingift" then
                stats.eventLock.giftOn = false
            end
            disconnectAll()
            clearAll()
            S.waiting = 0
            if not loopAlive then
                S.status = "stopped"
            end
        end

        function self.IsRunning()
            return running
        end

        function self.IsEventActive()
            return Workspace:GetAttribute(runningAttr) == true
        end

        return self
    end

    local rain = makeCollector({
        key = "Rain", owner = "adminrain", label = "Ang Pao Rain",
        remotes = "GiftRainRemotes", configModule = "GiftRainConfig", runningAttr = "GiftRainRunning",
        stats = stats.adminRain,
    })
    local gift = makeCollector({
        key = "Gift", owner = "admingift", label = "Gift Rain",
        remotes = "SantaSleighRemotes", configModule = "SantaSleighConfig", runningAttr = "SantaSleighRunning",
        stats = stats.adminGift, autoConfirm = true,
    })
    for _, name in ipairs({"Start", "Stop", "IsRunning", "IsEventActive"}) do
        module.Rain[name] = rain[name]
        module.Gift[name] = gift[name]
    end

    do
        local DC = AA.Double
        local DS = stats.adminDouble
        local running, loopAlive = false, false
        local useRemote = nil
        local function doubleLoop()
            loopAlive = true
            DS.status = "watching"
            while running and not isStale() do
                local count = tonumber(LocalPlayer:GetAttribute("AngpaoPotionCount")) or 0
                local boostEnd = tonumber(LocalPlayer:GetAttribute("AngpaoBoostEndTime")) or 0
                local active = boostEnd > Workspace:GetServerTimeNow()
                DS.count = count
                DS.active = active
                local rainLive = Workspace:GetAttribute(stats.eventLock.rainAttr) == true
                if rainLive and not active and count > 0 then
                    useRemote = useRemote or Remotes:FindFirstChild("UseBoostEvent")
                    if useRemote and useRemote:IsA("RemoteEvent") then
                        if pcall(function() useRemote:FireServer("AngpaoPotion") end) then
                            DS.used += 1
                            DS.status = "used x2 Angpao potion"
                            task.wait(DC.SettleAfterUse or 1.5)
                        else
                            DS.status = "use failed (remote error)"
                            task.wait(2)
                        end
                    else
                        DS.status = "UseBoostEvent not found"
                        task.wait(2)
                    end
                elseif rainLive then
                    DS.status = active and "x2 active" or "no potions left"
                    task.wait(DC.Poll or 1)
                else
                    DS.status = "waiting for Ang Pao Rain"
                    task.wait(DC.Poll or 1)
                end
            end
            loopAlive = false
            DS.status = "stopped"
        end
        function module.Double.Start()
            if running then return end
            running = true
            if not loopAlive then task.spawn(doubleLoop) end
        end
        function module.Double.Stop()
            running = false
            if not loopAlive then DS.status = "stopped" end
        end
        function module.Double.IsRunning()
            return running
        end
        function module.Double.IsEventActive()
            return Workspace:GetAttribute(stats.eventLock.rainAttr) == true
        end
    end

    local PC = AA.Piso
    local PS = stats.adminPiso
    local pisoRunning, pisoLoopAlive, pisoRestocked = false, false, false
    local pisoRemotes = nil
    local pisoConns = {}

    local function resolvePiso()
        local folder = Remotes:FindFirstChild("PisoRemotes")
        if not folder then
            return nil
        end
        local stockRemote = folder:FindFirstChild("GetPisoStock")
        local buyRemote = folder:FindFirstChild("BuyPisoItem")
        local restockEvent = folder:FindFirstChild("PisoRestocked")
        if not (stockRemote and stockRemote:IsA("RemoteFunction") and buyRemote and buyRemote:IsA("RemoteFunction")) then
            return nil
        end
        return {
            stock = stockRemote,
            buy = buyRemote,
            restocked = (restockEvent and restockEvent:IsA("RemoteEvent")) and restockEvent or nil,
        }
    end

    local function fetchStock(r)
        local ok, result = invoke(r.stock, PC.CallTimeout)
        if ok and type(result) == "table" and type(result.Items) == "table" then
            return result
        end
        return nil
    end

    local function stockSignature(stock)
        local parts = {}
        for _, item in ipairs(stock.Items) do
            if type(item) == "table" then
                parts[#parts + 1] = tostring(item.Category) .. "/" .. tostring(item.Key) .. "=" .. tostring(item.Stock)
            end
        end
        return table.concat(parts, "|")
    end

    local function buyPass(r, stock, failures, shouldStop)
        local bought, failed = 0, 0
        for _, item in ipairs(stock.Items) do
            local price = type(item) == "table" and tonumber(item.Price) or nil
            if price and price >= 1 and price <= PC.MaxPrice and type(item.Stock) == "number" and item.Stock > 0
                and type(item.Category) == "string" and type(item.Key) == "string" then
                local id = item.Category .. "/" .. item.Key
                for _ = 1, item.Stock do
                    if shouldStop() or (failures[id] or 0) >= PC.MaxFailuresPerItem then
                        break
                    end
                    local ok, success, message = invoke(r.buy, PC.CallTimeout, item.Category, item.Key)
                    local name = tostring(item.Name or item.Key)
                    if ok and success then
                        bought += 1
                        PS.bought += 1
                        PS.spent += price
                        PS.last = "bought " .. name
                        log("Piso Deals: bought " .. name .. " for " .. price)
                    else
                        failed += 1
                        PS.failed += 1
                        failures[id] = (failures[id] or 0) + 1
                        local reason = ok and message or success
                        PS.last = name .. ": " .. tostring(reason or "refused")
                        log("Piso Deals: could not buy " .. name .. " (" .. tostring(reason or "refused") .. ")")
                    end
                    task.wait(PC.BuyDelay)
                end
            end
        end
        return bought, failed
    end

    local function pisoSleep(seconds)
        pisoRestocked = false
        local deadline = os.clock() + seconds
        while pisoRunning and not isStale() and not pisoRestocked and os.clock() < deadline do
            task.wait(0.2)
        end
    end

    local function pisoLoop()
        pisoLoopAlive = true
        local failures, signature = {}, ""
        PS.status = "watching"
        log("Piso Deals buyer started (buys event items up to " .. PC.MaxPrice .. ")")
        local function shouldStop()
            return not pisoRunning or isStale()
        end
        while pisoRunning and not isStale() do
            local r = pisoRemotes or resolvePiso()
            local waitFor = PC.RetryDelay
            if not r then
                PS.status = "remotes not found"
            else
                pisoRemotes = r
                local stock = fetchStock(r)
                if not stock then
                    PS.status = "stock unavailable"
                elseif stock.IsActive == false then
                    PS.status = "Piso Deals is not running"
                    waitFor = PC.InactivePoll
                else
                    local sig = stockSignature(stock)
                    if sig ~= signature then
                        signature = sig
                        failures = {}
                    end
                    PS.status = "buying"
                    local _, failed = buyPass(r, stock, failures, shouldStop)
                    PS.status = "watching"
                    if failed > 0 then
                        failures = {}
                    else
                        waitFor = math.clamp((tonumber(stock.TimeRemaining) or 0) + 1, 1, PC.MaxWait)
                    end
                end
            end
            pisoSleep(waitFor)
            if pisoRestocked then
                task.wait(0.3)
            end
        end
        pisoLoopAlive = false
        PS.status = "stopped"
        log("Piso Deals buyer stopped. bought=" .. PS.bought .. " failed=" .. PS.failed)
    end

    function module.Piso.Start()
        if pisoRunning then
            return
        end
        local r = resolvePiso()
        if not r then
            PS.status = "remotes not found"
            log("Piso: remotes not found, buyer not started")
            return
        end
        pisoRemotes = r
        pisoRunning = true
        for _, connection in ipairs(pisoConns) do
            pcall(function()
                connection:Disconnect()
            end)
        end
        table.clear(pisoConns)
        if r.restocked then
            table.insert(pisoConns, r.restocked.OnClientEvent:Connect(function()
                pisoRestocked = true
            end))
        end
        if not pisoLoopAlive then
            task.spawn(pisoLoop)
        end
    end

    function module.Piso.Stop()
        if not pisoRunning then
            return
        end
        pisoRunning = false
        for _, connection in ipairs(pisoConns) do
            pcall(function()
                connection:Disconnect()
            end)
        end
        table.clear(pisoConns)
        if not pisoLoopAlive then
            PS.status = "stopped"
        end
    end

    function module.Piso.IsRunning()
        return pisoRunning
    end

    function module.Piso.BuyNow()
        local r = pisoRemotes or resolvePiso()
        if not r then
            return 0, 0, "Piso remotes not found"
        end
        local stock = fetchStock(r)
        if not stock then
            return 0, 0, "stock unavailable"
        end
        if stock.IsActive == false then
            return 0, 0, "Piso Deals is not running"
        end
        local bought, failed = buyPass(r, stock, {}, isStale)
        if bought == 0 and failed == 0 then
            return 0, 0, "nothing up to â‚±" .. PC.MaxPrice .. " right now"
        end
        return bought, failed, nil
    end

    local SC = AA.ShopDeals
    local SS = stats.adminShop
    local shopRunning, shopLoopAlive, shopRestocked = false, false, false
    local shopRemotes = nil
    local shopConns = {}
    local shopConfigs = nil
    local SHOP_CATEGORIES = {"Tables", "Chairs", "Stoves", "Paints", "Materials", "Tiles"}
    local SHOP_CONFIG_NAMES = {
        Tables = "TableConfig", Chairs = "ChairConfig", Stoves = "StoveConfig",
        Paints = "PaintConfig", Materials = "MaterialConfig", Tiles = "TileConfig",
    }

    local function resolveShop()
        local folder = Remotes:FindFirstChild("ShopRemotes")
        if not folder then
            return nil
        end
        local stockRemote = folder:FindFirstChild("GetShopInfo")
        local buyRemote = folder:FindFirstChild("BuyFurniture")
        local restockEvent = folder:FindFirstChild("ShopRestocked")
        if not (stockRemote and stockRemote:IsA("RemoteFunction") and buyRemote and buyRemote:IsA("RemoteFunction")) then
            return nil
        end
        return {
            stock = stockRemote,
            buy = buyRemote,
            restocked = (restockEvent and restockEvent:IsA("RemoteEvent")) and restockEvent or nil,
        }
    end

    local function shopConfig(category)
        shopConfigs = shopConfigs or {}
        local cached = shopConfigs[category]
        if cached ~= nil then
            return cached or nil
        end
        local name = SHOP_CONFIG_NAMES[category]
        local cfgModule = (Modules and name) and Modules:FindFirstChild(name) or nil
        local cfg = nil
        if cfgModule then
            local ok, loaded = pcall(require, cfgModule)
            if ok and type(loaded) == "table" then
                cfg = loaded
            end
        end
        shopConfigs[category] = cfg or false
        return cfg
    end

    local function shopPrice(category, key)
        local cfg = shopConfig(category)
        local entry = cfg and cfg[key]
        if type(entry) ~= "table" then
            return nil
        end
        local price
        if category == "Paints" or category == "Materials" or category == "Tiles" then
            price = tonumber(entry.Cost)
        else
            price = tonumber(entry.Price)
        end
        if category == "Tiles" and price and entry.Remover ~= true
            and Workspace:GetAttribute("PisoSaleTiles") == true then
            price = 1
        end
        return price
    end

    local function shopName(category, key)
        local cfg = shopConfig(category)
        local entry = cfg and cfg[key]
        return (type(entry) == "table" and entry.Name) or key
    end

    local function fetchShop(r)
        local ok, result = invoke(r.stock, SC.CallTimeout)
        if ok and type(result) == "table" then
            return result
        end
        return nil
    end

    local function shopSignature(info)
        local parts = {}
        for _, category in ipairs(SHOP_CATEGORIES) do
            for _, item in ipairs(info[category] or {}) do
                if type(item) == "table" then
                    parts[#parts + 1] = category .. "/" .. tostring(item.Key) .. "="
                        .. tostring(item.Stock) .. "@" .. tostring(shopPrice(category, item.Key))
                end
            end
        end
        return table.concat(parts, "|")
    end

    local function shopBuyPass(r, info, failures, shouldStop)
        local bought, failed = 0, 0
        for _, category in ipairs(SHOP_CATEGORIES) do
            for _, item in ipairs(info[category] or {}) do
                local stock = type(item) == "table" and tonumber(item.Stock) or 0
                local price = type(item) == "table" and type(item.Key) == "string" and shopPrice(category, item.Key) or nil
                if stock and stock > 0 and price and price >= 1 and price <= SC.MaxPrice then
                    local id = category .. "/" .. item.Key
                    local name = shopName(category, item.Key)
                    for _ = 1, stock do
                        if shouldStop() or (failures[id] or 0) >= SC.MaxFailuresPerItem then
                            break
                        end
                        local ok, success, message = invoke(r.buy, SC.CallTimeout, item.SystemType, category, item.Key, price)
                        if ok and success then
                            bought += 1
                            SS.bought += 1
                            SS.spent += price
                            SS.last = "bought " .. name
                            log("Shop: bought " .. name .. " for " .. price)
                        else
                            failed += 1
                            SS.failed += 1
                            failures[id] = (failures[id] or 0) + 1
                            local reason = ok and message or success
                            SS.last = name .. ": " .. tostring(reason or "refused")
                            log("Shop: could not buy " .. name .. " (" .. tostring(reason or "refused") .. ")")
                        end
                        task.wait(SC.BuyDelay)
                    end
                end
            end
        end
        return bought, failed
    end

    local function shopSleep(seconds)
        shopRestocked = false
        local deadline = os.clock() + seconds
        while shopRunning and not isStale() and not shopRestocked and os.clock() < deadline do
            task.wait(0.2)
        end
    end

    local function shopLoop()
        shopLoopAlive = true
        local failures, signature = {}, ""
        SS.status = "watching"
        log("Shop deals buyer started (buys shop items up to " .. SC.MaxPrice .. ")")
        local function shouldStop()
            return not shopRunning or isStale()
        end
        while shopRunning and not isStale() do
            local r = shopRemotes or resolveShop()
            local waitFor = SC.RetryDelay
            if not r then
                SS.status = "remotes not found"
            else
                shopRemotes = r
                local info = fetchShop(r)
                if not info then
                    SS.status = "shop unavailable"
                else
                    local sig = shopSignature(info)
                    if sig ~= signature then
                        signature = sig
                        failures = {}
                    end
                    SS.status = "buying"
                    local _, failed = shopBuyPass(r, info, failures, shouldStop)
                    SS.status = "watching"
                    if failed > 0 then
                        failures = {}
                    else
                        waitFor = SC.MaxWait
                    end
                end
            end
            shopSleep(waitFor)
            if shopRestocked then
                task.wait(0.3)
            end
        end
        shopLoopAlive = false
        SS.status = "stopped"
        log("Shop deals buyer stopped. bought=" .. SS.bought .. " failed=" .. SS.failed)
    end

    function module.ShopDeals.Start()
        if shopRunning then
            return
        end
        local r = resolveShop()
        if not r then
            SS.status = "remotes not found"
            log("Shop deals: remotes not found, buyer not started")
            return
        end
        shopRemotes = r
        shopRunning = true
        for _, connection in ipairs(shopConns) do
            pcall(function()
                connection:Disconnect()
            end)
        end
        table.clear(shopConns)
        if r.restocked then
            table.insert(shopConns, r.restocked.OnClientEvent:Connect(function()
                shopRestocked = true
            end))
        end
        if not shopLoopAlive then
            task.spawn(shopLoop)
        end
    end

    function module.ShopDeals.Stop()
        if not shopRunning then
            return
        end
        shopRunning = false
        for _, connection in ipairs(shopConns) do
            pcall(function()
                connection:Disconnect()
            end)
        end
        table.clear(shopConns)
        if not shopLoopAlive then
            SS.status = "stopped"
        end
    end

    function module.ShopDeals.IsRunning()
        return shopRunning
    end

    function module.ShopDeals.BuyNow()
        local r = shopRemotes or resolveShop()
        if not r then
            return 0, 0, "Shop remotes not found"
        end
        local info = fetchShop(r)
        if not info then
            return 0, 0, "shop unavailable"
        end
        local bought, failed = shopBuyPass(r, info, {}, isStale)
        if bought == 0 and failed == 0 then
            return 0, 0, "nothing up to â‚±" .. SC.MaxPrice .. " right now"
        end
        return bought, failed, nil
    end

    local MC = AA.MerchantDeals
    local MS = stats.adminMerchant
    local merchantRunning, merchantLoopAlive, merchantUpdated = false, false, false
    local merchantRemotes = nil
    local merchantConns = {}

    local function resolveMerchant()
        local folder = Remotes:FindFirstChild("MerchantRemotes")
        if not folder then
            return nil
        end
        local stockRemote = folder:FindFirstChild("GetMerchantStock")
        local buyRemote = folder:FindFirstChild("BuyMerchantItem")
        local updateEvent = folder:FindFirstChild("MerchantStockUpdated")
        if not (stockRemote and stockRemote:IsA("RemoteFunction") and buyRemote and buyRemote:IsA("RemoteFunction")) then
            return nil
        end
        return {
            stock = stockRemote,
            buy = buyRemote,
            updated = (updateEvent and updateEvent:IsA("RemoteEvent")) and updateEvent or nil,
        }
    end

    local function fetchMerchantStock(r)
        local ok, result = invoke(r.stock, MC.CallTimeout)
        if ok and type(result) == "table" then
            return result
        end
        return nil
    end

    local function merchantSignature(stock)
        local parts = {}
        for _, item in ipairs(stock) do
            if type(item) == "table" then
                parts[#parts + 1] = tostring(item.Category) .. "/" .. tostring(item.Key) .. "="
                    .. tostring(item.Stock) .. "@" .. tostring(item.Price) .. (item.Owned and "!" or "")
            end
        end
        return table.concat(parts, "|")
    end

    local function merchantBuyPass(r, stock, failures, shouldStop)
        local bought, failed, stockCount = 0, 0, 0
        for _, item in ipairs(stock) do
            local count = type(item) == "table" and tonumber(item.Stock) or 0
            local price = type(item) == "table" and tonumber(item.Price) or nil
            if count and count > 0 then
                stockCount += count
            end
            if price and price >= 1 and price <= MC.MaxPrice and count and count > 0
                and item.Owned ~= true and type(item.Key) == "string" then
                local id = tostring(item.Category) .. "/" .. item.Key
                local name = tostring(item.Name or item.Key)
                for _ = 1, count do
                    if shouldStop() or (failures[id] or 0) >= MC.MaxFailuresPerItem then
                        break
                    end
                    local ok, success, message = invoke(r.buy, MC.CallTimeout, item.Key)
                    if ok and success then
                        bought += 1
                        MS.bought += 1
                        MS.spent += price
                        MS.last = "bought " .. name
                        log("Merchant: bought " .. name .. " for " .. price)
                    else
                        failed += 1
                        MS.failed += 1
                        failures[id] = (failures[id] or 0) + 1
                        local reason = ok and message or success
                        MS.last = name .. ": " .. tostring(reason or "refused")
                        log("Merchant: could not buy " .. name .. " (" .. tostring(reason or "refused") .. ")")
                    end
                    task.wait(MC.BuyDelay)
                end
            end
        end
        return bought, failed, stockCount
    end

    local function merchantSleep(seconds)
        merchantUpdated = false
        local deadline = os.clock() + seconds
        while merchantRunning and not isStale() and not merchantUpdated and os.clock() < deadline do
            task.wait(0.2)
        end
    end

    local function merchantLoop()
        merchantLoopAlive = true
        local failures, signature = {}, ""
        MS.status = "watching"
        log("Merchant deals buyer started (buys merchant items up to " .. MC.MaxPrice .. ")")
        local function shouldStop()
            return not merchantRunning or isStale()
        end
        while merchantRunning and not isStale() do
            local r = merchantRemotes or resolveMerchant()
            local waitFor = MC.RetryDelay
            if not r then
                MS.status = "remotes not found"
            else
                merchantRemotes = r
                local stock = fetchMerchantStock(r)
                if not stock then
                    MS.status = "stock unavailable"
                else
                    local sig = merchantSignature(stock)
                    if sig ~= signature then
                        signature = sig
                        failures = {}
                    end
                    MS.status = "buying"
                    local _, failed, stockCount = merchantBuyPass(r, stock, failures, shouldStop)
                    if stockCount > 0 then
                        MS.status = "watching"
                        if failed > 0 then
                            failures = {}
                        else
                            waitFor = MC.MaxWait
                        end
                    else
                        MS.status = "merchant has no stock"
                        waitFor = MC.InactivePoll
                    end
                end
            end
            merchantSleep(waitFor)
            if merchantUpdated then
                task.wait(0.3)
            end
        end
        merchantLoopAlive = false
        MS.status = "stopped"
        log("Merchant deals buyer stopped. bought=" .. MS.bought .. " failed=" .. MS.failed)
    end

    function module.MerchantDeals.Start()
        if merchantRunning then
            return
        end
        local r = resolveMerchant()
        if not r then
            MS.status = "remotes not found"
            log("Merchant deals: remotes not found, buyer not started")
            return
        end
        merchantRemotes = r
        merchantRunning = true
        for _, connection in ipairs(merchantConns) do
            pcall(function()
                connection:Disconnect()
            end)
        end
        table.clear(merchantConns)
        if r.updated then
            table.insert(merchantConns, r.updated.OnClientEvent:Connect(function()
                merchantUpdated = true
            end))
        end
        if not merchantLoopAlive then
            task.spawn(merchantLoop)
        end
    end

    function module.MerchantDeals.Stop()
        if not merchantRunning then
            return
        end
        merchantRunning = false
        for _, connection in ipairs(merchantConns) do
            pcall(function()
                connection:Disconnect()
            end)
        end
        table.clear(merchantConns)
        if not merchantLoopAlive then
            MS.status = "stopped"
        end
    end

    function module.MerchantDeals.IsRunning()
        return merchantRunning
    end

    function module.MerchantDeals.BuyNow()
        local r = merchantRemotes or resolveMerchant()
        if not r then
            return 0, 0, "Merchant remotes not found"
        end
        local stock = fetchMerchantStock(r)
        if not stock then
            return 0, 0, "stock unavailable"
        end
        local bought, failed, stockCount = merchantBuyPass(r, stock, {}, isStale)
        if stockCount == 0 then
            return 0, 0, "merchant has no stock"
        end
        if bought == 0 and failed == 0 then
            return 0, 0, "nothing up to â‚±" .. MC.MaxPrice .. " right now"
        end
        return bought, failed, nil
    end

    function module.StopAll()
        module.Rain.Stop()
        module.Double.Stop()
        module.Gift.Stop()
        module.Piso.Stop()
        module.ShopDeals.Stop()
        module.MerchantDeals.Stop()
    end

    module.Internal = {MakeCollector = makeCollector, Invoke = invoke}

    return module
end)()

CONFIG.AutoQuest = {
    Enabled = false,
    ClaimQuests = false,
    ClaimChests = false,
    DoQuests = false,
    CollectTrash = false,
    UseGrocery = false,
    PollSeconds = 20,
    Tick = 1,
    InvokeTimeout = 8,
    ReadRetrySeconds = 5,
    ClaimRetrySeconds = 6,
    ClaimMaxFailures = 4,
    ClaimSlowRetry = 60,
    ClaimGap = 0.6,
    ClaimDebounceRetry = 1,
    Trash = {
        SpawnerName = "GlobalTrashSpawner",
        PromptAttribute = "IsTrash",
        CounterAttribute = "Permit_TrashCollected",
        StandOffset = Vector3.new(0, 3, 2),
        CameraOffsets = {Vector3.new(0, 4, 6), Vector3.new(6, 4, 0), Vector3.new(0, 4, -6), Vector3.new(-6, 4, 0)},
        SettleTime = 0.2,
        AimSettle = 0.2,
        BeginConfirm = 0.6,
        HoldPadding = 0.3,
        TriggerGrace = 0.6,
        MaxPerTrip = 5,
        MaxFailuresPerTrip = 2,
        SkipSeconds = 20,
        MovementTimeout = 15,
        RetryDelay = 3,
        Poll = 0.5,
    },
}

stats.quest = {status = "idle", claimed = 0, chests = 0, failed = 0, trash = 0, trashFailed = 0, trashStatus = "idle", last = "", features = "", lines = {}}

api.AutoQuest = (function()
    local module = {}
    local Q = CONFIG.AutoQuest
    local S = stats.quest

    local running = false
    local runId = 0
    local started = {}
    local suppressed = {}
    local trashWanted = false
    local savedCamera = nil
    local trashSkip = setmetatable({}, {__mode = "k"})

    local FEATURE_GROUPS = {assign = "Assign", serve = "Serve", wash = "Wash", ihaw = "Ihaw", grocery = "Grocery", trident = "Trident", angpao = "Angpao"}
    local STAT_PLAN = {
        Serve = {features = {"assign", "serve", "grocery"}, text = "seating and serving"},
        Dishes = {features = {"assign", "serve", "wash", "grocery"}, text = "serving and washing"},
        Ihaw = {features = {"assign", "ihaw", "grocery"}, text = "cooking ihaw"},
        Runaway = {features = {"trident"}, text = "catching runaways"},
        AngpaoPickup = {features = {"angpao"}, text = "collecting ang pao"},
        Playtime = {features = {}, text = "just stay in the game"},
        Trash = {features = {}, trash = true, text = "sweeping trash"},
    }

    local SYSTEMS = {
        {name = "Christmas", remotes = "ChristmasQuestRemotes", config = "ChristmasQuestConfig",
            isActive = function() return Workspace:GetAttribute("ChristmasTreeActive") == true end},
        {name = "Halloween", remotes = "HalloweenRemotes", config = "HalloweenQuestConfig",
            isActive = function() return ReplicatedStorage:GetAttribute("HalloweenActive") == true end},
    }
    local runtimes = {}
    for _, sys in ipairs(SYSTEMS) do
        runtimes[#runtimes + 1] = {sys = sys, state = nil, stateAt = 0, nextRead = 0, dirty = true, conn = nil, remotes = nil,
            cfg = nil, retryAt = {}, failCount = {}, statCache = {}, busy = false}
    end

    local function active(run)
        return running and run == runId and not isStale()
    end

    local function invoke(remote, timeout, ...)
        local args = table.pack(...)
        local done, packed = false, nil
        task.spawn(function()
            packed = table.pack(pcall(remote.InvokeServer, remote, table.unpack(args, 1, args.n)))
            done = true
        end)
        local waited = 0
        while not done and waited < timeout do
            task.wait(0.05)
            waited += 0.05
        end
        if not done then
            return false, "timeout"
        end
        return table.unpack(packed, 1, packed.n)
    end

    local function featureOn(id)
        local group = api[FEATURE_GROUPS[id]]
        return group ~= nil and type(group.IsRunning) == "function" and group.IsRunning() and true or false
    end

    local function resolve(rt)
        if rt.remotes then
            return rt.remotes
        end
        local folder = Remotes:FindFirstChild(rt.sys.remotes)
        if not folder then
            return nil
        end
        local getQuests = folder:FindFirstChild("GetQuests")
        local claimQuest = folder:FindFirstChild("ClaimQuest")
        local claimChest = folder:FindFirstChild("ClaimChest")
        local updated = folder:FindFirstChild("QuestsUpdated")
        if not (getQuests and getQuests:IsA("RemoteFunction") and claimQuest and claimQuest:IsA("RemoteFunction")
            and claimChest and claimChest:IsA("RemoteFunction") and updated and updated:IsA("RemoteEvent")) then
            return nil
        end
        rt.remotes = {getQuests = getQuests, claimQuest = claimQuest, claimChest = claimChest, updated = updated}
        local modules = ReplicatedStorage:FindFirstChild("Modules")
        local configModule = modules and modules:FindFirstChild(rt.sys.config)
        if configModule then
            local okRequire, cfg = pcall(require, configModule)
            if okRequire and type(cfg) == "table" then
                rt.cfg = cfg
            end
        end
        return rt.remotes
    end

    local function isState(value)
        return type(value) == "table" and type(value.Quests) == "table"
    end

    local function connectEvents(rt)
        if rt.conn or not rt.remotes then
            return
        end
        rt.conn = rt.remotes.updated.OnClientEvent:Connect(function(state)
            if isState(state) then
                rt.state = state
                rt.stateAt = os.clock()
            end
        end)
    end

    local function disconnectEvents(rt)
        if rt.conn then
            rt.conn:Disconnect()
            rt.conn = nil
        end
    end

    local function statOf(rt, id)
        local cached = rt.statCache[id]
        if cached ~= nil then
            return cached or nil
        end
        local stat = nil
        if rt.cfg and type(rt.cfg.GetQuest) == "function" then
            local okQuest, quest = pcall(rt.cfg.GetQuest, id)
            if okQuest and type(quest) == "table" then
                stat = quest.Stat
            end
        end
        rt.statCache[id] = stat or false
        return stat
    end

    local function refresh(rt)
        local remotes = resolve(rt)
        if not remotes then
            return false
        end
        local called, state = invoke(remotes.getQuests, Q.InvokeTimeout)
        if called and isState(state) then
            rt.state, rt.stateAt, rt.dirty = state, os.clock(), false
            return true
        end
        rt.nextRead = os.clock() + Q.ReadRetrySeconds
        return false
    end

    local function attemptClaim(rt, key, remote, label, argument)
        local now = os.clock()
        if (rt.retryAt[key] or 0) > now then
            return false
        end
        local called, accepted, message, newState = invoke(remote, Q.InvokeTimeout, argument)
        if called and accepted then
            rt.failCount[key], rt.retryAt[key] = nil, nil
            if isState(newState) then
                rt.state, rt.stateAt = newState, os.clock()
            else
                rt.dirty = true
            end
            S.last = rt.sys.name .. " " .. label .. " claimed"
            log("Auto quest: " .. S.last .. (type(message) == "string" and (" (" .. message .. ")") or ""))
            return true, true
        end
        if called and type(message) == "string" and string.find(string.lower(message), "wait a moment", 1, true) then

            rt.retryAt[key] = now + Q.ClaimDebounceRetry
            return false, true
        end
        local failures = (rt.failCount[key] or 0) + 1
        rt.failCount[key] = failures
        rt.retryAt[key] = now + (failures >= Q.ClaimMaxFailures and Q.ClaimSlowRetry or Q.ClaimRetrySeconds)
        rt.dirty = true
        S.failed += 1
        S.last = rt.sys.name .. " " .. label .. " refused: " .. tostring(called and message or accepted)
        log("Auto quest: " .. S.last)
        return false, true
    end

    local function claimPass(rt, keepGoing, force)
        if rt.busy or not rt.state or not rt.remotes then
            return 0
        end
        rt.busy = true
        local claimedNow = 0
        local okPass, err = pcall(function()
            if force or Q.ClaimQuests then
                for _, quest in ipairs(rt.state.Quests) do
                    if not keepGoing() then
                        return
                    end
                    local progress, goal = tonumber(quest.Progress), tonumber(quest.Goal)
                    if type(quest.Id) == "string" and progress and goal and progress >= goal and not quest.Claimed then
                        local claimedIt, sent = attemptClaim(rt, "q:" .. quest.Id, rt.remotes.claimQuest, tostring(quest.Name or quest.Id), quest.Id)
                        if claimedIt then
                            S.claimed += 1
                            claimedNow += 1
                        end
                        if sent then
                            task.wait(Q.ClaimGap)
                        end
                    end
                end
            end
            if (force or Q.ClaimChests) and type(rt.state.Chests) == "table" then
                for index, chest in ipairs(rt.state.Chests) do
                    if not keepGoing() then
                        return
                    end
                    local points = tonumber(rt.state.Points) or 0
                    local need = tonumber(chest.Points)
                    if need and need <= points and not chest.Claimed then
                        local claimedIt, sent = attemptClaim(rt, "c:" .. index, rt.remotes.claimChest, "chest " .. index, index)
                        if claimedIt then
                            S.chests += 1
                            claimedNow += 1
                        end
                        if sent then
                            task.wait(Q.ClaimGap)
                        end
                    end
                end
            end
        end)
        rt.busy = false
        if not okPass then
            warn("[KarinderyaWorkers] auto quest claim error: " .. tostring(err))
        end
        return claimedNow
    end

    local function whole(n)
        return tostring(math.floor((tonumber(n) or 0) + 0.5))
    end

    local function analyse(rt, lines, want)
        local state = rt.state
        local needTrash = false
        lines[#lines + 1] = rt.sys.name .. ":"
        for _, quest in ipairs(state.Quests) do
            local progress, goal = tonumber(quest.Progress) or 0, tonumber(quest.Goal) or 0
            local stat = statOf(rt, quest.Id)
            local plan = stat and STAT_PLAN[stat] or nil
            local tag
            if quest.Claimed then
                tag = "claimed"
            elseif progress >= goal then
                tag = Q.ClaimQuests and "claiming" or "ready (auto claim is off)"
            elseif stat == nil then
                tag = "unknown quest type"
            elseif not plan then
                tag = "cannot be automated (" .. tostring(stat) .. ")"
            elseif plan.trash then
                if Q.CollectTrash then
                    needTrash = true
                    tag = plan.text
                else
                    tag = "trash sweeping is off"
                end
            elseif #plan.features > 0 and not Q.DoQuests then
                tag = "auto do is off"
            else
                tag = plan.text
                for _, id in ipairs(plan.features) do
                    if id ~= "grocery" or Q.UseGrocery then
                        want[id] = true
                    end
                end
            end
            lines[#lines + 1] = string.format("  %s  %s/%s%s  [%s]", tostring(quest.Name or quest.Id), whole(progress), whole(goal),
                quest.Unit and (" " .. tostring(quest.Unit)) or "", tag)
        end
        local chests = type(state.Chests) == "table" and state.Chests or {}
        local claimedChests, nextAt = 0, nil
        for _, chest in ipairs(chests) do
            if chest.Claimed then
                claimedChests += 1
            elseif tonumber(chest.Points) and (not nextAt or chest.Points < nextAt) then
                nextAt = chest.Points
            end
        end
        lines[#lines + 1] = string.format("  chests %d/%d claimed | points %s%s", claimedChests, #chests, whole(state.Points),
            nextAt and (" | next chest at " .. whole(nextAt)) or "")
        return needTrash
    end

    local function applyFeatures(want)
        for id in pairs(want) do
            if not suppressed[id] then
                local on = featureOn(id)
                if started[id] and not on then
                    suppressed[id], started[id] = true, nil
                    log("Auto quest: " .. id .. " was switched off by hand, leaving it off while quests need it")
                elseif not on then
                    local okStart, err = pcall(api[FEATURE_GROUPS[id]].Start)
                    if okStart then
                        started[id] = true
                        log("Auto quest: started " .. id)
                    else
                        warn("[KarinderyaWorkers] auto quest could not start " .. id .. ": " .. tostring(err))
                    end
                end
            end
        end
        for id in pairs(started) do
            if not want[id] then
                pcall(api[FEATURE_GROUPS[id]].Stop)
                started[id] = nil
                log("Auto quest: stopped " .. id .. " (no open quest needs it)")
            end
        end
        for id in pairs(suppressed) do
            if not want[id] then
                suppressed[id] = nil
            end
        end
        local names = {}
        for id in pairs(started) do
            names[#names + 1] = id
        end
        table.sort(names)
        S.features = table.concat(names, ", ")
    end

    local function borrowCamera(from, to)
        local camera = Workspace.CurrentCamera
        if not camera then
            return
        end
        if not savedCamera then
            savedCamera = {type = camera.CameraType == Enum.CameraType.Scriptable and Enum.CameraType.Custom or camera.CameraType, cframe = camera.CFrame}
        end
        camera.CameraType = Enum.CameraType.Scriptable
        camera.CFrame = CFrame.lookAt(from, to)
    end

    local function returnCamera()
        local saved = savedCamera
        savedCamera = nil
        local camera = Workspace.CurrentCamera
        if saved and camera then
            camera.CFrame = saved.cframe
            camera.CameraType = saved.type
        end
    end

    local function trashPrompts()
        local T = Q.Trash
        local spawner = Workspace:FindFirstChild(T.SpawnerName)
        local list = {}
        if spawner then
            local now = os.clock()
            for _, descendant in ipairs(spawner:GetDescendants()) do
                if descendant:IsA("ProximityPrompt") and descendant:GetAttribute(T.PromptAttribute) == true
                    and descendant.Enabled and descendant.Parent and descendant.Parent:IsA("BasePart")
                    and (trashSkip[descendant] or 0) <= now then
                    list[#list + 1] = descendant
                end
            end
        end
        return list
    end

    local function nearestPrompt(prompts, from)
        local best, bestDistance = nil, math.huge
        for _, prompt in ipairs(prompts) do
            local distance = (prompt.Parent.Position - from).Magnitude
            if distance < bestDistance then
                best, bestDistance = prompt, distance
            end
        end
        return best
    end

    local function collectOne(run, prompt)
        local T = Q.Trash
        local part = prompt.Parent
        local _, _, root = getCharacterParts()
        if not root then
            return "no character"
        end
        local before = tonumber(LocalPlayer:GetAttribute(T.CounterAttribute))
        placeKeepingRotation(root, stats.calm.Land(part.Position + T.StandOffset, root.Parent, part.Position, prompt.MaxActivationDistance - 1.5))
        task.wait(T.SettleTime + stats.syncGuard.Extra())
        local held, triggered = false, false
        local connections = {
            prompt.PromptButtonHoldBegan:Connect(function(player)
                if player == LocalPlayer then
                    held = true
                end
            end),
            prompt.PromptButtonHoldEnded:Connect(function(player)
                if player == LocalPlayer then
                    held = false
                end
            end),
            prompt.Triggered:Connect(function(player)
                if player == LocalPlayer then
                    triggered = true
                end
            end),
        }
        local result = "never started"
        local okRun, err = pcall(function()
            local offsets = T.CameraOffsets
            for attempt = 1, #offsets do
                if not active(run) then
                    result = "stopped"
                    return
                end
                local _, _, current = getCharacterParts()
                if not current then
                    result = "no character"
                    return
                end
                if not (prompt.Parent and prompt.Enabled) then
                    result = triggered and "ok" or "gone"
                    return
                end

                if (current.Position - part.Position).Magnitude > prompt.MaxActivationDistance - 1 then
                    placeKeepingRotation(current, stats.calm.Land(part.Position + T.StandOffset, current.Parent, part.Position, prompt.MaxActivationDistance - 1.5))
                    task.wait(T.SettleTime + stats.syncGuard.Extra())
                end
                borrowCamera(part.Position + offsets[attempt], part.Position)
                task.wait(T.AimSettle)
                prompt:InputHoldBegin()
                local waited = 0
                while not held and not triggered and waited < T.BeginConfirm and active(run) do
                    task.wait(0.03)
                    waited += 0.03
                end
                if held or triggered then
                    local limit = prompt.HoldDuration + T.HoldPadding + T.TriggerGrace
                    local elapsed = 0
                    while not triggered and prompt.Parent and prompt.Enabled and elapsed < limit and active(run) do
                        task.wait(0.05)
                        elapsed += 0.05
                    end
                    result = (triggered or not prompt.Parent or not prompt.Enabled) and "ok" or "timeout"
                    return
                end
                prompt:InputHoldEnd()
            end
        end)
        pcall(function()
            prompt:InputHoldEnd()
        end)
        for _, connection in ipairs(connections) do
            connection:Disconnect()
        end
        if not okRun then
            error(err, 0)
        end
        if result == "ok" then

            local after = tonumber(LocalPlayer:GetAttribute(T.CounterAttribute))
            if not triggered and before and after and after <= before then
                result = "gone"
            end
        end
        return result
    end

    local function sweepTrip(run)
        local T = Q.Trash
        local _, _, root = getCharacterParts()
        if not root then
            return "no character"
        end
        local origin = root.CFrame
        local collected, failed = 0, 0
        local okTrip, err = pcall(function()
            for _ = 1, T.MaxPerTrip do
                if not (active(run) and trashWanted and Q.CollectTrash) then
                    break
                end
                local _, _, current = getCharacterParts()
                if not current then
                    break
                end
                local prompt = nearestPrompt(trashPrompts(), current.Position)
                if not prompt then
                    break
                end
                local result = collectOne(run, prompt)
                if result == "ok" then
                    collected += 1
                    S.trash += 1
                elseif result == "stopped" or result == "no character" then
                    break
                else
                    trashSkip[prompt] = os.clock() + T.SkipSeconds
                    if result ~= "gone" then
                        failed += 1
                        S.trashFailed += 1
                    end
                    if failed >= T.MaxFailuresPerTrip then
                        break
                    end
                end
                if movementHasWaiters("quest-trash") then
                    break
                end
            end
        end)
        returnCamera()
        if not isStale() then
            local _, _, finalRoot = getCharacterParts()
            if finalRoot then
                stats.calm.Return(finalRoot, origin)
            end
        end
        if not okTrip then
            error(err, 0)
        end
        return collected > 0 and "collected" or (failed > 0 and "failed" or "nothing to collect")
    end

    local function sweepLoop(run)
        local T = Q.Trash
        while active(run) do
            if trashWanted and Q.CollectTrash then
                if #trashPrompts() == 0 then
                    S.trashStatus = "no trash in the world right now"
                elseif not getCharacterParts() then
                    S.trashStatus = "no character"
                elseif acquireMovement("quest-trash", T.MovementTimeout) then
                    S.trashStatus = "sweeping"
                    local okTrip, result = pcall(sweepTrip, run)
                    releaseMovement("quest-trash")
                    if not okTrip then
                        warn("[KarinderyaWorkers] trash sweep error: " .. tostring(result))
                        S.trashFailed += 1
                        S.trashStatus = "error, retrying"
                        task.wait(T.RetryDelay)
                    elseif result == "failed" then
                        S.trashStatus = "the trash ignored the hold, retrying"
                        task.wait(T.RetryDelay)
                    else
                        S.trashStatus = "idle"
                    end
                else
                    S.trashStatus = "waiting for the other features to stop moving"
                end
            else
                S.trashStatus = "idle"
            end
            local waited = 0
            while active(run) and waited < T.Poll do
                task.wait(0.05)
                waited += 0.05
            end
        end
        returnCamera()
    end

    local function mainLoop(run)
        S.status = "running"
        log("Auto quest started")
        while active(run) do
            local want, lines, activeNames = {}, {}, {}
            local needTrash = false
            for _, rt in ipairs(runtimes) do
                local okTick, err = pcall(function()
                    if not rt.sys.isActive() then
                        disconnectEvents(rt)
                        rt.state = nil
                        rt.dirty = true
                        return
                    end
                    activeNames[#activeNames + 1] = rt.sys.name
                    if not resolve(rt) then
                        lines[#lines + 1] = rt.sys.name .. ": quest remotes not found"
                        return
                    end
                    connectEvents(rt)
                    local now = os.clock()
                    if now >= rt.nextRead and (rt.dirty or not rt.state or now - rt.stateAt >= Q.PollSeconds) then
                        refresh(rt)
                    end
                    if rt.state then
                        claimPass(rt, function() return active(run) end, false)
                        if rt.state and analyse(rt, lines, want) then
                            needTrash = true
                        end
                    else
                        lines[#lines + 1] = rt.sys.name .. ": waiting for the quest list"
                    end
                end)
                if not okTick then
                    warn("[KarinderyaWorkers] auto quest error (" .. rt.sys.name .. "): " .. tostring(err))
                    lines[#lines + 1] = rt.sys.name .. ": error, retrying"
                end
            end
            trashWanted = needTrash
            applyFeatures(Q.DoQuests and want or {})
            if #activeNames == 0 then
                lines[1] = "No quest event is running right now."
                S.status = "waiting for a quest event"
            else
                S.status = table.concat(activeNames, " + ") .. " quests"
            end
            S.lines = lines
            local waited = 0
            while active(run) and waited < Q.Tick do
                task.wait(0.1)
                waited += 0.1
            end
        end
    end

    function module.Start()
        if running then
            return
        end
        running = true
        runId += 1
        S.status = "starting"
        task.spawn(mainLoop, runId)
        task.spawn(sweepLoop, runId)
    end

    function module.Stop()
        if not running then
            return
        end
        running = false
        trashWanted = false
        for _, rt in ipairs(runtimes) do
            disconnectEvents(rt)
            rt.dirty = true
        end
        for id in pairs(started) do
            pcall(api[FEATURE_GROUPS[id]].Stop)
        end
        started, suppressed = {}, {}
        S.features = ""
        S.lines = {}
        returnCamera()
        S.status = "stopped by user"
        log("Auto quest stopped. claimed=" .. S.claimed .. " chests=" .. S.chests .. " trash=" .. S.trash .. " failed=" .. S.failed)
    end

    function module.IsRunning()
        return running
    end

    function module.ClaimNow()
        local before = S.claimed + S.chests
        local sawEvent = false
        for _, rt in ipairs(runtimes) do
            if rt.sys.isActive() and resolve(rt) then
                sawEvent = true
                refresh(rt)
                claimPass(rt, function() return not isStale() end, true)
            end
        end
        return S.claimed + S.chests - before, sawEvent
    end

    return module
end)()

CONFIG.Layout = {
    Folder = "Karinderya_AutoQuest/layout",
    StandOffset = Vector3.new(0, 4, 4),

    SendGap = 0.2,
    VerifySeconds = 0.8,
    Retries = 6,
    Poll = 0.05,
    OccupiedWait = 300,

    HoldAssign = true,
}

api.Layout = (function()
    local L = CONFIG.Layout
    local HttpService = game:GetService("HttpService")
    local LP = game:GetService("Players").LocalPlayer
    local FurnitureConfig = require(ReplicatedStorage:WaitForChild("Modules", 10):WaitForChild("FurnitureConfig", 10))
    local PlaceFurniture = Remotes:WaitForChild("PlaceFurnitureEvent", 10)
    local RemoveFurniture = Remotes:WaitForChild("RemoveFurnitureEvent", 10)
    local S = {status = "idle", last = ""}
    stats.layout = S
    local module = {}
    local busy, cancel = false, false

    local function fileLog(msg)
        log("[layout] " .. msg)
        pcall(function()
            if not isfolder(L.Folder) then makefolder(L.Folder) end
            local path = L.Folder .. "/log.txt"
            local old = isfile(path) and readfile(path) or ""
            if #old > 30000 then old = old:sub(-15000) end
            writefile(path, old .. os.date("%Y-%m-%d %H:%M:%S") .. " " .. msg .. "\n")
        end)
    end
    local function saveJson(name, data)
        if not isfolder(L.Folder) then makefolder(L.Folder) end
        writefile(L.Folder .. "/" .. name, HttpService:JSONEncode(data))
    end
    local function loadJson(name)
        local path = L.Folder .. "/" .. name
        if not isfile(path) then return nil end
        local ok, data = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
        return ok and data or nil
    end

    local function findDining()
        for _, plot in ipairs(workspace:GetChildren()) do
            local dining = plot:FindFirstChild("DiningPlot1")
            if dining and plot:GetAttribute("Owner") == LP.UserId then
                return dining
            end
        end
        return nil
    end
    local function itemsIn(tbl, folderName)
        local list = {}
        local folder = tbl:FindFirstChild(folderName)
        if folder then
            for _, child in ipairs(folder:GetChildren()) do
                list[#list + 1] = child:GetAttribute("OriginalItemName") or child.Name
            end
        end
        table.sort(list)
        return list
    end
    local function readTable(tbl)
        return {
            table = itemsIn(tbl, "CurrentTable")[1] or "",
            chair = itemsIn(tbl, "CurrentChair"),
            deco = {itemsIn(tbl, "CurrentDeco1")[1] or "", itemsIn(tbl, "CurrentDeco2")[1] or "", itemsIn(tbl, "CurrentDeco3")[1] or ""},
        }
    end
    local function tableList(dining)
        local list = {}
        for _, tbl in ipairs(dining:GetChildren()) do
            if tbl:IsA("Model") and tbl:FindFirstChild("TableSpawn") then
                list[#list + 1] = tbl
            end
        end
        table.sort(list, function(a, b)
            return (tonumber(a.Name:match("%d+")) or 0) < (tonumber(b.Name:match("%d+")) or 0)
        end)
        return list
    end
    local function snapshot(dining)
        local snap = {version = 1, takenAt = os.time(), tables = {}, inv = {}}
        for _, tbl in ipairs(tableList(dining)) do
            snap.tables[tbl.Name] = readTable(tbl)
        end
        local inv = LP:FindFirstChild("FurnitureInventory")
        if inv then
            for _, v in ipairs(inv:GetChildren()) do
                if v.Value ~= 0 then snap.inv[v.Name] = v.Value end
            end
        end
        return snap
    end
    local function stock(cat, name)
        local inv = LP:FindFirstChild("FurnitureInventory")
        local v = inv and inv:FindFirstChild(cat .. "_" .. name)
        return v and v.Value or 0
    end

    local function itemKey(cat, name)
        local c = FurnitureConfig.GetItemConfig("Dining", cat, name)
        if not c then return nil end
        return {c.LuckBonus or 0, c.TipChanceBonus or c.TipPercentBonus or 0, c.RunawayReduction or 0, c.Stars or 0}
    end
    local function better(a, b)
        for i = 1, 4 do
            if a[i] ~= b[i] then return a[i] > b[i] end
        end
        return false
    end

    local function assign(dining, cat, ascending)
        local pool, prefix = {}, cat .. "_"
        local inv = LP:FindFirstChild("FurnitureInventory")
        if inv then
            for _, v in ipairs(inv:GetChildren()) do
                if v.Name:sub(1, #prefix) == prefix and v.Value > 0 then pool[v.Name:sub(#prefix + 1)] = v.Value end
            end
        end
        local folderName = cat == "Tables" and "CurrentTable" or "CurrentChair"
        local tables = tableList(dining)
        for _, tbl in ipairs(tables) do
            local placed = itemsIn(tbl, folderName)[1]
            if placed then pool[placed] = (pool[placed] or 0) + 1 end
        end
        local ranked = {}
        for name in pairs(pool) do
            local key = itemKey(cat, name)
            if key then ranked[#ranked + 1] = {name = name, key = key} end
        end
        table.sort(ranked, function(a, b)
            if better(a.key, b.key) then return not ascending end
            if better(b.key, a.key) then return ascending end
            return a.name < b.name
        end)
        local pick = {}
        for _, tbl in ipairs(tables) do
            local need = 1
            for _, entry in ipairs(ranked) do
                if pool[entry.name] >= need then
                    pool[entry.name] -= need
                    pick[tbl.Name] = entry.name
                    break
                end
            end
        end
        return pick
    end
    local function totals(dining)
        local t = {luck = 0, tip = 0, run = 0}
        for _, tbl in ipairs(tableList(dining)) do
            for _, spec in ipairs({{"Tables", "CurrentTable"}, {"Chairs", "CurrentChair"}}) do
                for _, name in ipairs(itemsIn(tbl, spec[2])) do
                    local k = itemKey(spec[1], name)
                    if k then t.luck += k[1]; t.tip += k[2]; t.run += k[3] end
                end
            end
        end
        return string.format("config sums luck %.1f, tip %.1f, runaway reduction %.1f", t.luck, t.tip, t.run)
    end

    local function matches(tbl, cat, name, idx)
        if cat == "Tables" then
            return itemsIn(tbl, "CurrentTable")[1] == name
        elseif cat == "Chairs" then
            local list = itemsIn(tbl, "CurrentChair")
            if #list == 0 then return false end
            for _, n in ipairs(list) do
                if n ~= name then return false end
            end
            return true
        end
        return (itemsIn(tbl, "CurrentDeco" .. idx)[1] or "") == name
    end
    local function pendingJobs(tbl, want)
        local jobs = {}
        if want.Tables and not matches(tbl, "Tables", want.Tables) then jobs[#jobs + 1] = {"Tables", want.Tables} end
        if want.Chairs and not matches(tbl, "Chairs", want.Chairs) then jobs[#jobs + 1] = {"Chairs", want.Chairs} end
        if want.deco then
            for i = 1, 3 do
                if (itemsIn(tbl, "CurrentDeco" .. i)[1] or "") ~= want.deco[i] then jobs[#jobs + 1] = {"TableTop", want.deco[i], i} end
            end
        end
        return jobs
    end
    local function occupied(tbl)
        for key, value in pairs(tbl:GetAttributes()) do
            if key:sub(1, 10) == "OccupiedBy" and value ~= nil and value ~= "" then return true end
        end
        return false
    end
    local function send(tbl, cat, name, idx)
        if name == "" then
            RemoveFurniture:FireServer(tbl, cat, "Dining", idx)
        else
            PlaceFurniture:FireServer(tbl, cat, name, "Dining", idx)
        end
    end

    stats.layoutHold = {}
    stats.seatHeld = function(seat, hold)
        if type(seat) ~= "table" then
            return false
        end
        for _, field in ipairs({"Name", "Slot", "Table", "TableName"}) do
            local v = seat[field]
            if v ~= nil then
                local str = tostring(v)
                for name in pairs(hold) do
                    local a, b = str:find(name, 1, true)
                    while a do
                        local before, after = str:sub(a - 1, a - 1), str:sub(b + 1, b + 1)
                        if not before:match("%w") and not after:match("%d") then
                            return true
                        end
                        a, b = str:find(name, b + 1, true)
                    end
                    if type(v) == "number" and name == "Table" .. str then
                        return true
                    end
                end
            end
        end
        return false
    end

    local function apply(dining, wanted)
        local _, _, root = getCharacterParts()
        if not root then return nil, "no character" end
        local jobs = {}
        for _, tbl in ipairs(tableList(dining)) do
            local want = wanted[tbl.Name]
            if want then
                for _, job in ipairs(pendingJobs(tbl, want)) do
                    jobs[#jobs + 1] = {tbl = tbl, cat = job[1], name = job[2], idx = job[3], tries = 0, sentAt = 0}
                end
            end
        end
        local total, changed = #jobs, 0
        local prefix = S.status
        local startedAt = os.clock()
        local deadline = startedAt + L.OccupiedWait
        local lastSend, lastProgress = 0, startedAt
        local hold = stats.layoutHold
        local ok, err = pcall(function()
            while true do
                if cancel or isStale() then return end
                local now = os.clock()
                local open, seated, inFlight, sendable = 0, 0, 0, nil
                for k in pairs(hold) do hold[k] = nil end
                for _, job in ipairs(jobs) do
                    if not job.done and not job.gaveUp then
                        if matches(job.tbl, job.cat, job.name, job.idx) then
                            job.done = true
                            changed += 1
                            lastProgress = now
                            fileLog(string.format("%s %s <- %s (stock %s -> %d, %d send%s)", job.tbl.Name, job.cat .. (job.idx and job.idx or ""), job.name == "" and "(removed)" or job.name, tostring(job.stockBefore), stock(job.cat, job.name), job.tries, job.tries == 1 and "" or "s"))
                        else
                            open += 1
                            if occupied(job.tbl) then
                                seated += 1
                                if L.HoldAssign then hold[job.tbl.Name] = true end
                            elseif job.tries > 0 and now - job.sentAt < L.VerifySeconds then
                                inFlight += 1
                            elseif job.tries >= L.Retries then
                                job.gaveUp = true
                                open -= 1
                            elseif not sendable and (job.name == "" or stock(job.cat, job.name) >= 1) then
                                sendable = job
                            end
                        end
                    end
                end
                if open == 0 then return end
                S.status = string.format("%s: %d/%d done, %d waiting for seated customers", prefix, changed, total, seated)
                if sendable and now - lastSend >= L.SendGap then
                    if sendable.tries == 0 then sendable.stockBefore = stock(sendable.cat, sendable.name) end
                    send(sendable.tbl, sendable.cat, sendable.name, sendable.idx)
                    sendable.tries += 1
                    sendable.sentAt, lastSend = now, now
                elseif not sendable and inFlight == 0 then

                    if seated == 0 and now - lastProgress > L.VerifySeconds + 1 then return end
                    if now > deadline then return end
                end
                task.wait(L.Poll)
            end
        end)
        for k in pairs(hold) do hold[k] = nil end
        if not ok then return nil, tostring(err) end
        local left, busyTables = 0, 0
        for _, tbl in ipairs(tableList(dining)) do
            local want = wanted[tbl.Name]
            if want then
                local n = #pendingJobs(tbl, want)
                left += n
                if n > 0 and occupied(tbl) then busyTables += 1 end
            end
        end
        return {changed = changed, left = left, busy = busyTables}
    end

    local function run(label, body)
        if busy then return false, "a layout run is already active" end
        local dining = findDining()
        if not dining then return false, "your plot's DiningPlot1 was not found" end
        busy, cancel, S.status = true, false, label
        local ok, success, message = pcall(body, dining)
        busy, S.status = false, "idle"
        if not ok then success, message = false, tostring(success) end
        S.last = label .. ": " .. tostring(message)
        fileLog(S.last)
        return success, message
    end
    local function wantedFromPicks(dining, ascending)
        local tablePick, chairPick = assign(dining, "Tables", ascending), assign(dining, "Chairs", ascending)
        local wanted = {}
        for _, tbl in ipairs(tableList(dining)) do
            wanted[tbl.Name] = {Tables = tablePick[tbl.Name], Chairs = chairPick[tbl.Name]}
        end
        return wanted
    end
    local function summary(result, err, dining)
        if not result then return false, err end
        return result.left == 0, string.format("%d placements, %d still different%s; %s", result.changed, result.left, result.busy > 0 and (" (" .. result.busy .. " tables had seated customers)") or "", totals(dining))
    end

    function module.Starter()
        return run("starter", function(dining)
            local wanted = wantedFromPicks(dining, true)
            local jobs = 0
            for _, tbl in ipairs(tableList(dining)) do
                if wanted[tbl.Name] then jobs += #pendingJobs(tbl, wanted[tbl.Name]) end
            end
            if jobs == 0 then
                return true, "already at the lowest stats, saved restore layout left unchanged; " .. totals(dining)
            end
            local snap = snapshot(dining)
            saveJson("snapshot_" .. snap.takenAt .. ".json", snap)
            saveJson("snapshot_restore.json", snap)
            fileLog("backup saved (" .. jobs .. " differences to change); before: " .. totals(dining))
            return summary(apply(dining, wanted), nil, dining)
        end)
    end

    function module.Best()
        return run("best", function(dining)
            local snap = snapshot(dining)
            saveJson("snapshot_before_best_" .. snap.takenAt .. ".json", snap)
            fileLog("before best: " .. totals(dining))
            return summary(apply(dining, wantedFromPicks(dining, false)), nil, dining)
        end)
    end

    function module.Restore()
        return run("restore", function(dining)
            local snap = loadJson("snapshot_restore.json")
            if not (snap and snap.tables) then
                return false, "no saved layout yet (run Apply chosen / Best first)"
            end
            local wanted, mixed = {}, 0
            for name, rec in pairs(snap.tables) do
                local want = {deco = rec.deco}
                if rec.table ~= "" then want.Tables = rec.table end
                local uniform = #rec.chair > 0
                for _, n in ipairs(rec.chair) do
                    if n ~= rec.chair[1] then uniform = false end
                end
                if uniform then want.Chairs = rec.chair[1] elseif #rec.chair > 0 then mixed += 1 end
                wanted[name] = want
            end
            local ok, message = summary(apply(dining, wanted), nil, dining)
            local bad = {}
            for _, tbl in ipairs(tableList(dining)) do
                local rec = snap.tables[tbl.Name]
                if rec then
                    local live = readTable(tbl)
                    if live.table ~= rec.table or table.concat(live.chair, ",") ~= table.concat(rec.chair, ",")
                        or table.concat(live.deco, ",") ~= table.concat(rec.deco, ",") then
                        bad[#bad + 1] = tbl.Name
                    end
                end
            end
            saveJson("restore_verify.json", {checkedAt = os.time(), mismatched = bad, mixedChairTables = mixed})
            return ok and #bad == 0, message .. "; verified against snapshot: " .. #bad .. " mismatched tables" .. (mixed > 0 and (", " .. mixed .. " tables had mixed chairs") or "")
        end)
    end

    function module.ApplyChosen(tableName, chairName)
        return run("chosen", function(dining)
            local tables = tableList(dining)
            local function poolCount(cat, name)
                local n = stock(cat, name)
                local folderName = cat == "Tables" and "CurrentTable" or "CurrentChair"
                for _, tbl in ipairs(tables) do
                    for _, placed in ipairs(itemsIn(tbl, folderName)) do
                        if placed == name then n += 1 end
                    end
                end
                return n
            end
            local wantT, wantC = nil, nil
            if tableName and tableName ~= "" then
                if poolCount("Tables", tableName) < #tables then
                    return false, string.format("not enough %s in stock+placed for %d tables (have %d)", tableName, #tables, poolCount("Tables", tableName))
                end
                wantT = tableName
            end
            if chairName and chairName ~= "" then
                if poolCount("Chairs", chairName) < #tables then
                    return false, string.format("not enough %s in stock+placed for %d tables (have %d)", chairName, #tables, poolCount("Chairs", chairName))
                end
                wantC = chairName
            end
            if not wantT and not wantC then
                return false, "choose at least a table or a chair"
            end
            local wanted = {}
            for _, tbl in ipairs(tables) do
                wanted[tbl.Name] = {Tables = wantT, Chairs = wantC}
            end
            local jobs = 0
            for _, tbl in ipairs(tables) do
                if wanted[tbl.Name] then jobs += #pendingJobs(tbl, wanted[tbl.Name]) end
            end
            if jobs == 0 then
                return true, "already using the chosen furniture; " .. totals(dining)
            end
            local snap = snapshot(dining)
            saveJson("snapshot_" .. snap.takenAt .. ".json", snap)
            saveJson("snapshot_restore.json", snap)
            fileLog("backup saved (" .. jobs .. " differences to change); before: " .. totals(dining))
            return summary(apply(dining, wanted), nil, dining)
        end)
    end

    function module.Catalog(cat)
        local list = {}
        local defs = FurnitureConfig.Dining and FurnitureConfig.Dining[cat]
        if type(defs) == "table" then
            for name, cfg in pairs(defs) do
                if type(cfg) == "table" then
                    list[#list + 1] = {name = tostring(name), stars = tonumber(cfg.Stars) or 0, stock = stock(cat, tostring(name))}
                end
            end
        end
        table.sort(list, function(a, b)
            if a.stars ~= b.stars then return a.stars > b.stars end
            return a.name < b.name
        end)
        return list
    end

    function module.Stop() cancel = true end
    function module.IsBusy() return busy end
    return module
end)()

api.Plot = (function()
    local P = CONFIG.Plot
    local M = {}
    local schedulerRun = 0
    local lastFlip = os.clock()
    local flips = 0

    local function hiredPlotExists()
        local name = LocalPlayer:GetAttribute("WorkPlot")
        return name ~= nil and Workspace:FindFirstChild(name) ~= nil
    end

    local function resetPlotState()
        cachedPlot = nil
        cookJobs = {}
        npcBlocked = {}
        pendingAssign = nil
        counterDirty = true
        softOrders = {}
        softOrdersAt = 0
        softState = {}
        nextTripAt = 0
    end

    local function flip()
        local target = P.Active == "own" and "hired" or "own"
        if target == "hired" and not hiredPlotExists() then
            return false
        end
        if not acquireMovement("plotswitch", 2) then
            return false
        end
        P.Active = target
        resetPlotState()
        lastFlip = os.clock()
        flips += 1
        releaseMovement("plotswitch")
        log("Plot switch -> " .. target)
        return true
    end

    local function schedulerLoop(run)
        while run == schedulerRun and P.Mode == "both" and not isStale() do
            if os.clock() - lastFlip >= P.SliceSeconds then
                if not flip() then
                    lastFlip = os.clock() - math.max(0, P.SliceSeconds - 2)
                end
            end
            task.wait(0.25)
        end
    end

    function M.GetMode()
        return P.Mode
    end

    function M.GetActive()
        return P.Mode == "both" and P.Active or P.Mode
    end

    function M.SetMode(mode)
        if mode ~= "own" and mode ~= "hired" and mode ~= "both" then
            return false
        end
        P.Mode = mode
        P.Active = "own"
        resetPlotState()
        lastFlip = os.clock()
        schedulerRun += 1
        if mode == "both" then
            task.spawn(schedulerLoop, schedulerRun)
        end
        log("Plot mode: " .. mode)
        return true
    end

    function M.GetSliceSeconds()
        return P.SliceSeconds
    end

    function M.SetSliceSeconds(seconds)
        seconds = tonumber(seconds)
        if not seconds then
            return false
        end
        P.SliceSeconds = math.clamp(seconds, 10, 300)
        return true
    end

    function M.GetFlips()
        return flips
    end

    return M
end)()

do
    local Modules = ReplicatedStorage:WaitForChild("Modules", 10)
    local ShopRemotes = Remotes:WaitForChild("ShopRemotes", 10)
    local GetShopInfo = ShopRemotes:WaitForChild("GetShopInfo", 10)
    local BuyFurniture = ShopRemotes:WaitForChild("BuyFurniture", 10)
    local ShopRestocked = ShopRemotes:WaitForChild("ShopRestocked", 10)
    local SC = CONFIG.Shop
    local restockSeq, restockConn = 0, nil
    local categories = {}
    stats.shop = {}
    api.Shop = {}

    local FurnitureVariants
    do
        local ok, module = pcall(function()
            return require(Modules:WaitForChild("FurnitureVariants", 10))
        end)
        if ok and type(module) == "table" and type(module.Find) == "function" then
            FurnitureVariants = module
        end
    end
    local function variantInfo(category, key)
        if not FurnitureVariants then
            return nil
        end
        local ok, group = pcall(FurnitureVariants.Find, category, key)
        if not ok or type(group) ~= "table" then
            return nil
        end
        local base = tostring(group.Name or ""):gsub("%s+", "")
        if base == "" or tostring(key):sub(1, #base) ~= base then
            return nil
        end
        local color = tostring(key):sub(#base + 1)
        if color == "" then
            return nil
        end
        local swatch = nil
        for _, variant in ipairs(group.Variants or {}) do
            if variant.Key == key then
                swatch = typeof(variant.Color) == "Color3" and variant.Color or nil
                break
            end
        end
        return color, swatch
    end

    local function invoke(remote, timeout, ...)
        local args = table.pack(...)
        local done, packed = false, nil
        task.spawn(function()
            packed = table.pack(pcall(function()
                return remote:InvokeServer(table.unpack(args, 1, args.n))
            end))
            done = true
        end)
        local deadline = os.clock() + timeout
        while not done and os.clock() < deadline do
            task.wait(0.05)
        end
        if not done then
            return false, "no reply"
        end
        return table.unpack(packed, 1, packed.n)
    end

    local function loadConfig(name)
        local ok, config = pcall(function()
            return require(Modules:WaitForChild(name, 10))
        end)
        if ok and type(config) == "table" then
            return config
        end
        return nil
    end

    local function syncRestockWatch()
        local any = false
        for _, category in ipairs(categories) do
            if category.IsRunning() then
                any = true
            end
        end
        if any and not restockConn then
            local connection
            connection = ShopRestocked.OnClientEvent:Connect(function()
                if isStale() then
                    connection:Disconnect()
                    return
                end
                restockSeq += 1
            end)
            restockConn = connection
        elseif not any and restockConn then
            restockConn:Disconnect()
            restockConn = nil
        end
    end

    local function makeCategory(name, configName, plural, opts)
        opts = opts or {}
        local C = SC[name]
        local S = {bought = 0, spent = 0, failed = 0, status = "idle", last = ""}
        stats.shop[name] = S
        local module = {}
        api.Shop[name] = module
        categories[#categories + 1] = module
        local config = nil
        local run, changeSeq, wasOn = 0, 0, false

        local function enabled()
            return C.Selected == true
        end

        local function active(myRun)
            return enabled() and myRun == run and not isStale()
        end

        local function wanted(key)
            return C.Items[key] == true
        end

        local function tickedCount()
            local n = 0
            for _, value in pairs(C.Items) do
                if value == true then
                    n += 1
                end
            end
            return n
        end

        local function loop(myRun)
            local reported = {}
            S.status = "watching"
            log("Auto " .. plural .. " started (buying only the ticked ones)")
            while active(myRun) do
                config = config or loadConfig(configName)
                local seenRestock, seenChange = restockSeq, changeSeq
                local waitFor = SC.MaxWait
                local okShop, info, remaining = invoke(GetShopInfo, SC.CallTimeout)
                local list = okShop and type(info) == "table" and info[name] or nil
                if not config then
                    S.status = "config not found"
                    waitFor = SC.RetryDelay
                elseif type(list) ~= "table" then
                    S.status = "shop unavailable"
                    waitFor = SC.RetryDelay
                else
                    local poor, refused = nil, false
                    for _, entry in ipairs(list) do
                        if not active(myRun) then
                            break
                        end
                        if type(entry) == "table" and type(entry.Key) == "string" and wanted(entry.Key) then
                            local stock = tonumber(entry.Stock) or 0
                            local cfg = config[entry.Key]
                            local price = type(cfg) == "table" and tonumber(cfg.Cost or cfg.Price) or nil
                            local label = type(cfg) == "table" and cfg.Name or entry.Key
                            if stock > 0 and not price then
                                if not reported[entry.Key] then
                                    reported[entry.Key] = true
                                    log("Shop: " .. tostring(entry.Key) .. " has no price in the config, skipped")
                                end
                            elseif stock > 0 then
                                for _ = 1, stock do
                                    if not active(myRun) then
                                        break
                                    end
                                    local cash = getCash()
                                    if cash and cash < price then
                                        poor = poor or {label = label, price = price}
                                        break
                                    end
                                    S.status = "buying " .. label
                                    local okCall, success, message = invoke(BuyFurniture, SC.CallTimeout, entry.SystemType, entry.Category, entry.Key, price)
                                    if okCall and success then
                                        S.bought += 1
                                        S.spent += price
                                        S.last = "bought " .. label
                                    else
                                        local reason = okCall and tostring(message or "refused") or tostring(success)
                                        S.failed += 1
                                        refused = true
                                        S.last = label .. ": " .. reason
                                        log("Shop: could not buy " .. label .. " (" .. reason .. ")")
                                        break
                                    end
                                    task.wait(SC.BuyDelay)
                                end
                            end
                        end
                    end
                    if poor then
                        S.status = "not enough Cash for " .. poor.label .. " (" .. poor.price .. ")"
                        waitFor = SC.PoorPoll
                    elseif refused then
                        S.status = "watching"
                        waitFor = SC.RetryDelay
                    else
                        S.status = tickedCount() == 0 and "nothing ticked" or "watching"
                        waitFor = math.clamp((tonumber(remaining) or 0) + 1, 2, SC.MaxWait)
                    end
                end
                local deadline = os.clock() + waitFor
                while active(myRun) and restockSeq == seenRestock and changeSeq == seenChange and os.clock() < deadline do
                    task.wait(0.2)
                end
                if active(myRun) and restockSeq ~= seenRestock then
                    task.wait(0.5)
                end
            end
        end

        local function apply()
            changeSeq += 1
            local on = enabled()
            if on and not wasOn then
                wasOn = true
                run += 1
                syncRestockWatch()
                task.spawn(loop, run)
            elseif not on and wasOn then
                wasOn = false
                run += 1
                S.status = "stopped"
                log("Auto " .. plural .. " stopped. bought=" .. S.bought .. " spent=" .. S.spent)
                syncRestockWatch()
            end
        end

        function module.IsRunning()
            return enabled()
        end

        function module.IsSelected()
            return C.Selected == true
        end

        function module.SetSelected(on)
            C.Selected = on == true
            apply()
        end

        function module.Stop()
            C.Selected = false
            apply()
        end

        function module.ListItems()
            config = config or loadConfig(configName)
            local list = {}
            if config then
                for key, entry in pairs(config) do
                    if type(entry) == "table" and type(key) == "string" and (not opts.onlySold or entry.Hidden ~= true) then
                        local color = typeof(entry.Color) == "Color3" and entry.Color or nil
                        if not color and opts.colorOf then
                            color = opts.colorOf(key)
                        end
                        list[#list + 1] = {
                            Key = key,
                            Name = entry.Name or key,
                            Cost = tonumber(entry.Cost or entry.Price) or 0,
                            Color = color,
                            Rarity = entry.Rarity,
                            Order = tonumber(entry.LayoutOrder) or 0,
                        }
                    end
                end
            end
            table.sort(list, function(a, b)
                if a.Order ~= b.Order then
                    return a.Order < b.Order
                end
                return a.Key < b.Key
            end)
            return list
        end

        function module.SetItem(key, ticked)
            if type(key) ~= "string" then
                return false
            end
            C.Items[key] = ticked and true or nil
            changeSeq += 1
            return true
        end

        function module.IsItem(key)
            return C.Items[key] == true
        end

        function module.SelectAll()
            for _, item in ipairs(module.ListItems()) do
                C.Items[item.Key] = true
            end
            changeSeq += 1
        end

        function module.ClearSelection()
            table.clear(C.Items)
            changeSeq += 1
        end

        function module.SelectedCount()
            local n = 0
            for _, item in ipairs(module.ListItems()) do
                if C.Items[item.Key] == true then
                    n += 1
                end
            end
            return n
        end
    end

    makeCategory("Tables", "TableConfig", "tables", {
        onlySold = true,
        colorOf = function(key)
            local _, swatch = variantInfo("Tables", key)
            return swatch
        end,
    })
    makeCategory("Chairs", "ChairConfig", "chairs", {
        onlySold = true,
        colorOf = function(key)
            local _, swatch = variantInfo("Chairs", key)
            return swatch
        end,
    })
    makeCategory("Paints", "PaintConfig", "paints")
    makeCategory("Materials", "MaterialConfig", "materials")

    function api.Shop.StopAll()
        api.Shop.Tables.Stop()
        api.Shop.Chairs.Stop()
        api.Shop.Paints.Stop()
        api.Shop.Materials.Stop()
    end
end

api.Calm = stats.calm

function api.StopAll()
    api.Layout.Stop()
    api.AutoQuest.Stop()
    api.Reroll.Stop()
    api.WakeBot.Stop()
    api.Angpao.Stop()
    api.Trident.Stop()
    api.Kitchen.Stop()
    api.Softdrink.Stop()
    api.Ihaw.Stop()
    api.PutoBumbong.Stop()
    api.Fishball.Stop()
    api.DiscordNotify.Stop()
    api.ManualCook.Stop()
    api.SantaGift.Stop()
    api.Grocery.Stop()
    api.Shop.StopAll()
    api.Garbage.Stop()
    api.Wash.Stop()
    api.Carol.Stop()
    api.Events.Xmas.Stop()
    api.AdminAbuse.StopAll()
    pcall(function()
        local c = Workspace.CurrentCamera
        if c and c.CameraType == Enum.CameraType.Scriptable then
            c.CameraType = Enum.CameraType.Custom
        end
    end)
    task.spawn(stats.calm.Flush, true)
end

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

function api.Reroll.IsRunning()
    return rerollRunning
end

function api.WakeBot.IsRunning()
    return wakeRunning
end

function api.Angpao.IsRunning()
    return angpaoRunning
end

function api.Trident.IsRunning()
    return tridentRunning
end

function api.Kitchen.IsRunning()
    return kitchenRunning
end

function api.Assign.IsRunning()
    return assignRunning
end

function api.Serve.GetHomeOnRefuse()
    return CONFIG.Kitchen.HomeOnRefuse == true
end

function api.Serve.SetHomeOnRefuse(on)
    CONFIG.Kitchen.HomeOnRefuse = on and true or false
    return CONFIG.Kitchen.HomeOnRefuse
end

function api.Serve.GetNaturalStand()
    return CONFIG.Kitchen.NaturalStand == true
end

function api.Serve.SetNaturalStand(on)
    CONFIG.Kitchen.NaturalStand = on and true or false
    return CONFIG.Kitchen.NaturalStand
end

function api.Serve.GetLandOnFloor()
    return CONFIG.Kitchen.LandOnFloor == true
end

function api.Serve.SetLandOnFloor(on)
    CONFIG.Kitchen.LandOnFloor = on and true or false
    return CONFIG.Kitchen.LandOnFloor
end

function api.Serve.GetStayIfInReach()
    return CONFIG.Kitchen.StayIfInReach == true
end

function api.Serve.SetStayIfInReach(on)
    CONFIG.Kitchen.StayIfInReach = on and true or false
    return CONFIG.Kitchen.StayIfInReach
end

function api.Serve.NavStats()
    return stats.kitchenNav
end

function api.Serve.IsRunning()
    return serveRunning
end

function api.Softdrink.IsRunning()
    return softdrinkRunning
end

local uiGui = nil
local windWindow = nil
local floatGui = nil
local uiConnections = {}
local uiAlive = false

local function formatNumber(n)
    local reversed = tostring(math.floor(n)):reverse()
    reversed = reversed:gsub("(%d%d%d)", "%1,")
    local result = reversed:reverse()
    if result:sub(1, 1) == "," then
        result = result:sub(2)
    end
    return result
end

local function destroyUi()
    uiAlive = false
    for _, connection in ipairs(uiConnections) do
        pcall(function()
            connection:Disconnect()
        end)
    end
    uiConnections = {}
    if uiGui then
        pcall(function()
            uiGui:Destroy()
        end)
        uiGui = nil
    end
    if windWindow then
        pcall(function()
            windWindow:Toggle(true)
        end)
        pcall(function()
            windWindow:Destroy()
        end)
        windWindow = nil
    end
    if floatGui then
        pcall(function()
            floatGui:Destroy()
        end)
        floatGui = nil
    end
end

local function addCorner(inst, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = inst
end

local function makeLabel(parent, text, size, position, font, textSize, color)
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Text = text
    label.Size = size
    label.Position = position
    label.Font = font
    label.TextSize = textSize
    label.TextColor3 = color
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextTruncate = Enum.TextTruncate.AtEnd
    label.Parent = parent
    return label
end

local function buildUi()
    local U = CONFIG.UI
    local TextService = game:GetService("TextService")

    local C = {
        BG = Color3.fromRGB(16, 19, 26),
        BAR = Color3.fromRGB(24, 28, 38),
        ROW = Color3.fromRGB(31, 36, 49),
        TAB_ON = Color3.fromRGB(52, 48, 30),
        STROKE = Color3.fromRGB(58, 64, 82),
        TEXT = Color3.fromRGB(240, 241, 245),
        SUB = Color3.fromRGB(158, 165, 182),
        ACCENT = Color3.fromRGB(64, 196, 120),
        ACCENT2 = Color3.fromRGB(245, 178, 66),
        OFF = Color3.fromRGB(84, 88, 100),
        DANGER = Color3.fromRGB(190, 62, 62),
    }
    local WIDTH, HEIGHT = 470, 600
    local TITLE_H, TAB_H, FOOTER_H = 40, 30, 24
    local SEARCH_H = 30
    local BODY_TOP = TITLE_H + TAB_H + SEARCH_H + 16
    local STATUS_WIDTH = WIDTH - 16 - 6 - 76
    local STATUS_TEXT_SIZE = 11
    local PILL_ON = UDim2.new(1, -20, 0.5, -9)
    local PILL_OFF = UDim2.new(0, 2, 0.5, -9)

    local okParent, parent = pcall(function()
        return (gethui and gethui()) or game:GetService("CoreGui")
    end)
    if not okParent or not parent then
        parent = LocalPlayer:WaitForChild("PlayerGui")
    end
    for _, child in ipairs(parent:GetChildren()) do
        if child.Name == "KarinderyaWorkersUI" then
            child:Destroy()
        end
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "KarinderyaWorkersUI"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Enabled = U.StartVisible and U.Library ~= "windui"
    gui.IgnoreGuiInset = true
    local okSet = pcall(function()
        gui.Parent = parent
    end)
    if not okSet then
        gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end
    uiGui = gui
    uiAlive = true

    local frame = Instance.new("Frame")
    frame.Name = "Main"
    frame.Size = UDim2.fromOffset(WIDTH, HEIGHT)
    frame.Position = UDim2.new(0, 24, 0.5, -HEIGHT / 2)
    frame.BackgroundColor3 = C.BG
    frame.BorderSizePixel = 0
    frame.ClipsDescendants = true
    frame.Parent = gui
    addCorner(frame, 12)
    local frameStroke = Instance.new("UIStroke")
    frameStroke.Color = C.STROKE
    frameStroke.Thickness = 1
    frameStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    frameStroke.Parent = frame
    local uiScale = Instance.new("UIScale")
    uiScale.Scale = 1
    uiScale.Parent = frame

    local titleBar = Instance.new("Frame")
    titleBar.Name = "TitleBar"
    titleBar.Size = UDim2.new(1, 0, 0, TITLE_H)
    titleBar.BackgroundColor3 = C.BAR
    titleBar.BorderSizePixel = 0
    titleBar.Parent = frame
    addCorner(titleBar, 12)
    local titleAccent = Instance.new("Frame")
    titleAccent.Name = "TitleAccent"
    titleAccent.Size = UDim2.new(1, 0, 0, 2)
    titleAccent.Position = UDim2.new(0, 0, 1, -2)
    titleAccent.BackgroundColor3 = C.ACCENT2
    titleAccent.BorderSizePixel = 0
    titleAccent.Parent = titleBar
    makeLabel(titleBar, "Karinderya v105", UDim2.new(0, 210, 1, 0), UDim2.new(0, 14, 0, 0), Enum.Font.GothamBold, 15, C.TEXT)
    local badge = makeLabel(titleBar, "", UDim2.new(0, 84, 1, 0), UDim2.new(1, -164, 0, 0), Enum.Font.GothamMedium, 11, C.SUB)
    badge.TextXAlignment = Enum.TextXAlignment.Right

    local function makeSmallButton(text, xOffset, color)
        local button = Instance.new("TextButton")
        button.Size = UDim2.fromOffset(26, 22)
        button.Position = UDim2.new(1, xOffset, 0.5, -11)
        button.BackgroundColor3 = color
        button.BorderSizePixel = 0
        button.Text = text
        button.Font = Enum.Font.GothamBold
        button.TextSize = 13
        button.TextColor3 = Color3.new(1, 1, 1)
        button.Parent = titleBar
        addCorner(button, 6)
        return button
    end
    local minButton = makeSmallButton("-", -66, C.OFF)
    minButton.Name = "Minimize"
    local closeButton = makeSmallButton("X", -34, C.DANGER)
    closeButton.Name = "Close"
    table.insert(uiConnections, closeButton.MouseButton1Click:Connect(function()
        gui.Enabled = false
    end))

    local function viewSize()
        local view = gui.AbsoluteSize
        if view.X > 0 and view.Y > 0 then
            return view
        end
        local camera = Workspace.CurrentCamera
        return camera and camera.ViewportSize or nil
    end
    local function windowTopLeft()
        local view, position = viewSize(), frame.Position
        local vx, vy = view and view.X or 0, view and view.Y or 0
        return position.X.Scale * vx + position.X.Offset, position.Y.Scale * vy + position.Y.Offset
    end
    local function placeWindow(x, y)
        local view, size = viewSize(), frame.AbsoluteSize
        if view and size.X > 0 and size.Y > 0 then
            x = math.clamp(x, 0, math.max(0, view.X - size.X))
            y = math.clamp(y, 0, math.max(0, view.Y - size.Y))
        end
        frame.Position = UDim2.fromOffset(math.floor(x + 0.5), math.floor(y + 0.5))
    end
    local function keepOnScreen()
        placeWindow(windowTopLeft())
    end

    local dragging, dragInput, dragStart, dragOriginX, dragOriginY = false, nil, nil, 0, 0
    local function beginDrag(input)
        local kind = input.UserInputType
        if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch then
            return
        end
        dragging, dragInput, dragStart = true, input, input.Position
        dragOriginX, dragOriginY = windowTopLeft()
    end
    local function endDrag()
        if dragging then
            dragging = false
            local x, y = windowTopLeft()
            env.KarinderyaWorkersUiPos = {x = x, y = y}
        end
    end
    table.insert(uiConnections, titleBar.InputBegan:Connect(beginDrag))
    table.insert(uiConnections, UserInputService.InputEnded:Connect(function(input)
        if dragging and (input == dragInput or (input.UserInputType == Enum.UserInputType.MouseButton1 and dragInput.UserInputType == Enum.UserInputType.MouseButton1)) then
            endDrag()
        end
    end))
    table.insert(uiConnections, UserInputService.InputChanged:Connect(function(input)
        if not dragging then
            return
        end
        if input.UserInputType == Enum.UserInputType.MouseMovement or input == dragInput then
            if dragInput.UserInputType == Enum.UserInputType.MouseButton1 and not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                endDrag()
                return
            end
            local delta = input.Position - dragStart
            placeWindow(dragOriginX + delta.X, dragOriginY + delta.Y)
        end
    end))

    local savedPosition = env.KarinderyaWorkersUiPos
    if type(savedPosition) == "table" and type(savedPosition.x) == "number" and type(savedPosition.y) == "number" then
        placeWindow(savedPosition.x, savedPosition.y)
    else
        keepOnScreen()
    end
    local function keepOnScreenSoon()
        task.defer(function()
            if uiAlive and frame.Parent then
                keepOnScreen()
            end
        end)
    end
    table.insert(uiConnections, gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(keepOnScreenSoon))
    table.insert(uiConnections, frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(keepOnScreenSoon))

    local TAB_NAMES = {"Home", "Karinderya", "Simple Mode", "Manual Mode", "Quests", "Workers", "Outdoors", "Events", "Shop", "Admin Abuse", "Tools"}
    local TAB_LABELS = {Karinderya = "Spot", Outdoors = "Out", ["Admin Abuse"] = "Admin"}

    local tabBar = Instance.new("Frame")
    tabBar.Name = "Tabs"
    tabBar.Size = UDim2.new(1, -16, 0, TAB_H)
    tabBar.Position = UDim2.new(0, 8, 0, TITLE_H + 6)
    tabBar.BackgroundTransparency = 1
    tabBar.Parent = frame
    local tabLayout = Instance.new("UIListLayout")
    tabLayout.FillDirection = Enum.FillDirection.Horizontal
    tabLayout.Padding = UDim.new(0, 4)
    tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
    tabLayout.Parent = tabBar

    local body = Instance.new("Frame")
    body.Name = "Body"
    body.Size = UDim2.new(1, -16, 1, -(BODY_TOP + FOOTER_H + 4))
    body.Position = UDim2.new(0, 8, 0, BODY_TOP)
    body.BackgroundTransparency = 1
    body.Parent = frame

    local searchBox = Instance.new("TextBox")
    searchBox.Name = "Search"
    searchBox.Size = UDim2.new(1, -16, 0, SEARCH_H)
    searchBox.Position = UDim2.new(0, 8, 0, TITLE_H + TAB_H + 10)
    searchBox.BackgroundColor3 = C.ROW
    searchBox.BorderSizePixel = 0
    searchBox.PlaceholderText = "Search features... (Enter jumps to first match)"
    searchBox.Text = ""
    searchBox.ClearTextOnFocus = false
    searchBox.Font = Enum.Font.Gotham
    searchBox.TextSize = 12
    searchBox.TextColor3 = C.TEXT
    searchBox.PlaceholderColor3 = C.SUB
    searchBox.TextXAlignment = Enum.TextXAlignment.Left
    searchBox.Parent = frame
    addCorner(searchBox, 8)
    local searchPad = Instance.new("UIPadding")
    searchPad.PaddingLeft = UDim.new(0, 10)
    searchPad.Parent = searchBox

    local footer = makeLabel(frame, U.ToggleKey.Name .. " shows/hides  |  click a section to collapse  |  drag to move", UDim2.new(1, -24, 0, FOOTER_H), UDim2.new(0, 12, 1, -FOOTER_H), Enum.Font.Gotham, 10, C.SUB)
    table.insert(uiConnections, footer.InputBegan:Connect(beginDrag))

    local pages, tabButtons, pageRefreshers, orderCounter = {}, {}, {}, {}
    local headerRefreshers = {}
    local activeTab = nil
    local minimized = false

    local function newPage(name)
        local page = Instance.new("ScrollingFrame")
        page.Name = name
        page.Size = UDim2.new(1, 0, 1, 0)
        page.BackgroundTransparency = 1
        page.BorderSizePixel = 0
        page.ScrollBarThickness = 3
        page.ScrollBarImageColor3 = C.OFF
        page.CanvasSize = UDim2.new()
        page.AutomaticCanvasSize = Enum.AutomaticSize.Y
        page.ScrollingDirection = Enum.ScrollingDirection.Y
        page.Visible = false
        page.Parent = body
        local layout = Instance.new("UIListLayout")
        layout.Padding = UDim.new(0, 6)
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Parent = page
        local padding = Instance.new("UIPadding")
        padding.PaddingRight = UDim.new(0, 6)
        padding.PaddingBottom = UDim.new(0, 6)
        padding.Parent = page
        pages[name] = page
        pageRefreshers[name] = {}
        orderCounter[name] = 0
        return page
    end

    local function nextOrder(page)
        orderCounter[page.Name] += 1
        return orderCounter[page.Name]
    end

    local function addRefresher(page, fn)
        table.insert(pageRefreshers[page.Name], fn)
    end

    local function selectTab(name)
        activeTab = name
        for tabName, page in pairs(pages) do
            page.Visible = tabName == name
        end
        for tabName, button in pairs(tabButtons) do
            local on = tabName == name
            button.BackgroundColor3 = on and C.TAB_ON or C.BAR
            button.TextColor3 = on and C.TEXT or C.SUB
            local ul = button:FindFirstChild("Underline")
            if ul then ul.Visible = on end
        end
        for _, refresh in ipairs(pageRefreshers[name]) do
            pcall(refresh)
        end
    end

    local collapsedByPage = {}
    local function rowText(inst)
        local parts = {}
        if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
            parts[#parts + 1] = inst.Text or ""
        end
        for _, d in ipairs(inst:GetDescendants()) do
            if d:IsA("TextLabel") or d:IsA("TextButton") then
                parts[#parts + 1] = d.Text or ""
            end
        end
        return table.concat(parts, " ")
    end
    local function refreshPageVisibility(pageName)
        local page = pages[pageName]
        if not page then return end
        local q = searchBox.Text:lower()
        local groups = collapsedByPage[pageName]
        if not groups then
            for _, child in ipairs(page:GetChildren()) do
                if child:IsA("GuiObject") then
                    child.Visible = q == "" or rowText(child):lower():find(q, 1, true) ~= nil
                end
            end
            return
        end
        for _, row in ipairs(groups.preRows) do
            row.Visible = q == "" or rowText(row):lower():find(q, 1, true) ~= nil
        end
        for _, g in ipairs(groups.list) do
            local anyMatch = false
            for _, row in ipairs(g.rows) do
                if q ~= "" then
                    local match = rowText(row):lower():find(q, 1, true) ~= nil
                    row.Visible = match
                    if match then anyMatch = true end
                else
                    row.Visible = not g.collapsed
                end
            end
            g.label.Visible = q == "" or anyMatch
        end
    end
    local function applySearch(jump)
        local q = searchBox.Text:lower()
        local firstMatch = nil
        for _, pageName in ipairs(TAB_NAMES) do
            refreshPageVisibility(pageName)
            if q ~= "" and not firstMatch then
                for _, child in ipairs(pages[pageName]:GetChildren()) do
                    if child:IsA("GuiObject") and child.Visible and child.Name ~= "SectionHeader" then
                        firstMatch = pageName
                        break
                    end
                end
            end
        end
        if jump and firstMatch and firstMatch ~= activeTab then
            selectTab(firstMatch)
        end
    end
    local searchGen = 0
    table.insert(uiConnections, searchBox:GetPropertyChangedSignal("Text"):Connect(function()
        searchGen += 1
        local gen = searchGen
        task.spawn(function()
            task.wait(0.15)
            if uiAlive and gen == searchGen then applySearch(false) end
        end)
    end))
    table.insert(uiConnections, searchBox.FocusLost:Connect(function(enter)
        if enter then applySearch(true) end
    end))

    local TAB_TEXT_SIZE = 11
    local tabWidths = {}
    do
        local weights, total = {}, 0
        for _, name in ipairs(TAB_NAMES) do
            local okSize, bounds = pcall(TextService.GetTextSize, TextService, TAB_LABELS[name] or name, TAB_TEXT_SIZE, Enum.Font.GothamMedium, Vector2.new(1000, 100))
            weights[name] = (okSize and bounds.X or #name * 6) + 16
            total += weights[name]
        end
        local available = WIDTH - 16 - 4 * (#TAB_NAMES - 1)
        for _, name in ipairs(TAB_NAMES) do
            tabWidths[name] = math.floor(available * weights[name] / total)
        end
    end

    for index, name in ipairs(TAB_NAMES) do
        newPage(name)
        local button = Instance.new("TextButton")
        button.Name = "Tab" .. name
        button.Size = UDim2.new(0, tabWidths[name], 1, 0)
        button.LayoutOrder = index
        button.BackgroundColor3 = C.BAR
        button.BorderSizePixel = 0
        button.AutoButtonColor = false
        button.Text = TAB_LABELS[name] or name
        button.Font = Enum.Font.GothamMedium
        button.TextSize = TAB_TEXT_SIZE
        button.TextColor3 = C.SUB
        button.Parent = tabBar
        addCorner(button, 8)
        local underline = Instance.new("Frame")
        underline.Name = "Underline"
        underline.Size = UDim2.new(1, -12, 0, 2)
        underline.Position = UDim2.new(0, 6, 1, -3)
        underline.BackgroundColor3 = C.ACCENT2
        underline.BorderSizePixel = 0
        underline.Visible = false
        underline.Parent = button
        addCorner(underline, 1)
        tabButtons[name] = button
        table.insert(uiConnections, button.MouseButton1Click:Connect(function()
            selectTab(name)
        end))
    end

    table.insert(uiConnections, minButton.MouseButton1Click:Connect(function()
        minimized = not minimized
        tabBar.Visible = not minimized
        searchBox.Visible = not minimized
        body.Visible = not minimized
        footer.Visible = not minimized
        frame.Size = UDim2.fromOffset(WIDTH, minimized and TITLE_H or HEIGHT)
        minButton.Text = minimized and "+" or "-"
    end))

    local function makeSection(page, text)
        local label = makeLabel(page, string.upper(text), UDim2.new(1, 0, 0, 22), UDim2.new(), Enum.Font.GothamBold, 11, C.SUB)
        label.Name = "SectionHeader"
        label.TextYAlignment = Enum.TextYAlignment.Bottom
        label.LayoutOrder = nextOrder(page)
        return label
    end

    local function makeNote(page, getText)
        local label = makeLabel(page, "", UDim2.new(1, 0, 0, 0), UDim2.new(), Enum.Font.Gotham, 11, C.SUB)
        label.AutomaticSize = Enum.AutomaticSize.Y
        label.TextWrapped = true
        label.TextTruncate = Enum.TextTruncate.None
        label.TextYAlignment = Enum.TextYAlignment.Top
        label.LayoutOrder = nextOrder(page)
        local function refresh()
            label.Text = getText()
        end
        addRefresher(page, refresh)
        refresh()
        return label
    end

    local function makeRow(page, spec)
        local row = Instance.new("Frame")
        row.Name = "Row_" .. spec.id
        row.Size = UDim2.new(1, 0, 0, 50)
        row.BackgroundColor3 = C.ROW
        row.BorderSizePixel = 0
        row.LayoutOrder = nextOrder(page)
        row.Parent = page
        addCorner(row, 8)
        local rowStroke = Instance.new("UIStroke")
        rowStroke.Color = C.STROKE
        rowStroke.Thickness = 1
        rowStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        rowStroke.Parent = row
        makeLabel(row, spec.title, UDim2.new(1, -76, 0, 18), UDim2.new(0, 12, 0, 7), Enum.Font.GothamMedium, 14, C.TEXT)
        local status = makeLabel(row, "", UDim2.new(1, -76, 0, 14), UDim2.new(0, 12, 0, 28), Enum.Font.Gotham, STATUS_TEXT_SIZE, C.SUB)
        status.TextWrapped = true
        status.TextTruncate = Enum.TextTruncate.None
        status.TextYAlignment = Enum.TextYAlignment.Top

        local pill = Instance.new("Frame")
        pill.Size = UDim2.fromOffset(44, 22)
        pill.Position = UDim2.new(1, -56, 0.5, -11)
        pill.BackgroundColor3 = C.OFF
        pill.BorderSizePixel = 0
        pill.Parent = row
        addCorner(pill, 11)
        local knob = Instance.new("Frame")
        knob.Size = UDim2.fromOffset(18, 18)
        knob.Position = PILL_OFF
        knob.BackgroundColor3 = Color3.new(1, 1, 1)
        knob.BorderSizePixel = 0
        knob.Parent = pill
        addCorner(knob, 9)

        local button = Instance.new("TextButton")
        button.Name = "Toggle"
        button.BackgroundTransparency = 1
        button.Text = ""
        button.Size = UDim2.new(1, 0, 1, 0)
        button.Parent = row

        local lastOn, lastText = nil, nil
        local function refresh()
            local on = spec.isOn() and true or false
            local text = spec.getText()
            if text ~= lastText then
                lastText = text
                status.Text = text
                local okSize, bounds = pcall(TextService.GetTextSize, TextService, text, STATUS_TEXT_SIZE, Enum.Font.Gotham, Vector2.new(STATUS_WIDTH, 1000))
                local textHeight = okSize and bounds.Y or 14
                status.Size = UDim2.new(1, -76, 0, textHeight + 2)
                row.Size = UDim2.new(1, 0, 0, math.max(50, 28 + textHeight + 8))
            end
            if on ~= lastOn then
                local first = lastOn == nil
                lastOn = on
                pill.BackgroundColor3 = on and C.ACCENT or C.OFF
                local target = on and PILL_ON or PILL_OFF
                if first then
                    knob.Position = target
                else
                    TweenService:Create(knob, TweenInfo.new(0.12), {Position = target}):Play()
                end
            end
        end
        table.insert(uiConnections, button.MouseButton1Click:Connect(function()
            pcall(spec.setOn, not spec.isOn())
            refresh()
        end))
        addRefresher(page, refresh)
        refresh()
        return row
    end

    local function makeButton(page, text, onClick, color)
        local button = Instance.new("TextButton")
        button.Size = UDim2.new(1, 0, 0, 34)
        button.BackgroundColor3 = color or C.ROW
        button.BorderSizePixel = 0
        button.Font = Enum.Font.GothamMedium
        button.TextSize = 12
        button.TextColor3 = C.TEXT
        button.Text = text
        button.LayoutOrder = nextOrder(page)
        button.Parent = page
        addCorner(button, 8)
        table.insert(uiConnections, button.MouseButton1Click:Connect(function()
            pcall(onClick, button)
        end))
        return button
    end

    local function flashText(button, text, restoreText)
        button.Text = text
        task.delay(1.2, function()
            if uiAlive then
                button.Text = restoreText
            end
        end)
    end

    local function makeStepper(page, title, hint, get, set, step, minValue, maxValue, format)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, 48)
        row.BackgroundColor3 = C.ROW
        row.BorderSizePixel = 0
        row.LayoutOrder = nextOrder(page)
        row.Parent = page
        addCorner(row, 8)
        local rowStroke = Instance.new("UIStroke")
        rowStroke.Color = C.STROKE
        rowStroke.Thickness = 1
        rowStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        rowStroke.Parent = row
        makeLabel(row, title, UDim2.new(1, -140, 0, 18), UDim2.new(0, 12, 0, 6), Enum.Font.GothamMedium, 13, C.TEXT)
        makeLabel(row, hint, UDim2.new(1, -140, 0, 14), UDim2.new(0, 12, 0, 26), Enum.Font.Gotham, 10, C.SUB)
        local valueLabel = makeLabel(row, "", UDim2.fromOffset(48, 26), UDim2.new(1, -86, 0.5, -13), Enum.Font.GothamBold, 12, C.TEXT)
        valueLabel.TextXAlignment = Enum.TextXAlignment.Center
        local function stepButton(text, xOffset, direction)
            local button = Instance.new("TextButton")
            button.Size = UDim2.fromOffset(28, 26)
            button.Position = UDim2.new(1, xOffset, 0.5, -13)
            button.BackgroundColor3 = C.BAR
            button.BorderSizePixel = 0
            button.Text = text
            button.Font = Enum.Font.GothamBold
            button.TextSize = 14
            button.TextColor3 = C.TEXT
            button.Parent = row
            addCorner(button, 6)
            table.insert(uiConnections, button.MouseButton1Click:Connect(function()
                local value = math.clamp((get() or minValue) + direction * step, minValue, maxValue)
                set(math.floor(value * 1000 + 0.5) / 1000)
                valueLabel.Text = string.format(format, get())
            end))
        end
        stepButton("-", -116, -1)
        stepButton("+", -38, 1)
        local function refresh()
            valueLabel.Text = string.format(format, get())
        end
        addRefresher(page, refresh)
        refresh()
    end

    local function makeChips(page, defs)
        local holder = Instance.new("Frame")
        holder.Name = "Chips"
        holder.Size = UDim2.new(1, 0, 0, 0)
        holder.AutomaticSize = Enum.AutomaticSize.Y
        holder.BackgroundTransparency = 1
        holder.LayoutOrder = nextOrder(page)
        holder.Parent = page
        local grid = Instance.new("UIGridLayout")
        grid.CellSize = UDim2.new(0.5, -3, 0, 42)
        grid.CellPadding = UDim2.fromOffset(6, 6)
        grid.SortOrder = Enum.SortOrder.LayoutOrder
        grid.Parent = holder
        for index, def in ipairs(defs) do
            local chip = Instance.new("Frame")
            chip.LayoutOrder = index
            chip.BackgroundColor3 = C.ROW
            chip.BorderSizePixel = 0
            chip.Parent = holder
            addCorner(chip, 8)
            local value = makeLabel(chip, "", UDim2.new(1, -20, 0, 22), UDim2.new(0, 10, 0, 3), Enum.Font.GothamBold, 16, C.TEXT)
            makeLabel(chip, def.caption, UDim2.new(1, -20, 0, 14), UDim2.new(0, 10, 0, 25), Enum.Font.Gotham, 10, C.SUB)
            addRefresher(page, function()
                value.Text = def.get()
            end)
        end
    end

    local function makeSegmented(page, title, choices, get, set)
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, 42)
        row.BackgroundColor3 = C.ROW
        row.BorderSizePixel = 0
        row.LayoutOrder = nextOrder(page)
        row.Parent = page
        addCorner(row, 8)
        makeLabel(row, title, UDim2.new(1, -170, 1, 0), UDim2.new(0, 12, 0, 0), Enum.Font.GothamMedium, 13, C.TEXT)
        local buttons = {}
        local count = #choices
        for index, choice in ipairs(choices) do
            local button = Instance.new("TextButton")
            button.Size = UDim2.fromOffset(70, 26)
            button.Position = UDim2.new(1, -12 - (count - index + 1) * 70 - (count - index) * 4, 0.5, -13)
            button.BackgroundColor3 = C.BAR
            button.BorderSizePixel = 0
            button.AutoButtonColor = false
            button.Text = choice.text
            button.Font = Enum.Font.GothamMedium
            button.TextSize = 12
            button.TextColor3 = C.SUB
            button.Parent = row
            addCorner(button, 6)
            buttons[index] = button
            table.insert(uiConnections, button.MouseButton1Click:Connect(function()
                pcall(set, choice.value)
            end))
        end
        local function refresh()
            local current = get()
            for index, choice in ipairs(choices) do
                local on = choice.value == current
                buttons[index].BackgroundColor3 = on and C.ACCENT or C.BAR
                buttons[index].TextColor3 = on and Color3.new(1, 1, 1) or C.SUB
            end
        end
        addRefresher(page, refresh)
        refresh()
    end

    local function makeDropdown(page, title, getOptions, getValue, setValue, emptyText)
        local holder = Instance.new("Frame")
        holder.Size = UDim2.new(1, 0, 0, 0)
        holder.AutomaticSize = Enum.AutomaticSize.Y
        holder.BackgroundTransparency = 1
        holder.LayoutOrder = nextOrder(page)
        holder.Parent = page
        local holderLayout = Instance.new("UIListLayout")
        holderLayout.Padding = UDim.new(0, 4)
        holderLayout.SortOrder = Enum.SortOrder.LayoutOrder
        holderLayout.Parent = holder

        local header = Instance.new("TextButton")
        header.Size = UDim2.new(1, 0, 0, 42)
        header.LayoutOrder = 1
        header.BackgroundColor3 = C.ROW
        header.BorderSizePixel = 0
        header.Text = ""
        header.Parent = holder
        addCorner(header, 8)
        makeLabel(header, title, UDim2.new(0.4, -12, 1, 0), UDim2.new(0, 12, 0, 0), Enum.Font.GothamMedium, 13, C.TEXT)
        local valueLabel = makeLabel(header, "", UDim2.new(0.6, -12, 1, 0), UDim2.new(0.4, 0, 0, 0), Enum.Font.GothamBold, 12, C.ACCENT)
        valueLabel.TextXAlignment = Enum.TextXAlignment.Right

        local list = Instance.new("Frame")
        list.Size = UDim2.new(1, 0, 0, 0)
        list.AutomaticSize = Enum.AutomaticSize.Y
        list.BackgroundTransparency = 1
        list.LayoutOrder = 2
        list.Visible = false
        list.Parent = holder
        local listLayout = Instance.new("UIListLayout")
        listLayout.Padding = UDim.new(0, 4)
        listLayout.SortOrder = Enum.SortOrder.LayoutOrder
        listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
        listLayout.Parent = list

        local open = false
        local function refresh()
            local value = getValue()
            valueLabel.Text = tostring(value) .. (open and "  ^" or "  v")
        end
        local function rebuild()
            for _, child in ipairs(list:GetChildren()) do
                if child:IsA("TextButton") or child:IsA("TextLabel") then
                    child:Destroy()
                end
            end
            local options = getOptions()
            local current = getValue()
            local currentKey = string.lower(tostring(current))
            if #options == 0 then
                local empty = makeLabel(list, emptyText or "no options", UDim2.new(1, -12, 0, 26), UDim2.new(), Enum.Font.Gotham, 11, C.SUB)
                empty.LayoutOrder = 1
            end
            for index, option in ipairs(options) do
                local selected = string.lower(tostring(option)) == currentKey
                local button = Instance.new("TextButton")
                button.Size = UDim2.new(1, -12, 0, 30)
                button.LayoutOrder = index
                button.BackgroundColor3 = selected and C.TAB_ON or C.ROW
                button.BorderSizePixel = 0
                button.Text = option .. (selected and "   (selected)" or "")
                button.Font = Enum.Font.GothamMedium
                button.TextSize = 12
                button.TextColor3 = C.TEXT
                button.Parent = list
                addCorner(button, 6)
                table.insert(uiConnections, button.MouseButton1Click:Connect(function()
                    pcall(setValue, option)
                    open = false
                    list.Visible = false
                    refresh()
                end))
            end
        end
        table.insert(uiConnections, header.MouseButton1Click:Connect(function()
            open = not open
            if open then
                rebuild()
            end
            list.Visible = open
            refresh()
        end))
        addRefresher(page, refresh)
        refresh()
        return holder
    end

    local function makeLogBox(page, getText)
        local card = Instance.new("Frame")
        card.Size = UDim2.new(1, 0, 0, 0)
        card.AutomaticSize = Enum.AutomaticSize.Y
        card.BackgroundColor3 = C.ROW
        card.BorderSizePixel = 0
        card.LayoutOrder = nextOrder(page)
        card.Parent = page
        addCorner(card, 8)
        local padding = Instance.new("UIPadding")
        padding.PaddingTop = UDim.new(0, 8)
        padding.PaddingBottom = UDim.new(0, 8)
        padding.PaddingLeft = UDim.new(0, 10)
        padding.PaddingRight = UDim.new(0, 10)
        padding.Parent = card
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 0, 0)
        label.AutomaticSize = Enum.AutomaticSize.Y
        label.BackgroundTransparency = 1
        label.Font = Enum.Font.Code
        label.TextSize = 10
        label.TextColor3 = C.SUB
        label.TextWrapped = true
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.TextYAlignment = Enum.TextYAlignment.Top
        label.Parent = card
        addRefresher(page, function()
            label.Text = getText()
        end)
    end

    local function startStop(group)
        return function(on)
            if on then
                api[group].Start()
            else
                api[group].Stop()
            end
        end
    end

    local FEATURES = {
        reroll = {
            title = "Worker reroll (rarity + roles)",
            isOn = function() return rerollRunning end,
            setOn = startStop("Reroll"),
            getText = function()
                local r = stats.reroll
                local R = CONFIG.Reroll
                local roles = {}
                for role, on in pairs(type(R.Roles) == "table" and R.Roles or {}) do
                    if on == true then
                        roles[#roles + 1] = role
                    end
                end
                table.sort(roles)
                local text = r.status .. " | " .. tostring(R.Rarity) .. " -> " .. (#roles > 0 and table.concat(roles, ", ") or "no roles ticked")
                if r.rolls > 0 then
                    text = text .. " | rolls " .. r.rolls .. " | spent " .. formatNumber(r.spent)
                end
                return text
            end,
        },
        wake = {
            title = "Wake sleeping workers",
            isOn = function() return wakeRunning end,
            setOn = startStop("WakeBot"),
            getText = function()
                local w = stats.wake
                return w.status .. " | woken " .. w.woken .. " | failed " .. w.failed
            end,
        },
        angpao = {
            title = "Auto collect angpao",
            isOn = function() return angpaoRunning end,
            setOn = startStop("Angpao"),
            getText = function()
                local a = stats.angpao
                return a.status .. " | collected " .. a.collected .. " | skipped " .. a.skipped
            end,
        },
        trident = {
            title = "Auto-catch runaways",
            isOn = function() return tridentRunning end,
            setOn = startStop("Trident"),
            getText = function()
                local t = stats.trident
                local T = CONFIG.Trident
                local how
                if T.Mode == "auto" then
                    how = "auto [" .. (T.ChosenWeapon or (T.AutoUseHeld ~= false and "held weapon" or (T.WeaponName .. "/" .. T.SwingWeaponName))) .. "] | thrown " .. t.thrown .. " | swung " .. t.swings
                elseif T.Mode == "swing" then
                    how = "swing " .. T.SwingWeaponName .. " | swung " .. t.swings
                else
                    how = "throw " .. T.WeaponName .. " | thrown " .. t.thrown
                end
                return t.status .. " | " .. how .. " | caught " .. t.caught .. " | failed " .. t.failed
            end,
        },
        assign = {
            title = "Auto assign customers",
            isOn = function() return assignRunning end,
            setOn = startStop("Assign"),
            getText = function()
                local k = stats.kitchen
                local text = k.assignStatus
                if k.assigned > 0 then
                    text = text .. " | seated " .. k.assigned
                end
                if (k.rejected or 0) > 0 then
                    text = text .. " | rejected " .. k.rejected
                end
                return text
            end,
        },
        simpleall = {
            id = "simpleall",
            title = "Auto all (Simple mode)",
            isOn = function()
                return (api.Assign.IsRunning and api.Assign.IsRunning())
                    or (api.Serve.IsRunning and api.Serve.IsRunning())
                    or (api.Softdrink.IsRunning and api.Softdrink.IsRunning())
                    or (api.Ihaw.IsRunning and api.Ihaw.IsRunning())
                    or (api.PutoBumbong.IsRunning and api.PutoBumbong.IsRunning())
                    or (api.Fishball.IsRunning and api.Fishball.IsRunning())
            end,
            setOn = function(on)
                log("Auto all (Simple mode) clicked -> " .. (on and "ON" or "OFF"))
                if on then
                    CONFIG.AssignFilter.AssignAll = true; CONFIG.AssignFilter.SelectedOnly = false
                    pcall(api.Assign.Start); pcall(api.Serve.Start); pcall(api.Softdrink.Start); pcall(api.Ihaw.Start); pcall(api.PutoBumbong.Start); pcall(api.Fishball.Start); pcall(api.Wash.Start); pcall(api.Grocery.Start)
                else
                    CONFIG.AssignFilter.AssignAll = false; CONFIG.AssignFilter.SelectedOnly = false
                    pcall(api.Assign.Stop); pcall(api.Serve.Stop); pcall(api.Softdrink.Stop); pcall(api.Ihaw.Stop); pcall(api.PutoBumbong.Stop); pcall(api.Fishball.Stop); pcall(api.Wash.Stop)
                    task.delay(0.8, function()
                        if not (api.Assign.IsRunning and api.Assign.IsRunning()) and not (api.Serve.IsRunning and api.Serve.IsRunning()) and not (api.Softdrink.IsRunning and api.Softdrink.IsRunning()) and not (api.Ihaw.IsRunning and api.Ihaw.IsRunning()) and not (api.PutoBumbong.IsRunning and api.PutoBumbong.IsRunning()) and not (api.Fishball.IsRunning and api.Fishball.IsRunning()) then
                            pcall(api.Wash.Stop)
                        end
                    end)
                end
            end,
            getText = function()
                local n = 0
                if api.Assign.IsRunning and api.Assign.IsRunning() then n += 1 end
                if api.Serve.IsRunning and api.Serve.IsRunning() then n += 1 end
                if api.Softdrink.IsRunning and api.Softdrink.IsRunning() then n += 1 end
                if api.Ihaw.IsRunning and api.Ihaw.IsRunning() then n += 1 end
                if api.PutoBumbong.IsRunning and api.PutoBumbong.IsRunning() then n += 1 end
                if api.Fishball.IsRunning and api.Fishball.IsRunning() then n += 1 end
                return n .. " of 6 running"
            end,
        },
        manualall = {
            id = "manualall",
            title = "Auto all (Manual mode)",
            isOn = function()
                local cooking = api.ManualCook.IsCooking and api.ManualCook.IsCooking()
                local tasks = api.ManualCook.IsTasksRunning and api.ManualCook.IsTasksRunning()
                return cooking or tasks
                    or (api.ManualCook.IsRiceRunning and api.ManualCook.IsRiceRunning())
                    or (api.Softdrink.IsRunning and api.Softdrink.IsRunning())
                    or (api.Ihaw.IsRunning and api.Ihaw.IsRunning())
                    or (api.PutoBumbong.IsRunning and api.PutoBumbong.IsRunning())
                    or (api.Fishball.IsRunning and api.Fishball.IsRunning())
            end,
            setOn = function(on)
                log("Auto all (Manual mode) clicked -> " .. (on and "ON" or "OFF"))
                if on then
                    CONFIG.AssignFilter.AssignAll = true; CONFIG.AssignFilter.SelectedOnly = false
                    CONFIG.ManualCook.Scoop = true
                    CONFIG.ManualCook.Bussing = true
                    CONFIG.ManualCook.Rice = true
                    pcall(api.ManualCook.Start); pcall(api.Assign.Start); pcall(api.Serve.Start); pcall(api.Softdrink.Start); pcall(api.Wash.Start); pcall(api.Grocery.Start); pcall(api.Ihaw.Start); pcall(api.PutoBumbong.Start); pcall(api.Fishball.Start)
                else
                    CONFIG.ManualCook.Scoop = false
                    CONFIG.ManualCook.Bussing = false
                    CONFIG.ManualCook.Rice = false
                    CONFIG.AssignFilter.AssignAll = false; CONFIG.AssignFilter.SelectedOnly = false
                    pcall(api.Assign.Stop); pcall(api.Softdrink.Stop); pcall(api.ManualCook.Stop); pcall(api.Serve.Stop); pcall(api.Ihaw.Stop); pcall(api.PutoBumbong.Stop); pcall(api.Fishball.Stop); pcall(api.Wash.Stop)
                    task.delay(0.8, function()
                        local mc = api.ManualCook.IsRunning and api.ManualCook.IsRunning()
                        if not mc and not CONFIG.ManualCook.Scoop and not CONFIG.ManualCook.Bussing and not CONFIG.ManualCook.Rice and not (api.Ihaw.IsRunning and api.Ihaw.IsRunning()) and not (api.PutoBumbong.IsRunning and api.PutoBumbong.IsRunning()) and not (api.Fishball.IsRunning and api.Fishball.IsRunning()) then
                            pcall(api.Wash.Stop)
                        end
                    end)
                end
            end,
            getText = function()
                local n = 0
                if api.ManualCook.IsCooking and api.ManualCook.IsCooking() then n += 1 end
                if CONFIG.ManualCook.Scoop and api.ManualCook.IsRunning and api.ManualCook.IsRunning() then n += 1 end
                if CONFIG.ManualCook.Bussing and api.ManualCook.IsRunning and api.ManualCook.IsRunning() then n += 1 end
                if api.Softdrink.IsRunning and api.Softdrink.IsRunning() then n += 1 end
                if api.Ihaw.IsRunning and api.Ihaw.IsRunning() then n += 1 end
                if api.PutoBumbong.IsRunning and api.PutoBumbong.IsRunning() then n += 1 end
                if CONFIG.ManualCook.Rice and api.ManualCook.IsRunning() then n += 1 end
                if api.Fishball.IsRunning and api.Fishball.IsRunning() then n += 1 end
                return n .. " of 8 running"
            end,
        },
        _simple = {assign = true, serve = true, softdrink = true, ihaw = true, putobumbong = true, fishball = true},
        _manual = {manualcook = true, servedish = true, pickupdirty = true, putobumbong = true, fishball = true, autocookrice = true},
        serve = {
            title = "Auto serve dishes",
            isOn = function() return serveRunning end,
            setOn = startStop("Serve"),
            getText = function()
                local k = stats.kitchen
                local text = k.serveStatus
                if k.collected > 0 or k.served > 0 then
                    text = text .. " | collected " .. k.collected .. " | served " .. k.served .. " | trips " .. k.trips
                end
                if k.failed > 0 then
                    text = text .. " | failed " .. k.failed
                end
                return text
            end,
        },
        softdrink = {
            title = "Auto give softdrinks",
            isOn = function() return softdrinkRunning end,
            setOn = startStop("Softdrink"),
            getText = function()
                local d = stats.softdrink
                return d.status .. " | given " .. d.given .. " | failed " .. d.failed
            end,
        },
        ihaw = {
            title = "Auto cook ihaw",
            isOn = function() return api.Ihaw.IsRunning() end,
            setOn = startStop("Ihaw"),
            getText = function()
                local i = stats.ihaw
                local text = i.status
                if i.cooked > 0 or i.failed > 0 then
                    text = text .. " | cooked " .. i.cooked .. " | failed " .. i.failed
                end
                return text
            end,
        },
        fishball = {
            title = "Auto cook fishballan",
            isOn = function() return api.Fishball.IsRunning() end,
            setOn = startStop("Fishball"),
            getText = function()
                local f = stats.fishball
                local text = f.status
                if f.cooked > 0 or f.failed > 0 then
                    text = text .. " | cooked " .. f.cooked .. " | failed " .. f.failed
                end
                return text
            end,
        },
        putobumbong = {
            title = "Auto cook bibingka & puto bumbong",
            isOn = function() return api.PutoBumbong.IsRunning() end,
            setOn = startStop("PutoBumbong"),
            getText = function()
                local p = stats.putobumbong
                local text = p.status
                if p.cooked > 0 or p.failed > 0 then
                    text = text .. " | cooked " .. p.cooked .. " | failed " .. p.failed
                end
                return text
            end,
        },
        manualcook = {
            title = "Auto cook (manual mode)",
            isOn = function()
                if api.ManualCook.IsCooking then
                    return api.ManualCook.IsCooking()
                end
                return api.ManualCook.IsRunning()
            end,
            setOn = startStop("ManualCook"),
            getText = function()
                local m = stats.manualcook
                local text = m.status
                if m.cooked > 0 or m.failed > 0 then
                    text = text .. " | cooked " .. m.cooked .. " | failed " .. m.failed
                end
                if (m.served or 0) > 0 then
                    text = text .. " | served " .. m.served
                end
                if m.last ~= "" then
                    text = text .. " | last " .. m.last
                end
                return text
            end,
        },
        servedish = {
            title = "Auto serve dish",
            isOn = function() return CONFIG.ManualCook.Scoop == true and api.ManualCook.IsRunning() end,
            setOn = function(on)
                CONFIG.ManualCook.Scoop = on
                if on then
                    -- manual-mode scooping lives in the ManualCook loop; run it
                    -- WITHOUT requiring the Auto cook toggle (this is not the
                    -- Simple-mode Serve delivery loop)
                    if api.ManualCook.StartTasks then
                        api.ManualCook.StartTasks()
                    end
                else
                    if api.ManualCook.StopTasks then
                        api.ManualCook.StopTasks()
                    end
                end
            end,
            getText = function()
                local m = stats.manualcook
                local text = CONFIG.ManualCook.Scoop and "scooping plates" or "off"
                if (m.served or 0) > 0 then
                    text = text .. " | served " .. m.served
                end
                return text
            end,
        },
        pickupdirty = {
            title = "Auto pick up dirty dish",
            isOn = function() return CONFIG.ManualCook.Bussing == true and api.ManualCook.IsRunning() end,
            setOn = function(on)
                CONFIG.ManualCook.Bussing = on
                if on then
                    -- dirty pickup runs in the ManualCook loop without Auto cook;
                    -- also start the washer so deposited dishes get washed
                    if api.ManualCook.StartTasks then
                        api.ManualCook.StartTasks()
                    end
                    api.Wash.Start()
                else
                    -- only stop the loop if cooking/tasks are both off;
                    -- the washer has its own toggle and is left alone
                    if api.ManualCook.StopTasks then
                        api.ManualCook.StopTasks()
                    end
                end
            end,
            getText = function()
                local m = stats.manualcook
                local text = "bussing " .. (m.bussed or 0)
                if stats.wash.washed > 0 then
                    text = text .. " | washed " .. stats.wash.washed
                end
                return text
            end,
        },
        autocookrice = {
            title = "Auto cook rice",
            isOn = function() return CONFIG.ManualCook.Rice == true and api.ManualCook.IsRunning() end,
            setOn = function(on)
                CONFIG.ManualCook.Rice = on
                if on then
                    -- rice runs in the ManualCook loop without Auto cook, and
                    -- starts as soon as the cooker is available
                    if api.ManualCook.StartTasks then
                        api.ManualCook.StartTasks()
                    end
                else
                    if api.ManualCook.StopTasks then
                        api.ManualCook.StopTasks()
                    end
                end
            end,
            getText = function()
                local m = stats.manualcook
                local text = CONFIG.ManualCook.Rice == true and "rice when cooker free" or "off"
                if (m.riceCooked or 0) > 0 then
                    text = text .. " | batches " .. m.riceCooked
                end
                return text
            end,
        },
        santagift = {
            title = "Auto claim Santa gift",
            isOn = function() return api.SantaGift.IsRunning() end,
            setOn = startStop("SantaGift"),
            getText = function()
                local g = stats.santaGift
                local text = g.status
                if g.claimed > 0 or g.failed > 0 then
                    text = text .. " | opened " .. g.claimed .. " | failed " .. g.failed
                    if g.last ~= "" then
                        text = text .. " | last " .. g.last
                    end
                end
                return text
            end,
        },
        wash = {
            title = "Auto wash dishes",
            isOn = function() return api.Wash.IsRunning() end,
            setOn = startStop("Wash"),
            getText = function()
                local w = stats.wash
                local text = w.status
                if w.trips > 0 or w.failed > 0 then
                    text = text .. " | trips " .. w.trips .. " | washed " .. w.washed .. " | failed " .. w.failed
                end
                return text
            end,
        },
        grocery = {
            title = "Auto buy ingredients (all)",
            isOn = function() return api.Grocery.IsRunning() end,
            setOn = startStop("Grocery"),
            getText = function()
                local g = stats.grocery
                local text = g.status
                if g.bought > 0 then
                    text = text .. " | bought " .. g.bought .. " | spent " .. formatNumber(g.spent)
                end
                return text
            end,
        },
        garbage = {
            title = "Auto garbage (truck)",
            isOn = function() return api.Garbage.IsRunning() end,
            setOn = startStop("Garbage"),
            getText = function()
                local g = stats.garbage
                local text = g.status
                if g.thrown > 0 or g.failed > 0 then
                    text = text .. " | thrown " .. g.thrown .. " | failed " .. g.failed
                end
                return text
            end,
        },
        carol = {
            title = "Auto carol (angpao caroling)",
            isOn = function() return api.Carol.IsRunning() end,
            setOn = startStop("Carol"),
            getText = function()
                local c = stats.carol
                local text = c.status
                if c.songs > 0 or c.failed > 0 then
                    text = text .. " | songs " .. c.songs .. " | perfect " .. c.perfect .. "/" .. c.notes .. " | angpao +" .. formatNumber(c.reward) .. " | failed " .. c.failed
                end
                return text
            end,
        },
        xmas = {
            title = "Protect the Christmas Tree (goblins)",
            isOn = function() return api.Events.Xmas.IsRunning() end,
            setOn = function(on)
                if on then
                    api.Events.Xmas.Start()
                else
                    api.Events.Xmas.Stop()
                end
            end,
            getText = function()
                local x = stats.xmas
                local text = x.status
                if x.swings > 0 then
                    text = text .. " | swings " .. x.swings .. " | accepted " .. x.confirmed .. "/" .. (x.confirmed + x.rejected)
                        .. " | best box " .. x.maxBox .. " | jumps " .. x.jumps
                end
                if x.last ~= "" then
                    text = text .. " | " .. x.last
                end
                return text
            end,
        },
        discordnotify = {
            title = "Discord alerts (goblin & angpao)",
            isOn = function() return api.DiscordNotify.IsRunning() end,
            setOn = startStop("DiscordNotify"),
            getText = function()
                local d = stats.discordNotify
                local text = d.status .. " | goblin " .. (d.goblin and "active" or "idle") .. " | angpao rain " .. (d.angpao and "active" or "idle")
                if d.sent > 0 or d.failed > 0 then
                    text = text .. " | sent " .. d.sent .. " failed " .. d.failed
                end
                return text
            end,
        },
        adminrain = {
            title = "Auto collect Ang Pao Rain",
            isOn = function() return api.AdminAbuse.Rain.IsRunning() end,
            setOn = function(on)
                if on then
                    api.AdminAbuse.Rain.Start()
                else
                    api.AdminAbuse.Rain.Stop()
                end
            end,
            getText = function()
                local r = stats.adminRain
                local text = (api.AdminAbuse.Rain.IsEventActive() and "RAIN ACTIVE | " or "") .. r.status
                if r.waiting > 0 then
                    text = text .. " | waiting " .. r.waiting
                end
                return text .. " | paid " .. r.collected .. " | skipped " .. r.skipped
            end,
        },
        admindouble = {
            title = "Auto Double Angpao (rain only)",
            isOn = function() return api.AdminAbuse.Double.IsRunning() end,
            setOn = function(on)
                if on then
                    api.AdminAbuse.Double.Start()
                else
                    api.AdminAbuse.Double.Stop()
                end
            end,
            getText = function()
                local d = stats.adminDouble
                local text = (api.AdminAbuse.Double.IsEventActive() and "RAIN ACTIVE | " or "") .. d.status
                return text .. " | potions " .. d.count .. " | used " .. d.used
            end,
        },
        admingift = {
            title = "Auto collect Gift Rain",
            isOn = function() return api.AdminAbuse.Gift.IsRunning() end,
            setOn = function(on)
                if on then
                    api.AdminAbuse.Gift.Start()
                else
                    api.AdminAbuse.Gift.Stop()
                end
            end,
            getText = function()
                local g = stats.adminGift
                local text = (api.AdminAbuse.Gift.IsEventActive() and "GIFT RAIN ACTIVE | " or "") .. g.status
                if g.waiting > 0 then
                    text = text .. " | waiting " .. g.waiting
                end
                return text .. " | gifts " .. g.collected .. " | confirmed " .. g.confirmed .. " | skipped " .. g.skipped
            end,
        },
        adminpiso = {
            title = "Auto buy Piso Deals items (up to â‚±99)",
            isOn = function() return api.AdminAbuse.Piso.IsRunning() end,
            setOn = function(on)
                if on then
                    api.AdminAbuse.Piso.Start()
                else
                    api.AdminAbuse.Piso.Stop()
                end
            end,
            getText = function()
                local p = stats.adminPiso
                local text = p.status .. " | bought " .. p.bought .. " | spent â‚±" .. p.spent .. " | failed " .. p.failed
                if p.last ~= "" then
                    text = text .. " | " .. p.last
                end
                return text
            end,
        },
        adminshop = {
            title = "Auto buy Shop deals (up to â‚±99)",
            isOn = function() return api.AdminAbuse.ShopDeals.IsRunning() end,
            setOn = function(on)
                if on then
                    api.AdminAbuse.ShopDeals.Start()
                else
                    api.AdminAbuse.ShopDeals.Stop()
                end
            end,
            getText = function()
                local s = stats.adminShop
                local text = s.status .. " | bought " .. s.bought .. " | spent â‚±" .. s.spent .. " | failed " .. s.failed
                if s.last ~= "" then
                    text = text .. " | " .. s.last
                end
                return text
            end,
        },
        adminmerchant = {
            title = "Auto buy merchant deals (up to â‚±99)",
            isOn = function() return api.AdminAbuse.MerchantDeals.IsRunning() end,
            setOn = function(on)
                if on then
                    api.AdminAbuse.MerchantDeals.Start()
                else
                    api.AdminAbuse.MerchantDeals.Stop()
                end
            end,
            getText = function()
                local m = stats.adminMerchant
                local text = m.status .. " | bought " .. m.bought .. " | spent â‚±" .. m.spent .. " | failed " .. m.failed
                if m.last ~= "" then
                    text = text .. " | " .. m.last
                end
                return text
            end,
        },
    }
    local FEATURE_ORDER = {"reroll", "wake", "angpao", "trident", "assign", "serve", "softdrink", "ihaw", "putobumbong", "fishball", "manualcook", "servedish", "pickupdirty", "autocookrice", "grocery", "garbage", "wash", "santagift", "carol", "xmas", "discordnotify", "adminrain", "admindouble", "admingift", "adminpiso", "adminshop", "adminmerchant"}
    for _, id in ipairs(FEATURE_ORDER) do
        FEATURES[id].id = id
    end
    FEATURES._simple = {assign = true, serve = true, softdrink = true, ihaw = true, putobumbong = true, fishball = true}
    FEATURES._manual = {manualcook = true, servedish = true, pickupdirty = true, putobumbong = true, fishball = true, autocookrice = true}
    FEATURES._npcTemplates = function()
        local templates = {}
        local okNC, NC = pcall(function()
            return require(ReplicatedStorage.Modules.NPCConfig)
        end)
        if okNC and type(NC) == "table" and type(NC.Types) == "table" then
            for name in pairs(NC.Types) do
                templates[#templates + 1] = tostring(name)
            end
        end
        if #templates == 0 then
            templates = {"Belle", "Bubbles", "Melody", "SantaBubbles", "Sharmaine"}
        end
        table.sort(templates)
        local F = CONFIG.AssignFilter
        if type(F.Templates) ~= "table" then
            F.Templates = {}
        end
        for _, tn in ipairs(templates) do
            if F.Templates[tn] == nil then
                F.Templates[tn] = false
            end
        end
        return templates
    end
    local RUNAWAY_AUTO_LABEL = "Auto (held weapon)"

    local function pickRunawayWeapon(name)
        if type(name) == "string" and name ~= "" and api.Trident.SetWeapon(name, "auto") then
            -- the pick must be the weapon actually used for catching,
            -- not whatever happens to be held (e.g. the cooking Pan)
            api.Trident.SetAutoUseHeld(false)
            log("Runaway weapon: " .. name)
            return name
        end
        return nil
    end

    local function applyRunawayPick(sel)
        if sel == RUNAWAY_AUTO_LABEL then
            -- use whatever weapon the user is currently holding (role
            -- auto-detected by the catch logic: thrower or swinger)
            api.Trident.SetAutoUseHeld(true)
            CONFIG.Trident.ChosenWeapon = nil
            log("Runaway weapon: Auto (uses held weapon)")
            return sel
        end
        return pickRunawayWeapon(sel)
    end

    local function currentRunawayPick()
        if CONFIG.Trident.ChosenWeapon then
            return CONFIG.Trident.ChosenWeapon
        end
        if CONFIG.Trident.AutoUseHeld ~= false then
            return RUNAWAY_AUTO_LABEL
        end
        return api.Trident.GetWeapon("auto")
    end

    local function cycleRunawayWeapon()
        local weapons = {RUNAWAY_AUTO_LABEL}
        for _, n in ipairs(api.Trident.ListWeapons("auto")) do
            weapons[#weapons + 1] = n
        end
        local current = currentRunawayPick()
        local idx = 0
        for i, n in ipairs(weapons) do
            if n == current then
                idx = i
                break
            end
        end
        return applyRunawayPick(weapons[(idx % #weapons) + 1])
    end

    FEATURES._addWeaponPicker = function(addButton)
        addButton("Runaway weapon: click to cycle (Auto = held weapon)", function(button, flash)
            local name = cycleRunawayWeapon()
            if flash and name then
                flash("Weapon: " .. name)
            end
        end)
    end

    FEATURES._addWeaponPickerWind = function(sec)
        local values = {RUNAWAY_AUTO_LABEL}
        for _, n in ipairs(api.Trident.ListWeapons("auto")) do
            values[#values + 1] = n
        end
        local value = RUNAWAY_AUTO_LABEL
        local current = currentRunawayPick()
        for _, n in ipairs(values) do
            if n == current then
                value = n
                break
            end
        end
        sec:Dropdown({
            Title = "Runaway weapon",
            Desc = "Auto = use the weapon you are holding; a specific weapon is unequip/equip-forced for catching, then your task tool is restored",
            Values = values,
            Value = value,
            Callback = function(sel)
                if sel then
                    applyRunawayPick(sel)
                end
            end,
        })
    end

    FEATURES._addNpcFilterWind = function(sec, addToggle, shopSync)
        local templates = FEATURES._npcTemplates()
        addToggle({
            id = "npcassignall",
            title = "Assign all NPCs",
            isOn = function() return CONFIG.AssignFilter.AssignAll == true end,
            setOn = function(on)
                CONFIG.AssignFilter.AssignAll = on and true or false
                if on then
                    CONFIG.AssignFilter.SelectedOnly = false
                    pcall(api.Assign.Start)
                end
            end,
            getText = function()
                if CONFIG.AssignFilter.AssignAll == true then
                    return "all fronts assigned"
                elseif CONFIG.AssignFilter.SelectedOnly == true then
                    return "only checked NPCs assigned, others rejected"
                end
                return "no NPCs assigned"
            end,
        })
        addToggle({
            id = "npcselectedonly",
            title = "Assign selected only",
            isOn = function() return CONFIG.AssignFilter.SelectedOnly == true end,
            setOn = function(on)
                CONFIG.AssignFilter.SelectedOnly = on and true or false
                if on then
                    CONFIG.AssignFilter.AssignAll = false
                    pcall(api.Assign.Start)
                end
            end,
            getText = function()
                return CONFIG.AssignFilter.SelectedOnly == true and "only checked NPCs assigned, others rejected" or "off"
            end,
        })
        local dropValues = templates
        local populating = true
        local dd = sec:Dropdown({
            Title = "NPCs to assign",
            Desc = "Selected = assign; unselected = rejected (when Assign all is off)",
            Values = dropValues,
            Multi = true,
            AllowNone = true,
            Callback = function(selected)
                if type(selected) ~= "table" then
                    return
                end
                local F = CONFIG.AssignFilter
                if type(F.Templates) ~= "table" then
                    F.Templates = {}
                end
                if populating then
                    for _, tn in ipairs(templates) do
                        F.Templates[tn] = false
                    end
                    for _, tn in ipairs(selected) do
                        if tn ~= "All" then
                            F.Templates[tn] = true
                        end
                    end
                    return
                end
                for _, tn in ipairs(templates) do
                    F.Templates[tn] = false
                end
                for _, tn in ipairs(selected) do
                    F.Templates[tn] = true
                end
                log("NPC filter select: n=" .. #selected)
                if dd and type(dd.Close) == "function" then
                    pcall(function() dd:Close() end)
                    task.delay(0.35, function() pcall(function() dd:Close() end) end)
                end
                if CONFIG.AssignFilter.SelectedOnly == true then
                    pcall(api.Assign.Start)
                end
            end,
        })

        if dd then
            local checkedNow = {}
            for _, tn in ipairs(templates) do
                if CONFIG.AssignFilter.Templates[tn] then
                    checkedNow[#checkedNow + 1] = tn
                end
            end
            pcall(function() dd:Select(checkedNow) end)
            populating = false
        end

        if shopSync and dd then
            local items = {}
            for _, tn in ipairs(templates) do
                items[#items + 1] = {Key = tn, Name = tn}
            end
            shopSync[#shopSync + 1] = {items = items, module = {IsItem = function(k) return CONFIG.AssignFilter.Templates[k] == true end}, el = dd, lastKey = ""}
        end
    end
    FEATURES._addNpcFilter = function(addToggle)
        local templates = FEATURES._npcTemplates()
        addToggle({
            id = "npcassignall",
            title = "Assign all NPCs",
            isOn = function() return CONFIG.AssignFilter.AssignAll == true end,
            setOn = function(on)
                CONFIG.AssignFilter.AssignAll = on and true or false
                if on then
                    CONFIG.AssignFilter.SelectedOnly = false
                    pcall(api.Assign.Start)
                end
            end,
            getText = function()
                if CONFIG.AssignFilter.AssignAll == true then
                    return "all fronts assigned"
                elseif CONFIG.AssignFilter.SelectedOnly == true then
                    return "only checked NPCs assigned, others rejected"
                end
                return "no NPCs assigned"
            end,
        })
        addToggle({
            id = "npcselectedonly",
            title = "Assign selected only",
            isOn = function() return CONFIG.AssignFilter.SelectedOnly == true end,
            setOn = function(on)
                CONFIG.AssignFilter.SelectedOnly = on and true or false
                if on then
                    CONFIG.AssignFilter.AssignAll = false
                    pcall(api.Assign.Start)
                end
            end,
            getText = function()
                return CONFIG.AssignFilter.SelectedOnly == true and "only checked NPCs assigned, others rejected" or "off"
            end,
        })
        for _, tn in ipairs(templates) do
            local tname = tn
            addToggle({
                id = "npc_" .. tname,
                title = tname,
                isOn = function() return CONFIG.AssignFilter.Templates[tname] == true end,
                setOn = function(on) CONFIG.AssignFilter.Templates[tname] = on and true or false end,
                getText = function() return "" end,
            })
        end
    end

    local function runningCount()
        local n = 0
        for _, id in ipairs(FEATURE_ORDER) do
            if FEATURES[id].isOn() then
                n += 1
            end
        end
        return n
    end

    table.insert(headerRefreshers, function()
        local n = runningCount()
        badge.Text = n .. "/" .. #FEATURE_ORDER .. " on"
        badge.TextColor3 = n > 0 and C.ACCENT or C.SUB
    end)

    local LAYOUT = {
        Quests = {},
        Karinderya = {
            {"Cleanup", {"garbage"}},
            {"Gifts", {"santagift"}},
        },
        ["Simple Mode"] = {
            {"Auto (Simple mode)", {"simpleall", "serve", "softdrink", "ihaw", "putobumbong", "fishball", "wash"}},
        },
        ["Manual Mode"] = {
            {"Auto (Manual mode)", {"manualall", "manualcook", "servedish", "pickupdirty", "autocookrice", "softdrink", "ihaw", "putobumbong", "fishball", "wash"}},
        },
        Shop = {
            {"Ingredients", {"grocery"}},
        },
        Outdoors = {
            {"Collecting and catching", {"angpao", "trident"}},
            {"Events", {"carol"}},
        },
        Events = {
            {"Protect the Christmas Tree", {"xmas", "discordnotify"}},
        },
        ["Admin Abuse"] = {
            {"Rain events", {"adminrain", "admindouble", "admingift"}},
            {"Deal buyers (items â‚±1â€“â‚±99)", {"adminpiso", "adminshop", "adminmerchant"}},
        },
    }
    for pageName, sections in pairs(LAYOUT) do
        local page = pages[pageName]
        for _, section in ipairs(sections) do
            makeSection(page, section[1])
            for _, id in ipairs(section[2]) do
                makeRow(page, FEATURES[id])
                if id == "simpleall" or id == "manualall" then
                    FEATURES._addNpcFilter(function(spec) makeRow(page, spec) end)
                end
                if id == "trident" then
                    FEATURES._addWeaponPicker(function(text, fn)
                        makeButton(page, text, function(button)
                            fn(button, function(t) flashText(button, t, text) end)
                        end)
                    end)
                end
            end
        end
    end

    if U.Library == "windui" then
        -- Background thread: a hanging HttpGet (some mobile executors stall
        -- on the GitHub release fetch) must not block the main chunk before
        -- boot. Built-in UI shows meanwhile; swapped out on WindUI success.
        task.spawn(function()
        local okWind, windErr = pcall(function()
            local WindUI = nil
            for attempt = 1, 2 do
                local okW, resW = pcall(function()
                    return loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
                end)
                if okW and resW then WindUI = resW; break end
                if attempt == 1 then task.wait(1) end
            end
            if not WindUI then error("WindUI loadstring returned nil after 2 attempts") end
            windWindow = WindUI:CreateWindow({
                Title = "Karinderya",
                Icon = "utensils",
                Folder = "KarinderyaWorkersWindUI",
                Size = UDim2.fromOffset(600, 540),
                Theme = "Dark",
                ToggleKey = U.ToggleKey,
                Search = true,
            })
            if windWindow.SetToggleKey then pcall(function() windWindow:SetToggleKey(U.ToggleKey) end) end
            if not U.StartVisible then pcall(function() windWindow:Toggle(false) end) end

            local function notify(title, content)
                pcall(function() WindUI:Notify({Title = title, Content = content, Duration = 4, Icon = "utensils"}) end)
            end
            local windTabs = {}
            local TAB_TITLES = {Home = "Home", Karinderya = "Spot", Quests = "Quests", Workers = "Workers", Outdoors = "Outdoors", Events = "Events", Shop = "Shop", ["Admin Abuse"] = "Admin", Tools = "Tools"}
            local function getTab(pageName)
                if not windTabs[pageName] then
                    windTabs[pageName] = windWindow:Tab({Title = TAB_TITLES[pageName] or pageName})
                end
                return windTabs[pageName]
            end
            for _, n in ipairs(TAB_NAMES) do getTab(n) end
            local liveParas, toggleSync, roleSync, shopSync, sliderSync = {}, {}, {}, {}, {}
            local function setPara(el, txt)
                if not el then return end
                if type(el.SetDesc) == "function" and pcall(function() el:SetDesc(txt) end) then return end
                if type(el.Set) == "function" then pcall(function() el:Set(txt) end) end
            end
            local function livePara(container, title, fn)
                local el = nil
                local okP, created = pcall(function() return container:Paragraph({Title = title, Desc = fn()}) end)
                if okP then el = created; liveParas[#liveParas + 1] = {el = el, fn = fn} end
                return el
            end
            local function featureToggle(container, spec)
                local el = container:Toggle({
                    Title = spec.title,
                    Desc = spec.getText(),
                    Value = spec.isOn() and true or false,
                    Callback = function(state) if not toggleSync._lock then pcall(spec.setOn, state) end end,
                })
                toggleSync[#toggleSync + 1] = {el = el, spec = spec}
                return el
            end
            local function dashboardText()
                local lp = LocalPlayer
                local piso = "?"
                local ls = lp:FindFirstChild("leaderstats")
                if ls then
                    for _, n in ipairs({"Piso", "Cash", "Money", "Pesos"}) do
                        local v = ls:FindFirstChild(n)
                        if v and (v:IsA("IntValue") or v:IsA("NumberValue")) then piso = formatNumber(v.Value); break end
                    end
                end
                return table.concat({
                    string.format("Angpao %s   |   Piso %s", formatNumber(lp:GetAttribute("Angpao") or 0), piso),
                    string.format("Cooking: %s (cooked %d, failed %d)", stats.manualcook.status, stats.manualcook.cooked, stats.manualcook.failed),
                    string.format("Santa gifts: %d claimed, +%s ampao   |   Map angpao picked: %d", stats.santaGift.claimed, formatNumber(stats.santaGift.angpao or 0), stats.angpao.collected),
                    string.format("Goblins: %s   |   Quests claimed: %d", stats.xmas.status, stats.quest.claimed + stats.quest.chests),
                }, "\n")
            end

            do
                local home = getTab("Home")
                local liveSec = home:Section({Title = "Live status", Opened = true})
                livePara(liveSec, "Live status", dashboardText)
                local allSec = home:Section({Title = "All features", Opened = true})
                featureToggle(allSec, {
                    id = "all",
                    title = "All features",
                    isOn = function() return runningCount() > 0 end,
                    setOn = function(on)
                        if on then
                            CONFIG.AssignFilter.AssignAll = true; CONFIG.AssignFilter.SelectedOnly = false
                            for _, id in ipairs(FEATURE_ORDER) do
                                if id ~= "reroll" and id ~= "santaonly" then pcall(FEATURES[id].setOn, true) end
                            end
                            local Q = CONFIG.AutoQuest
                            Q.ClaimQuests = true; Q.ClaimChests = true; Q.DoQuests = true; Q.CollectTrash = true; Q.UseGrocery = true
                            pcall(api.AutoQuest.Start)
                        else
                            CONFIG.AssignFilter.AssignAll = false; CONFIG.AssignFilter.SelectedOnly = false
                            local Qoff = CONFIG.AutoQuest
                            Qoff.ClaimQuests = false; Qoff.ClaimChests = false; Qoff.DoQuests = false; Qoff.CollectTrash = false; Qoff.UseGrocery = false
                            api.StopAll()
                        end
                    end,
                    getText = function() return runningCount() .. " of " .. #FEATURE_ORDER .. " running (reroll is manual only)" end,
                })
                local totSec = home:Section({Title = "Session totals", Opened = true})
                livePara(totSec, "Session totals", function()
                    local s = math.floor(os.clock() - startedAt)
                    local lines = {
                        "Uptime: " .. string.format("%02d:%02d:%02d", s // 3600, (s % 3600) // 60, s % 60),
                        "Features running: " .. runningCount() .. " / " .. #FEATURE_ORDER,
                        "Customers seated: " .. formatNumber(stats.kitchen.assigned),
                        "Dishes served: " .. formatNumber(stats.kitchen.served),
                        "Angpao collected: " .. formatNumber(stats.angpao.collected),
                        "Ingredients bought: " .. formatNumber(stats.grocery.bought),
                        "Dishes washed: " .. formatNumber(stats.wash.washed),
                        "Carol angpao earned: " .. formatNumber(stats.carol.reward),
                        "Carol notes perfect: " .. stats.carol.perfect .. " / " .. stats.carol.notes,
                        "Softdrinks given: " .. formatNumber(stats.softdrink.given),
                        "Ihaw cooked: " .. formatNumber(stats.ihaw.cooked),
                        "Bibingka/puto cooked: " .. formatNumber(stats.putobumbong.cooked),
                        "Fishballan cooked: " .. formatNumber(stats.fishball.cooked),
                        "Santa gifts opened: " .. formatNumber(stats.santaGift.claimed),
                        "Garbage thrown: " .. formatNumber(stats.garbage.thrown),
                        "Runaways caught: " .. formatNumber(stats.trident.caught),
                        "Workers hired: " .. formatNumber(stats.reroll.hires),
                        "Ang Pao Rain paid: " .. formatNumber(stats.adminRain.collected),
                        "Gift Rain gifts: " .. formatNumber(stats.adminGift.collected),
                        "Piso deals bought: " .. formatNumber(stats.adminPiso.bought),
                        "Shop deals bought: " .. formatNumber(stats.adminShop.bought),
                        "Merchant deals bought: " .. formatNumber(stats.adminMerchant.bought),
                        "Gifts confirmed: " .. formatNumber(stats.adminGift.confirmed),
                        "Quests claimed: " .. formatNumber(stats.quest.claimed + stats.quest.chests),
                        "Trash collected: " .. formatNumber(stats.quest.trash),
                    }
                    return table.concat(lines, "\n")
                end)
                local workSec = home:Section({Title = "Work location", Opened = true})
                local modeMap = {own = "My karinderya", hired = "Hired karinderya", both = "Both (alternate)"}
                local modeBack = {["My karinderya"] = "own", ["Hired karinderya"] = "hired", ["Both (alternate)"] = "both"}
                workSec:Dropdown({
                    Title = "Work in karinderya",
                    Values = {"My karinderya", "Hired karinderya", "Both (alternate)"},
                    Value = modeMap[api.Plot.GetMode()] or "My karinderya",
                    Callback = function(sel) if modeBack[sel] then pcall(api.Plot.SetMode, modeBack[sel]) end end,
                })
                livePara(workSec, "Location note", function()
                    local mode = api.Plot.GetMode()
                    local workPlot = LocalPlayer:GetAttribute("WorkPlot")
                    if mode ~= "own" and workPlot == nil then
                        return "You are not hired at any karinderya right now, so the hired plot cannot be used."
                    end
                    if mode == "own" then
                        return "All features work in the karinderya you own."
                    elseif mode == "hired" then
                        return "All features work in the karinderya you are hired at (" .. tostring(workPlot) .. ")."
                    end
                    return "Alternates between your karinderya and the hired one every " .. tostring(api.Plot.GetSliceSeconds()) .. " seconds. Now working in: " .. api.Plot.GetActive() .. "."
                end)
                local logSec = home:Section({Title = "Recent activity", Opened = true})
                livePara(logSec, "Recent activity", function()
                    local log = stats.log
                    if #log == 0 then return "(no activity yet)" end
                    local out = {}
                    for i = math.max(1, #log - 7), #log do out[#out + 1] = log[i] end
                    return table.concat(out, "\n")
                end)
            end

            for pageName, sections in pairs(LAYOUT) do
                local tab = getTab(pageName)
                for _, section in ipairs(sections) do
                    local sec = tab:Section({Title = section[1], Opened = true})
                    for _, id in ipairs(section[2]) do
                        if id == "simpleall" or id == "manualall" then
                            local spec = FEATURES[id]
                            sec:Button({
                                Title = spec.title,
                                Desc = "Click to toggle the whole set",
                                Callback = function()
                                    pcall(spec.setOn, not spec.isOn())
                                end,
                            })
                            local okNF, errNF = pcall(FEATURES._addNpcFilterWind, sec, function(spec) featureToggle(sec, spec) end, shopSync)
                            if not okNF then
                                print("[KarinderyaWorkers] NPC filter build failed: " .. tostring(errNF))
                            end
                        else
                            featureToggle(sec, FEATURES[id])
                            if id == "trident" then
                                local okWpn, errWpn = pcall(FEATURES._addWeaponPickerWind, sec)
                                if not okWpn then
                                    print("[KarinderyaWorkers] runaway weapon picker failed: " .. tostring(errWpn))
                                end
                            end
                        end
                    end
                    if pageName == "Karinderya" and section[1] == "Cooking and serving" then
                        featureToggle(sec, FEATURES.serve)
                    end
                    local ids = section[2]
                    livePara(sec, "Status", function()
                        local lines = {}
                        for _, id in ipairs(ids) do
                            local f = FEATURES[id]
                            lines[#lines + 1] = f.title .. ": " .. tostring(f.getText())
                        end
                        return table.concat(lines, "\n")
                    end)
                end
            end

            do
                local spot = getTab("Karinderya")
                local sec = spot:Section({Title = "Layout modes (tables and chairs)", Opened = true})
                livePara(sec, "Layout status", function()
                    local info = stats.layout
                    return "Status: " .. info.status .. "\nLast: " .. (info.last ~= "" and info.last or "-") .. "\nBackups and log: Karinderya_AutoQuest/layout/"
                end)
                local function layoutBtn(text, desc, fn)
                    sec:Button({Title = text, Desc = desc, Callback = function()
                        if api.Layout.IsBusy() then notify("Layout", "A layout run is already active") return end
                        task.spawn(function()
                            local okL, msg = fn()
                            if uiAlive then notify("Layout", (okL and "Done: " or "Failed: ") .. tostring(msg)) end
                        end)
                    end})
                end
                local chosenTable, chosenChair = "", ""
                local function layoutDropdown(title, cat, setChosen)
                    local entries = api.Layout.Catalog(cat)
                    local values, byDisplay = {}, {}
                    for _, e in ipairs(entries) do
                        local label = string.format("%s ★%d ×%d", e.name, e.stars, e.stock)
                        values[#values + 1] = label
                        byDisplay[label] = e.name
                    end
                    if #values == 0 then
                        values = {"(none in stock)"}
                    end
                    setChosen(byDisplay[values[1]] or "")
                    sec:Dropdown({
                        Title = title,
                        Desc = "★ = stars, ×N = in stock (backup saved before applying)",
                        Values = values,
                        Value = values[1],
                        Callback = function(sel)
                            setChosen(byDisplay[sel] or "")
                        end,
                    })
                end
                layoutDropdown("Table", "Tables", function(n) chosenTable = n end)
                layoutDropdown("Chair", "Chairs", function(n) chosenChair = n end)
                sec:Button({Title = "Apply chosen tables/chairs", Desc = "Swaps every table/chair to the picks above", Callback = function()
                    if api.Layout.IsBusy() then notify("Layout", "A layout run is already active") return end
                    task.spawn(function()
                        local okL, msg = api.Layout.ApplyChosen(chosenTable, chosenChair)
                        if uiAlive then notify("Layout", (okL and "Done: " or "Failed: ") .. tostring(msg)) end
                    end)
                end})
                layoutBtn("Restore saved layout", "Restores the last saved layout snapshot", api.Layout.Restore)
                layoutBtn("Equip best furniture (max luck and tips)", "Highest luck/tip setup it can build", api.Layout.Best)
            end

            do
                local quests = getTab("Quests")
                local optSec = quests:Section({Title = "Options", Opened = true})
                local function questOption(title, field, hint)
                    featureToggle(optSec, {
                        id = "quest_" .. field,
                        title = title,
                        isOn = function() return CONFIG.AutoQuest[field] == true end,
                        setOn = function(on)
                            CONFIG.AutoQuest[field] = on and true or false
                            local Q = CONFIG.AutoQuest
                            if Q.ClaimQuests or Q.ClaimChests or Q.DoQuests or Q.CollectTrash or Q.UseGrocery then
                                pcall(api.AutoQuest.Start)
                            else
                                pcall(api.AutoQuest.Stop)
                            end
                        end,
                        getText = function() return hint end,
                    })
                end
                questOption("Auto claim quests", "ClaimQuests", "claims a quest the moment it is finished")
                questOption("Auto claim chests", "ClaimChests", "claims every chest whose weekly points are reached")
                questOption("Auto do quests", "DoQuests", "starts serving, washing, ihaw, runaway and ang pao features for open quests")
                questOption("Sweep trash for Trash quests", "CollectTrash", "walks to trash and holds the clean-up prompt, one trip at a time")
                questOption("Buy ingredients for food quests", "UseGrocery", "also switches on Auto buy ingredients (spends Cash) for Serve, Dishes and Ihaw quests")
                local curSec = quests:Section({Title = "Current quests", Opened = true})
                livePara(curSec, "Quest list", function()
                    local lines = stats.quest.lines
                    if #lines == 0 then
                        return api.AutoQuest.IsRunning() and "reading the quest list..." or "Auto quests are off. Switch them on above, or press the button below."
                    end
                    return table.concat(lines, "\n")
                end)
                livePara(curSec, "Trash status", function()
                    local q = stats.quest
                    local text = "Trash: " .. q.trashStatus .. " | collected " .. q.trash .. " | failed " .. q.trashFailed .. "\nLast: " .. (q.last ~= "" and q.last or "-")
                    if q.features ~= "" then text = text .. "\nStarted by quests: " .. q.features end
                    return text
                end)
                local claimBusy = false
                curSec:Button({Title = "Claim everything now", Callback = function()
                    if claimBusy then return end
                    claimBusy = true
                    task.spawn(function()
                        local claimed, sawEvent = api.AutoQuest.ClaimNow()
                        claimBusy = false
                        if uiAlive then notify("Quests", sawEvent and ("Claimed " .. tostring(claimed)) or "No quest event is running") end
                    end)
                end})
            end

            do
                local workers = getTab("Workers")
                local function windRarityOptions()
                    local list, seen = {}, {}
                    local function add(v)
                        if type(v) == "string" and v ~= "" and not seen[v] then seen[v] = true; list[#list + 1] = v end
                    end
                    for rarity in pairs(stats.reroll.seenRarities or {}) do
                        if RARITY_RANK[rarity] then add(rarity) end
                    end
                    for rarity in pairs(RARITY_RANK) do add(rarity) end
                    if not RARITY_RANK[CONFIG.Reroll.Rarity] then CONFIG.Reroll.Rarity = "Mythical" end
                    add(CONFIG.Reroll.Rarity)
                    table.sort(list, function(a, b)
                        local ra, rb = RARITY_RANK[a] or 0, RARITY_RANK[b] or 0
                        if ra ~= rb then return ra > rb end
                        return string.lower(a) < string.lower(b)
                    end)
                    return list
                end
                local function windRoleOptions()
                    local list, seen = {}, {}
                    local function add(v)
                        if type(v) ~= "string" then return end
                        v = string.match(v, "^%s*(.-)%s*$") or v
                        if v == "" then return end
                        local key = string.lower(v)
                        if not seen[key] then seen[key] = true; list[#list + 1] = v end
                    end
                    if type(WorkerConfig.RoleOrder) == "table" then
                        for _, r in ipairs(WorkerConfig.RoleOrder) do add(r) end
                    end
                    for role in pairs(CONFIG.Reroll.Roles) do add(role) end
                    if stats.reroll.seenRoles then
                        for role in pairs(stats.reroll.seenRoles) do add(role) end
                    end
                    if #list == 0 then
                        for _, f in ipairs({"Assigner", "Dishwasher", "Server1F", "Server"}) do add(f) end
                    end
                    for _, role in ipairs(list) do
                        local wanted = string.lower(role)
                        for key in pairs(CONFIG.Reroll.Roles) do
                            if type(key) == "string" and key ~= role and string.lower(key) == wanted then
                                CONFIG.Reroll.Roles[role] = true
                                CONFIG.Reroll.Roles[key] = nil
                            end
                        end
                    end
                    local rank = {}
                    if type(WorkerConfig.RoleOrder) == "table" then
                        for i, r in ipairs(WorkerConfig.RoleOrder) do
                            if type(r) == "string" then rank[string.lower(r)] = i end
                        end
                    end
                    table.sort(list, function(a, b)
                        local ra, rb = rank[string.lower(a)], rank[string.lower(b)]
                        if ra and rb then return ra < rb end
                        if ra then return true end
                        if rb then return false end
                        return string.lower(a) < string.lower(b)
                    end)
                    return list
                end
                local function windRoleLabel(role)
                    local entry = type(WorkerConfig.Roles) == "table" and WorkerConfig.Roles[role]
                    local label = type(entry) == "table" and (entry.DisplayName or entry.Name)
                    if type(label) == "string" and label ~= "" and string.lower(label) ~= string.lower(role) then
                        return role .. "  -  " .. label
                    end
                    return role
                end
                local rerollSec = workers:Section({Title = "Worker reroll", Opened = true})
                featureToggle(rerollSec, FEATURES.reroll)
                rerollSec:Dropdown({
                    Title = "Rarity to roll and hire",
                    Values = windRarityOptions(),
                    Value = CONFIG.Reroll.Rarity,
                    Callback = function(sel)
                        CONFIG.Reroll.Rarity = tostring(sel)
                        task.spawn(function() pcall(fetchPool) end)
                    end,
                })
                livePara(rerollSec, "Rarity note", function()
                    return "Choose another rarity from the list. The reroller keeps rolling until a "
                        .. tostring(CONFIG.Reroll.Rarity) .. " worker is in the pool, then hires it into the first free ticked role. "
                        .. "Every ticked role is filled again when its shift ends."
                end)
                local roleSec = workers:Section({Title = "Roles to hire", Opened = true})
                local roleNames = windRoleOptions()
                for _, role in ipairs(roleNames) do
                    local el = roleSec:Toggle({
                        Title = windRoleLabel(role),
                        Value = CONFIG.Reroll.Roles[role] == true,
                        Callback = function(state)
                            if state then CONFIG.Reroll.Roles[role] = true else CONFIG.Reroll.Roles[role] = nil end
                        end,
                    })
                    roleSync[#roleSync + 1] = {el = el, role = role}
                end
                roleSec:Button({Title = "Tick all roles", Callback = function()
                    for _, role in ipairs(roleNames) do CONFIG.Reroll.Roles[role] = true end
                    for _, rs in ipairs(roleSync) do if type(rs.el.Set) == "function" then pcall(function() rs.el:Set(true) end) end end
                end})
                roleSec:Button({Title = "Untick all roles", Callback = function()
                    for role in pairs(CONFIG.Reroll.Roles) do CONFIG.Reroll.Roles[role] = nil end
                    for _, rs in ipairs(roleSync) do if type(rs.el.Set) == "function" then pcall(function() rs.el:Set(false) end) end end
                end})
                roleSec:Button({Title = "Refresh roles", Desc = "Re-reads the live waiting pool (new roles appear after a reload of this panel)", Callback = function()
                    pcall(fetchPool)
                    notify("Workers", "Pool refreshed. Newly seen roles appear next time you switch tabs/reload.")
                end})
                local wakeSec = workers:Section({Title = "Wake bot", Opened = true})
                featureToggle(wakeSec, FEATURES.wake)
            end

            do
                local outdoors = getTab("Outdoors")
                local sec = outdoors:Section({Title = "Runaway catching", Opened = true})
                local scopeMap = {own = "My karinderya", own_hired = "Mine + hired", all = "Whole server"}
                local scopeBack = {["My karinderya"] = "own", ["Mine + hired"] = "own_hired", ["Whole server"] = "all"}
                sec:Dropdown({
                    Title = "Catch runaways from",
                    Values = {"My karinderya", "Mine + hired", "Whole server"},
                    Value = scopeMap[api.Trident.GetScope()] or "My karinderya",
                    Callback = function(sel) if scopeBack[sel] then pcall(api.Trident.SetScope, scopeBack[sel]) end end,
                })
                livePara(sec, "Scope note", function()
                    local scope = api.Trident.GetScope()
                    if scope == "own" then return "Only runaways that escaped from the karinderya you own." end
                    if scope == "own_hired" then return "Runaways from your own karinderya and from the one you are hired at." end
                    return "Every runaway in the server, nearest first."
                end)
                local spotSec = outdoors:Section({Title = "Throw wait spot", Opened = true})
                livePara(spotSec, "Wait spot", function()
                    return CONFIG.Trident.WaitPosition and "A wait spot is saved. Use the button below to move it." or "No wait spot saved yet."
                end)
                spotSec:Button({Title = "Set / move wait spot here", Callback = function()
                    local pos = api.Trident.SetWaitPosition()
                    notify("Wait spot", pos and "Wait spot saved" or "No character")
                end})
                spotSec:Button({Title = "Clear wait spot", Callback = function()
                    api.Trident.ClearWaitPosition()
                    notify("Wait spot", "Cleared")
                end})
            end

            do
                local events = getTab("Events")
                local sec = events:Section({Title = "Swing settings", Opened = true})
                local X = CONFIG.Events.Xmas
                local function resetTuner() pcall(function() api.Events.Xmas.ResetTuner() end) end
                local methodMap = {auto = "Auto", fast = "Direct", native = "Game"}
                local methodBack = {Auto = "auto", Direct = "fast", Game = "native"}
                sec:Dropdown({
                    Title = "Swing method",
                    Values = {"Auto", "Direct", "Game"},
                    Value = methodMap[X.Method] or "Auto",
                    Callback = function(sel) if methodBack[sel] then X.Method = methodBack[sel]; resetTuner() end end,
                })
                sec:Dropdown({
                    Title = "Cane twirl (V2/V3)",
                    Desc = "Off by default (fixes transform/twirl spam)",
                    Values = {"On", "Off"},
                    Value = X.Twirl and "On" or "Off",
                    Callback = function(sel) X.Twirl = (sel == "On") end,
                })
                sec:Slider({
                    Title = "Max goblins per shot",
                    Desc = "Best shooting spot is scored up to this many hit at once",
                    Value = {Min = 1, Max = 10, Default = X.MaxTargetsPerShot or 5},
                    Step = 1,
                    Callback = function(v) X.MaxTargetsPerShot = v end,
                })
                local regionMap = {learn = "Everywhere", game = "Game box", radius = "Radius*"}
                local regionBack = {Everywhere = "learn", ["Game box"] = "game", ["Radius*"] = "radius"}
                sec:Dropdown({
                    Title = "Hit region",
                    Values = {"Everywhere", "Game box", "Radius*"},
                    Value = regionMap[X.Region] or "Everywhere",
                    Callback = function(sel) if regionBack[sel] then X.Region = regionBack[sel] end end,
                })
                sec:Dropdown({
                    Title = "Auto-tune interval",
                    Values = {"On", "Off"},
                    Value = X.AutoTune and "On" or "Off",
                    Callback = function(sel) X.AutoTune = (sel == "On"); resetTuner() end,
                })
                local elSwing = sec:Slider({
                    Title = "Swing interval (s)",
                    Value = {Min = X.MinInterval, Max = X.MaxInterval, Default = X.SwingInterval},
                    Step = 0.02,
                    Callback = function(v) X.SwingInterval = v; resetTuner() end,
                })

                local elReach = sec:Slider({
                    Title = "Reach (radius mode)",
                    Value = {Min = 4, Max = 30, Default = X.Reach},
                    Step = 1,
                    Callback = function(v) X.Reach = v end,
                })

                local elHits = sec:Slider({
                    Title = "Goblins per swing",
                    Desc = "Most useful ones are hit first",
                    Value = {Min = 5, Max = 150, Default = X.MaxHitsPerSwing},
                    Step = 5,
                    Callback = function(v) X.MaxHitsPerSwing = v end,
                })

                livePara(sec, "Fight status", function()
                    local x = stats.xmas
                    return string.format("Path %s | interval %.2fs | Hit delay %.2fs | goblins alive %d | most in one swing %d. "
                        .. "The direct path is judged by the goblins' HP; Auto falls back to the game's own swing when nothing takes damage.\nDistance bands (studs) the server took hits from: %s",
                        x.path, x.interval, x.hitDelay, x.alive, x.maxBox, api.Events.Xmas.RingText())
                end)
            end

            do
                local shopTab = getTab("Shop")
                local function shopTextWind(category, hint)
                    local module = api.Shop[category]
                    if not module.IsSelected() then return hint end
                    local s = stats.shop[category]
                    local text = s.status
                    if s.bought > 0 or s.failed > 0 then
                        text = text .. " | bought " .. s.bought .. " | spent " .. formatNumber(s.spent) .. " | failed " .. s.failed
                    end
                    if s.failed > 0 and s.last ~= "" then text = text .. " | " .. s.last end
                    return text
                end
                for _, cat in ipairs({{"Tables", "tables"}, {"Chairs", "chairs"}, {"Paints", "paints"}, {"Materials", "materials"}}) do
                    local category, plural = cat[1], cat[2]
                    local module = api.Shop[category]
                    local sec = shopTab:Section({Title = category, Opened = true})
                    local hint = "buys only the " .. plural .. " ticked below (spends Cash)"
                    featureToggle(sec, {
                        id = plural .. "sel",
                        title = "Auto buy selected " .. plural,
                        isOn = function() return module.IsSelected() end,
                        setOn = function(on) module.SetSelected(on) end,
                        getText = function() return shopTextWind(category, hint) end,
                    })
                    livePara(sec, category .. " status", function() return shopTextWind(category, hint) end)
                    local items = module.ListItems()
                    local names, selected = {}, {}
                    for _, item in ipairs(items) do
                        names[#names + 1] = item.Name
                        if module.IsItem(item.Key) then selected[#selected + 1] = item.Name end
                    end
                    local dd = sec:Dropdown({
                        Title = "Choose " .. plural,
                        Desc = "Ticked items only are bought",
                        Values = names,
                        Value = selected,
                        Multi = true,
                        Callback = function(sel)
                            local set = {}
                            if type(sel) == "table" then
                                for _, n in ipairs(sel) do set[n] = true end
                            end
                            for _, item in ipairs(items) do
                                module.SetItem(item.Key, set[item.Name] == true)
                            end
                        end,
                    })
                    shopSync[#shopSync + 1] = {el = dd, module = module, items = items}
                    sec:Button({Title = "Tick all " .. plural, Callback = function()
                        module.SelectAll()
                        if dd and type(dd.Set) == "function" then pcall(function() dd:Set(names) end) end
                    end})
                    sec:Button({Title = "Untick all " .. plural, Callback = function()
                        module.ClearSelection()
                        if dd and type(dd.Set) == "function" then pcall(function() dd:Set({}) end) end
                    end})
                end
            end

            do
                local admin = getTab("Admin Abuse")
                livePara(admin, "Rain events and deal buyers", function()
                    return "Ang Pao Rain and Gift Rain are admin events. While one runs, the collector jumps to every landed ang pao or gift, collects it and puts you back. Gift Rain rewards are confirmed for you.\n\nThe deal buyers watch three separate places: Piso Deals (the Piso event, PisoRemotes), the regular Shop (all six categories, including the Tiles P1 Sale) and the Marcus merchant event. Each one buys every item priced from P1 up to P99."
                end)
                local dealSec = admin:Section({Title = "Deal buyers", Opened = true})
                local function buyBtn(title, buyFn)
                    local busy = false
                    dealSec:Button({Title = title, Callback = function()
                        if busy then return end
                        busy = true
                        task.spawn(function()
                            local bought, failed, note = buyFn()
                            busy = false
                            if uiAlive then notify("Deal buyer", note or ("Bought " .. tostring(bought) .. (failed and failed > 0 and (", failed " .. failed) or ""))) end
                        end)
                    end})
                end
                buyBtn("Buy Piso Deals now", api.AdminAbuse.Piso.BuyNow)
                buyBtn("Buy Shop deals now", api.AdminAbuse.ShopDeals.BuyNow)
                buyBtn("Buy Merchant deals now", api.AdminAbuse.MerchantDeals.BuyNow)
            end

            do
                local tools = getTab("Tools")
                task.spawn(function()
                    for _try = 1, 240 do
                        local placed = false
                        local roots3 = {}
                        local okH3, hui3 = pcall(function() return gethui() end)
                        if okH3 and hui3 then roots3[#roots3 + 1] = hui3 end
                        roots3[#roots3 + 1] = game:GetService("CoreGui")
                        for _, root3 in ipairs(roots3) do
                            local wg3 = root3:FindFirstChild("WindUI", true)
                            if wg3 then
                                for _, c3 in ipairs(wg3:GetDescendants()) do
                                    if c3:IsA("TextLabel") and c3.Text == "Tools" then
                                        local anc3 = c3.Parent
                                        while anc3 and not anc3:IsA("ScrollingFrame") do anc3 = anc3.Parent end
                                        local sideParent3 = anc3 and anc3.Parent
                                        if sideParent3 and not sideParent3:FindFirstChild("KarinderyaVersionLabel", true) then
                                            local lbl3 = Instance.new("TextLabel")
                                            lbl3.Name = "KarinderyaVersionLabel"
                                            lbl3.AnchorPoint = Vector2.new(0, 1)
                                            lbl3.Position = UDim2.new(0, 10, 1, -8)
                                            lbl3.Size = UDim2.new(0, 200, 0, 18)
                                            lbl3.BackgroundTransparency = 1
                                            lbl3.Font = Enum.Font.Gotham
                                            lbl3.TextSize = 11
                                            lbl3.TextColor3 = Color3.fromRGB(150, 150, 150)
                                            lbl3.TextXAlignment = Enum.TextXAlignment.Left
                                            lbl3.Text = "v143"
                                            lbl3.Parent = sideParent3
                                        end
                                        placed = true
                                        break
                                    end
                                end
                                if placed then break end
                            end
                        end
                        if placed then break end
                        task.wait(0.5)
                    end
                end)
                local actSec = tools:Section({Title = "Actions", Opened = true})
                actSec:Button({Title = "Stop all features", Callback = function()
                    api.StopAll()
                    notify("Stopped", "Everything stopped")
                end})
                actSec:Button({Title = "Copy recent log to clipboard", Callback = function()
                    if type(setclipboard) ~= "function" then notify("Clipboard", "setclipboard is missing in this executor") return end
                    setclipboard(#stats.log > 0 and table.concat(stats.log, "\n") or "(log is empty)")
                    notify("Clipboard", "Copied")
                end})
                actSec:Button({Title = "Unload helper (stops everything, removes this window)", Color = Color3.fromRGB(190, 62, 62), Callback = function()
                    task.defer(api.Destroy)
                end})
                local afkSec = tools:Section({Title = "Anti-AFK", Opened = true})
                featureToggle(afkSec, {
                    id = "antiafk",
                    title = "Anti-AFK (cannot be disconnected for idling)",
                    isOn = function() return api.AntiAFK.IsRunning() end,
                    setOn = function(on) if on then api.AntiAFK.Start() else api.AntiAFK.Stop() end end,
                    getText = function()
                        local a = stats.antiAfk
                        return string.format("%s | nudges %d | every %ds", a.status, a.nudges, math.max(tonumber(CONFIG.AntiAFK.Interval) or 30, 5))
                    end,
                })
                local syncSec = tools:Section({Title = "Movement sync", Opened = true})
                featureToggle(syncSec, {
                    id = "syncguard",
                    title = "Hide 'Movement is still syncing' popups",
                    isOn = function() return stats.syncGuard.hidePopups end,
                    setOn = function(on) stats.syncGuard.hidePopups = on and true or false end,
                    getText = function()
                        local g = stats.syncGuard
                        local text = string.format("server refusals %d | popups hidden %d | extra wait +%.2fs", g.rejected, g.hidden, g.Extra())
                        local parts = {}
                        for owner, n in pairs(g.byOwner) do parts[#parts + 1] = {owner, n} end
                        table.sort(parts, function(x, y) return x[2] > y[2] end)
                        for i = 1, math.min(3, #parts) do
                            text = text .. (i == 1 and " | during: " or ", ") .. parts[i][1] .. " " .. parts[i][2]
                        end
                        return text
                    end,
                })
                featureToggle(syncSec, {
                    id = "servehome",
                    title = "Serve: go home when 'Movement is still syncing'",
                    isOn = function() return CONFIG.Kitchen.HomeOnRefuse == true end,
                    setOn = function(on) CONFIG.Kitchen.HomeOnRefuse = on and true or false end,
                    getText = function()
                        local n = stats.kitchenNav
                        return string.format("home trips %d | went through %d | still refused %d", n.homeTrips, n.homeOk, n.homeFail)
                    end,
                })
                featureToggle(syncSec, {
                    id = "naturalstand",
                    title = "Serve: pick dishes up from the floor, not hovering above them",
                    isOn = function() return CONFIG.Kitchen.NaturalStand == true end,
                    setOn = function(on) CONFIG.Kitchen.NaturalStand = on and true or false end,
                    getText = function()
                        local n = stats.kitchenNav
                        return string.format("floor stops %d | no floor found (old hover) %d", n.floorStops, n.fallbackStops)
                    end,
                })
                featureToggle(syncSec, {
                    id = "serveland",
                    title = "Serve: stand on the floor at tables, stay put when already in reach",
                    isOn = function() return CONFIG.Kitchen.LandOnFloor == true end,
                    setOn = function(on)
                        CONFIG.Kitchen.LandOnFloor = on and true or false
                        CONFIG.Kitchen.StayIfInReach = on and true or false
                    end,
                    getText = function()
                        local n = stats.kitchenNav
                        return string.format("on floor %d | old hover %d | stayed put %d | in-place retries %d (ok %d, home trip still needed %d) | prompts parked %d",
                            n.landStops, n.hoverStops, n.stayStops, n.inPlaceTries, n.inPlaceOk, n.inPlaceFail, n.skipped)
                    end,
                })
                local winSec = tools:Section({Title = "Window", Opened = true})

                local winFrameCache = nil
                local function windMainFrame()
                    if winFrameCache and winFrameCache.Parent then return winFrameCache end
                    local roots2 = {}
                    local okH2, hui2 = pcall(function() return gethui() end)
                    if okH2 and hui2 then roots2[#roots2 + 1] = hui2 end
                    roots2[#roots2 + 1] = game:GetService("CoreGui")
                    for _, root in ipairs(roots2) do
                        local wg = root:FindFirstChild("WindUI")
                        local win = wg and wg:FindFirstChild("Window")
                        if win then
                            for _, c in ipairs(win:GetChildren()) do
                                if c:IsA("Frame") and c.AbsoluteSize.X >= 500 then
                                    winFrameCache = c
                                    return c
                                end
                            end
                        end
                    end
                    return nil
                end
                winSec:Slider({
                    Title = "Window size",
                    Desc = "Scales the whole window",
                    Value = {Min = 0.7, Max = 1.4, Default = uiScale.Scale or 1},
                    Step = 0.1,
                    Callback = function(v)
                        uiScale.Scale = v
                        local mf = windMainFrame()
                        if mf then
                            local sc = mf:FindFirstChildOfClass("UIScale")
                            if not sc then sc = Instance.new("UIScale"); sc.Parent = mf end
                            sc.Scale = v
                        end
                    end,
                })
                local tuneSec = tools:Section({Title = "Tuning (applies immediately)", Opened = true})
                local function tuneSlider(title, desc, get, set, minV, maxV, step)
                    local el = tuneSec:Slider({Title = title, Desc = desc, Value = {Min = minV, Max = maxV, Default = get()}, Step = step, Callback = function(v) set(v) end})

                end
                tuneSlider("Restock at (%)", "buy an ingredient when its stock is at or below this", function() return CONFIG.Grocery.BuyAtPercent end, function(v) CONFIG.Grocery.BuyAtPercent = v end, 5, 95, 5)
                tuneSlider("Serve batch window (s)", "wait for dishes finishing within this time", function() return CONFIG.Kitchen.BatchWindow end, function(v) CONFIG.Kitchen.BatchWindow = v end, 0, 10, 0.5)
                tuneSlider("Max dish wait (s)", "a finished dish is never left longer than this", function() return CONFIG.Kitchen.MaxDishWait end, function(v) CONFIG.Kitchen.MaxDishWait = v end, 1, 15, 0.5)
                tuneSlider("Wash start delay (s)", "dishes wait this long so one trip washes a batch", function() return CONFIG.Wash.StartDelay end, function(v) CONFIG.Wash.StartDelay = v end, 0, 5, 0.5)
                tuneSlider("Trident throw range", "only throw at runaways closer than this (game limit 60)", function() return CONFIG.Trident.ThrowRange end, function(v) CONFIG.Trident.ThrowRange = v end, 20, 60, 5)
            end

            task.spawn(function()
                while uiAlive and not isStale() do
                    for _, lp in ipairs(liveParas) do
                        local okT, txt = pcall(lp.fn)
                        if okT then setPara(lp.el, txt) end
                    end
                    for _, ts in ipairs(toggleSync) do
                        local want = ts.spec.isOn() and true or false
                        if ts.spec.id == "simpleall" or ts.spec.id == "manualall" then
                            toggleSync._lock = true
                            if type(ts.el.Set) == "function" then pcall(function() ts.el:Set(want) end) end
                            toggleSync._lock = false
                            ts.last = want
                        elseif ts.last ~= want then
                            ts.last = want

                            if ts.spec.id ~= "all" and type(ts.el.Set) == "function" then
                                if ts.spec.id == "simpleall" or ts.spec.id == "manualall" then
                                    toggleSync._lock = true
                                    pcall(function() ts.el:Set(want) end)
                                    toggleSync._lock = false
                                else
                                    pcall(function() ts.el:Set(want) end)
                                end
                            end
                        end

                        if type(ts.el.SetDesc) == "function" then
                            local okD, txt = pcall(ts.spec.getText)
                            if okD and txt ~= ts.lastDesc then
                                ts.lastDesc = txt
                                pcall(function() ts.el:SetDesc(txt) end)
                            end
                        end
                    end
                    for _, ss in ipairs(shopSync) do
                        local want, parts = {}, {}
                        for _, item in ipairs(ss.items) do
                            if ss.module.IsItem(item.Key) then
                                want[#want + 1] = item.Name
                                parts[#parts + 1] = item.Name
                            end
                        end
                        local key = table.concat(parts, "\31")
                        if ss.lastKey ~= key then
                            ss.lastKey = key
                            if type(ss.el.Set) == "function" then pcall(function() ss.el:Set(want) end) end
                        end
                    end
                    for _, ss in ipairs(sliderSync) do
                        local want = ss.get()
                        if ss.last ~= want then
                            ss.last = want
                            if type(ss.el.Set) == "function" then pcall(function() ss.el:Set(want) end) end
                        end
                    end
                    for _, rs in ipairs(roleSync) do
                        local want = CONFIG.Reroll.Roles[rs.role] == true
                        if rs.last ~= want then
                            rs.last = want
                            if type(rs.el.Set) == "function" then pcall(function() rs.el:Set(want) end) end
                        end
                    end
                    task.wait(0.75)
                end
            end)
            print("[KarinderyaWorkers] UI: WindUI loaded (full parity build)")
        end)
        if okWind then
            for _, conn in ipairs(uiConnections) do pcall(function() conn:Disconnect() end) end
            uiConnections = {}
            if uiGui then pcall(function() uiGui:Destroy() end); uiGui = nil end

            do

                local floatParent = LocalPlayer:FindFirstChildOfClass("PlayerGui")
                if not floatParent then
                    local okP, huiParent = pcall(function() return (gethui and gethui()) or game:GetService("CoreGui") end)
                    floatParent = (okP and huiParent) or LocalPlayer:WaitForChild("PlayerGui")
                end
                local fgui = Instance.new("ScreenGui")
                fgui.Name = "KarinderyaFloat"
                fgui.ResetOnSpawn = false
                fgui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
                fgui.IgnoreGuiInset = true
                fgui.Enabled = false
                fgui.Parent = floatParent
                floatGui = fgui
                local fbtn = Instance.new("TextButton")
                fbtn.Name = "Restore"
                fbtn.Size = UDim2.fromOffset(52, 52)
                fbtn.Position = UDim2.new(1, -68, 1, -120)
                fbtn.BackgroundColor3 = Color3.fromRGB(36, 32, 20)
                fbtn.BorderSizePixel = 0
                fbtn.Font = Enum.Font.GothamBlack
                fbtn.TextSize = 22
                fbtn.TextColor3 = Color3.fromRGB(245, 178, 66)
                fbtn.Text = "K"
                fbtn.AutoButtonColor = true
                fbtn.Parent = fgui
                local fcorner = Instance.new("UICorner")
                fcorner.CornerRadius = UDim.new(0.5, 0)
                fcorner.Parent = fbtn
                local fstroke = Instance.new("UIStroke")
                fstroke.Color = Color3.fromRGB(245, 178, 66)
                fstroke.Thickness = 2
                fstroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                fstroke.Parent = fbtn
                local cachedMain, cachedPill, cachedGui = nil, nil, nil
                local function findWindFrames()
                    if cachedMain and cachedMain.Parent then return cachedMain, cachedPill, cachedGui end
                    local roots = {}
                    local okH, hui2 = pcall(function() return gethui() end)
                    if okH and hui2 then roots[#roots + 1] = hui2 end
                    roots[#roots + 1] = game:GetService("CoreGui")
                    for _, root in ipairs(roots) do
                        local wg = root:FindFirstChild("WindUI")
                        local win = wg and wg:FindFirstChild("Window")
                        if win then
                            local mf, pf = nil, nil
                            for _, c in ipairs(win:GetChildren()) do
                                if c:IsA("Frame") then
                                    if c.AbsoluteSize.X >= 500 then mf = c else pf = c end
                                end
                            end
                            if mf then
                                cachedMain, cachedPill, cachedGui = mf, pf, wg
                                return mf, pf, wg
                            end
                        end
                    end
                    return nil, nil, nil
                end
                local function windShown()
                    local mf, pf, sg = findWindFrames()
                    if not mf then return false end
                    if sg and not sg.Enabled then return false end
                    if mf.Visible then return true end
                    if pf and pf.Visible then return true end
                    return false
                end
                local function restoreWind()
                    if windWindow and type(windWindow.Toggle) == "function" then
                        if pcall(function() windWindow:Toggle(true) end) then return end
                    end
                    local mf, pf, sg = findWindFrames()
                    if sg then sg.Enabled = true end
                    if mf then mf.Visible = true end
                    if pf then pf.Visible = false end
                end
                table.insert(uiConnections, fbtn.MouseButton1Click:Connect(restoreWind))

                local fDrag, fDragInput, fStart, fOriginX, fOriginY = false, nil, nil, 0, 0
                local function fView()
                    local view = fgui.AbsoluteSize
                    if view.X > 0 and view.Y > 0 then return view.X, view.Y end
                    local cam = Workspace.CurrentCamera
                    if cam then return cam.ViewportSize.X, cam.ViewportSize.Y end
                    return 1280, 720
                end
                local function fTopLeft()
                    local vx, vy = fView()
                    local p = fbtn.Position
                    return p.X.Scale * vx + p.X.Offset, p.Y.Scale * vy + p.Y.Offset
                end
                local function fPlace(x, y)
                    local vx, vy = fView()
                    x = math.clamp(x, 0, math.max(0, vx - 52))
                    y = math.clamp(y, 0, math.max(0, vy - 52))
                    fbtn.Position = UDim2.fromOffset(math.floor(x + 0.5), math.floor(y + 0.5))
                end
                table.insert(uiConnections, fbtn.InputBegan:Connect(function(input)
                    if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
                    fDrag, fDragInput, fStart = true, input, input.Position
                    fOriginX, fOriginY = fTopLeft()
                end))
                table.insert(uiConnections, UserInputService.InputChanged:Connect(function(input)
                    if fDrag and (input.UserInputType == Enum.UserInputType.MouseMovement or input == fDragInput) then
                        local delta = input.Position - fStart
                        fPlace(fOriginX + delta.X, fOriginY + delta.Y)
                    end
                end))
                table.insert(uiConnections, UserInputService.InputEnded:Connect(function(input)
                    if fDrag and (input == fDragInput or input.UserInputType == Enum.UserInputType.MouseButton1) then
                        fDrag = false
                    end
                end))
                task.spawn(function()
                    while uiAlive and not isStale() do
                        fgui.Enabled = not windShown()
                        task.wait(0.5)
                    end
                    if floatGui == fgui then floatGui = nil end
                end)
            end
            return
        end
        if windWindow then pcall(function() windWindow:Destroy() end); windWindow = nil end
        if floatGui then pcall(function() floatGui:Destroy() end); floatGui = nil end
        if uiGui then uiGui.Enabled = U.StartVisible end
        log("UI: WindUI failed (" .. tostring(windErr) .. "), falling back to built-in UI")
        end)
    end

    do
        local events = pages.Events
        local X = CONFIG.Events.Xmas
        makeSection(events, "Swing settings")
        makeSegmented(events, "Swing method", {
            {value = "auto", text = "Auto"},
            {value = "fast", text = "Direct"},
            {value = "native", text = "Game"},
        }, function() return X.Method end, function(value)
            X.Method = value
            api.Events.Xmas.ResetTuner()
        end)
        makeSegmented(events, "Cane twirl", {
            {value = true, text = "On"},
            {value = false, text = "Off"},
        }, function() return X.Twirl == true end, function(value)
            X.Twirl = value
        end)
        makeStepper(events, "Max goblins per shot", "best shooting spot is scored up to this many hit at once", function() return X.MaxTargetsPerShot or 5 end, function(v)
            X.MaxTargetsPerShot = v
        end, 1, 1, 10, "%.0f")
        makeSegmented(events, "Hit region", {
            {value = "learn", text = "Everywhere"},
            {value = "game", text = "Game box"},
            {value = "radius", text = "Radius*"},
        }, function() return X.Region end, function(value)
            X.Region = value
        end)
        makeSegmented(events, "Auto-tune interval", {
            {value = true, text = "On"},
            {value = false, text = "Off"},
        }, function() return X.AutoTune end, function(value)
            X.AutoTune = value
            api.Events.Xmas.ResetTuner()
        end)
        makeStepper(events, "Swing interval", "start pace with auto-tune, fixed pace without (game: 0.5s)", function() return X.SwingInterval end, function(v)
            X.SwingInterval = v
            api.Events.Xmas.ResetTuner()
        end, 0.02, X.MinInterval, X.MaxInterval, "%.2fs")
        makeStepper(events, "Reach (radius mode)", "* unverified: how far the server accepts a hit", function() return X.Reach end, function(v)
            X.Reach = v
        end, 1, 4, 30, "%.0f")
        makeStepper(events, "Goblins per swing", "most useful ones are hit first", function() return X.MaxHitsPerSwing end, function(v)
            X.MaxHitsPerSwing = v
        end, 5, 5, 150, "%.0f")
        makeNote(events, function()
            local x = stats.xmas
            return string.format("Path %s | interval %.2fs | Hit delay %.2fs | goblins alive %d | most in one swing %d. "
                .. "The direct path is judged by the goblins' HP; Auto falls back to the game's own swing when nothing takes damage.\nDistance bands (studs) the server took hits from: %s",
                x.path, x.interval, x.hitDelay, x.alive, x.maxBox, api.Events.Xmas.RingText())
        end)
    end

    do
        local workersPage = pages.Workers

        local function addUniqueName(list, seen, value)
            if type(value) ~= "string" then
                return
            end
            value = string.match(value, "^%s*(.-)%s*$") or value
            if value == "" then
                return
            end
            local key = string.lower(value)
            if not seen[key] then
                seen[key] = true
                list[#list + 1] = value
            end
        end

        local CONFIG_WORDS = {"max", "min", "chance", "weight", "cost", "price", "wage", "speed", "sleep", "time",
            "duration", "limit", "count", "amount", "rate", "base", "value", "enabled", "desc", "icon", "color",
            "colour", "order", "config", "setting", "template", "model", "id", "name", "hire", "allow", "slot"}

        local function looksLikeConfigField(key)
            local lower = string.lower(key)
            for _, word in ipairs(CONFIG_WORDS) do
                if string.find(lower, word, 1, true) then
                    return true
                end
            end
            return false
        end

        local function collectNames(list, seen, tbl)
            if type(tbl) ~= "table" then
                return
            end
            local function entryName(entry)
                return entry.Name or entry.Role or entry.RoleName or entry.Job or entry.Position or entry.Id
            end
            for _, entry in ipairs(tbl) do
                if type(entry) == "string" then
                    addUniqueName(list, seen, entry)
                elseif type(entry) == "table" then
                    addUniqueName(list, seen, entryName(entry))
                end
            end
            for key, entry in pairs(tbl) do
                if type(key) == "string" then
                    local lowerKey = string.lower(key)
                    if type(entry) == "string" and (lowerKey == "name" or lowerKey == "role" or lowerKey == "rolename"
                        or lowerKey == "job" or lowerKey == "position" or lowerKey == "rarity" or lowerKey == "tier") then
                        addUniqueName(list, seen, entry)
                    elseif type(entry) == "table" then
                        addUniqueName(list, seen, key)
                        addUniqueName(list, seen, entryName(entry))
                    elseif not looksLikeConfigField(key) and (entry == true or type(entry) == "number" or type(entry) == "string") then

                        addUniqueName(list, seen, key)
                    end
                elseif type(entry) == "table" then
                    addUniqueName(list, seen, entryName(entry))
                end
            end
        end

        local function findConfigNames(list, seen, needle, tbl, depth)
            tbl = tbl or WorkerConfig
            depth = depth or 0
            for key, value in pairs(tbl) do
                if type(key) == "string" and type(value) == "table" then
                    if string.find(string.lower(key), needle, 1, true) then
                        collectNames(list, seen, value)
                    elseif depth < 2 and key ~= "Workers" then
                        findConfigNames(list, seen, needle, value, depth + 1)
                    end
                end
            end
        end

        local function roleOptions()
            local list, seen = {}, {}
            findConfigNames(list, seen, "role")
            findConfigNames(list, seen, "job")
            findConfigNames(list, seen, "position")
            findConfigNames(list, seen, "staff")
            if type(WorkerConfig.Workers) == "table" then
                for _, entry in pairs(WorkerConfig.Workers) do
                    if type(entry) == "table" then
                        addUniqueName(list, seen, entry.Role or entry.RoleName or entry.Job or entry.Position)
                        if type(entry.Roles) == "table" then
                            collectNames(list, seen, entry.Roles)
                        end
                    end
                end
            end
            for role in pairs(stats.reroll.seenRoles) do
                addUniqueName(list, seen, role)
            end
            if #list == 0 then
                for _, fallback in ipairs({"Assigner", "Dishwasher", "Server1F", "Server"}) do
                    addUniqueName(list, seen, fallback)
                end
            end
            for role in pairs(CONFIG.Reroll.Roles) do
                addUniqueName(list, seen, role)
            end

            local roleRank = {}
            if type(WorkerConfig.RoleOrder) == "table" then
                for index, role in ipairs(WorkerConfig.RoleOrder) do
                    if type(role) == "string" then
                        roleRank[string.lower(role)] = index
                    end
                end
            end
            table.sort(list, function(a, b)
                local ra, rb = roleRank[string.lower(a)], roleRank[string.lower(b)]
                if ra and rb then
                    return ra < rb
                end
                if ra then
                    return true
                end
                if rb then
                    return false
                end
                return string.lower(a) < string.lower(b)
            end)
            return list
        end

        local function roleLabel(role)
            local entry = type(WorkerConfig.Roles) == "table" and WorkerConfig.Roles[role]
            local label = type(entry) == "table" and (entry.DisplayName or entry.Name)
            if type(label) == "string" and label ~= "" and string.lower(label) ~= string.lower(role) then
                return role .. "  -  " .. label
            end
            return role
        end

        local function rarityOptions()
            local list, seen = {}, {}
            local function isRollable(name)
                if type(name) ~= "string" then
                    return false
                end
                local lower = string.lower(name)
                for key in pairs(RARITY_RANK) do
                    if string.lower(key) == lower then
                        return true
                    end
                end
                return false
            end
            findConfigNames(list, seen, "rarit")
            findConfigNames(list, seen, "tier")
            findConfigNames(list, seen, "rank")
            if type(WorkerConfig.Workers) == "table" then
                for _, entry in pairs(WorkerConfig.Workers) do
                    if type(entry) == "table" then
                        addUniqueName(list, seen, entry.Rarity or entry.Tier)
                    end
                end
            end
            for rarity in pairs(stats.reroll.seenRarities) do
                addUniqueName(list, seen, rarity)
            end

            for index = #list, 1, -1 do
                if not isRollable(list[index]) then
                    table.remove(list, index)
                end
            end
            if #list == 0 then
                for rarity in pairs(RARITY_RANK) do
                    addUniqueName(list, seen, rarity)
                end
            end
            if not isRollable(CONFIG.Reroll.Rarity) then
                CONFIG.Reroll.Rarity = "Mythical"
            end
            addUniqueName(list, seen, CONFIG.Reroll.Rarity)
            local function rank(name)
                local lower = string.lower(name)
                for key, value in pairs(RARITY_RANK) do
                    if string.lower(key) == lower then
                        return value
                    end
                end
                return 0
            end
            table.sort(list, function(a, b)
                local ra, rb = rank(a), rank(b)
                if ra ~= rb then
                    return ra > rb
                end
                return string.lower(a) < string.lower(b)
            end)
            return list
        end

        makeSection(workersPage, "Worker reroll")
        makeRow(workersPage, FEATURES.reroll)
        makeDropdown(workersPage, "Rarity to roll and hire", function()
            task.spawn(function()
                pcall(fetchPool)
            end)
            return rarityOptions()
        end, function()
            return CONFIG.Reroll.Rarity
        end, function(value)
            CONFIG.Reroll.Rarity = tostring(value)
        end, "no rarities found")
        makeNote(workersPage, function()
            return "Tap the rarity name to open the list and choose another rarity. The reroller keeps rolling until a "
                .. tostring(CONFIG.Reroll.Rarity) .. " worker is in the pool, then hires it into the first free ticked role. "
                .. "Every ticked role is filled again when its shift ends."
        end)

        makeSection(workersPage, "Roles to hire")
        local roleHolder = Instance.new("Frame")
        roleHolder.Name = "RoleChecklist"
        roleHolder.Size = UDim2.new(1, 0, 0, 0)
        roleHolder.AutomaticSize = Enum.AutomaticSize.Y
        roleHolder.BackgroundTransparency = 1
        roleHolder.LayoutOrder = nextOrder(workersPage)
        roleHolder.Parent = workersPage
        local roleLayout = Instance.new("UIListLayout")
        roleLayout.Padding = UDim.new(0, 4)
        roleLayout.SortOrder = Enum.SortOrder.LayoutOrder
        roleLayout.Parent = roleHolder

        local roleHeader = Instance.new("TextButton")
        roleHeader.Name = "Header"
        roleHeader.Size = UDim2.new(1, 0, 0, 36)
        roleHeader.BackgroundColor3 = C.ROW
        roleHeader.BorderSizePixel = 0
        roleHeader.Font = Enum.Font.GothamMedium
        roleHeader.TextSize = 12
        roleHeader.TextColor3 = C.TEXT
        roleHeader.TextXAlignment = Enum.TextXAlignment.Left
        roleHeader.LayoutOrder = 1
        roleHeader.Parent = roleHolder
        addCorner(roleHeader, 8)
        local roleHeaderPad = Instance.new("UIPadding")
        roleHeaderPad.PaddingLeft = UDim.new(0, 12)
        roleHeaderPad.Parent = roleHeader

        local roleBody = Instance.new("Frame")
        roleBody.Name = "Checklist"
        roleBody.Size = UDim2.new(1, 0, 0, 0)
        roleBody.AutomaticSize = Enum.AutomaticSize.Y
        roleBody.BackgroundTransparency = 1
        roleBody.LayoutOrder = 2
        roleBody.Parent = roleHolder
        local roleBodyLayout = Instance.new("UIListLayout")
        roleBodyLayout.Padding = UDim.new(0, 3)
        roleBodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
        roleBodyLayout.Parent = roleBody

        local rolePainters = {}
        local roleNames = {}
        local roleExpanded = true
        local function paintRoles()
            for _, paint in ipairs(rolePainters) do
                pcall(paint)
            end
            local ticked = 0
            for _, role in ipairs(roleNames) do
                if CONFIG.Reroll.Roles[role] == true then
                    ticked += 1
                end
            end
            roleHeader.Text = (roleExpanded and "[-]  " or "[+]  ") .. "Role checklist  -  " .. ticked .. " of " .. #roleNames .. " ticked"
        end

        local roleActions = Instance.new("Frame")
        roleActions.Name = "Actions"
        roleActions.Size = UDim2.new(1, 0, 0, 30)
        roleActions.BackgroundTransparency = 1
        roleActions.LayoutOrder = 0
        roleActions.Parent = roleBody
        local roleActionLayout = Instance.new("UIListLayout")
        roleActionLayout.FillDirection = Enum.FillDirection.Horizontal
        roleActionLayout.Padding = UDim.new(0, 4)
        roleActionLayout.SortOrder = Enum.SortOrder.LayoutOrder
        roleActionLayout.Parent = roleActions

        local roleListFrame = Instance.new("Frame")
        roleListFrame.Name = "Items"
        roleListFrame.Size = UDim2.new(1, 0, 0, 0)
        roleListFrame.AutomaticSize = Enum.AutomaticSize.Y
        roleListFrame.BackgroundTransparency = 1
        roleListFrame.LayoutOrder = 1
        roleListFrame.Parent = roleBody
        local roleListLayout = Instance.new("UIListLayout")
        roleListLayout.Padding = UDim.new(0, 3)
        roleListLayout.SortOrder = Enum.SortOrder.LayoutOrder
        roleListLayout.Parent = roleListFrame

        local function rebuildRoleRows()
            for _, child in ipairs(roleListFrame:GetChildren()) do
                if child:IsA("TextButton") then
                    child:Destroy()
                end
            end
            rolePainters = {}
            roleNames = roleOptions()

            for _, role in ipairs(roleNames) do
                local wanted = string.lower(role)
                for key in pairs(CONFIG.Reroll.Roles) do
                    if type(key) == "string" and key ~= role and string.lower(key) == wanted then
                        CONFIG.Reroll.Roles[role] = true
                        CONFIG.Reroll.Roles[key] = nil
                    end
                end
            end
            for index, role in ipairs(roleNames) do
                local row = Instance.new("TextButton")
                row.Size = UDim2.new(1, 0, 0, 30)
                row.LayoutOrder = index
                row.BackgroundColor3 = C.ROW
                row.BorderSizePixel = 0
                row.AutoButtonColor = false
                row.Text = ""
                row.Parent = roleListFrame
                addCorner(row, 6)
                local box = Instance.new("Frame")
                box.Size = UDim2.fromOffset(18, 18)
                box.Position = UDim2.new(1, -28, 0.5, -9)
                box.BorderSizePixel = 0
                box.Parent = row
                addCorner(box, 4)
                makeLabel(row, roleLabel(role), UDim2.new(1, -52, 1, 0), UDim2.new(0, 12, 0, 0), Enum.Font.Gotham, 12, C.TEXT)
                local function paint()
                    box.BackgroundColor3 = CONFIG.Reroll.Roles[role] == true and C.ACCENT or C.OFF
                end
                rolePainters[#rolePainters + 1] = paint
                paint()
                table.insert(uiConnections, row.MouseButton1Click:Connect(function()
                    if CONFIG.Reroll.Roles[role] == true then
                        CONFIG.Reroll.Roles[role] = nil
                    else
                        CONFIG.Reroll.Roles[role] = true
                    end
                    paintRoles()
                end))
            end
            paintRoles()
        end

        local function roleAction(text, order, onClick)
            local button = Instance.new("TextButton")
            button.Size = UDim2.new(1 / 3, -3, 1, 0)
            button.LayoutOrder = order
            button.BackgroundColor3 = C.BAR
            button.BorderSizePixel = 0
            button.Font = Enum.Font.GothamMedium
            button.TextSize = 11
            button.TextColor3 = C.TEXT
            button.Text = text
            button.Parent = roleActions
            addCorner(button, 6)
            table.insert(uiConnections, button.MouseButton1Click:Connect(function()
                pcall(onClick)
                paintRoles()
            end))
        end
        roleAction("Tick all", 1, function()
            for _, role in ipairs(roleNames) do
                CONFIG.Reroll.Roles[role] = true
            end
        end)
        roleAction("Untick all", 2, function()
            for role in pairs(CONFIG.Reroll.Roles) do
                CONFIG.Reroll.Roles[role] = nil
            end
        end)
        roleAction("Refresh roles", 3, function()
            pcall(fetchPool)
            rebuildRoleRows()
        end)

        table.insert(uiConnections, roleHeader.MouseButton1Click:Connect(function()
            roleExpanded = not roleExpanded
            roleBody.Visible = roleExpanded
            paintRoles()
        end))
        addRefresher(workersPage, paintRoles)
        roleBody.Visible = roleExpanded
        rebuildRoleRows()

        makeSection(workersPage, "Wake bot")
        makeRow(workersPage, FEATURES.wake)
    end

    local home = pages.Home

    makeSection(home, "Live status")
    makeNote(home, function()
        local lp = LocalPlayer
        local piso = "?"
        local ls = lp:FindFirstChild("leaderstats")
        if ls then
            for _, n in ipairs({"Piso", "Cash", "Money", "Pesos"}) do
                local v = ls:FindFirstChild(n)
                if v and (v:IsA("IntValue") or v:IsA("NumberValue")) then piso = formatNumber(v.Value); break end
            end
        end
        return table.concat({
            string.format("Angpao %s   |   Piso %s", formatNumber(lp:GetAttribute("Angpao") or 0), piso),
            string.format("Cooking: %s (cooked %d, failed %d)", stats.manualcook.status, stats.manualcook.cooked, stats.manualcook.failed),
            string.format("Santa gifts: %d claimed, +%s ampao   |   Map angpao picked: %d", stats.santaGift.claimed, formatNumber(stats.santaGift.angpao or 0), stats.angpao.collected),
            string.format("Goblins: %s   |   Quests claimed: %d", stats.xmas.status, stats.quest.claimed + stats.quest.chests),
        }, "\n")
    end)
    makeRow(home, {
        id = "all",
        title = "All features",
        isOn = function() return runningCount() > 0 end,
        setOn = function(on)
            if on then
                CONFIG.AssignFilter.AssignAll = true; CONFIG.AssignFilter.SelectedOnly = false
                for _, id in ipairs(FEATURE_ORDER) do
                    if id ~= "reroll" and id ~= "santaonly" then
                        pcall(FEATURES[id].setOn, true)
                    end
                end
                local Q = CONFIG.AutoQuest
                Q.ClaimQuests = true; Q.ClaimChests = true; Q.DoQuests = true; Q.CollectTrash = true; Q.UseGrocery = true
                pcall(api.AutoQuest.Start)
            else
                CONFIG.AssignFilter.AssignAll = false; CONFIG.AssignFilter.SelectedOnly = false
                local Qoff = CONFIG.AutoQuest
                Qoff.ClaimQuests = false; Qoff.ClaimChests = false; Qoff.DoQuests = false; Qoff.CollectTrash = false; Qoff.UseGrocery = false
                api.StopAll()
            end
        end,
        getText = function() return runningCount() .. " of " .. #FEATURE_ORDER .. " running (reroll is manual only)" end,
    })
    makeSection(home, "Session totals")
    makeChips(home, {
        {caption = "Uptime", get = function()
            local s = math.floor(os.clock() - startedAt)
            return string.format("%02d:%02d:%02d", s // 3600, (s % 3600) // 60, s % 60)
        end},
        {caption = "Features running", get = function() return runningCount() .. " / " .. #FEATURE_ORDER end},
        {caption = "Customers seated", get = function() return formatNumber(stats.kitchen.assigned) end},
        {caption = "Dishes served", get = function() return formatNumber(stats.kitchen.served) end},
        {caption = "Angpao collected", get = function() return formatNumber(stats.angpao.collected) end},
        {caption = "Ingredients bought", get = function() return formatNumber(stats.grocery.bought) end},
        {caption = "Dishes washed", get = function() return formatNumber(stats.wash.washed) end},
        {caption = "Carol angpao earned", get = function() return formatNumber(stats.carol.reward) end},
        {caption = "Carol notes perfect", get = function() return stats.carol.perfect .. " / " .. stats.carol.notes end},
        {caption = "Softdrinks given", get = function() return formatNumber(stats.softdrink.given) end},
        {caption = "Ihaw cooked", get = function() return formatNumber(stats.ihaw.cooked) end},
        {caption = "Bibingka/puto cooked", get = function() return formatNumber(stats.putobumbong.cooked) end},
        {caption = "Fishballan cooked", get = function() return formatNumber(stats.fishball.cooked) end},
        {caption = "Santa gifts opened", get = function() return formatNumber(stats.santaGift.claimed) end},
        {caption = "Garbage thrown", get = function() return formatNumber(stats.garbage.thrown) end},
        {caption = "Runaways caught", get = function() return formatNumber(stats.trident.caught) end},
        {caption = "Workers hired", get = function() return formatNumber(stats.reroll.hires) end},
        {caption = "Ang Pao Rain paid", get = function() return formatNumber(stats.adminRain.collected) end},
        {caption = "Gift Rain gifts", get = function() return formatNumber(stats.adminGift.collected) end},
        {caption = "Piso deals bought", get = function() return formatNumber(stats.adminPiso.bought) end},
        {caption = "Shop deals bought", get = function() return formatNumber(stats.adminShop.bought) end},
        {caption = "Merchant deals bought", get = function() return formatNumber(stats.adminMerchant.bought) end},
        {caption = "Gifts confirmed", get = function() return formatNumber(stats.adminGift.confirmed) end},
        {caption = "Quests claimed", get = function() return formatNumber(stats.quest.claimed + stats.quest.chests) end},
        {caption = "Trash collected", get = function() return formatNumber(stats.quest.trash) end},
    })
    makeSection(home, "Work location")
    makeSegmented(home, "Work in karinderya", {
        {value = "own", text = "My karinderya"},
        {value = "hired", text = "Hired karinderya"},
        {value = "both", text = "Both (alternate)"},
    }, function() return api.Plot.GetMode() end, function(value)
        api.Plot.SetMode(value)
    end)
    makeNote(home, function()
        local mode = api.Plot.GetMode()
        local workPlot = LocalPlayer:GetAttribute("WorkPlot")
        if mode ~= "own" and workPlot == nil then
            return "You are not hired at any karinderya right now, so the hired plot cannot be used."
        end
        if mode == "own" then
            return "All features work in the karinderya you own."
        elseif mode == "hired" then
            return "All features work in the karinderya you are hired at (" .. tostring(workPlot) .. ")."
        end
        return "Alternates between your karinderya and the hired one every " .. tostring(api.Plot.GetSliceSeconds()) .. " seconds. Now working in: " .. api.Plot.GetActive() .. "."
    end)
    makeSection(home, "Recent activity")
    makeLogBox(home, function()
        local log = stats.log
        if #log == 0 then
            return "nothing logged yet"
        end
        local first = math.max(1, #log - 7)
        return table.concat(log, "\n", first, #log)
    end)

    local outdoors = pages.Outdoors
    makeSection(outdoors, "Runaway catching")
    makeSegmented(outdoors, "Catch runaways from", {
        {value = "own", text = "My karinderya"},
        {value = "own_hired", text = "Mine + hired"},
        {value = "all", text = "Whole server"},
    }, function() return api.Trident.GetScope() end, function(value)
        api.Trident.SetScope(value)
    end)
    makeNote(outdoors, function()
        local scope = api.Trident.GetScope()
        if scope == "own" then
            return "Only runaways that escaped from the karinderya you own."
        elseif scope == "own_hired" then
            return "Runaways from your own karinderya and from the one you are hired at."
        end
        return "Every runaway in the server, nearest first."
    end)
    makeSection(outdoors, "Throw wait spot")
    local spotButton
    local function spotText()
        return CONFIG.Trident.WaitPosition and "Move wait spot here" or "Set wait spot here"
    end
    spotButton = makeButton(outdoors, spotText(), function(button)
        local pos = api.Trident.SetWaitPosition()
        flashText(button, pos and "Wait spot saved" or "No character", spotText())
    end)
    addRefresher(outdoors, function()
        if spotButton.Text == "Set wait spot here" or spotButton.Text == "Move wait spot here" then
            spotButton.Text = spotText()
        end
    end)
    makeButton(outdoors, "Clear wait spot", function(button)
        api.Trident.ClearWaitPosition()
        flashText(button, "Cleared", "Clear wait spot")
    end)

    do
        local shopPage = pages.Shop

        local function shopText(category, hint)
            local module = api.Shop[category]
            if not module.IsSelected() then
                return hint
            end
            local s = stats.shop[category]
            local text = s.status
            if s.bought > 0 or s.failed > 0 then
                text = text .. " | bought " .. s.bought .. " | spent " .. formatNumber(s.spent) .. " | failed " .. s.failed
            end
            if s.failed > 0 and s.last ~= "" then
                text = text .. " | " .. s.last
            end
            return text
        end

        local function makeChecklist(page, id, title, module)
            local holder = Instance.new("Frame")
            holder.Name = "Checklist_" .. id
            holder.Size = UDim2.new(1, 0, 0, 0)
            holder.AutomaticSize = Enum.AutomaticSize.Y
            holder.BackgroundTransparency = 1
            holder.LayoutOrder = nextOrder(page)
            holder.Parent = page
            local holderLayout = Instance.new("UIListLayout")
            holderLayout.Padding = UDim.new(0, 4)
            holderLayout.SortOrder = Enum.SortOrder.LayoutOrder
            holderLayout.Parent = holder

            local header = Instance.new("TextButton")
            header.Name = "Header"
            header.Size = UDim2.new(1, 0, 0, 34)
            header.BackgroundColor3 = C.ROW
            header.BorderSizePixel = 0
            header.Font = Enum.Font.GothamMedium
            header.TextSize = 12
            header.TextColor3 = C.TEXT
            header.TextXAlignment = Enum.TextXAlignment.Left
            header.LayoutOrder = 1
            header.Parent = holder
            addCorner(header, 8)
            local headerPadding = Instance.new("UIPadding")
            headerPadding.PaddingLeft = UDim.new(0, 12)
            headerPadding.Parent = header

            local body = Instance.new("Frame")
            body.Name = "Items"
            body.Size = UDim2.new(1, 0, 0, 0)
            body.AutomaticSize = Enum.AutomaticSize.Y
            body.BackgroundTransparency = 1
            body.Visible = false
            body.LayoutOrder = 2
            body.Parent = holder
            local bodyLayout = Instance.new("UIListLayout")
            bodyLayout.Padding = UDim.new(0, 3)
            bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
            bodyLayout.Parent = body

            local items = module.ListItems()
            local expanded = false
            local paintFns = {}
            local function repaint()
                for _, paint in ipairs(paintFns) do
                    paint()
                end
                header.Text = (expanded and "[-]  " or "[+]  ") .. title .. "  -  " .. module.SelectedCount() .. " of " .. #items .. " ticked"
            end

            local actions = Instance.new("Frame")
            actions.Name = "Actions"
            actions.Size = UDim2.new(1, 0, 0, 30)
            actions.BackgroundTransparency = 1
            actions.LayoutOrder = 0
            actions.Parent = body
            local function actionButton(text, position, onClick)
                local button = Instance.new("TextButton")
                button.Size = UDim2.new(0.5, -2, 1, 0)
                button.Position = position
                button.BackgroundColor3 = C.BAR
                button.BorderSizePixel = 0
                button.Font = Enum.Font.GothamMedium
                button.TextSize = 12
                button.TextColor3 = C.TEXT
                button.Text = text
                button.Parent = actions
                addCorner(button, 6)
                table.insert(uiConnections, button.MouseButton1Click:Connect(function()
                    pcall(onClick)
                    repaint()
                end))
            end
            actionButton("Tick all", UDim2.new(0, 0, 0, 0), module.SelectAll)
            actionButton("Untick all", UDim2.new(0.5, 2, 0, 0), module.ClearSelection)

            for index, item in ipairs(items) do
                local row = Instance.new("TextButton")
                row.Name = "Item_" .. item.Key
                row.Size = UDim2.new(1, 0, 0, 30)
                row.BackgroundColor3 = C.ROW
                row.BorderSizePixel = 0
                row.AutoButtonColor = false
                row.Text = ""
                row.LayoutOrder = index
                row.Parent = body
                addCorner(row, 6)
                local box = Instance.new("Frame")
                box.Name = "Box"
                box.Size = UDim2.fromOffset(18, 18)
                box.Position = UDim2.new(1, -28, 0.5, -9)
                box.BorderSizePixel = 0
                box.Parent = row
                addCorner(box, 4)
                local textLeft = 12
                if item.Color then
                    local swatch = Instance.new("Frame")
                    swatch.Name = "Swatch"
                    swatch.Size = UDim2.fromOffset(14, 14)
                    swatch.Position = UDim2.new(0, 10, 0.5, -7)
                    swatch.BackgroundColor3 = item.Color
                    swatch.BorderSizePixel = 0
                    swatch.Parent = row
                    addCorner(swatch, 7)
                    textLeft = 32
                end
                local nameLabel = makeLabel(row, item.Name, UDim2.new(1, -(textLeft + 110), 1, 0), UDim2.new(0, textLeft, 0, 0), Enum.Font.Gotham, 12, C.TEXT)
                local priceLabel = makeLabel(row, formatNumber(item.Cost), UDim2.new(0, 70, 1, 0), UDim2.new(1, -104, 0, 0), Enum.Font.Gotham, 11, C.SUB)
                priceLabel.TextXAlignment = Enum.TextXAlignment.Right
                paintFns[#paintFns + 1] = function()
                    box.BackgroundColor3 = module.IsItem(item.Key) and C.ACCENT or C.OFF
                end
                table.insert(uiConnections, row.MouseButton1Click:Connect(function()
                    module.SetItem(item.Key, not module.IsItem(item.Key))
                    repaint()
                end))
            end

            table.insert(uiConnections, header.MouseButton1Click:Connect(function()
                expanded = not expanded
                body.Visible = expanded
                repaint()
            end))
            addRefresher(page, repaint)
            repaint()
            return holder
        end

        local function buildCategory(category, singular, plural)
            local module = api.Shop[category]
            makeSection(shopPage, category)
            makeRow(shopPage, {
                id = plural .. "sel",
                title = "Auto buy selected " .. plural,
                isOn = function() return module.IsSelected() end,
                setOn = function(on) module.SetSelected(on) end,
                getText = function() return shopText(category, "buys only the " .. plural .. " ticked below (spends Cash)") end,
            })
            makeChecklist(shopPage, plural, "Choose " .. plural, module)
        end
        buildCategory("Tables", "table", "tables")
        buildCategory("Chairs", "chair", "chairs")
        buildCategory("Paints", "paint", "paints")
        buildCategory("Materials", "material", "materials")
    end

    local adminPage = pages["Admin Abuse"]
    makeNote(adminPage, function()
        return "Ang Pao Rain and Gift Rain are admin events. While one runs, the collector jumps to every landed ang pao or gift, collects it and puts you back. Gift Rain rewards are confirmed for you.\n\nThe deal buyers watch three separate places: Piso Deals (the Piso event, PisoRemotes), the regular Shop (all six categories, including the Tiles â‚±1 Sale) and the Marcus merchant event. Each one buys every item priced from â‚±1 up to â‚±99."
    end)
    makeSection(adminPage, "Deal buyers")
    local buyNowText = "Buy Piso Deals now"
    local buyNowBusy = false
    makeButton(adminPage, buyNowText, function(button)
        if buyNowBusy then
            return
        end
        buyNowBusy = true
        button.Text = "Buying..."
        task.spawn(function()
            local bought, failed, note = api.AdminAbuse.Piso.BuyNow()
            buyNowBusy = false
            if uiAlive then
                flashText(button, note or ("Bought " .. bought .. (failed > 0 and (", failed " .. failed) or "")), buyNowText)
            end
        end)
    end)
    local shopBuyText = "Buy Shop deals now"
    local shopBuyBusy = false
    makeButton(adminPage, shopBuyText, function(button)
        if shopBuyBusy then
            return
        end
        shopBuyBusy = true
        button.Text = "Buying..."
        task.spawn(function()
            local bought, failed, note = api.AdminAbuse.ShopDeals.BuyNow()
            shopBuyBusy = false
            if uiAlive then
                flashText(button, note or ("Bought " .. bought .. (failed > 0 and (", failed " .. failed) or "")), shopBuyText)
            end
        end)
    end)
    local merchantBuyText = "Buy Merchant deals now"
    local merchantBuyBusy = false
    makeButton(adminPage, merchantBuyText, function(button)
        if merchantBuyBusy then
            return
        end
        merchantBuyBusy = true
        button.Text = "Buying..."
        task.spawn(function()
            local bought, failed, note = api.AdminAbuse.MerchantDeals.BuyNow()
            merchantBuyBusy = false
            if uiAlive then
                flashText(button, note or ("Bought " .. bought .. (failed > 0 and (", failed " .. failed) or "")), merchantBuyText)
            end
        end)
    end)

    local questsPage = pages.Quests
    makeSection(questsPage, "Options")
    local function questOption(id, title, field, hint)
        makeRow(questsPage, {
            id = id,
            title = title,
            isOn = function() return CONFIG.AutoQuest[field] == true end,
            setOn = function(on)
                CONFIG.AutoQuest[field] = on and true or false
                local Q = CONFIG.AutoQuest
                if Q.ClaimQuests or Q.ClaimChests or Q.DoQuests or Q.CollectTrash or Q.UseGrocery then
                    pcall(api.AutoQuest.Start)
                else
                    pcall(api.AutoQuest.Stop)
                end
            end,
            getText = function() return hint end,
        })
    end
    questOption("questclaim", "Auto claim quests", "ClaimQuests", "claims a quest the moment it is finished")
    questOption("questchest", "Auto claim chests", "ClaimChests", "claims every chest whose weekly points are reached")
    questOption("questdo", "Auto do quests", "DoQuests", "starts serving, washing, ihaw, runaway and ang pao features for open quests")
    questOption("questtrash", "Sweep trash for Trash quests", "CollectTrash", "walks to trash and holds the clean-up prompt, one trip at a time")
    questOption("questgrocery", "Buy ingredients for food quests", "UseGrocery", "also switches on Auto buy ingredients (spends Cash) for Serve, Dishes and Ihaw quests")
    makeSection(questsPage, "Current quests")
    makeLogBox(questsPage, function()
        local lines = stats.quest.lines
        if #lines == 0 then
            return api.AutoQuest.IsRunning() and "reading the quest list..." or "Auto quests are off. Switch them on above, or press the button below."
        end
        return table.concat(lines, "\n")
    end)
    makeNote(questsPage, function()
        local q = stats.quest
        local text = "Trash: " .. q.trashStatus .. " | collected " .. q.trash .. " | failed " .. q.trashFailed .. "\nLast: " .. (q.last ~= "" and q.last or "-")
        if q.features ~= "" then
            text = text .. "\nStarted by quests: " .. q.features
        end
        return text
    end)
    local claimNowText = "Claim everything now"
    local claimBusy = false
    makeButton(questsPage, claimNowText, function(button)
        if claimBusy then
            return
        end
        claimBusy = true
        button.Text = "Claiming..."
        task.spawn(function()
            local claimed, sawEvent = api.AutoQuest.ClaimNow()
            claimBusy = false
            if uiAlive then
                flashText(button, sawEvent and ("Claimed " .. claimed) or "No quest event is running", claimNowText)
            end
        end)
    end)

    do
        local layoutPage = pages.Karinderya
        makeSection(layoutPage, "Layout modes (tables and chairs)")
        makeNote(layoutPage, function()
            local info = stats.layout
            return "Status: " .. info.status .. "\nLast: " .. (info.last ~= "" and info.last or "-") .. "\nBackups and log: Karinderya_AutoQuest/layout/"
        end)
        local function layoutButton(text, fn)
            makeButton(layoutPage, text, function(button)
                if api.Layout.IsBusy() then
                    flashText(button, "A layout run is already active", text)
                    return
                end
                button.Text = "Working..."
                task.spawn(function()
                    local ok, message = fn()
                    if uiAlive then
                        flashText(button, (ok and "Done: " or "Failed: ") .. tostring(message), text)
                    end
                end)
            end)
        end
        local chosenTableC, chosenChairC = "", ""
        local function layoutDropdownC(title, cat, getChosen, setChosen)
            local byDisplay = {}
            makeDropdown(layoutPage, title, function()
                local entries = api.Layout.Catalog(cat)
                local values = {}
                byDisplay = {}
                for _, e in ipairs(entries) do
                    local label = string.format("%s ★%d ×%d", e.name, e.stars, e.stock)
                    values[#values + 1] = label
                    byDisplay[label] = e.name
                end
                if #values == 0 then
                    values = {"(none in stock)"}
                end
                if getChosen() == "" and values[1] then
                    setChosen(byDisplay[values[1]] or "")
                end
                return values
            end, function()
                local name = getChosen()
                if name == "" then
                    return ""
                end
                for label, n in pairs(byDisplay) do
                    if n == name then
                        return label
                    end
                end
                return name
            end, function(value)
                setChosen(byDisplay[tostring(value)] or "")
            end, "none in stock")
        end
        layoutDropdownC("Table", "Tables", function() return chosenTableC end, function(n) chosenTableC = n end)
        layoutDropdownC("Chair", "Chairs", function() return chosenChairC end, function(n) chosenChairC = n end)
        layoutButton("Apply chosen tables/chairs", function()
            return api.Layout.ApplyChosen(chosenTableC, chosenChairC)
        end)
        layoutButton("Restore saved layout", api.Layout.Restore)
        layoutButton("Equip best furniture (max luck and tips)", api.Layout.Best)
    end

    local tools = pages.Tools
    makeSection(tools, "Actions")
    makeButton(tools, "Stop all features", function(button)
        api.StopAll()
        flashText(button, "Everything stopped", "Stop all features")
    end)
    makeButton(tools, "Copy recent log to clipboard", function(button)
        if type(setclipboard) ~= "function" then
            flashText(button, "setclipboard is missing in this executor", "Copy recent log to clipboard")
            return
        end
        setclipboard(#stats.log > 0 and table.concat(stats.log, "\n") or "(log is empty)")
        flashText(button, "Copied", "Copy recent log to clipboard")
    end)
    makeButton(tools, "Unload helper (stops everything, removes this window)", function()
        task.defer(api.Destroy)
    end, C.DANGER)

    makeSection(tools, "Anti-AFK")
    makeRow(tools, {
        id = "antiafk",
        title = "Anti-AFK (cannot be disconnected for idling)",
        isOn = function() return api.AntiAFK.IsRunning() end,
        setOn = function(on)
            if on then
                api.AntiAFK.Start()
            else
                api.AntiAFK.Stop()
            end
        end,
        getText = function()
            local a = stats.antiAfk
            return string.format("%s | nudges %d | every %ds", a.status, a.nudges, math.max(tonumber(CONFIG.AntiAFK.Interval) or 30, 5))
        end,
    })

    makeSection(tools, "Movement sync")
    makeRow(tools, {
        id = "syncguard",
        title = "Hide 'Movement is still syncing' popups",
        isOn = function() return stats.syncGuard.hidePopups end,
        setOn = function(on) stats.syncGuard.hidePopups = on and true or false end,
        getText = function()
            local g = stats.syncGuard
            local text = string.format("server refusals %d | popups hidden %d | extra wait +%.2fs", g.rejected, g.hidden, g.Extra())
            local parts = {}
            for owner, n in pairs(g.byOwner) do
                parts[#parts + 1] = {owner, n}
            end
            table.sort(parts, function(x, y) return x[2] > y[2] end)
            for i = 1, math.min(3, #parts) do
                text = text .. (i == 1 and " | during: " or ", ") .. parts[i][1] .. " " .. parts[i][2]
            end
            return text
        end,
    })

    makeRow(tools, {
        id = "servehome",
        title = "Serve: go home when 'Movement is still syncing'",
        isOn = function() return CONFIG.Kitchen.HomeOnRefuse == true end,
        setOn = function(on) CONFIG.Kitchen.HomeOnRefuse = on and true or false end,
        getText = function()
            local n = stats.kitchenNav
            return string.format("home trips %d | went through %d | still refused %d", n.homeTrips, n.homeOk, n.homeFail)
        end,
    })
    makeRow(tools, {
        id = "naturalstand",
        title = "Serve: pick dishes up from the floor, not hovering above them",
        isOn = function() return CONFIG.Kitchen.NaturalStand == true end,
        setOn = function(on) CONFIG.Kitchen.NaturalStand = on and true or false end,
        getText = function()
            local n = stats.kitchenNav
            return string.format("floor stops %d | no floor found (old hover) %d", n.floorStops, n.fallbackStops)
        end,
    })
    makeRow(tools, {
        id = "serveland",
        title = "Serve: stand on the floor at tables, stay put when already in reach",
        isOn = function() return CONFIG.Kitchen.LandOnFloor == true end,
        setOn = function(on)
            CONFIG.Kitchen.LandOnFloor = on and true or false
            CONFIG.Kitchen.StayIfInReach = on and true or false
        end,
        getText = function()
            local n = stats.kitchenNav
            return string.format("on floor %d | old hover %d | stayed put %d | in-place retries %d (ok %d, home trip still needed %d) | prompts parked %d",
                n.landStops, n.hoverStops, n.stayStops, n.inPlaceTries, n.inPlaceOk, n.inPlaceFail, n.skipped)
        end,
    })

    makeSection(tools, "Window")
    makeStepper(tools, "Window size", "scales the whole window", function() return uiScale.Scale end, function(v)
        uiScale.Scale = v
    end, 0.1, 0.7, 1.4, "%.1fx")

    makeSection(tools, "Tuning (applies immediately)")
    makeStepper(tools, "Restock at", "buy an ingredient when its stock is at or below this", function() return CONFIG.Grocery.BuyAtPercent end, function(v)
        CONFIG.Grocery.BuyAtPercent = v
    end, 5, 5, 95, "%.0f%%")
    makeStepper(tools, "Serve batch window", "wait for dishes finishing within this time", function() return CONFIG.Kitchen.BatchWindow end, function(v)
        CONFIG.Kitchen.BatchWindow = v
    end, 0.5, 0, 10, "%.1fs")
    makeStepper(tools, "Max dish wait", "a finished dish is never left longer than this", function() return CONFIG.Kitchen.MaxDishWait end, function(v)
        CONFIG.Kitchen.MaxDishWait = v
    end, 0.5, 1, 15, "%.1fs")
    makeStepper(tools, "Wash start delay", "dishes wait this long so one trip washes a batch", function() return CONFIG.Wash.StartDelay end, function(v)
        CONFIG.Wash.StartDelay = v
    end, 0.5, 0, 5, "%.1fs")
    makeStepper(tools, "Trident throw range", "only throw at runaways closer than this (game limit 60)", function() return CONFIG.Trident.ThrowRange end, function(v)
        CONFIG.Trident.ThrowRange = v
    end, 5, 20, 60, "%.0f")

    table.insert(uiConnections, UserInputService.InputBegan:Connect(function(input, processed)
        if processed then
            return
        end
        if input.KeyCode == U.ToggleKey then
            gui.Enabled = not gui.Enabled
        end
    end))

    do
        for pageName, page in pairs(pages) do
            local kids = {}
            for _, c in ipairs(page:GetChildren()) do
                if c:IsA("GuiObject") then kids[#kids + 1] = c end
            end
            table.sort(kids, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
            local groups = {list = {}, preRows = {}}
            local current = nil
            for _, child in ipairs(kids) do
                if child.Name == "SectionHeader" then
                    current = {label = child, title = child.Text, rows = {}, collapsed = false}
                    groups.list[#groups.list + 1] = current
                elseif child:IsA("GuiObject") then
                    if current then current.rows[#current.rows + 1] = child else groups.preRows[#groups.preRows + 1] = child end
                end
            end
            collapsedByPage[pageName] = groups
            for _, g in ipairs(groups.list) do
                local label = g.label
                label.Text = "- " .. g.title
                local group, pageNm = g, pageName
                table.insert(uiConnections, label.InputBegan:Connect(function(input)
                    if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
                    group.collapsed = not group.collapsed
                    label.Text = (group.collapsed and "+ " or "- ") .. group.title
                    refreshPageVisibility(pageNm)
                end))
            end
        end
    end

    selectTab("Home")
    for _, refresh in ipairs(headerRefreshers) do
        pcall(refresh)
    end
    task.spawn(function()
        while uiAlive do
            for _, refresh in ipairs(headerRefreshers) do
                pcall(refresh)
            end
            local list = pageRefreshers[activeTab]
            if list and gui.Enabled and not minimized then
                for _, refresh in ipairs(list) do
                    pcall(refresh)
                end
            end
            task.wait(0.4)
        end
    end)
end

function api.Destroy()
    api.StopAll()
    pcall(api.AntiAFK.Stop)
    pcall(stats.syncGuard.Destroy)
    destroyUi()
end

if CONFIG.UI.Enabled then
    local okUi, uiErr = pcall(buildUi)
    if not okUi then
        log("UI failed: " .. tostring(uiErr))
    end
end

env.KarinderyaWorkers = api

-- Anti-AFK is on by default from load (not behind the entry gate below, and early
-- enough that the UI toggles build in the ON state).
if CONFIG.AntiAFK.Enabled ~= false then
    pcall(api.AntiAFK.Start)
end

task.spawn(function()
    local function enteredGame()
        local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        if not playerGui then
            return false
        end
        local function gone(name)
            local gui = playerGui:FindFirstChild(name)
            return gui == nil or gui.Enabled == false
        end
        if not (gone("LoadingScreen") and gone("MainMenu")) then
            return false
        end
        local character = LocalPlayer.Character
        return character ~= nil and character:FindFirstChild("HumanoidRootPart") ~= nil
    end
    if not enteredGame() then
        log("Waiting for entry: click anywhere at the loading screen and pick Manual/Auto mode - all features stay OFF until then")
    end
    while not enteredGame() and not isStale() do
        task.wait(0.25)
    end
    if isStale() then
        return
    end
    log("Entry verified: in game - starting features (AutoStart=" .. tostring(CONFIG.AutoStart) .. ")")

    if CONFIG.AntiAFK.Enabled ~= false then
        api.AntiAFK.Start()
    end

    if CONFIG.AutoStart then
    if CONFIG.Reroll.Enabled then
        api.Reroll.Start()
    end
    if CONFIG.WakeBot.Enabled then
        api.WakeBot.Start()
    end
    if CONFIG.Angpao.Enabled then
        api.Angpao.Start()
    end
    if CONFIG.Trident.Enabled then
        api.Trident.Start()
    end
    if CONFIG.Kitchen.Enabled then
        if CONFIG.Kitchen.AssignCustomers then
            api.Assign.Start()
        end
        if CONFIG.Kitchen.DeliverFood then
            api.Serve.Start()
        end
    end
    if CONFIG.Softdrink.Enabled then
        api.Softdrink.Start()
    end
    if CONFIG.Ihaw.Enabled then
        api.Ihaw.Start()
    end
    if CONFIG.PutoBumbong.Enabled then
        api.PutoBumbong.Start()
    end
    if CONFIG.Fishball.Enabled then
        api.Fishball.Start()
    end
    if CONFIG.ManualCook.Enabled then
        api.ManualCook.Start()
    end
    if CONFIG.SantaGift.Enabled then
        api.SantaGift.Start()
    end
    if CONFIG.Grocery.Enabled then
        api.Grocery.Start()
    end
    if CONFIG.Garbage.Enabled then
        api.Garbage.Start()
    end
    if CONFIG.Wash.Enabled then
        api.Wash.Start()
    end
    if CONFIG.Carol.Enabled then
        api.Carol.Start()
    end
    if CONFIG.AdminAbuse.Rain.Enabled then
        api.AdminAbuse.Rain.Start()
    end
    if CONFIG.AdminAbuse.Double.Enabled then
        api.AdminAbuse.Double.Start()
    end
    if CONFIG.AdminAbuse.Gift.Enabled then
        api.AdminAbuse.Gift.Start()
    end
    if CONFIG.AdminAbuse.Piso.Enabled then
        api.AdminAbuse.Piso.Start()
    end
    if CONFIG.AdminAbuse.ShopDeals.Enabled then
        api.AdminAbuse.ShopDeals.Start()
    end
    if CONFIG.AdminAbuse.MerchantDeals.Enabled then
        api.AdminAbuse.MerchantDeals.Start()
    end
    if CONFIG.Events.Xmas.Enabled then
        api.Events.Xmas.Start()
    end

    end

    if CONFIG.DiscordNotify and CONFIG.DiscordNotify.Enabled then
        api.DiscordNotify.Start()
    end
end)

return api
