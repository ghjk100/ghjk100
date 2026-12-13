-- Karinderya: Worker reroller (rarity dropdown + role checklist) + sleeping-worker wake bot (teleport only)
-- v105 BUGFIX (user report: turned all features off + ampao on -> everything turned back on; want all features to run individually): the WindUI refresh loop programmatic-Set()s every toggle from spec.isOn() every 0.5s, INCLUDING the master "All features" toggle whose isOn is derived (runningCount()>0) and whose setOn(true) starts everything - enabling any single feature flipped runningCount 0->positive, the loop synced the master toggle to true, its callback fired and started all features. Fix: the master toggle is excluded from programmatic Set in the refresh loop (user-click only; its Desc still refreshes the live count). Individual-feature sync Sets are idempotent (setOn(want) where want==isOn()) and stay.
-- v106 NEW FEATURE (user request): "Santa Bubbles only" (Quests tab, MANUAL ONLY like reroll - in FEATURE_ORDER for counting/sync but excluded from both All-features loops and never started by AutoQuest/Kitchen): polls GetCounterInfo; SantaBubbles fronts are seated via AssignNPC, every other front is turned away via RejectNPC:FireServer(NpcId, requestId) (verified live: CounterActionResult Success=true, queue advances). Runs fully independently of Auto assign.
-- v107 (user request): turning Santa-only ON now auto-turns OFF Auto assign (api.Assign.Stop); the Auto quests (claim + do) feature is REMOVED from the UI (FEATURES entry, FEATURE_ORDER, Quests layout section and the AutoStart sweep; api.AutoQuest kept for API compatibility but unreachable from the UI) including its status line, and the Santa Bubbles row carries no description text.
-- v108 (user request): removed the Auto quests description card from the Quests tab (both UIs); the single "All features" master is split into TWO mode masters - "All features (Simple mode)" (common + assign/serve/softdrink/ihaw) and "All features (Manual mode)" (common + manualcook/servedish/pickupdirty) - in both WindUI and custom UI. Reroll + Santa-only stay manual-only in both. Master OFF stops only that mode's exclusive kitchen set (shared utilities keep running).
-- v109 (user correction of v108): the mode split belongs in the SIDEBAR as its own menus - new "Simple Mode" and "Manual Mode" tabs (TAB_NAMES) holding that mode's features (moved out of the Spot/Karinderya tab; wash listed in both) plus a per-tab "Auto all" master (FEATURES.simpleall/manualall, not in FEATURE_ORDER, excluded from programmatic sync). Home masters reverted to the single "All features" toggle.
-- v110 (user report: mode Auto-alls "busted"): masters simpleall/manualall were excluded from the WindUI refresh sync, so their toggle visuals desynced from real feature state (AutoStart/API starts left them showing off; first click then fired the opposite). Fix: masters now sync under toggleSync._lock (programmatic Set never fires their Callback), so visuals always match reality while user clicks still drive setOn. ("all" keeps the v105 exclusion.)
-- v110b: simpleall/manualall re-sync their WindUI toggle every 0.5s cycle under the lock (a one-time partial signal flip could otherwise leave the visual flipped forever, since change-gated sync never re-Sets an unchanged want).
-- v110c: simpleall/manualall setOn now toggles from REAL feature state (ignores the toggle bool, which can desync from AutoStart/API starts) - a click always flips the actual set.
-- v110d (user report: Auto-all "turned off immediately" on click): v110c reality-toggle was wrong for a master switch whose set AutoStart already turned on - a click with bool=true (turn ON) computed anyOn=true and stopped everything. Masters now respect the toggle bool again (start set on true, stop set on false); correctness relies on the v110b every-cycle locked re-sync keeping the visual == reality.
-- v111 (user report: Auto-all clicks in mode tabs do nothing / log never fires): WindUI Toggle callbacks for simpleall/manualall never reach setOn (user clicks produced zero log lines), while Buttons in this UI are proven. Masters now render as BUTTONS in the WindUI LAYOUT loop (reality-targeted: click starts the set when off, stops it when on); custom UI keeps toggle rows (makeRow click passes not isOn(), bool-respecting setOn).
-- v111c (user report): Auto wash kept running after either mode master was toggled off (masters start Wash on ON but never stopped it). Both masters' OFF now also stops Wash.
-- v111d (user report: Wash stayed on after Simple master OFF): Serve's delivery loop can re-start Wash after the master's immediate Wash.Stop (race). Both masters' OFF now also re-stops Wash after 0.8s; Manual OFF also stops Serve (mirrors the servedish toggle).
-- v111e (user report: spam-clicking Simple Auto-all sometimes leaves Wash off): the v111d delayed Wash re-stop fired even after re-enabling. Delayed stops now re-check set state at fire time and only stop Wash if the mode set is still off.
-- v111f (user request): Auto ihaw row added to the Manual Mode tab (and included in the Manual Auto-all master start/stop/count, like Wash).
-- v112 (user request): Santa-only is OFF by default (never in AutoStart) and turning All features ON now actively forces it OFF (both master loops Stop it first; it stays manual-opt-in via its own toggle, which in turn disables Auto assign).
-- v113 (user request): Santa-only feature REMOVED (Quest tab entry, api.SantaOnly, stats, master guards). Replaced by a general NPC filter in Auto assign (both mode tabs): "Assign all NPCs" toggle + per-template checklist (NPCConfig.Types); when AssignAll is off, unchecked front templates are rejected via RejectNPC, checked ones assigned. ManualCook does not seat (api.Assign does in both modes), so one filter in assignLoop covers Simple + Manual.
-- v114 (user report: NPC checklist too big, wrong place, wants search): per-template toggle rows (166) replaced in WindUI by ONE compact multi-dropdown (SearchBarEnabled) placed in the mode section right after the Auto-all master button and before the feature rows; the other tab's dropdown stays synced via the shopSync mechanism. Custom UI keeps toggle rows (injected at the same position).
-- v115 (user request): NPC dropdown gains an "All" entry - selecting it checks every template, clicking it again (deselect) clears every template; shopSync mirrors All-selected state. Custom UI checklist gets the same "All" toggle row.
-- v116 (user request: dropdown row stays highlighted after clicking a name/All): NPC dropdown Callback now closes the popup right after applying the selection (dd:Close() if present, else Escape key), so no highlight persists.
-- v117 (user report: All click behavior): build-time dd:Select populate included only template names, so its Callback (no "All", allTrue) hit the clear-all branch and wiped the checklist; populate now includes "All" when fully selected. Dropdown Callback also logs selections for diagnosis.
-- v118 (user report: All click behavior wrong): build-time dd:Select/init callbacks matched the "All clicked off -> clear all" branch and wiped the checklist (measured 0/166 after reload). Dropdown callbacks now plain-apply while populating=true (build only); user clicks get full All toggle semantics.
-- v119 (user report: rows stay highlighted after clicking All/single name): WindUI renders a per-row "Highlight" ImageLabel for selected items; a watcher task now keeps every Highlight descendant of this dropdown's menu invisible (exits when the menu is destroyed).
-- v121 (user report: highlights should be disabled all by default): NPC dropdown Highlight suppression switched from 0.3s polling to GetPropertyChangedSignal hooks per Highlight element (immediate, no flash on open), with a slow poll as backstop for newly created rows.
-- v122 (user report: rows still highlighted / popup still open after clicking All): dropdown Close now deferred 0.05s (WindUI's own click handler reopens it if Close runs inside Callback), and the watcher also flattens row-button backgrounds (BackgroundTransparency locked to 1 via change hooks) so selected rows get no accent fill.
-- v123 (user report: popup still open/highlighted after clicking All): selection close is now double-deferred (0.05s + 0.35s) to beat WindUI's post-Callback reopen toggle.
-- v124 (user report: rows still highlighted after All click): selected-row accent is also carried by the row button's background IMAGE (ImageTransparency), not just BackgroundColor. Watcher now locks ImageTransparency=1 on dropdown row buttons too (change-hooked), leaving plain text rows.
-- v124b: dropdown watcher also disables UIStroke outlines on row buttons (pill borders read as highlight).
-- v125 (user report: highlight suppression made it worse): NPC dropdown highlight watcher REMOVED entirely (native WindUI row highlights restored) and the "All" pseudo-entry removed from the dropdown + shopSync + custom checklist All row; Callback is plain full-selection apply again (populating guard retained for build-time callbacks, close-on-pick retained).
-- v126 (user request): NPC checklist now defaults to ALL UNCHECKED (disabled) instead of all-checked; removed the build-time all-true re-prefill that would undo it. Camera fix (user report: camera broken after goblin event): all three camera borrows (Wash glide, Trash, Rice) no longer save Scriptable as the restore type (a reload mid-trip poisoned savedCamera forever, leaving the camera stuck Scriptable); Xmas.Stop and StopAll now force-unstick Scriptable -> Custom as a safety net.
-- v127 (user report: can't deselect the last NPC in the list): NPC multi-dropdown now sets AllowNone=true (empty selection allowed); earlier build crash attributed to it was actually the featureToggle adapter bug, since fixed.
-- v128 (user request): "Auto assign customers" row removed from the Simple Mode tab (FEATURES.assign kept for masters/Home; seating still driven by Auto-all masters + ManualCook). Toggling either mode Auto-all OFF now also sets AssignFilter.AssignAll=false.
-- v129 (user request): pressing either mode Auto-all ON also re-enables Assign-all-NPCs (symmetric with v128 OFF disabling it).
-- v130 (user report: goblin fight ineffective, never positions mid-group to hit 3-5 at once like manual play): lock-step follow now drives movement from planSpot (per-goblin + 6-stud local-centroid centers x 8 facings for the swing box; radius-45 coverage for CandyCane V2 orbit) instead of v103 stand-behind-one-goblin scoring. Character lock-steps to the best-coverage spot facing the cluster.
-- v127 (user request): Layout "Starter mode" button REMOVED from both UIs; replaced by a furniture chooser - Table/Chair dropdowns labelled "Name ★stars ×stock" (from FurnitureConfig + FurnitureInventory) plus Apply (api.Layout.ApplyChosen: backup snapshot, then swap every table/chair to the picks, stock permitting).
-- v130 (user request): NPC filter restructured into two mutually-exclusive toggles in both mode tabs - "Assign all NPCs" (assign everyone) and new "Assign selected only" (checklist governs, unchecked rejected); turning one ON turns the other OFF; BOTH OFF = assign no NPCs (assignLoop pauses, status "assign disabled"). Mode masters OFF clear both modes; master ON sets AssignAll (SelectedOnly off).
-- v131: NPC dropdown doClose nil-guards dd (init callbacks fire during Dropdown() construction, before dd is assigned - console spam ":16059 attempt to index nil with Close").
-- v131 (user request): ALL features OFF by default on load - CONFIG.AutoStart=false (only the invisible Anti-AFK still arms itself, per its longstanding exception; no farming feature starts until toggled).
-- v132 (user reports): AssignAll now defaults OFF too (both modes off at load = assign nothing until enabled); engaging either filter toggle ON also starts the assign loop (was config-only, looked dead when loop wasn't running); dropdown close no longer uses the Escape-key fallback (opened Roblox settings) - immediate dd:Close() + one delayed re-close only.
-- v133 (user request): Home "All features" master now also drives Assign-all-NPCs - ON sets AssignAll=true (SelectedOnly off), OFF clears both assign modes (in addition to StopAll).
-- v134 (user report: "quest tab doesnt work anymore I turned it all on"): AutoQuest master restored - FEATURES.autoquest entry + FEATURE_ORDER (so Home All-features and counts include it; StopAll already stopped it first) + LAYOUT.Quests row in both UIs + AutoStart gate start. Root cause was v107 removing the row/entry/order: only CONFIG sub-toggles + ClaimNow button remained, module unreachable. Module itself unchanged (only stops helpers it started).
-- v135 (user correction of v134): NO AutoQuest master row ("Auto quests (claim + do)" removed again, with its FEATURES entry/FEATURE_ORDER/LAYOUT row/AutoStart start). Instead the five Quests option toggles drive the module directly: any option on -> api.AutoQuest.Start(), all off -> Stop() (module gates ClaimQuests/ClaimChests/DoQuests/CollectTrash/UseGrocery dynamically per tick, so each option works alone and together). Home All-features ON also starts the module when any option is on; OFF still StopAll (stops AutoQuest first).
-- v136 (user request): all Quests options OFF by default (CONFIG.AutoQuest ClaimQuests/ClaimChests/DoQuests/CollectTrash/UseGrocery/Enabled = false) - quest module stays off at load and under All-features until the user enables an option in the Quests tab (v135 reconcile unchanged).
-- v137 (user request): Home All-features ON now also enables ALL quest options (ClaimQuests/ClaimChests/DoQuests/CollectTrash/UseGrocery = true) and starts the quest module; All-features OFF clears them false again (StopAll stops the module first). Load defaults remain off (v136).
-- v138 (cleanup/perf pass, user report: script is laggy on execute): behavior unchanged. Deleted provably dead code: canSwingWeapon/canThrowWeapon, RW.previewHeld, ManualCook walkToPoint, waiterCountFor, learnedReach, SyncGuard write-only gap diagnostics (tp.at kept - nav.SettleLeft uses it), 11 unread CONFIG fields (Calm.AngpaoMaxWait/AngpaoQuiet, Xmas.ClusterFollow/PostOffset/ReplanGap/JumpGap/JumpGain/StandLift/FollowStandBehind/FollowRetargetGap/MaxAnchors) and WakeBot.ScanInterval. Perf: eventLock.State() goblin scan cached 0.15s (was per-frame via Carol guard + per movement-waiter slice); getCharacterParts() cached on stats (was fresh FindFirstChild chains on every poll); SyncGuard Heartbeat caches the HumanoidRootPart ref; WakeBot periodic full-Workspace:GetDescendants rescan removed (Start scan + DescendantAdded + nearestSleeper prune maintain the registry); Xmas fighting status string throttled to 4/s (was formatted every 0.03s tick); WaitForChild timeouts on the whole load chain (609/744-767 + Ihaw/ManualCook/Garbage/Layout/Shop blocks) so a missing instance errors instead of hanging the load forever. Public API (env.KarinderyaWorkers) unchanged, incl. test hooks.
-- v139 (vuln hunt - more-angpao exploits): far-collect DISPROVEN and collector restored. Two tests credited from 212/300 studs, but console chronology showed both ran inside this collector's own teleport-sweep window (seq53-59, collected=25) - it grabbed those targets legitimately. Clean isolated retests (collector stopped, stationary, plot and off-plot, resends at +1/+6/+16/+36s after a jump) refuse every far send: the server's 12-stud check is real. Forged id 999999 = clean no-op. LESSON: stop this script's own loops before attributing any remote's effect (see the correction above angpaoLoop). Duplicate-burst race retested cleanly at a 9-stud hover (collector stopped, cane unequipped): 8 same-tick sends credited exactly once (+40) - closed, same synchronous-consume pattern as ClaimQuest. Untested angpao avenues left: SantaGift prompt burst, rain-drop distance/burst (both event-dependent), goblin Hit forgery.
-- v140 (user report: angpao-rain collection too slow, drops despawn before pickup): GiftRainConfig lands 60 gifts/shot map-wide (flight 3.5-5s, value 20-50 each) while the classic pickup path serialized teleport -> blind settle (0.08-0.3s) -> send -> confirm poll per drop (~2-3 drops/s), so bursts outran the collector and despawned mid-queue. Rain collector (CONFIG.AdminAbuse.Rain.FastSweep) now pipelined-sweeps: teleport -> fire target+cluster immediately -> hop on after a ping-paced pause (settleTime(C) reused as hop pacing, no confirm wait); oldest-landed first (despawn urgency, replaces nearestLanded) with a 0.25s refire window per gift so sweep passes re-fire whatever sync refusals left behind. Gift Rain (sleigh, 3 gifts/throw) keeps the classic settle+confirm path. NOT live-verified (no rain active at ship time) - check stats.adminRain paid/skipped on the next rain.
-- v141 (user report: rain collection way too fast, cant collect): v140 FastSweep fired the instant after teleporting, before the server copy synced to the new position, so every send refused on distance; it hopped away before any synced retry, ignored sync-guard rejection backoff, and counted every FireServer as collected. Fix: settle BEFORE firing (settleTime incl. ping+Extra), refire window = settle+0.35 (was 0.25), post-fire 0.15s rejection check with Backoff+Extra wait, honest collected counting via Removed records. Pipelining kept (no per-drop confirm poll) - hop cost ~settle+0.15s.
-- v142 (user report: still teleports to random positions, collects little): refused gifts stayed 'oldest' forever in FastSweep (no parking, unlike classic pickup), so the sweep thrashed between a few refused gifts map-wide and never reached newer drops. Fix: in-place retry of the target after rejection backoff (fully synced spot), and park gifts unconsumed after 3 fires for 2.5s (tries counter per record) so the sweep moves on; parked gifts re-enter after the pause. LandAt gating verified correct (server-time domain, GiftRainController LandAt-ServerTimeNow).
-- v143 (user request: version number below the Tools tab pill in the sidebar, plain text): "v143" TextLabel (LayoutOrder 10000) appended to the WindUI sidebar scrolling frame under the Tools pill, added deferred after build. (Desc-only Paragraph in tab content rendered Visible=false and ScrollingFrame LayoutOrder is ignored by WindUI manual layout - final form is a bottom-anchored TextLabel on the sidebar Main frame under the pill, verified by screenshot.)
-- v144 (user report: on mobile the joystick sometimes disappears, unable to move, touch buttons like inspect vanish): Anti-AFK VirtualUser CaptureController+ClickButton2 hijacks the touch/controller layer on touch-primary devices. Nudge now skips VirtualUser entirely when TouchEnabled and no keyboard (VIM LeftShift tap only); desktop unchanged.
-- v145 (user report: auto ampao collection in ampao rain wont collect properly): FastSweep diagnosed. Root causes: (1) the in-place retry checked for the sync refusal only 0.15s after firing - shorter than a ping round trip, so at >150ms ping the retry almost never triggered and the sweep hopped away still unsynced; (2) session-35 tuning had cut Rain settle to 0.08s/max 0.3s, confirm to 0.2s and sync-guard backoff to 0.12s, all under the server position-sync window after map-wide teleports; (3) FastSweep retried at most once in place (classic pickup loops). Fix: Rain settle/max/confirm restored (0.25/0.8/0.6); FastSweep now runs a 4-attempt in-place loop per target - fire target+cluster, poll a ping-scaled window (clamp ping*2+0.25, 0.45-1.0s) for consume/reward/rejection with early-out on success, grow backoff per attempt (max(Backoff,0.2)+Extra()+0.12*attempt, extra half-settle from attempt 2). Tries/parking kept (only full failed cycles count; a paid target resets tries). stats.adminRain.rejected counts detected sync refusals. NOT live-verified (Real MCP disconnected at patch time; no rain active) - verify on next rain: paid should climb and rejected stay low relative to paid.
-- v146 (user report: angpao rain collection STILL busted after v140-v145 FastSweep iterations - "teleports to random positions, collects little"): FastSweep DELETED. Its 4-attempt loop burned up to ~3-5s per gift (0.45-1.0s poll windows + growing backoffs between tries) and hopped between the oldest refused gifts, so bursts despawned mid-queue; it also captured rewardTick AFTER firing (a fast reward was missed). Rain pickup now runs the EXACT algorithm of the proven map-angpao collector (angpaoLoop pickup): teleport (calm.Land, unchanged) -> 0.05s -> fire target+cluster -> resend every ResendGap (0.2s) until Removed/Reward or a per-gift AttemptSeconds (2.5s) deadline, sync-guard refusals waited out with Backoff+Extra and never consuming the deadline early-exit. The game's own GiftRainController loop fires Collect every 0.4s the whole time we stand within 6 studs, so our resends stack on top of its resends and a send lands as soon as the server copy syncs (~0.2-0.5s after the hop) whether the refusal is notified or silent. Failed cycle parks the gift RepickDelay (2.5s, rain-appropriate) instead of SkipSeconds. Oldest-Landed-first order kept (despawn urgency). Both rains share this pickup now (Gift Rain config gains the same ResendGap/AttemptSeconds/RepickDelay). settleTime/refireWindow/FastSweep removed. Live-verified part (Real, place v560, ping 37ms): script loads with zero console problems; Rain.Start/Stop + GetGifts sync clean (0 gifts, no rain active); the UNCHANGED map collector live-cleared all 15 map angpaos in the same session (AngpaoLocal 15->0, GetAngpaos 15->0) - the algorithm this pickup now mirrors. A standalone cadence harness against map angpaos was blocked (no respawns within 25s after the sweep, server list empty) and no real rain was active at patch time - on the next rain watch stats.adminRain collected climb vs rejected/skipped.
-- v147 (user report: 60 angpaos land at once and despawn after a while, next 60 fire - v146 still cant collect it all): THROUGHPUT rebuild. Measured live (Real, place v618, ping 33ms, isolated hops vs map angpaos, game loop stacking as in rain): teleport->consume is 0.11-0.27s (median ~0.13s), usually on the FIRST send at +0.05s, independent of hop distance (17-220 studs). So per-hop sync is NOT the bottleneck at sane ping; v146's costs were (a) exiting the instant the single target was consumed, abandoning cluster neighbours mid-round and paying a fresh hop back for them, (b) oldest-first zigzag paying one hop per gift even when stands cover several, and (c) the rejection branch waiting Backoff+Extra() per refused send - during constant teleports Extra pins at its 0.35 cap, taxing ~0.47s per refusal. Fix: (1) greedy stand selection - candidates are every landed gift plus midpoints of pairs 10.5-21 studs apart; pick the stand covering the most landed gifts within ClusterRadius (ties: oldest member, then nearest); (2) pickupStand resends the whole covered set every ResendGap until all consumed or no consumption for StallSeconds (0.7s), hard-capped by AttemptSeconds per stand; (3) ResendGap 0.2 -> 0.12 and the rejection wait drops Extra() (0.05s breather only - dense resends land the moment sync catches up; rejection is counted in stats.rejected but no longer taxes the sweep); (4) first fire after one frame instead of 0.05s; (5) cluster cap margin 3 -> 1.5 studs (effective 10.5 of the 12-stud server reach; map collector fires at 11 live), configs 9 -> 11; (6) stats gain hops (stands visited) and covered (gifts collected from shared stands) so rate per batch is measurable: target is ~60/batch inside one despawn window at ~0.15s/hop single-coverage and far less with coverage. Leftover covered gifts at stall/deadline are parked RepickDelay. Verified live pre-patch: hop-latency measurement above + v618 GiftRainController still resends Collect every 0.4s in-radius; rain itself not active at patch time - verify on next rain via stats.adminRain collected/hops/skipped.
-- v148 (live rain watch on v618, user account JecSkies): fresh 60-batch observed end-to-end. Despawn TTL ~15-20s per gift from LandAt (server list decayed 54->0 in ~15s of polling while collector was stopped); next shot ~20s later (60 flying again). v147 cadence confirmed fast in situ (36 hops in ~5s ≈ 0.14s/hop, rejected=0 - no sync refusals notified at 33ms ping) but only 12 Reward events counted: stands exited too fast for stall (0.7s) to explain most hops, so exits were mostly all-covered-gone - yet Rewards lagged removals (12 rewards vs 6 server-list removals at first poll), i.e. Reward/Removed/list-sync streams disagree in timing and the old stats cannot distinguish consumed vs despawned vs sync-dropped. Collector then stopped (log start->stop pairs all session; code inspection shows NO autonomous stop path - WindUI sync is change-gated/idempotent and StopAll callers are user buttons only - consistent with a UI toggle click while the toggle visual was synced ON from an API start; left as-is, toggle the feature from its own switch). Fixes: outcome instrumentation (removedEvent vs syncDropped in removeId, standConsumed + stallExits per stand) to settle consumed-vs-despawned next rain; pair-midpoint stand candidates REMOVED (borderline 10.6-stud stands invite silent refusals; two certain 0.14s singles beat one doubtful double); cluster cap margin 1.5 -> 2.0 (effective 10.0 of the 12-stud reach). Rain precedence over the goblin fight (eventLock) unchanged and re-verified in code.
-- v149 (user: goblin event - did you watch it, can you improve the fight now): watched-account data + v630 controller/config readout (no live wave at patch time - wave had just ended; stats.xmas from the user's own fight retained in-session). User holds a TIER-3 cane (Transformed, CaneOrbit 3, SnowPistol drones) but equipCane labelled tier==2 only as V2 and every V2 behaviour was gated on weaponTier == 2: tier-3 got NO CandyCaneTwirl keepalive and box positioning by accident. Verified from MeleeWeaponConfig.CandyCane (v630): twirl action fires for all tiers (CandyCane module onAction; V3 branch gates on Inspect.SpamCooldown 0.25 only); V2 Inspect.Seconds 3.8 + Attack Range45/Every0.5; V3 Inspect.Seconds 3.15 + Drones Range45/Every0.4/Count2. Direct fast swings (user fight: 97 swings, 88 accepted at tuned 0.136s, ~7.3 hit msgs/swing, maxBox 17, rings: 0-10 partial 50%, 10-20 partial 26%, >20 closed) already outperform orbit cadence, so positioning stays box-mode for every tier and twirl/drones become ADDITIVE damage on top. Fixes: (1) equipCane tiers by tonumber(CaneTier): 3 -> "V3 (twirl+drones)", 2 -> V2 label, else V1; twirl keepalive for tier>=2 with per-tier window (3.15s V3 / 3.8s V2, refire at window-0.5, >=1s between sends, stats.xmas.twirls); (2) planSpot recomputed at 10Hz instead of every 0.03s tick (at 150 goblins it was ~120k box checks/tick - the tick-level cost, not swing cadence, is the big-wave lag source) with hysteresis adoption: a new stand replaces the adopted one only if it beats the CURRENT spot score by >=1 or current spot covers nothing (or plan is >0.5s old) - stops facing-flip thrash between equal spots while the goblin stream walks through the box; (3) tier==2 radius-mode positioning + face-nearest branch removed (box mode for all tiers, see above). Resend/swing tuner, HitDelays and learn-ring targeting unchanged (measured working). NOT live-verified against a wave (none active at patch) - verify next invasion: status should read V3 (twirl+drones), twirls climbing, confirmed/swings staying >80%.
-- v150 (user: swinging should hit as many goblins at once as possible, and the V3 cane's long-range shooting should be maximized too - did you do it right?): NO - v149 only added twirl/drones; the V3 GUNS were never fired. Verified from CandyCaneV3/MeleeWeapon (v630): with GunsOut (tier3 Transformed) Tool.Activated does NOT melee-swing (MeleeWeapon handler skips when GunsOut) - CandyCaneV3 handler turns the character toward Mouse.Hit, alternates SnowPistolLeft/Right, and ThrowWeapon.fireOwn("SnowPistol", speed 170, cooldown 0.45s client gate, maxDistance 200) launches a projectile; ProtectXmasConfig.SplashWeapons.SnowPistol {Radius 7, MaxTargets 5} + WeaponMultiplier SnowPistol 2 mean each impact damages up to 5 goblins within 7 studs for 2 each. Fix: in the fight loop, tier>=3 + GunsOut additionally fires tool:Activate() on its own 0.45s timer (game-gated, alternating guns handled natively), aimed via the shared aimState Mouse.Hit spoof at the densest predicted cluster (per-goblin positions led by sampled run direction x WalkSpeed 10 x travel time at projectile speed 170, splash centre maximizing goblins within SplashRadius 7, range capped ShootRange 160). Fully independent of the melee swing remote/cooldown, so pistol splash + twirl drones + direct box swings all stack. stats.xmas.shots counts pistol fires. Live-verified pre-patch: twirl-period check on the held tier-3 tool (TwirlAt updates), V3 handler/config read from decompiled CandyCaneV3/MeleeWeapon/ThrowWeaponConfig; shooting damage itself needs a live wave to confirm splash counts - verify next invasion via shots + alive/kill rate vs v149 baseline (88/97 swings accepted).
-- v151 (user: it should be reliable for anyone with a V1, V2 or V3 cane): tier handling audited end-to-end for all three tiers + no-cane fallback. (1) equipCane always tiers by tonumber(CaneTier) - the PreferCaneV2 gate is dropped (kept in config for compatibility; with a single CandyCane tool there is nothing to prefer between, and the gate silently disabled twirl/shoot for V2/V3 owners who had it off). (2) Tier is re-read EVERY loop tick from the held tool (transform/upgrade changes CaneTier/GunsOut in-hand; weaponTier/weaponLabel follow immediately instead of staying stale until re-equip). (3) Twirl keepalive now covers tier 1 too: the game's twirl action fires for every tier (CandyCane module onAction; V1 branch gates on twirl.Cooldown 2s + TwirlAt age vs twirl.Seconds 1.2) - windows: V3 3.15s / V2 3.8s refire at window-0.5 with >=1s spacing, V1 1.2s refire at window with >=2s spacing, all via the same TwirlAt-age check + stats.xmas.twirls. (4) Everything else already tier-agnostic and verified: box-mode planSpot + direct RunawaySwing/Hit (CandyCane x2 multiplier all tiers; learn-ring targeting self-calibrates per user from unknown rings; HitDelays auto-fallback 0.35->0.2->0->native), pistol block gated tier>=3+GunsOut read live per shot, no-cane fallback list unchanged (tier 0, melee only, x1 damage). Known edge, unchanged by design: native-fallback Activate() on a GunsOut V3 fires pistols instead of a melee swing (game handler behaviour) - harmless because the v150 aimed shoot block already covers pistol fire on its own timer. NOT live-verified vs a wave (none active at patch) - next invasion: status label must match the cane actually held (V1/V2/V3), twirls climbing for every tier.
-- v152 (user clarification: V1-only -> use V1, V2 -> use V2, V3 -> use V3): equip now scans ALL owned CandyCane tools (character + Backpack) and equips the HIGHEST CaneTier (held wins ties), instead of the first cane found by name - so a player owning several cane tools always fights with the best cane they have, and a V1-only player automatically gets the plain V1 path (direct swings + V1 twirl, no guns/orbit gating).
-- Verified from the game's own scripts:
--   RollWorker:InvokeServer("Roll")      -> ok, message, nextCost     ("GetCost" -> ok, message, cost)
--   GetWaitingWorkers:InvokeServer()     -> plot, candidates[], hiredRoles{}, version
--   HireWorker:InvokeServer(candidateName, role)
--   candidate.Template is the worker name -> rarity = WorkerConfig.Workers[Template].Rarity
--   Melee swing (Tool.Activated) -> "Hit" marker -> every model in an 8x6x10 box 4 studs ahead
--   with IsWorker == true and IsSleeping == true gets WakeWorkerEvent:FireServer(model.Name)
-- Auto kitchen, verified in the live game:
--   GetCounterInfo:InvokeServer()        -> front{Order, NpcId, TemplateName}, freeSeats[{Slot, Seat, Name}]
--   AssignNPC:FireServer({Slot, Seat, NpcId}, requestId) -> CounterActionResult{RequestId, Success, Message, RetryAt}
--   it is accepted from anywhere on the server; no counter prompt or counter menu is needed
--   StoveCookingStarted(stove, food, seconds) / StoveCookingFinished(stove) -> Cooked_<food> model with a GetFood prompt
--   on a numbered Serve slot; several dishes can be carried; a table's Serve prompt is enabled only for a held dish
-- Reroller watch mode, verified in the live game:
--   GetWaitingWorkers -> plot, candidates[], hiredRoles{[role]=true}, version; a hired worker model carries Role and DaysLeft
--   WorkerShiftEnded / WorkerAppeared / WorkerDisappeared only wake the watcher early; the pool read is the source of truth
--   the Workers tab picks ONE rarity (tap the name to open the submenu) and a checklist of roles; each free ticked role
--   is hired with the best worker of that rarity, and the watcher re-hires whenever a ticked role's shift ends
--   live WorkerConfig on this build: Roles = Assigner, Dishwasher, Server1F (1st Floor Server), Server (2nd Floor Server);
--   worker roll rarities = Common, Rare, Steamer, Epic, Legendary, Mythical, Secret (only rarities the roll can produce are offered)
-- Auto softdrinks, verified in the live game:
--   SoftdrinkOrdersUpdated(list) -> the owner's own pending orders as {[npcId] = flavor}, fired on every change
--   GiveSoftdrink:InvokeServer(flavor) -> ok, message ("Gave a Kola!"); serves ONE customer and takes one from Ingredients[flavor]
--   AdditionalOrder / NPCDrink also fire for other players' customers, so they are NOT used to decide what to give
--   a Give for a flavor nobody ordered can hang without an answer, so calls only go out for ordered flavors and run in their own thread
-- Auto ihaw, verified in the live game:
--   Extension3.Grill.PromptPart.Get ("Cook <Item>") is enabled only while an ihaw customer waits and a grill slot is free
--   one trigger uses 1 IhawBundle and starts CookingSlotN; after the item's CookTime the server serves the customer itself
--   (IhawTaken(npcId, item, true), BusinessPermit_IhawServed +1); nothing has to be carried, the prompt is fired from beside the grill
-- Auto condiments, verified in the live game:
--   BuyIngredient:InvokeServer(key, units, "Cash") -> ok, "Success!"; the server accepted it ~91 studs from the grocery
--   stock = LocalPlayer.Ingredients[key].Value, cap = ExpansionConfig.GetStockCap(config, Fridge2, Chiller2)
--   softdrinks (Kola/Loyal/Suprise) are ingredients too: Category "Softdrinks", MaxStock 12, held drinks count as stock
--   the server clamps a purchase to the cap and charges only for what fits (Kola 7 -> 12 cost 146 of 350), so buying
--   ceil((cap - stock) / YieldAmount) packs refills an item exactly; RequiresExpansion (Chiller, Extension3) gates the item
-- Auto wash dishes, verified in the live game (BussingClientController + runs on the plot):
--   <plot>.Sink.Sink.PromptPart.Wash is a HOLD prompt (HoldDuration 30, MaxActivationDistance 6, RequiresLineOfSight false)
--   attribute HasDishes = dishes waiting in the sink; the game's client enables the prompt only while HasDishes is true and the hands are free
--   fireproximityprompt does nothing for it (it is an instant trigger); prompt:InputHoldBegin() washes about 2.5 dishes per second
--   until the sink is empty, then the prompt turns itself off and the hold ends
--   the hold only registers while the sink is inside the camera's view: with the camera turned away PromptButtonHoldBegan never fired,
--   so the camera is pointed at the sink for the hold and put back afterwards
-- Auto garbage, verified from GarbageClientController / GarbageConfig and the live plot:
--   plot attribute GarbageBags (0-5) = bags waiting in <plot>.GarbageSpot.Bags, only the top bag has a PickUpPrompt
--   prompts are tagged "GarbagePrompt", attribute GarbageAction = PickUp | PutBack | Throw, all handled by the server
--   PickUp: own plot, empty hands, Workspace.GarbageTruck exists and Leaving ~= true. Throw: a bag is held (Accessory IsGarbage)
--   the truck arrives TRUCK_ARRIVES_AT seconds into the night (= morning) and leaves TRUCK_LEAVES_AT seconds into the day
-- Auto carol (Angpao Caroling event), verified from the game's AngpaoCarolController / AngpaoCarolConfig and the live client:
--   Start (server -> client) {Song, Bpm, Notes, LeadIn, NoteEvery, Start, House}; note i = Start + (LeadIn + (i - 1) * NoteEvery) * 60 / Bpm
--   a bahay is a BasePart named Bahay<N> in Workspace[AngpaoCarolSpots] with a CarolPrompt; the player attribute AngpaoCarolDone lists finished ones
--   the controller's tap(noteIndex) does BOTH: Tap:FireServer(serverTime, noteIndex) and judge() on the HUD (hits[i] = "Perfect")
--   firing the Tap remote alone is paid as Perfect by the server, but the HUD never learns about it and prints MISS for every note,
--   so the taps go through the game's own tap(): Start.OnClientEvent handler -> upvalue startSong -> upvalue tap; its session table is an
--   upvalue of tap (nil between songs). Remote-only is the fallback when tap() cannot be reached.
--   the song stops when the player walks away (StayRange 14), so the character is held on the bahay through the movement lock
-- Admin Abuse tab (Ang Pao Rain + Gift Rain collectors, Piso Deals / shop / merchant deal buyers), verified from
-- GiftRainController / SantaSleighController / PisoController / ShopController / MerchantController:
--   see the comment above api.AdminAbuse for the remotes, record shape and the confirm flow
-- Auto claim Santa gift (Karinderya tab, Gifts section): hops to <plot>.SantaGifts.OpenGiftAnchor and opens the waiting Santa Bubbles
--   gifts, verified in the live game; details above api.SantaGift

-- Auto quest tab (Quests): claims finished quests/chests and does the open quests; details above CONFIG.AutoQuest further down
-- Events tab (Protect the Christmas Tree), verified from MeleeWeapon / ProtectXmasConfig and the live game:
--   tool "CandyCane"; swing = NPCRemotes.RunawaySwing("CandyCane", guid); hit = ProtectXmasRemotes.Hit(goblin, "melee", "CandyCane", guid)
--   one swing hits every goblin in an 8x6x10 box 4 studs ahead (2 damage each, goblins have 20 HP); the server's swing cooldown is not known and is tuned live
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")

local env = (getgenv and getgenv()) or _G
if env.KarinderyaWorkers then
    pcall(env.KarinderyaWorkers.Destroy or env.KarinderyaWorkers.StopAll)
end
-- the standalone collector is now part of this script; stop its old copy if it is still running
if env.KarinderyaAngpao and env.KarinderyaAngpao.Stop then
    pcall(env.KarinderyaAngpao.Stop)
end

-- the standalone auto carol and its separate perfect-tap script are now part of this script (Auto carol); stop old copies
for _, standaloneName in ipairs({"AutoCarol", "CarollingAutoPerfect"}) do
    local standalone = env[standaloneName]
    if type(standalone) == "table" and type(standalone.Destroy) == "function" then
        pcall(standalone.Destroy)
    end
end

-- A replaced copy may still be finishing a task; it must not touch the character or tools afterwards.
local generation = (env.KarinderyaWorkersGeneration or 0) + 1
env.KarinderyaWorkersGeneration = generation
local function isStale()
    return env.KarinderyaWorkersGeneration ~= generation
end

local CONFIG = {
    AutoStart = false, -- v131: nothing auto-starts on load (user request); toggle features manually
    Reroll = {
        Enabled = false,          -- auto-start on load; off by default because it spends Cash (use the UI switch)
                                  -- once switched on it keeps watching: it rerolls and hires again every time a ticked Role's shift ends
        Roles = {Dishwasher = true}, -- checklist in the Workers tab: every ticked role gets a worker of the chosen rarity
        Rarity = "Mythical",      -- chosen in the Workers tab dropdown; rolls continue until a worker of this rarity is in the pool
        -- true  = keep rolling until the pool contains a worker of the chosen rarity
        -- false = keep rolling until the pool is non-empty and contains none of it
        StopWhenPresent = true,
        AutoHire = true,           -- hire the best rarity worker into every free ticked role
        MaxRolls = 200,            -- hard cap per rolling cycle (reset after every hire); cost rises about 100 per roll in a streak
        MaxRollCost = 20000,       -- pause (and retry) while one roll costs more than this
        MinCashReserve = 0,        -- spend all cash: rolls are never blocked by a cash floor
        RollDelayMin = 0.6,
        RollDelayMax = 1.2,
        SettleWait = 0.6,          -- pause after a roll before reading the pool
        MaxErrors = 5,
        MaxUnchangedRolls = 4,     -- abort if the pool never changes after rolls
        WatchPoll = 4,             -- seconds between pool checks while a ticked Role is on shift (worker events wake it earlier)
        EmptyPoolPoll = 3,         -- seconds between checks while no worker is available to hire
        HireRetryDelay = 15,       -- pause after a hire the server refused
        PauseRetryDelay = 20,      -- pause before retrying when Cash or the roll cost blocks a roll
    },
    WakeBot = {
        Enabled = true,
        WeaponName = "Pan",
        StandDistance = 3,         -- studs from the worker; the hit box reaches about 9 studs ahead
        PollInterval = 0.25,
        SwingGap = 0.6,            -- the game's swing cooldown is 0.5s
        MaxSwingsPerWorker = 6,
        WakeConfirmTimeout = 1.2,
        ReturnToOrigin = true,
        SkipSeconds = 15,
    },
    Angpao = {
        Enabled = true,
        Mode = "teleport",        -- "teleport" = one-step jump onto each angpao, "tween" = paced movement at MoveSpeed
        FolderName = "AngpaoLocal",
        NamePattern = "^Angpao%d+$",
        MoveSpeed = 150,          -- studs/second, only used in tween mode
        SpeedJitter = 0.2,
        StandOffset = Vector3.new(0, 3, 0), -- the server counts a pickup within 12 studs (radius 6 + slack 6) of its own copy of the position
        SettleTime = 0.25,        -- pause after the jump so the server sees the new position (raised on high ping and after every "still syncing" refusal)
        MaxSettleTime = 0.8,      -- upper bound for that ping-based pause
        SendCollect = true,       -- send CollectAngpao ourselves once the position has synced, instead of waiting for the game's 0.4s retry
        ConfirmTimeout = 0.15,    -- session 35: seconds to wait for the server to consume the pickup after each send (was 0.35; resend cadence now)
        MaxSends = 10,            -- session 35: sends per angpao before it is skipped (was 3; sends are cheap, sync refusals don't count)
        ReturnToOrigin = true,    -- put the character back where it was when the collecting turn began
        MaxSessionSeconds = 2.0,  -- one collecting turn never holds the movement lock longer than this (checked between pickups)
        SessionGap = 0.05,        -- session 35: pause between turns (was 0.15)
        MovementTimeout = 8,      -- seconds to wait for a free turn (session 24: the collector goes before the kitchen work)
        IdlePoll = 0.1,           -- session 35: poll interval when nothing is spawned (was 0.25)
        SkipSeconds = 20,         -- ignore a stuck angpao for this long
        MaxStepDt = 0.1,          -- tween mode: clamp the frame delta so lag spikes never become big jumps
    },
    Plot = {
        Mode = "own",            -- which karinderya every feature works in: "own" = the plot I own, "hired" = the plot I am hired at (LocalPlayer attribute WorkPlot), "both" = alternate between the two in time slices
        Active = "own",          -- "both" mode only: which plot the features work in right now (set by the plot scheduler)
        SliceSeconds = 30,       -- "both" mode: seconds spent in one plot before switching to the other
    },
    Calm = {
        Enabled = true,           -- Session 20: calm movement (no bouncing). false = every feature behaves exactly as before
        ReturnDelay = 4.0,        -- a trip no longer jumps back to its starting spot right away: the character waits where the trip left it and goes home once no feature has moved it for this many seconds (trips in between continue from there, so the A -> B -> A -> B hopping is gone)
        ChainRadius = 6,          -- the character counts as "still where the last trip left it" within this many studs; further away = you moved it yourself: no jump home, your new spot becomes home
        LandOnFloor = true,       -- stand where a 3-stud hover above a prompt / pickup would land instead of dropping onto it (the visible drop after every jump)
        AngpaoBatch = 3,          -- far ang pao are fetched in ONE trip once this many are waiting (0 = old behaviour: one long round trip per ang pao)
        AngpaoNear = 30,          -- ang pao this close to the character are picked up right away
        AngpaoSession = 60,       -- session 30: a flush trip sweeps EVERY map angpao before anything else normal runs; this is only a safety cap (the turn still ends when none are left, or a live rain/goblin hard-locks)
    },
    Shop = {
        CallTimeout = 10,         -- seconds to wait for a shop reply
        BuyDelay = 0.15,          -- pause between two purchases
        MaxWait = 60,             -- longest sleep between shop checks (the restock timer and the ShopRestocked event wake it earlier)
        RetryDelay = 10,          -- pause after a refused purchase or when the shop does not answer
        PoorPoll = 10,            -- pause while there is not enough Cash for the next item
        -- These spend Cash, so they are never started on load; switch them on in the Shop tab.
        Paints = {Selected = false, Items = {}},    -- Items[key] = true for the paints ticked in the Shop tab (PaintConfig keys)
        Materials = {Selected = false, Items = {}}, -- Items[key] = true for the materials ticked in the Shop tab (MaterialConfig keys)
        Tables = {Selected = false, Items = {}},    -- Items[key] = true for the tables ticked in the Shop tab (TableConfig keys that the shop sells)
        Chairs = {Selected = false, Items = {}},    -- Items[key] = true for the chairs ticked in the Shop tab (ChairConfig keys that the shop sells)
    },
    Trident = {
        Enabled = true,
        Scope = "all",            -- which runaways to catch: "own" = only runaways from my karinderya, "own_hired" = mine + the karinderya I am hired at (LocalPlayer WorkPlot), "all" = every runaway in the server
        WeaponName = "FinalTrident", -- weapon used in throw mode
        Mode = "auto",             -- "throw" = throw the weapon at the runaway, "swing" = run up behind it and swing a melee weapon, "auto" = pick swing or throw per runaway from the weapons you own
        SwingWeaponName = "Pan",   -- weapon used in swing mode (a melee weapon that swings; throw-only weapons are refused)
        SwingStandBehind = 2.5,    -- studs behind the runaway (along its run direction) to stand while swinging; the swing box reaches 9 studs ahead
        SwingGap = 0.6,            -- seconds between swings (the game's own swing lock is 0.5s)
        SwingSettle = 0.2,         -- pause after the first move so the server sees the position before the first swing
        SwingTick = 0.05,          -- seconds between re-placements next to the runaway
        SwingMaxSeconds = 20,      -- give up on one runaway after this long
        ThrowSpeed = 65,           -- fallback; the real value is read from ThrowWeaponConfig
        AimSafetyAngleDeg = 4,     -- the game only locks onto a runaway within 8 degrees of the aim line
        Teleport = true,           -- teleport to the throw spot (no tween)
        -- Open spot outside the karinderya to wait at. nil = pick the most open, roofless spot with a clear line
        -- of sight around the runaway automatically. Set it with api.Trident.SetWaitPosition() or the UI button.
        WaitPosition = nil,
        StandDistance = 18,        -- studs from the runaway when the spot is picked automatically
        ThrowRange = 50,           -- only throw while the runaway is this close (the game's lock-on range is 60)
        SettleAfterTeleport = 0.7, -- seconds to let the new position sync to the server before the first throw
        ReleaseTimeout = 1.4,      -- seconds to wait for the throw animation to release
        ThrowRetryDelay = 0.15,    -- pause after a throw that was not released
        MaxSpamSeconds = 25,       -- stop throwing at one runaway after this long
        WaitForRunawaySeconds = 30,-- give up when the runaway never comes within ThrowRange
        PollInterval = 0.15,
        ReturnToOrigin = true,
        RestorePreviousTool = true,
        SkipSeconds = 10,
        LineOfSight = true,        -- check the throw path before every throw; when a wall or a customer is in the way, move to a spot with a clear path
        RepickAfterMisses = 3,     -- released throws that did not catch the runaway before a new spot is picked
        ThrowThroughNpc = false,   -- session 21: false = a customer/worker in the path blocks the throw like a wall; true = throw anyway after 2 repositions
        ReleaseLead = 0.4,         -- session 21: seconds the throw animation takes to release; the path is also checked to where the runaway will be
        ObstructedFraction = 0.7,  -- session 21: a projectile that ends before this fraction of the distance (runaway still alive) counts as blocked and forces a new spot
        AutoUseHeld = true,        -- Auto mode uses the weapon you are HOLDING: swing form swings, throw form throws (Lightning Fork swings normally and throws once transformed); false = old behaviour, Auto chooses from the weapons you own
        AutoFallbackOwned = false, -- Auto with nothing usable in hand: false = equip and swing FallbackWeaponName (the default Pan), true = choose one from the weapons you own like before
        FallbackWeaponName = "Pan", -- Auto with nothing in hand (or a tool that cannot catch): this weapon is equipped and swung
    },
    Kitchen = {
        Enabled = true,
        AssignCustomers = true,    -- auto-start flag for "Auto assign": seats the front customer remotely; no need to be near the counter (the UI has its own switch)
        DeliverFood = true,        -- auto-start flag for "Auto serve": collects finished dishes in batches and serves them to their tables (the UI has its own switch)
        CounterPoll = 1.0,         -- fallback counter check when no counter event arrives
        AssignRetryDelay = 2.0,    -- pause before retrying a customer the server refused or that lacks ingredients
        AssignReplyTimeout = 2.0,  -- seconds to wait for the server's answer to an assignment
        BatchWindow = 3.0,         -- wait for dishes that finish within this many seconds before going to collect
        MaxDishWait = 4.0,         -- a finished dish is never left waiting longer than this
        ReadyMargin = 0.25,        -- extra wait after a dish's predicted finish time
        ReadyGrace = 1.0,          -- stop waiting for a dish this long after its predicted finish
        SettleTime = 0.15,         -- session 33: pause after a teleport so the server sees the new position (was 0.2; stands are the hot path for scoop/serve/dirty pickups)
        FireGap = 0.05,            -- pause between prompts fired from one stop
        StandOffset = Vector3.new(0, 3, 0), -- where to stand relative to the first prompt of a stop
        PromptReach = 4.5,         -- prompts this close to a stop's anchor are fired from the same stop (kept small so trips never fire the chiller's Get prompt by accident)
        MaxPasses = 3,             -- retries of the pick-up and serve phases inside one trip
        TripCooldown = 1.5,        -- pause after a trip that achieved nothing
        MovementTimeout = 4,       -- seconds to wait for the other movement features before skipping a turn
        PollInterval = 0.1,
        ReturnToOrigin = true,
        MaxSettleTime = 0.8,       -- upper bound of the ping-based pause after a teleport (never below SettleTime)
        NaturalStand = true,       -- pick dishes up from the counter standing on the floor next to it, facing the dish (false = old: hover StandOffset above the dish)
        HomeOnRefuse = true,       -- serving only: when the server answers "Movement is still syncing", teleport to the plot spawn, come back and resend
        HomeRetries = 2,           -- home round trips at one stop before it is left to the next pass
        LandOnFloor = true,        -- serving: stand where the 3-stud hover above a prompt would land instead of dropping onto it (false = old hover)
        StayIfInReach = true,      -- serving/pickup: do not jump again while already standing in reach of the whole stop
        InPlaceRetries = 1,        -- "Movement is still syncing" at a stop: wait and resend in place this many times before the home round trip
        ServeSkipSeconds = 4,      -- a Serve prompt still enabled after every pass is left alone this long (stops endless re-trips to one table)
        HomeWait = 0.35,           -- minimum seconds spent at home before going back
    },
    Softdrink = {
        Enabled = true,
        GiveGap = 0.25,            -- minimum seconds between two Give calls for the same flavor
        ReplyTimeout = 5,          -- a Give with no answer for this long is abandoned (the server can hang on it)
        RetryDelay = 1.5,          -- first pause after a refused or unanswered Give; doubles per failure up to MaxRetryDelay
        MaxRetryDelay = 10,
        Poll = 0.5,                -- fallback check when no order event arrived
    },
    Ihaw = {
        Enabled = true,
        Ingredient = "IhawBundle", -- one is used per cook
        StandOffset = Vector3.new(0, 3, 0), -- where to stand relative to the grill's prompt part (the prompt reaches about 8 studs)
        SettleTime = 0.2,          -- pause after the teleport so the server sees the new position
        FireGap = 0.1,             -- pause after each cook
        ConfirmTimeout = 1.5,      -- seconds to wait for the grill to take the order (prompt turns off, bundle used)
        Linger = 2.0,              -- stay at the grill this long after a cook in case the next order is already coming
        MaxCooksPerTrip = 8,
        MovementTimeout = 4,       -- seconds to wait for the other movement features before skipping a turn
        RetryDelay = 2.0,          -- pause after a trigger the grill ignored, or when out of bundles
        Poll = 0.5,                -- fallback check when the prompt did not change
        ReturnToOrigin = true,
    },
    ManualCook = {
        Enabled = true,            -- drives the manual-mode stove automatically (the Karinderya tab has the switch)
        RefillBelow = 5,           -- cook a menu when one of its display dishes has fewer servings than this
        UseSilog = true,           -- cook MenuSilog (needs kanin) as well as MenuLugaw
        KaninMin = 10,             -- MenuSilog refuses to start with less kanin than this (the game's own check)
        RiceBelow = 20,            -- cook kanin in the rice cooker when the pot is below this and silog is wanted
        RiceSeconds = 20,          -- the rice cooker's own timer (ManualCookingConfig.RiceCooker.Seconds)
        -- Session 22: the cooker's holds only register while the cooker is inside the camera's
        -- view (cookKanin used to turn the character only, so a camera left looking elsewhere
        -- still missed the add-rice/water holds). Now the camera is locked behind the character
        -- facing the cooker from the first press until the pot reaches Cooking, and returned
        -- then - the same borrow/return mechanism a wash trip uses. Enabled = false brings back
        -- the old behaviour.
        RiceCamera = {Enabled = true, Back = 6.5, Height = 4.0, Settle = 0.25},
        CookCooldown = 1.0,        -- pause between two menu sessions so other features get a movement turn
        Poll = 0.3,                -- session 33: seconds between stock checks while nothing needs cooking (was 0.75)
        MovementTimeout = 5,       -- seconds to wait for a free movement turn before skipping
        ActionGap = 0.15,          -- pause between two fired cooking actions (chops are capped at 8/s by the game)
        StirGap = 0.4,             -- minimum seconds between two Stir actions (the game caps stirs at 3/s)
        CookStirGap = 0.45,        -- seconds between Stir actions while a Cook step runs (food burns if left alone). v102: was 0.75 - ManualCookingConfig.Burn Grace is only 4s at heat 3 / 7s at heat 2, and interleaves/loop latency ate the margin; game stir cap is 3/s so 0.45s stays legal
        CookExactHeat = true,      -- v102: during Cook steps set heat to exactly MinHeat (preceding Heat steps often leave HIGH=3: burn 11/s, grace 4s; at MinHeat burn is 3-6/s with 7-10s grace - slower step, far less burn toward the 70 scorch threshold). false = old at-least-MinHeat behaviour
        StepStall = 6.0,           -- re-send a step's actions when it has not advanced for this long
        MaxSessionSeconds = 200,   -- hard cap for one menu session; beyond this the session is discarded
        CarryTimeout = 15,         -- seconds to finish putting a finished pot down on the display
        StoveStandDistance = 3,    -- studs from the stove's Spawn part to stand at (the prompt side)
        StoveFallback = "slot1",   -- stove slot used when ManualCookingConfig.StoveSlot cannot pick one
        StartRetryDelay = 6.0,     -- pause after the server refuses to start a menu (missing ingredients, no kanin)
        Scoop = true,              -- scoop plates for seated customers and serve them (manual mode needs this: nobody eats from the display by itself)
        Bussing = true,            -- pick up dirty dishes (up to DirtyCarryMax at once) and carry them to the sink
        LugawMulti = 6,            -- lugaw plates can be carried several at once
        PlateCarryMax = 6,         -- plates carried at once (lugaw and silog stack per waiter still needing one)
        DirtyCarryMax = 10,        -- session 32: hands-full cap. Session 27's 99 sentinel over-grabbed: it kept trying pickups with visibly full hands (wasted table trips + 0.45s refusals). 10 = most ever verified held (user manually held 10 on main; script held 5+; no numeric limit exists in client scripts, server-side only). At 10 bussTurn breaks straight to the sink deposit; failStreak backstop still deposits if the server refuses earlier.
        ScoopFailCooldown = 12,    -- seconds to skip a dish after a scoop gave no plate (refusals are usually transient, so retry soon)
        ServeGap = 0.1,            -- pause between two scoop/serve turns so other features get movement turns
    },
    SantaGift = {
        Enabled = true,           -- opens the Santa Bubbles gifts at the signage (free); the Karinderya tab has the switch
        MinGifts = 1,             -- start a trip when at least this many gifts wait (the prompt text shows the count)
        StandOffset = Vector3.new(0, 3, 0), -- where to stand relative to the gift anchor (the prompt reaches 9 studs)
        SettleTime = 0.2,         -- pause after the hop so the server sees the new position
        FireGap = 0.08,           -- pause after each gift (v101: was 0.15)
        ConfirmTimeout = 1.0,     -- seconds to wait for SantaGiftOpened after a trigger (v101: was 2.0 - the event lands in well under 1s when it pays)
        TextSettle = 0.5,         -- longest wait for the prompt text to show the new count before the next trigger
        MaxClaimsPerTrip = 10,    -- the game keeps at most 10 gifts waiting (SantaGiftConfig.MaxGifts)
        MovementTimeout = 6,      -- seconds to wait for the other movement features before skipping a turn (v101: was 4 - gifts expire in 600s, better to queue than skip)
        RetryDelay = 1.5,         -- pause after a trigger the gift ignored (v101: was 3.0)
        Poll = 0.25,              -- seconds between looks at the gift prompt (v101: was 1.0 - claim latency is now dominated by the hop, not the poll)
        ReturnToOrigin = true,
        TrackAngpao = true,       -- v101: accumulate ampao earned from SantaGiftOpened rewards into stats.santaGift.angpao
        BurstFires = 1,           -- v102 duplicate-open TEST knob: fires per gift inside one trip (keep 1 unless testing - >1 bursts the same prompt to see if the server ever pays twice for one gift; the movement-locked trip positioning makes the test valid, unlike raw teleports which other loops snap back)
        FurnitureAuditOnStart = true, -- v101: log placed tables/chairs + total stars on Start (measure the low-tier -> more-bubbles effect instead of guessing)
    },
    AssignFilter = {
        AssignAll = false,     -- v132: OFF by default too (both modes off = assign no NPCs until enabled)
        SelectedOnly = false,  -- v130: ON = assign only Templates-checked fronts, reject the rest; both off = assign no NPCs
        Templates = {},        -- v126: [TemplateName] = true to assign (defaults all-unchecked)
    },
    Grocery = {
        Enabled = true,
        -- every ingredient and softdrink in IngredientsConfig is kept stocked: refilled to its cap as soon as its stock is
        -- at or below BuyAtPercent. A purchase is one remote call, so no menu and no trip to the grocery.
        All = true,
        -- per-item override on top of All: Items.Rice = false skips it, Items.Kola = true forces it (when All = false)
        Items = {},
        BuyAtPercent = 50,
        MinCashReserve = 0,        -- never buy if Cash would drop below this
        MaxUnitsPerBuy = 20,
        MaxConcurrent = 3,         -- purchases in flight at once (lowest stock first, the rest follow as these finish)
        ReplyTimeout = 5,          -- a buy with no answer for this long is abandoned
        RetryDelay = 1.5,          -- first pause after a refused or unanswered buy; doubles per failure up to MaxRetryDelay
        MaxRetryDelay = 15,
        SettleLock = 2,            -- after a buy, wait this long for the stock value to update before buying the same item again
        Poll = 1.0,                -- fallback check when no stock change arrived
    },
    Garbage = {
        Enabled = true,
        StandOffset = Vector3.new(0, 3, 0), -- where to stand relative to a prompt part (pickup reaches 8 studs, truck prompt 10)
        SettleTime = 0.2,          -- pause after a teleport so the server sees the new position
        ArriveMargin = 0.5,        -- the truck drives in for DriveDuration seconds; throws are refused until it has parked
        PromptTimeout = 1.5,       -- seconds to wait for a prompt to become enabled (the game refreshes them every 0.5s)
        ConfirmTimeout = 1.0,      -- seconds to wait for the hand state to change after a trigger
        MaxBagsPerTrip = 8,        -- the game never has more than 5 bags
        MaxMisses = 2,             -- failed pickups or throws before the trip is given up
        MovementTimeout = 4,       -- seconds to wait for the other movement features before skipping a turn
        RetryDelay = 2.0,          -- pause after a trip that achieved nothing
        Poll = 0.5,
        ReturnToOrigin = true,
    },
    Wash = {
        Enabled = true,
        StandOffset = Vector3.new(0, 3, 0), -- legacy stand spot (world offset from the Wash prompt part); only used when StandPose is nil
        -- Session 11: stand spot + camera measured live from the user's own pose at the sink (hired karinderya sink, camera zoom ~3 studs).
        -- Offsets are in the PROMPT PART's own space, so they follow the sink on any plot. StandPose = nil brings back the old spot.
        StandPose = {Offset = Vector3.new(-3.79, 0.59, -0.08)}, -- stands here, level with the floor, facing the prompt part
        -- Session 22: the shoulder shot (see Camera below) is the ONLY wash camera. The fallback
        -- poses were removed on request; a hold is never started while that shot cannot be placed.
        AimSettle = 0.25,          -- seconds the camera stays on the new aim before the hold begins (prompt visibility updates per frame)
        -- Session 18: the camera of a wash trip is a third-person "shoulder" shot (behind and above the character, sink in frame)
        -- instead of a first-person view into the sink wall. Distances are studs from the stand spot; Side is to the character's right.
        -- Session 22: the camera never switches to another view. When a wall is in the way the shot is pulled in, and when every
        -- side would be under MinDistance the same shot is used closer in. Enabled = false switches washing off (no other mode).
        Camera = {Enabled = true, Back = 6.5, Height = 3.0, Side = 2.2, FocusAhead = 1.5, FocusUp = 0.8, MinDistance = 3.5, TweenIn = 0.35},
        SettleTime = 0.2,          -- pause after the teleport so the server sees the new position
        BeginConfirm = 1.0,        -- seconds to wait for PromptButtonHoldBegan after a hold was requested
        MaxBeginAttempts = 4,      -- holds that did not register before the trip is given up
        StartDelay = 4.0,          -- dishes must be waiting this long before a trip starts, so one trip washes a batch
        HoldPoll = 0.1,
        MaxWashSeconds = 120,      -- hard cap for one trip
        ProgressTimeout = 3.0,     -- session 21/26: seconds without progress before a hold is restarted - progress = dish counter moved, or (counter-dead setups) the game's Sponge never appeared
        MaxStalls = 6,             -- session 21/26: stalled holds before the trip is given up (counter-dead mode: only sponge-less holds count as stalls)
        MovementTimeout = 4,       -- seconds to wait for the other movement features before skipping a turn
        RetryDelay = 2.0,          -- pause after a trip that could not start a hold
        Poll = 0.25,
        ReturnToOrigin = true,
    },
    Carol = {
        Enabled = true,
        StandOffset = Vector3.new(0, 3, 0), -- where to stand relative to the bahay part
        SettleTime = 0.4,          -- pause after the teleport so the server sees the new position
        MaxPromptAttempts = 4,     -- prompt triggers (instant, hold, instant, hold) before a bahay is given up
        StartWait = 1.5,           -- seconds to wait for the Start event after each trigger
        ResultWait = 15,           -- seconds after the last note to wait for the server's Result
        MaxSongSeconds = 90,       -- upper bound when the Start payload could not be read
        AfterSongWait = 1.0,       -- pause after a song so the server updates the finished list
        FailCooldown = 20,         -- skip a bahay this long after a song that earned nothing
        NoStartCooldown = 30,      -- skip a bahay this long when its prompt never started a song
        GuardRadius = 5,           -- while singing, the character is put back when something pulls it further than this
        MovementTimeout = 30,      -- seconds to wait for a free turn (a song needs the character to stay put)
        Poll = 1.0,
        ReturnToOrigin = true,     -- put the character back where it was before the song
    },
    Events = {
        Xmas = {                   -- Protect the Christmas Tree: Candy Cane against the goblins
            Enabled = true,        -- session 24: on by default so the fight starts by itself and takes the character the moment goblins spawn (movement priority -1: only the Ang Pao Rain outranks it)
            WeaponName = "CandyCane", -- Backpack tool name, also the weapon key the game sends with every swing
            PreferCaneV2 = true,     -- v151: legacy field, no longer gates anything - cane tier is always auto-detected from CaneTier (V1/V2/V3 twirl windows + V3 guns, see the fight loop)
            Method = "auto",       -- auto = direct swing + hit messages, falls back to the game's own swing; fast = direct only; native = game's own swing only
            Region = "learn",      -- learn = hit goblins at any distance and learn from their HP which distances the server accepts, stand at the tree;
                                   -- game = the game's 8x6x10 box in front of you; radius = hit everything within Reach (unverified on the server)
            Rings = {10, 20, 40, 80, 160}, -- horizontal distance bands (studs) the learner judges separately; the last band is everything beyond
            MinSamples = 8,        -- goblins judged in a band before it counts as open or closed
            ProbeEvery = 8,        -- every Nth swing a few goblins in closed bands are hit again, in case the server accepts them now
            AutoTune = true,       -- shorten the swing interval while the goblins keep losing HP, lock on the last interval that worked
            SwingInterval = 0.5,   -- start interval (auto-tune) or fixed interval; the game's own swing is limited to one per 0.5s
            MinInterval = 0.08,
            MaxInterval = 1.0,
            VerdictSample = 6,     -- swings judged per tuner step
            HitDelays = {0.35, 0.2, 0}, -- seconds between the swing message and the hit messages; Auto tries them in this order (0.35 = the game's own SwingLandAt)
            NativeInterval = 0.1,  -- how often the game's own swing is requested (the game ignores a request while a swing plays)
            ShootV3 = true,        -- v150: tier>=3 GunsOut - also fire the SnowPistol guns (native Activate, Mouse.Hit-aimed, splash) on their own cooldown
            ShootInterval = 0.45,  -- v150: SnowPistol cooldown (ThrowWeaponConfig.SnowPistol.cooldown; the game also gates internally)
            ShootRange = 160,      -- v150: max distance to a pistol target cluster (projectile maxDistance is 200)
            SplashRadius = 7,      -- v150: ProtectXmasConfig.SplashWeapons.SnowPistol.Radius
            Reach = 10,            -- radius mode only
            MaxHitsPerSwing = 60,  -- goblins hit per swing (most useful first)
            FollowSpeed = 60,      -- session 25: lock-step follow speed (studs/s) while moving along with the followed goblin; no teleport hopping
            FollowTeleportDistance = 40, -- teleport only when the stand spot is farther than this (first contact / far portal spawn)
            SettleTime = 0.25,     -- no swing right after a jump, so the server sees the new spot
            TreeWeight = 1.5,
            TreeNear = 30,         -- goblins this close to the tree count TreeWeight
            MovementTimeout = 3,
            EndGrace = 3,          -- seconds without goblins before the fight is over
            IdlePoll = 0.4,
            ReturnToOrigin = true,
        },
    },
    AdminAbuse = {
        -- Ang Pao Rain (admin command angpaorain): GiftRainRemotes, local parts in Workspace.GiftRainLocal
        Rain = {
            Enabled = true,
            StandOffset = Vector3.new(0, 3, 0), -- where to stand relative to the ang pao (the server counts a pickup within 6 + 6 slack studs)
            ClusterRadius = 11,       -- v147: stand coverage radius (effective cap 10.5 = reach 12 - 1.5 margin, see readGameConfig)
            ResendGap = 0.12,         -- v147: seconds between Collect resend rounds at a stand (measured hop consume ~0.13s; tighter gap only cuts refused-send dead time)
            StallSeconds = 0.7,       -- v147: leave a stand after this long with no covered gift consumed (leftover covered gifts are parked)
            AttemptSeconds = 2.5,     -- v147: per-stand hard cap - resend the covered set until consumed/stall or this deadline
            RepickDelay = 2.5,        -- v146: seconds a gift that survived a full attempt is left alone before it may be picked again (was SkipSeconds=15: rain drops despawn)
            MaxSessionSeconds = 4,    -- one collecting turn never holds the movement lock longer than this while the event is NOT live
            ActiveSessionSeconds = 20, -- session 24: while the rain is live one turn sweeps everything that has landed (nothing outranks the rain)
            SessionGap = 0.05,        -- session 35: pause between turns (was 0.2)
            MovementTimeout = 8,      -- seconds to wait for a free turn (the rain is movement priority 0: holders step aside for it)
            IdlePoll = 0.1,           -- session 35: poll interval while nothing has landed (was 0.25)
            ResyncSeconds = 4,        -- GetGifts resync interval while the rain runs or gifts are known
            ReturnToOrigin = true,    -- put the character back where it was when the turn began
        },
        -- Gift Rain (admin command giftrain, the Santa sleigh): SantaSleighRemotes, local parts in Workspace.SantaSleighLocal
        Gift = {
            Enabled = true,
            StandOffset = Vector3.new(0, 3, 0),
            ClusterRadius = 11,       -- v147: shared stand coverage (effective cap 10.5, see Rain)
            ResendGap = 0.12,         -- v147: shared resend cadence (see Rain)
            StallSeconds = 0.7,       -- v147: shared stall budget (see Rain)
            AttemptSeconds = 2.5,     -- v147: per-stand hard cap (see Rain)
            RepickDelay = 2.5,        -- v146: park time after a failed attempt (was SkipSeconds=15)
            MaxSessionSeconds = 4,
            ActiveSessionSeconds = 20, -- session 24: while the sleigh rain is live one turn sweeps everything that has landed
            SessionGap = 0.2,
            MovementTimeout = 8,      -- the gift rain is movement priority 0: holders step aside for it
            IdlePoll = 0.25,
            ResyncSeconds = 4,
            ReturnToOrigin = true,
            ConfirmFallbackExtra = 4, -- Confirm is fired directly only when the game never built its confirm button, this long after the roll time
        },
        -- Piso Deals event: buys every item whose price is at most MaxPrice
        Piso = {
            Enabled = true,
            MaxPrice = 99,          -- buy anything from 1 up to this price (Piso items are normally 1)
            CallTimeout = 5,          -- seconds before a shop call is treated as lost
            BuyDelay = 0.25,          -- pause between purchases
            MaxFailuresPerItem = 2,   -- refused purchases of one item before it is left alone until the next retry
            InactivePoll = 10,        -- seconds between checks while the Piso event is not running
            RetryDelay = 15,          -- pause before retrying after a refused purchase or an unreadable stock
            MaxWait = 20,             -- longest sleep between stock checks (a PisoRestocked event wakes it earlier)
        },
        -- Regular shop deals: buys every shop item in all six categories priced 1..MaxPrice.
        -- Tiles become 1 while Workspace.PisoSaleTiles is true, so this also buys the Tiles â‚±1 Sale.
        ShopDeals = {
            Enabled = true,
            MaxPrice = 99,
            CallTimeout = 5,          -- seconds before a shop call is treated as lost
            BuyDelay = 0.2,           -- pause between purchases
            MaxFailuresPerItem = 2,   -- refused purchases of one item before it is left alone until the next retry
            RetryDelay = 15,          -- pause before retrying after a refused purchase or an unreadable stock
            MaxWait = 20,             -- longest sleep between stock checks (a ShopRestocked event wakes it earlier)
        },
        -- Marcus merchant event: buys every merchant item priced 1..MaxPrice
        MerchantDeals = {
            Enabled = true,
            MaxPrice = 99,
            CallTimeout = 5,          -- seconds before a shop call is treated as lost
            BuyDelay = 0.2,           -- pause between purchases
            MaxFailuresPerItem = 2,   -- refused purchases of one item before it is left alone until the next retry
            InactivePoll = 10,        -- seconds between checks while the merchant is not here
            RetryDelay = 15,          -- pause before retrying after a refused purchase or an unreadable stock
            MaxWait = 20,             -- longest sleep between stock checks (MerchantStockUpdated wakes it earlier)
        },
    },
    SyncGuard = {
        Enabled = true,
        HidePopups = true,        -- remove the server's "Movement is still syncing" notice from the screen
        ExtraPerReject = 0.06,    -- session 33: settle time added after each refusal burst (was 0.1)
        MaxExtra = 0.35,          -- cap of that extra settle time (was 0.5)
        DecayPerSecond = 0.4,     -- the extra time shrinks again while no refusal arrives (was 0.05 - a spike lingered ~10s on EVERY settle; now ~1s)
        BumpGap = 0.3,            -- refusals closer together than this count as one burst for the extra time
        Backoff = 0.12,           -- session 35: wait before resending after a refusal (the refused send is not counted; was 0.25)
        MaxRejects = 6,           -- refusals of one pickup before it is given up
    },
    UI = {
        Enabled = true,
        Library = "windui",        -- v104: "windui" = WindUI build (full parity, custom UI is the automatic fallback on any WindUI failure); "custom" = hand-built UI only
        ToggleKey = Enum.KeyCode.RightShift,
        StartVisible = true,
    },
    AntiAFK = {
        Enabled = true,
        Interval = 30,            -- seconds between watchdog nudges (5 or more)
        NudgeOnIdled = true,      -- reset immediately when Roblox warns about idling
        FallbackInput = true,     -- if VirtualUser is unavailable, tap a harmless key through VirtualInputManager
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
    manualcook = {cooked = 0, failed = 0, served = 0, scooped = 0, bussed = 0, status = "idle", last = ""},
    santaGift = {claimed = 0, failed = 0, status = "idle", last = "", angpao = 0},   -- v101: angpao = total ampao paid by opened gifts this run
    grocery = {bought = 0, spent = 0, failed = 0, status = "idle", last = ""},
    garbage = {thrown = 0, failed = 0, trucks = 0, status = "idle"},
    wash = {trips = 0, washed = 0, failed = 0, status = "idle", counterSeen = false}, -- session 26: counterSeen=true once MayorsPermit_DishesWashed has ever moved (watchdog/counting trust it only then)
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

-- Movement sync guard. After a teleport the server needs a moment to see the new position; a position-dependent call that
-- arrives earlier is refused with the notification "Movement is still syncing. Please try again." (a server message:
-- Remotes.Notification.Notify -> NotificationManager.show, verified on the live game). This closure
--   * counts those refusals so the senders (angpao, rain, gift) wait and resend WITHOUT using up a send
--   * keeps an adaptive extra settle time that grows with each refusal burst and decays while none arrive
--     (every settle wait of the script adds it, so it costs nothing while the server keeps up)
--   * removes the popup from the screen while "hide popups" is on
-- It adds no main-scope locals (the main chunk is close to Luau's 200 local limit).
stats.syncGuard = (function()
    local SG = CONFIG.SyncGuard
    local guard = {rejected = 0, hidden = 0, lastAt = 0, extra = 0, hidePopups = SG.HidePopups, byOwner = {}}
    local extraStamp, bumpAt = os.clock(), 0
    local conns = {}

    local function isSyncNotice(text)
        return type(text) == "string" and string.find(string.lower(text), "still syncing", 1, true) ~= nil
    end

    -- extra settle seconds owed right now
    function guard.Extra()
        local now = os.clock()
        guard.extra = math.max(0, guard.extra - (now - extraStamp) * SG.DecayPerSecond)
        extraStamp = now
        return guard.extra
    end

    -- true when a refusal arrived at or after the os.clock() value taken right before a send
    function guard.RejectedSince(clock)
        return guard.lastAt >= clock
    end

    local function onRejected()
        local now = os.clock()
        guard.rejected += 1
        guard.lastAt = now
        -- which feature held the movement lock when the server refused (OwnerProbe is set where the lock is defined)
        local owner = guard.OwnerProbe and guard.OwnerProbe() or "no lock holder"
        guard.byOwner[owner] = (guard.byOwner[owner] or 0) + 1
        if now - bumpAt >= SG.BumpGap then
            bumpAt = now
            guard.Extra()
            guard.extra = math.min(SG.MaxExtra, guard.extra + SG.ExtraPerReject)
        end
    end

    -- Last teleport-style jump (tp.at is functional: nav.SettleLeft waits on it). The session-8
    -- gap-bucket diagnostics that consumed this were write-only and are removed.
    guard.tp = {at = 0, owner = "none", dist = 0, count = 0}
    local TELEPORT_JUMP = 12 -- studs in one frame; walking and the 150 studs/s angpao steps stay far below this

    function guard.Destroy()
        for _, connection in ipairs(conns) do
            pcall(function()
                connection:Disconnect()
            end)
        end
        conns = {}
    end

    -- Session 10: always hook. A loader that flipped CONFIG.SyncGuard.Enabled to false used to leave the guard
    -- unhooked (no refusal counting, no adaptive wait, popup visible). Hide-popups/extra-wait still follow their own settings.
    if true then
        local lastPos
        local cachedChar, cachedRoot
        table.insert(conns, game:GetService("RunService").Heartbeat:Connect(function()
            local character = LocalPlayer.Character
            local root = cachedRoot
            if character ~= cachedChar or not root or root.Parent ~= character then
                cachedChar = character
                root = character and character:FindFirstChild("HumanoidRootPart") or nil
                cachedRoot = root
                lastPos = nil   -- no jump baseline across a refetch, same as the old no-root path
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
                -- NotificationManager.show sets the text before it parents the popup, so the text is readable here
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
    end
    return guard
end)()
-- timeouts: an unbounded WaitForChild here yielded the whole load forever if any instance was
-- missing (wrong place / game update renamed a remote); with a timeout the nil index errors
-- loudly instead of hanging silently. Present instances return instantly, so no cost in-game.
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

-- Every feature that moves the character takes a turn through this lock, so only one of them moves it at a time.
-- Turns go by priority, then first come first served. Session 24: a holder also STEPS ASIDE for a strictly
-- higher-priority waiter once its grace is up (stats.movementYield.shouldYield), so a live event takes the
-- character at once instead of waiting out a cook session or a wash hold. Session 30 ladder: -2 = the Ang Pao
-- Rain (drops despawn fast, collect instantly), -1 = the goblin fight, 0 = the MAP ANGPAO collector + gift rain
-- (session 30: collect every map angpao FIRST, before anything else normal - a wash hold even steps aside for
-- a waiting angpao collector and resumes right after), 1 = WASH, 2 = trident catches,
-- 3 = manual cooking/serving, unlisted owners = 4. On top of the ladder sits stats.eventLock (below): while
-- a rain or the goblin invasion is LIVE, only that event's own collector may take the lock at all.
local movementOwner = nil
local movementQueue = {}
local movementTicket = 0
local MOVEMENT_PRIORITY = {adminrain = -2, xmas = -1, angpao = 0, admingift = 0, wash = 1, trident = 2, manualcook = 3} -- session 30: map angpao above wash
local MOVEMENT_DEFAULT_TIMEOUT = 10
-- session 24 yield state lives on stats (no new top-level locals: the main chunk sits right at Luau's 200-local limit)
stats.movementYield = {
    heldAt = 0, -- when the current holder received the lock (the yield grace is measured from here)
    reacquireBlock = {}, -- owner -> time until which a holder that just yielded lets the urgent waiter go first
}

-- Session 25: HARD event lock. Priority queues alone were not exclusive enough: a feature that never queued
-- (or queued before any drop had landed) could keep the character while a rain was already falling, and the
-- goblin fight's old priority override (1) meant cook sessions never discarded for goblins at all. Now, while
-- a rain ATTRIBUTE is live (or goblin models exist) AND that feature is running, stats.eventLock.Blocks(owner)
-- names the event for every owner except the winning event's own collector: acquireMovement refuses them,
-- shouldYield fires with no grace, and long holders (wash, cook, carol, trident) poll it at their action
-- points. Precedence: Ang Pao Rain > goblin invasion > Gift Rain (only the top live event owns the character).
stats.eventLock = {
    rainOn = false, giftOn = false, xmasOn = false, -- set by each feature's Start/Stop (a turned-off feature blocks nobody)
    rainAttr = "GiftRainRunning", giftAttr = "SantaSleighRunning", goblinFolder = "ProtectXmasGoblins",
}
function stats.eventLock.State()
    local E = stats.eventLock
    local rain = E.rainOn and Workspace:GetAttribute(E.rainAttr) == true
    local goblin = false
    if E.xmasOn then
        -- cached 0.15s: State() is called per frame (Carol guard) and per movement-waiter slice;
        -- a 0.15s-old answer changes nothing (the Xmas loop itself scans the folder every 0.03s)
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
-- the live event blocking `owner`, or nil when `owner` may move the character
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

local function isNextInLine(waiter)
    local now = os.clock()
    for _, other in ipairs(movementQueue) do
        if other ~= waiter and other.expires > now then
            if other.priority < waiter.priority
                or (other.priority == waiter.priority and other.ticket < waiter.ticket) then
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
        task.wait(blockedUntil - os.clock()) -- just yielded to an urgent waiter: let it take the lock first
    end
    -- session 25: a live Ang Pao Rain / goblin invasion owns the character outright. Wait (inside this
    -- call's own timeout, in small slices so the event ending mid-wait still lets us in) instead of queuing:
    -- no other feature starts a movement trip while the event collector is working.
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
        expires = os.clock() + timeout + 1,  -- a waiter whose thread died can never block the line for long
    }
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

-- true while any owner other than exceptOwner is waiting for a turn
local function movementHasWaiters(exceptOwner)
    local now = os.clock()
    for _, waiter in ipairs(movementQueue) do
        if waiter.owner ~= exceptOwner and waiter.expires > now then
            return true
        end
    end
    return false
end

-- session 24: true while a feature with a strictly higher priority than `owner` waits for a turn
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

-- session 24: true while `owner` holds the lock past its grace and a waiter at or above the given priority
-- waits: the holder should release early (with a small backoff) so the urgent feature gets the character at
-- once. toPriority defaults to "strictly higher than mine"; a holder passes a lower number to protect what it
-- is doing (a half-cooked menu is only discarded for the rains and the goblin fight, not for an angpao batch).
function stats.movementYield.shouldYield(owner, toPriority)
    if movementOwner == owner and stats.eventLock.Blocks(owner) then
        return true -- session 25: a live rain/goblin invasion owns the character NOW (no grace, no queue needed)
    end
    if movementOwner ~= owner or os.clock() - stats.movementYield.heldAt < 1.5 then
        return false -- 1.5s grace: the holder's short current action finishes first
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

-- Used by the Workers tab to order the rarity dropdown (highest first) and as the whitelist of rarities the
-- game's normal worker roll can actually produce. Config-only rarities with zero roll weight are not offered;
-- discovery still adds any new name that is present here.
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
    -- Remember what the game actually uses, so the Workers tab can offer real rarities/roles even when WorkerConfig
    -- hides them in a table with another name.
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

----------------------------------------------------------------------
-- Reroller
----------------------------------------------------------------------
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

-- The worker events only wake the watcher early; the pool read decides what is true.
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

-- Watcher: every ticked Role is filled with a worker of the chosen rarity. While all ticked roles are on shift it
-- only watches. As soon as one is free it hires a worker of that rarity, and if the pool has none it rolls until
-- one shows up. Hires are done one per loop, so several free roles are filled from the same pool in turn.
local function rerollLoop(run)
    local R = CONFIG.Reroll
    local poolErrors, rollErrors, unchanged = 0, 0, 0
    local cycleRolls = 0
    local rolledFrom = nil     -- pool signature at the last successful roll
    local doneSignature = nil  -- pool already judged "goal reached" without a hire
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
            -- hiredRoles is usually {role = true}; compare without case so a config name like "Chef" still matches
            -- the game's own spelling. Array-style role lists are understood too.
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

----------------------------------------------------------------------
-- Wake bot
----------------------------------------------------------------------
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
    -- cached on stats: this runs inside several poll loops; refetch only when the
    -- character object changes or a cached part leaves the character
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
        task.wait(0.4) -- let the game's Equipped handler load the swing animation
        local nowEquipped = character:FindFirstChild(W.WeaponName)
        if nowEquipped and nowEquipped:IsA("Tool") then
            return nowEquipped
        end
    end
    return nil
end

-- Session 20: calm movement. The visible bounce had three causes:
--   (1) every trip ended with an instant jump back to where it started, so features working in turn made the character hop
--       A -> B -> A -> B all the time;
--   (2) spots 3 studs above a prompt / pickup made the character drop after every jump (ihaw even threw it back up after every
--       single cook, because its "am I at the spot" test compared against the hover position);
--   (3) the ang pao collector made one long round trip per ang pao (that part lives in the angpao collector).
-- This closure holds (1) and (2). CONFIG.Calm.Enabled = false restores the old behaviour. No main-scope locals.
stats.calm = (function()
    local calm = {pending = false, home = nil, leftAt = nil, root = nil, at = 0, lastRelease = 0,
        deferred = 0, returned = 0, dropped = 0, landed = 0, hovered = 0, watching = false}

    local function put(root, cf)
        root.CFrame = cf
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end

    -- jumps home when the character is still where the last trip left it; true when it did. force = skip the idle delay
    function calm.Flush(force)
        if not calm.pending then
            return false
        end
        local C = CONFIG.Calm
        local _, _, root = getCharacterParts()
        if not (root and root == calm.root and root.Parent and calm.home and calm.leftAt) then
            calm.pending = false -- respawned: nothing to restore
            return false
        end
        if (root.Position - calm.leftAt).Magnitude > C.ChainRadius then
            calm.pending = false -- moved by hand since the last trip: it stays where the player put it
            calm.dropped += 1
            return false
        end
        if not acquireMovement("calm", 1.5) then
            return false -- a feature is busy; the watcher tries again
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
            task.wait(CONFIG.Kitchen.SettleTime + stats.syncGuard.Extra()) -- let the server see the jump before another feature acts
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
                    calm.at = os.clock() -- a feature has the character: the idle time counts from when it is done
                elseif os.clock() - calm.at >= CONFIG.Calm.ReturnDelay then
                    pcall(calm.Flush)
                end
            end
            calm.watching = false
        end)
    end

    -- Replaces "root.CFrame = origin" at the end of a trip. The character stays where the trip left it; the jump home happens
    -- once no feature has used the character for CONFIG.Calm.ReturnDelay seconds. A trip that starts in between begins from
    -- where the character stands, so a whole chain of trips ends with ONE jump home.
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
            calm.pending = false -- already home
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

    -- where to stand for a spot `goal` (usually 3 studs above a prompt / pickup): the floor under it, so the character does not
    -- drop after the jump. `anchor`/`reach` keep the landing spot inside the reach of whatever is being used; goal otherwise.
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
    return woke
end

local function nearestSleeper(fromPos)
    local now = os.clock()
    local best, bestDist
    for model in pairs(knownWorkers) do
        if not model:IsDescendantOf(Workspace) then
            knownWorkers[model] = nil   -- pruned here (free: already iterating) instead of by periodic rescans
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
    -- no periodic rescan: Start() seeds the registry with scanWorkers(), DescendantAdded maintains
    -- it, and nearestSleeper prunes models that left the workspace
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

----------------------------------------------------------------------
-- Angpao collector
-- The game's own Heartbeat loop fires CollectAngpao(id) when the character is within the
-- pickup radius (6 studs) of an angpao, so this only moves the character next to each one.
----------------------------------------------------------------------
local angpaoRunning = false
local angpaoLoopAlive = false

-- Why it works in short turns (verified from ChristmasShopController and ChristmasShopConfig.Angpao):
--   the server counts a pickup only inside PickupRadius + ServerPickupSlack (6 + 6 studs) of ITS copy of the character
--   position. The game's own loop sends CollectAngpao(id) on the first frame inside 6 studs, before the jump has reached
--   the server, so that send is refused and the retry follows 0.4s later (about 1s per angpao).
-- So this collector:
--   * takes a turn through the shared movement lock ahead of the kitchen work (priority 0: only the
--     Ang Pao Rain and the goblin fight outrank it; holders step aside / pause for it)
--   * inside a turn jumps onto one angpao, lets the position sync, sends CollectAngpao(id) itself, then moves on
--   * ends the turn when nothing is left, the time cap is hit, or an event-critical feature is waiting, and puts
--     the character back exactly where it was, so every other feature still finds it where it left it
-- v139 correction (far-collect disproven): two live tests credited from 212/300 studs, but both
-- ran while this script's own teleport collector was sweeping spawns in the same measurement
-- window (console seq53-59) - it grabbed those targets legitimately. Clean isolated retests
-- (collector stopped, stationary, at-plot and off-plot, sends at +1/+6/+16/+36s after a jump)
-- all refuse: the 12-stud server check above is real. Do not retry far-collect without stopping
-- this collector first.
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

    -- Session 20: far ang pao are fetched in batches instead of one long round trip each (CONFIG.Calm.Angpao*). Close ones go
    -- right away. ready() says whether a turn is worth taking now; flushNext = true means the turn may go to far ang pao too.
    -- Session 30: batching retired by user directive - collect ALL map angpaos first, immediately (see ready()).
    local seen = setmetatable({}, {__mode = "k"})
    local flushNext = false

    local function ready(fromPos)
        local A, C = CONFIG.Angpao, CONFIG.Calm
        flushNext = false
        if not (C and C.Enabled) or (C.AngpaoBatch or 0) <= 0 then
            flushNext = true -- old behaviour: every ang pao, nearest first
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
        -- session 30: EVERY map angpao is collected first, immediately - no batch waiting, no near/far split.
        -- flushNext=true so the turn sweeps all of them in one go. Live rains/goblins still preempt via the
        -- hard event lock (acquireMovement refuses this owner while they are live) and the session loop's
        -- Blocks check below.
        flushNext = true
        return (near + far) > 0
    end

    -- how long the server needs to see a new position: the configured pause, raised when the ping is high
    local function settleTime()
        local A = CONFIG.Angpao
        local ok, ping = pcall(function()
            return LocalPlayer:GetNetworkPing()
        end)
        if ok and type(ping) == "number" and ping == ping then
            return math.clamp(ping * 1.25 + 0.05, A.SettleTime, A.MaxSettleTime) + stats.syncGuard.Extra() -- session 33: was ping*2 (0.45s at 200ms ping); rejection-retry below covers the occasional early send
        end
        return A.SettleTime + stats.syncGuard.Extra()
    end

    -- false when the character is gone or the collector was stopped on the way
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

    -- true once the server has consumed the angpao
    local function pickup(root, target, hopSpeed)
        local A = CONFIG.Angpao
        local id = tonumber(target.Name:match("(%d+)$"))
        if not moveTo(root, stats.calm.Land(target.Position + A.StandOffset, root.Parent, target.Position, 8), hopSpeed) then
            return false
        end
        local remote = (A.SendCollect and id) and getCollectRemote() or nil
        -- session 35: SUPER FAST path - no fixed settle wait. Send at once and resend every ConfirmTimeout
        -- (0.15s) until consumed; if the server copy hasn't synced yet it refuses ("still syncing") and the
        -- rejection branch backs off 0.12s and resends uncounted. Latency becomes one replication round-trip
        -- instead of a blind ~0.3s settle followed by a single send.
        task.wait(0.05)
        local clusterIds = {}
        if remote then
            local folder = Workspace:FindFirstChild(A.FolderName)
            if folder then
                for _, child in ipairs(folder:GetChildren()) do
                    if child ~= target and child:IsA("BasePart") and alive(child) then
                        local cid = tonumber(child.Name:match("(%d+)$"))
                        if cid and (child.Position - root.Position).Magnitude <= 11 then
                            clusterIds[#clusterIds + 1] = cid -- session 35: neighbours in pickup reach are collected in the same hop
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
                -- "Movement is still syncing": the server has not caught up with the jump yet. Wait it out and resend; this send is not counted.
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

    -- one collecting turn; the caller holds the movement lock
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
            if collected + failed > 0 and (os.clock() - startedAt >= limit or stats.movementYield.hasUrgentWaiters("angpao") or stats.eventLock.Blocks("angpao")) then
                break -- session 30: a live rain/goblin fight ends an angpao turn at once (hard lock); wash/kitchen/cook/trident wait their turn behind the collector
            end
            local _, _, nowRoot = getCharacterParts()
            if nowRoot ~= root then
                return collected, failed  -- respawned: the new character is somewhere else, nothing to restore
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
                    task.wait(0.05) -- session 35: was 0.2
                end
            else
                task.wait(0.05) -- session 35: was 0.2 (retry latency after a lost movement queue)
            end
        end
        angpaoLoopAlive = false
        stats.angpao.status = "stopped"
        log("Angpao collector stopped. collected=" .. stats.angpao.collected .. " skipped=" .. stats.angpao.skipped)
    end
end

----------------------------------------------------------------------
-- Trident auto-catch (runaways)
-- Verified from ThrowWeapon: the throw starts at Handle.Position and aims at Mouse.Hit. The game then
-- locks onto the runaway (a ClientNPCs model with IsRunaway == true) nearest to the aim line within
-- 60 studs and 8 degrees, homes the projectile onto it and fires HitRunawayEvent itself on impact.
-- So this only has to aim the real throw: Mouse.Hit is spoofed for the game's scripts, and only
-- while a throw is being released.
-- Swing mode, verified from MeleeWeapon: Tool.Activated -> RunawaySwing(weapon, guid), and the animation's "Hit" marker
-- sends HitRunawayEvent(name, "melee", weapon, guid) for every ClientNPCs model with IsRunaway == true inside an 8x6x10 box
-- centred 4 studs ahead of the character. Runaways move at NPCRoute.Speed (16 studs/s), so in swing mode the character is
-- placed just behind the runaway, facing its run direction, and re-placed every SwingTick while tool:Activate() repeats.
-- Flow per runaway (throw mode): go to ONE throw spot (WaitPosition, or an open roofless spot with a clear line of
-- sight), let the position sync, then keep throwing without moving again while the runaway is in range.
----------------------------------------------------------------------
local tridentRunning = false
local tridentSkip = {}
local runawaySamples = {}

local OPEN_RAY = 15          -- studs checked in each of 8 horizontal directions when scoring a spot
local ROOF_RAY = 40          -- studs checked straight up; a hit means the spot is indoors / under a roof
local ROOF_PENALTY = 60
local REPOSITION_GAP = 1.5   -- minimum seconds between automatic repositions
local SETTLE_MAX_SPEED = 1   -- studs/second the character must be below before throwing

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
            instant = Vector3.zero -- a position jump, not real movement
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

-- Only REAL tools count here: a Weapon Preview clone (attribute WP_Preview) exists on this client only, so it can never be the
-- weapon that catches, even when a real tool carries the same name.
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
        -- a tool that is being moved (unequip/equip in flight, a preview being swapped) is briefly in neither place: look again
        -- for a moment before reporting it missing, because "missing" stops the whole runaway catcher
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
        task.wait(0.5) -- let the game's Equipped handler load the throw animation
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

-- Scores 16 spots on a ring around the runaway: needs a clear line to it, prefers wide open ground with no roof.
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
            score -= (pos - fromPos).Magnitude * 0.05 -- tie-breaker: slightly prefer the closer spot
            if not bestScore or score > bestScore then
                best, bestScore = pos, score
            end
        end
    end
    return best or fallback
end

-- Waits until the server can have seen the new position: fixed delay plus the character being at rest.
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

----------------------------------------------------------------------
-- Runaway weapon toolkit (one local table keeps the top-level local budget safe):
--   RW.info        which role(s) a weapon can play and in which form; read from the game's own weapon configs
--   RW.ensureForm  switches a dual-form weapon (LightningFork, SailorSpatula) with the in-game inspect key (Y)
--   RW.sight/pickSpot  line-of-sight along the throw path, and a throwing spot that has a clear path
--   RW.plan/catchAuto  picks swing or throw per runaway from the weapons that are actually owned
--   RW.held/roleOf/lockBroken  Auto follows the weapon in the hand: its CURRENT form decides swing or throw, nothing is switched
----------------------------------------------------------------------
local RW = {INSPECT_TIMEOUT = 9, GROUND_RAY = 40}

function RW.config(moduleName)
    local ok, cfg = pcall(function()
        return require(ReplicatedStorage.Modules[moduleName])
    end)
    return ok and type(cfg) == "table" and cfg or {}
end

-- swingForm / throwForm: the value Tool attribute "Transformed" must have for that role (nil = no requirement).
-- LightningFork swings normally and throws once transformed; SailorSpatula throws normally and swings once transformed.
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
    -- consumables (Bread) and the candy guns (tool CandyGun, config keyed by gun form) use paths this feature does not cover
    if thrown and not thrown.consumable and not thrown.gunForm then
        info.canThrow = true
        if thrown.throwWhenTransformed then
            info.throwForm = true
        elseif thrown.meleeWhenTransformed then
            info.throwForm = false
        end
    end
    info.dual = info.swingForm ~= nil or info.throwForm ~= nil
    return info
end

function RW.handleOf(tool, root)
    return tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart", true) or root
end

-- Presses the game's inspect key (Y) the way a player would, so the game's own bound action runs.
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

-- Brings a dual-form weapon into the form the wanted role needs. The server sets Tool attribute "Transformed"
-- after the inspect animation; this waits for it and tries a second inspect once if the first did not change it.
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
    -- Session 12, measured live on a LightningFork: the inspect key always ENDS in the transformed (throw) form after
    -- about 5.4s, even when it already was transformed, so it can never lead back to the swing form. Unequipping the
    -- tool resets Transformed to false at once, so the swing form is reached by re-equipping. The inspect-key loop below
    -- stays as the fallback (and is the only way TO the transformed form).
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
                    task.wait(0.4) -- let the game's Equipped handler load the swing animation again
                    return true
                end
                task.wait(0.05)
            end
        end
    end
    for _ = 1, 2 do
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
    end
    return false, "the weapon did not change form"
end

-- Raycast filter that matches what stops the game's projectile: the thrower, the target and other runaways do not
-- block it; map geometry and customers/workers do.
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

-- Session 21: where the projectile really starts. The game spawns it at Handle.Position the moment the throw animation releases
-- (about 0.37s after Activate), NOT where the handle idles. Measured live on FinalTrident: root-local (1.39, -0.47, -3.05), identical
-- over two throws, while the idle handle sat at (1.0, +0.5, -1.8). The release offset is learned per weapon from the first real
-- projectile (aimState.releaseLocal); until then this measured value is the default with a vertical margin.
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

-- The origins for a root standing at pos and facing the target (flat).
function RW.throwOriginsAt(pos, targetPos, weaponName)
    local flat = Vector3.new(targetPos.X - pos.X, 0, targetPos.Z - pos.Z)
    local cf = flat.Magnitude > 0.1 and CFrame.lookAt(pos, pos + flat) or CFrame.new(pos)
    return RW.throwOrigins(cf, weaponName)
end

-- "clear": every checked line reaches the runaway; "npc": only a customer/worker is in the way; "wall": map geometry is in the way.
-- fromPos is one origin or a list of them. Every origin must see the target point, the aim point and (optional) the predicted point:
-- the projectile flies the aim line, so one open line is not enough. Invisible CanQuery parts (plant spots, prompt parts) block it too.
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

-- Looks for a spot around the runaway that has ground under it, free space around it and a clear path to the runaway
-- (and to where it is heading). Returns the standing position, or nil when nothing around it qualifies.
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
    local reach = math.min(T.ThrowRange, 58) -- the game only locks onto runaways within 60 studs

    local previousTool = findHeldTool(character)
    local tool = equipToolByName(character, humanoid, weaponName)
    if not tool then
        log("Trident: " .. weaponName .. " is not in the Character or Backpack")
        return "notool"
    end
    local handle = RW.handleOf(tool, hrp)
    local formOk, formErr = RW.ensureForm(tool, info.throwForm)
    if not formOk then
        log("Throw: " .. weaponName .. " could not switch to its throwing form (" .. tostring(formErr) .. ")")
        if previousTool and previousTool ~= tool and previousTool.Parent and humanoid.Parent then
            humanoid:EquipTool(previousTool)
        end
        return "badform"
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

    -- Session 21: follows the projectile of each throw. Its spawn point teaches the real release origin (per weapon) and a projectile
    -- that ends far short of the runaway while the runaway is still alive means something solid was in the way.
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
                return -- another player's projectile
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
                -- how far the runaway was from where the projectile ended: a hit ends AT the runaway, an obstacle ends away from it
                local targetPart = getModelRoot(model)
                record.gap = targetPart and (targetPart.Position - record.last).Magnitude or 0
                record.ended = true
            end)
        end)
    end

    -- Moves to a spot with a clear path to the runaway. A saved WaitPosition is only the first stop.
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
            caught = threwAny -- inferred: the runaway vanished after our throw
            break
        end
        if stats.eventLock.Blocks("trident") then
            outcome = "yielded" -- session 25: a live rain/goblin invasion owns the character
            break
        end
        if RW.lockBroken() then
            outcome = "retarget" -- Auto follows the held weapon: it was swapped or changed form, so plan again with what is held now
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
            tool = equipToolByName(character, humanoid, weaponName)
            if not tool then
                if shotConn then
                    shotConn:Disconnect()
                end
                return "notool"
            end
            handle = RW.handleOf(tool, currentRoot)
            if not RW.ensureForm(tool, info.throwForm) then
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

        -- session 21: face the runaway so the learned release origin (root-local) matches where the projectile really starts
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
        -- a customer in the way gets two repositions to find a cleaner line, then the throw goes ahead anyway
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
        if os.clock() - spamStart > T.MaxSpamSeconds then
            addTrace("MaxSpamSeconds reached")
            break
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
            -- session 21: the projectile ended well short of the runaway, which is still there: something solid was in the way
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
    if T.RestorePreviousTool and humanoid.Parent then
        if previousTool and previousTool ~= tool and previousTool.Parent then
            humanoid:EquipTool(previousTool)
        elseif not previousTool then
            humanoid:UnequipTools()
        end
    end
    return caught and "caught" or outcome or "failed"
end

-- Which owned tools fit which mode (the game's own configs decide, nothing is hardcoded here).
local function loadWeaponConfig(moduleName)
    local ok, cfg = pcall(function()
        return require(ReplicatedStorage.Modules[moduleName])
    end)
    return ok and type(cfg) == "table" and cfg or {}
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

-- Swing mode: stands just behind the runaway, facing its run direction, and keeps swinging until it is caught.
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
    local previousTool = findHeldTool(character)
    local tool = equipToolByName(character, humanoid, weaponName)
    if not tool then
        log("Swing: " .. weaponName .. " is not in the Character or Backpack")
        return "notool"
    end
    local formOk, formErr = RW.ensureForm(tool, info.swingForm)
    if not formOk then
        log("Swing: " .. weaponName .. " could not switch to its swinging form (" .. tostring(formErr) .. ")")
        if previousTool and previousTool ~= tool and previousTool.Parent and humanoid.Parent then
            humanoid:EquipTool(previousTool)
        end
        return "badform"
    end

    local origin = hrp.CFrame
    local startedAt = os.clock()
    local swungAny, caught, positioned = false, false, false
    local retarget = false
    local nextSwing = 0
    local lookDir = nil
    local function addTrace(text)
        local trace = stats.trident.trace
        trace[#trace + 1] = string.format("[%.1f] %s", os.clock() - startedAt, text)
        if #trace > 24 then
            table.remove(trace, 1)
        end
    end

    while tridentRunning do
        if not runawayAlive(model) then
            caught = swungAny -- inferred: the runaway vanished after our swing
            break
        end
        if stats.eventLock.Blocks("trident") then
            retarget = true -- session 25: a live rain/goblin invasion owns the character; don't fight it frame-by-frame for the runaway (retarget = replan next pass, no failure counted)
            break
        end
        if RW.lockBroken() then
            retarget = true -- the held weapon was swapped or changed form: plan again with what is held now
            break
        end
        local _, _, root = getCharacterParts()
        local part = getModelRoot(model)
        if not root or not part then
            break
        end
        local now = os.clock()
        if now - startedAt > T.SwingMaxSeconds then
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
        local flat = Vector3.new(velocity.X, 0, velocity.Z)
        if flat.Magnitude > 1 then
            lookDir = flat.Unit
        elseif not lookDir then
            local toward = Vector3.new(part.Position.X - root.Position.X, 0, part.Position.Z - root.Position.Z)
            lookDir = toward.Magnitude > 0.1 and toward.Unit or root.CFrame.LookVector
        end
        local standPos = part.Position - lookDir * T.SwingStandBehind
        root.CFrame = CFrame.lookAt(standPos, standPos + lookDir)
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero

        if not positioned then
            positioned = true
            addTrace("moved behind the runaway")
            task.wait(T.SwingSettle)
        elseif now >= nextSwing then
            nextSwing = now + T.SwingGap
            swungAny = true
            stats.trident.swings += 1
            tool:Activate()
            addTrace(string.format("swing: dist=%.1f alive=%s", (part.Position - root.Position).Magnitude, tostring(runawayAlive(model))))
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
    if T.RestorePreviousTool and humanoid.Parent then
        if previousTool and previousTool ~= tool and previousTool.Parent then
            humanoid:EquipTool(previousTool)
        elseif not previousTool then
            humanoid:UnequipTools()
        end
    end
    return caught and "caught" or (retarget and "retarget") or "failed"
end

-- Auto mode: looks at the weapons that are really in the Character/Backpack and picks one throw weapon and one swing
-- weapon. A dual-form weapon is offered for the role its CURRENT form fits first (no 5 second inspect needed), and for the
-- other role only as a last resort. The weapons chosen in the UI/config are preferred when they are owned.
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
    return {throw = pick(throwList, T.WeaponName), swing = pick(swingList, T.SwingWeaponName)}
end

-- Auto follows the weapon in the hand. The role of a tool in its CURRENT form: a dual-form weapon swings in one form and
-- throws in the other (LightningFork swings normally and throws once transformed, SailorSpatula the other way round), so
-- changing the form in the hand changes the role. Returns "throw", "swing" or nil (no catching role in this form), plus the info.
function RW.roleOf(tool)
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

-- A Weapon Preview tool (Weapon_Preview script, attribute WP_Preview) exists only on this client: the server never has it and the
-- preview guard drops its remote calls, so it can never catch a runaway by itself. Auto therefore MIRRORS it: the preview in the hand
-- decides the role (swing or throw, from the game's own weapon configs and its current form) and a real owned weapon of that role
-- (RW.standIn) does the actual catching; RestorePreviousTool brings the preview back afterwards. Previews are never planned as owned.
function RW.isPreview(tool)
    return tool ~= nil and tool:GetAttribute("WP_Preview") == true
end

-- The tool in the character's hand and the role its current form gives it: {tool, name, role, transformed}, or nil and a reason.
-- While the weapon is changing form (Inspecting) there is no answer yet, so nothing starts mid-transformation.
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
    return {tool = tool, name = tool.Name, role = role, transformed = tool:GetAttribute("Transformed") == true, preview = RW.isPreview(tool) or nil}
end

-- True while an Auto attempt runs on a held weapon (RW.lock) and that weapon was swapped out, started changing form or got
-- another role: the attempt stops and Auto plans again with what is in the hand now (it never re-equips the old weapon).
function RW.lockBroken()
    local lock = RW.lock
    if not lock then
        return false
    end
    if lock.preview then
        -- the preview was swapped for a real stand-in on purpose (and a preview's own form can reset when it is unequipped), so its
        -- role is not re-checked; it only breaks when the preview is gone or the player takes some other weapon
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

-- The REAL owned weapon (never a preview) that does the catching for a role, closest to the weapon it stands in for: the same
-- weapon first, a weapon already in the right form next (no inspect wait), for swings the FallbackWeaponName (Pan), for throws the
-- flight speed closest to the mirrored weapon. Returns nil when no owned weapon can play that role.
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

-- Which real weapon and role mirror a preview that is held: a throw preview throws when the throw hook works and an owned throw
-- weapon exists, everything else swings (an owned swing weapon, else the FallbackWeaponName).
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

-- Follows the weapon in the hand (AutoUseHeld): swing form swings, throw form throws, nothing is switched or re-equipped.
-- A Weapon Preview in the hand (client-only, any weapon in the game) is mirrored: its role picks a real owned stand-in that catches.
-- Nothing usable in hand (no tool, or a tool that cannot catch): FallbackWeaponName (Pan) is equipped and swung, unless AutoFallbackOwned is on.
-- Otherwise throws when a throw weapon is owned and the throw hook works; falls back to swinging when the throw cannot be done
-- (no clear spot, gave up, hook missing) or no throw weapon is owned.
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
                result = catchRunaway(model, held.name)
            else
                result = swingAtRunaway(model, held.name)
            end
            RW.lock = nil
            return result
        end
        if kind == "inspecting" then
            stats.trident.status = "Auto: " .. why
            return "nohold" -- the weapon in hand is changing form: wait for it, the next pass plans again
        end
        if not T.AutoFallbackOwned and kind ~= "preview" then
            return swingAtRunaway(model, T.FallbackWeaponName or T.SwingWeaponName)
        end
    end
    local plan = RW.plan()
    if not plan.throw and not plan.swing then
        return "notool"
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
            return true -- "all" (and any unknown value) keeps the original behaviour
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
            return false -- cannot tell which karinderya it belongs to: skip it in a limited scope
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
                heldReady = false -- the weapon in hand is changing form: do not take the movement lock yet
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
                -- Auto follows the held weapon: it was swapped or changed form during the attempt (or none is held); no failure counted, the next pass plans again. "yielded" (session 25) = a live rain/goblin invasion took the character.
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

----------------------------------------------------------------------
-- Auto kitchen
-- Assign: the front customer is seated through AssignNPC straight from wherever the character is.
-- Cooking starts by itself; StoveCookingStarted reports the exact cooking time, which is what lets the
-- delivery loop wait for dishes that are about to finish and collect them in ONE trip instead of one per dish.
-- Delivery: finished dishes are Cooked_* models on the numbered Serve slots, each with a GetFood prompt.
-- Everything is carried at once, then every enabled Serve prompt (one per held dish) is visited.
-- Prompts only work within their MaxActivationDistance, so each stop teleports next to its prompts.
-- Dishes that are not on a numbered slot (for example Serve.13) are not part of this flow and are ignored.
----------------------------------------------------------------------
local kitchenRunning = false -- true while assign or serve runs (kept in sync by syncKitchenState)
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

-- Keeps a live set of every ProximityPrompt in the player's own plot, so serving never rescans the whole plot.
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

-- Session 17: where to stand while collecting dishes from the counter, and the "go home" recovery for the server's
-- "Movement is still syncing" refusal (Serve only). No new main-scope locals: everything lives on stats.kitchenNav.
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

    -- distance from the floor to the HumanoidRootPart centre while standing
    local function rootHeight(character)
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if humanoid and root then
            return humanoid.HipHeight + root.Size.Y / 2
        end
        return 3
    end

    -- standing spot on solid floor 1..7 studs below `levelY` around (x, z), with room for the body; nil when there is none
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

    -- CFrame to stand at for a stop of dish pickups, or nil (= use the old hover position). Serve stops are not touched.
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
                        -- most prompts in reach first, then the kitchen side of the counter, then the closest ring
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

    -- the plot's spawn point (where a respawned character stands); nil when the plot has none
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

    -- Session 19: stops without a floor spot used to put the character StandOffset (3 studs) above the prompt, so it dropped
    -- onto the floor while the server was still syncing the jump (the visible bounce). This finds the surface below that
    -- point and returns the position the character would have landed on; nil keeps the old hover.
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

    -- true while the character stands on something (not falling, jumping or flying)
    function nav.Grounded(character)
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid then
            return false
        end
        local state = humanoid:GetState()
        return state ~= Enum.HumanoidStateType.Freefall and state ~= Enum.HumanoidStateType.Jumping
            and state ~= Enum.HumanoidStateType.Flying and state ~= Enum.HumanoidStateType.Dead
    end

    -- seconds the server still needs after the last jump (ours, or any feature's as seen by the sync guard); <= 0 when settled
    function nav.SettleLeft()
        local tp = stats.syncGuard.tp
        local last = math.max(nav.lastMove, tp and tp.at or 0)
        return nav.Settle() - (os.clock() - last)
    end

    -- pause after a jump: ping based (like the angpao collector) plus the guard's adaptive extra time
    function nav.Settle()
        local K = CONFIG.Kitchen
        local base = K.SettleTime
        local ok, ping = pcall(function()
            return LocalPlayer:GetNetworkPing()
        end)
        if ok and type(ping) == "number" and ping == ping then
            base = math.clamp(ping * 1.25 + 0.05, K.SettleTime, math.max(K.SettleTime, K.MaxSettleTime or 0.8)) -- session 33: was ping*2
        end
        return base + stats.syncGuard.Extra()
    end

    -- true when the server refused something sent at/after `sentAt` with "Movement is still syncing"; false as soon as every
    -- fired prompt took effect, or when the answer window (about one round trip) ran out without a refusal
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

-- Counts carried dishes and reports an item that stops the game from letting us pick up food.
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

-- Groups prompts into stops: the nearest prompt anchors a stop and every prompt within PromptReach of it
-- is fired from there. Stops are ordered by nearest neighbour starting from the character.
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
        -- dish pickups: stand on the floor next to the counter; everything else (and any failure to find floor): old hover position
        local standCF = nav.StandFor(stop, character)
        -- no floor spot beside the counter (and every table stop): stand where the 3-stud hover would land instead of dropping onto it
        local landPos = (not standCF) and nav.LandFor(stop.position, character) or nil
        local function goToStop(target)
            if standCF then
                nav.Place(target, standCF)
            else
                placeKeepingRotation(target, landPos or stop.position)
                nav.lastMove = os.clock()
            end
        end
        -- true when `rootNow` is already within reach of every still-enabled prompt of this stop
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
        -- fires every enabled prompt of the stop that is in reach; returns os.clock() before the first send and what was sent
        local function fireAll(rootNow)
            local sentAt, fired = nil, {}
            for _, prompt in ipairs(stop.prompts) do
                local pos = promptPosition(prompt)
                -- the server only accepts a trigger inside the prompt's activation distance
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
        -- Session 19: already standing in reach of the whole stop (the same table twice, a failed first attempt, two tables side by
        -- side): do not jump again. Every jump restarts the server's sync window and shows up as a bounce.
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
            -- "Movement is still syncing": first wait and resend where we stand (no jump); only when that is refused as well
            -- go to the plot spawn, come back to this stop and resend what is still enabled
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
                    break -- everything at this stop took effect meanwhile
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

-- Decides whether to go collect now. Returns true to go, or false plus how long to wait.
-- Waits for stoves that will finish within BatchWindow, but never so long that the oldest finished dish
-- would exceed MaxDishWait.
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

    -- 1) pick up every finished dish in one visit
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

    -- 2) serve: one enabled Serve prompt exists per held dish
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

    -- Session 19: a Serve prompt that is still enabled after every pass cannot be served right now (wrong dish, customer not
    -- ready, ...). Leave it alone for a few seconds so the trip loop does not jump to the same table again and again.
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
            -- manual mode: the manual cook loop scoops and serves by itself; staff serve trips are disregarded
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
        return missing -- unknown recipe: let the server decide
    end
    for _, name in ipairs(required) do
        local stock = bag:FindFirstChild(name)
        if not stock or stock.Value <= 0 then
            missing[#missing + 1] = tostring(name)
        end
    end
    return missing
end

-- Sends one assignment and waits for the server's answer to that exact request.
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
    -- manual-mode meals: every part must be on display before seating, otherwise
    -- the server refuses with a visible "No X on display" notice (checked first below)
    local MANUAL_MEAL_NEEDS = {
        LugawPlain = {"Lugaw"},
        LugawGoto = {"Lugaw", "LagaGoto", "LagaItlog"},
        HotSilog = {"Sinangag", "PritongItlog", "SilogHotdog", "Kanin"},
        BacSilog = {"Sinangag", "PritongItlog", "SilogBacon", "Kanin"},
        BangSilog = {"Sinangag", "PritongItlog", "SilogBangus", "Kanin"},
        HungSilog = {"Sinangag", "PritongItlog", "SilogHungarian", "Kanin"},
        PorkSilog = {"Sinangag", "PritongItlog", "SilogPorkchop", "Kanin"},
    }
    local rejectRemote = CounterRemotes:FindFirstChild("RejectNPC") -- v113: NPC filter reject remote (resolved once per assign run)
    local function filterRejects(front) -- v113: true when filter active (AssignAll off) and this template is unchecked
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
                -- keep the reason shown by the previous attempt
            elseif CONFIG.AssignFilter.AssignAll ~= true and CONFIG.AssignFilter.SelectedOnly ~= true then
                setAssignStatus("assign disabled (enable Assign all or Assign selected only)") -- v130: both modes off -> assign no NPCs
            elseif filterRejects(front) then
                local okR, msgR = requestReject(run, front) -- v113: unchecked template -> turn away instead of seating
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
                            counterDirty = true -- the next customer may already be waiting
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
        counterDirty = true -- a seat may have been freed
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

----------------------------------------------------------------------
-- Auto softdrinks
-- SoftdrinkOrdersUpdated carries only the owner's own pending orders ({[npcId] = flavor}), unlike AdditionalOrder
-- and NPCDrink, which also fire for other players' customers. One GiveSoftdrink call serves one customer and takes
-- one drink from Ingredients[flavor], so one call goes out per pending order, and the next one waits for the order
-- list to update. A Give for a flavor nobody ordered can hang, so calls only go out for flavors in the latest
-- list, each in its own thread that is abandoned after ReplyTimeout. No movement is involved.
----------------------------------------------------------------------
local softdrinkRunning = false
local softdrinkRun = 0
local softdrinkConns = {}
local softOrders = {}      -- npcId -> flavor, replaced by every SoftdrinkOrdersUpdated
local softOrdersAt = 0     -- os.clock() of the last order list update
local softState = {}       -- flavor -> {call, sentAt, nextTry, failures}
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
    -- a full tray makes the server refuse with a visible "tray full" notice: wait instead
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
        state.nextTry = os.clock() + 10
        return
    end
    -- never fetch a cup while a food plate is out: with both in hand the game
    -- disables both the Serve and the GiveSoftdrink table prompts (deadlock)
    if characterNow then
        for _, child in ipairs(characterNow:GetChildren()) do
            if child:IsA("Accessory") and child:GetAttribute("IsFood") then
                state.nextTry = os.clock() + 2
                return
            end
            if child:IsA("Tool") and child.Name == "Pan" then
                -- mid-cook: fetching now piles cups onto the tray while the
                -- cook session holds the movement lock and the hands
                state.nextTry = os.clock() + 2
                return
            end
        end
    end
    -- mid-scoop/serve the plate may land a beat after this invoke returns,
    -- recreating the food+cup deadlock (both prompt sets disable): let the
    -- serving turn finish first
    local mcStatus = stats.manualcook.status or ""
    if string.find(mcStatus, "scooping") or string.find(mcStatus, "serving") then
        state.nextTry = os.clock() + 0.5
        return
    elseif string.find(mcStatus, "cooking") then
        -- a cup landing mid-cook (kanin cooks equip no Pan, so the guard above
        -- misses them) sits in hand for the whole session: fetch after instead
        state.nextTry = os.clock() + 2
        return
    end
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
        -- an order seeded from the chiller menu has no npcId and no update will remove it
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
        for flavor in pairs(counts) do
            local state = softState[flavor]
            if not state then
                state = {call = nil, sentAt = 0, nextTry = 0, failures = 0}
                softState[flavor] = state
            end
            if state.call and now - state.sentAt >= S.ReplyTimeout then
                state.call = nil -- abandoned; a late answer is counted but no longer touches the state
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
                elseif now >= state.nextTry and (softOrdersAt > state.sentAt or now - state.sentAt >= 1) then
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

-- Orders that were already open when the feature started: the game's own chiller menu shows a Give button for
-- every flavor in the latest order list, so it is read once as a seed (count unknown, so one call per flavor).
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

----------------------------------------------------------------------
-- API
----------------------------------------------------------------------
local api = {Config = CONFIG, Stats = stats, AntiAFK = {}, Reroll = {}, WakeBot = {}, Angpao = {}, Trident = {}, Kitchen = {}, Assign = {}, Serve = {}, Softdrink = {}, Ihaw = {}, ManualCook = {}, Grocery = {}, Garbage = {}, Wash = {}, Carol = {}}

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

----------------------------------------------------------------------
-- Anti-AFK: never let the client be dropped for being idle.
-- Roblox disconnects a client after ~20 minutes with no input. Idled fires just before
-- that and a VirtualUser click resets the idle timer; a watchdog also nudges on a timer,
-- so a game that never fires Idled (or fires it too late) still cannot drop the session.
-- This keeps running through Stop All on purpose; only Destroy / reloading the script stops it.
----------------------------------------------------------------------
-- State lives on the api table (no extra top-level locals: this script is right at the
-- 200-local register limit, and adding locals breaks any wrapper that compiles it).
function api.AntiAFK.Nudge(tag)
    -- two independent reset paths: a VirtualUser click (the classic anti-idle) and a real
    -- VirtualInputManager key tap. Either one alone is enough; doing both covers executors
    -- where one of the two is blocked or silently ignored.
    -- v144 MOBILE FIX (user report: on mobile the joystick sometimes disappears, movement dies,
    -- touch buttons like inspect vanish): CaptureController + synthetic right-click hijacks the
    -- controller/touch layer - Roblox swaps touch controls off while a controller is captured.
    -- On touch-primary devices (TouchEnabled and no keyboard) skip VirtualUser entirely and use
    -- only the harmless VIM LeftShift tap; desktop path unchanged.
    local uis = game:GetService("UserInputService")
    local touchOnly = uis.TouchEnabled and not uis.KeyboardEnabled
    local clicked = false
    if not touchOnly then
        clicked = pcall(function()
            local vu = game:GetService("VirtualUser")
            vu:CaptureController()
            vu:ClickButton2(Vector2.new())
        end)
    end
    local tapped = false
    if touchOnly or clicked or CONFIG.AntiAFK.FallbackInput ~= false then
        tapped = pcall(function()
            local vim = game:GetService("VirtualInputManager")
            vim:SendKeyEvent(true, Enum.KeyCode.LeftShift, false, game)
            task.wait(0.03)
            vim:SendKeyEvent(false, Enum.KeyCode.LeftShift, false, game)
        end)
    end
    local ok = clicked or tapped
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
            task.wait(math.max(tonumber(CONFIG.AntiAFK.Interval) or 30, 5))
            if not (a.running and not isStale()) then
                break
            end
            api.AntiAFK.Nudge("timer")
        end
    end)
    log("Anti-AFK active (interval " .. tostring(CONFIG.AntiAFK.Interval or 30) .. "s)")
end

function api.AntiAFK.Stop()
    local a = api.AntiAFK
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
    -- a loop that is still finishing its last turn simply carries on now that the flag is true again
    if not angpaoLoopAlive then
        task.spawn(angpaoLoop)
    end
end

-- which feature holds the character right now and who is queued for a turn (diagnostics)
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

-- Assign: seats the customer at the front of the line through AssignNPC, from anywhere (no movement).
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

-- v113: Santa-only removed (superseded by the AssignFilter NPC checklist in both mode tabs).

-- Serve: collects finished dishes and serves them to their tables (moves the character through the shared lock).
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

-- Both halves together (what the single "Auto kitchen" switch used to do).
function api.Kitchen.Start()
    api.Assign.Start()
    api.Serve.Start()
end

function api.Kitchen.Stop()
    api.Serve.Stop()
    api.Assign.Stop()
end

-- Stores the position to wait at (open ground outside the karinderya). No argument = the character's current position.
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

-- Which runaways get caught: "own" = my karinderya only, "own_hired" = mine + the one I am hired at, "all" = every runaway in the server.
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

-- Runaway catching mode ("throw" or "swing") and the weapon used in each mode.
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
    log("Runaway weapon (" .. mode .. "): " .. name)
    return true
end

-- Owned tools (Character + Backpack) that fit the mode.
function api.Trident.ListWeapons(mode)
    return listRunawayWeapons(mode or CONFIG.Trident.Mode)
end

-- Every weapon the game defines (owned or not) and how this script can use it.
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

-- What auto mode would use right now with the weapons that are owned.
function api.Trident.PreviewPlan()
    return RW.plan()
end

-- What Auto would do right now when it follows the weapon in your hand: {name, role = "swing" | "throw", transformed}, or nil and the reason.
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

-- Auto follows the weapon in the hand (default). false = the old Auto that chooses from the weapons you own.
function api.Trident.GetAutoUseHeld()
    return RW.useHeld()
end

function api.Trident.SetAutoUseHeld(on)
    CONFIG.Trident.AutoUseHeld = on == true
    log("Auto follows the held weapon: " .. tostring(on == true))
    return true
end

-- Auto with nothing usable in hand: false = wait for the player to equip a weapon (default), true = choose from the owned weapons.
function api.Trident.GetAutoFallbackOwned()
    return CONFIG.Trident.AutoFallbackOwned == true
end

function api.Trident.SetAutoFallbackOwned(on)
    CONFIG.Trident.AutoFallbackOwned = on == true
    log("Auto falls back to owned weapons when nothing is held: " .. tostring(on == true))
    return true
end

-- Checks that the inspect key reaches the game: equips the weapon, presses Y and waits for its Inspecting attribute.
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
        RW.pressInspect() -- toggle weapons stop on a second press
        task.wait(0.6)
    end
    if humanoid.Parent then
        humanoid:UnequipTools()
    end
    releaseMovement("trident-inspect")
    return began, sent and (began and "the inspect key reached the game" or "key sent but Inspecting never turned on") or "could not send the key"
end

-- Session 12: switches a dual-form weapon to the wanted form and reports how long it took.
-- api.Trident.TestForm("LightningFork", true)  -> throw form (inspect key, about 5.7s)
-- api.Trident.TestForm("LightningFork", false) -> swing form (re-equip). keepEquipped = true leaves the tool in the hand.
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

-- Dry run of the obstacle logic without throwing or moving: uses the nearest NPC as a stand-in target.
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

-- Throws the Trident once, 30 studs ahead, to check the aim path without a runaway present.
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

----------------------------------------------------------------------
-- Auto ihaw + auto condiment buying (one scope, so both share the stock helpers)
----------------------------------------------------------------------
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

    ------------------------------------------------------------------
    -- Auto ihaw
    ------------------------------------------------------------------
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

    -- Goes to the grill, cooks every waiting order, stays a moment for the next one, then goes back.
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
                -- stay a moment for the next order instead of teleporting back and forth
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
                -- Session 20: move only when the grill is out of reach. The old test ("more than 1 stud from the hover spot") was true
                -- after EVERY cook (the character had dropped to the floor) and threw it back up each time: the ihaw bounce.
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
                    misplaced += 1 -- something moved the character away again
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

    ------------------------------------------------------------------------
    -- Auto claim Santa gift (the Santa Bubbles gift that waits at the signage)
    ------------------------------------------------------------------------
    -- Verified in the live game:
    --   <plot>.SantaGifts.OpenGiftAnchor.OpenSantaGift is an instant ProximityPrompt ("Open Gift", MaxActivationDistance 9, no hold,
    --   RequiresLineOfSight false) with attribute SantaGiftOwner = the plot owner's UserId and ObjectText "Santa Gifts(<count>) â€¢ m:ss"
    --   the server ignores the prompt from far away (fireproximityprompt from 175 studs: no reward, count unchanged), so a claim needs a short hop
    --   a trigger from 1.7 studs paid out; the server answers on RS.Remotes.SantaGiftOpened (RemoteEvent) with (position, {Icon, Name, Amount})
    --   SantaGiftConfig (RS.Modules): NPC SantaBubbles, AngpaoMin 10 / AngpaoMax 100 per gift, LifetimeSeconds 600 (was 300 in an earlier build), MaxGifts 10, so gifts expire and are worth claiming promptly. v101: claim loop tuned faster (Poll 0.25/FireGap 0.08/ConfirmTimeout 1.0), ampao earnings tracked in stats.santaGift.angpao, FurnitureReport() audits placed furniture for the low-tier-bubbles question (see module.FurnitureReport)
    -- So this feature goes through the shared movement lock like ihaw: hops next to the anchor, fires the prompt once per gift,
    -- confirms each claim by the SantaGiftOpened event, then puts the character back where it was.
    api.SantaGift = (function()
        local module = {}
        local giftRunning = false
        local giftRun = 0
        local giftConn = nil
        local giftOpened = 0 -- SantaGiftOpened events seen since Start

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

        -- the count shown in the prompt text ("Santa Gifts(2) â€¢ 0:03"); nil when the text has another shape
        local function giftCount(prompt)
            local text = string.match(prompt.ObjectText, "%((%d+)%)")
            return text and tonumber(text) or nil
        end

        local function belongsToOther(prompt)
            local owner = prompt:GetAttribute("SantaGiftOwner")
            return owner ~= nil and owner ~= LocalPlayer.UserId
        end

        -- Hops to the anchor, opens every waiting gift, then goes back.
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
                -- move only when the anchor is out of reach (same rule as ihaw: no bounce after every trigger)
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
                    misplaced += 1 -- something moved the character away again
                    if misplaced >= 3 then
                        break
                    end
                else
                    local openedBefore = giftOpened
                    for _ = 1, math.max(1, math.floor(G.BurstFires or 1)) do fireproximityprompt(prompt) end   -- v102: BurstFires>1 = duplicate-open race test (default 1 = normal claim)
                    local waited = 0
                    while waited < G.ConfirmTimeout and giftOpened == openedBefore and prompt.Parent do
                        task.wait(0.03)
                        waited += 0.03
                    end
                    if giftOpened > openedBefore then
                        claims += 1
                        -- give the prompt text a moment to show the new count before the next look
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

        -- v101: placed-furniture audit (tables/chairs by template + total stars from TableConfig/ChairConfig).
        -- Bubble-farm context: SantaBubbles is a weighted NPC-pool entry (NPCConfig Weight=100, the highest) and gifts pay 10-100 ampao (SantaGiftConfig, lifetime now 600s, max 10 waiting).
        -- The server spawner is not in client scripts, so WHY low-tier furniture seemed to draw more bubbles is unproven server-side; the leading hypotheses are (a) more placed tables/chairs = more seats = more NPC spawn rolls per hour, and (b) low RunawayReduction/TipChanceBonus furniture turns customers over faster, again more rolls.
        -- This report only measures your setup; run A/B sessions (all-1-star many tables vs fewer high-star) and compare stats.santaGift.claimed/hour + angpao/hour.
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
            if CONFIG.SantaGift.FurnitureAuditOnStart then pcall(module.FurnitureReport) end   -- v101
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
                    if CONFIG.SantaGift.TrackAngpao and type(reward.Amount) == "number" then   -- v101: ampao earnings tracker (reward names follow SantaGiftConfig AngpaoMin/Max)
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

    ------------------------------------------------------------------
    -- Auto grocery (every ingredient and softdrink, or only CONFIG.Grocery.Items when All is off)
    ------------------------------------------------------------------
    local groceryRunning = false
    local groceryRun = 0
    local groceryConns = {}
    local groceryWatched = {}  -- key -> true once a stock change connection exists
    local groceryWake = false
    local groceryState = {}    -- key -> {call, sentAt, nextTry, failures, lockStock, lockUntil}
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

    -- Items[key] = true/false overrides; every other key in IngredientsConfig follows Grocery.All.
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

    -- Softdrinks are sold only after the Chiller is repaired, ihaw bundles only after Extension3.
    local function groceryUnlocked(config)
        local needed = config.RequiresExpansion
        if not needed or not okExpansion then
            return true
        end
        local ok, repaired = pcall(ExpansionConfig.IsRepairedOnPlot, getPlot(), needed)
        return ok and repaired == true
    end

    -- A stock change wakes the loop at once; the poll only covers values that did not exist yet.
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
            local gained = math.min(units * yield, math.max(0, cap - stockAtSend)) -- the server charges only what fits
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
                            state.call = nil -- abandoned; a late answer is counted but no longer touches the state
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
            -- lowest stock first, so a short cash balance goes to what is running out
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

------------------------------------------------------------------------
-- Auto manual cooking
------------------------------------------------------------------------
-- Drives the manual-mode stove (CookingRemotes) so every menu cooks itself,
-- then puts the finished pot down on the display for the normal serve flow.
-- Verified in the live game:
--   Open:InvokeServer()      -> {Allowed, Reason, Recipes, Servings}; needs a Pan in hand
--   Start:InvokeServer(key)  -> true, or false + reason; needs a Pan in hand and the character at a stove
--   Action:FireServer("Heat", level) / ("Add", item) / ("Chop", item) / ("Stir") / ("Pour") / ("Discard")
--   State.OnClientEvent(state, tag): a new state arrives only when a step completes; nil + tag ends the session
--   the server ignores actions once the character leaves the stove, so a cook holds the movement lock until it ends
--   a pot output (Kaldero) ends with CarriedKaldero on the character; holding ManualDisplay.Kaldero.PutDownPrompt stocks it
;(function()
    local okCookCfg, CookCfg = pcall(function()
        return require(ReplicatedStorage:WaitForChild("Modules", 10):WaitForChild("ManualCookingConfig", 10))
    end)
    okCookCfg = okCookCfg and type(CookCfg) == "table" and type(CookCfg.Recipes) == "table"

    local CookingRemotes = Remotes:WaitForChild("CookingRemotes", 10)
    local CookStart = CookingRemotes:WaitForChild("Start", 10)
    local CookAction = CookingRemotes:WaitForChild("Action", 10)
    local CookState = CookingRemotes:WaitForChild("State", 10)

    local cooksRunning = false
    local cooksRun = 0
    local cooksWake = false
    local cooksConn = nil
    -- wake the loop the moment a customer arrives instead of at the next poll
    local npcsWake = Workspace:FindFirstChild("ClientNPCs")
    if npcsWake then
        npcsWake.ChildAdded:Connect(function()
            cooksWake = true
        end)
    end
    local sessionState = nil   -- latest State payload of the open session
    local sessionEnded = nil   -- tag of the last session end ("carry", "discarded", ...)
    local sessionOpen = false  -- true between a successful Start and the session end
    local stepKey = nil        -- stage:step:kind of the step being driven
    local stepProg = nil       -- how far this step's actions have been sent
    local stepAt = 0
    local stirAt = 0
    local lastActionAt = 0
    local menuOutputs = {}     -- menu key -> output dish list, built once from CookCfg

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

    -- Some tools (the event CandyCane) refuse to unequip normally and then block
    -- every other equip; force them back to the backpack by parenting.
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

    -- Puts the character on the floor under `point`, so a jump never lands inside geometry.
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

    -- Finds a clear standing spot around `part` (used for the rice cooker and the display) and stands there.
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

    -- Total servings of `dish` across the display's trays/pots; 0 when it has never been stocked.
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

    -- Session 23: true while the pot is cooking on its own. The cooker has nothing to press
    -- then (the stages are Empty -> Rice -> Water -> Cooking, then the kanin lands in the pot),
    -- so no kanin turn is started meanwhile: it would only borrow the camera and end at once.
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

    -- Sends at most one action per call. The server sends a new state only when a
    -- step completes, so progress is tracked locally per step.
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
            stepProg = {add = 1, chop = 1, stir = 0, heat = nil, pour = false}
            stepAt = now
            stirAt = 0
        end
        local prog = stepProg
        if not prog then
            return false
        end

        if kind == "Add" then
            local items = stepItems(state, step)
            if prog.add <= #items then
                CookAction:FireServer("Add", items[prog.add])
                prog.add += 1
                lastActionAt = now
                return true
            end
        elseif kind == "Chop" then
            local items = stepItems(state, step)
            local taps = (step and step.Taps) or state.Taps or 1
            local total = #items * taps
            if prog.chop <= total then
                CookAction:FireServer("Chop", items[math.floor((prog.chop - 1) / taps) + 1])
                prog.chop += 1
                lastActionAt = now
                return true
            end
        elseif kind == "Heat" then
            local level = (step and step.Level) or state.Level or 0
            if prog.heat ~= level then
                prog.heat = level
                CookAction:FireServer("Heat", level)
                lastActionAt = now
                return true
            end
        elseif kind == "Stir" then
            local needed = (step and step.Amount) or state.Amount or 1
            if prog.stir < needed and now >= stirAt then
                prog.stir += 1
                stirAt = now + CONFIG.ManualCook.StirGap
                CookAction:FireServer("Stir")
                lastActionAt = now
                return true
            end
        elseif kind == "Cook" then
            local minHeat = (step and step.MinHeat) or state.MinHeat or 2
            -- v102: cook at EXACTLY MinHeat when CookExactHeat is on. Burn rates/graces (ManualCookingConfig.Burn): heat1 3/s/10s, heat2 6/s/7s, heat3 11/s/4s, scorch at 70 - the preceding Heat step frequently leaves heat 3, which burned food during any pause. prog.heat prevents resends within the step.
            local exactHeat = CONFIG.ManualCook.CookExactHeat ~= false
            if ((state.Heat or 0) < minHeat or (exactHeat and (state.Heat or 0) ~= minHeat)) and prog.heat ~= minHeat then
                prog.heat = minHeat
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
        elseif kind == "Pour" then
            if not prog.pour then
                prog.pour = true
                CookAction:FireServer("Pour")
                lastActionAt = now
                return true
            end
        end

        -- the step still has not advanced although its actions were sent: resend them once
        if now - stepAt > CONFIG.ManualCook.StepStall and now - lastActionAt > 2.5 then
            stepAt = now
            stepProg = {add = 1, chop = 1, stir = 0, heat = nil, pour = false}
            stirAt = 0
        end
        return false
    end

    local function startSession(key)
        sessionState = nil
        sessionEnded = nil
        stepKey = nil
        stepProg = nil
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

    local counterTurn, counterDishPrompt, promptReach, standAndWaitShown, tryGiveSoftdrink, heldSoftdrinkAccessory -- forward-declared: runSession/cookKanin use them between cook steps
    local bussTurn, findDirtyPrompt, heldDirtyAccessory -- session 31: forward-declared so runSession can buss dirty dishes mid-session
    local cookKaninLoop, lockRiceCamera, unlockRiceCamera -- session 27: forward-declared so runSession can interleave rice presses between pan steps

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
            if MC.CookExactHeat ~= false then seconds = 15 + (seconds - 15) * 1.6 end   -- v102: exact-MinHeat cooking is slower (CookRate 0.35/0.7 vs 1.0 at heat 3); give the session budget the same headroom so it is not discarded mid-step
            budget = math.max(budget, seconds)
        end
        local started, why = startSession(key)
        if not started then
            return false, why
        end
        local deadline = os.clock() + budget
        -- v102: true while the current step is a stir-needing Cook step. While true the pan must NOT be left alone: the urgent-waiter pause (up to 6s), counter serve trips, dirty buss sweeps and rice interleaves all ran mid-Cook-step before and burned food (heat-3 grace is only 4s). Those now defer until the step completes (Cook steps are 6-15s of recipe time); hard event yields (rain/goblins, priority -1) still discard as before.
        local function panNeedsStir()
            local st = sessionState
            if type(st) ~= "table" or st.NoStir == true then return false end
            local s = stepOf(st)
            return (st.Kind or (s and s.Kind)) == "Cook"
        end
        local lastGuard = 0
        local lastRiceTry = -45 -- session 27: last rice-interleave attempt (spacing; a successful start blocks retries via riceCooking())
        while cooksActive(run) and sessionOpen and os.clock() < deadline do
            if stats.movementYield.shouldYield("manualcook", -1) then
                -- session 24: the Ang Pao Rain or the goblin fight outranks a half-cooked menu (an
                -- unattended pan burns, so the session is discarded and started over afterwards)
                pcall(function()
                    CookAction:FireServer("Discard")
                end)
                sessionOpen = false
                return false, "yielded"
            elseif stats.movementYield.shouldYield("manualcook", 1) and not panNeedsStir() then   -- v102: never pause mid-Cook-step (up to 6s unattended = burned pan at heat 2/3); the sweep waits for the step to finish
                -- session 25/30: map angpaos (0, collected first) or a wash (1) waiting: PAUSE without discarding (the session
                -- survives a few seconds off-stove, like counter interleaves):
                -- step aside, let the collector sweep, then resume the menu
                releaseMovement("manualcook", 1.5)
                local pauseStarted = os.clock()
                while stats.movementYield.hasUrgentWaiters("manualcook") and os.clock() - pauseStarted < 6 and cooksActive(run) do
                    task.wait(0.1)
                end
                if not acquireMovement("manualcook", MC.MovementTimeout) then
                    return false, "yielded"
                end
                equipCookTool()
                goToStove()
            end
            local acted = cookTick()
            -- the pan must stay in hand and the character at the stove; re-place if something nudged them
            if os.clock() - lastGuard >= 1.0 then -- session 33: was 2.0 (counter/buss/rice interleave detection latency)
                lastGuard = os.clock()
                if not heldCookTool() then
                    equipCookTool()
                end
                local slot = stoveSlot()
                local _, _, root = getCharacterParts()
                local spawnPart = slot and (slot:FindFirstChild("Spawn") or slot:FindFirstChild("PromptPart"))
                if root and spawnPart and (root.Position - spawnPart.Position).Magnitude > 12 then
                    goToStove()
                end
                -- interleave: serve a plated counter dish that appeared while
                -- cooking (the session pauses; actions resume after), then
                -- come back to the stove with the pan re-equipped
                if sessionOpen and not panNeedsStir() and (counterDishPrompt() or heldSoftdrinkAccessory()) then   -- v102: no serve trips mid-Cook-step
                    if heldSoftdrinkAccessory() then
                        pcall(tryGiveSoftdrink, run)
                    end
                    if counterDishPrompt() then
                        local yOk, yDone = pcall(counterTurn, run)
                        if not yOk then
                            warn("[KarinderyaWorkers] cook interleave error: " .. tostring(yDone))
                        end
                    end
                    equipCookTool()
                    goToStove()
                end
                -- session 31: buss dirty dishes MID-SESSION, before cooking continues (user directive:
                -- "prioritize taking all the dirty dishes in tables and washing them before cooking").
                -- Between turns cookLoop already buss-es first (bussDue blocks frontPlan/plan cooks), but a
                -- running session monopolized the loop for minutes while dirty prompts piled up on the
                -- tables. Same interleave pattern as counter/rice: sweep every dirty dish into the sink now
                -- (bussTurn unequips the pan itself), pan back on, resume the session. The separate Wash
                -- thread then outranks this session (wash priority 1 < manualcook 3; loop-top pause) and
                -- empties the sink before cooking resumes in earnest. Runs after the counter interleave in
                -- the same tick (a held plate is already in hand - serve it first), before the rice one.
                if sessionOpen and not panNeedsStir() and (heldDirtyAccessory() or findDirtyPrompt()) then   -- v102: no buss sweeps mid-Cook-step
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
                    setCookStatus(run, "cooking " .. key)
                end
                -- session 27/29: cook rice WHILE the silog pan session runs (possible in game): step off the
                -- stove for the cooker presses - camera swings to the cooker for the holds (the same
                -- borrow/return standalone kanin turns use), bounded so a stuck cooker can never park the
                -- pan - then straight back to the pan. The pot finishes on its own (session 23) in
                -- parallel, so the next silog / assembly doesn't wait serially for rice. The pan session
                -- pauses off-stove here exactly like the counter interleave above.
                -- session 29 (main-account report: prompt available but script didn't press): this used to be
                -- an elseif behind the counter interleave, gated on no urgent waiters, with a yielded attempt
                -- burning the full 45s spacing - on a busy restaurant (wash queued often) it could starve for
                -- minutes while the cooker sat pressable. Now: independent check (runs after a counter
                -- interleave in the same tick too), no waiter gate (cookKaninLoop yields internally to
                -- wash/events and the loop-top pause handles priority), trigger = stock low OR the cooker
                -- prompt is enabled right now, and yielded attempts retry in ~5s instead of 45s.
                if sessionOpen and not panNeedsStir() and key == "MenuSilog" and not riceCooking()   -- v102: no rice trips mid-Cook-step
                    and (kaninStock() < (MC.RiceBelow or 20) or (riceCooker() and riceCooker().Enabled))
                    and os.clock() - lastRiceTry >= 45 then
                    local ricePrompt = riceCooker()
                    if ricePrompt and ricePrompt.Enabled then
                        setCookStatus(run, "cooking rice during silog")
                        lockRiceCamera(ricePrompt)
                        local yOk, yDone, yWhy = pcall(cookKaninLoop, run, ricePrompt, MC, 25)
                        unlockRiceCamera()
                        if not yOk then
                            warn("[KarinderyaWorkers] rice-during-silog error: " .. tostring(yDone))
                            lastRiceTry = os.clock()
                        elseif yDone == false and yWhy == "yielded" then
                            lastRiceTry = os.clock() - 40 -- wash/event took priority: retry at the next guard ticks
                        else
                            if yDone == false then
                                log("Manual cook: rice during silog did not start (" .. tostring(yWhy) .. "), resuming pan")
                            end
                            lastRiceTry = os.clock()
                        end
                        equipCookTool()
                        goToStove()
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
            -- last resort: stand on the floor around the display and use the prompt from there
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

    local standAtPoint, promptWorldPosition -- forward-declared (defined below with the serve helpers)

    -- Session 22: rice cooker camera lock. The cooker's holds only register while the cooker is
    -- inside the camera's view, so the camera is locked onto it from the first press and
    -- returned when the kanin turn ends (any path) - the same borrow/return mechanism a wash
    -- trip uses. Third-person shot: behind and above the character, cooker centred in frame,
    -- with the same wall pull-in the wash shoulder shot uses. Since session 23 the turn ends
    -- as soon as the pot reaches Cooking, which is when the camera goes back.
    local riceSavedCamera = nil -- {type, cframe} while the camera is borrowed for a kanin cook
    local riceCamLastPose = nil -- last pose the lock put the camera at (to re-settle after a re-stand)

    function lockRiceCamera(prompt) -- session 27: assigned to the forward declaration above (runSession uses it)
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
            riceSavedCamera = {type = camera.CameraType == Enum.CameraType.Scriptable and Enum.CameraType.Custom or camera.CameraType, cframe = camera.CFrame} -- v126 anti-poison (see wash/trash borrows)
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

    function unlockRiceCamera() -- session 27: assigned to the forward declaration above
        local saved = riceSavedCamera
        riceSavedCamera = nil
        riceCamLastPose = nil
        local camera = Workspace.CurrentCamera
        if saved and camera then
            camera.CFrame = saved.cframe
            camera.CameraType = saved.type
        end
    end

    function cookKaninLoop(run, prompt, MC, maxSeconds) -- session 27: forward-declared above; maxSeconds bounds an interleave (nil = standalone turn, unchanged)
        local deadline = os.clock() + MC.RiceSeconds + 90
        if maxSeconds then
            deadline = math.min(deadline, os.clock() + maxSeconds)
        end
        local lastPress = 0
        local lastStageSeen = nil
        local pressesSinceChange = 0
        while cooksActive(run) and os.clock() < deadline do
            if stats.movementYield.shouldYield("manualcook", 1) then
                return false, "yielded" -- session 25: threshold 1 also covers wash (0) and the angpao collector (1); the wrapper puts the camera back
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
                -- session 23: the pot finishes on its own (ManualCookingConfig.RiceCooker.Seconds),
                -- so the turn ends here instead of waiting the cook out. Waiting held the
                -- movement lock for the whole timer, which kept serving, bussing and the wash
                -- on hold. decidePlan and the front-customer plan (riceCooking) both skip the
                -- cooker during this stage, so nothing re-presses it.
                return true, "cooking"
            elseif prompt.Enabled and os.clock() - lastPress >= 0.6 then
                -- genuine hold: at the Water stage an instant fire is ignored
                -- by the server (the prompt needs its 0.4s hold sustained),
                -- which wedged the cooker at Water indefinitely. Stand in
                -- reach, FACE the cooker (holds only register in view), and
                -- escalate to a loose stand if the stage does not advance.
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
                    -- the prompt's visibility updates per frame: give a fresh aim a beat before the hold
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

    local function cookTurn(run, plan)
        if plan == "Kanin" then
            return cookKanin(run)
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
        -- a pot output ends with the character carrying it, so put it down on the display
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
        return true
    end

    -- tray-full refusal backoff (declared here so decidePlan can gate on it)
    local trayFullUntil = 0
    local waitingDish -- forward-declared: decidePlan's lull check below uses it

    local function decidePlan()
        local MC = CONFIG.ManualCook
        if not okCookCfg then
            return nil
        end
        if os.clock() < trayFullUntil then
            return nil -- the server just refused a start over tray space: serve stock down first
        end
        if not MC.UseSilog then
            if menuStock("MenuLugaw") < MC.RefillBelow then
                return "MenuLugaw"
            end
            return nil
        end
        local kanin = kaninStock()
        local silogStock = menuStock("MenuSilog")
        if kanin < MC.KaninMin then
            -- silog meals (and seating silog customers) need kanin in the pot even
            -- when every meat tray is full, so cook it on demand, not only when
            -- the silog stock is already low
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
            -- also resume a cooker wedged mid-stage (e.g. waiting for water):
            -- cookKanin keeps pressing until it reaches Cooking
            if demand and stage ~= "Cooking" then
                return "Kanin"
            end
        end
        if silogStock < MC.RefillBelow and kanin >= MC.KaninMin then
            return "MenuSilog"
        end
        if menuStock("MenuLugaw") < MC.RefillBelow then
            return "MenuLugaw"
        end
        -- lull: nobody is waiting (no dish with reservations), so cook ahead
        -- into a small buffer instead of stocking out mid-rush later
        if not waitingDish() then
            if silogStock < 10 and kanin >= MC.KaninMin then
                return "MenuSilog"
            end
            if menuStock("MenuLugaw") < 10 then
                return "MenuLugaw"
            end
        end
        return nil
    end

    ------------------------------------------------------------------
    -- Scoop and serve (manual mode)
    ------------------------------------------------------------------
    -- In manual mode customers only eat a plate that is scooped from the display
    -- (Spatula + the tray's Scoop prompt) and served at their table (the table's
    -- Serve prompt, which the game enables while a matching plate is held).
    -- Verified live: scooping the kaldero gives a LugawPlain/LugawGoto plate
    -- (the server picks which waiter it is for) and firing the table's Serve
    -- prompt feeds that customer. Meat trays scoop the same way (one plate at a
    -- time, and only with kanin in the pot); a failed scoop backs off per dish.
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
    -- display dishes a meal needs before Assign will seat its customer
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

    -- Forward-declared: plateIsDead below uses it, but it is defined with the
    -- serve helpers further down (a later local would not be in scope here).
    local diningRoots

    -- The customer a held item is for (food carries it as a TargetNPCId child
    -- value, softdrinks as an attribute).
    local function plateTargetId(child)
        local tidChild = child:FindFirstChild("TargetNPCId")
        if tidChild and tidChild.Value then
            return tostring(tidChild.Value)
        end
        local tid = child:GetAttribute("TargetNPCId")
        return tid and tostring(tid) or nil
    end

    -- A plate is dead when its customer already ate (FoodServed on their seat)
    -- or is gone: no Serve prompt will ever spawn for it again, and it blocks
    -- cooking/bussing/scooping until it despawns. Detect and work around it.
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
            return true -- customer gone: this plate can never be served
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

    -- NPCs the game has highlighted: it clones NPCHighlight onto the customer
    -- a held plate/cup is for (its TargetNPCId) -- "serve this one now".
    -- Cached briefly; direct children only, so the scan stays cheap.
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

    -- Customer ids the held items are for: softdrink TargetNPCId attribute,
    -- food TargetNPCId child value.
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

    -- A held plate is served before any cooking starts. The only exception is a
    -- plate that has been in hand for two minutes without any serve prompt ever
    -- appearing for it (orphaned): then cooking may proceed anyway.
    local function plateBlocksCook()
        if heldFoodAccessory() then
            if allHeldPlatesDead() then
                return false -- every held plate's customer already ate: never block cooking
            end
            -- serve first; only give up on the plate if it has been held a long time
            -- and no serve prompt has shown up for it either (orphaned plate)
            return not (os.clock() - heldSinceAt > 120 and os.clock() - lastServePromptAt > 120)
        end
        local characterNow = LocalPlayer.Character
        if characterNow then
            for _, child in ipairs(characterNow:GetChildren()) do
                if child:IsA("Accessory") and child:GetAttribute("IsSoftdrink") then
                    -- cups ride along into cooks and sit there: clear them first,
                    -- unless one has been stuck unorderable for a while already.
                    -- A cup for a highlighted customer gets longer: that customer
                    -- is waiting on this drink right now, serve it first.
                    local limit = 45
                    local tid = child:GetAttribute("TargetNPCId")
                    if tid and highlightedDrinkers()[tostring(tid)] then
                        limit = 60
                    elseif tid then
                        -- customer still here: their drink goes first -- keep
                        -- retrying disposal instead of cooking around it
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

    -- Stands on the floor at the prompt's own level near a point. Tables exist on
    -- several floors, so the floor search starts just above the prompt (a cast from
    -- high above lands on the roof instead, and prompts refuse fires from up there).
    -- Walks when the hop is short; teleports only as a fallback.
    function standAtPoint(point, loose, reachMax)
        if not point then
            return false
        end
        local character, humanoid, root = getCharacterParts()
        if not (character and humanoid and root) then
            return false
        end
        if (root.Position - point).Magnitude < (reachMax or 3.4) then
            return true -- already in reach: firing from here beats another move (farther than this the server refuses)
        end
        local rootHeight = humanoid.HipHeight + root.Size.Y / 2
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {character}
        local function floorSpotAt(probe)
            local originY = loose and (point.Y + 12) or (point.Y + 3)
            local down = Workspace:Raycast(Vector3.new(probe.X, originY, probe.Z), Vector3.new(0, loose and -25 or -13, 0), params)
            -- a hit at prompt level is a table/counter top: prefer the real
            -- floor beneath it (standing on furniture slides off = bounce)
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
        -- east (+X) first: the case-front side is where prompt range reliably accepts from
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
        placeKeepingRotation(root, chosen) -- exact standing height (floor + root height): prompt height made the character drop/pop on every stand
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
        task.wait(0.03 + rng:NextNumber() * 0.03) -- session 33: was 0.08+rng*0.05 on EVERY prompt fire (scoop/serve/dirty/ihaw...); the effect-confirmation polls after firing still bound correctness
        return true
    end

    -- Genuine press-and-hold, like a player holding E: some serve prompts only
    -- accept a sustained hold, not an instant trigger.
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

    -- Table prompts live under the DiningPlot folders (possibly nested); scanning
    -- only those keeps the prompt searches fast. Found once and cached.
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

    -- How close counts as "already there" for a prompt: inside its activation
    -- range minus a margin, no move is needed at all (the ihaw pattern that
    -- fixed its bounce: re-teleporting while already in reach is what bounces).
    function promptReach(prompt)
        local maxDist = prompt and tonumber(prompt.MaxActivationDistance)
        if not maxDist then
            return nil
        end
        return math.max(maxDist - 1.5, 3.4)
    end

    -- The engine only registers a prompt trigger once the prompt has actually
    -- been shown for the player; firing the instant we teleport in gets dropped
    -- (the "double-tap E" feeling). Connect PromptShown BEFORE moving there,
    -- stand, then wait briefly for the event: connecting after the stand
    -- missed already-fired events and burned the full timeout on every serve.
    -- Returns shown, stood.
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

    -- A softdrink cup in hand blocks scooping (HandState), and one can get picked up
    -- accidentally when a serve trip fires the chiller's Get prompt. Give it to a
    -- customer at their table, or through the give remote, so the hands are free again.
    function tryGiveSoftdrink(run)
        if os.clock() < (scoopFailAt["GiveAny"] or 0) then
            return false
        end
        local disposeStartedAt = os.clock()
        if not heldSoftdrinkAccessory() then
            return true
        end
        -- physical delivery first (below): in manual mode the Give remote
        -- fetches a cup onto the tray rather than delivering a held one, so
        -- the table prompts are the real delivery path and stay first.
        local flavors, seenFlavors = {}, {}
        local heldTargets = {} -- TargetNPCId -> flavor, for cups fetched for a specific customer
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
        -- (the give-remote loop that used to run here first is now a fallback
        -- after physical delivery: it cost up to a second per flavor in manual
        -- mode without delivering any held cup)
        if not heldSoftdrinkAccessory() then
            return true
        end
        -- Physical delivery at the customer's table. A held cup is fetched for a
        -- specific customer (TargetNPCId): once it is on the tray that customer
        -- drops out of the pending-order list, so softOrders cannot be the gate
        -- here -- targeted cups sat in hand forever while their table prompt
        -- ("Give <flavor>") waited enabled. Match prompts by target customer
        -- first (the prompt's table seats them: an OccupiedBy<N> attribute),
        -- then by the flavor in its ActionText, and fire only matching prompts.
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
        -- a targeted cup only goes to its own customer's prompt when one exists
        local targetOnly = #prompts > 0 and prompts[1].score >= 2
        local firedPrompts = 0
        for _, entry in ipairs(prompts) do
            local prompt = entry.prompt
            if not cooksActive(run) or not heldSoftdrinkAccessory() then
                break
            end
            if targetOnly and entry.score < 2 then
                break
            end
            if firedPrompts >= math.max(heldSoftCount, 1) or os.clock() - disposeStartedAt > (trayFull and 14 or 10) then
                break -- disposal is capped: serving resumes, retry next cycle
            end
            if not prompt.Enabled then
                continue
            end
            firedPrompts += 1
            local promptPos = promptWorldPosition(prompt)
            local cupsBefore = countHeldCups()
            standAndWaitShown(prompt, 0.5)
            firePrompt(prompt)
            -- cup removal can lag a beat behind the fire: poll briefly before
            -- paying for the hold fallback (which would also double-fire)
            local pollT = 0
            while countHeldCups() >= cupsBefore and pollT < 0.35 and cooksActive(run) do
                task.wait(0.05)
                pollT += 0.05
            end
            if countHeldCups() >= cupsBefore and prompt.Enabled then
                -- first fire missed (stand still settling): stand again, then hold
                standAtPoint(promptPos, true, promptReach(prompt))
                fireHoldPrompt(prompt)
            end
        end
        -- remote fallback last: only when no table prompt matched/delivered.
        -- One attempt per pending flavor, tightly capped; never while the
        -- tray is full (visible refusal) or nobody ordered that flavor.
        if heldSoftdrinkAccessory() and not trayFull and not heldFoodAccessory() then
            for _, flavor in ipairs(flavors) do
                if not heldSoftdrinkAccessory() or not cooksActive(run) then
                    break
                end
                if os.clock() - disposeStartedAt > 12 then
                    break -- disposal must never eat the serving loop: retry next cycle
                end
                local want = pendingCounts[flavor] or 0
                if want <= 0 then
                    continue -- never fire a give the server will refuse with "Nobody ordered this!"
                end
                if os.clock() < (scoopFailAt["Give:" .. flavor] or 0) then
                    continue
                end
                scoopFailAt["Give:" .. flavor] = os.clock() + 20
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
                    break -- refused (order filled / tray filled): stop here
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
            -- else: progress was made (tray draining): retry immediately next cycle
        end
        return cleared
    end

    -- Fires the Serve prompt of the exact table/seat that wants the held plate
    -- (ActionText "Serve <OrderKey>", seat part Serve<N> -> OccupiedBy<N>):
    -- firing only the matching prompt is far faster than walking every table.
    -- Falls back to all prompts when nothing matches. Caller holds the lock.
    local function serveHeldPlateInner(run)
        local plot = getPlot()
        if not plot then
            return false, 0
        end
        if allHeldPlatesDead() then
            return false, 0 -- every held plate's customer already ate: no prompt will ever fire for them
        end
        local tried = {}
        local found = 0
        for _ = 1, 2 do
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
            -- exact matches for the plates currently in hand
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
                -- the exact customer this plate is for (the highlighted one) goes first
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
            local toFire = {}
            if #matched > 0 then
                for _, entry in ipairs(matched) do
                    toFire[#toFire + 1] = entry.prompt
                end
            else
                toFire = prompts
            end
            found += #toFire
            for _, prompt in ipairs(toFire) do
                tried[prompt] = true
                if not cooksActive(run) or not heldFoodAccessory() then
                    break
                end
                local beforeCount = heldFoodCount()
                standAndWaitShown(prompt, 0.5)
                firePrompt(prompt)
                -- removal can lag a beat behind the fire: poll briefly before
                -- paying for the hold fallback (which would also double-fire)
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

    -- traceback wrapper: name the exact failing call instead of a bare line number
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
    local counterStackWorks = nil -- learned live: can several counter dishes be carried at once?
    local counterStackFails = 0 -- consecutive refused additional pickups (two strikes to unlearn)

    -- Finished dishes waiting in the pickup counter (Serve slots): they are served
    -- first so nothing is left sitting there. Picking one up needs bare hands:
    -- any equipped tool (the spatula left over from scooping) makes the game refuse.
    function counterDishPrompt()
        local plot = getPlot()
        local serveFolder = plot and plot:FindFirstChild("Serve")
        if not plot then
            return nil
        end
        -- only take a counter dish that a seated customer actually ordered, and
        -- only from above ground (the below-floor staging slot is not reachable
        -- legitimately and stands out to the anticheat)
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
        -- plated dishes waiting on the manual display trays (GetFood prompts):
        -- these were left sitting there because only the Serve slots were scanned
        local manual = plot:FindFirstChild("ManualDisplay")
        if manual then
            for _, dish in ipairs(manual:GetDescendants()) do
                if dish:IsA("Model") and string.match(dish.Name, "^Cooked_") then
                    candidates[#candidates + 1] = dish
                end
            end
        end
        -- highlighted dishes first: a FoodHighlight marks a plated dish the
        -- game wants served right now, ahead of every other counter dish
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
        -- batch pickup: take every waiting counter dish (up to the carry cap)
        -- before serving, instead of one trip per dish. If a second pickup is
        -- ever refused while holding a plate, that is learned and remembered.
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
            -- hold fallback only for the FIRST pickup: a refused additional
            -- pickup shows a notice per fire, so batching probes cost one fire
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
                    -- one refusal may be a stale prompt, not a stacking limit:
                    -- only unlearn batching after two in a row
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
        if (promptCount or 0) > 0 then
            lastServePromptAt = os.clock()
        end
        return servedPlate, servedPlate and nil or "counter dish not served"
    end

    -- The display dish for the seated customers who are still waiting (lugaw first: its scoop is proven).
    -- Only dishes that can actually be scooped right now count: stocked and not on fail cooldown.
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
            -- plates already in hand count toward this dish's demand: a dish
            -- still "available" only while a seated waiter needs another one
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
            -- the game's own reservations are the authority on who still needs a
            -- plate: seated customers who already ate keep their order but reserve nothing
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

    -- Exact orders of the customers who are seated right now (assigned a table)
    -- and have not eaten yet. Scoops are gated on this so nothing is ever
    -- picked for nobody -- or for a customer whose seat already shows served.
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

    -- One scoop + serve turn. Caller holds the movement lock.
    local function serveTurn(run)
        local MC = CONFIG.ManualCook
        local held = heldFoodAccessory()
        if held then
            local servedPlate = false
            if os.clock() - lastPlateAttemptAt >= 1.5 then
                lastPlateAttemptAt = os.clock()
                local promptCount
                local heldBeforeServe = heldFoodCount()
                servedPlate, promptCount = serveHeldPlate(run)
                stats.manualcook.served += math.max(0, heldBeforeServe - heldFoodCount())
                if (promptCount or 0) > 0 then
                    lastServePromptAt = os.clock()
                end
                if servedPlate then
                    return true
                end
                if (promptCount or 0) == 0 and not heldSoftdrinkAccessory() then
                    return false, "plate not served" -- no table wants this plate: do not scoop more of them
                end
            end
            if allHeldPlatesDead() then
                return false, "dead plate held" -- customer already ate: cooking may proceed, serving waits for despawn
            end
            local key = held:GetAttribute("OrderKey")
            if key ~= "LugawPlain" and key ~= "LugawGoto" and not heldSoftdrinkAccessory() then
                return false, "plate not served"
            end
            -- lugaw plate in hand: top up more lugaw plates below instead of just waiting.
            -- (a held cup also falls through: disposal below frees the hands, since
            -- Serve prompts stay disabled while a softdrink is held)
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
        -- silog plates stack like lugaw (one per waiter still needing one);
        -- the scoop loop below stops at the first refusal instead of firing again
        if dish == "Lugaw" and heldFoodCount() > 0 then
            -- lugaw top-up must also never fire while a silog plate is out
            -- (same refusal notice): only lugaw plates may be topped up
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
            return false, "no kanin" -- silog scoops refuse without kanin in the pot; cook it first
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
            standAtPoint(promptPos, nil, reachNow) -- first stand landed badly: step again before firing
        end
        if not prompt.Enabled then
            task.wait(0.3) -- the game enables the prompt only while the spatula is held
        end
        -- scoop only for customers seated right now, matched by exact order:
        -- lugaw plates up to the seated lugaw demand (and the game's reservations),
        -- silog plates stack per waiter still needing that exact meal (batch below)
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
            -- batch: stack one plate per waiter still needing this exact meal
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
                break -- a cup landed mid-batch: stop scooping, it is served first next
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
            while heldFoodCount() <= beforeCount and plateWaited < 0.8 and cooksActive(run) do -- session 33: was 1.2 (exits on gain; cap only burns on misses)
                task.wait(0.05)
                plateWaited += 0.05
            end
            if heldFoodCount() <= beforeCount and gained > 0 then
                break -- batch demand exhausted: stop firing (each refused fire shows a notice) and serve what we scooped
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
                    target = heldFoodCount() -- reservations spent: stop stacking here
                end
                if dish == "Lugaw" then
                    -- stop topping up as soon as a subtype has no seated waiter left for it
                    for _, key in ipairs({"LugawPlain", "LugawGoto"}) do
                        if heldFoodCountFor(key) > beforeByKey[key] and heldFoodCountFor(key) >= (seatedCounts[key] or 0) then
                            target = heldFoodCount()
                        end
                    end
                    -- stop when the game's reservations run out or a target repeats:
                    -- a plate past demand is born dead (its customer eats another
                    -- plate first) and then blocks the whole loop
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
                -- silog scoop missed (stand/fire timing): stay put and try again; the while cap bounds the attempts.
                -- But once plates are already in hand, two misses in a row mean the
                -- stack is refused (or the tray/kanin ran out): stop topping up and
                -- serve the batch we have instead of hammering the prompt.
                consecutiveMiss += 1
                if (gained > 0 or heldAtEntry > 0) and consecutiveMiss >= 2 then
                    break
                end
            else
                break
            end
        end
        if gained <= 0 then
            -- a refusal here (e.g. plates already out) must back off, not hammer the prompt every cycle
            scoopFailAt[dish] = os.clock() + (heldFoodCount() > 0 and 15 or MC.ScoopFailCooldown)
            if heldFoodCount() <= 0 then
                return false, "scoop gave no plate: " .. dish
            end
        end
        stats.manualcook.last = dish
        lastPlateAttemptAt = os.clock()
        local heldBeforeServe = heldFoodCount()
        local servedPlate, promptCount = serveHeldPlate(run)
        stats.manualcook.served += math.max(0, heldBeforeServe - heldFoodCount())
        if (promptCount or 0) > 0 then
            lastServePromptAt = os.clock()
        end
        return servedPlate, servedPlate and nil or "plate not served: " .. dish
    end

    ------------------------------------------------------------------
    -- Bussing: carry dirty dishes from the tables to the sink
    ------------------------------------------------------------------
    -- Verified live: firing a table's GetDirty prompt puts the dirty dish in
    -- hand, and standing at the wash spot (CONFIG.Wash.StandPose) with it
    -- deposits it into the sink by itself (HasDishes flips true; the Wash
    -- feature then does the washing). Runs only when nothing needs cooking
    -- or serving, so it never delays plates.
    function heldDirtyAccessory() -- session 31: assigned to the forward declaration above (runSession's buss interleave uses it)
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

    function findDirtyPrompt(exclude) -- session 31: assigned to the forward declaration above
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
                            return descendant -- close enough: skip scanning the rest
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

    -- Every enabled GetDirty prompt, nearest first, from ONE scan: a bussing
    -- turn used to rescan all dining descendants before every single pickup.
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

    local function sinkHasDishes()
        local plot = getPlot()
        local sink = plot and plot:FindFirstChild("Sink")
        local inner = sink and sink:FindFirstChild("Sink")
        local part = inner and inner:FindFirstChild("PromptPart")
        local prompt = part and part:FindFirstChild("Wash")
        return prompt ~= nil and prompt:GetAttribute("HasDishes") == true
    end

    -- One bussing turn: pick up to DirtyCarryMax dirty dishes and deposit them at the sink. Caller holds the lock.
    function bussTurn(run) -- session 31: assigned to the forward declaration above
        local MC = CONFIG.ManualCook
        local carryMax = MC.DirtyCarryMax or 10 -- session 32: hands-full cap (see CONFIG.ManualCook.DirtyCarryMax); at/above it the pickup loop breaks on the first check and the turn goes straight to depositing
        local heldBefore = heldDirtyCount()
        if heldBefore == 0 then
            -- any equipped tool (the spatula left over from scooping) makes the game refuse dirty pickups
            forceUnequipAll()
        end
        -- fill the hands first (up to the carry max) from one nearest-first
        -- scan, trying the next dish whenever one pickup refuses, then the sink
        local failStreak = 0
        for _, prompt in ipairs(findDirtyPrompts()) do
            if heldDirtyCount() >= carryMax or not cooksActive(run) then
                break
            end
            local beforeCount = heldDirtyCount()
            standAtPoint(promptWorldPosition(prompt), nil, promptReach(prompt))
            firePrompt(prompt)
            local pickupWaited = 0
            while heldDirtyCount() <= beforeCount and pickupWaited < 0.35 and cooksActive(run) do -- session 33: was 0.45 (exits on pickup; cap only burns on refusals)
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
        -- session 27: with many dishes in hand the passive deposit can take longer than the old fixed 1.5s
        -- (bulk deposit was instant for 5, but scale the wait with the load, capped, instead of assuming)
        local depositWait = math.min(8, 1.5 + carrying * 0.4)
        local waited = 0
        while heldDirtyCount() > 0 and waited < depositWait and cooksActive(run) do
            task.wait(0.05)
            waited += 0.05
        end
        if heldDirtyCount() > 0 and cooksActive(run) then
            -- holding the Wash prompt deposits the carried dishes (and starts washing)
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
            -- fallback: a PutDirty prompt may appear at the sink while holding the dishes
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
            scoopFailAt["Dirty"] = os.clock() + 20 -- never camp at the sink: back off and let the wash trip run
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
        while cooksActive(run) do
            local plot = getPlot()
            if not plot then
                setCookStatus(run, "no karinderya")
            elseif plot:GetAttribute("ManualMode") ~= true then
                setCookStatus(run, "manual mode off")
            elseif os.clock() < nextTry then
                setCookStatus(run, "cooling down")
            else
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
                if (heldFoodAccessory() or heldSoftdrinkAccessory()) and os.clock() - lastPlateAttemptAt >= 1.5 then
                    -- a plate (or a softdrink cup) is already in hand: delivering it comes before cooking more
                    -- (at most one delivery scan every 3s; a stuck plate must not spin the loop)
                    if acquireMovement("manualcook", MC.MovementTimeout) then
                        setCookStatus(run, "serving customer")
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
                else
                    -- An empty component blocks Assign from seating customers (a silog
                    -- meal needs every part on display), so that refill cook goes first;
                    -- otherwise serving existing stock keeps plates flowing and cooking
                    -- (which must stay at the stove for minutes) fills the gaps.
                    local plan = decidePlan()
                    if plan and os.clock() < trayFullUntil then
                        plan = nil -- trays are full: serve stock down first instead of hammering Start
                    end
                    local sinkBusy = api.Wash.IsRunning() and sinkHasDishes()
                    local urgentCook = plan ~= nil and (plan == "Kanin" or menuStock(plan) <= 0)
                        and not plateBlocksCook() and not sinkBusy
                    -- the front customer's meal first: if a part of it is missing,
                    -- cook exactly that before anything else so Assign can seat them
                    local frontPlan = nil
                    if not plateBlocksCook() and os.clock() >= trayFullUntil then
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
                                -- session 23: while the pot is already cooking there is nothing to press,
                                -- so no kanin turn is planned (the rice lands in the pot by itself)
                                local kaninCooking = riceCooking()
                                if missingDish == "Kanin" then
                                    frontPlan = (not kaninCooking) and "Kanin" or nil
                                elseif missingDish then
                                    frontPlan = (frontOrderCache == "LugawPlain" or frontOrderCache == "LugawGoto") and "MenuLugaw" or "MenuSilog"
                                    if frontPlan == "MenuSilog" and kaninStock() < MC.KaninMin then
                                        -- MenuSilog cannot start without kanin in the pot:
                                        -- cook kanin first instead of a refused start
                                        frontPlan = (not kaninCooking) and "Kanin" or nil
                                    end
                                end
                            end
                        end
                    end
                    local serveDish = nil
                    if MC.Scoop and not heldFoodAccessory() and counterDishPrompt() and (os.clock() >= (scoopFailAt["Counter"] or 0) or lastCounterHighlighted) then
                        serveDish = "Counter" -- a finished dish in the pickup counter is served before anything else
                    elseif MC.Scoop and (not handBlockerName() or heldSoftdrinkAccessory()) then
                        serveDish = waitingDish()
                    end
                    if serveDish and urgentCook then
                        -- an urgent refill only preempts serving from its own menu;
                        -- other menus' stocked dishes still get served first
                        if plan == "MenuLugaw" and serveDish == "Lugaw" then
                            serveDish = nil
                        elseif plan ~= "MenuLugaw" and serveDish ~= "Lugaw" and serveDish ~= "Counter" then
                            serveDish = nil
                        end
                    end
                    if serveDish and heldSoftdrinkAccessory() and os.clock() < (scoopFailAt["GiveAny"] or 0) then
                        serveDish = nil -- cup disposal is cooling down: let cooking/washing proceed instead of spinning here
                    end
                    local heldNow = heldFoodAccessory()
                    if serveDish and heldNow then
                        local heldKey = heldNow:GetAttribute("OrderKey")
                        if heldKey ~= "LugawPlain" and heldKey ~= "LugawGoto" then
                            serveDish = nil -- stuck non-lugaw plate: let cooking/bussing proceed; delivery retries above every few seconds
                        elseif serveDish ~= "Lugaw" then
                            serveDish = nil -- a plate is already out: silog scoops need empty hands
                        end
                    end
                    local bussDue = false
                    if MC.Bussing then
                        if heldDirtyAccessory() and os.clock() >= (scoopFailAt["Dirty"] or 0) then
                            bussDue = true
                        elseif not heldFoodAccessory() and not handBlockerName() and os.clock() >= (scoopFailAt["Dirty"] or 0) then
                            if os.clock() - lastBussScanAt >= 0.5 then -- session 33: was 2s (dirty-dish detection latency before bussing even starts)
                                lastBussScanAt = os.clock()
                                dirtyPromptCache = findDirtyPrompt()
                            end
                            if dirtyPromptCache then
                                bussDue = true
                            end
                        end
                    end
                    if bussDue and heldForHighlighted() then
                        bussDue = false -- a highlighted customer is waiting on the held item: serve it first
                    end
                    if bussDue then
                        serveDish = nil -- dirty dishes always go first: pickup/deposit before serving, counter dishes or cooking
                        urgentCook = false
                    end
                    -- serving and bussing always go before a long cook: a menu
                    -- session monopolizes the loop for minutes, while stocked
                    -- dishes and dirty tables can be cleared in seconds
                    if frontPlan and not serveDish and not bussDue then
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
                                -- session 24: the session stepped aside for the Ang Pao Rain or the
                                -- goblin fight; nothing was lost, retry right after the cooldown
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
                            -- stay on the lock for a run of plates: releasing between plates
                            -- lets other features teleport the character away mid-sequence
                            local yielded = false
                            for _ = 1, 12 do
                                if stats.movementYield.shouldYield("manualcook", 2) then
                                    yielded = true -- an angpao batch or an event needs the character between plates
                                    break
                                end
                                local ok, done, errMsg = pcall(serveTurn, run)
                                if not ok then
                                    warn("[KarinderyaWorkers] manual serve error: " .. tostring(done))
                                    break
                                end
                                if not done then
                                    setCookStatus(run, tostring(errMsg))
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
                        local plan = decidePlan()
                        if plan and not plateBlocksCook() and not sinkBusy and not (heldSoftdrinkAccessory() and os.clock() >= (scoopFailAt["GiveAny"] or 0)) then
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
                                -- session 24: the session stepped aside for the Ang Pao Rain or the
                                -- goblin fight; nothing was lost, retry right after the cooldown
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
                        elseif (MC.Scoop or MC.Bussing) and heldSoftdrinkAccessory() then
                            -- no waiter and nothing to cook, but a stray cup blocks the hands (also for the wash): clear it now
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
                            setCookStatus(run, "waiting for stock")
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

    -- The loop must never die silently (a frozen "cooking ..." status with no
    -- state events is the symptom): log the error and restart the same run.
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

    function api.ManualCook.Start()
        if cooksRunning then
            return
        end
        if not okCookCfg then
            log("Auto manual cooking unavailable: ManualCookingConfig did not load")
            return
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
    end

    function api.ManualCook.Stop()
        if not cooksRunning then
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

----------------------------------------------------------------------
-- Auto garbage: picks up the bags at the plot's GarbageSpot and throws them into the garbage truck
----------------------------------------------------------------------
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

    -- Returns whether a garbage bag is held, and the name of any other item that blocks picking one up.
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

    -- The truck drives in (attributes DriveStart / DriveDuration on the model); the server refuses throws until it has parked.
    -- Returns true when it has parked, otherwise the seconds that are left.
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

    -- Estimated seconds until the truck arrives, from the day/night clock (nil when it cannot be worked out).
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

    -- The game refreshes prompt states every 0.5s (and on hand changes), so a prompt can lag behind the world.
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

    -- Teleports next to the prompt unless the character is already well inside its reach.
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
        local now = promptPosition(prompt) -- the truck may have moved while the position synced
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

    -- Puts a held bag back on the plot so the hands are free again (used when the truck left or throwing keeps failing).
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

----------------------------------------------------------------------
-- Auto wash dishes: stands at the sink, points the camera at it and holds the Wash prompt until the sink is empty
----------------------------------------------------------------------
do
    local COUNTER_ATTRIBUTE = "MayorsPermit_DishesWashed" -- the game's own wash counter on the player (Mayor's Permit track, target 3000).
    -- Session 26: verified live that this attribute can stay 0 forever while sinks empty (server-side credit this
    -- client never sees move), so it is now only ONE progress signal - trusted once it has actually moved this
    -- session (stats.wash.counterSeen); the game's in-hand Sponge is the fallback signal in holdWash below.

    local washRunning = false
    local washRun = 0
    local savedCamera = nil -- {type, cframe} while the camera is borrowed
    local camTween = nil -- session 18: running camera tween of a wash trip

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

    -- The game's client enables the prompt only while dishes wait and the hands are free, so Enabled covers both.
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

    -- Session 11: stand spot and camera of a wash trip (CONFIG.Wash.StandPose / Camera)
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

    -- Moves the borrowed camera to target; the first call of a trip glides there from wherever the camera is.
    local function glideCamera(target, duration)
        local camera = Workspace.CurrentCamera
        if not camera then
            return
        end
        if not savedCamera then
            savedCamera = {type = camera.CameraType == Enum.CameraType.Scriptable and Enum.CameraType.Custom or camera.CameraType, cframe = camera.CFrame} -- v126 anti-poison: never save Scriptable as the restore type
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

    -- Third-person shot: behind and above the stand spot, looking at a point just ahead of the character. The camera is pulled in
    -- when a wall is in the way, and a shot is only used when the sink stays near the middle of the frame (the hold needs it on screen).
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
        -- The shot from `side`, at least minDistance from the focus and with the sink in frame, or nil.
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
        -- session 22: the shoulder lock is the only wash camera, so when a wall right behind the
        -- character keeps every side under the minimum distance, the same shot is used closer in
        -- instead of switching to another view.
        for _, side in ipairs({C.Side, -C.Side, 0}) do
            local cf = candidate(side, 1.0)
            if cf then
                return cf
            end
        end
        return nil
    end

    local lastShoulderWarn = 0

    -- Aims the borrowed camera at the sink and returns the pose it was sent to, or nil while the
    -- shoulder shot cannot be placed (session 22: that is the only wash camera, so the caller
    -- then presses nothing).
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

    -- Holds the prompt until the sink is empty. Returns "done", "not ready", "never started", "timeout",
    -- "no character" or "stopped".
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
        local aimedPose = nil -- the pose the camera was last sent to (a hold waits a beat after each new one)
        local failedBegins, everHeld = 0, false
        local stalls, lastCounter, lastProgress = 0, nil, os.clock()
        local spongeSeen, counterDeadLogged = false, false -- session 26: see the held branch below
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
                    return "yielded" -- a live Ang Pao Rain / goblin invasion, or (session 30) the map angpao
                    -- collector waiting: map angpaos are collected FIRST. hasUrgentWaiters bypasses
                    -- shouldYield's 1.5s grace so a fresh wash trip steps aside instantly for angpao(0);
                    -- shouldYield("wash") fires only for waiters strictly above wash(1) - never for
                    -- trident(2)/manualcook(3)/kitchen, so a sink still finishes without the old session-25 bug
                    -- ("step aside after 2-3 dishes for ANY waiter", then re-arm StartDelay), and washLoop
                    -- resumes this sink immediately after the angpao turn (readySince is kept on "yielded").
                    -- session 35: grace bypass added for super-fast angpao collection.
                end
                if os.clock() - startedAt > W.MaxWashSeconds then
                    return "timeout"
                end
                -- the server only accepts the hold inside the prompt's activation distance
                if (root.Position - part.Position).Magnitude > prompt.MaxActivationDistance - 1 then
                    placeAtSink(root, part)
                    task.wait(W.SettleTime + stats.syncGuard.Extra())
                end
                -- session 22: the locked shoulder camera is the only wash camera. While the shot
                -- cannot be placed nothing is pressed; a hold that is already running is left alone.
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
                    -- session 21: a hold can register locally while the server never starts washing (it then sat out the whole
                    -- 30s HoldDuration), so a hold without progress is restarted.
                    -- session 26: progress signals, best first: (a) the MayorsPermit_DishesWashed counter increased
                    -- (server credited a dish), (b) the game's Sponge appeared in hand (BussingClientController
                    -- beginWash ran: wash animation + sponge clone + PropEquipEvent("Sponge", true)). On setups like
                    -- the live one the counter NEVER moves (stays 0 even as sinks empty - verified in game), so the
                    -- old counter-only watchdog restarted every hold every ProgressTimeout and gave up after
                    -- MaxStalls. Now the counter is trusted only once it has actually moved this session
                    -- (stats.wash.counterSeen); until then a sponge-seen hold is trusted and left alone, and only a
                    -- sponge-less hold (beginWash never ran = fake local hold) counts as a stall.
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
                            -- counter-dead mode with the sponge in hand: the game accepted this hold; leave it
                            -- running until the sink empties, the game ends it (HoldDuration), or the trip cap hits
                            lastProgress = os.clock()
                            task.wait(W.HoldPoll)
                        end
                    else
                        task.wait(W.HoldPoll)
                    end
                else
                    -- also runs again when the game ended a hold by itself (HoldDuration) while dishes remain
                    prompt:InputHoldBegin()
                    local waited = 0
                    while not held and waited < W.BeginConfirm and washActive(run) do
                        task.wait(0.03)
                        waited += 0.03
                    end
                    if held then
                        everHeld = true
                        failedBegins = 0
                        spongeSeen = false -- fresh hold: the sponge check above re-arms it within a frame or two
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
        -- session 26: count what the game credited (the counter also counts a hired Dishwasher's dishes, so this
        -- can include those washed during the hold). When the counter never moves in this setup and the sink
        -- verifiably emptied, fall back to the verified wash rate (~2.5 dishes/sec of holding, minus ~1s of
        -- camera/settle time inside the trip) so the stat isn't stuck at 0 - an estimate, labelled as such here.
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
                    -- session 25: only a FINISHED sink resets readySince. A trip cut short by a live event
                    -- (or refused by the sink) still has dishes waiting, so the next trip resumes at once
                    -- instead of re-arming StartDelay and washing another 2-3 dishes before giving up again.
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

----------------------------------------------------------------------
-- Auto carol: sings at every bahay of the Angpao Caroling event and taps every note on time
----------------------------------------------------------------------
do
    local RunService = game:GetService("RunService")

    local carolRunning = false
    local carolRun = 0
    local carolConns = {}
    local carolEventsFor = nil      -- the Start remote the handlers are connected to
    local guardConn = nil
    local guardPosition = nil       -- while singing, the character is held here
    local song = {started = false, result = nil, notes = nil}
    local failedHouses = {}         -- bahay name -> os.clock() until which it is skipped
    local tapRun = nil              -- the tapper of the song that is playing
    local gameTap = nil             -- the controller's own tap(noteIndex)
    local frameStep = 1 / 60        -- smoothed frame time
    local carolModule = nil         -- {Config, Start, Tap, Result}

    local function carolActive(run)
        return carolRunning and run == carolRun and not isStale()
    end

    local function setCarolStatus(run, text)
        if carolActive(run) then
            stats.carol.status = text
        end
    end

    -- Finds the event's config module and remotes; nil while the game does not have them (nothing is invented).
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

    ------------------------------------------------------------------
    -- Pure logic (checked by api.Carol.SelfTest without the game)
    ------------------------------------------------------------------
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

    -- Fire in this frame when it is at least as close to the target as the next frame is expected to be.
    local function shouldFireThisFrame(now, target, step)
        return now + step * 0.5 >= target
    end

    ------------------------------------------------------------------
    -- Reaching the game's own tap() and its session table (no globals exist, so it goes through upvalues)
    ------------------------------------------------------------------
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

    -- Start.OnClientEvent handler of AngpaoCarolController -> startSong -> tap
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

    -- The session is an upvalue of tap(); it is nil between songs, so it is looked up every time.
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

    ------------------------------------------------------------------
    -- Tapper
    ------------------------------------------------------------------
    local function endTapRun()
        local run = tapRun
        if run and run.conn then
            run.conn:Disconnect()
            run.conn = nil
        end
    end

    -- One tap. The game's own tap(noteIndex) fires the remote and judges the note on the HUD; the remote alone is the fallback.
    local function sendTap(run, noteIndex)
        local session = readGameSession()
        if session and not session.over and type(session.notes[noteIndex]) == "number" then
            local lastTapBefore = session.lastTap
            local ok, err = pcall(gameTap, noteIndex)
            if not ok then
                gameTap = nil
                log("Auto carol: the game's tap() errored, using the remote instead: " .. tostring(err))
            end
            if session.lastTap ~= lastTapBefore then -- tap() sets lastTap right before it fires the remote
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

    -- Compares my note times with the ones the game's HUD uses; when they differ the game's list wins.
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

    ------------------------------------------------------------------
    -- Remote events
    ------------------------------------------------------------------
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

    ------------------------------------------------------------------
    -- Walking to a bahay and singing
    ------------------------------------------------------------------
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

    -- One song. Returns a short outcome text; the caller releases the movement lock and the hold.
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
                break -- session 25: a live rain/goblin invasion takes the character; don't start a song into it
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
                outcome = "yielded" -- session 25: a live event took the character mid-song; retry later, no house cooldown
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
                        -- session 24: a song pins the character for up to 90s; let the rains, the goblin
                        -- fight, an angpao batch or a serve turn go first instead of starting a lost song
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
        -- Holds the character on the bahay while singing, so a script that is not part of this one cannot pull it away.
        guardConn = RunService.Heartbeat:Connect(function()
            local position = guardPosition
            if not position then
                return
            end
            if stats.eventLock.Blocks("carol") then
                return -- session 25: a live rain/goblin invasion is moving the character on purpose; don't yank it back every frame (the song wait abandons the song)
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
        results.framePolicyOk = worst < 0.05 -- half of the game's Perfect window (0.1 s)
        results.ok = results.noteFormula and results.rejectsBadPayload and results.framePolicyOk
        return results
    end
end

----------------------------------------------------------------------
-- Events: Protect the Christmas Tree (auto defeat the goblins with the Candy Cane)
-- Verified from the game's own scripts and the live game (place version 512):
--   ReplicatedStorage.Modules.ProtectXmasConfig: LiveFolderName "ProtectXmasGoblins", TargetAttribute "XmasGoblin", RemotesName "ProtectXmasRemotes",
--     GoblinHP 20, PlayerHitDamage 1, WeaponMultiplier {CandyCane = 2}, MaxAlive 150, Attr.HP "HP", Attr.TreeCenter "ProtectXmasTreeCenter"
--   Tool "CandyCane" (Backpack) -> MeleeWeapon.setup(tool, "CandyCane"); Tool.Activated -> guid = HttpService:GenerateGUID(false);
--     NPCRemotes.RunawaySwing:FireServer("CandyCane", guid); the animation's Hit marker then fires, for every goblin model whose parts overlap
--     a box of size (8, 6, 10) centered 4 studs in front of HumanoidRootPart: ProtectXmasRemotes.Hit:FireServer(goblin, "melee", "CandyCane", guid)
--   So one swing already hits every goblin inside the box; what limits the damage is how many goblins are in the box and how often a swing is accepted.
--   v103: weapon resolution is V2 cane (tool attribute CaneTier==2) > V1 cane > best owned melee (GoldenPan/VIPPan/DevPan/GoldenSpatula/Pan/Spatula) so the fight works with NO cane owned (it previously idled forever on "no CandyCane in the Backpack"); swing/hit remotes send the resolved weapon's setup key. V2 keeps its Inspect/orbit attack alive via the CandyCaneTwirl remote + the tool's TwirlAt attribute (server-driven orbit hits, Range 45/Every 0.5 in MeleeWeaponConfig). Follow positioning is now cluster-based (stand spot covering the most goblins) instead of nearest-single-goblin. NOT live-verified against goblins in v103 (event was not running during the patch); watch stats.xmas.path/status + rings on the next invasion.
-- NOT verified (server code cannot be read): the swing cooldown the server enforces, how far a hit may reach, and whether it takes a Hit sent in the
--   same frame as its swing. The tuner measures this live from the goblins' HP attribute; "Auto" falls back to the game's own swing.
-- The whole feature lives in this closure (no new main-scope locals: the main chunk is close to Luau's limit of 200).
----------------------------------------------------------------------
api.Events = {Xmas = {}}
do
    local XC = CONFIG.Events.Xmas
    MOVEMENT_PRIORITY.xmas = -1 -- session 25: this used to override the ladder to 1, which silently broke every hard-coded yield threshold (cook-session discard at <=-1 never fired for goblins). -1 = only the Ang Pao Rain (-2) outranks the fight; wash sits at 0, below it. The hard event lock (stats.eventLock) makes it exclusive while goblins are alive.

    local xmasRunning = false
    local xmasRun = 0
    local gameCfg = nil          -- ProtectXmasConfig (required once)
    local forcedNative = false   -- "Auto" gave up on the direct path
    local delayIndex = 1         -- index into XC.HitDelays
    local tuner = nil

    -- the game lands hits SwingLandAt seconds after the swing starts; start there
    -- instead of wasting the first bands learning it the hard way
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
        boxNow = 0, maxBox = 0, interval = 0.5, path = "-", hitDelay = 0, last = "", rings = {}}
    for i = 1, #XC.Rings + 1 do
        stats.xmas.rings[i] = {n = 0, k = 0}
    end

    --[[PURE-BEGIN]]
    -- The game's hit box: size (8, 6, 10), centered 4 studs in front of the character. Points are shrunk by BOX_MARGIN so a goblin that walks
    -- half a stud while the swing is in the air is still counted.
    local BOX_HALF_X, BOX_HALF_Y, BOX_HALF_Z, BOX_FORWARD, BOX_MARGIN = 4, 3, 5, 4, 0.3

    -- player at (px, py, pz) looking along the horizontal unit vector (dx, dz); goblin at (gx, gy, gz)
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

    -- goblins: array of {x, y, z, w}; cur: {x, y, z, dx, dz} (where the player stands now) or nil
    -- returns best {px, py, pz, dx, dz, score, count} or nil, then the score and count of the current spot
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
                        adjusted -= 1e-4 * math.sqrt((px - cur.x) ^ 2 + (pz - cur.z) ^ 2) -- ties go to the shorter jump
                    end
                    if not best or adjusted > best.adjusted then
                        best = {px = px, py = ctr[2], pz = pz, dx = dx, dz = dz, score = score, count = count, adjusted = adjusted}
                    end
                end
            end
        end
        return best, curScore, curCount
    end

    -- jump only when the new spot is clearly better, or when nothing is in the box now
    local function shouldJump(curScore, bestScore, gain)
        return bestScore > 0 and (curScore <= 0 or bestScore >= curScore + gain)
    end

    -- Distance bands for the reach learner. ring 1 = within rings[1] studs, ..., the last ring = beyond rings[#rings]
    local function ringOf(dist, rings)
        for i = 1, #rings do
            if dist <= rings[i] then
                return i
            end
        end
        return #rings + 1
    end

    -- unknown until `minSamples` goblins were judged in the band; then open (>= 50% lost HP), closed (< 15%) or partial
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
        if ring.n > 60 then -- old evidence fades, so a band can open or close again
            ring.n /= 2
            ring.k /= 2
        end
    end

    -- Swing-interval tuner. Every `sample` swings it looks at how many of them took damage off a goblin:
    -- while at least 80% do it shortens the interval by 15%; at the first window below that it locks on the last good interval.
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
        if rate < 0.6 then -- locked, but the server stopped taking this pace
            t.phase = "probe"
            t.lastGood = nil
            t.interval = math.min(maxI, t.interval * 1.25)
            return "slower"
        end
        return "hold"
    end
    --[[PURE-END]]

    local function finite(n)
        return type(n) == "number" and n == n and n > -1e6 and n < 1e6
    end

    -- Resolves the event's config and remotes from the live game; nil while the game does not have them (nothing is invented).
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
            folder = Workspace:FindFirstChild(gameCfg.LiveFolderName), -- only exists while the event runs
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
                            w = XC.TreeWeight -- goblins at the tree are the ones hurting it
                        end
                        list[#list + 1] = {x = p.X, y = p.Y, z = p.Z, w = w, model = model, hp = type(hp) == "number" and hp or nil}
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

    -- v103: resolved weapon state (set by equipCane; read by swingOnce + the loop status)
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

    -- v103/v149: CandyCane by CaneTier (the marker the game's CandyCane module checks), then the best owned melee. Previously a missing cane meant no fight at all.
    local function equipCane(character, humanoid)
        -- v152: highest-tier owned cane wins (scan character + Backpack; held wins ties) - V1-only players get V1, V2 owners V2, V3 owners V3, regardless of which cane is currently held or first in the Backpack.
        local cane = nil
        do
            local bestTier = -1
            local function consider(t)
                if t and t:IsA("Tool") then
                    local ct = tonumber(t:GetAttribute("CaneTier")) or 1
                    if ct > bestTier then
                        bestTier = ct
                        cane = t
                    end
                end
            end
            if character then
                consider(character:FindFirstChild(XC.WeaponName))
            end
            local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
            if backpack then
                for _, t in ipairs(backpack:GetChildren()) do
                    if t.Name == XC.WeaponName then
                        consider(t)
                    end
                end
            end
        end
        local tool, key, tier, label = cane, XC.WeaponName, 1, XC.WeaponName .. " V1"
        if cane then -- v151: tier always from CaneTier (PreferCaneV2 kept for config compat; a single cane tool leaves nothing to prefer between)
            local ct = tonumber(cane:GetAttribute("CaneTier")) or 1
            if ct >= 3 then
                tier, label = 3, XC.WeaponName .. " V3 (twirl+drones)"
            elseif ct == 2 then
                tier, label = 2, XC.WeaponName .. " V2 (orbit)"
            end
        end
        if not tool then
            for _, name in ipairs({"GoldenPan", "VIPPan", "DevPan", "GoldenSpatula", "Pan", "Spatula"}) do
                local t = findToolAnywhere(name)
                if t then tool, key, tier, label = t, name, 0, name .. " (no cane owned)"; break end
            end
        end
        if not tool then return nil end
        weaponKey, weaponTier, weaponLabel = key, tier, label
        if tool.Parent ~= character then
            humanoid:EquipTool(tool)
            task.wait(0.4) -- the game's Equipped handler needs this long to set the swing up
        end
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

    -- the Auto path gives up on the direct swing step by step: first a later Hit, then the game's own swing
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

    -- looks at the targeted goblins a moment later: any HP drop (or a goblin that is gone) means the swing was accepted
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
            return -- HP is not readable: nothing to judge
        end
        task.delay(wait, function()
            if not (xmasRunning and run == xmasRun and not isStale()) then
                return
            end
            local accepted = false
            for model, hp in pairs(before) do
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
                    accepted = true
                end
                local ring = stats.xmas.rings[ringOfModel[model]]
                if ring then
                    ringRecord(ring, took)
                end
            end
            onVerdict(run, accepted)
        end)
    end

    local function pickTargets(goblins, root, swingNumber)
        local pos = root.Position
        local dx, dz = lookOf(root)
        local list = {}
        local probe = swingNumber % XC.ProbeEvery == 0
        local probed = {}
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
                covered = boxCovers(pos.X, pos.Y, pos.Z, dx, dz, g.x, g.y, g.z)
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
                return (a.hp or 20) < (b.hp or 20) -- nearly dead ones first
            end)
            for i = #list, XC.MaxHitsPerSwing + 1, -1 do
                list[i] = nil
            end
        end
        return list
    end

    -- bands the server accepted / judged, for the Events tab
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
            tool:Activate() -- the game's own handler sends the swing and a Hit for everything in its box
            S.hitMsgs += #targets
            scheduleVerdict(run, r, targets, 0.45 + ping * 2)
            return
        end
        local delayS = XC.HitDelays[delayIndex] or 0
        S.hitDelay = delayS
        local guid = HttpService:GenerateGUID(false)
        r.swing:FireServer(weaponKey, guid)   -- v103: resolved weapon (CandyCane / Pan / Spatula...) instead of hardcoded cane
        local function sendHits()
            if not (xmasRunning and run == xmasRun) then
                return
            end
            for i = 1, #targets do
                local model = targets[i].model
                if model.Parent then
                    r.hit:FireServer(model, "melee", weaponKey, guid)   -- v103: resolved weapon key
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
        local nextShoot = 0 -- v150: SnowPistol timer (independent of the swing timer)
        -- session 25: lock-step follow state (replaces the teleport planner + tree post)
        local followTarget = nil        -- goblin model being followed
        local followDir = nil           -- its last run direction (horizontal unit Vector3)
        local followSince = 0
        local lastStepAt = os.clock()
        local planBest, planAt, planAdoptedAt = nil, 0, 0  -- v149: adopted stand spot + last planSpot time + adoption time (10Hz recompute with hysteresis)
        local lastTwirlSent = 0          -- v149: twirl keepalive send spacing
        local lastFollowPos = setmetatable({}, {__mode = "k"}) -- model -> {pos, at}, for run-direction sampling

        local function finishFight() -- the one cleanup path: used when the goblins are gone and when the feature stops
            if haveLock then
                local _, humanoid, root = getCharacterParts()
                if humanoid then
                    pcall(function()
                        humanoid:UnequipTools()
                    end)
                end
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
                stats.eventLock.goblinFolder = r.folder.Name -- session 25: the hard lock watches this folder for live goblins
            end
            local goblins = collectGoblins(r)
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
                -- session 24: an Ang Pao/Gift Rain outranks the fight (its drops despawn);
                -- step aside and rejoin the fight once the rain turn is done
                finishFight()
                S.status = "yielded to a rain"
                task.wait(0.5)
                continue
            end

            local character, humanoid, root = getCharacterParts()
            if not character then
                S.status = "no character"
                if haveLock then -- dead or respawning: give the other features their turn back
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
                planBest, planAt, planAdoptedAt, lastTwirlSent = nil, 0, 0, 0 -- v149
                if not active() then
                    break
                end
            end
            if not tool or tool.Parent ~= character then
                tool = equipCane(character, humanoid)
                if not tool then
                    S.status = "no melee weapon in the Backpack"   -- v103: cane preferred (V2>V1), any owned melee falls back
                    task.wait(1)
                    continue
                end
                character, humanoid, root = getCharacterParts()
                if not root then
                    continue
                end
            end

            -- v151: re-read cane tier every tick - transform/upgrade changes CaneTier (and GunsOut) in-hand, and the twirl/shoot gates below must track the tool actually held (V1/V2/V3 alike), not the tier captured at equip time.
            if tool and tool.Name == XC.WeaponName then
                local ct = tonumber(tool:GetAttribute("CaneTier")) or weaponTier
                if ct ~= weaponTier then
                    weaponTier = ct
                    weaponLabel = (ct >= 3 and XC.WeaponName .. " V3 (twirl+drones)") or (ct == 2 and XC.WeaponName .. " V2 (orbit)") or (XC.WeaponName .. " V1")
                end
            end
            -- v103/v149/v151: keep the cane's twirl/Inspect attack alive for EVERY tier (the game's twirl action fires for V1/V2/V3 alike - CandyCane module onAction; server sets the tool's TwirlAt on accepted twirls). Windows from MeleeWeaponConfig.CandyCane: V3 Inspect.Seconds 3.15 (drones Range45/Every0.4 above it), V2 3.8 (orbit Attack Range45/Every0.5), V1 twirl.Seconds 1.2 (spin, local Cooldown 2s). Refire by TwirlAt age (V2/V3 at window-0.5 with >=1s spacing; V1 at window with >=2s spacing, matching the game's own gates) so an ignored refire cannot spam the remote. ADDITIVE server damage on top of our direct swings; positioning stays box-mode (see planSpot call below).
            if tool and tool.Parent == character then
                local twWindow = (weaponTier >= 3 and 3.15) or (weaponTier == 2 and 3.8) or 1.2
                local twAgeLimit = weaponTier >= 2 and (twWindow - 0.5) or twWindow
                local twGap = weaponTier >= 2 and 1 or 2
                local tw = tool:GetAttribute("TwirlAt")
                if os.clock() - lastTwirlSent >= twGap
                    and (type(tw) ~= "number" or Workspace:GetServerTimeNow() - tw > twAgeLimit) then
                    twirlRemote = twirlRemote or Remotes:FindFirstChild("CandyCaneTwirl")
                    if twirlRemote and pcall(function() twirlRemote:FireServer() end) then
                        lastTwirlSent = os.clock()
                        S.twirls = (S.twirls or 0) + 1
                    end
                end
            end

            -- session 25: LOCK-STEP FOLLOW (replaces the teleport planner + tree post, which hopped the
            -- character to a new spot every JumpGap seconds and dropped it out of swing range between hops).
            -- Every frame the character tweens in small CFrame steps (same pattern as the angpao tween mode,
            -- well under the sync guard's 12-stud teleport threshold) to a stand spot just BEHIND one followed
            -- goblin, facing it, so the goblin stays inside the swing box while both move. A teleport happens
            -- only when that spot is farther than FollowTeleportDistance (first contact / far portal spawn).
            local now = os.clock()
            local dt = math.clamp(now - lastStepAt, 0, 0.1)
            lastStepAt = now
            -- run direction per goblin, sampled from consecutive positions
            for _, g in ipairs(goblins) do
                local prev = lastFollowPos[g.model]
                if prev then
                    local age = now - prev.at
                    if age > 0.05 and age < 2 then
                        local move = Vector3.new(g.x - prev.pos.X, 0, g.z - prev.pos.Z)
                        if move.Magnitude > 0.05 and move.Magnitude / age > 0.5 then
                            g.dirx, g.dirz = move.Unit.X, move.Unit.Z
                        end
                    end
                end
                lastFollowPos[g.model] = {pos = Vector3.new(g.x, g.y, g.z), at = now}
            end
            -- follow target (v130: planSpot-driven middle-of-group positioning replaces v103
            -- stand-behind-one-goblin scoring, which chased the cluster edge and whiffed the
            -- stream beside it. planSpot scores per-goblin + 6-stud local-centroid centers x
            -- 8 facings (V1 swing box) or radius-45 coverage (V2 orbit); the character
            -- lock-steps to the best-coverage spot, facing the covered cluster.)
            local curDirX, curDirZ = 0, 1
            if followDir then
                curDirX, curDirZ = followDir.X, followDir.Z
            end
            local cur = {x = root.Position.X, y = root.Position.Y, z = root.Position.Z, dx = curDirX, dz = curDirZ}
            -- v149: planSpot at 10Hz with hysteresis adoption (box mode for every tier: direct
            -- swings at the tuned ~0.14s cadence out-damage the 0.4-0.5s orbit/drone ticks, and
            -- twirl above adds those on top). Recomputing every 0.03s tick cost ~120k box checks
            -- per call at 150 goblins and flipped facing between equal spots (whiffed swings);
            -- now a new candidate replaces the adopted stand only when it beats the CURRENT
            -- spot's score by >= 1 goblin-weight, the current spot covers nothing, or the plan
            -- is older than 0.5s. Between recomputes we keep stepping to the adopted stand.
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
                    S.jumps += 1 -- counts the rare long-range teleports; follow steps are not jumps
                    settleUntil = now + XC.SettleTime + stats.syncGuard.Extra() -- let the server see the new spot before swinging from it
                elseif delta.Magnitude > 0.05 then
                    local stepLen = (XC.FollowSpeed or 60) * math.max(dt, 0.01)
                    local newPos = delta.Magnitude <= stepLen and stand or root.Position + delta.Unit * stepLen
                    root.CFrame = CFrame.lookAt(newPos, Vector3.new(facePoint.X, newPos.Y, facePoint.Z))
                    root.AssemblyLinearVelocity = Vector3.zero
                    root.AssemblyAngularVelocity = Vector3.zero
                end
            end

            now = os.clock()
            if now >= settleUntil and now >= nextSwing then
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
            -- v150: V3 SnowPistol guns (tier>=3, GunsOut). The game's own Activated handler aims at
            -- Mouse.Hit, alternates pistols, and ThrowWeapon-fireOwns a 170-stud/s projectile on a
            -- 0.45s gate; server splash damages up to 5 goblins within 7 studs of impact. Aim
            -- (shared aimState Mouse.Hit spoof) at the densest splash centre among predicted
            -- goblin positions (sampled run direction x WalkSpeed 10 x projectile travel time).
            -- Independent of the swing cooldown above - both damage streams stack.
            if XC.ShootV3 ~= false and weaponTier >= 3 and tool and tool.Parent == character
                and tool:GetAttribute("GunsOut") == true and now >= nextShoot then
                local preds = {}
                for i = 1, #goblins do
                    local g = goblins[i]
                    local dx, dy, dz = g.x - root.Position.X, g.y - root.Position.Y, g.z - root.Position.Z
                    local dist = math.sqrt(dx * dx + dy * dy + dz * dz)
                    if dist <= (XC.ShootRange or 160) then
                        local travel = dist / 170
                        local lead = (g.dirx and 10 * travel) or 0
                        preds[#preds + 1] = {x = g.x + (g.dirx or 0) * lead, y = g.y, z = g.z + (g.dirz or 0) * lead}
                    end
                end
                local bestAim, bestN = nil, 0
                local splashR = XC.SplashRadius or 7
                for i = 1, #preds do
                    local c = preds[i]
                    local n = 0
                    for j = 1, #preds do
                        local o = preds[j]
                        local ex, ey, ez = o.x - c.x, o.y - c.y, o.z - c.z
                        if ex * ex + ey * ey + ez * ez <= splashR * splashR then
                            n += 1
                        end
                    end
                    if n > bestN then
                        bestN = n
                        bestAim = c
                    end
                end
                if bestAim then
                    nextShoot = now + (XC.ShootInterval or 0.45)
                    local hooked = installMouseHook()
                    if hooked then
                        aimState.point = Vector3.new(bestAim.x, bestAim.y, bestAim.z)
                    end
                    if pcall(function() tool:Activate() end) then
                        S.shots = (S.shots or 0) + 1
                    end
                    if hooked then
                        aimState.point = nil
                    end
                end
            end
            if now - (S._statusAt or 0) >= 0.25 then   -- throttled: this loop ticks every 0.03s; the UI label does not need 33 formats/s
                S._statusAt = now
                S.status = string.format("fighting (%s): %d goblins, %d in reach, %s swing every %.2fs | shots %d", weaponLabel, S.alive, S.boxNow, S.path, S.interval, S.shots or 0)   -- v103: weapon shown in status; v150: pistol shots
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

    function api.Events.Xmas.Start()
        if xmasRunning then
            return
        end
        xmasRunning = true
        xmasRun += 1
        stats.eventLock.xmasOn = true -- session 25: while this feature runs, live goblins hard-lock the character to the fight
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
        pcall(function() -- v126: never leave the camera Scriptable after the goblin event
            local camera = Workspace.CurrentCamera
            if camera and camera.CameraType == Enum.CameraType.Scriptable then
                camera.CameraType = Enum.CameraType.Custom
            end
        end)
    end

    function api.Events.Xmas.IsRunning()
        return xmasRunning
    end

    -- Tuner restart after the person changes the swing settings
    function api.Events.Xmas.ResetTuner()
        forcedNative = false
        delayIndex = bestDelayIndex(gameCfg and tonumber(gameCfg.SwingLandAt) or 0.35)
        tuner = newTuner(math.clamp(XC.SwingInterval, XC.MinInterval, XC.MaxInterval))
        stats.xmas.interval = tuner.interval
    end

    -- Checks the pure logic without the game (planner, hit box, tuner against a simulated server)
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
            and results.plannerStaysWhenGood and results.radiusMode and results.emptyList and results.tunerFindsCooldown
            and results.tunerReportsFailure and results.ringBands and results.ringStates and results.ringCanReopen
        return results
    end
end

----------------------------------------------------------------------
-- Admin Abuse: Ang Pao Rain collector, Gift Rain collector, Piso Deals buyer, shop deals buyer, merchant deals buyer
-- Verified from the game's own controllers (GiftRainController, SantaSleighController, PisoController, ShopController,
-- MerchantController) and the live game:
--   Ang Pao Rain (admin command angpaorain): RS.Remotes.GiftRainRemotes {Spawned, Removed, Reward, Collect, GetGifts, Shot, Cutscene}
--     config RS.Modules.GiftRainConfig (PickupRadius 6, ServerPickupSlack 6, RunningAttribute "GiftRainRunning")
--   Gift Rain (admin command giftrain, the Santa sleigh): RS.Remotes.SantaSleighRemotes {Spawned, Removed, Reward, Collect, GetGifts, Confirm, Cutscene}
--     config RS.Modules.SantaSleighConfig (PickupRadius 6, ServerPickupSlack 6, RunningAttribute "SantaSleighRunning", RollSeconds 3)
--   both rains: a record is {Id, Position, From, LaunchAt, LandAt, Flight}; Spawned and GetGifts deliver records, Removed delivers "all" or {Id...}
--     the game itself fires Collect(Id) once the character is within PickupRadius of Position and Workspace:GetServerTimeNow() >= LandAt
--   Gift Rain reward: Reward {Tier, TableName, ...} -> the game's roll UI -> its "GiftConfirm" button -> Confirm:FireServer()
--   Piso Deals event: RS.Remotes.PisoRemotes: GetPisoStock() -> {Items = {{Category, Key, Name, Stock, Price, ...}}, TimeRemaining, IsActive}
--     BuyPisoItem(Category, Key) -> ok, message; PisoRestocked fires on every restock; PisoEventConfig.PISO_PRICE = 1
--   regular shop: RS.Remotes.ShopRemotes: GetShopInfo() -> {Tables, Chairs, Stoves, Paints, Materials, Tiles} lists of
--     {SystemType, Category, Key, Stock}; BuyFurniture(SystemType, Category, Key, Price) -> ok, message; ShopRestocked on restock
--     prices come from TableConfig.Price / ChairConfig.Price / StoveConfig.Price / PaintConfig.Cost / MaterialConfig.Cost / TileConfig.Cost;
--     a tile costs 1 while Workspace:GetAttribute("PisoSaleTiles") is true, unless the tile is a Remover
--   Marcus merchant: RS.Remotes.MerchantRemotes: GetMerchantStock() -> array of {Category, Key, Name, Price, Stock, Owned, ...};
--     BuyMerchantItem(Key) -> ok, message; MerchantStockUpdated fires when the stock changes; Owned items are skipped
-- All of it lives in one closure, because the main chunk is close to Luau's limit of 200 local variables.
----------------------------------------------------------------------
api.AdminAbuse = (function()
    local AA = CONFIG.AdminAbuse
    local Modules = ReplicatedStorage:FindFirstChild("Modules")
    local module = {Rain = {}, Gift = {}, Piso = {}, ShopDeals = {}, MerchantDeals = {}}

    stats.adminRain = {collected = 0, skipped = 0, rejected = 0, hops = 0, standConsumed = 0, stallExits = 0, removedEvent = 0, syncDropped = 0, waiting = 0, status = "idle"}
    stats.adminGift = {collected = 0, skipped = 0, rejected = 0, hops = 0, standConsumed = 0, stallExits = 0, removedEvent = 0, syncDropped = 0, confirmed = 0, waiting = 0, status = "idle"}
    stats.adminPiso = {bought = 0, spent = 0, failed = 0, status = "idle", last = ""}
    stats.adminShop = {bought = 0, spent = 0, failed = 0, status = "idle", last = ""}
    stats.adminMerchant = {bought = 0, spent = 0, failed = 0, status = "idle", last = ""}

    -- InvokeServer that can never hang a loop: returns (pcallOk, firstResult, secondResult) or (false, "timed out")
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

    ------------------------------------------------------------------
    -- One collector for both rains (they share the same remote layout)
    ------------------------------------------------------------------
    local function makeCollector(spec)
        local C = AA[spec.key]
        local S = spec.stats
        local self = {}
        local running, loopAlive, confirmAlive = false, false, false
        local gifts, giftCount = {}, 0          -- [Id] = {Id, Pos, LandAt, skipUntil}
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

        -- the game's own numbers: running attribute, pickup reach, roll time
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
                -- session 25: teach the hard event lock the game's real attribute name for this rain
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
                -- the server accepts PickupRadius + ServerPickupSlack; keep 3 studs of margin for the stand offset
                local reach = cfg.PickupRadius + (type(cfg.ServerPickupSlack) == "number" and cfg.ServerPickupSlack or 0)
                clusterRadius = math.max(cfg.PickupRadius - 1, math.min(C.ClusterRadius, reach - 2)) -- v148: margin 1.5 -> 2 (effective 10.0 of 12: keeps covered neighbours inside server reach despite sync lag)
            end
        end

        -- session 24: true while the game's own event attribute says the rain is live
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

        -- v148 instrumentation: S.removedEvent counts gifts dropped by server Removed events
        -- (consumed OR despawned - server sends the same event for both), S.syncDropped counts
        -- gifts dropped by GetGifts sync (server list no longer has them: consumed/despawned
        -- whose Removed we missed or that expired between syncs). collected (Reward events)
        -- vs standConsumed (covered gifts absent at stand exit) vs removedEvent/syncDropped
        -- together show next rain whether stands actually consume or gifts just despawn.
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

        -- GetGifts is the server's full list: add what is missing, drop what is gone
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

        -- any landed, non-parked gift? (cheap gate for the loop's idle check)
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

        -- v147/v148: greedy stand selection. Candidates are every landed gift's Pos (v148
        -- dropped pair-midpoint candidates: midpoint stands put both gifts at the very edge
        -- of the 12-stud server reach where silent refusals cluster, and at ~0.14s/hop two
        -- certain single hops beat one borderline double). The winning stand covers the most
        -- landed gifts; ties go to the set with the oldest member (despawn urgency - all
        -- members of a 60-drop shot land within ~1.5s of each other, so coverage beats
        -- fine-grained urgency), then to the nearest stand. Returns (centerPos,
        -- coveredGifts) or nil when nothing has landed.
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

        -- v147: sweep ONE stand spot. Teleport (calm.Land, unchanged) -> one frame -> fire the
        -- whole covered set -> resend every ResendGap until every covered gift is consumed
        -- (gone from gifts: Removed landed, or the periodic GetGifts sync dropped it after a
        -- Reward whose Removed was missed), or until no covered gift has been consumed for
        -- StallSeconds, hard-capped by AttemptSeconds per stand. Returns (consumedCount,
        -- leftoverGifts). Cadence basis is the map-angpao pickup (v146), re-measured live on
        -- v618 before this change: teleport->consume ~0.13s median at 33ms ping, usually on
        -- the first send, distance-independent - so dense resends are the whole game and any
        -- per-refusal tax is pure loss: a "still syncing" refusal now costs only a 0.05s
        -- breather (counted in stats.rejected), NOT Backoff+Extra() (Extra pins at its cap
        -- under constant teleports and taxed ~0.47s per refusal in v146). The game's own
        -- controller also fires Collect every 0.4s while we stand within PickupRadius (6),
        -- stacking with our rounds. Duplicate sends of a consumed id credit once (v139).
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
                    break -- nothing consumed for a full stall window: hop on, leftover gets parked by session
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
                        break -- a covered gift paid: Removed is imminent (or, Gift Rain, follows its roll) - restart the round now
                    end
                    if recount() < present then
                        break -- a covered gift was consumed: start the next round on this frame
                    end
                    task.wait()
                end
                local nowPresent = recount()
                if nowPresent < present then
                    present = nowPresent
                    lastProgress = os.clock()
                elseif paid then
                    lastProgress = os.clock() -- paid but not yet Removed: do not let the stall timer abandon this stand
                end
                if present == 0 then
                    break
                end
                if rejected or guard.RejectedSince(sentAt) then
                    S.rejected = (S.rejected or 0) + 1
                    task.wait(0.05) -- sync refusal: breather only (v147: no Backoff+Extra tax, see header)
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
            S.standConsumed = (S.standConsumed or 0) + consumed -- v148: covered gifts absent at stand exit (consumed, despawned, or sync-dropped while standing)
            if stalled then
                S.stallExits = (S.stallExits or 0) + 1
            end
            return consumed, leftover
        end

        -- one collecting turn; the caller holds the movement lock
        local function session()
            local _, _, root = getCharacterParts()
            if not root then
                return 0, 0
            end
            local origin = root.CFrame
            local startedAt = os.clock()
            local collected, failed = 0, 0
            while running and not isStale() do
                -- session 24: while the event is live one turn sweeps everything that has landed
                -- (nothing outranks the rain), otherwise the short cap keeps the lock available
                local cap = eventLive() and (C.ActiveSessionSeconds or C.MaxSessionSeconds) or C.MaxSessionSeconds
                if collected + failed > 0 and os.clock() - startedAt >= cap then
                    break
                end
                local _, _, nowRoot = getCharacterParts()
                if nowRoot ~= root then
                    return collected, failed  -- respawned: nothing to restore
                end
                -- v147: greedy best-coverage stand, then sweep it (see bestStand/pickupStand).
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
                    task.wait(0.05) -- session 35: was 0.2 (retry latency after a lost movement queue)
                end
            end
            loopAlive = false
            S.waiting = giftCount
            S.status = "stopped"
            log(spec.label .. " collector stopped. paid=" .. S.collected .. " skipped=" .. S.skipped)
        end

        ----------------------------------------------------------------
        -- Gift Rain reward confirmation (only when spec.autoConfirm)
        -- The game rolls the reward for RollSeconds, shows its "GiftConfirm" button and fires Confirm when it is pressed.
        -- The button is pressed through its own Activated connections, so the game's reveal queue moves on by itself;
        -- Confirm is only fired directly when the game never built the button (no reveal UI at all).
        ----------------------------------------------------------------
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
            -- session 25: while this collector runs, its live attribute hard-locks the character to it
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

    ------------------------------------------------------------------
    -- Piso Deals: buy every event item that costs 1..CONFIG.AdminAbuse.Piso.MaxPrice
    ------------------------------------------------------------------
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

    -- one pass over a stock list; shouldStop() ends it early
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
                        failures = {}  -- retried after RetryDelay (for example once cash is back)
                    else
                        waitFor = math.clamp((tonumber(stock.TimeRemaining) or 0) + 1, 1, PC.MaxWait)
                    end
                end
            end
            pisoSleep(waitFor)
            if pisoRestocked then
                task.wait(0.3)  -- let the server finish its restock before reading the list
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

    -- one manual pass (the UI button); returns bought, failed, note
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

    ------------------------------------------------------------------
    -- Regular shop deals: buy every item in all six categories priced 1..SC.MaxPrice.
    -- Prices come from the same config modules the game's ShopController reads, and a tile costs 1
    -- while Workspace.PisoSaleTiles is true (the Tiles â‚±1 Sale), unless it is a Remover tile.
    ------------------------------------------------------------------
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

    -- one pass over the shop lists; shouldStop() ends it early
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
                task.wait(0.3)  -- let the server finish its restock before reading the lists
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

    -- one manual pass (the UI button); returns bought, failed, note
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

    ------------------------------------------------------------------
    -- Marcus merchant event: buy every merchant item priced 1..MC.MaxPrice
    -- GetMerchantStock returns {Category, Key, Name, Price, Stock, Owned, ...}; Owned items are skipped.
    ------------------------------------------------------------------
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

    -- one pass over the merchant stock; returns bought, failed, stockCount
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
                task.wait(0.3)  -- let the server finish its update before reading the stock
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

    -- one manual pass (the UI button); returns bought, failed, note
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
        module.Gift.Stop()
        module.Piso.Stop()
        module.ShopDeals.Stop()
        module.MerchantDeals.Stop()
    end

    -- for tests: build a collector against fake remotes (spec.remotesOverride) without touching the real game
    module.Internal = {MakeCollector = makeCollector, Invoke = invoke}

    return module
end)()

----------------------------------------------------------------------
-- Auto quests: claims every finished quest and chest, and does whatever the open quests ask for
-- Verified live (Christmas quests, place 116497287371701):
--   RS.Remotes.ChristmasQuestRemotes: GetQuests (RF) -> {Quests = {{Id, Name, Goal, Progress, Claimed, Points, Angpao, Unit?}},
--     Chests = {{Points, Angpao, Claimed}}, Points = weekly points, DailyResetIn, WeeklyResetIn}; QuestsUpdated (RE) pushes the same table
--   ClaimQuest:InvokeServer(id) / ClaimChest:InvokeServer(index) -> accepted, message, newState (the game's own claim() reads exactly this)
--   claimable quest = Progress >= Goal and not Claimed; claimable chest = Points <= state.Points and not Claimed
--   RS.Modules.ChristmasQuestConfig.GetQuest(id).Stat -> Serve, Dishes, Ihaw, Runaway, AngpaoPickup, Trash, Playtime
--   progress is counted by the server while the normal restaurant work is done, so "doing" a quest = running the matching feature
--   Trash: Workspace.GlobalTrashSpawner.<Type>.<Part>.Proximity (attribute IsTrash, HoldDuration 2.2, MaxActivationDistance 5);
--   standing ~3.6 studs away with the camera on it, InputHoldBegin makes it fire Triggered and the Trash quest counts it
-- Halloween uses the same remote shapes (HalloweenRemotes, gate: ReplicatedStorage attribute HalloweenActive) but its event was
-- not running when this was written, so that path is untested. Halloween "Candy" quests (candy from customers) cannot be automated.
----------------------------------------------------------------------
CONFIG.AutoQuest = {
    Enabled = false,           -- v136: quest options all off by default (user request); module only runs when an option is on
    ClaimQuests = false,       -- claim every finished quest (off by default)
    ClaimChests = false,       -- claim every chest whose weekly points are reached (off by default)
    DoQuests = false,          -- switch on the helper features the open quests need, and off again when they are done (off by default)
    CollectTrash = false,      -- sweep up trash for Trash quests (off by default)
    UseGrocery = false,        -- Serve, Dishes and Ihaw quests also switch on "Auto buy ingredients" (it spends Cash) (off by default)
    PollSeconds = 20,          -- full re-read of the quest list even without a server push
    Tick = 1,                  -- seconds between evaluations
    InvokeTimeout = 8,         -- a remote call that does not answer within this is abandoned
    ReadRetrySeconds = 5,      -- wait before re-reading after a failed read
    ClaimRetrySeconds = 6,     -- wait before retrying a refused claim
    ClaimMaxFailures = 4,      -- refused claims of one quest/chest before the slow retry below
    ClaimSlowRetry = 60,
    ClaimGap = 0.6,            -- pause after each claim request: the server refuses a claim that follows another one too closely
    ClaimDebounceRetry = 1,    -- retry delay after the server's "Please wait a moment!"
    Trash = {
        SpawnerName = "GlobalTrashSpawner",
        PromptAttribute = "IsTrash",
        CounterAttribute = "Permit_TrashCollected", -- LocalPlayer attribute that goes up by 1 per collected trash (verified live)
        StandOffset = Vector3.new(0, 3, 2),        -- 3.6 studs from the prompt part; the prompt reaches 5
        CameraOffsets = {Vector3.new(0, 4, 6), Vector3.new(6, 4, 0), Vector3.new(0, 4, -6), Vector3.new(-6, 4, 0)},
        SettleTime = 0.2,          -- pause after the teleport so the server sees the new position
        AimSettle = 0.2,           -- the camera stays on the new aim this long before the hold begins
        BeginConfirm = 0.6,        -- seconds to wait for the hold to register
        HoldPadding = 0.3,         -- wait this long past HoldDuration for the trigger
        TriggerGrace = 0.6,
        MaxPerTrip = 5,            -- trash collected in one turn of the movement lock
        MaxFailuresPerTrip = 2,
        SkipSeconds = 20,          -- a trash that could not be collected is left alone this long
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
    local started = {}      -- helper feature id -> true: switched on by this module, so this module may switch it off again
    local suppressed = {}   -- helper feature id -> true: switched off by hand while a quest wanted it; left alone until no quest wants it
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

    -- InvokeServer in its own thread so a call that never answers cannot freeze the loop.
    -- Returns the pcall flag followed by the remote's own return values.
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

    ------------------------------------------------------------------
    -- Quest data
    ------------------------------------------------------------------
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

    ------------------------------------------------------------------
    -- Claiming
    ------------------------------------------------------------------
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
            -- the server's short claim cooldown, not a real refusal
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

    -- force = claim even when the auto-claim switches are off (the "claim now" button)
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

    ------------------------------------------------------------------
    -- What the open quests need
    ------------------------------------------------------------------
    local function whole(n)
        return tostring(math.floor((tonumber(n) or 0) + 0.5))
    end

    -- fills lines and the wanted-feature set; returns true while an open Trash quest exists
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

    ------------------------------------------------------------------
    -- Trash sweeper (hold-prompt on the world's trash, through the movement lock)
    ------------------------------------------------------------------
    local function borrowCamera(from, to)
        local camera = Workspace.CurrentCamera
        if not camera then
            return
        end
        if not savedCamera then
            savedCamera = {type = camera.CameraType == Enum.CameraType.Scriptable and Enum.CameraType.Custom or camera.CameraType, cframe = camera.CFrame} -- v126 anti-poison: never save Scriptable as the restore type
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

    -- "ok", "gone" (somebody else took it), "never started", "timeout", "no character" or "stopped"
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
                -- the server only accepts the hold inside the prompt's activation distance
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
            -- the player's own counter is the proof; a trigger that the counter did not see still counts as collected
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
                    break -- give the other features their turn, the next turn continues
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

    ------------------------------------------------------------------
    -- Main loop
    ------------------------------------------------------------------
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

    ------------------------------------------------------------------
    -- Public API
    ------------------------------------------------------------------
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

    -- re-reads every active quest list and claims everything claimable, whatever the auto-claim switches say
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

----------------------------------------------------------------------
-- Layout modes: Starter / Restore / Best furniture (Dining tables + chairs)
-- Verified live on this build:
--   Remotes.PlaceFurnitureEvent:FireServer(tableModel, "Tables"|"Chairs"|"TableTop", itemName, "Dining", decoIndex|nil)
--   RemoveFurnitureEvent:FireServer(tableModel, "TableTop", "Dining", decoIndex)   (from CustomizeDiningController)
--   session 18: NOT position dependent in practice: accepted at up to 61 studs with no teleport and no movement lock; the server drops calls sent
--   faster than ~0.15s apart (0.04s gap -> 7 of 17 applied) and ignores any swap (chair or table) while customers are seated at the table;
--   a call right after another feature's teleport can still answer "Movement is still syncing", so every placement is verified and resent
--   state: <owner plot>.DiningPlot1.TableN.{CurrentTable, CurrentChair, CurrentDeco1..3}/<item>  attribute OriginalItemName
--   stock: LocalPlayer.FurnitureInventory["<Category>_<Item>"].Value (placed items are not counted in it)
--   stats: FurnitureConfig.GetItemConfig("Dining", category, item) -> LuckBonus, TipChanceBonus|TipPercentBonus, RunawayReduction, Stars
--   TableTop items have no stat fields, so Starter and Best never touch them; Restore only puts them back if they differ
-- Backups and logs: Karinderya_AutoQuest/layout/ (snapshot_restore.json = the layout Restore returns to)
----------------------------------------------------------------------
CONFIG.Layout = {
    Folder = "Karinderya_AutoQuest/layout",
    StandOffset = Vector3.new(0, 4, 4),
    -- Session 18: remote-first. Placements are sent from wherever the character stands (no teleport, no movement lock).
    SendGap = 0.2,            -- seconds between two sends (0.15 and up applied 100%, 0.10 dropped some, 0.04 dropped most)
    VerifySeconds = 0.8,      -- how long a placement may take to show up on the plot before it is sent again (measured latency ~0.08s)
    Retries = 6,              -- sends per placement
    Poll = 0.05,
    OccupiedWait = 300,       -- seconds a table with seated customers is waited for; swaps there are ignored by the server, so each
                              -- one is applied the moment its table empties (nothing is locked while waiting)
    HoldAssign = true,        -- while a table waits, Auto assign prefers other seats so it empties sooner (needs the seat entry to name the table)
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

    -- rank key {luck, tip, runaway reduction, stars}; chairs call the tip field TipPercentBonus, tables TipChanceBonus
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
    -- one item per table for a category; the pool is stock plus what is already placed, so a swap can reuse its own item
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
            local placed = itemsIn(tbl, folderName)[1] -- one stock unit per table, also for chairs (one call sets both; verified from the stock log)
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

    -- Tables that wait for their customers to leave; Auto assign reads this (stats.layoutHold) to seat new customers elsewhere.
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

    -- wanted[tableName] = {Tables = name, Chairs = name, deco = {n1, n2, n3}}; only differing parts are sent.
    -- One loop paces the sends, verifies each on the plot, resends the ones that did not land, and applies the jobs of a seated table
    -- the moment it empties. The character is never moved and the movement lock is never taken.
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
                    -- nothing can go out: either every open job waits for a seated table, or its item is not in stock (yet)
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

    -- Starter: lowest-stat owned tables and chairs everywhere (a true reset does not exist in the game; no reset remote was found)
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

    -- Best: highest luck, then tip, then runaway reduction, from the stock that is owned
    function module.Best()
        return run("best", function(dining)
            local snap = snapshot(dining)
            saveJson("snapshot_before_best_" .. snap.takenAt .. ".json", snap)
            fileLog("before best: " .. totals(dining))
            return summary(apply(dining, wantedFromPicks(dining, false)), nil, dining)
        end)
    end

    -- Restore: back to snapshot_restore.json, then compares every table, chair and tabletop slot with it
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

    -- Chosen (v127): user picks one table + one chair design; every table/chair swaps to the picks (stock permitting)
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

    -- Catalog (v127): [{name, stars, stock}] for UI dropdowns; stock = inventory count only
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

-- Plot selection: "own", "hired" or "both" (alternates between the two in time slices).
-- A switch is made only while holding the movement lock, so no feature is in the middle of a trip.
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

    -- Everything the features cached about "the" plot is dropped; they rebuild it from the new plot.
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
                    lastFlip = os.clock() - math.max(0, P.SliceSeconds - 2)  -- retry in about 2 seconds
                end
            end
            task.wait(0.25)
        end
    end

    function M.GetMode()
        return P.Mode
    end

    -- The plot the features work in right now.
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

----------------------------------------------------------------------
-- Auto shop: paints, materials, tables and chairs, only the ticked ones (Shop tab)
-- Verified on the live game:
--   ShopRemotes.GetShopInfo:InvokeServer() -> {Paints = {{SystemType, Category, Key, Stock}, ...}, Materials = {...}, Tables = {...}, Chairs = {...}}, secondsUntilRestock
--   ShopRemotes.BuyFurniture:InvokeServer(SystemType, Category, Key, Price) -> true, "Successfully purchased Blue Paint!" | false, "Item is out of stock!"
--   Price = PaintConfig[Key].Cost / MaterialConfig[Key].Cost / TableConfig[Key].Price / ChairConfig[Key].Price. One real purchase
--   worked from 186 studs away, so the shop does not have to be visited. Only the tables and chairs with Hidden ~= true are shown,
--   matching the 20 + 20 items the shop sells; the colour variants are separate keys (ButterflyTableBlue, CloudTablePink, ...).
--   ShopRestocked (RemoteEvent) fires on every restock.
----------------------------------------------------------------------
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

    -- Table and chair colour variants are separate shop keys (ButterflyTableBlue, CloudTablePink, ...).
    -- FurnitureVariants groups them and gives each one its swatch colour; plain items have no group.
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

    -- one shared restock listener, connected only while a category is running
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
                    task.wait(0.5) -- let the server finish its restock before the list is read
                end
            end
        end

        -- starts or ends the loop when the on/off state changed, and wakes a sleeping loop after every change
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

        -- every item of the config in shop order: {Key, Name, Cost, Color, Rarity, Order}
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
    api.Layout.Stop() -- abort a running layout change first
    api.AutoQuest.Stop() -- first, so it cannot restart a feature while everything is being stopped
    api.Reroll.Stop()
    api.WakeBot.Stop()
    api.Angpao.Stop()
    api.Trident.Stop()
    api.Kitchen.Stop()
    api.Softdrink.Stop()
    api.Ihaw.Stop()
    api.ManualCook.Stop()
    api.SantaGift.Stop()
    api.Grocery.Stop()
    api.Shop.StopAll()
    api.Garbage.Stop()
    api.Wash.Stop()
    api.Carol.Stop()
    api.Events.Xmas.Stop()
    api.AdminAbuse.StopAll()
    pcall(function() -- v126: safety unstick if a camera borrow was interrupted
        local c = Workspace.CurrentCamera
        if c and c.CameraType == Enum.CameraType.Scriptable then
            c.CameraType = Enum.CameraType.Custom
        end
    end)
    task.spawn(stats.calm.Flush, true) -- everything stopped: put the character back where it was before the trips
end

----------------------------------------------------------------------
-- UI (X closes it, the toggle key shows and hides it)
----------------------------------------------------------------------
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
local windWindow = nil   -- v104: WindUI window handle (destroyed by destroyUi alongside the custom UI)
local floatGui = nil     -- v104: mini floating restore button Gui (shown when the WindUI window is hidden and no native pill is showing)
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
    if windWindow then   -- v104: also tear down the WindUI window
        pcall(function()
            windWindow:Toggle(true)   -- v104: un-minimize first so Destroy tears down the live window (a pill-state window can survive Destroy otherwise)
        end)
        pcall(function()
            windWindow:Destroy()
        end)
        windWindow = nil
    end
    if floatGui then   -- v104: floating restore button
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
    -- v103 UI restyle: deeper glassy darks, warm gold accent (karinderya warmth), wider/taller window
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
    local SEARCH_H = 30 -- v103 UI: search row between tabs and body
    local BODY_TOP = TITLE_H + TAB_H + SEARCH_H + 16
    local STATUS_WIDTH = WIDTH - 16 - 6 - 76 -- row width minus the pill area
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
    gui.Enabled = U.StartVisible and U.Library ~= "windui"   -- v104: when WindUI is selected, keep the custom chrome hidden from the first frame (it only exists as fallback scaffolding now); re-enabled below if WindUI fails
    gui.IgnoreGuiInset = true -- window coordinates start at the real screen corner, so the top corners are reachable too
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

    ------------------------------------------------------------------
    -- Title bar: title, running badge, minimize, close (drag here)
    ------------------------------------------------------------------
    local titleBar = Instance.new("Frame")
    titleBar.Name = "TitleBar"
    titleBar.Size = UDim2.new(1, 0, 0, TITLE_H)
    titleBar.BackgroundColor3 = C.BAR
    titleBar.BorderSizePixel = 0
    titleBar.Parent = frame
    addCorner(titleBar, 12)
    local titleAccent = Instance.new("Frame") -- v103 UI: gold pinstripe under the title bar
    titleAccent.Name = "TitleAccent"
    titleAccent.Size = UDim2.new(1, 0, 0, 2)
    titleAccent.Position = UDim2.new(0, 0, 1, -2)
    titleAccent.BackgroundColor3 = C.ACCENT2
    titleAccent.BorderSizePixel = 0
    titleAccent.Parent = titleBar
    makeLabel(titleBar, "Karinderya v105", UDim2.new(0, 210, 1, 0), UDim2.new(0, 14, 0, 0), Enum.Font.GothamBold, 15, C.TEXT)   -- v104: plain title matches the WindUI window; v105: master-toggle sync bugfix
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
        gui.Enabled = false -- features keep running; the toggle key brings the window back
    end))

    -- Dragging: grab the title bar or the footer line. Positions are plain pixel offsets inside the ScreenGui (UIScale scales
    -- the window size, not its position) and the window is always kept fully on screen, so every corner can be reached.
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
            env.KarinderyaWorkersUiPos = {x = x, y = y} -- remembered when this script is loaded again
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
                endDrag() -- the button was released outside the window or the game lost focus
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
    table.insert(uiConnections, gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(keepOnScreenSoon)) -- screen resized
    table.insert(uiConnections, frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(keepOnScreenSoon)) -- window size, minimize, scale

    ------------------------------------------------------------------
    -- Tabs, pages, footer
    ------------------------------------------------------------------
    local TAB_NAMES = {"Home", "Karinderya", "Simple Mode", "Manual Mode", "Quests", "Workers", "Outdoors", "Events", "Shop", "Admin Abuse", "Tools"}
    local TAB_LABELS = {Karinderya = "Spot", Outdoors = "Out", ["Admin Abuse"] = "Admin"}   -- v103 UI: short tab captions (internal page names unchanged)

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

    -- v103 UI: feature search box (filter/jump logic wired after the page system exists, below)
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
            local ul = button:FindFirstChild("Underline")   -- v103 UI: gold underline on the active tab
            if ul then ul.Visible = on end
        end
        for _, refresh in ipairs(pageRefreshers[name]) do
            pcall(refresh)
        end
    end

    -- v103 UI: feature search + collapsible-section visibility (one applier owns row visibility).
    -- collapsedByPage is filled by the post-build pass at the bottom of buildUi; until then (and for any
    -- page it misses) refreshPageVisibility falls back to plain search filtering over direct children.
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
        for _, pageName in ipairs(TAB_NAMES) do   -- v103 UI: deterministic jump order (tab order, not hash order)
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

    -- tab widths follow the label width, so the longer "Admin Abuse" label fits next to the others
    local TAB_TEXT_SIZE = 11
    local tabWidths = {}
    do
        local weights, total = {}, 0
        for _, name in ipairs(TAB_NAMES) do
            local okSize, bounds = pcall(TextService.GetTextSize, TextService, TAB_LABELS[name] or name, TAB_TEXT_SIZE, Enum.Font.GothamMedium, Vector2.new(1000, 100))   -- v103 UI: measure the short caption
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
        button.Text = TAB_LABELS[name] or name   -- v103 UI: short caption, internal page name unchanged
        button.Font = Enum.Font.GothamMedium
        button.TextSize = TAB_TEXT_SIZE
        button.TextColor3 = C.SUB
        button.Parent = tabBar
        addCorner(button, 8)
        local underline = Instance.new("Frame")   -- v103 UI: gold active-tab underline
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
        searchBox.Visible = not minimized   -- v103 UI
        body.Visible = not minimized
        footer.Visible = not minimized
        frame.Size = UDim2.fromOffset(WIDTH, minimized and TITLE_H or HEIGHT)
        minButton.Text = minimized and "+" or "-"
    end))

    ------------------------------------------------------------------
    -- Building blocks
    ------------------------------------------------------------------
    local function makeSection(page, text)
        local label = makeLabel(page, string.upper(text), UDim2.new(1, 0, 0, 22), UDim2.new(), Enum.Font.GothamBold, 11, C.SUB)
        label.Name = "SectionHeader"   -- v103 UI: the collapsible-sections post-pass groups controls under this header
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
        local rowStroke = Instance.new("UIStroke")   -- v103 UI: subtle row border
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
        local rowStroke = Instance.new("UIStroke")   -- v103 UI: subtle row border (stepper rows)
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

    ------------------------------------------------------------------
    -- Features (one entry per switch; the master switch and the badge count these)
    ------------------------------------------------------------------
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
                    how = "auto | thrown " .. t.thrown .. " | swung " .. t.swings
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
            id = "simpleall", -- v109 fix: explicit id (not in FEATURE_ORDER, so the id-assignment loop never sets it; makeRow concatenates spec.id)
            title = "Auto all (Simple mode)",
            isOn = function() -- v111b: call api.* directly (FEATURES self-reference is nil in this scope - root cause of dead masters)
                return (api.Assign.IsRunning and api.Assign.IsRunning())
                    or (api.Serve.IsRunning and api.Serve.IsRunning())
                    or (api.Softdrink.IsRunning and api.Softdrink.IsRunning())
                    or (api.Ihaw.IsRunning and api.Ihaw.IsRunning())
            end,
            setOn = function(on)
                log("Auto all (Simple mode) clicked -> " .. (on and "ON" or "OFF"))
                if on then
                    CONFIG.AssignFilter.AssignAll = true; CONFIG.AssignFilter.SelectedOnly = false -- v129/v130: master ON re-enables Assign-all (selected-only off)
                    pcall(api.Assign.Start); pcall(api.Serve.Start); pcall(api.Softdrink.Start); pcall(api.Ihaw.Start); pcall(api.Wash.Start); pcall(api.Grocery.Start)
                else
                    CONFIG.AssignFilter.AssignAll = false; CONFIG.AssignFilter.SelectedOnly = false -- v128/v130: master OFF disables assign modes
                    pcall(api.Assign.Stop); pcall(api.Serve.Stop); pcall(api.Softdrink.Stop); pcall(api.Ihaw.Stop); pcall(api.Wash.Stop) -- v111c: master OFF also disables Wash
                    task.delay(0.8, function() -- v111e: only if still off (spam-click back ON must not lose Wash)
                        if not (api.Assign.IsRunning and api.Assign.IsRunning()) and not (api.Serve.IsRunning and api.Serve.IsRunning()) and not (api.Softdrink.IsRunning and api.Softdrink.IsRunning()) and not (api.Ihaw.IsRunning and api.Ihaw.IsRunning()) then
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
                return n .. " of 4 running"
            end,
        },
        manualall = {
            id = "manualall", -- v109 fix: explicit id (not in FEATURE_ORDER)
            title = "Auto all (Manual mode)",
            isOn = function() -- v111b: api.* directly (see simpleall note)
                local mc = api.ManualCook.IsRunning and api.ManualCook.IsRunning()
                return mc or (CONFIG.ManualCook.Scoop and mc) or (CONFIG.ManualCook.Bussing and mc) or (api.Ihaw.IsRunning and api.Ihaw.IsRunning())
            end,
            setOn = function(on)
                log("Auto all (Manual mode) clicked -> " .. (on and "ON" or "OFF"))
                if on then
                    CONFIG.AssignFilter.AssignAll = true; CONFIG.AssignFilter.SelectedOnly = false -- v129/v130: master ON re-enables Assign-all (selected-only off)
                    CONFIG.ManualCook.Scoop = true
                    CONFIG.ManualCook.Bussing = true
                    pcall(api.ManualCook.Start); pcall(api.Serve.Start); pcall(api.Wash.Start); pcall(api.Grocery.Start); pcall(api.Ihaw.Start)
                else
                    CONFIG.ManualCook.Scoop = false
                    CONFIG.ManualCook.Bussing = false
                    CONFIG.AssignFilter.AssignAll = false; CONFIG.AssignFilter.SelectedOnly = false -- v128/v130: master OFF disables assign modes
                    pcall(api.ManualCook.Stop); pcall(api.Serve.Stop); pcall(api.Ihaw.Stop); pcall(api.Wash.Stop) -- v111c/d/f: master OFF disables Wash (+Serve/Ihaw, mirroring their toggles)
                    task.delay(0.8, function() -- v111e: only if still off (spam-click back ON must not lose Wash)
                        local mc = api.ManualCook.IsRunning and api.ManualCook.IsRunning()
                        if not mc and not CONFIG.ManualCook.Scoop and not CONFIG.ManualCook.Bussing and not (api.Ihaw.IsRunning and api.Ihaw.IsRunning()) then
                            pcall(api.Wash.Stop)
                        end
                    end)
                end
            end,
            getText = function()
                local mc = api.ManualCook.IsRunning and api.ManualCook.IsRunning()
                local n = 0
                if mc then n += 1 end
                if mc and CONFIG.ManualCook.Scoop then n += 1 end
                if mc and CONFIG.ManualCook.Bussing then n += 1 end
                if api.Ihaw.IsRunning and api.Ihaw.IsRunning() then n += 1 end
                return n .. " of 4 running"
            end,
        },
        _simple = {assign = true, serve = true, softdrink = true, ihaw = true}, -- v109 fix: sets live IN the literal (post-assignment evidently not visible to WindUI-build closures in one reload path)
        _manual = {manualcook = true, servedish = true, pickupdirty = true},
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
        manualcook = {
            title = "Auto cook (manual mode)",
            isOn = function() return api.ManualCook.IsRunning() end,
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
            isOn = function() return CONFIG.ManualCook.Scoop and api.ManualCook.IsRunning() end,
            setOn = function(on)
                CONFIG.ManualCook.Scoop = on
                if on then
                    api.Serve.Start()
                else
                    api.Serve.Stop()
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
            isOn = function() return CONFIG.ManualCook.Bussing and api.ManualCook.IsRunning() end,
            setOn = function(on)
                CONFIG.ManualCook.Bussing = on
                if on then
                    api.Wash.Start()
                else
                    api.Wash.Stop()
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
    local FEATURE_ORDER = {"reroll", "wake", "angpao", "trident", "assign", "serve", "softdrink", "ihaw", "manualcook", "servedish", "pickupdirty", "grocery", "garbage", "wash", "santagift", "carol", "xmas", "adminrain", "admingift", "adminpiso", "adminshop", "adminmerchant"}
    for _, id in ipairs(FEATURE_ORDER) do
        FEATURES[id].id = id
    end
    FEATURES._simple = {assign = true, serve = true, softdrink = true, ihaw = true} -- v108: simple-mode kitchen set
    FEATURES._manual = {manualcook = true, servedish = true, pickupdirty = true} -- v108: manual-mode kitchen set
    FEATURES._npcTemplates = function() -- v114: sorted NPC template names (NPCConfig.Types) + one-time all-checked prefill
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
        for _, tn in ipairs(templates) do -- v126: checklist disabled all by default
            if F.Templates[tn] == nil then
                F.Templates[tn] = false
            end
        end
        return templates
    end
    FEATURES._addNpcFilterWind = function(sec, addToggle, shopSync) -- v114: compact controls (Assign-all toggle + searchable multi-dropdown) into the mode section, right after the Auto-all button
        local templates = FEATURES._npcTemplates()
        addToggle({
            id = "npcassignall",
            title = "Assign all NPCs",
            isOn = function() return CONFIG.AssignFilter.AssignAll == true end,
            setOn = function(on)
                CONFIG.AssignFilter.AssignAll = on and true or false
                if on then
                    CONFIG.AssignFilter.SelectedOnly = false -- v130: mutually exclusive
                    pcall(api.Assign.Start) -- v132: engaging on also starts the assign loop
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
                    CONFIG.AssignFilter.AssignAll = false -- v130: mutually exclusive
                    pcall(api.Assign.Start) -- v132: engaging on also starts the assign loop
                end
            end,
            getText = function()
                return CONFIG.AssignFilter.SelectedOnly == true and "only checked NPCs assigned, others rejected" or "off"
            end,
        })
        local dropValues = templates -- v125: no "All" pseudo-entry (user request)
        local populating = true -- v118: suppress All-clear semantics for init/Select-populate callbacks
        local dd = sec:Dropdown({
            Title = "NPCs to assign",
            Desc = "Selected = assign; unselected = rejected (when Assign all is off)",
            Values = dropValues,
            Multi = true, -- v114d: no initial Value (shopSync populates selection from Templates)
            AllowNone = true, -- v127: empty selection allowed (deselecting the last NPC); earlier crash in this area was the adapter bug, not this flag
            Callback = function(selected)
                if type(selected) ~= "table" then
                    return -- v114e: ignore init/no-arg callbacks (would wipe the checklist)
                end
                local F = CONFIG.AssignFilter
                if type(F.Templates) ~= "table" then
                    F.Templates = {}
                end
                if populating then -- v118: build-time callbacks plain-apply, never clear-all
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
                log("NPC filter select: n=" .. #selected) -- v117 debug trail
                if dd and type(dd.Close) == "function" then -- v132: close only (Escape fallback removed - it opened Roblox settings)
                    pcall(function() dd:Close() end)
                    task.delay(0.35, function() pcall(function() dd:Close() end) end)
                end
                if CONFIG.AssignFilter.SelectedOnly == true then
                    pcall(api.Assign.Start) -- v132: engaging the filter also starts the assign loop
                end
            end,
        })
        -- v126: (removed all-true re-prefill - checklist now defaults all-unchecked by user request)
        if dd then -- populate visual selection (init callback may have emptied it)
            local checkedNow = {}
            for _, tn in ipairs(templates) do
                if CONFIG.AssignFilter.Templates[tn] then
                    checkedNow[#checkedNow + 1] = tn
                end
            end
            pcall(function() dd:Select(checkedNow) end)
            populating = false
        end
        -- v125: highlight watcher removed (user: bring back native highlights)
        if shopSync and dd then
            local items = {}
            for _, tn in ipairs(templates) do
                items[#items + 1] = {Key = tn, Name = tn}
            end
            shopSync[#shopSync + 1] = {items = items, module = {IsItem = function(k) return CONFIG.AssignFilter.Templates[k] == true end}, el = dd, lastKey = ""}
        end
    end
    FEATURES._addNpcFilter = function(addToggle) -- v113: shared NPC-filter rows for both mode tabs (Assign all + per-template checklist bound to CONFIG.AssignFilter); v114: templates via _npcTemplates
        local templates = FEATURES._npcTemplates()
        addToggle({
            id = "npcassignall",
            title = "Assign all NPCs",
            isOn = function() return CONFIG.AssignFilter.AssignAll == true end,
            setOn = function(on)
                CONFIG.AssignFilter.AssignAll = on and true or false
                if on then
                    CONFIG.AssignFilter.SelectedOnly = false -- v130: mutually exclusive
                    pcall(api.Assign.Start) -- v132: engaging on also starts the assign loop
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
                    CONFIG.AssignFilter.AssignAll = false -- v130: mutually exclusive
                    pcall(api.Assign.Start) -- v132: engaging on also starts the assign loop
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
        Quests = {}, -- v135: no AutoQuest master row (user request); the option toggles below drive the module (any on = running)
        Karinderya = {
            {"Cleanup", {"garbage"}},
            {"Gifts", {"santagift"}},
        },
        ["Simple Mode"] = {
            {"Auto (Simple mode)", {"simpleall", "serve", "softdrink", "ihaw", "wash"}}, -- v128: assign row removed (Auto-all masters drive Assign)
        },
        ["Manual Mode"] = {
            {"Auto (Manual mode)", {"manualall", "manualcook", "servedish", "pickupdirty", "ihaw", "wash"}},
        },
        Shop = {
            {"Ingredients", {"grocery"}},
        },
        Outdoors = {
            {"Collecting and catching", {"angpao", "trident"}},
            {"Events", {"carol"}},
        },
        Events = {
            {"Protect the Christmas Tree", {"xmas"}},
        },
        ["Admin Abuse"] = {
            {"Rain events", {"adminrain", "admingift"}},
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
                    FEATURES._addNpcFilter(function(spec) makeRow(page, spec) end) -- v114: filter rows right under the master (custom parity)
                end
            end
        end
    end

    ------------------------------------------------------------------
    -- v104 UI MIGRATION: WindUI build (CONFIG.UI.Library == "windui")
    -- Full parity with the hand-built UI below, built from the same FEATURES/LAYOUT specs plus every
    -- extra control (steppers->sliders, segmented->dropdowns, checklist->toggles/multi-dropdown,
    -- chips/notes/logboxes->live paragraphs). Runs inside pcall: on ANY failure the half-built custom
    -- chrome above is left intact and the hand-built build continues as automatic fallback. On success
    -- the custom chrome connections are disconnected, its ScreenGui destroyed, and buildUi returns.
    ------------------------------------------------------------------
    if U.Library == "windui" then
        local okWind, windErr = pcall(function()
            local WindUI = nil
            for attempt = 1, 2 do   -- v104: one retry before fallback - a single slow/failed GitHub fetch used to land users on the old UI
                local okW, resW = pcall(function()
                    return loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
                end)
                if okW and resW then WindUI = resW; break end
                if attempt == 1 then task.wait(1) end
            end
            if not WindUI then error("WindUI loadstring returned nil after 2 attempts") end
            windWindow = WindUI:CreateWindow({
                Title = "Karinderya",   -- v104: plain title, no author subtitle (user request)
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
            for _, n in ipairs(TAB_NAMES) do getTab(n) end   -- v104: deterministic sidebar order (pairs(LAYOUT) below is hash-ordered)
            local liveParas, toggleSync, roleSync, shopSync, sliderSync = {}, {}, {}, {}, {}   -- v104: shopSync/sliderSync added for stale-value fixes below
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
                    Callback = function(state) if not toggleSync._lock then pcall(spec.setOn, state) end end, -- v110: programmatic sync (masters) must not fire callbacks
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

            -- Home (created first so it leads the sidebar)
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
                            CONFIG.AssignFilter.AssignAll = true; CONFIG.AssignFilter.SelectedOnly = false -- v133: All features ON re-enables Assign-all-NPCs
                            for _, id in ipairs(FEATURE_ORDER) do
                                if id ~= "reroll" and id ~= "santaonly" then pcall(FEATURES[id].setOn, true) end
                            end
                            local Q = CONFIG.AutoQuest -- v137: All-features ON enables all quest options + module (load defaults stay off, v136)
                            Q.ClaimQuests = true; Q.ClaimChests = true; Q.DoQuests = true; Q.CollectTrash = true; Q.UseGrocery = true
                            pcall(api.AutoQuest.Start)
                        else
                            CONFIG.AssignFilter.AssignAll = false; CONFIG.AssignFilter.SelectedOnly = false -- v133: master OFF clears assign modes too
                            local Qoff = CONFIG.AutoQuest -- v137: master OFF clears quest options too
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

            -- FEATURES via LAYOUT (same specs/pages/sections as the custom UI), + orphan `serve` row
            for pageName, sections in pairs(LAYOUT) do
                local tab = getTab(pageName)
                for _, section in ipairs(sections) do
                    local sec = tab:Section({Title = section[1], Opened = true})
                    for _, id in ipairs(section[2]) do
                        if id == "simpleall" or id == "manualall" then
                            local spec = FEATURES[id]
                            sec:Button({ -- v111: masters as buttons (toggle callbacks never fired for these specs)
                                Title = spec.title,
                                Desc = "Click to toggle the whole set",
                                Callback = function()
                                    pcall(spec.setOn, not spec.isOn())
                                end,
                            })
                            local okNF, errNF = pcall(FEATURES._addNpcFilterWind, sec, function(spec) featureToggle(sec, spec) end, shopSync) -- v114: compact NPC filter right under the master button (adapter: helper calls addToggle(spec))
                            if not okNF then
                                print("[KarinderyaWorkers] NPC filter build failed: " .. tostring(errNF)) -- v114 bisect: never let filter kill the whole WindUI build
                            end
                        else
                            featureToggle(sec, FEATURES[id])
                        end
                    end
                    if pageName == "Karinderya" and section[1] == "Cooking and serving" then
                        featureToggle(sec, FEATURES.serve)   -- v104: serve was orphaned in the custom UI (counted/toggled by All-features but no row)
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

            -- Spot extras: layout modes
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

            -- Quests extras
            do
                local quests = getTab("Quests") -- v108: Auto quests description card removed (user request)
                local optSec = quests:Section({Title = "Options", Opened = true})
                local function questOption(title, field, hint)
                    featureToggle(optSec, {
                        id = "quest_" .. field,
                        title = title,
                        isOn = function() return CONFIG.AutoQuest[field] == true end,
                        setOn = function(on) -- v135: options drive the module directly (any on = running, all off = stopped)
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

            -- Workers: reroll toggle + rarity dropdown + role checklist + wake bot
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

            -- Outdoors extras: trident scope + wait spot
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

            -- Events extras: swing settings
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
                -- v104: sync registration removed (fought drags)
                local elReach = sec:Slider({
                    Title = "Reach (radius mode)",
                    Value = {Min = 4, Max = 30, Default = X.Reach},
                    Step = 1,
                    Callback = function(v) X.Reach = v end,
                })
                -- v104: sync registration removed (fought drags)
                local elHits = sec:Slider({
                    Title = "Goblins per swing",
                    Desc = "Most useful ones are hit first",
                    Value = {Min = 5, Max = 150, Default = X.MaxHitsPerSwing},
                    Step = 5,
                    Callback = function(v) X.MaxHitsPerSwing = v end,
                })
                -- v104: sync registration removed (fought drags)
                livePara(sec, "Fight status", function()
                    local x = stats.xmas
                    return string.format("Path %s | interval %.2fs | Hit delay %.2fs | goblins alive %d | most in one swing %d. "
                        .. "The direct path is judged by the goblins' HP; Auto falls back to the game's own swing when nothing takes damage.\nDistance bands (studs) the server took hits from: %s",
                        x.path, x.interval, x.hitDelay, x.alive, x.maxBox, api.Events.Xmas.RingText())
                end)
            end

            -- Shop categories: auto-buy toggle + multi-select checklist per category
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
                    shopSync[#shopSync + 1] = {el = dd, module = module, items = items}   -- v104: stale-selection sync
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

            -- Admin extras: explainer + buy-now buttons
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

            -- Tools: actions, anti-AFK, movement sync, window size, tuning
            do
                local tools = getTab("Tools")
                task.spawn(function()   -- v143: plain version text in the sidebar directly below the Tools tab pill (retry long: sidebar buttons materialize only once the window first opens)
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
                                        local sideParent3 = anc3 and anc3.Parent   -- sidebar Main frame (WindUI manual layout ignores LayoutOrder inside the tab ScrollingFrame; bottom-anchored label sits under the Tools pill)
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
                -- v104 window-size FIX (was busted): (1) the sliderSync loop called el:Set(uiScale.Scale) every 0.5s,
                -- but uiScale only updates in this Callback (on release) - the loop snapped the thumb back mid-drag.
                -- Sliders are now NOT sync-registered (they are the source of truth for their own value).
                -- (2) windWindow:SetSize fought WindUI's internal sizing; a UIScale on the live window frame is the
                -- proven smooth path (external Size sets stick, UIScale multiplies cleanly - verified live 800x600@1.3x=1040x780).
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
                    -- v104: not sync-registered (loop fought drags - sliders are their own source of truth)
                end
                tuneSlider("Restock at (%)", "buy an ingredient when its stock is at or below this", function() return CONFIG.Grocery.BuyAtPercent end, function(v) CONFIG.Grocery.BuyAtPercent = v end, 5, 95, 5)
                tuneSlider("Serve batch window (s)", "wait for dishes finishing within this time", function() return CONFIG.Kitchen.BatchWindow end, function(v) CONFIG.Kitchen.BatchWindow = v end, 0, 10, 0.5)
                tuneSlider("Max dish wait (s)", "a finished dish is never left longer than this", function() return CONFIG.Kitchen.MaxDishWait end, function(v) CONFIG.Kitchen.MaxDishWait = v end, 1, 15, 0.5)
                tuneSlider("Wash start delay (s)", "dishes wait this long so one trip washes a batch", function() return CONFIG.Wash.StartDelay end, function(v) CONFIG.Wash.StartDelay = v end, 0, 5, 0.5)
                tuneSlider("Trident throw range", "only throw at runaways closer than this (game limit 60)", function() return CONFIG.Trident.ThrowRange end, function(v) CONFIG.Trident.ThrowRange = v end, 20, 60, 5)
            end

            -- live refresh: paragraphs + toggle/role sync (same 0.5s cadence family as the custom UI loop)
            task.spawn(function()
                while uiAlive and not isStale() do
                    for _, lp in ipairs(liveParas) do
                        local okT, txt = pcall(lp.fn)
                        if okT then setPara(lp.el, txt) end
                    end
                    for _, ts in ipairs(toggleSync) do
                        local want = ts.spec.isOn() and true or false
                        if ts.spec.id == "simpleall" or ts.spec.id == "manualall" then
                            toggleSync._lock = true -- v110b: masters re-sync EVERY cycle (self-heals visual desync; lock blocks Callback)
                            if type(ts.el.Set) == "function" then pcall(function() ts.el:Set(want) end) end
                            toggleSync._lock = false
                            ts.last = want
                        elseif ts.last ~= want then
                            ts.last = want
                            -- v105 BUGFIX: never programmatic-Set the master "all" toggle - its isOn is derived (runningCount()>0), so syncing it to true after the user enables ANY single feature re-fires its callback and starts everything (user report: all off + ampao on -> all on). Master "all" stays user-click-driven (derived isOn); simpleall/manualall sync under toggleSync._lock (v110) so Set never fires their Callback; Desc below still refreshes live counts. Individual toggles sync idempotently (Set(want) with want==isOn()).
                            if ts.spec.id ~= "all" and type(ts.el.Set) == "function" then
                                if ts.spec.id == "simpleall" or ts.spec.id == "manualall" then
                                    toggleSync._lock = true -- v110: sync visuals without firing Callback (derived isOn would otherwise start/stop the set)
                                    pcall(function() ts.el:Set(want) end)
                                    toggleSync._lock = false
                                else
                                    pcall(function() ts.el:Set(want) end)
                                end
                            end
                        end
                        -- v104 stale-text fix: toggle Desc was captured at build time (All-features forever showed "0 of 23 running" after autostart). Refresh it like the custom UI did.
                        if type(ts.el.SetDesc) == "function" then
                            local okD, txt = pcall(ts.spec.getText)
                            if okD and txt ~= ts.lastDesc then
                                ts.lastDesc = txt
                                pcall(function() ts.el:SetDesc(txt) end)
                            end
                        end
                    end
                    for _, ss in ipairs(shopSync) do   -- v104: keep multi-dropdown selections in sync (Tick/Untick all, external changes)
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
                    for _, ss in ipairs(sliderSync) do   -- v104: keep slider positions in sync with CONFIG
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
                    task.wait(0.5)
                end
            end)
            print("[KarinderyaWorkers] UI: WindUI loaded (full parity build)")
        end)
        if okWind then
            for _, conn in ipairs(uiConnections) do pcall(function() conn:Disconnect() end) end
            uiConnections = {}
            if uiGui then pcall(function() uiGui:Destroy() end); uiGui = nil end
            -- v104: mini floating restore button. WindUI only shows its native pill when hidden through its
            -- OWN toggle/minimize paths; hiding via other routes (or a desynced internal state) leaves no
            -- affordance but the RightShift key. This button shows whenever the main window is hidden AND
            -- WindUI's native pill is not already showing (never duplicated), and restores the window.
            do
                -- PlayerGui first: gethui containers report a 0x0 AbsoluteSize, which broke the
                -- bottom-right scale anchoring (button spawned top-left in live testing).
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
                    if pf and pf.Visible then return true end   -- native pill already offers restore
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
                -- drag the floating button anywhere (position memory is session-only, like the main window)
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
        if uiGui then uiGui.Enabled = U.StartVisible end   -- v104: unhide the custom chrome on fallback (it starts hidden when Library=="windui")
        log("UI: WindUI failed (" .. tostring(windErr) .. "), falling back to built-in UI")
    end

    -- Events tab: swing settings for the goblin fight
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

    ------------------------------------------------------------------
    -- Workers: rarity picker + role checklist for the reroller
    ------------------------------------------------------------------
    do
        local workersPage = pages.Workers

        -- Names may come from WorkerConfig under different keys. These helpers collect the real ones the game exposes,
        -- then fall back to the familiar names so the checklist is never empty.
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
                        -- weighted name tables like {Common = 50, Epic = 20, ["YouTube Creator"] = 1}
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
                addUniqueName(list, seen, role) -- keep a role the user ticked even when discovery cannot see it
            end
            -- Follow the game's own RoleOrder first (Assigner, Dishwasher, Server1F, Server), then anything extra.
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
            -- Drop rarities the normal roll cannot produce (zero weight in the game's roll table).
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
                CONFIG.Reroll.Rarity = "Mythical" -- the config default; never leave the reroller pointed at a dead rarity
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
                pcall(fetchPool) -- learn rarities/roles from the live waiting pool without blocking the dropdown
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
            -- If a ticked role differs only by case from the name the game exposes, move the tick to the game's
            -- spelling so HireWorker receives the right string.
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
            pcall(fetchPool) -- learns roles from the live hiredRoles table before rebuilding the list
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

    ------------------------------------------------------------------
    -- Home
    ------------------------------------------------------------------
    local home = pages.Home
    -- v103 UI: live dashboard pinned at the top of Home (makeNote refreshes on the 0.25s UI loop)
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
                CONFIG.AssignFilter.AssignAll = true; CONFIG.AssignFilter.SelectedOnly = false -- v133: All features ON re-enables Assign-all-NPCs
                for _, id in ipairs(FEATURE_ORDER) do
                    if id ~= "reroll" and id ~= "santaonly" then -- reroll spends Cash and Santa-only seats/rejects by hand: only ever switched on by hand
                        pcall(FEATURES[id].setOn, true)
                    end
                end
                local Q = CONFIG.AutoQuest -- v137: All-features ON enables all quest options + module (load defaults stay off, v136)
                Q.ClaimQuests = true; Q.ClaimChests = true; Q.DoQuests = true; Q.CollectTrash = true; Q.UseGrocery = true
                pcall(api.AutoQuest.Start)
            else
                CONFIG.AssignFilter.AssignAll = false; CONFIG.AssignFilter.SelectedOnly = false -- v133: master OFF clears assign modes too
                local Qoff = CONFIG.AutoQuest -- v137: master OFF clears quest options too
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

    ------------------------------------------------------------------
    -- Outdoors extras: trident wait spot
    ------------------------------------------------------------------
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

    ------------------------------------------------------------------
    -- Shop: tables, chairs, paints and materials, only the ticked ones
    ------------------------------------------------------------------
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

        -- a collapsible list with one tick box per item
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

    ------------------------------------------------------------------
    -- Admin Abuse extras
    ------------------------------------------------------------------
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

    ------------------------------------------------------------------
    -- Quests: options, live quest list, claim button
    ------------------------------------------------------------------
    local questsPage = pages.Quests -- v108: Auto quests description card removed (user request)
    makeSection(questsPage, "Options")
    local function questOption(id, title, field, hint)
        makeRow(questsPage, {
            id = id,
            title = title,
            isOn = function() return CONFIG.AutoQuest[field] == true end,
            setOn = function(on) -- v135: options drive the module directly (any on = running, all off = stopped)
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
        local function layoutDropdownC(title, cat, getChosen, setChosen) -- v127: furniture chooser (custom parity): Name ★stars ×stock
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

    ------------------------------------------------------------------
    -- Tools: actions, window, tuning
    ------------------------------------------------------------------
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

    ------------------------------------------------------------------
    -- Toggle key + refresh loop
    ------------------------------------------------------------------
    table.insert(uiConnections, UserInputService.InputBegan:Connect(function(input, processed)
        if processed then
            return
        end
        if input.KeyCode == U.ToggleKey then
            gui.Enabled = not gui.Enabled
        end
    end))

    -- v103 UI: collapsible sections (post-build pass). Controls after a SectionHeader label (until the next
    -- one) form its group; clicking the header collapses/expands it. refreshPageVisibility owns final
    -- visibility (search overrides collapse while its box is non-empty).
    do
        for pageName, page in pairs(pages) do
            local kids = {}
            for _, c in ipairs(page:GetChildren()) do
                if c:IsA("GuiObject") then kids[#kids + 1] = c end   -- LayoutOrder does not exist on UIListLayout/UIPadding: GuiObjects only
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
            task.wait(0.25)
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

-- session 34: ENTRY GATE (user directive): NOTHING starts until the player has manually entered the game -
-- loading screen clicked through AND a mode picked (Manual/Auto). Verified flow: PlayerGui.LoadingScreen
-- (its ClickAnywhere button) dismisses on click, then PlayerGui.MainMenu (PlayManual / PlaySimple buttons)
-- closes when a mode is picked; both GUIs are gone (verified live) once inside. If the script is loaded
-- mid-session (both absent, character spawned) the gate passes at once, so reloads behave exactly as before.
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
    log("Entry verified: in game - starting features (AutoStart=" .. tostring(CONFIG.AutoStart) .. ")") -- v131 debug: gate value at run time
    -- anti-AFK always arms (even when AutoStart is off) once inside: it is the one feature that must never be idle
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
    -- v135: AutoQuest has no master row/AutoStart start (user request); it starts from its Quests options (any on) or All-features ON
    end -- CONFIG.AutoStart
end) -- session 34: entry-gate spawn

return api
