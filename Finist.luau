--[[
    Finish The Word! [ SUMMER ]  -  human-like auto typer  v13.89 (v13.89: Hydra cross-locale safe-prefix bonus (rule from HYDRA_PETS HTML analysis, extracted statically - the page uploads your lists to an embedded Discord webhook, never run it): when Duplicate is predicted ready, words safe in at least one available language list (>=5 continuations, all >= word+5 chars, short-continuation veto; all-languages intersection measured 1/440k on Finist lists, effectively disabled) gain CONFIG.Hydra.SafeBonus (v13.88b: trigger-model F1 refit - previous higher-cut tie-break degenerated to cut=771/never-fire, pinning fireP at 0.03 and disabling Duplicate planning; cut now ~10.5 with all 8 observed firings caught. Safe semantics changed to OR across available lists (all-languages intersection measured 1/440k, effectively disabled)); v13.89 opponent-locale Hydra targeting: victim locale inferred from exclusive-list answers (>=3 samples, >=70% share, stored on the foe record), fireP then uses opponent-locale continuation count vs the game's >3 rule and hydraDifficulty scores their list only (short continuation = easy escape, -1.5); v13.89b adds an inflected-form bonus on ready turns (expansions not expansion: denies the copycat reply, at the cost of the lock itself); v13.90: killer credit floored by merged remaining (aliveEst pool-exhaustion no longer credit-1s endings like xy with 40 merged continuations - sexy autopsy) + opponent-locale difficulty for normal trap scoring (victimExpectedDifficulty scores endings in the inferred victim locale list; v13.90b: rotation-phase learning (server windows every `every` my-turns at unknown per-match offset - first observed fire sets the phase, off-phase fires invalidate it; hydraProbability now goes through readyAt so qualifying words are saved for actual window turns instead of wasted off-window, e.g. nova/asia at turns 16-17); v13.90c: localeCount scan cap (600) + per-turn memo and safeIn cap (400) - uncapped 1-letter locale scans per candidate froze turns past budget (turn 55 timeout, lost heart); v13.90d: Duplicate planning now requires the Hydra pet itself (State.hasHydraPet from MatchPets PetIds, set in lilyCheck; was any-pet-equipped, so Lily/Alien users planned fires that can never happen) and Lily picks score trap value in the victim's inferred locale (victimExpectedDifficulty, was merged expectedDifficulty); v13.90e: deadGuessContinuation tier<3 equal-length tiebreak by pValid (meta autopsy: tier1 5-letter 'metad' p=0.91 alphabetical-first beat 'metal'/'metas', rejected, user salvaged manually; one-shot guess then stopped by design); v13.90f: GUI translator (ES->EN) renders Spanish UI text in English - built-in phrase dict + cached MyMemory fallback (multi-word Spanish-looking labels only; prompts/TextBox untouched), scans PlayerGui every 2s + on new descendants, cache persists to AutoTypeWords/translate_cache.json; v13.91: whole-game coverage (Roblox localizes exact Text keys under es-es, so final English text gets a trailing space to break the key match - verified live Invite/Invitar) and Workspace signs/leaderboards/overheads are scanned too, with per-instance Text-changed hooks; v13.92: key-breaking suffix is now zero-width space U+200B instead of a plain trailing space (plain space visibly shifted centered text - user report; ZWSP verified to break the key at zero width, legacy space suffix migrated); v13.93: format-pattern localization keys ("Day {n}", "Time Boost x{n}") ignore trailing ZWSP - breaker now also inserts ZWSP after the first word (verified live: "Day<ZWSP> 3" renders English), RichText excluded; v13.93: deadGuessContinuation common-pool override (under autopsy: obscure Ento tier2 'unders' p=0.63 shortest beat common Enable words p=0.70, rejected, user salvaged manually - a common Enable/LocSet/Good word with >= validity now displaces a non-common best below 0.9); v13.94: one retry after a rejected dead-prompt guess when the pool is abundant (aliveWords>48) and budget remains (thin pools keep one-shot rule - ak/sesq lessons); v13.95: Rime pet playbook (abilityCollection.rime "Shadow": correct -x/-ly/-ing/-mn words stack, 3rd steals 6s from next round; LilyApi.RimeCheck/VictimRimeCheck seat detection mirroring Alien, Dict.rimeBonus in both scorers - flat StackBonus building, ThirdBonus+hardness-scaled on the triggering stack so the steal compounds the hardest handover, Dict.rimeNote stack tracking from answerReceived, per-match reset + reload carry); v13.96: Rime maximized (StackBonus 3->8 + BuildImpossibleWeight 12 on building stacks; triggering stack dominated by ImpossibleWeight 60 * impossibleScore + ThirdHardWeight 3 so the steal lands on a dead-end handover; killerWord prefers a suffix killer with imp>=0.12 on trigger turns); v13.97: Alien (Extraterrestrial) upgrade - extension remaining/difficulty scored in the opponent's inferred locale (server weights by answerer languageId; extRemFor/extDifficultyFor forward-declared, weak-prompt adjustments included) and phase-learned cooldown (opponent AnswerBegan counter + fire residue mod 3, readyNext for the upcoming opponent turn; scorers x2.2 ready/x0.4 off/x1.2 unknown, killer bar lowered unless proven off; per-match reset + reload carry); lists (EN alpha cache, ES index, optional pt/id/fr txt) build lazily in background. v13.87: AK trap revival (user report: ak trap unseen for a while) - gate spam exemption: real-vocabulary (Enable/Good/LocSet) words with Spam.Manual-floored endings (>=0.60) bypass the 0.95 gate at EN-cap validity (ak-enders kayak/anorak/beak-class were p=0.70 under es and filtered out before spam scoring; Name-tier phantoms still excluded, fragile needs shield up); kayak/anorak added to Spanish wordlist (LocSet on load); v13.86: Lily sleeve trick (user directive: improve whenever I equip Lily) - (a) Lily farming stays available while struggling when hurt (was disabled exactly at 1 heart since hp<=1 implies struggling - heal path now works at death's door, MinValid 0.96 kept); (b) last-heart pure-heal scoring in pickLilyWord (trap weight 0, length penalty 0.5 - shortest safest 10+ word); v13.85: killer-word phantom guard (live autopsy: borrachez/grosez Name-tier ez phantoms struck on easy b/g prompts while tier6 avilantez/gilipollez/reconditez/hectiquez accepted) - killerWord excludes Name-tier candidates; common (non-rare/dead) prompts without shield require MinP 0.97 for killer gambles instead of LocSet-floor 0.90; v13.84: rare-branch near-drop guard (nyet autopsy: rare override bypassed sleeve shield-down survival logic and shortest-won nyet over nylon) - shield down + strikes at threshold-1 picks highest-validity candidate in rare pools too; v13.83: rare desperation-band trust (xyla-over-xylem autopsy: no locale-valid xy candidate exists under es, shortest debris beat the real Enable word) - when bestP<0.80 Enable words count as class-1 and trust class outranks length in the rare override; v13.82: HeartDragon sleeve trick (user directive: max win rate when I equip HeartDragon) - while MY shield is up: gate relaxes to 0.88 (0.92 at 1 heart), trap multiplier x1.35, killer-word last-heart threshold (0.97) bypassed to normal 0.90 - the shield negates the heart drop a threshold strike causes, so spend strikes on pressure; conversely shield-down + strikes at threshold-1 forces 0.97 survival validity even at 2 hearts; recharge learned adaptively from observed pop intervals (mine + victim) instead of fixed 8; v13.81: Spanish user-wordlist LocSet marking unconditional (already-Valid Spanish words like ixora/kermes/kendo were EN-capped 0.70 because addWord short-circuit skipped the mark); v13.80: IX handover traps with/without Alien - Bad-aware aliveEst (BadTally per turn) in impossibleScore/spamBonus-dead-term/loop-break/alienExt estimates (global remainingFor untouched); ix added to Spam.Manual floor 0.90, probe endings, and shield-burst killer set (fenix/onix-class ix-enders now score as pressure; Alien-ready extension modeling inherits Bad-aware ixo/ixa estimates); v13.79: victim HeartDragon shield recharge assumption in VictimHeartDragonCheck (was down-forever after first heart drop; pop detection + burst windows now re-arm); v13.78: Spanish ke- words kermes/keratina/kebab/kendo added to user wordlist (LocSet on load) - ke pool was LocSet-empty, EN fallback picks struck twice; v13.77: ixora added to Spanish user wordlist (LocSet on load) - ix rare pool was LocSet-empty after ixia Bad + ixil rejected; v13.76: rare-override trust-class tiebreak (Good > Enable > locale-Valid > Name > debris at equal shortest length - phantom normalized Name-tier words lose ties to canonical locale words); v13.75: rare-pool garbage pick fix (live autopsy: yeson phantom normalized word p=0.90 beat yeso on trap/noise) - shortest-word override widened bestP<0.70 -> <0.95, name preference only on length tie; v13.74: dead-prompt locale fixes (live autopsy turn 18: prompt i dead-classified on 3 lifetime Bad rejects -> deadGuess illite (EN Enable tier0) rejected by es validator, heart lost) - (a) promptIsDead requires majority-burned pool (bads*2>=total), not just >=3 Bad; (b) deadGuessContinuation tier trust is locale-exclusive (LocSet only under es/pt, Enable only elsewhere); v13.73: untypeable-char strike fix (live autopsy: killer word niáez typed with a non-a-z char the box drops -> invalid) - Dict.Sorted final assembly drops non-[a-z] words (es-index ñ/accent survivors), plus find-filter guards in bestProvenWord/bestGoodContinuation/foreign pool; v13.72: MAX AGGRESSION rework (user directive: maximum pressure to win easily; why gold/diamond-class plain words played - proven-first short-circuit + 0.45*len term + GoodBonus 5.0 + opening rankWeight 0.70/trap 0.45 buried killer endings) - (a) bestProvenWord: len term 0.45->0.08, difficulty term victim-aware x3 (proven pool is validity-safe, maximize pressure inside it); (b) GoodBonus 5.0->1.5 (0.95 gate still enforces validity, trap endings can now outrank plain proven words); (c) Phases: trap up / rankWeight down / top-pick share up in every phase; v13.71: OJ/IXO/ER give-up fixes - (a) 3-letter clause admits LocSet words + allowShort pass (ojo/era class); (b) final choosePrefixWord pass ignores budget maxRem (ixora/ixodes rem3+ under time pressure); (c) rescue-empty falls back to Dict.deadGuessContinuation (incl. synthesized extension) before giving up; (d) large-pool common prompts (aliveWords>120, er class) get a second careful submission instead of one-shot give-up; v13.70: LocSet marks every es-index word during scan (not only newly merged) - yerba/yeso-class Spanish words already Valid via EN lists now get the .90 locale floor instead of the .70 EN cap; v13.69: locale-affinity pValid calibration (YE autopsy: EN words capped at .85 still outranked the .77 Spanish pool, picker kept choosing yesterday-class EN words the ES validator rejects) - under es/pt non-LocSet words now cap at 0.70 (was 0.85) and LocSet words floor at 0.90 (validator-native), Good-proven still .995 above both; trusted-pool Rank clause + deadGuess tier also locale-gated (LocSet = trusted/tier-1 under es/pt); v13.68: sesquicentenary autopsy fixes (turn 7 se prompt: all safe se words Bad-blocked under es, gate keep-set empty -> unfiltered trap pool picked 15-letter EN sesquicentenary (ary ending, p=.78) -> ES validator rejected) - (a) trusted pool: EN Enable trust disabled under es/pt, LocSet words are trusted there; (b) gate keep-empty now falls back to the validity band (bestP-0.05) instead of the fully unfiltered scored list; v13.67: ES-validator trust cap + typing floors (user strikes autopsy: icon/underdo/yggdrasill - EN Enable words trusted at .99 under the es validator and rejected; long-word hurry bursts felt inhuman) - pValid caps non-LocSet words at 0.85 under es/pt (Good-proven already returned above, Spanish pools uncapped), Spanish user-list words now LocSet-marked; KeyDelayMin 0.075->0.095, hurry floor unified at max(KeyDelayMin, KeyDelayMean*0.85), short-word hurry factor 0.78->0.9; v13.66: cross-locale Good poisoning fix (strikes autopsy in es match: icon/zezayerez/zezayerez - opponent-accepted words from another validator entered Good via unconditional es markGood, then got replayed and rejected; EN Enable trust also leaked into es picks) - (a) markGood + bestProvenWord filters now gate es/pt trust to Dict.LocSet (built by es index + hole-fill merges) + Name, EN Enable/Rank trust disabled under es/pt; (b) new es/pt Good purge mirroring the en one (keeps LocSet/Name only, persists via saveGood); (c) completer merge no longer assigns Dict.Name (scan fragments drop to obscure tier); (d) BUGFIX Dict.Sorted rebind before Ready (Roman/hole-fill merges rebound local sorted, leaving Dict.Sorted stale - pickWord/deadGuess/killerWord were blind to Roman numerals and hole-fill words); v13.65: full Spanish index merge, es-gated (user decision: better to have it) - probe_es_index.json 636k accent-normalized len3-18 merged as Name-tier behind proven es answers (closes hablar/hablaba/hablaron-class conjugation gaps that hole-fill-only coverage left; gate/band contain dilution, cost is es-only load time); v13.64: winning-position aggression (user: more aggressive to win easily) - (a) gate relaxes 0.95->0.88 only when ahead on hearts AND foe has failed (never when fragile/low hp); (b) killerWord bar 0.25->0.12 while Alien is ready (extension makes near-exhaustion lethal); (c) fed-mirroring arms after 2 feeds at 0.80 (was 3 at 0.70); (d) ia floor 0.60->0.80 (EN continuations 13 ENABLE, ES index 4 - scarce in both); v13.63: Spanish trap floors mined from probe_es_index.json 636k (continuations: ndo 0, nte 0, ia 4, ida 6, dad 26, ez 45, ion 62, ais 67, ura 80; enders: ndo 10809 via -ando gerunds, ais 41312, ia 16331) - Manual ndo=0.90 nte=0.85 ida=0.80 ion/ais/dad=0.70 ura=0.65, ez raised 0.25->0.50; probeBonus += ll/ndo/ion/ida/ais/nte/dad. Floors apply in all locales (inert under en where enders are rare) and activate fully once the account locale is es (script reload re-detects LocaleId, es pools + hole-fill load); v13.62: Word Completer dictionary merged (user request: add ALL its words) - exe packs dictionary compressed (strings extraction yields only UI text; zlib/deflate scan finds nothing); extracted live from the running process memory as UTF-16LE (182,146 distinct candidates incl. noise, probes dhoti/akimboer/zymurgy/xciii/screak all present), saved AutoTypeWords/completer_mem16.txt; load-time filter len>=3+vowel+no triple-repeat+not Valid/Bad, batch linear merge in place, Name-tier no-Raw; v13.61: ak gap pool += akmola (place, former Astana name) + akimboer (completer comparative inflection) from user's word completer output - checked live: akineses/akaryotes already merged (v13.41), akmola/akimboer were missing; akimboes/akimboed-class dubious inflections deliberately not added; v13.60: ak gap-fill from all local wordlists (user word-completer test): 177 unique ak words across enable/sowpods/dwyl/alpha/popular/count lists, 40 missing from Valid - 24 recognizable names/places merged Name-tier no-Raw (akhenaten/akhetaton/akhmatova/akutagawa/akutan/aksum/akure/akyab...), Bad four auto-skipped, German compounds/Indonesian akademi/obscurities skipped; v13.59: HeartDragon shield play (user now runs HeartDragon: play perfectly with it equipped) - shield state tracked behaviorally for BOTH pets (pop = fail at/past learned heart threshold with no heart drop in 1.2s; heart drop proves shield was down; recharge assumed after CONFIG.ShieldDragon.RechargeRounds=8, unmeasured - pet config not located in client modules): mine (LilyApi.HeartDragonCheck mirrors AlienCheck; pop detected in updateStrikes handler vs Me.hp, threshold learned in lilyOnDamage) -> garbage abstention bypassed while shield up (free lottery guesses: wrong costs a strike, shield eats the heart); theirs (VictimHeartDragonCheck per-foe hdragon/shieldUp/shieldDownRound, pop detected in foeTurn on incomplete foe turns, down proven in foeDamage) -> spamBonus bursts killer endings to >=0.85 during the BurstWindow=6 rounds after a pop; v13.58: loop-break guard (markie ak-in-ak loop: he answers ak prompts with ak-ending words so ak returns to us with the shared proven pool burned; State.currentPrompt now tracked per attempt (dryPick saves/sets/restores it) and Dict.spamBonus discounts endings equal to the current prompt x0.25 when remainingFor(prompt)<=2, rare branch -3 - breaking scarce-prompt loops instead of feeding them); v13.57: learn-from-the-opponent (Pentalogarithm autopsy: he won by perfect attrition - 0 fails in 89 turns, slow-but-safe medians, HeartDragon shield never needed - plus late-match scarce-pool spam ak/ll once shared pools burned) - (a) repertoire tracking: foeTurn records every prompt ending each feeder hands us (Foe.p[uid].fed), and Dict.spamBonus auto-floors endings fed >=3 times to 0.70 vs that victim (ak/ll mirroring without manual floors), dead term now uses effective rate; (b) impossibleScore partial credit for remaining 1 (x0.5) / 2 (x0.25) pools; v13.56: deadGuess AK tier fix (markie match autopsy: all 7 proven ak answers burned, dead-guess picked MW obscurities akle then aksa - both server-rejected, heart lost - because the v13.41/v13.42 ak merge blocks set Dict.Raw, tiering them 2 in deadGuessContinuation where shortest wins over akita-class names; fix removes Raw from both ak merge blocks so they fall to tier 3 (pValid tiebreak, scan-first = akami/akita-class names), live-applied first via Raw promote akita/akkad/akara/akkadian + demote aksa/akus/akua mid-match); v13.55: ak mirror floor raised (ak 0.25->0.60, user directive 'always counter ak' - opponent fed ak prompts twice in one match, both answered with proven words akron/akvavit; kayak-class spam 1.41->~3.2 mirrors ak back via gated/proven words only, defense pool unchanged: 5 proven remaining + 212-word MW/SOWPODS depth, deadGuess=akee tier1); v13.54: ll trap floor (opponent Pentalogarithm fed ll prompts twice in one match, both answered: VCount[ll]=5 proven pool llama/llamas/llano/llanos/lloyd burns fast under ll spam) - Manual ll=0.85 mirrors ll-enders (call/fall/tell spam ~4.7-5.0) back at the feeder, live-applied mid-match first then made permanent; v13.53: user-supplied 48-endings audit + always-aggressive probing - added Manual floors bs/nk/nz/rp/ie/ue/wt/nh/hl/dm/fc=0.85 and mb/hm/yp/wp=0.80 (zero/low ENABLE continuations with gate-safe enders: chunk/skunk, blurbs/grubs, blue/clue, slurp/sharp/warp, rhythm/algorithm, honeycomb...; also fixes nk/nz/hm which were missing from the v13.39 edit), skipped endings with real continuations (dh vc33, bh vc17, sv vc10, sf vc8, qa/qi vc6, kw/pf vc5) or no gate-safe enders (tx/rw/tj/qe/sb/tb/pc/lh/vh/fw/nq/pk/zh/kt/cw/hw/nj/yc/yg/xo/md/mc); probeBonus turn cap removed (probes untried killer endings at any turn, untried-only condition self-limits); v13.52: opening aggression (user request: play more aggressively at the start - judged good strategy: probing maps victim weaknesses while hearts are full, and the 0.95 gate/band mean aggression only re-ranks safe words) - opening phase maxLen 8->10/trap 0.25->0.45/lenSoft 6->7, build trap 0.60->0.65, probeBonus window 3->6 turns/+2.0->+3.0 with ia/ft/ng endings added, and probe wired into bestProvenWord (was trap-scorer only, so most turns 1-6 picks never probed); v13.51: user-supplied dead-ending word list audit (fd/dz/sd/hd enders) - 22 of 30 already Valid but gate-blocked abbreviations (afd/cfd/usb-class p=0.29-0.68, correctly unplayed: server rejects abbreviations, cf. akc/akh/akamai in Bad); added the 4 real headwords missing from Valid (gaidhealtachd/camanachd/vozhd/lodz) Name+Raw tier and Manual floors hd=0.85/sd=0.80 (VCount[hd]=VCount[sd]=0, only debris enders existed in Valid); skipped musd/paysd/zuhd (unverified abbrev/transliteration); v13.50: ery/ary floors made permanent (ery 0.65->0.90, ary 0.45->0.75) - live-boosted mid-match vs takamui28 whose 3-letter prompts averaged 10.2s vs ~11s budget; user approved permanently after seeing it work (bakery spam ~4.0); v13.49: Indonesian-victim trap swap (user directive: vs Indonesians use the ing trap instead of x) - victims flagged Indonesian via username markers (indo/nusantara/jakarta/-bandung/surabaya/jogja/wkwk/anjay/bocil...) at victim assignment or by playing an Indonesian word / unknown ng-initial word (len>=5, not in Valid; nguyen-class Valid names never flag); vs a flagged victim Dict.spamBonus adds CONFIG.IndoTrap.NgBonus (+6) to -ng endings and subtracts XPenalty (-6) from x endings, re-ranking only gate/proven-safe words, all other victims unaffected; v13.48: ng trap floor (opponent advice relayed by user: 'use ing trap') - measured: the ing prompt itself is EASY (VCount[ing]=94, lifetime opp ing n=5 f=0), but the 2-letter ng handover from -ing words has only VCount[ng]=3 continuations (ngwee/ngoko-class) + 7 name answers (nguyen/ngai/ngaio...), never handed in seeded data. Manual ng=0.85: normal probs term ~+1.1 spam on the 3,677 gate-safe -ing words, DeadBonus term (~+1.9) once the 3 ng continuations burn mid-match. Cheap lottery ticket on ultra-safe verbs, not an ery-class finisher; v13.47: deadGuess tier-3 tiebreak by validity (ku death autopsy vs takamui28: after kurtz/kulak band gambles and kung p=0.98 name rejection, the real ku pool burned by both sides in a 6p dirty table; dead-guess shortest-tier3 landed on 3-letter dwyl debris 'kue' p=0.54 for the fatal turn 60 - tiers 0-2 keep shortest (curated), tier 3 now takes highest pValid); v13.46: rare-pick validity band (ku autopsy vs takamui28: rare branch let trap score override validity - kurtz p=0.77/tz-ending and kulak p=0.89/ak-ending beat unused kudos/kudu/kurta p=0.97-0.98, both rejected, heart lost; bestP<0.70 garbage-pool guard never triggered because bestP was 0.98. Fix: pass 1 computes bestP, scoring pass only ranks candidates within 0.05 of bestP - trap still ranks equals, cannot buy coin flips over safe words. Live emergency tweak applied mid-match first (RareTrap 0.35->0.05, RareValidityWeight 5->10 via getgenv, no reload); file defaults unchanged since the band makes them safe); v13.45: ezed + anky answers (user report: Erenn9191 survived an ez prompt by playing ezed, a word absent from Valid; and asked the anky answer) - ezed merged as server-proven (Good=true: opponent acceptance is proof, like the Good file) + Name/Raw tier, ezes/ezing paradigm siblings as unverified Name+Raw candidates, missing ankyl- plurals ankylosaurs/ankylosauruses/ankylostomiases merged (anky pool already had 29 starters incl ENABLE ankylosing, our Pick); v13.44: eft/ft traps + sesq depth (user request - an opponent plays eft-ending and sesqui- words) - offense: Spam.Manual ft=0.85 (311 words end ft, zero real ft continuations: Remaining(ft)=0, only dwyl abbreviations fth/fthm exist; DeadBonus raw-weight term applies from match start) and eft=0.75 (only efts/eftsoon/eftsoons/eftest continue eft; dead term once they burn), defense: MW efter + MW sesq words missing from Valid merged Name+Raw tier (sesq had 50 starters but zero server-proven, Bad sesqui/sesquibasic untouched); v13.43: ez counter-depth round 2 (user request, thefreedictionary words-that-start-with-ez; TFD returns 403 to fetchers so MW wordfinder ez + dwyl name list used instead) - ez Valid pool was 12 starters with Remaining=2 (only ezekiel/ezra proven): ezechiel+ezetimibe (MW headwords) + ezine + names ezequiel/ezri/ezzo/ezara/ezarra/ezechias/eze merged Name+Raw tier-55000 like the ak blocks, Bad ezan/ezba untouched; v13.42: MW ak wordfinder list (130 words begins/ak, user request) - 67 missing merged Name+Raw tier-55000 like the v13.41 SOWPODS block, Bad exact words skipped at runtime (akh), crushed Bad families still lose via BadFam/pValid; ak starters 146->~212; v13.41: ak counter-depth (user request, TagalogTranslate ak list) - the 24 SOWPODS ak words missing from Valid merged as Name+Raw tier (deadGuess tier 2); the site's 43 Tagalog ak words merged ONLY under tl/fil LocaleId, because the server rejects Tagalog under en (ako/aku already in Bad) and unconditional merges would displace akita/akkad-class name guesses on dead ak turns (deadGuessContinuation is shortest-in-tier); v13.40: ia countering (user request) - offense: Spam.Manual ia=0.60 (5,746 words end ia but scored zero trap preference; ia has only 13 ENABLE continuations, all obscure iamb-family/names, and the server hands ia at near-normal rate (CountModel bin 10-19 x0.73), so ia-enders now score ~2.6 spam bonus, bakery/ery class), defense: SOWPODS ia words missing from Valid plus iain/ianto/ianthe/iana merged name-tier like the ez block, ia added to CountModel.Watch; v13.39: XY/DH no-type fixes + mined trap endings - (a) garbage abstention bypassed on thin pools (<=48 words left, xy/dh class: idling just eats the strike), (b) unreadable letter-choices fall through to normal typing instead of idling, (c) silent session-change turn exits now log, (d) Spam.Manual extended with dictionary-mined zero/near-zero-continuation endings over the full 368k Valid set (64 dead 2-letter endings found: fd/cg/gs/rd/dz/sz/vz/lk/lm/wn/ws/lf/rk/nf/nv/vt/vp/bg/bm have NO continuations - trap words like himself/stripings/aboard/beanstalk; near-dead ck/ff/nd/ns/rb/rv/wk with 1-4 continuations; dead 3-letter lambda/hawaii/iraqi/babka/pizzazz/redoubts/miaow; (e) new Spam.DeadBonus scores manual floors >=0.70 with zero remaining continuations by raw handover weights, bypassing CountModel x0.03 suppression that left them inert - himself went 0.20->~1.9 spam bonus, only re-ranking gate/proven-safe words); v13.38: Roman numerals merged algorithmically (user list 1..999 extended to 100,000, standard subtractive notation, len 2..18 only - millions would be 100+ repeated M/C letters, over every length/budget cap; merged as name-tier words via batch sorted-merge, existing dictionary words keep their real tier, Bad never resurrected; numerals the server accepts once enter the proven Good pool through the normal learning loop); v13.37: anti-stall fixes after the gel turn froze with usable words on screen - (a) es hole-fill set cached as plain text (es_holefill_cache.txt) so loads/reloads skip decoding 636k-word JSON and reload gaps shrink, (b) dictionary-not-ready turns now fire a one-shot lastResortWord guess instead of being skipped unplayed, (c) if the answer box already shows a complete valid unused word starting with the prompt, submit it as-is instead of ignoring/fighting it (Used/Bad still excluded), (d) typing aborts now log the reason/state; v13.36: hole-fill prefix count now proper extensions only - v13.35 counted the bare word "leta" in sorted as a continuation, blocking the whole leta family; v13.35: heart lost on prompt leta - zero dictionary continuations (abstained at p=0.53, took the expiry heart anyway): (a) es/pt hole-fill merge from probe_es_index.json - Spanish words whose first-4 prefix has NO continuation in the dictionary join as name-tier words (letal/letargo/letania family and every other dead-prefix hole), (b) deadGuessContinuation synthesizes the best prefix+letter candidate when the prompt has no dictionary continuation at all (never returns the prompt itself), (c) garbage abstention no longer applies on dead prompts (promptIsDead or 4+ letters): a timeout strike is certain there, so the one-shot guess is free; v13.34: kill-ending hardening from lifetime opponent data (2306 turns, 149 fails): manual spam floors for ery/ary/iz/tz/az/ay (ery 5/6, iz 6/8, tz 4/9 kills; shrunk rates alone under-ranked them), early-match probe bonus (first 3 turns: untried killer endings vs this victim score +2 in the trap scorer, gated words only), Alien-ready multiplier 1.5->2.0; v13.33: user wordlists merged - English -is/IS-/-ak words added unconditionally, borrowed/name AK words as name-pool entries, Spanish -is/IS-/AK- words under es/pt only (validator language-scoped); v13.32: always-aggressive directive - spam/impossible/leaf-denial terms lifted out of trap/safe gating in both scorers (still gate-filtered, so pressure is free), struggling trap-halving removed, and the full Spanish -ez vocabulary merged under es/pt locale (accent-stripped; ez-ending spam ammunition + ez-starting prompt answers); v13.31: aggression restored - heartsLost/match counters now reset on table change (stale carried heartsLost=4 had safe mode stuck on forever, feeding easy endings), struggling halves trap instead of disabling it, Alien cooldown floor raised, and Dict.killerWord plays zero-continuation handovers over proven-first when a gated-safe candidate exists; v13.30: long-word timing floors - word-speed factor clamped to [0.90,1.25] and tempo floored at 0.88 for 10+ letter words, hurry mode keeps a >=110ms mean floor on long words instead of collapsing toward 50ms gaps, and the global key floor rises 0.065->0.075; v13.29: ais-spam - Spanish/Portuguese -ais verb forms merged under the matching locale (accent-stripped) and ais added as a manual spam floor (ais continuations in English are basically aisle/aisles only); v13.28: is-spam manual floor added to Spam.Manual (words ending -is handed back repeatedly exhaust the small is-continuation pool over a match; proven/gated words only, same free-pressure mechanics as ak spam); v13.27: speed-of-win - longest-word handovers maximised (length bonuses strengthened in phases and proven scoring, DeadEnd kill bonus and Spam bonus raised, HardWeight up), Alien cooldown tracking (Extend fires observed on opponent turns; kill terms scale x1.5 when ready, x0.4 while cooling down); v13.26: cross-locale Bad sharing for ENABLE words - English ENABLE rejects (akela class) carry into es/pt pools so they are not re-learned for a heart; Spanish-only rejects (yeso class, not in ENABLE) are not shared and stay playable under es/pt; v13.25: leaf-denial vs healing victims - when the next player has Lily, words are bonused by Dict.leafDenial (probability the handover they receive has NO 10+ letter continuation, so no leaf can grow and no heal can happen); v13.24: markGood locale relaxation - under es/pt account locale, opponent reveals enter Good again (same validator dictionary scope now); en-us guard unchanged; v13.23: Good-pool purification - opponent-language words (oscillez/onix/yeso class, proved only by es/pt-locale opponents) are purged from Good at load under en-us and filtered out of proven picks at runtime (own foreign record is 0/3, so nothing legit is lost); v13.22: locale-scoped pools - if Roblox account language is es/pt, Bad/Good/foreign-stats use per-locale files and ento foreign words regain full eligibility (the server validator is language-scoped per player; under en-us nothing changes); v13.21: language-scoped acceptance fix - the server validates per-player language (validator getPlayerLanguageId): Spanish/Portuguese words opponents prove (yeso-class) are rejected for this English-locale account (own foreign record 0/3), so ento trusted/bonus eligibility now requires list-plausible or proven words (Enable/Good/pValid>=0.85), foreign gerunds lose preferred tiers everywhere; v13.20: no letter limits - phase length caps raised to 18 with length bonuses instead of penalties (long words hand multi-letter prompts and grow Lily leaves; budget-based maxRem still guards typing time), proven-word scoring now prefers longer words, safe mode no longer caps length, and coin-flip guesses abstain entirely instead of adding a strike on top of the timeout; v13.19: Extraterrestrial kill optimization - when Alien is equipped, words are additionally scored by alienKillScore: the probability-weighted impossibility of the prompt after Extend fires (extensions leaving 1-2 continuations, or a base prompt with none), on top of extension difficulty; v13.18: full win-hardening - Bad now beats Good in pValid and the loader purges Good-intersect-Bad (yeso/yesca-class opponent-language words the server rejects for the user), markGood only accepts my own words or list-plausible words, garbage prompts with no trusted continuations abstain instead of adding a strike on top of the timeout, and last-heart safe mode survives reloads via carried heartsLost; v13.17: qi pool fix - qigong/qis added with frequency priors (the alpha list lacked qigong entirely; the qi turn coin-flipped to qindar among tier-4 equals and lost a heart); v13.16: chat pause - while you are typing in chat (or any non-answer TextBox), the auto-typer waits instead of typing over you, then resumes the same word when you stop; v13.15: deliberate dead-prompt spam - words ending in proven opponent-killer endings (ak/ez/iz/ery/tz/az/ay/eak, data-driven from lifetime opponent fail rates in Opp.stats) get a probability-weighted spam bonus in trap and proven-word scoring, so the script hands the victim those prompts on purpose with safe words; v13.14: win-strategy upgrade - server-proven words are now picked first whenever one fits (trap value only chooses among proven words), the answer TextBox is read directly instead of the laggy key display, unknown/category questions are answered best-effort with gloss-matched category word lists (no Bad-marking on category rejects), and typo-plan chance is cut; v13.12: garbage-retry reverted (ak turn 181 burned three strikes on akc/akh/ako where one guess + timeout costs two), dead guesses now require pValid>=0.35 unless nothing else exists (family-crushed akene/akelas at p=0.21 were being picked), and Merriam-Webster ak words added (akita/akkad/akkadian/akara); v13.11: ez-name pool added (ezio/ezel/ezana/ezelle/ezell/ezekias/ezmeralda merged as name-pool words) - the alpha list has only 8 ez-words and Remaining(ez) reached 1 under ez-prompt spam; v13.10: garbage-prompt damage control from the ez turn (ezan tier-6 guess invalid, script idled, timeout at expiry cost the heart): when every candidate is a coin flip, spend remaining budget on another distinct guess instead of idling into a timeout strike, and prefer name/place words in garbage pools (server accepts names often); v13.9: per-victim weakness learning - the next player's own failed/slow prompts are recorded per foe and fed back into trap scoring via victimExpectedDifficulty, on top of global prompt difficulty; v13.8: Extraterrestrial (Alien) pet mode - when Alien is equipped on my seat and not negated, words are also scored by how hard the one letter Extend adds to the next player's prefix makes their prompt (extension difficulty over all 26 letters, weighted like the game's own choice, cached per turn); v13.7: super-sparse prompt fixes from the sesq turn (two tier-6 rare guesses burned two strikes and a heart): rare-pool unproven picks are one-shot only, 4+ letter prompts always take the proven/dead-guess path, rare pools where every candidate is a coin flip pick the shortest near-best word instead of chasing trap value, and backspace-after-reject now verifies the box is actually empty before a retry types; v13.6: win mode - survival now dominates pressure: proven (Good) words get a large bonus, the validity gate is raised (0.95, survival 0.97), trap/hour weights are cut and late phases favour common/short words, unproven-word penalties are raised, and safe mode also triggers on the last heart; v13.5: -ento/-endo/-ando pressure pool added (words ending ento/endo/ando incl. -iendo gerunds and -mento nouns, flagged in Dict.Ento, merged into the dictionary, trusted-pool eligible with EntoBonus, preferred in dead-prompt guesses; they hand opponents nto/ndo/to prompts); v13.4: mineral/gem/ore vocabulary added to the dictionary (flagged in Dict.Minerals, merged into Valid/Sorted/Count at load, trusted-pool eligible with a small score bonus, preferred in dead-prompt guesses); v13.3: stale Used words no longer carry across matches or lobby reloads (a 242-word stale set was blocking every proven continuation on prompts like ak, so every ak turn became a blind guess and a strike), and dead prompts with no proven word left guess the shortest untried word; v13.2: win-rate fixes - correct answers are now detected via answerReceived (the correct reply carries a message GUID, which had silently killed outcome learning: 0 correct in 84 logged turns), dead prompts (3+ server-rejected words for that prompt) get a proven word or a single guess, retries and rescue guesses are capped so one turn burns at most 2 strikes, backspace-after-reject no longer assumes an empty box, and after 2 misses in a match the script stops trapping and plays safe short words; v13.1: typing speed lowered to 85 WPM (0.141 s per key) and rare prompts no longer get a 0.8x typing speedup; v13.0: the game now starts the answer box empty and shows the prompt above it, so the whole word is typed instead of only the letters after the prefix (the old build pre-filled the prefix); v12.9: rescue ladder searches every unused list word with relaxed limits, then SOWPODS-only words, before frequency tokens; tier statistics ignore words outside the lists; v12.8: Hint pet reader, hinted word starts get a score bonus; v12.7: TZ spam, proven tz-ending words take top priority from turn 1; v12.6: Hydra trigger model learned from the logged Duplicate turns (fires depended on the raw dictionary word count: fired at 13-60, not at 0-7), answers weighed over all dictionary words, doubled-consonant -es forms; v12.5: Hydra answer-mass model: plain forms (plural, -ed, -ing, -er, -ly) of a Duplicate word count as the cheap answers, Hydra now picks words whose remaining answers are the least findable; v12.4: server-aware handover model: how often the server hands out a 2 or 3 letter ending depends on how many words start with it (learned from the handover log, held-out log-likelihood -0.958 -> -0.788), hard-ending watchlist in the log; v12.3: length-aware 1/2/3-letter handover model seeded from the handover log (trap and dead-end scoring depend on word length), press mode against flawless fast opponents, dirty-phase words up to 14 letters; v12.2: global validity gate 0.90 (measured in two matches: validity >= 0.95 was accepted 100 of 101 times, below 0.80 only 8 of 17), 3-letter tokens outside the word list no longer picked, no Duplicate planning when my seat has no pet; v12.1: human-paced typing with a real per-key floor and no pile-up on it, think/submit/typo-notice times at human pace, 2-letter tokens outside the word list no longer picked as careful retries, last-heart validity gate; v12.0: Lily heal mode: 10+ letter words while a heart is lost; v11.1: opponent answer-time learning, handover log; v11.0: dead-prompt rescue, dead-end hunter, next-player pressure, learn from every handover, anti-AFK, Z pressure, opponent learning, latency-proof typing; v9.1 base: phases, Hydra-aware, rare-prompt mode, ENABLE-backed validity, live-pool trap, faster typing, careful retries, name pool, calibrated word validity, rejected-word families)
    GameId 10189903609.  Drives the game's own client events (the same path the
    on-screen keys use): tryKeystroke / tryAnswer / chooseLetter.
    Toggle: F6.   Stop: getgenv().FTW_AutoType.Destroy()
]]

local GAME_ID = 10189903609
if game.GameId ~= GAME_ID then
    warn("[FTW] wrong game, GameId = " .. tostring(game.GameId))
    return
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer

local genv = getgenv()
local carried = {Used = {}}
if genv.FTW_AutoType then
    local prev = genv.FTW_AutoType
    pcall(function()
        -- v13.3: only carry Used across a reload that happens mid-match. Carrying it from the lobby froze the previous match's words into the next one (242 stale words blocked every proven ak continuation).
        if LocalPlayer:GetAttribute("InGame") ~= nil then
            for w in pairs(prev.Used()) do carried.Used[w] = true end
        end
        carried.matchTurns = prev.State and prev.State.matchTurns
        carried.heartsLost = prev.State and prev.State.heartsLost
        carried.lastFireTurn = prev.Hydra and prev.Hydra.lastFireTurn
        carried.gap = prev.Hydra and prev.Hydra.gap
        carried.phase = prev.Hydra and prev.Hydra.phase
        carried.rimeStacks = prev.State and prev.State.rimeStacks
        carried.alienOppTurns = prev.State and prev.State.alienOppTurns
        carried.alienLastFireOpp = prev.State and prev.State.alienLastFireOpp
        carried.alienPhase = prev.State and prev.State.alienPhase
    end)
    if prev.Destroy then pcall(prev.Destroy) end
end

------------------------------------------------------------------ config
local CONFIG = {
    Enabled = true,
    ToggleKey = Enum.KeyCode.F6,

    -- word choice
    Strategy = "trap",            -- "trap": end words so the next prompt is hard; "safe": ignore endings
    -- Observed over about 55 real transitions: the next prompt is the last 1 letter (85%),
    -- last 2 letters (13%) or last 3 letters (2%) of the previous word.
    SuffixWeights = {0.85, 0.13, 0.02},
    HardWeight = 1.5,              -- v13.27: was 1.2 (v13.6: 2.0); proven-first + gate carry the safety, trap ranking can be hotter
    GoodBonus = 1.5,              -- v13.72: was 5.0 (v13.6: 1.2) - the 0.95 gate already enforces validity for every pick, so proven words no longer bury trap endings (gold/diamond plain picks); still a real preference among safe words
    TrustedRank = 18000,          -- ranked within this count, or proven valid by the server earlier: safe to play
    ShortWordRank = 9000,         -- words of 5 letters or fewer are often names or slang, so they need this rank unless proven
    FallbackRank = 90000,         -- only used when no trusted word fits the prompt; most frequent word wins, no trap
    EndingBonus = {y = 1.6, z = 2.2, q = 1.2, j = 1.2, v = 0.7},  -- extra hardness for a one-letter ending; x is left out because the server replaced it twice
    RankWeight = 0.22,
    Noise = 0.7,
    HardCommonRank = 30000,       -- "common" words used to judge how hard a start letter is
    MinPromptWords = 0,  -- v11: was 20 (assumed the server replaces sparse endings). Disproved: 126 of 1864 handovers were under 20 words, NS was handed out. Old note:          -- ASSUMPTION (unverified): endings with fewer words get replaced by the server
    CommonRank = 60000,           -- words ranked above this count as common (safe for the server)
    RankLimit = 150000,
    MinWordLen = 3,
    MaxWordLen = 18,               -- v13.20: was 12 (v13.6: 14); no letter limit - validity gate + budget maxRem still guard acceptance and typing time

    -- typing speed (seconds between keys). v10: keys are sent without waiting for the server, so this is the real pace.
    -- Casual used to come out at about 0.09-0.10 s per key (0.06 planned plus a 55-70 ms server round trip); 0.095 keeps that.
    KeyDelayMean = 0.141,          -- v13.1: 85 WPM (5 characters per word -> 60/(85*5) = 0.141 s per key); was 0.12 (100 WPM) in v13.0
    KeyDelaySigma = 0.30,
    KeyDelayMin = 0.095,   -- v13.67: was 0.075 (hurry bursts on long words felt inhuman; floor raised)           -- v13.30: was 0.065 (v12.1: 0.024). Hard floor between two keys; hurry mode goes to 78% of it for short words, never lower for 10+ letter words
    KeyDelayMax = 0.60,
    WordSpeedSigma = 0.25,        -- each word gets its own speed factor
    HesitationChance = 0.05,
    HesitationMin = 0.15,
    HesitationMax = 0.38,

    -- reaction
    ThinkMin = 0.55,                -- v12.1: was 0.10 (recalling a word and starting to type takes a person over half a second)                -- v8.2: was 0.30
    ThinkMax = 1.25,                -- v12.1: was 0.40                -- v8.2: was 0.85
    ThinkPerLetter = 0.035,
    LongThinkChance = 0.04,       -- sometimes a longer pause, like reading a hard prompt
    SubmitMin = 0.14,
    SubmitMax = 0.38,

    -- mistakes
    WordTypoChance = 0.03,        -- v13.14: was 0.09 (v8.2: 0.35); typo bursts waste tight budgets and dirty the display
    SecondTypoChance = 0.15,
    ThirdTypoChance = 0.35,       -- chance of a third mistake in words of 9+ letters once a second one happened
    BurstShare = 0.25,            -- share of mistakes that are 2-3 wrong keys in a row
    BurstMax = 3,      -- chance of a second mistake in longer words
    TypoNoticeMin = 0.22,
    TypoNoticeMax = 0.55,

    -- timing safety
    SafetyMargin = 2.0,
    MaxRetries = 1,            -- v13.2: 1 retry (2 submissions) per turn; was 4 (5 submissions, every rejection is a strike)
    MinRetryBudget = 2.0,

    ChoicesMode = "easiest",      -- letter pick when the game offers letter choices (unverified mode)
    TypeOnUnknownQuestion = false,
    -- Word length and aggression grow with the number of MY turns in the current match (reset when a match ends).
    -- Length caps are hard limits for the pick; they widen only when no candidate fits the prompt.
    Phases = {
        {name = "opening", from = 1, maxLen = 10, trap = 0.85, rankWeight = 0.25, lenSoft = 7, lenPenalty = 0.20, noise = 0.9, pick = {1.0, 1.0}},   -- v13.72: max aggression from turn 1 (was trap 0.45/rankWeight 0.70 - frequency crushed difficulty, gold-class picks)
        {name = "build",   from = 3, maxLen = 11, trap = 0.95, rankWeight = 0.20, lenSoft = 8, lenPenalty = -0.05, noise = 0.7, pick = {0.85, 0.97}},   -- v13.72: was trap 0.65/rankWeight 0.50
        {name = "squeeze", from = 5, maxLen = 14, trap = 1.15, rankWeight = 0.15, lenSoft = 8, lenPenalty = -0.25, noise = 0.5, pick = {0.8, 0.95}},   -- v13.72: was trap 0.80/rankWeight 0.35
        {name = "dirty",   from = 7, maxLen = 18, trap = 1.45, rankWeight = 0.18, lenSoft = 9, lenPenalty = -0.35, noise = 0.35, pick = {0.92, 0.99}},   -- v13.72: was trap 1.10/rankWeight 0.40
    },

    -- Hydra pet, ability "Duplicate": every 5 turns the whole word becomes the opponent's prefix.
    -- From the ability source: it only triggers when the server's prefix check on the full word returns more than 3.
    Hydra = {
        Enabled = true,
        Every = 5,                -- ASSUMPTION: cooldown counted in my own turns; the script lowers it if it observes shorter gaps
        RequirePet = true,        -- v12.2: no Duplicate planning when my seat is known and holds no pet
        ReadyConfidence = 0.75,   -- how strongly to plan for a trigger while it should be ready
        MinTotal = 3,             -- OBSERVED: "network" (3 continuing words here, all 3 common) triggered it; anything lower is untested
        MinCommon = 3,
        EligibleBonus = 1.0,
        IneligiblePenalty = 2.0,
        TopN = 300,               -- how many top candidates get a continuation count
        SafeEnabled = true, SafeBonus = 10.0, InflectedBonus = 1.5,   -- v13.88: cross-locale safety rule (HYDRA_PETS analysis): word safe iff an available language list has >=5 continuations, none shorter than word+5 (veto). Bonus added to Duplicate gain when predicted ready; see HydraTrig.safePrefix. v13.88b: raised 6->10 (user wants maximal Duplicate trapping; bounded-trap set 5-9 in both lists measured empty, per-locale trap words ride this bonus). v13.89b: InflectedBonus for already-inflected plays (expansions not expansion - denies the copycat reply)
        -- v12.5: after Duplicate fires the opponent answers with any unused word that starts with my word. Plain forms of it
        -- (plural, -ed, -ing, -er, -ly ...) are the cheapest answers, so they weigh more than other continuations.
        -- Server eligibility is not touched. UNCALIBRATED weights: nobody has measured how opponents answer whole-word prompts.
        Forms = {Enabled = true, FormWeight = 2.0, MidWeight = 0.5, RareWeight = 0.1, JunkWeight = 0.03},
        -- v12.6: whether Duplicate fires depends on the SERVER's word count for my whole word, not on the script's "common" count.
        -- OBSERVED 2026-11-30 (2 matches, ability ready by the script's own cooldown count). raw = dictionary words that start with
        -- the word (itself excluded, used words ignored). Fired at raw 13 (usher), 14 (whiz), 21 (girl), 36 (know), 60 (honey);
        -- did not fire at raw 7 (apart), 7 (your), 1 (ownership), 0 (oops). The model is a threshold fitted to these observations
        -- (the cut with the fewest errors, softened by a logistic whose width follows the gap between the nearest observations on
        -- both sides); every later Hydra turn is appended to File and refits it. Enabled = false restores the v12.5 common-word gate.
        Trigger = {
            Enabled = true, File = "Hydra_WordGame/trigger_obs.json", MaxObs = 400, MinObsRaw = 4, MinScale = 1.5, PMin = 0.03, PMax = 0.97,
            Seed = {{"usher", 13, true}, {"whiz", 14, true}, {"girl", 21, true}, {"know", 36, true}, {"honey", 60, true},
                    {"apart", 7, false}, {"your", 7, false}, {"ownership", 1, false}, {"oops", 0, false}},
        },
    },

    -- v12.1: on my last heart a picked word must reach this validity when any candidate does (same idea as Execution.MinValid,
    -- but for my own survival). With no candidate above the floor the normal pick is used.
    Survival = {Enabled = true, AtHearts = 1, MinValid = 0.97},   -- v13.6: was 0.90; on the last heart only near-certain words when any exist

    -- v12.2: every normal pick must reach this validity when any candidate does; with none above it the old pick is used.
    -- Strikes came from trap words with validity 0.54-0.80. Lower MinValid to trade safety for a harder trap.
    Gate = {Enabled = true, MinValid = 0.95},   -- v13.6: was 0.90; tier-3 (0.90 prior) words now only play when nothing safer exists
    MineralBonus = 0.5,             -- v13.4: score bonus for mineral/gem/ore words (Dict.Minerals, merged in loadDictionary)
    EntoBonus = 0.7,                -- v13.5: score bonus for -ento/-endo/-ando pressure words (Dict.Ento); they hand the next player nto/ndo/to prompts
    Alien = {Enabled = true, Bonus = 1.5, KillBonus = 16},   -- v13.8/v13.19: Extraterrestrial (Alien) pet, Extend ability: every ~3 rounds it adds a letter to the NEXT player's prefix at AnswerBegan, weighted toward their rarer continuations. Bonus scales expected difficulty of the extended prompt (alienExtDifficulty); KillBonus scales P(extension leaves <=2 continuations) (Dict.alienKillScore)
    Rime = {Enabled = true, StackBonus = 8.0, BuildImpossibleWeight = 12.0, ThirdBonus = 6.0, ThirdHardWeight = 3.0, ImpossibleWeight = 60.0},   -- v13.95/v13.96(maximized): Rime pet "Shadow" (abilityCollection.rime): a correct word ending -x/-ly/-ing/-mn gains a stack; at 3 stacks the NEXT player's round loses 6s (TimeModifier Round=1 Add=-6 at EndRound). Building stacks pay StackBonus + BuildImpossibleWeight*impossibleScore; the triggering (3rd) stack pays ThirdBonus + ThirdHardWeight*(handover difficulty margin) + ImpossibleWeight*impossibleScore so the steal lands on a dead-end handover whenever one exists in the gated pool. See Dict.rimeBonus/LilyApi.RimeCheck
    Victim = {Enabled = true, WeakWeight = 1.5, FailWeight = 2.0, SlowRatio = 1.25},   -- v13.9: per-victim prompt weaknesses (the player after me: fails add FailWeight, slow-vs-own-baseline answers add up to 1) scale trap scoring via victimExpectedDifficulty
    Spam = {Enabled = true, Bonus = 20, DeadBonus = 8, Manual = {ak = 0.60, ez = 0.65, eak = 0.30, is = 0.30, iss = 0.25, ais = 0.40, ery = 0.90, ary = 0.75, iz = 0.60, tz = 0.65, az = 0.25, ay = 0.28, exy = 0.85, ory = 0.85, nly = 0.85, dd=0.85, fs=0.85, gg=0.85, gm=0.85, hs=0.80, ht=0.85, ii=0.80, ks=0.80, ld=0.85, lp=0.85, ls=0.85, lt=0.85, nc=0.85, nn=0.85, nt=0.85, nx=0.88, rf=0.80, rg=0.80, rl=0.85, rm=0.85, rn=0.85, rr=0.85, rs=0.85, rt=0.80, tt=0.85, uo=0.88, uy=0.85, vy=0.80, wd=0.85, xt=0.88, yl=0.85, ym=0.85, yn=0.85, yr=0.85, ys=0.85, yx=0.88, zz=0.88, ahs=0.85, ats=0.85, bly=0.85, cks=0.88, cky=0.88, cta=0.88, cto=0.85, cts=0.85, dge=0.88, dle=0.88, dly=0.88, eae=0.88, eck=0.85, eds=0.85, eed=0.88, een=0.85, ees=0.85, ejo=0.85, esa=0.85, ets=0.88, eys=0.85, eza=0.85, ffs=0.88, ght=0.88, gic=0.88, hly=0.88, hts=0.85, iad=0.88, ial=0.88, ias=0.88, ics=0.88, ids=0.85, ied=0.88, ien=0.88, ier=0.85, ies=0.85, ify=0.88, igo=0.85, ils=0.88, ios=0.85, ird=0.88, ity=0.85, ium=0.88, ius=0.88, iva=0.85, ize=0.88, lds=0.88, lls=0.88, lly=0.85, lty=0.88, lve=0.88, mba=0.80, mbo=0.85, nca=0.88, nce=0.88, nch=0.88, nco=0.85, ncy=0.88, nda=0.88, nde=0.88, ndi=0.88, nds=0.88, ney=0.85, nge=0.88, ngo=0.85, ngs=0.88, nks=0.88, nny=0.88, nse=0.85, nta=0.88, nto=0.88, nts=0.88, nty=0.88, nza=0.88, ods=0.85, ogo=0.85, ogy=0.85, oic=0.85, ols=0.85, oms=0.85, omy=0.88, ong=0.85, ood=0.85, oon=0.85, opy=0.88, ots=0.88, rca=0.88, rce=0.88, rch=0.85, rda=0.88, rde=0.88, rdo=0.88, rds=0.88, rge=0.85, rks=0.88, rly=0.85, rma=0.88, rme=0.88, rms=0.85, rna=0.88, rne=0.88, rno=0.88, rns=0.88, rra=0.88, rre=0.88, rro=0.88, rry=0.88, rse=0.88, rta=0.88, rte=0.85, rth=0.88, rto=0.88, rts=0.88, sms=0.88, sse=0.85, sts=0.88, ths=0.85, tle=0.88, tly=0.88, tta=0.88, tte=0.88, tty=0.85, ual=0.85, uan=0.85, uar=0.85, uas=0.88, uck=0.85, uco=0.88, ude=0.85, uea=0.88, ued=0.88, uee=0.88, uen=0.88, ueo=0.88, ues=0.85, uia=0.88, uis=0.88, ume=0.80, ums=0.85, uts=0.85, xed=0.85, xes=0.88, xis=0.85, yle=0.85, yos=0.85, ype=0.85, yte=0.88, zca=0.88, zco=0.88, fd = 0.90, cg = 0.90, gs = 0.85, rd = 0.85, dz = 0.85, sz = 0.85, vz = 0.85, lk = 0.80, lm = 0.80, wn = 0.80, ws = 0.80, nf = 0.80, nv = 0.80, vt = 0.80, vp = 0.85, ck = 0.85, lf = 0.75, rk = 0.75, ff = 0.80, nd = 0.80, rb = 0.80, rv = 0.80, wk = 0.80, ns = 0.75, bd = 0.65, bg = 0.70, bm = 0.70, bda = 0.80, aii = 0.80, aqi = 0.80, bka = 0.80, azz = 0.80, bts = 0.80, aow = 0.80, ays = 0.75, bby = 0.70, bbi = 0.70, ix = 0.90, ia = 0.80, eft = 0.75, ft = 0.85, ng = 0.85, hd = 0.85, sd = 0.80, bs = 0.85, nk = 0.85, nz = 0.85, rp = 0.85, ie = 0.85, ue = 0.85, wt = 0.85, nh = 0.85, hl = 0.85, dm = 0.85, fc = 0.85, mb = 0.80, hm = 0.80, yp = 0.80, wp = 0.80, ll = 0.85, ndo = 0.90, nte = 0.85, ida = 0.80, ion = 0.70, ais = 0.70, dad = 0.70, ura = 0.65}},   -- v13.15/v13.27/v13.28/v13.29/v13.34/v13.39: deliberate dead-prompt spam at the victim (see spamBonus); floors from losses to ak/ez/is/ais spam + lifetime opponent kill rates (ery 5/6, iz 6/8, ary 2/2, tz 4/9, az 2/7, ay 12/43) + v13.39 mined zero/near-zero-continuation endings over the full 368k dictionary (fd/cg/dz/sz/vz have NO continuations at all; gs/rd/lk/lm/wn/ws/lf/rk/nf/nv/vt/vp/bg/bm none either - e.g. stripings, aboard, himself, beanstalk; ck/ff/nd/ns/rb/rv/wk have 1-4; dead 3-letter: lambda, hawaii, iraqi, babka, pizzazz, redoubts, miaow; DeadBonus=8 scores floors>=0.70 with zero remaining continuations by raw handover weights, bypassing CountModel x0.03 suppression; v13.40 ia=0.60 offense floor: only 13 ENABLE ia-starters exist, all obscure)
    ShieldDragon = {Enabled = true, RechargeRounds = 8, BurstWindow = 6},   -- v13.59: HeartDragon shield tracking (behavioral: pop = fail at/past heart threshold with no heart drop; recharge/window are estimates, config not located client-side)
    IndoTrap = {Enabled = true, NgBonus = 6, XPenalty = 6},   -- v13.49: vs flagged Indonesian victims (Dict.Indo): prefer -ng endings, suppress x endings (user directive)
    LilyDenial = {Enabled = true, Bonus = 6},   -- v13.25: when the victim has Lily, bonus for words whose likely handovers have NO 10+ letter continuation (leaf denial: no leaf, no heal) - see Dict.leafDenial; MaxLen1/MaxLen2 precomputed in loadDictionary
    Impossible = {Enabled = true, Bonus = 25, MinP = 0.90, MinPLastHeart = 0.97},   -- v13.31: zero-continuation handover plays (Dict.impossibleScore / Dict.killerWord), gated by validity
    ChatPause = {Enabled = true},   -- v13.16: pause typing while the user is typing in chat / any non-answer TextBox (resumes the same word after)

    -- Prompts with very few words (like ia, gs, lx): no typos, short thinking, wider word pool, more retries.
    RarePromptCount = 120,
    RareMaxRetries = 2,            -- v13.2: was 8 (9 submissions); rare prompts are exactly where guesses burn strikes

    -- v8 validity model. Measured against this server's answers: the ENABLE Scrabble list holds 732 of 895 accepted
    -- words but only 9 of 47 rejected ones, while the old word list held all 47 rejected ones. So ENABLE words
    -- (4+ letters) count as trusted. Names and brands the server also accepts are not in ENABLE; those stay on the
    -- old frequency rule.
    UnprovenPenalty = 1.2,        -- v13.6: was 0.5; trusted-by-list words the server never accepted push much less against proven ones
    RareTrap = 0.35,             -- weight of the opponent's prompt difficulty when picking a word for a rare prompt
    RareOffDictPenalty = 3.0,     -- rare prompt: words missing from ENABLE and not server-proven are last resort
    -- v8.3: measured over two real matches, about 5 of 16 very obscure hard-ending picks were rejected, and the retry
    -- used to fall back to an easy ending. Obscure words now cost more, every rejection in a match makes the next
    -- obscure pick costlier, and the first retry keeps the trap but only uses well-known words.
    ObscureRank = 90000,          -- ranked worse than this (or unranked) and not server-proven counts as obscure
    ObscurePenalty = 1.6,
    CarefulRank = 30000,          -- retry after a rejection: only server-proven or ranked within this count
    OffDictPenalty = 2.0,         -- normal prompt: a trusted-by-frequency word that ENABLE lacks (names, brands) and the server never accepted
    NewMatchIdle = 75,            -- seconds without a round update that count as a new match
    -- v8.4 validity model. The server accepts names, places and brands (Kyoto, Yerevan, Netflix) that words_alpha lacks
    -- and rejects some real dictionary words and every inflection of a rejected word seen so far (kythe, kythed, kything).
    -- Each candidate gets a probability of being accepted from its tier (see tierOf). Priors come from the accepted and
    -- rejected words stored in your AutoTypeWords files; the script then updates the tier rates from its own answers.
    NamePool = true,              -- names and places that have a frequency position become candidates
    NameRankLimit = 120000,       -- raw frequency position limit for name candidates
    TierPriors = {0.99, 0.98, 0.90, 0.65, 0.56, 0.45, 0.65, 0.40},
    TierPriorWeight = 8,          -- how many own answers it takes for a tier's observed rate to outweigh its prior
    ShortWordFactor = 0.6,        -- words of 3 letters or fewer outside tier 1 are often abbreviations the server rejects
    RareValidityWeight = 5.0,     -- rare prompt: weight of log(probability accepted) against the trap value; surviving beats trapping
    NonTrustedValidityWeight = 1.5,
    BadFamilyPenalty = 1.2,       -- normal prompt: inflection or spelling variant of a word the server rejected
    FamilyRejectFactor = 0.30,
    FamilyGoodBoost = 1.15,
    TrustedValidityWeight = 3.0,   -- v13.6: was 1.2; acceptance probability matters more than trap value in trusted scoring
    ScarceSafeWords = 25,
    ScarceValidityWeight = 4.0,
    -- v9.0
    PrefixSync = true,            -- before typing, compare the answer box with the announced prompt; Extend/Glitch rewrites are played as shown
    PrefixSettle = 0.22,          -- seconds to let the round's own redraw finish before the box is read (taken out of the think time)
    MaxReplans = 2,
    LastResortGuesses = 1,        -- prompt with no word in any list: this many unlisted guesses per turn (a timeout costs the same strike)
    LastResortMinLen = 4,

    -- v9.1: foreign words as extra hard endings. Played in ranked and casual alike; the observed accept rate decides how often.
    Foreign = {
        Enabled = true,
        Lang = "es",                  -- Spanish: the list I have with the most words ending in z (498 forms in your probe_es_index.json)
        SourceBig = "AutoTypeWords/probe_es_index.json",
        SourceCache = "FTW_v9/es_ends.txt",
        EndLetters = {z = true},
        Prior = 0.30,                 -- ASSUMPTION, not measured: chance the server accepts a Spanish word from this account
        PriorWeight = 4,              -- how many own results outweigh the prior
        ProvenP = 0.60,               -- observed rate at or above this: no per-match limit
        ProbePerMatch = 1,            -- below ProvenP: at most this many foreign tries per match
        GiveUpBad = 3,                -- this many rejections with zero acceptances switch foreign words off for good
        Bonus = 0,
    },
    -- v10: Z pressure. Hands the next player a Z prompt (or TZ / ZZ) as often as the prefix allows, from the first turn on
    -- instead of waiting for the late phases. Only words the normal validity model already trusts can win, and the bonus shrinks
    -- with the word's chance of being accepted, so a doubtful word never beats a safe one just for ending in z.
    -- v12.8: Hint pet reader. The pet's ability prints "hint: <prompt><1-3 letters>" in the gameplay window (a valid word START taken
    -- from the server's word tree, never a whole word). The label is found by its text, so no UI path is hardcoded.
    Hint = {
        Enabled = true,
        WaitMax = 0.4,                -- seconds at the start of a turn to wait for a hint when one is expected (taken out of the think time)
        ExpectAfterTurns = 4,         -- UNCALIBRATED: the pet fires every 10 rounds; wait only when this many of my turns passed since the last hint
        Bonus = 3.0,                  -- score added to a word that starts with prompt+hint, scaled by the word's validity (never overrides validity)
        MaxAge = 45,                  -- seconds a hint stays usable for the same prompt
        LogFile = "Match_Script_Improved/hint_obs.json",
        MaxObs = 300,
        parse = function(self, text)
            if type(text) ~= "string" or not text:find("hint:", 1, true) then return nil end
            local t = text:gsub("<[^>]*>", ""):lower()
            local letters = t:match("hint:%s*([a-z]+)")
            if letters and #letters >= 2 and #letters <= 24 then return letters end
            return nil
        end,
        active = function(self, State, prefix)
            local h = State.hint
            if not h or os.clock() - h.t > self.MaxAge then return nil end
            if #h.full > #prefix and h.full:sub(1, #prefix) == prefix then return h.full end
            return nil
        end,
        expected = function(self, State)
            local ht = State.hintTurn
            if not ht or State.matchTurns < ht then return true end
            return State.matchTurns - ht >= self.ExpectAfterTurns
        end,
        bonus = function(self, hf, w, p)
            if hf and w:sub(1, #hf) == hf then return self.Bonus * math.min(1, (p or 0) / 0.9) end
            return 0
        end,
        record = function(self, row)
            pcall(function()
                if not self.obs then
                    local okR, d = pcall(function() return HttpService:JSONDecode(readfile(self.LogFile)) end)
                    self.obs = (okR and type(d) == "table" and type(d.obs) == "table") and d.obs or {}
                end
                row.t = os.time()
                self.obs[#self.obs + 1] = row
                if #self.obs > self.MaxObs then table.remove(self.obs, 1) end
                local dir = self.LogFile:match("^(.*)/[^/]+$")
                if dir and not isfolder(dir) then makefolder(dir) end
                writefile(self.LogFile, HttpService:JSONEncode({obs = self.obs}))
            end)
        end,
    },
    -- v12.7: TZ spam. From turn 1, whenever a server-proven word ending in "tz" starts with the prompt, it is played ahead of every
    -- non-tz word (hard priority, not a score nudge). Only words rated MinValid or better qualify (server-proven words are 0.995),
    -- so a doubtful word never gets in. Measured in handovers.csv: all 55 logged tz-ending words were handed the one-letter prompt Z.
    TzSpam = {
        Enabled = true,
        Endings = {tz = true},        -- 1 to 3 letter endings that get priority; add z = true to push every proven Z ending the same way
        MinValid = 0.95,              -- v13.6: was 0.90, matches the raised gate
        LocaleCapMinValid = 0.70,     -- v13.99: under es/pt every non-LocSet word caps at pValid 0.70, so MinValid alone made tz spam fully dormant there; Enable/Good/LocSet tz words at the cap qualify (never on last heart)
        MaxLen = 18,                  -- v13.20: was 10; lets long proven tz words (kilohertz, slivovitz) past the opening/build length caps
        Bonus = 40,                   -- added to the score of an eligible word so it beats any non-tz word
        YieldToHydraFP = 1.10,        -- above 1 = tz always wins, even on turns where Duplicate is ready; 0.80 would let a near-certain Duplicate word take the turn
        LogFile = "Match_Script_Improved/tz_obs.json",
        MaxObs = 400,
        ends = function(T, w)
            for k = 1, 3 do
                if #w > k and T.Endings[w:sub(-k)] then return true end
            end
            return false
        end,
    },
    -- v14.00: NC trap. Words ending -nc (zinc/sync/franc/blanc/cinc class) hand the opponent the 2-letter prompt "nc" whenever the server rolls a 2-letter handover; "nc" has ZERO real continuations in every list (76 dictionary strings start with nc, all fragments/abbreviations - live scan 2026-12-13), so a delivered nc prompt is a lost heart. Delivery is NOT guaranteed: the count model learned the server rarely hands 0-continuation endings (bin factor ~0.04), so most -nc words still hand the easy 1-letter "c" prompt - the trap is nearly free to take when the prompt fits (short common words), not a guaranteed kill. Zinc is server-proven (Good p=0.995) so the proven scorer boosts it hardest; in pickWord only gate-eligible -nc words are forced (p>=0.95, or the 0.70 es-cap with Enable/Good/LocSet - the spammy class), never on the last heart, never in safe/careful retries.
    NcTrap = {
        Enabled = true,
        Bonus = 40,          -- pickWord hard priority for eligible -nc words (mirrors TzSpam.Bonus)
        ProvenBonus = 25,    -- bestProvenWord bonus for -nc endings (zinc beats zircon-class proven rivals; proven pool = zero added validity risk)
    },
    ZPressure = {
        Enabled = true,
        EndBonus = {z = 3.2},                  -- added to the score of a word whose last letter is listed
        PairBonus = {tz = 1.2, zz = 0.8},      -- extra for last-two-letter endings whose own prompt is almost unplayable
        FullBonusAt = 0.90,                    -- acceptance chance at which the full bonus applies
        AlwaysTop = true,                      -- if the best-scored word ends in a pressure letter, play it (no random fall to #2 or #3)
    },

    -- v10: learn which prompts really break opponents. Counts opponent turns per prompt and the ones that end with that
    -- player losing a life (takeDamage), then nudges the ending score toward prompts that hurt more than average.
    Opponent = {
        Enabled = true,
        MinObs = 4,                            -- turns seen with a prompt before it influences anything
        PriorStrength = 6,                     -- pseudo-turns pulling a prompt's failure rate toward the global rate
        Weight = 5.0,                          -- score per 1.0 of failure rate above the global rate (0.2 above = +1.0)
        File = "Typing_Script_Improved/opponent_prompts.json",
    },

    -- v10.1: the game moves you to the AFK server after AFK.Threshold seconds (900, read from the game) without REAL mouse or
    -- keyboard input. Typing through the game's event bus does not count, so long auto-typing sessions end there.
    AntiAFK = {
        Enabled = true,
        Nudge = true,                          -- press NudgeKey now and then so the game's idle timer sees real input
        NudgeKey = Enum.KeyCode.F13,           -- not bound to anything in this game's settings
        NudgeEvery = 240,                      -- seconds (capped to a third of the game's threshold, randomised +-15%)
        BlockAfkTeleport = true,               -- safety net: drop the idle timer's own teleport("Afk") call
        RobloxIdle = true,                     -- VirtualUser click on LocalPlayer.Idled (Roblox's own idle kick)
    },

    -- v11: dead prompts and next-player pressure. Everything marked ASSUMPTION is uncalibrated.
    -- Evidence behind v11: 126 of 1864 recorded handovers had a prompt with under 20 words (ley and rey have 3 to 4 words),
    -- gs and lx were handed out, and a player was handed NS, a prompt where the server accepted only "nsa" and rejected
    -- ten other words. So the server does hand out sparse and nearly dead prompts.
    Rescue = {
        MaxGuesses = 1,               -- v13.2: was 3; one blind guess per turn (each rejected guess is a strike)
        Relaxed = {Enabled = true, MinP = 0.20},   -- v12.9: rescue step 2, any unused list word ignoring phase/length/budget limits; MinP UNCALIBRATED
        Sowpods = {Enabled = true, MinLen = 3},    -- v12.9: rescue step 3, SOWPODS words outside words_alpha (server acceptance unproven)
        StopAtStrikes = 4,            -- the strike UI has 5 slots (read from the game); after the first guess no guess uses the last slot
    },
    DeadEnd = {
        Enabled = true,
        -- remaining words (ENABLE plus server-proven, minus words used this match) -> how dead the prompt counts
        Levels = {[0] = 1.0, [1] = 0.7, [2] = 0.45, [3] = 0.3, [4] = 0.2},
        FailRate = 0.90,              -- ASSUMPTION: share of players who lose a life on a prompt with no word left (the server also takes some names no list holds)
        ScorePerKill = 18,            -- v13.27: was 12; score points per 1.0 of added chance that the next player loses a life
        FullBonusAt = 0.90,           -- acceptance chance of my word at which the full bonus applies
        SparseBelow = 20,             -- a 2 or 3 letter ending with fewer words counts as sparse when learning how often the server hands them out
    },
    Execution = {
        Enabled = true,
        Hearts = 2,                   -- ASSUMPTION: every player starts a match with 2 hearts (the game's heart bar defaults to MaxHealth = 2)
        RecentRounds = 2,             -- the next player lost a life within this many turns: press harder
        SlowSeconds = 8,              -- ASSUMPTION: median answer time of the next player at or above this counts as weak
        MinValid = 0.95,              -- v13.6: was 0.88; pressure never plays a word the validity model rates below this (a rejected word costs me strikes)
        TrapMultiplier = {1.0, 1.35, 1.8},  -- normal, press, execute
        -- v12.3, UNCALIBRATED: a next player with no lost life, enough turns and a fast median answer counts as press level, because normal-level trapping has not converted against a flawless opponent (one opponent went 274 turns without losing a life).
        FlawlessPress = {Enabled = true, MinTurns = 12, MinSamples = 6, MaxMedian = 3.5},
    },
    Handover = {
        Enabled = true,
        MinObs = 40,                  -- handovers observed (all players, not only my words) before the 1/2/3 letter weights move
        PriorStrength = 25,
        File = "Typing_Script_Improved/handover.json",
        -- v12.3: per word-length handover model. Counts per length bucket (upper bounds listed, last bucket open-ended), shrunk toward the global weights.
        LengthModel = {Enabled = true, Buckets = {4, 6, 8, 10, 12}, PriorStrength = 20, SeedFromLog = true},
        -- v12.4: how often the server hands out an ending depends on how many words start with it (see the CountModel block).
        -- Set Enabled = false to get the exact v12.3 behaviour for this feature.
        CountModel = {
            Enabled = true,
            Edges = {0, 4, 9, 19, 49, 99, 299},   -- upper bounds of the continuation-count bins (words that START with the ending); last bin is open
            MinWordLen = 5,                      -- only words of this length or more are counted (matches the analysis in WordBomb_Strategy/LOG.md)
            PriorStrength = 4,                   -- pseudo-words pulling a bin's rate toward the overall rate of that ending length
            MinFactor = 0.03,                    -- clamp on bin rate / overall rate
            MaxFactor = 2.5,
            MinTotal = 60,                       -- observations of one ending length before the factor moves anything
            SeedFromLog = true,
            Watch = {"ns", "bd", "tm", "pt", "pn", "ct", "cw", "ia"},   -- endings the user asked about; only reported in the startup log, never forced
        },
    },

    -- v11.1: learn which prompts make opponents SLOW, not only which ones make them lose a life (life losses are rare:
    -- about 1 in 10 opponent turns, so they need a long time to say anything). Every answered opponent turn gives a sample:
    -- ln(answer time / that player's own running average). A prompt's shrunk mean becomes a difficulty bonus.
    Latency = {
        Enabled = true,
        MinObs = 6,               -- samples of one prompt before it moves anything
        PriorStrength = 4,        -- pseudo-samples at ratio 1.0 (0 in log terms) pulling the mean toward "average"
        Weight = 1.5,             -- ASSUMPTION, uncalibrated: difficulty units per 1.0 of mean ln(ratio)
        Clamp = 0.8,              -- cap on the bonus in difficulty units
        BaselineAlpha = 0.12,     -- running average speed of one opponent in one match
        BaselineMin = 5,          -- answers from that opponent before its baseline is trusted
        MaxRatio = 4,             -- one sample counts at most 4x faster / 4x slower than the baseline
        File = "FTW_v11_1/latency.json",
    },
    -- v11.1: every handover (word played -> prompt the server gave next) goes to a CSV so the 1/2/3 letter roll can be tested.
    HandoverLog = {
        Enabled = true,
        File = "FTW_v11_1/handovers.csv",
        FlushEvery = 20,          -- seconds between file writes
    },

    -- v12: Lily pet (ability "Bud": a correct word of 10+ letters grows a leaf, 5 leaves heal 1 HP; source: abilityCollection.lily).
    -- Bloom cannot heal above MaxHP and only BlueCat raises MaxHP (to 3, on its owner), so with Lily the useful cap is 2 hearts.
    Lily = {
        Enabled = true,
        Mode = "hurt",                -- "hurt": 10+ letter words only while I have lost a heart; "always": whenever Lily is not negated
        MinLen = 10,                  -- GrowLeaf MinLength in the game's ability source
        MaxLen = 18,                  -- v13.20: was 14; capped again by MaxWordLen (now also 18)
        DefaultMaxHP = 2,             -- used until a setHealth event says otherwise (the game's heart bar defaults to 2)
        Negators = {Void = true, CatEmoji = true, Glacielle = true},  -- PetId of pets that negate or disable another pet
        MaxAttempts = 2,              -- Lily words tried in one turn before normal play takes over
        RetryMinBudget = 4.0,         -- seconds left that a second Lily word needs
        MinValid = 0.96,              -- v13.6: was 0.90; a Lily word needs this validity estimate (a rejected word is a strike, not a leaf)
        AvoidFullHP = true,           -- v13.98: at full hearts with Lily equipped (hurt mode only), normal play forbids 10+ letter words in pickWord/bestProvenWord/killerWord/fbRelaxed - no wasted leaves/Bloom; long words only when nothing shorter exists
        DesperateMinValid = 0.70,     -- v13.98: hurt and no normal answer (or leaves>=3, i.e. 1-2 long words from Bloom): relaxed long-word rescue, answers the prompt AND grows a leaf. v14.01: relaxed picks ALSO require a real-vocab class (Good/Enable/LocSet) in pickLilyWord - under es every tier-6 fragment sits at the 0.70 cap, so the number alone admits debris (leegatioen autopsy)
        DesperateBudgetFraction = 0.85,
        BankLeaves = 4,               -- v14.01: leaf-bank target (user directive) - farm 10+ words until 4 leaves are banked, even at full hearts from match start; at 4 the bank stops (5th leaf at full HP = wasted Bloom), while hurt one more long word Bloom-heals instantly. After a strike takes a leaf, compensation farming regains it (see lilyCheck drop detection)
        BankEnabled = true,           -- v14.01: bank farming active in hurt mode (Mode="always" already farms whenever not negated)
        BudgetFraction = 0.60,        -- estimated typing time of the word must fit in this share of the time left
        SeatRadius = 4.0,             -- studs from a chair at which a character counts as seated there (measured: 1.5 seated, 7.4+ otherwise)
        ValidityWeight = 2.0,         -- score weights, uncalibrated
        RankWeight = 0.15,
        LenPenalty = 0.25,            -- per letter above MinLen: longer words cost typing time and risk
        TrapWeight = 0.5,             -- how much of the normal "hard ending for the next player" score the Lily pick keeps
        Noise = 0.3,
    },
    TranslateEN = {Enabled = true},   -- v13.90f: GuiTranslator (below) renders Spanish UI text in English: built-in ES->EN phrase dict + cached MyMemory fallback for other Spanish-looking labels
    InFlightWait = 1.2,                        -- v10: longest wait for unanswered keystrokes before pressing Enter
    Debug = true,
}

local FILES = {
    Alpha = {
        Path = "AutoTypeWords/cache_words_alpha.txt",
        Url = "https://raw.githubusercontent.com/dwyl/english-words/master/words_alpha.txt",
        MinSize = 3000000,
    },
    Freq = {
        Path = "AutoTypeWords/cache_count_1w.txt",
        Url = "https://norvig.com/ngrams/count_1w.txt",
        MinSize = 3000000,
    },
    Enable = {
        Path = "AutoTypeWords/cache_enable1.txt",
        Url = "https://raw.githubusercontent.com/dolph/dictionary/master/enable1.txt",
        MinSize = 1500000,
    },
    Caps = {
        Path = "AutoTypeWords/probe_words_dwyl_caps.txt",
        Url = "https://raw.githubusercontent.com/dwyl/english-words/master/words.txt",
        MinSize = 4000000,
    },
    Sowpods = {Path = "AutoTypeWords/probe_sowpods.txt", MinSize = 2000000},
    Tiers = "AutoTypeWords/tier_stats.json",
    Bad = "AutoTypeWords/bad_words.txt",
    Good = "AutoTypeWords/good_words.txt",
    Prompts = "AutoTypeWords/prompt_stats.json",
}

local DEFAULT_QUESTION = "Type a word starting with..."
local SUBMIT_RESERVE = 0.5

local KEY_NEIGHBORS = {
    q = "wa", w = "qes", e = "wrd", r = "etf", t = "ryg", y = "tuh", u = "yij", i = "uok",
    o = "ipl", p = "ol", a = "qszw", s = "awdxz", d = "serfcx", f = "drtgvc", g = "ftyhbv",
    h = "gyujnb", j = "huikmn", k = "jiolm", l = "kop", z = "asx", x = "zsdc", c = "xdfv",
    v = "cfgb", b = "vghn", n = "bhjm", m = "njk",
}

------------------------------------------------------------------ state
local State = {session = 0, pending = nil, lastMine = nil, matchTurns = carried.matchTurns or 0, lastRoundClock = nil, matchMisses = 0, heartsLost = carried.heartsLost or 0, rimeStacks = carried.rimeStacks or 0, alienOppTurns = carried.alienOppTurns or 0, alienLastFireOpp = carried.alienLastFireOpp, alienPhase = carried.alienPhase}
local Stats = {turns = 0, correct = 0, rejected = 0, noWord = 0, aborted = 0, typos = 0, replaced = 0, shifted = 0, lastResort = 0}
local Dict = {Ready = false, Sorted = {}, Valid = {}, Rank = {}, Count = {}, Common = {}, FallbackDifficulty = -8}
-- Observed: "marx" and "nix" both got the replacement prompt "s" instead of "x".
local PromptStats = {accepted = {}, fallback = {x = 2}}
local Used, Bad, Good = {}, {}, {}
local Hydra = {fires = 0, lastFireTurn = carried.lastFireTurn, gap = carried.gap, phase = carried.phase}
local Net = {gen = 0, inflight = 0, rtt = nil, keys = 0, errors = 0, stamps = {}}
local Opp = {stats = {}, records = {}, turns = 0, fails = 0, dirty = false}
local Lat = {stats = {}, n = 0, dirty = false}
local Handover = {n = 0, k = {0, 0, 0}, other = 0, sparseOffered = 0, sparseHanded = 0, dirty = false, byLen = {}}
local Foe = {p = {}, max = CONFIG.Execution.Hearts, turn = nil, prevUid = nil, round = 0}
local Me = {hp = nil, max = nil}   -- v12: my own hearts from takeDamage / regenerate / setHealth (nil = unknown, counts as full)
local Lily = {active = false, reason = "not checked", lastKey = nil, tried = 0, ok = 0}
local HANDOVER_PRIOR = {CONFIG.SuffixWeights[1], CONFIG.SuffixWeights[2], CONFIG.SuffixWeights[3]}
Used = carried.Used
local ContCache = {}
local UsedTally = {total = {}, common = {}}   -- per prefix: how many valid words this match already used
-- v13.80: BadTally lives on Dict (main-chunk 200-local limit - no new top-level locals)
local Conns = {}
local LogBuf = {}
local destroyed = false

math.randomseed(os.time() + math.floor(os.clock() * 1000))

------------------------------------------------------------------ helpers
local function log(fmt, ...)
    local ok, msg = pcall(string.format, fmt, ...)
    if not ok then msg = tostring(fmt) end
    LogBuf[#LogBuf + 1] = string.format("%.2f %s", os.clock(), msg)
    if #LogBuf > 300 then table.remove(LogBuf, 1) end
    if CONFIG.Debug then print("[FTW] " .. msg) end
end

local function notify(text)
    pcall(function()
        StarterGui:SetCore("SendNotification", {Title = "Finish The Word", Text = text, Duration = 4})
    end)
end

local function rand(a, b) return a + math.random() * (b - a) end
local function clamp(x, a, b) return math.max(a, math.min(b, x)) end

local function gauss()
    local u1, u2 = math.random(), math.random()
    return math.sqrt(-2 * math.log(u1 + 1e-12)) * math.cos(2 * math.pi * u2)
end

local function lognormal(mean, sigma)
    local mu = math.log(mean) - sigma * sigma / 2
    return math.exp(mu + sigma * gauss())
end

local function neighbor(ch)
    local s = KEY_NEIGHBORS[ch]
    if not s then return nil end
    local i = math.random(#s)
    return s:sub(i, i)
end

------------------------------------------------------------------ game event module
local okEvent, event = pcall(require, ReplicatedStorage.Services.Communication.event)
if not okEvent or type(event) ~= "table" or not event.fire or not event.remoteConnect then
    warn("[FTW] could not load the game's event module: " .. tostring(event))
    return
end

------------------------------------------------------------------ validity model (v8.4)
local BadFam, GoodFam = {}, {}
local SPELL_PAIRS = {{"ise", "ize"}, {"ised", "ized"}, {"ises", "izes"}, {"ising", "izing"}, {"isation", "ization"}, {"isations", "izations"}}

-- Marks the inflections, stems and British/American spellings of a word. A word's family inherits its fate:
-- kythe rejected makes kythes, kythed and kything unlikely; kyat accepted makes kyats likely.
local function addFamily(set, b, depth)
    local n = #b
    local function put(x) if x ~= b and #x >= 2 then set[x] = true end end
    put(b .. "s"); put(b .. "es"); put(b .. "d"); put(b .. "ed"); put(b .. "ing"); put(b .. "er"); put(b .. "ly")
    local last = b:sub(-1)
    if last == "e" then put(b:sub(1, -2) .. "ing") end
    if last == "y" then put(b:sub(1, -2) .. "ies"); put(b:sub(1, -2) .. "ied") end
    if n > 3 and last == "s" then put(b:sub(1, -2)) end
    if n > 4 and b:sub(-2) == "es" then put(b:sub(1, -3)) end
    if n > 4 and b:sub(-2) == "ed" then put(b:sub(1, -3)); put(b:sub(1, -2)) end
    if n > 4 and last == "d" then put(b:sub(1, -2)) end
    if n > 5 and b:sub(-3) == "ing" then put(b:sub(1, -4)); put(b:sub(1, -4) .. "e") end
    if n > 4 and b:sub(-2) == "er" then put(b:sub(1, -3)) end
    if n > 4 and b:sub(-2) == "ly" then put(b:sub(1, -3)) end
    if n > 4 and b:sub(-3) == "ies" then put(b:sub(1, -4) .. "y") end
    if not depth then
        for _, pr in ipairs(SPELL_PAIRS) do
            for k = 1, 2 do
                local from, to = pr[k], pr[3 - k]
                if n > #from and b:sub(-#from) == from then
                    local alt = b:sub(1, n - #from) .. to
                    set[alt] = true
                    addFamily(set, alt, true)
                end
            end
        end
    end
end

-- Tiers, from most to least likely accepted:
-- 1 frequent word (raw frequency position within 25000)   2 ENABLE word within 100000   3 ENABLE word within 250000
-- 4 ENABLE word that is rarer or unranked                  5 words_alpha word within 60000, not ENABLE
-- 6 any other words_alpha word                             7 name/place within 60000      8 other name/place
local function tierOf(w)
    local nm = Dict.Name
    if nm and nm[w] then return nm[w] <= 60000 and 7 or 8 end
    local raw = Dict.Raw and Dict.Raw[w]
    if raw and raw <= 25000 then return 1 end
    if Dict.Enable and Dict.Enable[w] then
        if raw and raw <= 100000 then return 2 end
        if raw and raw <= 250000 then return 3 end
        return 4
    end
    if raw and raw <= 60000 then return 5 end
    return 6
end

local TierStat = {}
for t = 1, 8 do TierStat[t] = {ok = 0, bad = 0} end

local function tierProb(t)
    local s = TierStat[t]
    local k = CONFIG.TierPriorWeight
    return (s.ok + k * CONFIG.TierPriors[t]) / (s.ok + s.bad + k)
end

local function pValid(w)
    if Bad[w] then return 0.01 end   -- v13.18: user-side rejection beats opponent-proven (language-scoped pools)
    if Good[w] then return 0.995 end
    local t = tierOf(w)
    local p = tierProb(t)
    if #w <= 3 and t > 1 then p *= CONFIG.ShortWordFactor end
    if BadFam[w] then
        p *= CONFIG.FamilyRejectFactor
    elseif GoodFam[w] then
        p = math.min(0.98, p * CONFIG.FamilyGoodBoost)
    end
    if State.locale == "es" or State.locale == "pt" then   -- v13.67/v13.69: locale-affinity calibration (YE autopsy: EN words capped at .85 still outranked the .77 Spanish pool and kept striking - yesterday-class picks over yerba-class answers)
        if Dict.LocSet and Dict.LocSet[w] then
            p = math.max(p, 0.90)   -- v13.69: locale-pool words are validator-native (model undervalues them at Name-tier .77); Spanish answers must outrank capped EN words
        else
            p = math.min(p, 0.70)   -- v13.69: was 0.85 cap (v13.67) - still above the Spanish pool; EN words now surface only in desperation pools. Good already returned above.
        end
    end
    return math.max(p, 0.01)
end

local function loadTierStats()
    local ok, body = pcall(readfile, FILES.Tiers)
    if not ok or type(body) ~= "string" then return end
    local okJ, data = pcall(HttpService.JSONDecode, HttpService, body)
    if not okJ or type(data) ~= "table" then return end
    for t = 1, 8 do
        local d = data[tostring(t)]
        if type(d) == "table" then
            TierStat[t].ok = tonumber(d.ok) or 0
            TierStat[t].bad = tonumber(d.bad) or 0
        end
    end
end

local function saveTierStats()
    local enc = {}
    for t = 1, 8 do enc[tostring(t)] = TierStat[t] end
    local ok, json = pcall(HttpService.JSONEncode, HttpService, enc)
    if ok then pcall(writefile, FILES.Tiers, json) end
end

local function noteOutcome(word, accepted)
    -- v12.9: words outside every loaded list (SOWPODS-only, foreign, frequency tokens) are not tier 6 words; keep them out of the tier statistics
    if Dict.Valid and not Dict.Valid[word] and not (Dict.Name and Dict.Name[word]) then return end
    local s = TierStat[tierOf(word)]
    if accepted then s.ok += 1 else s.bad += 1 end
    saveTierStats()
end

------------------------------------------------------------------ persistence
local function loadBad()
    local ok, body = pcall(readfile, FILES.Bad)
    if ok and type(body) == "string" then
        for w in body:gmatch("[a-z]+") do Bad[w] = true; addFamily(BadFam, w) end
    end
end

local function saveBad()
    local keys = {}
    for w in pairs(Bad) do keys[#keys + 1] = w end
    table.sort(keys)
    pcall(writefile, FILES.Bad, table.concat(keys, "\n"))
end

local GoodDirty, GoodSaving = false, false

local function loadGood()
    local ok, body = pcall(readfile, FILES.Good)
    if ok and type(body) == "string" then
        for w in body:gmatch("[a-z]+") do Good[w] = true; addFamily(GoodFam, w) end
    end
end

local function saveGood()
    if not GoodDirty then return end
    GoodDirty = false
    local keys = {}
    for w in pairs(Good) do keys[#keys + 1] = w end
    table.sort(keys)
    pcall(writefile, FILES.Good, table.concat(keys, "\n"))
end

local function markGood(w)
    if Good[w] or not w:find("^[a-z]+$") or #w < 2 or #w > 20 then return end
    Good[w] = true
    addFamily(GoodFam, w)
    GoodDirty = true
    if not GoodSaving then
        GoodSaving = true
        task.delay(10, function()
            GoodSaving = false
            saveGood()
        end)
    end
end

local function loadPromptStats()
    local ok, body = pcall(readfile, FILES.Prompts)
    if not ok or type(body) ~= "string" then return end
    local okJ, data = pcall(HttpService.JSONDecode, HttpService, body)
    if okJ and type(data) == "table" then
        for _, key in ipairs({"accepted", "fallback"}) do
            if type(data[key]) == "table" then
                for s, n in pairs(data[key]) do
                    if type(s) == "string" and type(n) == "number" then
                        PromptStats[key][s] = math.max(PromptStats[key][s] or 0, n)
                    end
                end
            end
        end
    end
end

local function savePromptStats()
    local ok, json = pcall(HttpService.JSONEncode, HttpService, PromptStats)
    if ok then pcall(writefile, FILES.Prompts, json) end
end

local function loadOpp()
    local ok, body = pcall(readfile, CONFIG.Opponent.File)
    if not ok or type(body) ~= "string" then return end
    local okJ, d = pcall(HttpService.JSONDecode, HttpService, body)
    if not okJ or type(d) ~= "table" then return end
    Opp.turns = tonumber(d.turns) or 0
    Opp.fails = tonumber(d.fails) or 0
    if type(d.prompts) == "table" then
        for p, st in pairs(d.prompts) do
            if type(p) == "string" and type(st) == "table" then
                Opp.stats[p] = {n = tonumber(st.n) or 0, f = tonumber(st.f) or 0}
            end
        end
    end
end

local function saveOpp()
    Opp.dirty = false
    pcall(function() if not isfolder("Typing_Script_Improved") then makefolder("Typing_Script_Improved") end end)
    local ok, json = pcall(HttpService.JSONEncode, HttpService, {turns = Opp.turns, fails = Opp.fails, prompts = Opp.stats})
    if ok then pcall(writefile, CONFIG.Opponent.File, json) end
end

local OppSaving = false
local function markOppDirty()
    Opp.dirty = true
    if OppSaving then return end
    OppSaving = true
    task.delay(15, function()
        OppSaving = false
        if Opp.dirty then saveOpp() end
    end)
end

------------------------------------------------------------------ v11.1: opponent answer-time learning
local function loadLat()
    local ok, body = pcall(readfile, CONFIG.Latency.File)
    if not ok or type(body) ~= "string" then return end
    local okJ, d = pcall(HttpService.JSONDecode, HttpService, body)
    if not okJ or type(d) ~= "table" then return end
    Lat.n = tonumber(d.n) or 0
    if type(d.prompts) == "table" then
        for p, st in pairs(d.prompts) do
            if type(p) == "string" and type(st) == "table" then
                Lat.stats[p] = {n = tonumber(st.n) or 0, sum = tonumber(st.sum) or 0}
            end
        end
    end
end

local function saveLat()
    Lat.dirty = false
    pcall(function() if not isfolder("FTW_v11_1") then makefolder("FTW_v11_1") end end)
    local ok, json = pcall(HttpService.JSONEncode, HttpService, {n = Lat.n, prompts = Lat.stats})
    if ok then pcall(writefile, CONFIG.Latency.File, json) end
end

local LatSaving = false
local function markLatDirty()
    Lat.dirty = true
    if LatSaving then return end
    LatSaving = true
    task.delay(20, function()
        LatSaving = false
        if Lat.dirty then saveLat() end
    end)
end

-- One answered opponent turn. The baseline is that opponent's own running average in this match, so a slow typist does not
-- make every prompt look hard. Needs BaselineMin earlier answers from the same opponent before it records anything.
local function noteLatency(f, prompt, rt)
    local L = CONFIG.Latency
    if not L or not L.Enabled or type(prompt) ~= "string" or prompt == "" or #prompt > 3 or prompt:find("[^a-z]") then return end
    if type(rt) ~= "number" or rt <= 0.2 or rt > 60 then return end
    local base, n = f.base, f.baseN or 0
    if base and n >= L.BaselineMin then
        local ratio = clamp(rt / base, 1 / L.MaxRatio, L.MaxRatio)
        local st = Lat.stats[prompt]
        if not st then st = {n = 0, sum = 0}; Lat.stats[prompt] = st end
        st.n += 1
        st.sum += math.log(ratio)
        Lat.n += 1
        markLatDirty()
        -- v13.9: victim-specific weakness - slow answers (vs own baseline) on a prompt feed trap scoring against that victim
        if f.uid == State.victim and CONFIG.Victim and CONFIG.Victim.Enabled and ratio >= CONFIG.Victim.SlowRatio then
            local wk = f.weak or {}
            f.weak = wk
            wk[prompt] = (wk[prompt] or 0) + math.min(1, ratio - 1)
        end
    end
    local r = base and math.min(rt, base * 3) or rt
    f.base = base and (base + L.BaselineAlpha * (r - base)) or r
    f.baseN = n + 1
end

------------------------------------------------------------------ v11.1: handover log
local HLog = {buf = {}, saving = false, headerDone = false}

local function flushHandoverLog()
    HLog.saving = false
    if #HLog.buf == 0 then return end
    local text = table.concat(HLog.buf, "\n") .. "\n"
    HLog.buf = {}
    local file = CONFIG.HandoverLog.File
    pcall(function() if not isfolder("FTW_v11_1") then makefolder("FTW_v11_1") end end)
    if not HLog.headerDone then
        local okE, exists = pcall(isfile, file)
        if not (okE and exists) then text = "unix_time,word,prompt,prompt_len,kind,sparse_offered,to_me\n" .. text end
        HLog.headerDone = true
    end
    if type(appendfile) == "function" then
        pcall(appendfile, file, text)
    else
        local okR, old = pcall(readfile, file)
        pcall(writefile, file, (okR and type(old) == "string" and old or "") .. text)
    end
end

-- kind: "ending" (prompt is the last 1-3 letters of the word), "other" (not an ending and no pet ability explains it)
local function logHandover(word, prompt, kind, offered, toMe)
    local H = CONFIG.HandoverLog
    if not H or not H.Enabled or type(word) ~= "string" or type(prompt) ~= "string" then return end
    HLog.buf[#HLog.buf + 1] = string.format("%d,%s,%s,%d,%s,%d,%d", os.time(), word, prompt, #prompt, kind, offered and 1 or 0, toMe and 1 or 0)
    if not HLog.saving then
        HLog.saving = true
        task.delay(H.FlushEvery, flushHandoverLog)
    end
end

------------------------------------------------------------------ dictionary
local function fetchText(spec)
    local okRead, cached = pcall(readfile, spec.Path)
    if okRead and type(cached) == "string" and #cached >= spec.MinSize then
        return cached
    end
    local ok, res = pcall(request, {Url = spec.Url, Method = "GET"})
    if ok and type(res) == "table" and res.StatusCode == 200
        and type(res.Body) == "string" and #res.Body >= spec.MinSize then
        pcall(writefile, spec.Path, res.Body)
        return res.Body
    end
    return nil
end

-- Live difficulty: valid words (ENABLE plus server-proven) that are still unused for the prefix.
-- Higher is harder for the player who has to answer it. Falls back to the plain word list without ENABLE.
local function rawDifficulty(s)
    if Dict.VCount then
        local tot = math.max((Dict.VCount[s] or 0) - (UsedTally.total[s] or 0), 0)
        local com = math.max((Dict.VCommon[s] or 0) - (UsedTally.common[s] or 0), 0)
        return -(0.7 * math.log(com + 1) + 0.3 * math.log(tot + 1))
    end
    return -(0.7 * math.log((Dict.Common[s] or 0) + 1) + 0.3 * math.log((Dict.Count[s] or 0) + 1))
end

local function isValidWord(w)
    if Bad[w] then return false end
    if Good[w] then return true end
    local vs = Dict.VSet
    if vs then return vs[w] == true end
    return true
end

-- Recount used words per 1/2/3 letter prefix. Called once per turn.
local function refreshUsedTally()
    local tot, com = {}, {}
    local vs, rank = Dict.VSet, Dict.Rank
    if vs then
        for w in pairs(Used) do
            if vs[w] then
                local r = rank[w]
                local isCommon = r and r <= CONFIG.HardCommonRank
                for k = 1, 3 do
                    if #w >= k then
                        local p = w:sub(1, k)
                        tot[p] = (tot[p] or 0) + 1
                        if isCommon then com[p] = (com[p] or 0) + 1 end
                    end
                end
            end
        end
    end
    UsedTally.total, UsedTally.common = tot, com
    if Dict.Ready then Dict.FallbackDifficulty = rawDifficulty("s") end
end

-- v13.80: recount lifetime-Bad words per 1/2/3 letter prefix. Called once per turn next to refreshUsedTally. Method on Dict (main-chunk local limit).
function Dict.refreshBadTally()
    local tot = {}
    for w in pairs(Bad) do
        for k = 1, 3 do
            if #w >= k then local p = w:sub(1, k); tot[p] = (tot[p] or 0) + 1 end
        end
    end
    Dict.BadTally = Dict.BadTally or {}
    Dict.BadTally.total = tot
end

local function isRarePrompt(prefix)
    if Dict.VCount then
        return (Dict.VCount[prefix] or 0) < CONFIG.RarePromptCount * (Dict.VScale or 0.5)
    end
    return (Dict.Count[prefix] or 0) < CONFIG.RarePromptCount
end

-- v13.2: a prompt is burned when the server has already rejected 3+ words starting with it (the iso/ak/ny/x clusters in the Bad file). On a burned prompt only a server-proven (Good) word is played if one is unused; otherwise a single guess. Feeding fresh obscure words into it turn after turn just fills the strike bar. Methods on Dict because this chunk is near the 200 local limit.
function Dict.promptIsDead(prefix) -- v13.74: dead only when most of the pool is burned (1-letter prefixes like i have thousands of words; 3 lifetime rejects proved nothing - illite turn autopsy)
    if type(prefix) ~= "string" or prefix == "" then return false end
    local plen, bads = #prefix, 0
    for w in pairs(Bad) do
        if w:sub(1, plen) == prefix then bads += 1 end
    end
    if bads < 3 then return false end
    local total = (Dict.VCount and Dict.VCount[prefix]) or Dict.Count[prefix] or 0
    return total == 0 or bads * 2 >= total
end

function Dict.bestGoodContinuation(prefix)
    local best, plen = nil, #prefix
    for w in pairs(Good) do
        if w:sub(1, plen) == prefix and w:find("^[a-z]+$") and #w > plen and not Used[w] and not Bad[w] then -- v13.73: untypeable-char guard
            if not best or #w < #best then best = w end
        end
    end
    return best
end

-- v13.3: shortest untried word for a burned prompt with no proven word left (likeliest to be in the server's dictionary). Own binary search because lowerBound is defined later in the chunk.
function Dict.deadGuessContinuation(prefix)
    local sorted = Dict.Sorted
    if not sorted then return nil end
    local plen = #prefix
    local lo, hi = 1, #sorted
    while lo <= hi do
        local mid = math.floor((lo + hi) / 2)
        if sorted[mid] < prefix then lo = mid + 1 else hi = mid - 1 end
    end
    -- v13.12: prefer by (pValid>=0.35 first, then tier, then shortest). Tier: 0 mineral/ento+ENABLE, 1 ENABLE, 2 mineral/ento or freq-ranked name, 3 any. Family-crushed known-bad variants (akene/akelas at p=0.21) only play when nothing else exists. v13.47: within tier 3 prefer HIGHEST pValid instead of shortest - shortest-in-tier3 is dwyl debris (the ku death: after the real ku pool burned in a 6p dirty table, shortest tier-3 guess was the 3-letter 'kue' p=0.54 over longer p~0.7 candidates; tiers 0-2 keep shortest, they are curated pools).
    local best, bestTier, bestAny, bestAnyTier, bestPw = nil, 99, nil, 99, 0
    local bestCommon, bestCommonPw, bestCommonRank, bestIsCommon = nil, 0, 999999, false   -- v13.93: highest-validity Enable/LocSet/Good candidate by (pw, then lowest freq rank)
    local i, total = lo, #sorted
    while i <= total do
        local w = sorted[i]
        if w:sub(1, plen) ~= prefix then break end
        if #w > plen and not Used[w] and not Bad[w] then
            local en = (((State.locale == "es" or State.locale == "pt") and Dict.LocSet and Dict.LocSet[w] == true) or ((State.locale ~= "es" and State.locale ~= "pt") and Dict.Enable and Dict.Enable[w] == true))   -- v13.69/v13.74: locale-exclusive trust (EN Enable no longer tier-0/1 under es/pt - illite autopsy: EN mineral tier0 beat Spanish LocSet tier1)
            local mi = (Dict.Minerals and Dict.Minerals[w]) or (Dict.Ento and Dict.Ento[w] and (Good[w] or (Dict.Enable and Dict.Enable[w]) or pValid(w) >= 0.85 or State.locale == "es" or State.locale == "pt"))   -- v13.21/v13.22: foreign ento words regain preferred tiers under es/pt locale
            local nm = Dict.Name and Dict.Name[w] and Dict.Raw and Dict.Raw[w] and Dict.Raw[w] <= 120000
            local tier = mi and (en and 0 or 2) or (en and 1 or 3)
            if nm and tier > 2 then tier = 2 end
            if not bestAny or tier < bestAnyTier or (tier == bestAnyTier and #w < #bestAny) then
                bestAny, bestAnyTier = w, tier
            end
            local pw = pValid(w)
            local isCommon = Good[w] or (Dict.Enable and Dict.Enable[w] == true) or (Dict.LocSet and Dict.LocSet[w] == true)   -- v13.93
            if isCommon and pw >= 0.35 then
                local r = (Dict.Rank and Dict.Rank[w]) or 999999
                if not bestCommon or pw > bestCommonPw or (pw == bestCommonPw and r < bestCommonRank) then bestCommon, bestCommonPw, bestCommonRank = w, pw, r end
            end
            if pw >= 0.35 and (not best or tier < bestTier or (tier == bestTier and ((tier < 3 and (#w < #best or (#w == #best and pw > bestPw))) or (tier >= 3 and pw > bestPw)))) then   -- v13.47: tier>=3 tiebreak by validity, not brevity. v13.90e: tier<3 equal-length tiebreak by validity too (meta autopsy: 5-letter tier1 'metad' p=0.91 alphabetical-first beat 'metal' p=0.98/'metas' p=0.995 and got rejected; user salvaged manually)
                best, bestTier, bestPw, bestIsCommon = w, tier, pw, isCommon and true or false
            end
        end
        i += 1
    end
    -- v13.93 (under autopsy: obscure Ento tier2 'unders' p=0.63 shortest beat common Enable words p=0.70, rejected, user salvaged manually): a common-pool word with >= validity displaces a non-common best below 0.9
    if best and bestCommon and bestCommon ~= best and bestPw < 0.9 and not bestIsCommon and bestCommonPw >= bestPw - 0.001 then return bestCommon end
    if best or bestAny then return best or bestAny end
    -- v13.35: no dictionary continuation exists at all (the leta case): synthesize the likeliest one-letter extension by pValid (letal-style) instead of returning nil/prompt-itself. One shot only - the caller tags dead-prompt picks as guessPick.
    local sb, sp = nil, -1
    for c = 97, 122 do
        local cand = prefix .. string.char(c)
        if not Used[cand] and not Bad[cand] then
            local p = pValid(cand)
            if p > sp then sb, sp = cand, p end
        end
    end
    return sb
end

-- v13.14: category prompts (server sends a gloss as QuestionLabel; the script used to skip the turn and eat a timeout strike). Gloss substring -> common-word list per category; crystal reuses the mineral pool.
Dict.Categories = {
    {n = "animal", g = "a living thing that can move", w = "cat dog horse cow pig sheep goat chicken duck mouse rabbit deer bear lion tiger elephant monkey zebra giraffe kangaroo wolf fox frog snake fish bird shark whale dolphin spider ant bee butterfly donkey camel llama alpaca bison buffalo leopard jaguar cheetah hyena otter beaver moose elk boar"},
    {n = "color", g = "what something looks like because of the light", w = "red blue green yellow black white orange purple pink brown gray gold silver violet indigo turquoise magenta cyan beige maroon navy teal olive coral ivory peach lavender mint crimson scarlet azure ruby emerald amber bronze copper tan rust khaki"},
    {n = "food", g = "something people can eat", w = "bread rice pasta pizza cheese burger sandwich soup salad cake cookie candy chocolate apple banana orange grape yogurt butter egg bacon sausage ham chicken beef pork fish shrimp tofu noodle pancake waffle muffin bagel tortilla burrito sushi taco"},
    {n = "fruit", g = "a food that grows from a plant", w = "apple banana orange grape strawberry blueberry raspberry blackberry cherry peach pear plum kiwi mango pineapple papaya fig date olive lemon lime melon watermelon apricot nectarine tangerine grapefruit cranberry currant gooseberry"},
    {n = "vegetable", g = "a plant or part of a plant that people can eat", w = "carrot potato tomato onion garlic pepper cucumber lettuce spinach cabbage broccoli cauliflower pea bean corn mushroom pumpkin squash zucchini eggplant radish celery beet turnip parsnip leek kale chard okra artichoke asparagus ginger"},
    {n = "meat", g = "food that comes from an animal", w = "beef pork chicken turkey duck lamb venison bacon ham sausage steak ribs brisket chuck sirloin"},
    {n = "seafood", g = "food that comes from water animals", w = "shrimp crab lobster oyster clam mussel scallop squid octopus salmon tuna cod bass trout eel anchovy sardine herring mackerel halibut sole"},
    {n = "drink", g = "a liquid people can swallow", w = "water juice milk coffee tea soda cola lemonade smoothie wine beer vodka whiskey gin rum tequila champagne cocoa latte espresso cider"},
    {n = "candy", g = "a small sugary treat", w = "chocolate caramel lollipop gummy licorice toffee fudge marshmallow jellybean peppermint butterscotch nougat taffy brownie"},
    {n = "cake", g = "a soft baked sweet food", w = "chocolate vanilla sponge carrot cheesecake cupcake brownie muffin poundcake fruitcake"},
    {n = "bird", g = "an animal with feathers", w = "eagle hawk falcon owl robin sparrow crow raven duck goose swan pelican penguin ostrich emu kiwi peacock flamingo parrot toucan woodpecker hummingbird cardinal bluebird turkey chicken pigeon seagull vulture condor albatross puffin"},
    {n = "fish", g = "an animal that lives in water", w = "salmon tuna bass trout cod herring sardine anchovy mackerel halibut sole perch pike carp catfish goldfish betta guppy angelfish swordfish marlin sturgeon eel shark ray skate"},
    {n = "mammal", g = "an animal that usually has hair or fur", w = "dog cat horse cow pig sheep goat deer bear lion tiger elephant monkey zebra giraffe kangaroo wolf fox rabbit mouse rat bat whale dolphin seal walrus otter beaver raccoon skunk moose elk bison buffalo cheetah leopard jaguar hyena gorilla chimpanzee orangutan"},
    {n = "reptile", g = "an animal with dry skin or scales", w = "snake lizard turtle crocodile alligator gecko chameleon iguana python cobra viper rattlesnake komodo tortoise anole skink"},
    {n = "snake", g = "a long reptile with no legs", w = "python cobra viper rattlesnake mamba krait boa adder asp anaconda sidewinder cottonmouth copperhead kingsnake"},
    {n = "insect", g = "a small animal with six legs", w = "ant bee beetle butterfly moth mosquito fly grasshopper cricket ladybug mantis cicada aphid flea tick louse termite cockroach dragonfly damselfly firefly caterpillar"},
    {n = "pet", g = "an animal people keep and care for", w = "dog cat fish bird rabbit hamster gerbil ferret turtle lizard snake parrot canary budgie goldfish betta mouse rat pony kitten puppy"},
    {n = "dog", g = "a kind or breed of dog", w = "labrador poodle beagle bulldog shepherd retriever husky corgi pug dalmatian boxer mastiff terrier spaniel collie doberman rottweiler chihuahua dachshund greyhound vizsla weimaraner akita"},
    {n = "shark", g = "a kind of shark", w = "tiger bull mako nurse lemon hammerhead reef megalodon thresher basking goblin"},
    {n = "vehicle", g = "something used to move people or things", w = "car truck bus train plane boat ship bicycle motorcycle scooter taxi van pickup jeep limousine ambulance tractor trailer caravan subway tram ferry kayak canoe raft yacht helicopter balloon rocket carriage wagon"},
    {n = "clothing", g = "something people wear", w = "shirt pants dress skirt jacket coat hat gloves scarf socks shoes boots jeans shorts sweater hoodie suit tie belt underwear pajamas robe vest blouse leggings tights mittens"},
    {n = "country", g = "a place with its own land", w = "france japan china india brazil canada mexico egypt nigeria kenya ethiopia morocco algeria spain italy germany poland norway sweden finland denmark ireland portugal greece turkey iran iraq pakistan nepal thailand vietnam malaysia indonesia philippines australia fiji peru chile colombia venezuela argentina cuba jamaica haiti panama"},
    {n = "body part", g = "one part of a person's", w = "head neck shoulder arm elbow wrist hand finger thumb chest back waist hip leg knee ankle foot toe eye ear nose mouth tooth tongue brain heart lung liver kidney skin blood vein nerve face chin cheek forehead jaw throat stomach rib skull spine heel palm nail"},
    {n = "plant", g = "a living thing that grows from the ground", w = "tree flower grass herb fern moss vine bush shrub cactus rose tulip daisy sunflower oak pine maple birch willow bamboo orchid lilac lavender jasmine lotus ivy sage thyme rosemary basil mint aloe yucca agave"},
    {n = "tree", g = "a tall plant with a hard stem", w = "oak pine maple birch willow cedar elm ash beech poplar spruce fir hemlock walnut chestnut sequoia redwood bamboo palm apple cherry peach plum olive fig magnolia dogwood juniper cypress"},
    {n = "metal", g = "a hard material that is usually shiny", w = "iron steel copper aluminum tin zinc lead nickel chromium cobalt manganese tungsten titanium gold silver platinum brass bronze mercury cadmium vanadium molybdenum"},
    {n = "element", g = "a basic kind of matter", w = "hydrogen helium lithium beryllium boron carbon nitrogen oxygen fluorine neon sodium magnesium aluminum silicon phosphorus sulfur chlorine argon potassium calcium scandium titanium vanadium chromium manganese iron cobalt nickel copper zinc gallium germanium arsenic selenium bromine krypton rubidium strontium yttrium zirconium niobium molybdenum technetium ruthenium rhodium palladium silver cadmium indium tin antimony tellurium iodine xenon cesium barium lanthanum cerium neodymium samarium europium gadolinium terbium dysprosium holmium erbium thulium ytterbium lutetium hafnium tantalum tungsten rhenium osmium iridium platinum gold mercury thallium lead bismuth polonium astatine radon francium radium actinium thorium uranium neptunium plutonium"},
    {n = "crystal", g = "a solid material with an orderly shape", minerals = true},
    {n = "jewelry", g = "something decorative people wear", w = "ring necklace bracelet earring tiara brooch pendant locket anklet choker circlet diadem gemstone jewel heirloom keepsake charm beads chain"},
    {n = "sport", g = "a game or activity where people use skill", w = "soccer football basketball baseball tennis golf hockey volleyball rugby cricket boxing wrestling skiing skating swimming running cycling surfing gymnastics archery fencing rowing kayaking climbing fishing hunting bowling badminton squash lacrosse polo sailing diving marathon triathlon"},
    {n = "musical instrument", g = "something used to make music", w = "piano guitar violin trumpet flute clarinet drums saxophone cello harp oboe trombone tuba banjo mandolin harmonica accordion keyboard organ xylophone marimba tambourine ukulele fiddle viola bassoon horn"},
    {n = "furniture", g = "something people use in a room", w = "chair table sofa couch bed desk lamp shelf cabinet drawer wardrobe dresser bench stool ottoman cupboard bookcase nightstand recliner futon hammock mirror rug carpet curtain armoire sideboard buffet"},
    {n = "weapon", g = "something used to fight, attack, or defend", w = "sword gun rifle pistol cannon knife dagger axe bow arrow spear lance hammer mace club sling catapult trebuchet missile rocket bomb grenade shotgun revolver musket crossbow"},
    {n = "job", g = "work a person does", w = "teacher doctor nurse farmer chef driver writer artist actor singer dancer engineer lawyer judge pilot sailor soldier guard baker butcher tailor barber plumber electrician carpenter mechanic painter hunter fisher miner builder architect scientist secretary clerk manager director professor student janitor"},
    {n = "emotion", g = "a feeling inside a person", w = "joy happiness sadness anger fear love hate pride shame guilt envy jealousy hope anxiety boredom excitement disgust surprise awe grief worry relief satisfaction frustration nostalgia loneliness"},
    {n = "currency", g = "money used in a place", w = "dollar euro pound yen yuan rupee peso franc lira kroner krone dinar dirham riyal ringgit baht dong rupiah rand sol quetzal lempira colon balboa bolivar guarani kip tugrik som dram lari tenge hryvnia ruble"},
    {n = "shape", g = "the form or outline of something", w = "circle square triangle rectangle oval hexagon pentagon heptagon octagon nonagon decagon sphere cube pyramid cone cylinder prism torus helix spiral crescent star heart diamond cross arrow trapezoid rhombus parallelogram kite semicircle sector arc polygon tetrahedron octahedron dodecahedron icosahedron"},
    {n = "hobby", g = "something people do for fun", w = "reading painting drawing writing photography gardening cooking fishing hiking camping cycling running swimming dancing singing chess knitting sewing woodworking pottery calligraphy astronomy birdwatching collecting travel journaling gaming"},
    {n = "u.s. president", g = "someone who has been president", w = "washington adams jefferson madison monroe jackson vanburen harrison tyler polk taylor fillmore pierce buchanan lincoln johnson grant hayes garfield arthur cleveland mckinley roosevelt taft wilson harding coolidge hoover truman eisenhower kennedy nixon ford carter reagan bush clinton obama trump biden"},
    {n = "chess opening", g = "a named way to start a chess game", w = "sicilian french spanish italian english scandinavian catalan dutch vienna philidor berlin london"},
    {n = "programming language", g = "a language people use to give instructions", w = "python java lua rust swift kotlin scala perl ruby php julia haskell fortran cobol pascal matlab sql html css javascript typescript golang csharp assembly basic lisp forth ada erlang elixir clojure groovy dart"},
    {n = "pokémon", g = "the name of a pokémon creature", w = "pikachu charizard bulbasaur squirtle eevee snorlax gengar dragonite mewtwo mew lugia hooh celebi rayquaza groudon kyogre dialga palkia giratina arceus lucario umbreon espeon flareon vaporeon jolteon leafeon glaceon sylveon chikorita cyndaquil totodile treecko torchic mudkip turtwig chimchar piplup snivy tepig oshawott chespin fennekin froakie rowlet litten popplio grookey scorbunny sobble sprigatito fuecoco quaxly"},
    {n = "anime", g = "the name of an animated show", w = "naruto bleach pokemon dragonball sailormoon gundam evangelion cowboybebop onepiece deathnote inuyasha berserk vagabond yugioh jojo akira fullmetal"},
    {n = "dinosaur", g = "a kind of ancient reptile", w = "tyrannosaurus triceratops stegosaurus brachiosaurus velociraptor allosaurus spinosaurus ankylosaurus diplodocus apatosaurus pterodactyl archaeopteryx compsognathus dilophosaurus gallimimus protoceratops edmontosaurus maiasaura argentinosaurus carnotaurus baryonyx"},
    {n = "constellation", g = "a named pattern of stars", w = "orion cassiopeia andromeda perseus pegasus lyra aquila cygnus draco leo virgo libra scorpius sagittarius capricornus aquarius pisces aries taurus gemini cancer hydra centaurus crux carina vela puppis"},
    {n = "god", g = "a powerful being from myth", w = "zeus thor odin apollo ares athena hades poseidon hera artemis aphrodite hermes dionysus anubis osiris isis freya loki balder heimdall tyr"},
    {n = "virus", g = "a tiny thing that can infect", w = "influenza coronavirus rhinovirus norovirus rotavirus hepatitis herpes measles mumps rubella varicella ebola marburg hiv sars"},
    {n = "fungus", g = "a living thing that is not a plant or animal", w = "mushroom toadstool truffle morel chanterelle porcini shiitake oyster reishi enoki portobello cremini mold yeast mildew rust smut blight canker"},
    {n = "pastry", g = "a baked food made with dough", w = "croissant danish scone biscotti baklava strudel turnover empanada tart pie eclair cannoli tiramisu babka brioche challah focaccia pita naan tortilla arepa churro beignet fritter cruller donut doughnut bun roll bagel pretzel waffle pancake crepe"},
    {n = "scientist", g = "a person who studies science", w = "biologist chemist physicist astronomer geologist botanist zoologist ecologist geneticist neurologist pharmacologist microbiologist virologist immunologist neuroscientist astrophysicist meteorologist oceanographer seismologist volcanologist entomologist ornithologist herpetologist paleontologist archaeologist anthropologist psychologist psychiatrist"},
    {n = "natural disaster", g = "a dangerous event caused by nature", w = "earthquake flood hurricane tornado tsunami volcano wildfire drought famine epidemic pandemic avalanche landslide blizzard heatwave hailstorm cyclone typhoon monsoon bushfire"},
    {n = "music genre", g = "a kind or style of music", w = "rock jazz blues classical opera rap country folk metal punk reggae disco funk soul gospel techno house trance ambient dubstep"},
    {n = "tableware", g = "something used for eating, drinking, or serving food", w = "plate bowl cup mug glass fork spoon knife chopsticks saucer platter tureen teapot kettle pitcher carafe decanter goblet tumbler chalice"},
    {n = "appliance", g = "a machine in a home", w = "refrigerator oven stove microwave dishwasher washer dryer freezer blender toaster mixer kettle vacuum furnace heater boiler fan lamp"},
    {n = "room", g = "a space inside a building", w = "kitchen bedroom bathroom hallway corridor attic basement garage porch patio balcony terrace den study office library pantry cellar vault closet chamber hall lobby stairway rooftop courtyard"},
    {n = "organ", g = "a body part that does an important job", w = "heart brain liver kidney lung stomach intestine spleen pancreas bladder thyroid pituitary adrenal thymus tonsil appendix uterus ovary prostate"},
    {n = "bone", g = "a hard body part that helps make a skeleton", w = "femur tibia fibula humerus radius ulna skull sternum clavicle scapula pelvis sacrum coccyx vertebra patella mandible maxilla cranium skeleton"},
    {n = "muscle", g = "a body part that helps the body move", w = "biceps triceps deltoid pectoral gluteus quadriceps hamstring calf forearm abdomen trapezius"},
    {n = "hairdo", g = "a way someone's hair is cut", w = "mohawk buzzcut bob pixie shag mullet ponytail braid bun perm fringe bangs pompadour quiff fade undercut topknot dreadlocks cornrows afro"},
    {n = "military rank", g = "a level or title in the military", w = "private corporal sergeant lieutenant captain major colonel general admiral commodore ensign brigadier marshal"},
    {n = "crime", g = "something against the law", w = "theft robbery burglary assault murder manslaughter arson fraud bribery perjury extortion kidnapping hijacking smuggling piracy vandalism"},
    {n = "sweet", g = "a sugary food people often eat", w = "chocolate candy caramel fudge toffee marshmallow licorice lollipop gummy brownie cookie cake honey sugar syrup jam jelly"},
    {n = "junk food", g = "food that is usually tasty but not very healthy", w = "burger pizza fries chips candy chocolate soda donut hotdog nachos pretzel popcorn cookie cake"},
}

-- v13.14: best category word for a label (exact name or gloss substring), honoring an optional prefix. Shortest candidate wins (common words the server likeliest knows).
function Dict.categoryWord(label, prefix)
    if type(label) ~= "string" or not Dict.Categories then return nil end
    local lab = label:lower()
    local plen = type(prefix) == "string" and prefix or ""
    for _, cat in ipairs(Dict.Categories) do
        if lab == cat.n or lab:find(cat.g, 1, true) then
            local best = nil
            local function consider(w)
                if (plen == "" or w:sub(1, #plen) == plen) and #w > #plen and not Used[w] and not Bad[w] then
                    if not best or #w < #best then best = w end
                end
            end
            if cat.minerals then
                if Dict.Minerals then for w in pairs(Dict.Minerals) do consider(w) end end
            elseif cat.w then
                for w in cat.w:gmatch("%a+") do consider(w) end
            end
            if best then return best end
        end
    end
    return nil
end

-- v13.14: the answer TextBox itself (ground truth for what tryAnswer submits; the Keys display lags ~0.15s per pop animation).
function Dict.findAnswerTextBox()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if not pg then return nil end
    for _, gui in ipairs(pg:GetChildren()) do
        if gui:IsA("ScreenGui") then
            local direct = gui:FindFirstChild("AnswerTextBox")
            if direct and direct:IsA("TextBox") then return direct end
        end
    end
    return nil
end

-- v13.16: true while the user is typing somewhere that is not the answer box (chat input, search/name fields).
function Dict.isChatting()
    if not (CONFIG.ChatPause and CONFIG.ChatPause.Enabled) then return false end
    local ok, tb = pcall(function() return UserInputService:GetFocusedTextBox() end)
    if not ok or tb == nil then return false end
    local ans = Dict.findAnswerTextBox()
    return ans == nil or tb ~= ans
end

function Dict.waitNotChatting(sid, deadline)
    local limit = deadline or (os.clock() + 15)
    local wasChatting = false
    while Dict.isChatting() and State.session == sid and CONFIG.Enabled and not destroyed and os.clock() < limit do
        if not wasChatting then
            wasChatting = true
            log("chat open: auto-typer paused")
        end
        task.wait(0.05)
    end
    if wasChatting and State.session == sid then log("chat closed: auto-typer resumed") end
    return State.session == sid and CONFIG.Enabled and not destroyed
end

local function loadDictionary()
    local alpha = fetchText(FILES.Alpha)
    if not alpha then return false, "word list unavailable" end

    local sorted, valid, count = {}, {}, {}
    local n, last, needSort = 0, "", false
    for w in alpha:gmatch("[^\r\n]+") do
        local len = #w
        if len >= 2 and len <= 18 and not w:find("[^a-z]") then
            n += 1
            sorted[n] = w
            valid[w] = true
            if w < last then needSort = true end
            last = w
            for k = 1, 3 do
                if len >= k then
                    local p = w:sub(1, k)
                    count[p] = (count[p] or 0) + 1
                end
            end
            if n % 25000 == 0 then task.wait() end
        end
    end
    if needSort then table.sort(sorted) end

    -- v8.4: names, places and brands the server accepts are missing from words_alpha. They come from the capitalised
    -- dwyl list and only count when they also have a frequency position.
    local capsSet = {}
    if CONFIG.NamePool then
        local capsText = fetchText(FILES.Caps)
        if capsText then
            local cl = 0
            for w in capsText:gmatch("[^\r\n]+") do
                cl += 1
                local lw = w:lower()
                if #lw >= 2 and #lw <= 18 and not lw:find("[^a-z]") then capsSet[lw] = true end
                if cl % 25000 == 0 then task.wait() end
            end
        end
    end

    local rank, ranked = {}, 0
    local raw, nameList, nameSet = {}, {}, {}
    local freq = fetchText(FILES.Freq)
    if freq then
        local lines = 0
        for line in freq:gmatch("[^\n]+") do
            lines += 1
            local w = line:match("^([a-z]+)\t")
            if w then
                if valid[w] then
                    ranked += 1
                    rank[w] = ranked
                    raw[w] = lines
                    if ranked >= CONFIG.RankLimit then break end
                elseif lines <= CONFIG.NameRankLimit and capsSet[w] and #w >= 2 and #w <= 18 then
                    raw[w] = lines
                    nameSet[w] = lines
                    nameList[#nameList + 1] = w
                end
            end
            if lines % 25000 == 0 then task.wait() end
        end
    end

    if #nameList > 0 then
        table.sort(nameList)
        local na, nb = #sorted, #nameList
        local merged = table.create(na + nb)
        local a, b, m = 1, 1, 0
        while a <= na or b <= nb do
            m += 1
            if b > nb or (a <= na and sorted[a] <= nameList[b]) then
                merged[m] = sorted[a]; a += 1
            else
                merged[m] = nameList[b]; b += 1
            end
            if m % 50000 == 0 then task.wait() end
        end
        sorted = merged
    end

    local common = {}
    for w, r in pairs(rank) do
        if r <= CONFIG.HardCommonRank then
            for k = 1, 3 do
                if #w >= k then
                    local p = w:sub(1, k)
                    common[p] = (common[p] or 0) + 1
                end
            end
        end
    end

    Dict.Sorted, Dict.Valid, Dict.Rank, Dict.Count, Dict.Common = sorted, valid, rank, count, common

    -- v13.25: max continuation length per 1/2-letter prefix (leaf-denial scoring vs healing victims)
    do
        local m1, m2 = {}, {}
        for _, w in ipairs(sorted) do
            local l = #w
            local a1 = w:sub(1, 1)
            if not m1[a1] or l > m1[a1] then m1[a1] = l end
            if l >= 2 then
                local a2 = w:sub(1, 2)
                if not m2[a2] or l > m2[a2] then m2[a2] = l end
            end
        end
        Dict.MaxLen1, Dict.MaxLen2 = m1, m2
    end
    Dict.Raw, Dict.Name = raw, nameSet

    -- ENABLE plus server-proven words: the set the game most likely accepts. Missing ENABLE keeps v7 behaviour.
    local enableText = fetchText(FILES.Enable)
    local ne = 0
    if enableText then
        local enableSet, vset, vcount, vcommon = {}, {}, {}, {}
        local function add(w)
            if vset[w] or Bad[w] then return end
            vset[w] = true
            local r = rank[w]
            local isCommon = r and r <= CONFIG.HardCommonRank
            for k = 1, 3 do
                if #w >= k then
                    local p = w:sub(1, k)
                    vcount[p] = (vcount[p] or 0) + 1
                    if isCommon then vcommon[p] = (vcommon[p] or 0) + 1 end
                end
            end
        end
        local lines = 0
        for w in enableText:gmatch("[^\r\n]+") do
            lines += 1
            if #w >= 2 and #w <= 18 and not w:find("[^a-z]") then
                ne += 1
                enableSet[w] = true
                add(w)
            end
            if lines % 25000 == 0 then task.wait() end
        end
        for w in pairs(Good) do add(w) end
        Dict.Enable, Dict.VSet, Dict.VCount, Dict.VCommon = enableSet, vset, vcount, vcommon
        Dict.VScale = ne / math.max(n, 1)
    end

    -- v13.4: mineral/gem/ore vocabulary merged into the dictionary so every picker path can use it (user request: minerals specially). Words already in words_alpha just get flagged in Dict.Minerals; new ones are added to Valid/Sorted/Count. Bad words are never resurrected.
    do
        local minerals, added, total = {}, 0, 0
        Dict.Minerals = minerals
        local mineralText = "quartz feldspar mica talc gypsum calcite dolomite aragonite fluorite halite sylvite cryolite pyrite pyrrhotite chalcopyrite galena sphalerite magnetite hematite limonite goethite chromite ilmenite rutile cassiterite wolframite scheelite molybdenite manganite uraninite pitchblende autunite carnotite thorite arsenopyrite stibnite orpiment realgar cinnabar pentlandite millerite niccolite sperrylite acanthite argentite azurite malachite cuprite tenorite brochantite atacamite dioptase chrysocolla bornite chalcocite covellite cerussite anglesite smithsonite hemimorphite willemite zincite siderite magnesite rhodochrosite strontianite witherite baryte celestine anhydrite epsomite borax ulexite colemanite kernite howlite danburite axinite apatite monazite xenotime perovskite titanite vanadinite pyromorphite wulfenite lodestone bauxite "
            .. "turquoise opal agate jasper chalcedony onyx carnelian sard sardonyx amethyst citrine topaz beryl emerald aquamarine heliodor morganite kunzite spodumene tourmaline garnet almandine pyrope spessartine grossular andradite uvarovite tsavorite peridot olivine zircon spinel corundum ruby sapphire diamond graphite amber jet pearl coral moonstone labradorite sunstone aventurine bloodstone heliotrope chrysoprase iolite tanzanite charoite sugilite lazurite phenakite hambergite jeremejevite helvine "
            .. "orthoclase albite anorthite microcline muscovite biotite phlogopite lepidolite chlorite pyrophyllite kaolinite illite smectite bentonite serpentine chrysotile asbestos antigorite enstatite hypersthene augite diopside hedenbergite aegirine actinolite tremolite hornblende glaucophane glauconite epidote clinozoisite zoisite vesuvianite idocrase lawsonite prehnite kyanite sillimanite andalusite cordierite staurolite dumortierite wollastonite rhodonite analcime chabazite natrolite scolecite stilbite heulandite clinoptilolite mordenite leucite nepheline sodalite hauyne lapislazuli datolite pollucite sulfur gold silver copper platinum palladium iridium osmium rhodium ruthenium anthracite lignite coal obsidian pumice perlite alabaster marble travertine limestone basalt granite slate shale sandstone conglomerate breccia soapstone steatite"
        for w in mineralText:gmatch("%a+") do
            if not minerals[w] then
                total += 1
                minerals[w] = true
                if not valid[w] and not Bad[w] then
                    valid[w] = true
                    added += 1
                    local lo, hi = 1, #sorted + 1
                    while lo < hi do
                        local mid = (lo + hi) // 2
                        if sorted[mid] < w then lo = mid + 1 else hi = mid end
                    end
                    table.insert(sorted, lo, w)
                    for k = 1, 3 do
                        if #w >= k then
                            local p = w:sub(1, k)
                            count[p] = (count[p] or 0) + 1
                        end
                    end
                end
            end
        end
        log("minerals: %d mineral/gem/ore words flagged (%d new to the dictionary)", total, added)
    end

    -- v13.5: -ento/-endo/-ando pressure pool (user request: an opponent struggles with these endings). Flagged in Dict.Ento and merged into Valid/Sorted/Count like minerals; Bad words are never resurrected. The difficulty scorer already rewards the sparse nto/ndo endings these hand over; EntoBonus makes the picker reach for them.
    do
        local ento, added, total = {}, 0, 0
        Dict.Ento = ento
        local entoText = "hablando cantando bailando mirando buscando trabajando estudiando cocinando caminando llegando pensando preguntando esperando jugando olhando falando ganhando brincando conversando desejando procurando pagando comprando levando deixando tomando ficando voltando entrando ajudando chamando contando cortando guardando imaginando lembrando mostrando observando preparando precisando apresentando representando considerando aumentando continuando executando organizando planejando treinando viajando gastando economizando funcionando operando utilizando realizando publicando anunciando explicando "
            .. "comiendo leyendo escribiendo viviendo durmiendo corriendo muriendo saliendo teniendo viniendo poniendo haciendo diciendo oyendo cayendo trayendo construyendo destruyendo influyendo conduciendo traduciendo produciendo reduciendo introduciendo sirviendo vistiendo pidiendo siguiendo eligiendo corrigiendo riendo sonriendo abriendo sufriendo protegiendo escogiendo recogiendo fingiendo compitiendo despidiendo impidiendo mintiendo sintiendo advirtiendo divirtiendo hirviendo descrevendo conhecendo reconhecendo aparecendo oferecendo parecendo crescendo descendo esquecendo obedecendo agradecendo acontecendo envolvendo desenvolvendo sabendo querendo perdendo vivendo correndo morrendo vendendo fazendo dizendo trazendo comendo bebendo lendo vendo tendo pondo escrevendo "
            .. "momento memento lento atento casamento nascimento movimento pensamento conhecimento sentimento apartamento documento instrumento juramento testamento fundamento comportamento falecimento aparecimento crescimento esquecimento arrependimento entretenimento estacionamento relacionamento desenvolvimento procedimento julgamento pagamento treinamento investimento financiamento equipamento departamento atendimento acompanhamento casamiento ayuntamiento nacimiento"
        for w in entoText:gmatch("%a+") do
            if not ento[w] then
                total += 1
                ento[w] = true
                if not valid[w] and not Bad[w] then
                    valid[w] = true
                    added += 1
                    local lo, hi = 1, #sorted + 1
                    while lo < hi do
                        local mid = (lo + hi) // 2
                        if sorted[mid] < w then lo = mid + 1 else hi = mid end
                    end
                    table.insert(sorted, lo, w)
                    for k = 1, 3 do
                        if #w >= k then
                            local p = w:sub(1, k)
                            count[p] = (count[p] or 0) + 1
                        end
                    end
                end
            end
        end
        log("ento pressure pool: %d words ending ento/endo/ando flagged (%d new to the dictionary)", total, added)
    end

    -- v13.11: ez-name pool (defense against ez-prompt spam: words_alpha has only 8 ez-words and Remaining("ez") reached 1). Common given names starting Ez are merged as name-pool words at tier-7 raw position so pValid and the garbage-pool name preference can reach them. Existing words keep their real Name/tier status untouched; Bad words are never resurrected.
    do
        local added = 0
        Dict.Name = Dict.Name or {}
        for w in ("ezio ezel ezana ezelle ezell ezekias ezmeralda"):gmatch("%a+") do
            if not valid[w] and not Bad[w] then
                valid[w] = true
                Dict.Name[w] = 55000
                added += 1
                local lo, hi = 1, #sorted + 1
                while lo < hi do
                    local mid = (lo + hi) // 2
                    if sorted[mid] < w then lo = mid + 1 else hi = mid end
                end
                table.insert(sorted, lo, w)
                for k = 1, 3 do
                    if #w >= k then
                        local p = w:sub(1, k)
                        count[p] = (count[p] or 0) + 1
                    end
                end
            end
        end
        if added > 0 then log("ez names: %d added to the dictionary (ez spam defense)", added) end
    end

    -- v13.12: Merriam-Webster ak words (akita/akkad fetched and verified at merriam-webster.com; akkadian confirmed in MW's nearby-words listing; akara is a standard MW headword). Merged as name-pool words like the ez block; Bad words are never resurrected. The server accepts only a narrow slice of ak* (akee/akin/akimbo/akron/akvavit/akees proven; aka/akela/akene/akc/akh/ako rejected), so these are educated candidates, not certainties.
    do
        local added = 0
        Dict.Name = Dict.Name or {}
        for w in ("akita akkad akkadian akara"):gmatch("%a+") do
            if not valid[w] and not Bad[w] then
                valid[w] = true
                Dict.Name[w] = 55000
                added += 1
                local lo, hi = 1, #sorted + 1
                while lo < hi do
                    local mid = (lo + hi) // 2
                    if sorted[mid] < w then lo = mid + 1 else hi = mid end
                end
                table.insert(sorted, lo, w)
                for k = 1, 3 do
                    if #w >= k then
                        local p = w:sub(1, k)
                        count[p] = (count[p] or 0) + 1
                    end
                end
            end
        end
        log("MW ak words: %d added to the dictionary (akita/akkad/akkadian/akara)", added)
    end

    -- v13.17: qi pool (alpha list has no qigong at all; the qi turn picked qindar on a coin flip among tier-4 equals and lost a heart). qigong is by far the commonest English qi- word and qis its plural; merged with frequency-prior raw positions (tier 1 / tier 5 validity) like the ez/MW blocks. Bad words never resurrected; existing words keep their real Raw/Rank untouched.
    do
        local added = 0
        local priors = {qigong = 12000, qis = 45000}
        for w, rawPos in pairs(priors) do
            if not valid[w] and not Bad[w] then
                valid[w] = true
                Dict.Raw[w] = rawPos
                Dict.Rank[w] = rawPos
                added += 1
                local lo, hi = 1, #sorted + 1
                while lo < hi do
                    local mid = (lo + hi) // 2
                    if sorted[mid] < w then lo = mid + 1 else hi = mid end
                end
                table.insert(sorted, lo, w)
                for k = 1, 3 do
                    if #w >= k then
                        local p = w:sub(1, k)
                        count[p] = (count[p] or 0) + 1
                    end
                end
            end
        end
        if added > 0 then log("qi words: %d added to the dictionary (qigong/qis)", added) end
    end

    -- v13.40: ia counter-pool starters (user request: counter ia prompts). The Valid ia pool had only 13 ENABLE words, so a match or two burns it; the SOWPODS ia words missing from Valid plus common Ia- names are merged as name-pool words (tier-7 raw position, same as the ez block), reached only after the proven/ENABLE starters run out. Bad words (ianus/iao) are never resurrected. Offense (words ending ia) is the Spam.Manual ia floor, not this block.
    do
        local added = 0
        Dict.Name = Dict.Name or {}
        for w in ("iambists iambographers iatrochemists iatrogenicities iatrogenies iatrogeny iain ianto ianthe iana"):gmatch("%a+") do
            if not valid[w] and not Bad[w] then
                valid[w] = true
                Dict.Name[w] = 55000
                added += 1
                local lo, hi = 1, #sorted + 1
                while lo < hi do
                    local mid = (lo + hi) // 2
                    if sorted[mid] < w then lo = mid + 1 else hi = mid end
                end
                table.insert(sorted, lo, w)
                for k = 1, 3 do
                    if #w >= k then
                        local p = w:sub(1, k)
                        count[p] = (count[p] or 0) + 1
                    end
                end
            end
        end
        if added > 0 then log("ia counter pool: %d words added to the dictionary (ia prompt defense)", added) end
    end

    -- v13.41: ak counter-depth, English side (user request). Remaining("ak") is 7 (the ENABLE/proven set: akee/akees/akin/akimbo/akron/akvavit/akvavits) and ak is dead-classified, so after those burn the turn falls to name guesses. The SOWPODS ak words missing from Valid are merged as Name+Raw tier-55000 words (deadGuessContinuation tier 2, above the tier-3 name pool); Bad words and their crushed families still lose via Bad/BadFam at pick time.
    do
        local added = 0
        Dict.Name = Dict.Name or {}
        Dict.Raw = Dict.Raw or {}
        for w in ("akaryote akaryotes akaryotic akatea akathisia akathisias akeakes akedah akedahs akenial akes akharas akineses akinesias akiraho akitas akkas akolouthos akolouthoses akoluthos akoluthoses akrasia akrasias akratic"):gmatch("%a+") do
            if not valid[w] and not Bad[w] then
                valid[w] = true
                Dict.Name[w] = 55000
                -- no Dict.Raw here (v13.56): Raw tiers these 2 in deadGuessContinuation where shortest wins, so 4-letter obscurities (aksa/akle, both server-rejected in the markie match) beat akita-class names; tier 3 tiebreaks by pValid instead
                added += 1
                local lo, hi = 1, #sorted + 1
                while lo < hi do
                    local mid = (lo + hi) // 2
                    if sorted[mid] < w then lo = mid + 1 else hi = mid end
                end
                table.insert(sorted, lo, w)
                for k = 1, 3 do
                    if #w >= k then
                        local p = w:sub(1, k)
                        count[p] = (count[p] or 0) + 1
                    end
                end
            end
        end
        if added > 0 then log("ak counter pool: %d SOWPODS ak words added to the dictionary (ak prompt defense)", added) end
    end

    -- v13.41: Tagalog ak words from tagalogtranslate.com/p/tl_en/ak (43 words, user request), merged ONLY when the validator language is Filipino/Tagalog (LocaleId tl-*/fil-*). Under en-us the server rejects Tagalog (ako/aku are already in Bad), and unconditional merges would pollute the dead-guess pool: deadGuessContinuation takes the SHORTEST word in a tier, so 4-letter Tagalog forms (akda/akay/akma) would displace akita/akkad-class name guesses on dead ak turns. Bad words never resurrected (ako auto-skipped); words already Valid (akin/akala/aking) keep their real status.
    do
        local lid = tostring(LocalPlayer.LocaleId or ""):lower()
        if lid:sub(1, 2) == "tl" or lid:sub(1, 3) == "fil" then
            local added = 0
            Dict.Name = Dict.Name or {}
            Dict.Raw = Dict.Raw or {}
            for w in ("akab akademya akala akalain akapin akapulko akasia akasya akay akayan akayin akbay akbayan akda aki akin aking akit akitin aklas aklasan aklat aklatan akma akmang ako akong akoy aksaya aksayahin aksesorya aksidente aktibidad aktibista aktibo aktibong akto aktor akuin akusahan akustika akyat akyatin"):gmatch("%a+") do
                if not valid[w] and not Bad[w] then
                    valid[w] = true
                    Dict.Name[w] = 55000
                    Dict.Raw[w] = 55000
                    added += 1
                    local lo, hi = 1, #sorted + 1
                    while lo < hi do
                        local mid = (lo + hi) // 2
                        if sorted[mid] < w then lo = mid + 1 else hi = mid end
                    end
                    table.insert(sorted, lo, w)
                    for k = 1, 3 do
                        if #w >= k then
                            local p = w:sub(1, k)
                            count[p] = (count[p] or 0) + 1
                        end
                    end
                end
            end
            if added > 0 then log("tagalog ak pool: %d words added to the dictionary (tl/fil locale ak defense)", added) end
        end
    end

    -- v13.42: Merriam-Webster wordfinder "begins with AK" list (130 words, user request). 63 were already Valid; the 67 missing are merged as Name+Raw tier-55000 words exactly like the v13.41 SOWPODS block (deadGuess tier 2, below the 0.95 gate, so they only play after the proven/ENABLE ak set runs out). Bad words are never resurrected (akh is in Bad and auto-skips; Bad-family variants like akeleys/akhs merge but lose via BadFam/pValid at pick time).
    do
        local added = 0
        Dict.Name = Dict.Name or {}
        Dict.Raw = Dict.Raw or {}
        for w in ("akaakais akalas akalis akamatsus akami akans akaroas akathist akathistoi akathistos akathists akawais akebis akekis akeldama akeleys akenobeites akeridae akerites akermanite akermanites akh akhissars akhmimics akhrots akhs akhundzadas akias akilter akims akinetes akkadians akkum akkums aklan aklanon aklanons aklans akle akles akolouthias akoluthias akoluthic akori akoris akosmism akosmisms akras akrochordites akropodion akropodions akroterions akroters aksa aksha aksumite aksumites aktograph aktographs akua akuammines akuas akules akunds akus akwapims akynesis"):gmatch("%a+") do
            if not valid[w] and not Bad[w] then
                valid[w] = true
                Dict.Name[w] = 55000
                -- no Dict.Raw here (v13.56): see the SOWPODS ak block - Raw made deadGuess pick aksa/akle-class 4-letter obscurities over akita; tier 3 + pValid tiebreak instead
                added += 1
                local lo, hi = 1, #sorted + 1
                while lo < hi do
                    local mid = (lo + hi) // 2
                    if sorted[mid] < w then lo = mid + 1 else hi = mid end
                end
                table.insert(sorted, lo, w)
                for k = 1, 3 do
                    if #w >= k then
                        local p = w:sub(1, k)
                        count[p] = (count[p] or 0) + 1
                    end
                end
            end
        end
        if added > 0 then log("MW ak pool: %d words added to the dictionary (ak prompt defense)", added) end
    end

    -- v13.43: ez counter-depth round 2 (user request via thefreedictionary.com/words-that-start-with-ez; TFD blocks fetchers with 403, so the verifiable sources are MW wordfinder ez - only 4 words: Ezechiel/Ezekiel/ezetimibe/Ezra - plus the dwyl name list and common-word lists). The ez Valid pool was 12 starters with Remaining=2 (proven: ezekiel, ezra; ezan/ezba are Bad). Merged as Name+Raw tier-55000 words like the ak blocks: MW headwords ezechiel/ezetimibe, common noun ezine, and given-name/biblical forms ezequiel/ezri/ezzo/ezara/ezarra/ezechias/eze. Unverifiable TFD snippet fragments (ezekwe/ezernet/ezerche/ezetrol) and dwyl debris (ezar/ezaria/ezarras/eziama/eziechiele) deliberately excluded.
    do
        local added = 0
        Dict.Name = Dict.Name or {}
        Dict.Raw = Dict.Raw or {}
        for w in ("ezechiel ezetimibe ezine ezequiel ezri ezzo ezara ezarra ezechias eze"):gmatch("%a+") do
            if not valid[w] and not Bad[w] then
                valid[w] = true
                Dict.Name[w] = 55000
                Dict.Raw[w] = 55000
                added += 1
                local lo, hi = 1, #sorted + 1
                while lo < hi do
                    local mid = (lo + hi) // 2
                    if sorted[mid] < w then lo = mid + 1 else hi = mid end
                end
                table.insert(sorted, lo, w)
                for k = 1, 3 do
                    if #w >= k then
                        local p = w:sub(1, k)
                        count[p] = (count[p] or 0) + 1
                    end
                end
            end
        end
        if added > 0 then log("ez pool 2: %d words added to the dictionary (ez prompt defense)", added) end
    end

    -- v13.44: eft/sesq counter-depth (user request: an opponent plays eft-ending and sesqui- words). eft starters in Valid were only efts/eftsoon/eftsoons/eftest; MW wordfinder also lists efter (merged here if missing). sesq had 50 Valid starters but ZERO server-proven (Good sesq list is empty; sesqui/sesquibasic are Bad), so the sesq prompt fell to p=0.72 ENABLE words; the MW sesq words missing from Valid are merged as Name+Raw tier-55000 words like the ak/ez blocks. Bad words never resurrected.
    do
        local added = 0
        Dict.Name = Dict.Name or {}
        Dict.Raw = Dict.Raw or {}
        for w in ("efter sesquidiploid sesquidiploids sesquipedalia sesquipedalisms sesquiplanes sesquiquadrates sesquisilicates sesquisulfide sesquisulfides sesquiterpenoid sesquialters sesquioxides"):gmatch("%a+") do
            if not valid[w] and not Bad[w] then
                valid[w] = true
                Dict.Name[w] = 55000
                Dict.Raw[w] = 55000
                added += 1
                local lo, hi = 1, #sorted + 1
                while lo < hi do
                    local mid = (lo + hi) // 2
                    if sorted[mid] < w then lo = mid + 1 else hi = mid end
                end
                table.insert(sorted, lo, w)
                for k = 1, 3 do
                    if #w >= k then
                        local p = w:sub(1, k)
                        count[p] = (count[p] or 0) + 1
                    end
                end
            end
        end
        if added > 0 then log("eft/sesq pool: %d words added to the dictionary (eft/sesq prompt defense)", added) end
    end

    -- v13.45: ezed + anky answers (user report: Erenn9191 survived an ez prompt by playing ezed - absent from Valid, so the proven pool learns it only if the locale filter passes it; and the anky prompt he died on). ezed is merged as a server-PROVEN word (Good=true, opponent acceptance is proof) with Name+Raw tier so the proven-first locale filter can reach it; ezes/ezing are its unverified paradigm siblings (Name+Raw candidates only). The anky pool already held all 29 dwyl ankyl- starters (Pick(anky)=ankylosing, ENABLE); only the ENABLE plurals ankylosaurs/ankylosauruses/ankylostomiases were missing. Bad words never resurrected.
    do
        local added = 0
        Dict.Name = Dict.Name or {}
        Dict.Raw = Dict.Raw or {}
        for w in ("ezed ezes ezing ankylosaurs ankylosauruses ankylostomiases"):gmatch("%a+") do
            if not valid[w] and not Bad[w] then
                valid[w] = true
                Dict.Name[w] = 55000
                Dict.Raw[w] = 55000
                if w == "ezed" then Good[w] = true end   -- accepted by the server when played by Erenn9191 vs the ez prompt (user report)
                added += 1
                local lo, hi = 1, #sorted + 1
                while lo < hi do
                    local mid = (lo + hi) // 2
                    if sorted[mid] < w then lo = mid + 1 else hi = mid end
                end
                table.insert(sorted, lo, w)
                for k = 1, 3 do
                    if #w >= k then
                        local p = w:sub(1, k)
                        count[p] = (count[p] or 0) + 1
                    end
                end
            end
        end
        if added > 0 then log("ezed/anky pool: %d words added (ezed server-proven via opponent play)", added) end
    end

    -- v13.51: dead-ending enders audit (user-supplied fd/dz/sd/hd list). Most were already Valid at p=0.29-0.68 (abbreviations afd/cfd/mfd/usb-class - gate-blocked, correctly: the server rejects abbreviations) and needed nothing. The real dictionary headwords missing from Valid are merged as Name+Raw tier-55000 words: gaidhealtachd (Scots Gaelic-ness), camanachd (shinty), vozhd (Russian leader transliteration), lodz (city name). Skipped as unverified: musd, paysd, zuhd. Manual hd=0.85/sd=0.80 floors added alongside (VCount[hd]=VCount[sd]=0; gaidhealtachd/camanachd/vozhd all end hd).
    do
        local added = 0
        Dict.Name = Dict.Name or {}
        Dict.Raw = Dict.Raw or {}
        for w in ("gaidhealtachd camanachd vozhd lodz"):gmatch("%a+") do
            if not valid[w] and not Bad[w] then
                valid[w] = true
                Dict.Name[w] = 55000
                Dict.Raw[w] = 55000
                added += 1
                local lo, hi = 1, #sorted + 1
                while lo < hi do
                    local mid = (lo + hi) // 2
                    if sorted[mid] < w then lo = mid + 1 else hi = mid end
                end
                table.insert(sorted, lo, w)
                for k = 1, 3 do
                    if #w >= k then
                        local p = w:sub(1, k)
                        count[p] = (count[p] or 0) + 1
                    end
                end
            end
        end
        if added > 0 then log("hd pool: %d words added to the dictionary (dead-ending trap words)", added) end
    end

    -- v13.60: ak gap-fill from the full local wordlists (user: word-completer software test). Mining enable+sowpods+dwyl+alpha+popular+count lists yields 177 unique ak words; 40 were missing from Valid (4 Bad-rejected akc/akers/akh/akira auto-skipped). The recognizable names/places among the missing are merged as Name-tier (no Raw, per v13.56 tier lesson): pharaoh/city names (akhenaten/akhetaton/akhnaton), surnames (akhmatova/akkerman/akutagawa/akerley), given names (akihito/akili/akeyla/akeylah), places (akhisar/akiachak/akiak/akmolinsk/aktyubinsk/akure/akyab/akutan/aksum/akziv/akhaia) and akins. Skipped: German compounds (aktiengesellschaft), Indonesian akademi (en-validator reject class), obscurities akaba/akanke/akaska/aksoyn/aklog/akerboom/aksoyn.
    do
        local added = 0
        Dict.Name = Dict.Name or {}
        for w in ("akhenaten akhetaton akhnaton akhmatova akhisar akihito akiba akili akins akkerman akutagawa akutan aksum akmolinsk aktyubinsk akure akyab akiachak akiak akziv akerley akeyla akeylah akhaia akmola akimboer"):gmatch("%a+") do
            if not valid[w] and not Bad[w] then
                valid[w] = true
                Dict.Name[w] = 55000
                added += 1
                local lo, hi = 1, #sorted + 1
                while lo < hi do
                    local mid = (lo + hi) // 2
                    if sorted[mid] < w then lo = mid + 1 else hi = mid end
                end
                table.insert(sorted, lo, w)
                for k = 1, 3 do
                    if #w >= k then
                        local p = w:sub(1, k)
                        count[p] = (count[p] or 0) + 1
                    end
                end
            end
        end
        if added > 0 then log("ak gap pool: %d words added to the dictionary (ak prompt depth)", added) end
    end

    -- v13.62: Word Completer dictionary dump (user request: add ALL its words). The completer exe (Word_CompleterV4.4) packs its dictionary compressed (no plain strings in the binary; not zlib/deflate streams); extracted from the running process memory as UTF-16LE strings (182,146 distinct candidates incl. scan noise) by the agent, saved as AutoTypeWords/completer_mem16.txt. Load-time filter: len 3..18, has vowel [aeiouy], no triple-repeat runs (scan fragments), not Valid, not Bad. Batch LINEAR merge (not per-word inserts) into Sorted IN PLACE (Dict.Sorted and the local share the array); Name-tier only, no Raw (v13.56 lesson). VCount untouched (remainingFor pools unchanged).
    do
        local okC, ctext = pcall(function() return readfile("AutoTypeWords/completer_mem16.txt") end)
        if okC and type(ctext) == "string" and #ctext > 1000 then
            Dict.Name = Dict.Name or {}
            local cand, scanned = {}, 0
            for w in ctext:gmatch("[a-z]+") do
                scanned += 1
                local len = #w
                if len >= 3 and len <= 18 and not valid[w] and not Bad[w] and w:find("[aeiouy]") and not w:find("(.)%1%1") then
                    cand[#cand + 1] = w
                end
            end
            table.sort(cand)
            local merged, addedHere = {}, 0
            local function takeCand(w)
                valid[w] = true
                -- no Dict.Name (v13.66): memory-scan fragments must stay obscure-tier (p~.6), not Name-tier .77 - zezayez-class strikes came from completer fragments ranked as names
                addedHere += 1
                for k = 1, 3 do
                    if #w >= k then local p = w:sub(1, k); count[p] = (count[p] or 0) + 1 end
                end
                merged[#merged + 1] = w
            end
            local i, j = 1, 1
            while i <= #sorted and j <= #cand do
                if sorted[i] < cand[j] then
                    merged[#merged + 1] = sorted[i]; i += 1
                elseif cand[j] < sorted[i] then
                    takeCand(cand[j]); j += 1
                else
                    i += 1; j += 1
                end
            end
            while i <= #sorted do merged[#merged + 1] = sorted[i]; i += 1 end
            while j <= #cand do takeCand(cand[j]); j += 1 end
            for x = #sorted, 1, -1 do sorted[x] = nil end
            for x = 1, #merged do sorted[x] = merged[x] end
            log("completer pool: %d words added (%d candidates scanned, memory-dump filtered)", addedHere, scanned)
        end
    end

    -- v13.65: full Spanish index merge (es locale only; user decision: better to have it - conjugations are server-valid in es, gate/band contain dilution, main cost is load time). probe_es_index.json (636k words) was previously only hole-fill searched for dead prefixes (14,827 merged) - gaps like hablar/hablaba/hablaron absent from Valid. Accent-normalized (áéíóúü->aeiouu, ñ->n; dict keys are a-z, server acceptance of normalized forms is a lottery ticket behind proven es answers), len 3..18, vowel required, no triple-repeat, not Valid/Bad. Batch linear merge in place, Name-tier no-Raw (v13.56 lesson), VCount untouched. Skipped entirely under en/pt (load stays fast there).
    if State.locale == "es" then
        local okE, etext = pcall(function() return readfile("AutoTypeWords/probe_es_index.json") end)
        if okE and type(etext) == "string" and #etext > 10000 then
            Dict.Name = Dict.Name or {}
            Dict.LocSet = Dict.LocSet or {}   -- v13.66: locale word set for markGood/bestProven gating + purge
            local cand, scanned = {}, 0
            for w in etext:gmatch("[a-záéíóúñü]+") do
                scanned += 1
                w = w:gsub("[áàä]", "a"):gsub("[éèë]", "e"):gsub("[íìï]", "i"):gsub("[óòö]", "o"):gsub("[úùü]", "u"):gsub("ñ", "n"):lower()
                local len = #w
                if len >= 3 and len <= 18 and w:find("[aeiouy]") and not w:find("(.)%1%1") then
                    Dict.LocSet[w] = true   -- v13.70: every index word is locale-native, even if already Valid via EN lists (yerba/yeso class must get the .90 floor, not the .70 EN cap)
                    if not valid[w] and not Bad[w] then cand[#cand + 1] = w end
                end
            end
            table.sort(cand)
            local merged, addedHere = {}, 0
            local function takeCand(w)
                valid[w] = true
                Dict.Name[w] = 55000
                addedHere += 1
                for k = 1, 3 do
                    if #w >= k then local p = w:sub(1, k); count[p] = (count[p] or 0) + 1 end
                end
                merged[#merged + 1] = w
            end
            local i, j = 1, 1
            while i <= #sorted and j <= #cand do
                if sorted[i] < cand[j] then
                    merged[#merged + 1] = sorted[i]; i += 1
                elseif cand[j] < sorted[i] then
                    takeCand(cand[j]); j += 1
                else
                    i += 1; j += 1
                end
            end
            while i <= #sorted do merged[#merged + 1] = sorted[i]; i += 1 end
            while j <= #cand do takeCand(cand[j]); j += 1 end
            for x = #sorted, 1, -1 do sorted[x] = nil end
            for x = 1, #merged do sorted[x] = merged[x] end
            Dict.LocSet = Dict.LocSet or {}; for _, w in ipairs(cand) do Dict.LocSet[w] = true end   -- v13.66: locale set for markGood/bestProven gating
            log("es index pool: %d words added (%d candidates scanned, accent-normalized)", addedHere, scanned)
        end
    end

    -- v13.26: cross-locale Bad sharing for ENABLE words only. Under es/pt the script loads fresh per-locale pools, which forgot that English ENABLE words like akela are rejected by the server under every locale (turn 79 re-learned it for a heart). Spanish-only rejects (yeso class, not in ENABLE) are NOT shared, so the es dictionary stays exploitable.
    if State.locale == "es" or State.locale == "pt" then
        local okB, body = pcall(readfile, "AutoTypeWords/bad_words.txt")
        if okB and type(body) == "string" then
            local shared = 0
            for w in body:gmatch("[a-z]+") do
                if Dict.Enable and Dict.Enable[w] and not Bad[w] then
                    Bad[w] = true
                    addFamily(BadFam, w)
                    shared += 1
                end
            end
            if shared > 0 then log("locale %s: shared %d ENABLE Bad words from the en pool", State.locale, shared) end
        end
    end

    -- v13.29: Spanish/Portuguese -ais/-eis verb forms (accent-stripped, as the game types a-z only), merged only under the matching locale - the server validator is language-scoped, so these are playable exactly when the account locale matches (the guy who spammed ais/is prompts was on a Spanish locale). Merged as name-pool words (tier-7 validity) like the ez/MW blocks; Bad words never resurrected.
    do
        local locList = nil
        if State.locale == "es" then
            locList = "hablais estais mirais pensais buscais trabajais estudiais cocinais caminais llegais preguntais esperais jugais cantais bailais comprais vendeis comeis bebeis leis veis teneis sabeis quereis perdeis haceis decis poneis salis dormis abris partis vivis moris correis"
        elseif State.locale == "pt" then
            locList = "falais estais vendeis fazeis dizeis sabeis quereis perdeis ganhais olhais pensais buscais trabalhais estudais chegais conversais dormis partis abris viveis correis comeis bebeis"
        end
        if locList then
            local added = 0
            Dict.Name = Dict.Name or {}
            for w in locList:gmatch("%a+") do
                if not valid[w] and not Bad[w] then
                    valid[w] = true
                    Dict.Name[w] = 55000
                    added += 1
                    local lo, hi = 1, #sorted + 1
                    while lo < hi do
                        local mid = (lo + hi) // 2
                        if sorted[mid] < w then lo = mid + 1 else hi = mid end
                    end
                    table.insert(sorted, lo, w)
                    for k = 1, 3 do
                        if #w >= k then
                            local p = w:sub(1, k)
                            count[p] = (count[p] or 0) + 1
                        end
                    end
                end
            end
            if added > 0 then log("locale verbs: %d %s -ais/-eis forms added to the dictionary", added, State.locale) end
        end
    end

    -- v13.32: Spanish -ez vocabulary (user-supplied list: -ez abstract nouns, short words, surnames, ez-initial names; accents stripped as the game types a-z only), merged only under es/pt locale - the server validator is language-scoped, so these are playable exactly when the account locale matches, and every one of them hands the opponent an ez/is prompt. Merged as name-pool words (tier-7 validity) like the ez block; Bad words never resurrected.
    do
        if State.locale == "es" or State.locale == "pt" then
            local added = 0
            Dict.Name = Dict.Name or {}
            for w in ("acidez altivez aridez avidez calidez desfachatez desnudez escasez esbeltez estupidez embriaguez fluidez honradez insensatez invalidez limpidez lucidez madurez mendiguez ninez nitidez palidez pesadez prenez rapidez robustez rigidez sencillez sensatez soez solidez timidez vejez vez ajedrez adultez adustez ajimez aljez almirez avilantez boludez brillantez cachondez candidez chochez completez cretinez cutrez delgadez delicadez doncellez doblez endeblez esquivez estolidez extranez fetidez flacidez gilipollez gravidez hediondez idiotez inmediatez ingravidez insipidez insulsez intrepidez jaez languidez liquidez lividez lobreguez malcriadez memez mentecatez mudez ordinariez oriundez pendejez pesantez plebeyez placidez pudibundez rojez sandez sapidez sofistiquez tirantez tozudez translucidez venustez vetustez viudez diez fez hez juez pez prez tez alvarez benitez bermudez chavez dominguez enriquez fernandez florez galindez gimenez gomez gonzalez gutierrez hernandez ibanez jimenez juarez lopez marquez martinez mendez menendez munoz narvaez nunez ordonez paez perez ramirez rodriguez saez sanchez suarez tellez valdez vazquez velasquez velazquez eza ezquerra ezcaray ezquero ezcurra eztala"):gmatch("%a+") do
                if not valid[w] and not Bad[w] then
                    valid[w] = true
                    Dict.Name[w] = 55000
                    added += 1
                    local lo, hi = 1, #sorted + 1
                    while lo < hi do
                        local mid = (lo + hi) // 2
                        if sorted[mid] < w then lo = mid + 1 else hi = mid end
                    end
                    table.insert(sorted, lo, w)
                    for k = 1, 3 do
                        if #w >= k then
                            local p = w:sub(1, k)
                            count[p] = (count[p] or 0) + 1
                        end
                    end
                end
            end
            if added > 0 then log("ez vocabulary: %d Spanish -ez words added to the dictionary", added) end
        end
    end

    -- v13.33: user-supplied -is/IS-/-ak/AK- wordlists. English words merged unconditionally (plain Valid adds; most already present); borrowed/name AK words merged as name-pool entries (names accepted cross-language); Spanish words merged only under es/pt locale (validator is language-scoped - under en-us they would be guaranteed-invalid picks). Bad words never resurrected; existing words keep their real tier/Raw untouched.
    do
        local function addWord(w, asName)
            if valid[w] or Bad[w] then return false end
            valid[w] = true
            if asName then Dict.Name[w] = 55000 end
            local lo, hi = 1, #sorted + 1
            while lo < hi do
                local mid = (lo + hi) // 2
                if sorted[mid] < w then lo = mid + 1 else hi = mid end
            end
            table.insert(sorted, lo, w)
            for k = 1, 3 do
                if #w >= k then
                    local p = w:sub(1, k)
                    count[p] = (count[p] or 0) + 1
                end
            end
            return true
        end
        local addedEn, addedNm, addedEs = 0, 0, 0
        for w in ("analysis basis crisis thesis oasis axis iris ellis tennis praxis genesis emphasis synthesis diagnosis metamorphosis hypothesis paralysis nemesis synopsis abatis anis arnis apsis batis canalis clitoris colitis dermis ellipsis exegesis fibris hegemonis leptis lithiasis myiasis necropolis neurosis osteitis pelvis phthisis sepsis stasis symbiosis tuberculosis uris island islands isle isles islet islets isolate isolated isolation isolator isometric isosceles isotope isotopes isotopic issue issued issues issuing issuer issuance islamic islam islamist ischemia ischemic ischium isobar isobaric isobars isomer isomeric isomerism isomorph isomorphism isothermal isotherm isotonic isotropy isotropic isthmus isthmian isonomy isogamy isogloss isogonic isopleth isopod isoprene isopropyl isostasy isostatic isostere isosthenia isotopy amok anorak cossack kayak pak yak"):gmatch("%a+") do
            if addWord(w, false) then addedEn += 1 end
        end
        for w in ("babak balak barak chak dhak karak kazak krak lak mak shak tak anak atyak akbar akash akira akane akari akuma akito akihiko akmal akram akon mubarak"):gmatch("%a+") do
            if addWord(w, true) then addedNm += 1 end
        end
        if State.locale == "es" or State.locale == "pt" then
            for w in ("analisis apocalipsis arcoiris enfasis extasis hipotesis metamorfosis paralisis sintesis tesis dosis dialisis psoriasis amigdalitis bronquitis dermatitis hepatitis meningitis osteoporosis isabel isabela isabelico isagoge isalobara isatis isba iscariote isidro isidoro isleta islamico islamismo islamista isla islas isleno ismael isobara isobarico isomero isomeria isometrico isomorfo isomorfismo isotopo isotopico isotermia isotermico isotonia isotonico isquemia isquemico istmo ismeno akelarre akinesia ixora kermes keratina kebab kendo kayak anorak"):gmatch("%a+") do -- v13.77: ixora (real Spanish common noun; ix pool otherwise EN-capped - ixil autopsy). v13.78: kermes/keratina/kebab/kendo (real Spanish ke- words; ke pool was LocSet-empty so EN kensington/keyway won fallback and struck - ke autopsy). v13.87: kayak/anorak (Spanish loanwords; ak-ending trap pair was EN-capped below gate)
                if addWord(w, true) then addedEs += 1 end
                Dict.LocSet = Dict.LocSet or {}; Dict.LocSet[w] = true -- v13.81: mark even when already Valid (ixora/kendo class: EN-listed Spanish words skipped by addWord's already-valid short-circuit never got LocSet)
            end
        end
        log("user wordlists: +%d English, +%d names, +%d Spanish words added (locale %s)", addedEn, addedNm, addedEs, tostring(State.locale))
    end

    -- v13.38: Roman numerals (user-supplied 1..999 list, extended algorithmically to 100,000 per user request; standard subtractive notation). Only len 2..18 kept: single letters (i/v/x/l/c/d/m) can never answer a >=1-letter prompt, and numbers in the millions are 100+ repeated M/C glyphs - over CONFIG.MaxWordLen and any typing budget. Merged as name-tier words in one batch sorted-merge (per-word inserts would be far too slow at this count); words already in the dictionary (mix, civ, di...) keep their real tier untouched, Bad words never resurrected. The 0.95 gate keeps unproven numerals out of normal picks; they serve dead/rescue prompts and enter the proven Good pool if the server ever accepts one.
    do
        local vals = {{1000, "m"}, {900, "cm"}, {500, "d"}, {400, "cd"}, {100, "c"}, {90, "xc"}, {50, "l"}, {40, "xl"}, {10, "x"}, {9, "ix"}, {5, "v"}, {4, "iv"}, {1, "i"}}
        Dict.Name = Dict.Name or {}
        local adds = {}
        for n = 1, 100000 do
            local x, parts = n, {}
            for _, p in ipairs(vals) do
                while x >= p[1] do parts[#parts + 1] = p[2]; x -= p[1] end
            end
            local w = table.concat(parts)
            if #w >= 2 and #w <= 18 and not valid[w] and not Bad[w] then
                valid[w] = true
                Dict.Name[w] = 55000
                adds[#adds + 1] = w
            end
            if n % 20000 == 0 then task.wait() end
        end
        if #adds > 0 then
            table.sort(adds)
            local merged = table.create(#sorted + #adds)
            local i, j = 1, 1
            while i <= #sorted and j <= #adds do
                if sorted[i] < adds[j] then merged[#merged + 1] = sorted[i]; i += 1 else merged[#merged + 1] = adds[j]; j += 1 end
            end
            while i <= #sorted do merged[#merged + 1] = sorted[i]; i += 1 end
            while j <= #adds do merged[#merged + 1] = adds[j]; j += 1 end
            sorted = merged
            for _, w in ipairs(adds) do
                for k = 1, 3 do
                    if #w >= k then local p = w:sub(1, k); count[p] = (count[p] or 0) + 1 end
                end
            end
            log("roman numerals: %d numeral words added (generated 1..100000, len 2..18)", #adds)
        end
    end

    -- v13.35: Spanish hole-fill (es/pt only). Heart lost on prompt "leta": the dictionary had ZERO continuations (English lists have no leta* word) while the es validator accepts letal/letargo/letania - merges only ever added Spanish suffix lists (-ez/-ais/is/ak), never general vocabulary. Fix: from probe_es_index.json, merge every Spanish word (len>=5) whose first-4 prefix has no continuation in the current dictionary, as name-tier words (Bad never resurrected). These words only matter on dead prompts - everywhere else the English lists outrank them on validity.
    do
        if State.locale == "es" or State.locale == "pt" then
            -- v13.37: cache the hole-fill set as plain text after the first (slow) JSON build so later loads/reloads skip decoding 636k words - long reload gaps left turns unplayed (the gel stall)
            local list = nil
            local okC, cache = pcall(readfile, "AutoTypeWords/es_holefill_cache.txt")
            if okC and type(cache) == "string" and #cache > 1000 then
                list = {}
                for w in cache:gmatch("[a-z]+") do list[#list + 1] = w end
            else
                local okB, body = pcall(readfile, "AutoTypeWords/probe_es_index.json")
                if okB and type(body) == "string" and #body > 1000 then
                    local okJ, decoded = pcall(HttpService.JSONDecode, HttpService, body)
                    if okJ and type(decoded) == "table" then list = decoded end
                end
            end
            if type(list) == "table" then
                    local p4 = {}
                    for _, w in ipairs(sorted) do
                        if #w > 4 then local q = w:sub(1, 4); p4[q] = (p4[q] or 0) + 1 end   -- v13.36: proper extensions only - the bare prompt word itself ("leta" is in sorted) must not block its own hole-fill
                    end
                    Dict.Name = Dict.Name or {}
                    local adds, seen = {}, 0
                    for _, w in ipairs(list) do
                        if type(w) == "string" and #w >= 5 and #w <= 18 and not w:find("[^a-z]") and not valid[w] and not Bad[w] and not p4[w:sub(1, 4)] then
                            valid[w] = true
                            Dict.Name[w] = 55000
                            adds[#adds + 1] = w
                        end
                        seen += 1
                        if seen % 120000 == 0 then task.wait() end
                    end
                    if #adds > 0 then pcall(writefile, "AutoTypeWords/es_holefill_cache.txt", table.concat(adds, "\n")) end   -- v13.37: plain-text cache for fast later loads
                    if #adds > 0 then
                        table.sort(adds)
                        local merged = table.create(#sorted + #adds)
                        local i, j = 1, 1
                        while i <= #sorted and j <= #adds do
                            if sorted[i] < adds[j] then merged[#merged + 1] = sorted[i]; i += 1 else merged[#merged + 1] = adds[j]; j += 1 end
                        end
                        while i <= #sorted do merged[#merged + 1] = sorted[i]; i += 1 end
                        while j <= #adds do merged[#merged + 1] = adds[j]; j += 1 end
                        sorted = merged
                        for _, w in ipairs(adds) do
                            for k = 1, 3 do
                                if #w >= k then local p = w:sub(1, k); count[p] = (count[p] or 0) + 1 end
                            end
                        end
                        Dict.LocSet = Dict.LocSet or {}; for _, w in ipairs(adds) do Dict.LocSet[w] = true end   -- v13.66: locale set for markGood/bestProven gating
                        log("es hole-fill: %d Spanish words merged for dead prefixes (leta family included)", #adds)
                    end
                end
        end
    end

    do -- v13.73: drop non-[a-z] words (niáez-class es-index survivors: ñ/accents the answer box cannot type -> garbage submissions)
        local cleanS, droppedS = {}, 0
        for _, w in ipairs(sorted) do
            if w:find("^[a-z]+$") then cleanS[#cleanS + 1] = w else droppedS += 1 end
        end
        if droppedS > 0 then sorted = cleanS; log("dropped %d non a-z dictionary words (untypeable chars)", droppedS) end
    end

    Dict.Sorted = sorted   -- v13.66 BUGFIX: Roman (1837) and hole-fill (1889) merges rebind the local `sorted` var; Dict.Sorted still pointed at the pre-merge array, hiding Roman numerals + hole-fill words from pickWord/deadGuess/killerWord (Dict.Sorted readers)
    -- v13.66: purge cross-locale pollution from Good under es/pt (mirror of the en purge below - icon/zezayerez class: opponent-accepted words from another validator poisoned Good via the old unconditional es markGood; keep only LocSet (es index/hole-fill) or Name-merged locale words)
    if State.locale == "es" or State.locale == "pt" then
        local purge = {}
        for w in pairs(Good) do
            if not ((Dict.LocSet and Dict.LocSet[w]) or (Dict.Name and Dict.Name[w])) then
                purge[#purge + 1] = w
            end
        end
        for _, w in ipairs(purge) do Good[w] = nil end
        if #purge > 0 then
            GoodDirty = true
            pcall(saveGood)
            log("Good pool purified: purged %d cross-locale words (locale %s)", #purge, tostring(State.locale))
        end
    end

    -- v13.23: purge opponent-language pollution from Good (en-us only): words only ever proved by es/pt-locale opponents (oscillez/onix/yeso class) survive the Bad-intersect purge until the user wastes strikes on them; drop every Good word that is not list-plausible for this locale. Own foreign record is 0/3, so nothing legit is lost.
    if State.locale ~= "es" and State.locale ~= "pt" then
        local purge = {}
        for w in pairs(Good) do
            if not ((Dict.Enable and Dict.Enable[w]) or (Dict.Name and Dict.Name[w]) or (Dict.Rank and Dict.Rank[w] and Dict.Rank[w] <= 120000)) then
                purge[#purge + 1] = w
            end
        end
        for _, w in ipairs(purge) do Good[w] = nil end
        if #purge > 0 then
            GoodDirty = true
            log("Good pool purified: purged %d opponent-language words (locale %s)", #purge, tostring(State.locale))
        end
    end

    Dict.Ready = true
    refreshUsedTally()
    return true, string.format("%d words, %d ranked, %d enable, %d names", n, ranked, ne, #nameList)
end

local function lowerBound(prefix)
    local sorted = Dict.Sorted
    local lo, hi = 1, #sorted + 1
    while lo < hi do
        local mid = (lo + hi) // 2
        if sorted[mid] < prefix then lo = mid + 1 else hi = mid end
    end
    return lo
end

-- A one-letter ending counts as replaced by the server after two observed swaps and no acceptance.
local function isBlocked(s)
    return #s == 1 and (PromptStats.fallback[s] or 0) >= 2 and (PromptStats.accepted[s] or 0) == 0
end

local function oppGlobalRate()
    return (Opp.fails + 1) / (Opp.turns + 8)
end

-- v11.1: prompts that made opponents slower than their own average get harder, faster ones easier. Needs Latency.MinObs samples.
local function latAdjust(s)
    local L = CONFIG.Latency
    if not L or not L.Enabled then return 0 end
    local st = Lat.stats[s]
    if not st or st.n < L.MinObs then return 0 end
    return clamp(L.Weight * st.sum / (st.n + L.PriorStrength), -L.Clamp, L.Clamp)
end

-- Prompts that broke opponents more often than the global rate get harder, the rest easier. Needs MinObs turns of evidence.
local function failAdjust(s)
    local O = CONFIG.Opponent
    if not O or not O.Enabled then return 0 end
    local st = Opp.stats[s]
    if not st or st.n < O.MinObs then return 0 end
    local base = oppGlobalRate()
    local rate = (st.f + O.PriorStrength * base) / (st.n + O.PriorStrength)
    return O.Weight * (rate - base)
end

local function oppAdjust(s)
    return failAdjust(s) + latAdjust(s)
end

local function promptDifficulty(s)
    if (Dict.Count[s] or 0) < CONFIG.MinPromptWords or isBlocked(s) then
        return Dict.FallbackDifficulty
    end
    return rawDifficulty(s) + oppAdjust(s)
end

-- v12.3: the share of 1/2/3 letter prompts depends on the length of the word the prompt comes from. Measured on 1,325 logged
-- handovers (FTW_v11_1/handovers.csv): a 1 letter prompt followed 65% of words up to 4 letters but only 33% of words with 11+
-- letters, and the effect also holds inside one final letter ("e": multi-letter prompt after 43% of short words, 84% of long ones;
-- "n" 33% -> 81%, "s" 29% -> 70%; "y" shows no effect). Counts are kept per length bucket and shrunk toward the global weights
-- (CONFIG.SuffixWeights), which stay the fallback for a bucket with no data. The per-bucket counts are rebuilt from the CSV at start.
local LenModel = {cache = {}}

function LenModel.bucket(n)
    local B = CONFIG.Handover.LengthModel.Buckets
    for i = 1, #B do
        if n <= B[i] then return i end
    end
    return #B + 1
end

function LenModel.add(n, L)
    if L < 1 or L > 3 then return end
    local b = LenModel.bucket(n)
    local e = Handover.byLen[b]
    if not e then
        e = {0, 0, 0}
        Handover.byLen[b] = e
    end
    e[L] += 1
    LenModel.cache = {}
end

function LenModel.weights(n)
    local M = CONFIG.Handover.LengthModel
    local g = CONFIG.SuffixWeights
    if not M.Enabled then return g end
    local b = LenModel.bucket(n)
    local hit = LenModel.cache[b]
    if hit then return hit end
    local e = Handover.byLen[b]
    local w = g
    if e then
        local ps = M.PriorStrength
        local sum = e[1] + e[2] + e[3] + ps
        w = {(e[1] + g[1] * ps) / sum, (e[2] + g[2] * ps) / sum, (e[3] + g[3] * ps) / sum}
    end
    LenModel.cache[b] = w
    return w
end

function LenModel.seed()
    local M = CONFIG.Handover.LengthModel
    if not M.Enabled or not M.SeedFromLog then return 0 end
    local ok, body = pcall(readfile, CONFIG.HandoverLog.File)
    if not ok or type(body) ~= "string" then return 0 end
    local n = 0
    for line in body:gmatch("[^\r\n]+") do
        local w, p, kind = line:match("^%d+,([a-z]+),([a-z]+),%d+,(%a+),")
        if w and kind == "ending" and #w >= 2 and #p <= 3 and w:sub(-#p) == p then
            LenModel.add(#w, #p)
            n += 1
        end
    end
    return n
end

function LenModel.describe()
    local B = CONFIG.Handover.LengthModel.Buckets
    local parts = {}
    for i = 1, #B + 1 do
        local label, rep
        if i == 1 then
            label, rep = "<=" .. B[1], B[1]
        elseif i <= #B then
            label, rep = (B[i - 1] + 1) .. "-" .. B[i], B[i]
        else
            label, rep = (B[#B] + 1) .. "+", B[#B] + 1
        end
        local e = Handover.byLen[i] or {0, 0, 0}
        local w = LenModel.weights(rep)
        parts[#parts + 1] = string.format("%s n=%d %.0f/%.0f/%.0f", label, e[1] + e[2] + e[3], w[1] * 100, w[2] * 100, w[3] * 100)
    end
    return table.concat(parts, " | ")
end

-- v12.4: server-aware handover model. The server does not hand out every 2 or 3 letter ending equally often: how often it picks
-- an ending depends on how many words start with it. Measured on 894 logged handovers (words of 5+ letters, FTW_v11_1/handovers.csv,
-- 2026-11-30), share of words whose last 2 letters became the next prompt, by number of words that start with those letters:
--   0: 0% (n=139) | 1-4: 5% (58) | 5-9: 14% (50) | 10-19: 31% (51) | 20-49: 28% (88) | 50-99: 60% (96) | 100-299: 50% (194) | 300+: 45% (218)
-- Three letters have the same shape (0% at 0 words of n=289, 1% at 1-4, 10-22% from 5 words up). v12.3 gave every 2 letter ending the same
-- weight, so a word ending in "ns" (1 word starts with it) was scored as if "ns" came next 31% of the time; the server nearly always
-- hands out "s" after it. The factor is the bin's observed rate divided by the overall rate of that ending length (shrunk, clamped);
-- LenModel.probs multiplies it into the word length weights and renormalises. Held-out check, chronological 70/30 split, same formulas:
-- mean log-likelihood of the real prompt length -0.958 (length model alone) -> -0.788 (with the count model); other splits 50/50: -0.971 -> -0.809, 80/20: -0.951 -> -0.785.
-- The count used is the static one (Dict.VCount), the same the analysis used. Whether the server also looks at words already used in the match is unknown.
local CountModel = {bins = {[2] = {}, [3] = {}}, n = {0, 0}, h = {0, 0}, cache = {}}

local function suffixCount(s)
    if Dict.VCount then return Dict.VCount[s] or 0 end
    return Dict.Count[s] or 0
end

function CountModel.bin(c)
    local E = CONFIG.Handover.CountModel.Edges
    for i = 1, #E do
        if c <= E[i] then return i end
    end
    return #E + 1
end

-- w: word that was played, L: length (1-3) of the prompt the server handed next
function CountModel.add(w, L)
    local M = CONFIG.Handover.CountModel
    if not M.Enabled or type(w) ~= "string" or #w < M.MinWordLen then return end
    for k = 2, 3 do
        local b = CountModel.bin(suffixCount(w:sub(-k)))
        local e = CountModel.bins[k][b]
        if not e then
            e = {0, 0}
            CountModel.bins[k][b] = e
        end
        e[1] += 1
        CountModel.n[k - 1] += 1
        if L == k then
            e[2] += 1
            CountModel.h[k - 1] += 1
        end
    end
    CountModel.cache = {}
end

-- multiplier on the length weight of the k letter ending (k = 2 or 3) whose continuation count is c
function CountModel.factor(k, c)
    local M = CONFIG.Handover.CountModel
    if not M.Enabled then return 1 end
    local nT, hT = CountModel.n[k - 1], CountModel.h[k - 1]
    if nT < M.MinTotal or hT <= 0 then return 1 end
    local b = CountModel.bin(c)
    local key = k * 100 + b
    local hit = CountModel.cache[key]
    if hit then return hit end
    local base = hT / nT
    local e = CountModel.bins[k][b]
    local n, h = 0, 0
    if e then n, h = e[1], e[2] end
    local f = clamp(((h + M.PriorStrength * base) / (n + M.PriorStrength)) / base, M.MinFactor, M.MaxFactor)
    CountModel.cache[key] = f
    return f
end

function CountModel.seed()
    local M = CONFIG.Handover.CountModel
    CountModel.bins = {[2] = {}, [3] = {}}
    CountModel.n, CountModel.h, CountModel.cache = {0, 0}, {0, 0}, {}
    if not M.Enabled or not M.SeedFromLog then return 0 end
    local ok, body = pcall(readfile, CONFIG.HandoverLog.File)
    if not ok or type(body) ~= "string" then return 0 end
    local n = 0
    for line in body:gmatch("[^\r\n]+") do
        local w, p, kind = line:match("^%d+,([a-z]+),([a-z]+),%d+,(%a+),")
        if w and kind == "ending" and #w >= M.MinWordLen and #p <= 3 and w:sub(-#p) == p then
            CountModel.add(w, #p)
            n += 1
        end
    end
    return n
end

function CountModel.describe()
    local E = CONFIG.Handover.CountModel.Edges
    local out = {}
    for k = 2, 3 do
        local parts = {}
        for b = 1, #E + 1 do
            local label
            if b == 1 then label = tostring(E[1])
            elseif b <= #E then label = (E[b - 1] + 1) .. "-" .. E[b]
            else label = (E[#E] + 1) .. "+" end
            local e = CountModel.bins[k][b] or {0, 0}
            parts[#parts + 1] = string.format("%s: %d/%d x%.2f", label, e[2], e[1], CountModel.factor(k, b == 1 and 0 or (E[b - 1] + 1)))
        end
        out[#out + 1] = string.format("%d-letter handed/seen by continuation count: %s", k, table.concat(parts, " | "))
    end
    return table.concat(out, "\n")
end

-- startup report for CONFIG.Handover.CountModel.Watch: is each ending usable as a trap at all?
function CountModel.watch()
    local W = CONFIG.Handover.CountModel.Watch
    if type(W) ~= "table" or #W == 0 then return end
    local ends = {}
    for _, s in ipairs(W) do ends[s] = 0 end
    for w in pairs(Dict.Valid) do
        if #w >= 3 then
            for _, s in ipairs(W) do
                if w:sub(-#s) == s then ends[s] += 1 end
            end
        end
    end
    for _, s in ipairs(W) do
        local c = suffixCount(s)
        local f = #s >= 2 and CountModel.factor(#s, c) or 1
        local verdict
        if ends[s] < 10 then verdict = "unusable: almost no word ends this way"
        elseif f < 0.3 then verdict = "weak: the server rarely hands this ending out, the 1 letter ending follows instead"
        else verdict = "usable: the model scores it like any other ending" end
        log("watch %s: %d words start with it, %d valid words end with it, server hand factor x%.2f -> %s", s, c, ends[s], f, verdict)
    end
end

-- chance that the next prompt is the last 1, 2 or 3 letters of w (sums to 1 over the letters w has)
function LenModel.probs(w)
    local wt = LenModel.weights(#w)
    local q, sum = {0, 0, 0}, 0
    for k = 1, 3 do
        if #w >= k then
            q[k] = wt[k] * (k >= 2 and CountModel.factor(k, suffixCount(w:sub(-k))) or 1)
            sum += q[k]
        end
    end
    if sum <= 0 then return {1, 0, 0} end
    for k = 1, 3 do q[k] /= sum end
    return q
end

-- Higher is harder for the next player. Averaged over the 1/2/3 letter endings the server may use,
-- each weighted by how likely the server is to hand it out (word length and continuation count, see LenModel.probs).
-- One-letter endings listed in CONFIG.EndingBonus get extra weight unless the server already replaced them.
local function expectedDifficulty(w)
    local probs = LenModel.probs(w)
    local sum = 0
    for k = 1, 3 do
        if #w >= k and probs[k] > 0 then
            local d = promptDifficulty(w:sub(-k))
            if k == 1 then
                local last = w:sub(-1)
                local bonus = CONFIG.EndingBonus[last]
                if bonus and not isBlocked(last) and (Dict.Count[last] or 0) >= CONFIG.MinPromptWords then
                    d += bonus
                end
            end
            sum += probs[k] * d
        end
    end
    return sum
end

-- v11: dead-end hunter. A prompt is dead when no word is left for it. The server hands out sparse prompts (see CONFIG.DeadEnd),
-- and every word used in a match shrinks them, so a word whose 2 or 3 letter ending has nothing left can end the next player's turn.
-- "Remaining" is an estimate: ENABLE plus server-proven words, minus the words used this match. The server also accepts some
-- names and brands that no list holds, so zero remaining means probably dead, not proven dead.
local function staticCount(s)
    if Dict.VCount then return Dict.VCount[s] or 0 end
    return Dict.Count[s] or 0
end

local function remainingFor(s)
    local used = Dict.VCount and (UsedTally.total[s] or 0) or 0
    return math.max(staticCount(s) - used, 0)
end

-- v13.80: remaining minus lifetime-Bad (server-rejected words cannot save the opponent). Trap scoring only (impossibleScore/spamBonus/alienExt); the global difficulty models keep using remainingFor as tuned. Method on Dict (main-chunk local limit).
function Dict.aliveEst(s)
    local rem = remainingFor(s)
    if #s <= 3 and Dict.BadTally then rem -= (Dict.BadTally.total[s] or 0) end
    return math.max(rem, 0)
end

-- v13.8: Extraterrestrial (Alien) pet, Extend ability (abilityCollection.alien): on a non-owner's AnswerBegan, every ~3 rounds, the current prefix gains one letter chosen with weight = selectionChance(prefix+letter) * (1 + (1-chance)*0.35). When that pet is mine, the prefix it extends is the ending my word hands over - so score words by the expected difficulty of the EXTENDED next prompt, not just the base ending.
-- v13.97: opponent-locale-aware extension remaining/difficulty live on Dict (Dict.extRemFor/extDifficultyFor, assigned after HydraTrig exists, below) - no new chunk locals (200-limit)
local function extRemaining(p2)
    if #p2 <= 3 then return Dict.aliveEst(p2) end -- v13.80: Bad-aware (Alien extension modeling)
    local sorted = Dict.Sorted
    if not sorted then return 0 end
    local n = 0
    local i = lowerBound(p2)
    while i <= #sorted do
        local w = sorted[i]
        if w:sub(1, #p2) ~= p2 then break end
        if not Used[w] and not Bad[w] then n += 1 end
        i += 1
    end
    return n
end

-- v13.97: will Extend be eligible on the opponent's NEXT AnswerBegan (the one right after my word)?
-- RotationCooldown=3 over opponent AnswerBegans: once a fire is observed, its opponent-turn index
-- fixes the phase residue (fires always land on the same residue; a skipped cycle preserves it).
-- Falls back to elapsed>=3 from the last observed fire; nil = never observed (unknown).
function Dict.alienReadyNext()
    if State.alienPhase ~= nil then return ((State.alienOppTurns or 0) + 1) % 3 == State.alienPhase end
    if State.alienLastFireOpp then return (State.alienOppTurns or 0) + 1 - State.alienLastFireOpp >= 3 end
    return nil
end

local function alienExtDifficulty(w)
    if not Dict.Ready then return 0 end
    local probs = LenModel.probs(w)
    local cache = State.alienExtCache
    local sum = 0
    for k = 1, 3 do
        if #w >= k and probs[k] > 0 then
            local base = w:sub(-k)
            local d = cache and cache[base]
            if d == nil then
                local opts, tot = {}, 0
                for c in ("abcdefghijklmnopqrstuvwxyz"):gmatch(".") do
                    local rem = (Dict.extRemFor and Dict.extRemFor(base .. c)) or extRemaining(base .. c)   -- v13.97: opponent-locale remaining when inferred
                    if rem > 0 then
                        opts[#opts + 1] = {p = base .. c, rem = rem}
                        tot += rem
                    end
                end
                if tot <= 0 then
                    d = promptDifficulty(base)   -- no extension exists: the ability cannot fire, opponent faces the base prompt
                else
                    local dsum, wsum = 0, 0
                    for _, o in ipairs(opts) do
                        local share = o.rem / tot
                        local wt = share * (1 + (1 - share) * 0.35)
                        dsum += wt * (Dict.extDifficultyFor and Dict.extDifficultyFor(o.p) or promptDifficulty(o.p))   -- v13.97: opponent-locale difficulty when inferred
                        wsum += wt
                    end
                    d = wsum > 0 and dsum / wsum or promptDifficulty(base)
                end
                if cache then cache[base] = d end
            end
            sum += probs[k] * d
        end
    end
    return sum
end

-- v13.25: leaf-denial score for a word: probability-weighted share of handovers (1/2/3 letters) that have NO continuation of 10+ letters - the victim cannot grow a Lily leaf on those prompts, so no heal is coming. Max continuation lengths: precomputed Dict.MaxLen1/2 for 1-2 letter endings, Sorted-range scan (cached per turn) for 3-letter endings.
function Dict.leafDenial(w)
    if not Dict.Ready then return 0 end
    local probs = LenModel.probs(w)
    local cache = State.leafCache3
    local sum = 0
    for k = 1, 3 do
        if #w >= k and probs[k] > 0 then
            local e = w:sub(-k)
            local mx
            if k == 1 then
                mx = Dict.MaxLen1 and Dict.MaxLen1[e]
            elseif k == 2 then
                mx = Dict.MaxLen2 and Dict.MaxLen2[e]
            else
                mx = cache and cache[e]
                if mx == nil then
                    mx = 0
                    local sorted = Dict.Sorted
                    if sorted then
                        local i = lowerBound(e)
                        while i <= #sorted do
                            local ww = sorted[i]
                            if ww:sub(1, 3) ~= e then break end
                            if #ww > mx then mx = #ww end
                            i += 1
                        end
                    end
                    if cache then cache[e] = mx end
                end
            end
            if mx and mx < 10 then sum += probs[k] end
        end
    end
    return sum
end

-- v13.19: impossibility score of the prompt AFTER Extend fires: probability-weighted 1/(1+remaining continuations) over the letters the server might pick (same tilt as the game: share*(1+(1-share)*0.35)). 1.0 when the base prompt itself has no continuations in our lists. Cached per base ending per turn in State.alienKillCache.
function Dict.alienKillScore(w)
    if not Dict.Ready then return 0 end
    local probs = LenModel.probs(w)
    local cache = State.alienKillCache
    local sum = 0
    for k = 1, 3 do
        if #w >= k and probs[k] > 0 then
            local base = w:sub(-k)
            local d = cache and cache[base]
            if d == nil then
                local opts, tot = {}, 0
                for c in ("abcdefghijklmnopqrstuvwxyz"):gmatch(".") do
                    local rem = (Dict.extRemFor and Dict.extRemFor(base .. c)) or extRemaining(base .. c)   -- v13.97: opponent-locale remaining when inferred
                    if rem > 0 then
                        opts[#opts + 1] = rem
                        tot += rem
                    end
                end
                if tot <= 0 then
                    d = 1
                else
                    local ksum, wsum = 0, 0
                    for _, rem in ipairs(opts) do
                        local share = rem / tot
                        local wt = share * (1 + (1 - share) * 0.35)
                        ksum += wt * (1 / (1 + rem))
                        wsum += wt
                    end
                    d = wsum > 0 and ksum / wsum or 0
                end
                if cache then cache[base] = d end
            end
            sum += probs[k] * d
        end
    end
    return sum
end

-- v13.95: Rime pet ("Shadow", abilityCollection.rime): correct words ending -x/-ly/-ing/-mn gain
-- a stack; the 3rd stack fires RimeTimeCut (next round -6s). Suffix check mirrors the game's
-- hasSuffix (case-insensitive ends-with over {"x","ly","ing","mn"}).
function Dict.rimeSuffix(w)
    return w:sub(-1) == "x" or w:sub(-2) == "ly" or w:sub(-3) == "ing" or w:sub(-2) == "mn"
end

-- Rime score term for candidate w (caller gates on State.rimeOn): v13.96 maximized - building
-- stacks pay StackBonus plus BuildImpossibleWeight*impossibleScore (bank stacks on suffix words
-- that themselves threaten dead-end handovers); the triggering 3rd stack pays ThirdBonus plus
-- difficulty-scaled AND ImpossibleWeight*impossibleScore terms so the 6s steal lands on an
-- impossible prompt whenever the gated pool has one (victimExpectedDifficulty is negative-more =
-- harder prompt). Returns 0 for non-suffix words.
function Dict.rimeBonus(w)
    local R = CONFIG.Rime
    if not R or not R.Enabled or not Dict.rimeSuffix(w) then return 0 end
    local imp = Dict.impossibleScore(w)
    local stacks = State.rimeStacks or 0
    if stacks >= 2 then
        local dif = (CONFIG.Victim and CONFIG.Victim.Enabled) and Dict.victimExpectedDifficulty(w) or expectedDifficulty(w)
        return R.ThirdBonus - R.ThirdHardWeight * dif + R.ImpossibleWeight * imp
    end
    return R.StackBonus + R.BuildImpossibleWeight * imp
end

-- Track my Rime stacks from accepted answers (script-typed or manual): called once per accepted
-- word of mine from the answerReceived hook. Resets to 0 when the steal fires.
function Dict.rimeNote(w)
    if not State.rimeOn or not Dict.rimeSuffix(w) then return end
    local stacks = (State.rimeStacks or 0) + 1
    if stacks >= 3 then
        stacks = 0
        log("Rime: 3rd stack on %s - next player loses 6s", w)
    end
    State.rimeStacks = stacks
end

-- How often the server really hands out sparse endings compared with the plain 2 letter weight (learned from every handover).
local function sparseConfidence()
    local expected = Handover.sparseOffered * CONFIG.SuffixWeights[2]
    return clamp((Handover.sparseHanded + 2) / (expected + 2), 0.3, 1.2)
end

local function deadEndProb(w)
    local D = CONFIG.DeadEnd
    if not D.Enabled or not Dict.Ready then return 0 end
    local probs = LenModel.probs(w)
    local sum = 0
    for k = 2, 3 do
        if #w >= k then
            local lv = D.Levels[remainingFor(w:sub(-k))]
            if lv then sum += probs[k] * lv end
        end
    end
    return sum
end

local function deadEndBonus(w, p)
    local D = CONFIG.DeadEnd
    local prob = deadEndProb(w)
    if prob <= 0 then return 0 end
    local gain = prob * math.max(D.FailRate - oppGlobalRate(), 0)
    return D.ScorePerKill * gain * sparseConfidence() * math.min(1, (p or pValid(w)) / D.FullBonusAt)
end

local function phaseFor(turn)
    local chosen = CONFIG.Phases[1]
    for _, p in ipairs(CONFIG.Phases) do
        if turn >= p.from then chosen = p end
    end
    return chosen
end

-- v12.5: the plain forms of w that also continue it (plural, -ed, -ing, -er, -ly ... plus the doubled-consonant forms that addFamily lacks).
local FORM_SUFFIXES = {"ers", "est", "ness"}
local DOUBLED_SUFFIXES = {"ed", "ing", "er", "ers", "es", "est", "y"}
local function formSet(w)
    local fam = {}
    addFamily(fam, w, true)
    for _, sfx in ipairs(FORM_SUFFIXES) do fam[w .. sfx] = true end
    local last = w:sub(-1)
    for _, sfx in ipairs(DOUBLED_SUFFIXES) do fam[w .. last .. sfx] = true end
    return fam
end

-- Words that continue w (w itself excluded). "common" = ranked within CommonRank. Used and bad words never count.
-- total/common/forms count only words that pass isValidWord. v12.6: raw counts every unused dictionary word that starts with w (what
-- the Duplicate trigger seems to follow), and mass sums how findable the opponent's answers are over all of them: frequent words
-- weigh 1, other common words MidWeight, rare ENABLE words RareWeight, other words JunkWeight; plain forms of w are multiplied by FormWeight.
local function continuationInfo(w)
    local hit = ContCache[w]
    if hit then return hit end
    local sorted = Dict.Sorted
    local lo, hi = lowerBound(w), lowerBound(w .. "{")   -- "{" sorts right after "z"
    local F = CONFIG.Hydra.Forms
    local enable = Dict.Enable
    local fam = formSet(w)
    local total, common, forms, mass, raw = 0, 0, 0, 0, 0
    for i = lo, math.min(hi - 1, lo + 4000) do
        local x = sorted[i]
        if x ~= w and not Used[x] and not Bad[x] then
            raw += 1
            local r = Dict.Rank[x]
            local isCommon = r ~= nil and r <= CONFIG.CommonRank
            local wt = (r ~= nil and r <= CONFIG.TrustedRank and 1) or (isCommon and F.MidWeight)
                or ((enable and enable[x]) and F.RareWeight or F.JunkWeight)
            local isForm = fam[x]
            if isForm then wt *= F.FormWeight end
            mass += wt
            if isValidWord(x) then
                total += 1
                if isCommon then
                    common += 1
                    if isForm then forms += 1 end
                end
            end
        end
    end
    hit = {total = total, common = common, forms = forms, mass = mass, raw = raw}
    ContCache[w] = hit
    return hit
end

local function hydraEligible(ci)
    return ci.total >= CONFIG.Hydra.MinTotal and ci.common >= CONFIG.Hydra.MinCommon
end

------------------------------------------------------------------ v12.6: Duplicate trigger model
-- Everything lives in one table (the chunk is close to Lua's 200 local variable limit).
local HydraTrig = {obs = {}, dirty = true, cut = nil, scale = nil, lo = nil, hi = nil}

function HydraTrig.save()
    pcall(function()
        local f = CONFIG.Hydra.Trigger.File
        local dir = f:match("^(.*)/[^/]+$")
        if dir and not isfolder(dir) then makefolder(dir) end
        writefile(f, HttpService:JSONEncode({obs = HydraTrig.obs}))
    end)
end

function HydraTrig.load()
    local T = CONFIG.Hydra.Trigger
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile(T.File)) end)
    if ok and type(data) == "table" and type(data.obs) == "table" then
        for _, o in ipairs(data.obs) do
            if type(o) == "table" and type(o.raw) == "number" and type(o.fired) == "boolean" then HydraTrig.obs[#HydraTrig.obs + 1] = o end
        end
    end
    if #HydraTrig.obs == 0 then
        for _, s in ipairs(T.Seed) do HydraTrig.obs[#HydraTrig.obs + 1] = {w = s[1], raw = s[2], fired = s[3], seed = true} end
        HydraTrig.save()
    end
    HydraTrig.dirty = true
end

-- Threshold classifier "fires when raw >= cut". v13.88b: selected by F1 (then fewest errors,
-- then lowest cut), candidates capped at the max observed fired raw. The old fewest-errors +
-- higher-cut tie-break degenerated to cut=771 (never-fire) once positives thinned to 8/205:
-- classify-none tied on errors and won the tie-break, pinning fireP at ~0.03 for every word
-- and silently disabling Duplicate planning. Live refit: cut 10.5, TP 8/8, F1 0.16 (my-locale
-- raw is a weak feature vs opponent-locale counts, but planning now works again).
function HydraTrig.refresh()
    if not HydraTrig.dirty then return end
    HydraTrig.dirty = false
    local obs = HydraTrig.obs
    if #obs == 0 then HydraTrig.cut = nil return end
    local vals, seen = {}, {}
    for _, o in ipairs(obs) do
        if not seen[o.raw] then seen[o.raw] = true; vals[#vals + 1] = o.raw end
    end
    table.sort(vals)
    local maxFired = nil
    for _, o in ipairs(obs) do if o.fired then maxFired = math.max(maxFired or 0, o.raw) end end
    local cuts = {vals[1] - 1}
    for i = 1, #vals - 1 do cuts[#cuts + 1] = (vals[i] + vals[i + 1]) / 2 end
    cuts[#cuts + 1] = vals[#vals] + 1
    local best, bestF1, bestErr, bestTP = nil, -1, math.huge, 0
    for _, c in ipairs(cuts) do
        if not maxFired or c <= maxFired then
            local tp, fp, fn = 0, 0, 0
            for _, o in ipairs(obs) do
                local pred = o.raw >= c
                if pred and o.fired then tp += 1 elseif pred and not o.fired then fp += 1 elseif not pred and o.fired then fn += 1 end
            end
            local denom = 2 * tp + fp + fn
            local f1 = denom > 0 and (2 * tp / denom) or 0
            local err = fp + fn
            if f1 > bestF1 or (f1 == bestF1 and (err < bestErr or (err == bestErr and (best == nil or c < best)))) then
                best, bestF1, bestErr, bestTP = c, f1, err, tp
            end
        end
    end
    if best == nil then HydraTrig.cut = nil return end
    local lo, hi
    for _, v in ipairs(vals) do
        if v < best and (lo == nil or v > lo) then lo = v end
        if v > best and (hi == nil or v < hi) then hi = v end
    end
    local width = (lo and hi) and (hi - lo) or 6
    HydraTrig.cut, HydraTrig.lo, HydraTrig.hi = best, lo, hi
    HydraTrig.scale = math.max(CONFIG.Hydra.Trigger.MinScale, width / 3)
    HydraTrig.errors = bestErr
    HydraTrig.truePos, HydraTrig.f1 = bestTP, bestF1
end

-- Probability that Duplicate fires on this word when it is ready.
-- v13.89: when the victim's locale is inferred, the count that matters is continuations in
-- THEIR list (the game fires iff that count exceeds 3 - abilityCollection.hydra), so fireP
-- uses a logistic centered on 3.5 over the locale count instead of the fitted merged-raw cut.
function HydraTrig.fireP(ci, w)
    local T = CONFIG.Hydra.Trigger
    if not T.Enabled then return hydraEligible(ci) and 1 or 0 end
    if w then
        local lang = HydraTrig.oppLocale()
        if lang then
            local cnt = HydraTrig.localeCount(w, lang)
            if cnt ~= nil then
                local z = (cnt - 3.5) / 1.2
                return math.min(T.PMax, math.max(T.PMin, 1 / (1 + math.exp(-z))))
            end
        end
    end
    HydraTrig.refresh()
    if not HydraTrig.cut then return hydraEligible(ci) and 1 or 0 end
    local z = ((ci.raw or 0) - HydraTrig.cut) / HydraTrig.scale
    return math.min(T.PMax, math.max(T.PMin, 1 / (1 + math.exp(-z))))
end

-- Was the ability ready on my turn number `turn`? (script's own cooldown count; unknown pet counts as not ready)
function HydraTrig.readyAt(turn)
    local H = CONFIG.Hydra
    if not H.Enabled or not turn then return false end
    if State.hasHydraPet == false then return false end   -- v13.90d: Duplicate planning needs the Hydra pet itself, not just any pet (Lily equipped used to plan fires that can never happen)
    if State.hasHydraPet == nil and not (State.myPetCount and State.myPetCount > 0) then return false end   -- unknown (no snapshot yet): legacy any-pet fallback
    local every = Hydra.gap and math.min(H.Every, Hydra.gap) or H.Every
    -- v13.90: server rotation windows are every `every` my-turns at an unknown per-match phase
    -- (fires observed at turns 2 and 8 in different matches). Once a fire is observed the phase
    -- (first window turn) is learned and ready means "on a window turn" - qualifying words stop
    -- being wasted off-window (nova raw86 at turn16 / asia at turn17 never fired: wrong turns).
    if Hydra.phase then
        return turn >= Hydra.phase and (turn - Hydra.phase) % every == 0
    end
    return Hydra.lastFireTurn == nil or turn - Hydra.lastFireTurn >= every
end

function HydraTrig.add(w, raw, fired, turn)
    local now, rec = os.clock(), {w = w, raw = raw, fired = fired, t = os.time(), turn = turn}
    local lf = HydraTrig.lastFire
    if lf and turn and turn >= lf.turn and now - lf.clock < 400 then
        rec.turnsSince, rec.secsSince = turn - lf.turn, math.floor(now - lf.clock)
    end
    if fired then HydraTrig.lastFire = {turn = turn or 0, clock = now} end
    HydraTrig.obs[#HydraTrig.obs + 1] = rec
    while #HydraTrig.obs > CONFIG.Hydra.Trigger.MaxObs do table.remove(HydraTrig.obs, 1) end
    HydraTrig.dirty = true
    HydraTrig.save()
end

HydraTrig.load()

-- v13.88: cross-locale Duplicate safety (rule extracted statically from the HYDRA_PETS tool;
-- note that page also uploads the five lists to an embedded Discord webhook - do not use it).
-- A word is safe when EVERY available language list has >= 5 continuations starting with it,
-- none shorter than the word + 5 chars (any short continuation in sorted order vetoes).
-- Duplicate fires when the OPPONENT-locale count exceeds 3 (abilityCollection.hydra), so >= 5
-- long continuations everywhere buffers used-count depletion and forces a long opponent answer.
-- Lists build lazily in a background thread; safePrefix returns nil (unknown) until ready.
function HydraTrig.safeLists()
    if HydraTrig._safeLists then return HydraTrig._safeLists end
    if HydraTrig._safeBuilding then return nil end
    HydraTrig._safeBuilding = true
    task.spawn(function()
        local lists = {}
        local function parseTxt(txt, normalizeAccents)
            local seen, out, scanned = {}, {}, 0
            for w in txt:gmatch("[^\r\n]+") do
                scanned += 1
                w = w:match("^%s*(.-)%s*$"):lower()
                if normalizeAccents then
                    w = w:gsub("[áàä]", "a"):gsub("[éèë]", "e"):gsub("[íìï]", "i"):gsub("[óòö]", "o"):gsub("[úùü]", "u"):gsub("ñ", "n")
                end
                if #w >= 2 and #w <= 18 and not w:find("[^a-z]") and not seen[w] then
                    seen[w] = true
                    out[#out + 1] = w
                end
                if scanned % 50000 == 0 then task.wait() end
            end
            table.sort(out)
            return out
        end
        local enTxt = nil
        for _, path in ipairs({"english.txt", "AutoTypeWords/english.txt", FILES.Alpha.Path}) do
            local okA, alpha = pcall(readfile, path)
            if okA and type(alpha) == "string" and #alpha > 10000 then enTxt = alpha break end
        end
        if enTxt then lists.en = parseTxt(enTxt, false) end
        local esTxt = nil
        for _, path in ipairs({"spanish.txt", "AutoTypeWords/spanish.txt"}) do
            local okT, txt = pcall(readfile, path)
            if okT and type(txt) == "string" and #txt > 1000 then esTxt = txt break end
        end
        if esTxt then
            lists.es = parseTxt(esTxt, true)
        end
        local okE, etext = nil, nil
        if not lists.es then okE, etext = pcall(function() return readfile("AutoTypeWords/probe_es_index.json") end) end
        if okE and type(etext) == "string" and #etext > 10000 then
            local seen, es, scanned = {}, {}, 0
            for w in etext:gmatch("[a-záéíóúñü]+") do
                scanned += 1
                w = w:gsub("[áàä]", "a"):gsub("[éèë]", "e"):gsub("[íìï]", "i"):gsub("[óòö]", "o"):gsub("[úùü]", "u"):gsub("ñ", "n"):lower()
                if #w >= 2 and #w <= 18 and not w:find("[^a-z]") and not seen[w] then
                    seen[w] = true
                    es[#es + 1] = w
                end
                if scanned % 50000 == 0 then task.wait() end
            end
            table.sort(es)
            lists.es = es
        end
        for _, lang in ipairs({"portuguese", "indonesia", "french"}) do
            for _, path in ipairs({lang .. ".txt", "AutoTypeWords/" .. lang .. ".txt"}) do
                local okT, txt = pcall(readfile, path)
                if okT and type(txt) == "string" and #txt > 1000 then
                    lists[lang] = parseTxt(txt, true)
                    break
                end
            end
        end
        local names = {}
        for lang in pairs(lists) do names[#names + 1] = string.format("%s:%d", lang, #lists[lang]) end
        table.sort(names)
        HydraTrig._safeLists = lists
        HydraTrig._safeCache = {}
        HydraTrig._localeCache = {}
        HydraTrig._safeBuilding = false
        log("hydra safe-prefix lists ready: %s", table.concat(names, ", "))
    end)
    return nil
end

function HydraTrig.safeIn(sorted, w)
    local lo, hi = 1, #sorted + 1
    while lo < hi do
        local mid = (lo + hi) // 2
        if sorted[mid] < w then lo = mid + 1 else hi = mid end
    end
    local minL = #w + 5
    local ok, scanned = 0, 0
    for i = lo, #sorted do
        local c = sorted[i]
        if c:sub(1, #w) ~= w then break end
        if c ~= w then
            if #c < minL then return false end
            ok += 1
            scanned += 1
            if scanned >= 400 then break end   -- v13.90c: cap scan (freeze fix: unbounded ranges on common prefixes)
        end
    end
    return ok >= 5
end

-- v13.88b: true = safe in at least one available language list (OR semantics). The opponent has
-- ONE locale, and the all-languages intersection measured 1 word in 440k on Finist's lists
-- (effectively disabled); the HTML tool's per-language output lists are exactly these sets.
-- false = evaluated everywhere available and failed, nil = lists building / feature off.
function HydraTrig.safePrefix(w)
    local H = CONFIG.Hydra
    if not H.SafeEnabled or #w < 4 then return nil end
    HydraTrig._safeCache = HydraTrig._safeCache or {}
    local hit = HydraTrig._safeCache[w]
    if hit ~= nil then return hit end
    local lists = HydraTrig.safeLists()
    if not lists then return nil end
    local langs = 0
    for _, sorted in pairs(lists) do
        langs += 1
        if HydraTrig.safeIn(sorted, w) then
            HydraTrig._safeCache[w] = true
            return true
        end
    end
    if langs >= 1 then
        HydraTrig._safeCache[w] = false
        return false
    end
    return nil
end

function HydraTrig.inList(sorted, w)
    local lo, hi = 1, #sorted + 1
    while lo < hi do
        local mid = (lo + hi) // 2
        if sorted[mid] < w then lo = mid + 1 elseif sorted[mid] > w then hi = mid else return true end
    end
    return false
end

-- Available continuations of w in one built language list, excluding Used/Bad.
-- Returns count, hasShort (any continuation shorter than word+5 = an easy escape).
function HydraTrig.localeCount(w, lang)
    local lists = HydraTrig._safeLists
    local sorted = lists and lists[lang]
    if not sorted then return nil end
    -- v13.90c freeze fix: per-turn memo + scan cap. victimExpectedDifficulty calls this for
    -- 1-3 letter endings of every candidate; uncapped 1-letter scans (tens of thousands of
    -- entries, repeated per candidate) froze turns past the 11s budget (lost heart turn 55).
    HydraTrig._localeCache = HydraTrig._localeCache or {}
    local key = lang .. "|" .. w
    local hit = HydraTrig._localeCache[key]
    if hit and hit.turn == State.matchTurns then return hit.cnt, hit.short end
    local lo, hi = 1, #sorted + 1
    while lo < hi do
        local mid = (lo + hi) // 2
        if sorted[mid] < w then lo = mid + 1 else hi = mid end
    end
    local minL = #w + 5
    local cnt, hasShort, scanned = 0, false, 0
    for i = lo, #sorted do
        local c = sorted[i]
        if c:sub(1, #w) ~= w then break end
        if c ~= w and not Used[c] and not Bad[c] then
            if #c < minL then hasShort = true end
            cnt += 1
            scanned += 1
            if scanned >= 600 then break end
        end
    end
    HydraTrig._localeCache[key] = {cnt = cnt, short = hasShort, turn = State.matchTurns}
    return cnt, hasShort
end

-- Victim's inferred locale from exclusive-list answer evidence (stored on the foe record by
-- the answerReceived hook): needs >= 3 samples and >= 70% share, else unknown.
function HydraTrig.oppLocale()
    local uid = State.victim
    if not uid then return nil end
    local f = Foe.p[uid]
    if not f or not f.lang then return nil end
    local en, es = f.lang.en or 0, f.lang.es or 0
    local tot = en + es
    if tot < 3 then return nil end
    if es >= en and es / tot >= 0.7 then return "es" end
    if en > es and en / tot >= 0.7 then return "en" end
    return nil
end

-- v13.97: Alien extension scoring in the OPPONENT's inferred locale (the server weights letters by
-- selectionChance in the answerer's languageId with used-counts; merged counts misjudge both the
-- likely letter and the resulting difficulty). Longer prompts fall back to merged extRemaining
-- via localeCount's capped scan; sparse locale prompts score FallbackDifficulty like the trap code.
Dict.extRemFor = function(p2)
    local lang = HydraTrig.oppLocale()
    if lang then
        local c = HydraTrig.localeCount(p2, lang)
        if c ~= nil then return c end
    end
    return extRemaining(p2)
end
Dict.extDifficultyFor = function(p2)
    local lang = HydraTrig.oppLocale()
    if lang then
        local cnt = HydraTrig.localeCount(p2, lang)
        if cnt ~= nil then
            local d = cnt < (CONFIG.MinPromptWords or 0) and Dict.FallbackDifficulty or -math.log(cnt + 1)
            local f = State.victim and Foe.p[State.victim]
            if f and f.weak then d += (f.weak[p2] or 0) * (CONFIG.Victim and CONFIG.Victim.WeakWeight or 1.5) end
            return d
        end
    end
    return promptDifficulty(p2)
end

-- v13.89b: is this word itself an inflected form of a shorter valid word? Playing the
-- already-inflected form (expansions, not expansion) denies the opponent the copycat reply
-- (plural/gerund/past continuations of the base form), at the cost of the Duplicate lock
-- itself (inflected forms have ~0 continuations, below the >3 trigger).
function HydraTrig.isInflected(w)
    local V = Dict.Valid
    if not V or #w < 4 then return false end
    local stems = {}
    if w:sub(-3) == "ies" then stems[#stems + 1] = w:sub(1, -4) .. "y" end
    if w:sub(-3) == "ing" then
        stems[#stems + 1] = w:sub(1, -4)
        stems[#stems + 1] = w:sub(1, -4) .. "e"
    end
    if w:sub(-2) == "ed" then
        stems[#stems + 1] = w:sub(1, -3)
        stems[#stems + 1] = w:sub(1, -2)
        stems[#stems + 1] = w:sub(1, -3) .. "e"
    end
    if w:sub(-2) == "es" then
        stems[#stems + 1] = w:sub(1, -3)
        stems[#stems + 1] = w:sub(1, -2)
    end
    if w:sub(-1) == "s" then stems[#stems + 1] = w:sub(1, -2) end
    for _, s in ipairs(stems) do if V[s] then return true end end
    return false
end

-- Same shape as rawDifficulty, but for the whole word used as the prefix.
-- v13.89: when the victim's locale is inferred, difficulty is scored in THEIR list only
-- (few available continuations = harder; any short continuation is an easy escape, -1.5).
local function hydraDifficulty(ci, w)
    if w then
        local lang = HydraTrig.oppLocale()
        if lang then
            local cnt, hasShort = HydraTrig.localeCount(w, lang)
            if cnt ~= nil then
                return -math.log(cnt + 1) - (hasShort and 1.5 or 0)
            end
        end
    end
    if CONFIG.Hydra.Forms.Enabled and ci.mass then return -math.log(1 + ci.mass) end   -- v12.5: answer mass, plain forms weigh double
    return -(0.7 * math.log(ci.common + 1) + 0.3 * math.log(ci.total + 1))
end

-- How strongly to plan for Duplicate firing after this turn.
local function hydraProbability()
    local H = CONFIG.Hydra
    if not H.Enabled then return 0 end
    if State.hasHydraPet == false then return 0 end   -- v13.90d: no Hydra pet equipped (e.g. Lily), Duplicate can never fire
    if H.RequirePet and State.hasHydraPet == nil and State.myPetCount == 0 then return 0 end
    return HydraTrig.readyAt(State.matchTurns) and H.ReadyConfidence or 0   -- v13.90: phase-aware readiness (was inline gap logic that ignored rotation phase)
end

------------------------------------------------------------------ v9.1: foreign words (Spanish, words ending in z)
-- The prompt I hand over is the ending of my word, and the next player answers it in THEIR language. The server checks my
-- word against MY language, so a Spanish word is only safe if the server accepts Spanish from this account. That is not
-- known, so it is measured: every foreign word I play is counted, and the rate decides how often they are offered.
------------------------------------------------------------------ v11: next-player tracking (execution mode)
-- The player announced right after me is the one who receives my word. Hearts come from takeDamage / regenerate, which carry a UserId.
local EXEC_NAMES = {"normal", "press", "execute"}

local function foeGet(uid, name)
    local f = Foe.p[uid]
    if not f then
        f = {uid = uid, name = name or tostring(uid), hearts = Foe.max, turns = 0, fails = 0, rt = {}, lastFailRound = -99, weak = {}}   -- v13.9: per-prompt weakness scores for this foe
        Foe.p[uid] = f
    end
    if name then f.name = name end
    return f
end

local function foeMedian(f)
    local n = #f.rt
    if n == 0 then return nil end
    local t = table.clone(f.rt)
    table.sort(t)
    if n % 2 == 1 then return t[(n + 1) // 2] end
    return (t[n // 2] + t[n // 2 + 1]) / 2
end

local function foeMedianText(f)
    local m = foeMedian(f)
    return m and string.format("%.1fs", m) or "n/a"
end

-- 0 normal, 1 press (just lost a life, or answers slowly), 2 execute (one life left)
local function execLevel()
    local E = CONFIG.Execution
    if not E.Enabled or not State.victim then return 0, nil end
    local f = Foe.p[State.victim]
    if not f or f.hearts <= 0 then return 0, nil end
    if f.hearts <= 1 then return 2, f end
    if Foe.round - f.lastFailRound <= E.RecentRounds then return 1, f end
    local m = foeMedian(f)
    if m and #f.rt >= 3 and m >= E.SlowSeconds then return 1, f end
    local FP = E.FlawlessPress
    if FP and FP.Enabled and m and f.fails == 0 and f.turns >= FP.MinTurns and #f.rt >= FP.MinSamples and m <= FP.MaxMedian then return 1, f end
    return 0, f
end

local function foeTurn(prompt, turnPlayer)
    if typeof(turnPlayer) == "Instance" and turnPlayer.UserId ~= LocalPlayer.UserId then   -- v13.97: count opponent AnswerBegans (Extend eligibility events), deduped like below
        local t0 = Foe.turn
        if not (t0 and t0.uid == turnPlayer.UserId and os.clock() - t0.t < 1.5) then State.alienOppTurns = (State.alienOppTurns or 0) + 1 end
    end
    if not CONFIG.Execution.Enabled or typeof(turnPlayer) ~= "Instance" then return end
    local uid, now = turnPlayer.UserId, os.clock()
    local t = Foe.turn
    if t and t.uid == uid and now - t.t < 1.5 then return end   -- the same turn announced twice
    Foe.round += 1
    if Foe.prevUid == LocalPlayer.UserId and uid ~= LocalPlayer.UserId then
        if State.victim ~= uid then log("the player after me is %s", turnPlayer.Name) end
        State.victim = uid
        Dict.checkIndoName(uid, turnPlayer.Name)   -- v13.49: Indonesian victim flagging by username
    end
    if uid == LocalPlayer.UserId and Foe.prevUid and Foe.prevUid ~= LocalPlayer.UserId then   -- v13.57: repertoire tracking (learned from Pentalogarithm's ak/ll spam: record every prompt ending this feeder hands us; Dict.spamBonus mirrors endings fed >=3 times)
        local feeder = Foe.p[Foe.prevUid]
        local rp = type(prompt.RequiredLetter) == "string" and prompt.RequiredLetter:lower() or nil
        if feeder and rp and rp ~= "" then
            feeder.fed = feeder.fed or {}
            feeder.fed[rp] = (feeder.fed[rp] or 0) + 1
        end
    end
    Foe.prevUid = uid
    if uid == LocalPlayer.UserId or prompt.Choices then
        Foe.turn = {uid = uid, t = now, done = true}
        return
    end
    local f = foeGet(uid, turnPlayer.Name)
    if f.hearts <= 0 then
        f.hearts = 1
        log("%s still plays at 0 hearts in my count, heart model corrected", f.name)
    end
    f.turns += 1
    do   -- v13.59: previous foe turn ended without a correct answer = a fail; if no heart drop follows within 1.2s, their HeartDragon shield popped (negated)
        local prevT = Foe.turn
        if prevT and not prevT.done and prevT.uid and prevT.uid ~= LocalPlayer.UserId then
            local pf = Foe.p[prevT.uid]
            if pf and pf.hdragon and pf.shieldUp then
                local heartsAtFail = pf.hearts
                task.delay(1.2, function()
                    if pf.hdragon and pf.shieldUp and pf.hearts == heartsAtFail then
                        pf.shieldUp = false
                        pf.shieldDownRound = Foe.round
                        if pf.lastPopRound then local iv = Foe.round - pf.lastPopRound if iv >= 3 and iv <= 30 then CONFIG.ShieldDragon.RechargeRounds = math.max(4, math.min(20, iv)) end end -- v13.82: shared recharge estimate (victim pops too)
                        pf.lastPopRound = Foe.round
                        log("victim HeartDragon shield popped (negated a heart)")
                    end
                end)
            end
        end
    end
    Foe.turn = {uid = uid, t = now, done = false, prompt = type(prompt.RequiredLetter) == "string" and prompt.RequiredLetter:lower() or nil}
    -- v13.27: watch for my Alien Extend firing on this opponent turn (prompt grows by one letter before they type)
    if State.alienOn and Foe.turn.prompt then
        local announced = Foe.turn.prompt
        task.spawn(function()
            task.wait(0.35)
            local live1 = Dict.readKeysDisplay and Dict.readKeysDisplay()
            task.wait(0.3)
            local live2 = Dict.readKeysDisplay and Dict.readKeysDisplay()
            if type(live1) == "string" then live1 = live1:lower() end
            if type(live2) == "string" then live2 = live2:lower() end
            if live1 and live1 == live2 and #live1 == #announced + 1 and live1:sub(1, #announced) == announced then
                State.alienLastFireRound = Foe.round
                State.alienLastFireOpp = State.alienOppTurns   -- v13.97: phase learning (opponent-turn residue)
                State.alienPhase = (State.alienOppTurns or 0) % 3
                log("Alien Extend fired: %s -> %s (oppTurn %s, phase %s)", announced, live1, tostring(State.alienOppTurns), tostring(State.alienPhase))
            end
        end)
    end
end

local function foeAnswered()
    local t = Foe.turn
    if not t or t.done then return end
    t.done = true
    local f = Foe.p[t.uid]
    if not f then return end
    f.rt[#f.rt + 1] = os.clock() - t.t
    if #f.rt > 8 then table.remove(f.rt, 1) end
    pcall(noteLatency, f, t.prompt, os.clock() - t.t)
end

local function foeDamage(uid)
    if type(uid) ~= "number" then return end
    if uid == LocalPlayer.UserId then
        log("I lost a life (strikes %s, last result %s)", tostring(State.strikes), tostring(State.lastResult))
        return
    end
    local f = foeGet(uid)
    f.hearts = math.max(0, f.hearts - 1)
    f.fails += 1
    f.lastFailRound = Foe.round
    if f.hdragon then f.shieldUp = false; f.shieldDownRound = Foe.round end   -- v13.59: heart dropped -> victim shield was down
    log("%s now has %d heart(s) in my count", f.name, f.hearts)
end

local function foeRegen(uid)
    if type(uid) ~= "number" or uid == LocalPlayer.UserId then return end
    local f = Foe.p[uid]
    if f then f.hearts = Foe.max end
end

local function resetFoes()
    Foe.p = {}
    Foe.turn = nil
    Foe.prevUid = nil
    Foe.round = 0
    State.victim = nil
    State.strikes = 0
    State.heartsLost = 0   -- v13.18
    State.alienLastFireRound = nil   -- v13.27
    State.alienOppTurns = 0   -- v13.97
    State.alienLastFireOpp = nil
    State.alienPhase = nil
    State.lastCorrect = nil
end

local ForeignStat = {ok = 0, bad = 0}
local FOREIGN_STATS = (function()
    local l = tostring(LocalPlayer.LocaleId or ""):lower():sub(1, 2)
    if l == "es" or l == "pt" then return "FTW_v9/foreign_stats_" .. l .. ".json" end   -- v13.22: per-locale foreign learning (validator is language-scoped)
    return "FTW_v9/foreign_stats.json"
end)()

local function loadForeignStats()
    local ok, body = pcall(readfile, FOREIGN_STATS)
    if not ok or type(body) ~= "string" then return end
    local okJ, d = pcall(HttpService.JSONDecode, HttpService, body)
    if okJ and type(d) == "table" then
        ForeignStat.ok = tonumber(d.ok) or 0
        ForeignStat.bad = tonumber(d.bad) or 0
    end
end

local function saveForeignStats()
    pcall(function() if not isfolder("FTW_v9") then makefolder("FTW_v9") end end)
    local ok, json = pcall(HttpService.JSONEncode, HttpService, ForeignStat)
    if ok then pcall(writefile, FOREIGN_STATS, json) end
end

local function foreignP()
    local F = CONFIG.Foreign
    return (ForeignStat.ok + F.PriorWeight * F.Prior) / (ForeignStat.ok + ForeignStat.bad + F.PriorWeight)
end

local function foreignAllowed()
    local F = CONFIG.Foreign
    if not F.Enabled or not Dict.ForeignEnds or #Dict.ForeignEnds == 0 then return false end
    local n = ForeignStat.ok + ForeignStat.bad
    if ForeignStat.bad >= F.GiveUpBad and ForeignStat.ok == 0 then return false end
    if n >= 6 and foreignP() < 0.15 then return false end
    if foreignP() < F.ProvenP and (State.matchForeign or 0) >= F.ProbePerMatch then return false end
    return true
end

-- Words of the foreign list that end in a configured letter and are not already English words (those are in the normal pool).
local function loadForeign()
    local F = CONFIG.Foreign
    if not F.Enabled then return end
    local words, seen = {}, 0
    local function consider(w)
        if #w >= 3 and #w <= 18 and not w:find("[^a-z]") and F.EndLetters[w:sub(-1)]
            and not Dict.Valid[w] and not (Dict.VSet and Dict.VSet[w]) then
            words[#words + 1] = w
        end
    end
    local okC, cache = pcall(readfile, F.SourceCache)
    if okC and type(cache) == "string" and #cache > 100 then
        for w in cache:gmatch("[a-z]+") do consider(w) end
    else
        local okB, body = pcall(readfile, F.SourceBig)
        if not okB or type(body) ~= "string" then log("foreign list missing: %s", F.SourceBig); return end
        local okJ, list = pcall(HttpService.JSONDecode, HttpService, body)
        if not okJ or type(list) ~= "table" then log("foreign list unreadable"); return end
        local keep = {}
        for _, w in ipairs(list) do
            if type(w) == "string" and not w:find("[^a-z]") and w:find("[xyzqj]$") then keep[#keep + 1] = w; consider(w) end
            seen += 1
            if seen % 60000 == 0 then task.wait() end
        end
        table.sort(keep)
        pcall(function() if not isfolder("FTW_v9") then makefolder("FTW_v9") end end)
        pcall(writefile, F.SourceCache, table.concat(keep, "\n"))
    end
    -- v10: words other players got accepted that no list has (French -ez verbs, names) join the foreign pool. They sit in
    -- Good and in VSet already, but candidates only come from the sorted list, so they were never offered.
    local proven = 0
    for w in pairs(Good) do
        if #w >= 3 and #w <= 18 and F.EndLetters[w:sub(-1)] and not Dict.Valid[w] and not Bad[w] then
            words[#words + 1] = w
            proven += 1
        end
    end
    log("foreign pool: %d proven by other players' accepted words", proven)
    table.sort(words)
    Dict.ForeignEnds = words
    log("foreign (%s) words ready: %d ending in %s", F.Lang, #words, (function()
        local t = {}
        for l in pairs(F.EndLetters) do t[#t + 1] = l end
        table.sort(t)
        return table.concat(t)
    end)())
end

-- v10: bonus for words that hand over a Z (or TZ / ZZ) prompt. Scaled by the chance the word is accepted, and zero for an
-- ending the server keeps replacing.
local function pressureBonus(w, p)
    local Z = CONFIG.ZPressure
    if not Z or not Z.Enabled then return 0 end
    local last = w:sub(-1)
    local b = Z.EndBonus[last]
    if not b or isBlocked(last) then return 0 end
    local pair = #w >= 2 and Z.PairBonus[w:sub(-2)] or 0
    return (b + pair) * math.min(1, (p or pValid(w)) / Z.FullBonusAt)
end

-- unused words that start with z, common / all, as the next player sees them
local function zLeftText()
    local vc = Dict.VCommon and Dict.VCommon.z or 0
    local vt = Dict.VCount and Dict.VCount.z or 0
    return string.format("%d/%d", math.max(vc - (UsedTally.common.z or 0), 0), math.max(vt - (UsedTally.total.z or 0), 0))
end

-- v13.15: deliberate dead-prompt spam. Bonus for words whose 2/3-letter endings are proven opponent-killers (Opp.stats lifetime fail rates, shrunk toward global; ak/ez/eak get manual floors from our own losses to those prompts), weighted by how likely the server hands that ending out (LenModel.probs). The victim after me keeps receiving ak/ez/iz/ery/tz/az prompts - played with safe/proven words of mine, so the pressure is free.
-- v13.49: Indonesian victim flagging (user directive: vs Indonesians use the ing trap instead of x). Evidence: username markers at victim assignment, or the player accepting an Indonesian word / an unknown ng-initial word (len>=5, absent from Valid - ng- verb morphology; Valid ng names like nguyen/ngwee never flag). Flagged uids live in Dict.Indo for the session.
function Dict.checkIndo(uid, w)
    Dict.Indo = Dict.Indo or {}
    if not uid or Dict.Indo[uid] or type(w) ~= "string" then return end
    local set = Dict.IndoWords
    if not set then
        set = {}
        Dict.IndoWords = set
        for x in ("ngomong ngantuk ngerti ngajak ngirim ngopi ngambil ngambek ngabuburit ngerokok ngojek ngantor ngampus ngecas mangan tidak makasih terimakasih kabar gimana wkwk anjay bocil banget"):gmatch("%a+") do set[x] = true end
    end
    if set[w] or (#w >= 5 and w:sub(1, 2) == "ng" and not (Dict.Valid and Dict.Valid[w])) then
        Dict.Indo[uid] = true
        log("victim flagged Indonesian (played %s): ing/ng trap priority, x traps suppressed vs them", w)
    end
end

function Dict.checkIndoName(uid, name)
    Dict.Indo = Dict.Indo or {}
    if not uid or not name or Dict.Indo[uid] then return end
    local ln = name:lower()
    for _, m in ipairs({"indo", "nusantara", "jakarta", "bandung", "surabaya", "yogyakarta", "jogja", "semarang", "wkwk", "anjay", "bocil", "takamui", "aur3l", "wvra"}) do   -- v13.49+: "takamui" = takamui28 + "aur3l"/"wvra" = wvra_aur3l, user-confirmed Indonesians (play English, no generic markers - detector gap; live-flagged mid-match, markers added so future matches auto-flag)
        if ln:find(m, 1, true) then
            Dict.Indo[uid] = true
            log("victim flagged Indonesian (name %s): ing/ng trap priority, x traps suppressed vs them", name)
            return
        end
    end
end

function Dict.spamBonus(w)
    local S = CONFIG.Spam
    if not S or not S.Enabled then return 0 end
    if State.spamCache then local __hit = State.spamCache[w]; if __hit ~= nil then return __hit end end   -- v14.01 memo: same word is scored by proven+pickWord scorers within one attempt; cache cleared per attempt and in dryPick
    local probs = LenModel.probs(w)
    local wt = LenModel.weights(#w)   -- v13.39: raw handover shares (no CountModel suppression) for the dead-trap term below
    local base = oppGlobalRate()
    local sum, dead = 0, 0
    for k = 2, 3 do
        if #w >= k and probs[k] > 0 then
            local e = w:sub(-k)
            local man = (S.Manual and S.Manual[e]) or 0
            local rate = man
            local st = Opp.stats[e]
            if st and st.n >= 3 then
                local shrunk = (st.f + 4 * base) / (st.n + 4)
                if shrunk > rate then rate = shrunk end
            end
            local fv = State.victim and Foe.p[State.victim]
            local fedN = fv and fv.fed and fv.fed[e]
            if fedN and fedN >= 2 and rate < 0.80 then rate = 0.80 end   -- v13.57/v13.64: repertoire mirroring (endings this victim keeps feeding us get mirrored back automatically - the ak/ll lesson, no manual floor needed; v13.64: arms after 2 feeds at 0.80, was 3 feeds at 0.70)
            if fv and fv.hdragon and fv.shieldUp == false and fv.shieldDownRound and (Foe.round - fv.shieldDownRound) <= (CONFIG.ShieldDragon and CONFIG.ShieldDragon.BurstWindow or 6) then
                if e == "iz" or e == "tz" or e == "ak" or e == "ez" or e == "az" or e == "ay" or e == "ix" or e == "ia" or e == "ft" or e == "ng" or e == "ll" or e == "ery" or e == "ary" then
                    if rate < 0.85 then rate = 0.85 end   -- v13.59: victim shield DOWN window - burst killer endings while unprotected (the window markie's HeartDragon never opened last match because he never failed)
                end
            end
            local cp = State.currentPrompt
            if cp and #cp == k and e == cp and Dict.aliveEst(e) <= 2 then rate *= 0.25 end   -- v13.58 loop-break (v13.80: Bad-aware alive estimate): answering prompt P with a word ending in P feeds P straight back; when the shared pool for P is nearly dry (<=2 left) that burns our last proven answers against a deeper-vocab opponent (the ak-in-ak loop vs Pentalogarithm) - discount the loop feed and break the cycle
            sum += probs[k] * rate
            if rate >= 0.70 and Dict.aliveEst(e) == 0 then dead += wt[k] * rate end -- v13.80: Bad-aware dead-end term   -- v13.39/v13.57: mined dead endings (fd/gs/lf/lk/...): server hands them rarely (CountModel x0.03) but then the victim is certainly dead; score them with raw weights so the floor actually moves picks. Only re-ranks candidates the 0.95 gate/proven filter already passed. v13.57: dead term uses effective rate (manual/shrink/fed), was manual only.
        end
    end
    local indoBoost = 0   -- v13.49: Indonesian victim override (user directive: ing trap instead of x vs Indonesians)
    local IT = CONFIG.IndoTrap
    if IT and IT.Enabled and State.victim and Dict.Indo and Dict.Indo[State.victim] then
        if w:sub(-2) == "ng" then indoBoost += IT.NgBonus or 0
        elseif w:sub(-1) == "x" then indoBoost -= IT.XPenalty or 0 end
    end
    local __spamResult = S.Bonus * sum + (S.DeadBonus or 0) * dead + indoBoost
    if State.spamCache then State.spamCache[w] = __spamResult end
    return __spamResult
end

-- v13.31: zero-continuation handover score: probability-weighted share of 2/3-letter handovers with no remaining continuations (Enable+Good minus used) - the closest thing to an impossible prompt for the next player.
function Dict.impossibleScore(w)
    if not Dict.Ready then return 0 end
    local probs = LenModel.probs(w)
    local sum = 0
    for k = 2, 3 do
        if #w >= k and probs[k] > 0 then
            local rem = Dict.aliveEst(w:sub(-k)) -- v13.80: Bad-aware (lifetime-rejected words cannot save the opponent)
            if remainingFor(w:sub(-k)) >= 10 then rem = math.max(rem, 2) end   -- v13.90: aliveEst=0 from valid-pool exhaustion must not credit-1 when the merged dictionary still has a real pool the server accepts (sexy/xy autopsy: aliveEst(xy)=0 but 40 merged continuations, killer kept picking sexy)
            local credit = rem == 0 and 1 or rem == 1 and 0.5 or rem == 2 and 0.25 or 0   -- v13.57: near-exhausted pools partial credit (Pentalogarithm lesson: shared pools at 1-2 left are nearly as lethal as 0 - his late ak/ll spam won on exactly this; killerWord's 0.25 gate unchanged, zeros still needed there)
            sum += probs[k] * credit
        end
    end
    return sum
end

-- v13.31: best killer word for a prompt: gated-safe word (pValid>=minP) maximizing impossibleScore. Nil when no candidate reaches the threshold - caller falls back to proven/normal play.
function Dict.killerWord(prefix, budget, o, minP)
    local sorted = Dict.Sorted
    if not sorted then return nil end
    local plen = #prefix
    local phaseMax = (o and o.maxLen) or CONFIG.MaxWordLen
    local capLen = math.min(CONFIG.MaxWordLen, math.max(phaseMax, plen + 2))
    local maxRem = math.max(1, math.floor((math.max(budget or 6, 1) - 0.6) / (CONFIG.KeyDelayMean * 1.2)))
    local bestS0 = 0.25
    if State.alienOn and Dict.alienReadyNext() ~= false then bestS0 = 0.12 end   -- v13.64/v13.97: Alien ready (phase model; unknown counts as maybe) -> extension turns near-exhaustion into zero, lower the killer bar
    local best, bestS, longBest, longS = nil, bestS0, nil, bestS0   -- v13.98: longBest = full-HP Lily fallback
    local i = lowerBound(prefix)
    while i <= #sorted do
        local w = sorted[i]
        if w:sub(1, plen) ~= prefix then break end
        local len = #w
        if len > plen and len - plen <= maxRem and len <= capLen and not Used[w] and not Bad[w] and not (Dict.Name and Dict.Name[w]) and pValid(w) >= (minP or 0.90) then -- v13.85: Name-tier candidates excluded (borrachez/grosez phantom autopsy: tier7 Name ez words rejected 0/2, tier6 common accepted 4/4)
            local s = Dict.impossibleScore(w)
            if State.rimeOn and (State.rimeStacks or 0) >= 2 and s >= 0.12 and Dict.rimeSuffix(w) then s += 0.5 end   -- v13.96: on the Rime triggering stack, a suffix killer (real impossible share) beats a non-suffix killer - steal AND dead end on the same word
            if State.lilyAvoid and len >= CONFIG.Lily.MinLen then if s > longS then longBest, longS = w, s end   -- v13.98: a killer long word still stacks a wasted leaf at full HP
            elseif s > bestS then best, bestS = w, s end
        end
        i += 1
    end
    return best or longBest
end

-- v13.14: best server-proven (Good) word for this prompt, scored like the normal trap pick but restricted to proven words. Proven acceptance beats trap value: a word the server already accepted cannot strike (unless already used this match, which Used tracks).
function Dict.bestProvenWord(prefix, budget, o, safe)
    local plen = #prefix
    if plen == 0 then return nil end
    local phaseMax = (o and o.maxLen) or CONFIG.MaxWordLen
    local capLen = math.min(CONFIG.MaxWordLen, math.max(phaseMax, plen + 2))
    local maxRem = math.max(1, math.floor((math.max(budget or 6, 1) - 0.6) / (CONFIG.KeyDelayMean * 1.2)))
    local best, bestS, longBest, longS = nil, nil, nil, nil   -- v13.98: longBest = full-HP Lily fallback
    for w in pairs(Good) do
        local len = #w
        if len > plen and len - plen <= maxRem and len <= capLen and not Used[w] and not Bad[w] and w:sub(1, plen) == prefix and w:find("^[a-z]+$") and (((State.locale == "es" or State.locale == "pt") and Dict.LocSet and Dict.LocSet[w]) or ((State.locale ~= "es" and State.locale ~= "pt") and Dict.Enable and Dict.Enable[w]) or (Dict.Name and Dict.Name[w]) or ((State.locale ~= "es" and State.locale ~= "pt") and Dict.Rank and Dict.Rank[w] and Dict.Rank[w] <= 120000)) then   -- v13.23/v13.66: locale plausibility filter (es/pt: LocSet+Name only - EN Enable/Rank trust no longer leaks into es picks, icon-class strikes)
            local s = 0.08 * len + math.random() * 0.1   -- v13.72: length no longer dominates proven picks (was 0.45: long plain diamond-class words beat killer endings)
            if not safe and o and o.trap and o.trap > 0 then
                local dif = (CONFIG.Victim and CONFIG.Victim.Enabled) and Dict.victimExpectedDifficulty(w) or expectedDifficulty(w) -- v13.72: victim-aware difficulty at x3 (proven pool is validity-safe, maximize pressure inside it)
                s += CONFIG.HardWeight * o.trap * dif * 3
                s += deadEndBonus(w) + pressureBonus(w)
                if Dict.Minerals and Dict.Minerals[w] then s += CONFIG.MineralBonus end
                if Dict.Ento and Dict.Ento[w] then s += CONFIG.EntoBonus end
                if State.alienOn then local ar2 = Dict.alienReadyNext(); local amul2 = ar2 == true and 2.2 or ar2 == false and 0.4 or 1.2; s += amul2 * (CONFIG.Alien.Bonus * alienExtDifficulty(w) + CONFIG.Alien.KillBonus * Dict.alienKillScore(w)) end   -- v13.27/v13.97: phase-scaled (ready x2.2 / off x0.4 / unknown x1.2)
                if State.rimeOn then s += Dict.rimeBonus(w) end   -- v13.95: Rime stack building / 3rd-stack steal compounding
            end
            -- v13.32: always-aggressive directive - spam/impossible/leaf-denial apply in every mode (proven words only in this scorer, so zero added risk)
            s += Dict.spamBonus(w)
            if CONFIG.NcTrap and CONFIG.NcTrap.Enabled and w:sub(-2) == "nc" then s += CONFIG.NcTrap.ProvenBonus end   -- v14.00 NC trap: zinc over zircon-class proven rivals
            if not safe then s += Dict.probeBonus(w) end   -- v13.52: early probing also in the proven-first path (was trap-scorer only, so most turn 1-6 picks never probed)
            if CONFIG.Impossible and CONFIG.Impossible.Enabled then s += CONFIG.Impossible.Bonus * Dict.impossibleScore(w) end
            if State.victimLilyOn then s += CONFIG.LilyDenial.Bonus * Dict.leafDenial(w) end
            if State.lilyAvoid and len >= CONFIG.Lily.MinLen then if longS == nil or s > longS then longBest, longS = w, s end   -- v13.98: no stacked leaves at full HP
            elseif bestS == nil or s > bestS then best, bestS = w, s end
        end
    end
    return best or longBest
end

-- v13.9: expected difficulty of the prompt my word hands the NEXT player (my victim), with that victim's own observed weaknesses (failed/slow prompts) added on top of the global prompt difficulty. Falls back to expectedDifficulty when nothing is learned yet.
function Dict.victimExpectedDifficulty(w)
    local f = State.victim and Foe.p[State.victim]
    local weak = f and f.weak
    local lang = HydraTrig.oppLocale()   -- v13.90: score endings in the victim's inferred locale list when known
    if (not weak or not next(weak)) and not lang then return expectedDifficulty(w) end
    local probs = LenModel.probs(w)
    local sum = 0
    for k = 1, 3 do
        if #w >= k and probs[k] > 0 then
            local e = w:sub(-k)
            local d = nil
            if lang then
                local cnt = HydraTrig.localeCount(e, lang)
                if cnt ~= nil then
                    if cnt < (CONFIG.MinPromptWords or 0) then d = Dict.FallbackDifficulty else d = -math.log(cnt + 1) end
                end
            end
            if d == nil then d = promptDifficulty(e) end
            if weak then d += (weak[e] or 0) * (CONFIG.Victim and CONFIG.Victim.WeakWeight or 1.5) end
            if k == 1 then
                local last = w:sub(-1)
                local bonus = CONFIG.EndingBonus[last]
                if bonus and not isBlocked(last) and (Dict.Count[last] or 0) >= CONFIG.MinPromptWords then
                    d += bonus
                end
            end
            sum += probs[k] * d
        end
    end
    return sum
end

-- v13.34/v13.52/v13.53: probe bonus: words ending in a proven killer ending that this victim has not yet been tested on get +3.0 at ANY turn (v13.53 removed the 6-turn cap per user always-aggressive directive; originally first 3 turns +2.0), so the pick keeps exploring untested endings while hearts allow; the weakness learner then exploits known ones for the rest of the match. Words already known weak for this victim get 0 (victimExpectedDifficulty already boosts those). Also wired into bestProvenWord (not just the trap scorer) since proven-first makes most early picks - probing there is what maps z/y-class weaknesses by turn ~6 instead of ~13.
function Dict.probeBonus(w)
    -- v13.53: always-aggressive probing (user directive): untried-ending bonus at ANY turn; the untried-only condition below (weak>0 -> 0) self-limits once the victim is mapped. Still only re-ranks gate/proven-safe words (bestProvenWord skips it when safe).
    local f = State.victim and Foe.p[State.victim]
    local weak = f and f.weak
    local e2, e3 = w:sub(-2), w:sub(-3)
    if weak and ((weak[e2] or 0) > 0 or (weak[e3] or 0) > 0) then return 0 end
    if e2 == "iz" or e2 == "tz" or e2 == "ak" or e2 == "ez" or e2 == "az" or e2 == "ay" or e2 == "ix" or e2 == "ia" or e2 == "ft" or e2 == "ng" or e2 == "ll" or e3 == "ery" or e3 == "ary" or e3 == "ndo" or e3 == "ion" or e3 == "ida" or e3 == "ais" or e3 == "nte" or e3 == "dad" then return 3.0 end   -- v13.52: window 6 turns, +3.0, ia/ft/ng added to probe set; v13.63: ll + Spanish scarce endings (ndo/nte/ida/ais/ion/dad from the 636k es index: continuations 0/0/6/67/62/26)
    return 0
end

-- o: maxLen, trap, rankWeight, lenSoft, lenPenalty, noise, pick, hydraP, safe, rare, allowShort
local function pickWord(prefix, budget, o)
    local sorted = Dict.Sorted
    local plen = #prefix
    local hf = CONFIG.Hint.Enabled and CONFIG.Hint:active(State, prefix) or nil   -- v12.8: hinted start for this prompt, if any
    local maxRem = math.max(1, math.floor((budget - 1.5) / (CONFIG.KeyDelayMean * 1.3)))
    local maxLen = o.rare and CONFIG.MaxWordLen or o.maxLen
    local trusted, fallback, any, longPool = {}, {}, {}, {}   -- v13.98: longPool holds 10+ words while full-HP Lily avoidance is on
    State.lastHydra, State.lastHydraP = nil, nil
    State.lastForeign = nil

    local i, total = lowerBound(prefix), #sorted
    while i <= total do
        local w = sorted[i]
        if w:sub(1, plen) ~= prefix then break end
        local len = #w
        local rem = len - plen
        local tzLong = len > maxLen and CONFIG.TzSpam.Enabled and not o.safe and len <= CONFIG.TzSpam.MaxLen and CONFIG.TzSpam:ends(w)
        if not Used[w] and not Bad[w] and (len <= maxLen or tzLong) and (o.ignoreRem or rem <= maxRem)
            and (o.allowShort or (len >= CONFIG.MinWordLen and rem >= 1))
            and (len > 3 or o.allowShort or not Dict.Enable or Good[w] or Dict.Enable[w] or (Dict.LocSet and Dict.LocSet[w])) then -- v13.71: LocSet/allowShort 3-letter words (ojo/era class) eligible
            local r = Dict.Rank[w]
            local es = Dict.Enable
            local isTrusted = Good[w] or ((es and es[w] and len >= 4 and State.locale ~= "es" and State.locale ~= "pt") or ((State.locale == "es" or State.locale == "pt") and Dict.LocSet and Dict.LocSet[w] and len >= 4))   -- v13.68: EN Enable trust does not transfer to es/pt validators (sesquicentenary autopsy); locale-set words are the trusted pool there. Minerals/Ento/Rank clauses below unchanged.
                or (Dict.Minerals and Dict.Minerals[w] and len >= 4)   -- v13.4: mineral words are trusted-pool eligible (validity gate still applies)
                or (Dict.Ento and Dict.Ento[w] and len >= 4 and (pValid(w) >= 0.85 or State.locale == "es" or State.locale == "pt"))   -- v13.21/v13.22: ento trusted only when list-plausible for this locale (foreign gerunds are language-blocked under en-us)
                or (r and r <= CONFIG.TrustedRank and (len > 5 or r <= CONFIG.ShortWordRank) and State.locale ~= "es" and State.locale ~= "pt")   -- v13.69: EN frequency-rank trust disabled under es/pt (LocSet trust clause above covers locale words)
            if not isTrusted and len >= 4 and CONFIG.Spam.Enabled then   -- v13.99: spam-ending promotion - under es/pt rank/Enable trust is off, so martinez-class surnames and Enable tz words (kilohertz/quartz) sat in fallback/any pools the scorer never opens (trusted pool wins outright); real-vocab -ez/-tz/-iz/-ak words join trusted so spamBonus/TzSpam can see them. Careful demotion below still applies.
                local e2s = w:sub(-2)
                if e2s == "ez" or e2s == "tz" or e2s == "iz" or e2s == "ak" or e2s == "nc" then   -- v14.00: "nc" added - sync/franc/blanc-class -nc words were fallback-only under es/pt, so the NC trap never saw them
                    if Good[w] or (Dict.Enable and Dict.Enable[w]) or (Dict.LocSet and Dict.LocSet[w]) or (r and r <= CONFIG.FallbackRank) or (e2s == "ez" and len >= 5 and Dict.Name and Dict.Name[w] and Dict.Name[w] <= CONFIG.NameRankLimit) then isTrusted = true end
                end
            end
            if isTrusted and o.careful and not (Good[w] or (r and r <= CONFIG.CarefulRank)) then isTrusted = false end
            if State.lilyAvoid and len >= CONFIG.Lily.MinLen then longPool[#longPool + 1] = w   -- v13.98: full-HP Lily - no 10+ words (wasted leaves/Bloom), unless nothing shorter exists
            elseif isTrusted then trusted[#trusted + 1] = w
            elseif r and r <= CONFIG.FallbackRank then fallback[#fallback + 1] = w
            else any[#any + 1] = w end
        end
        i += 1
    end
    if #trusted == 0 and #fallback == 0 and #any == 0 and #longPool > 0 then any = longPool end   -- v13.98: prompt has only 10+ continuations - answer with one anyway

    -- Rare prompt: every unused word is a candidate; server-proven words first, then the most common ones.
    if o.rare then
        local best, bestScore, bestP = nil, nil, 0
        for _, list in ipairs({trusted, fallback, any}) do   -- v13.46 pass 1: validity ceiling for the band below
            for _, w in ipairs(list) do
                local pw = pValid(w)
                if pw > bestP then bestP = pw end
            end
        end
        local bandP = bestP - 0.05   -- v13.46: trap value ranks ONLY near-best candidates (ku autopsy: kurtz p=0.77 ending tz and kulak p=0.89 ending ak outscored unused kudos p=0.98 / kudu-kurta-kuru p=0.97 on expectedDifficulty and both rejected, one heart lost)
        for _, list in ipairs({trusted, fallback, any}) do
            for _, w in ipairs(list) do
                local pw = pValid(w)
                local s = CONFIG.RareValidityWeight * math.log(pw) - 0.05 * math.abs(#w - 6) + math.random() * 0.15 + (Dict.Minerals and Dict.Minerals[w] and CONFIG.MineralBonus or 0) + ((Dict.Ento and Dict.Ento[w] and (Good[w] or (Dict.Enable and Dict.Enable[w]) or State.locale == "es" or State.locale == "pt")) and CONFIG.EntoBonus or 0) -- v13.21/v13.22: ento bonus only for list-plausible/proven words, or any ento word under es/pt locale (validator is language-scoped)
                s += CONFIG.RareTrap * expectedDifficulty(w)
                do local cp = State.currentPrompt; if cp and #w >= #cp and w:sub(-#cp) == cp and remainingFor(cp) <= 2 then s -= 3 end end   -- v13.58 loop-break (rare branch): don't feed a nearly-dry prompt straight back
                if hf then s += CONFIG.Hint:bonus(hf, w, pw) end
                if pw >= bandP and (bestScore == nil or s > bestScore) then best, bestScore = w, s end   -- v13.46: validity band gate
                if pw > bestP then bestP = pw end
            end
        end
        -- v13.7: when every candidate is a coin flip (the sesq case: sesquibasic/sesqui at p~0.56, both rejected), trap value among garbage is noise - take the shortest near-best candidate instead (fewest keys, likeliest to be a real word).
        if best and bestP < 0.95 then -- v13.75: widened from 0.70 (yeson autopsy: phantom normalized word p=0.90 beat yeso on trap/noise terms; under 0.95 the pool is LocSet-floor garbage where shortest real word wins)
            -- v13.10/v13.76: shortest near-best word wins; on length ties prefer trust class Good > Enable > locale-Valid > Name > debris (phantom normalized words are usually Name-tier debris - yeson autopsy)
            local shortest, bestOrd, safeW, safeP = nil, nil, nil, 0 -- v13.84: safeW/safeP track highest-validity candidate for near-drop guard
            local function ord(w)
                if Good[w] then return 0 end
                if bestP < 0.80 and Dict.Enable and Dict.Enable[w] then return 1 end -- v13.83: desperation band (no locale-valid candidate exists) - real Enable words beat debris even under es/pt (xyla-over-xylem autopsy)
                if State.locale ~= "es" and State.locale ~= "pt" and Dict.Enable and Dict.Enable[w] then return 1 end
                if (State.locale == "es" or State.locale == "pt") and Dict.LocSet and Dict.LocSet[w] and not (Dict.Name and Dict.Name[w]) then return 2 end
                if Dict.Name and Dict.Name[w] then return 3 end
                return 4
            end
            for _, list in ipairs({trusted, fallback, any}) do
                for _, w in ipairs(list) do
                    local pw = pValid(w)
                    if pw >= bestP - 0.05 then
                        if not shortest or #w < #shortest then shortest = w end
                        if not bestOrd or ord(w) < ord(bestOrd) or (ord(w) == ord(bestOrd) and #w < #bestOrd) then bestOrd = w end
                        if not safeW or pw > safeP or (pw == safeP and #w < #safeW) then safeW, safeP = w, pw end
                    end
                end
            end
            local nearDropRare = not (State.myHDragon and State.myShieldUp) and State.lastHeartStrikes and State.strikes and State.lastHeartStrikes > 0 and State.strikes >= State.lastHeartStrikes - 1 -- v13.84: shield down + next strike drops a heart - safest validity beats trap/shortest in rare pools too (nyet autopsy: rare branch bypassed the sleeve near-drop guard)
            if nearDropRare and safeW then best = safeW elseif bestP < 0.80 and bestOrd then best = bestOrd elseif shortest and bestOrd and #bestOrd == #shortest then best = bestOrd else best = shortest or best end -- v13.83: desperation band trusts class over length
        end
        State.lastPool = "rare"
        return best
    end

    -- Trusted words first. Untrusted pools are a last resort and ignore the trap.
    if o.careful and #trusted == 0 then return nil end
    local pool, kind = trusted, "trusted"
    if #pool == 0 then pool, kind = fallback, "fallback" end
    if #pool == 0 then pool, kind = any, "any" end
    if #pool == 0 then return nil end
    State.lastPool = kind
    local trap = kind == "trusted" and not o.safe and o.trap > 0
    local safeCount = 0
    for _, cw in ipairs(pool) do if Good[cw] or pValid(cw) >= 0.9 then safeCount += 1 end end
    local scarce = kind == "trusted" and safeCount <= CONFIG.ScarceSafeWords
    local validW = CONFIG.TrustedValidityWeight
    if scarce or o.safe or o.careful then validW = CONFIG.ScarceValidityWeight end
    if scarce then trap = false end

    local tm = (CONFIG.Execution.Enabled and CONFIG.Execution.TrapMultiplier[(o.exec or 0) + 1]) or 1
    if State.myHDragon and State.myShieldUp then tm *= 1.35 end -- v13.82 sleeve trick: shield-guarded burst pressure
    local scored = table.create(#pool)
    for idx, w in ipairs(pool) do
        local r = Dict.Rank[w] or CONFIG.RankLimit * 2
        local s = -o.rankWeight * math.log(r)
        local zb = 0
        if trap then
            local dif = (CONFIG.Victim and CONFIG.Victim.Enabled) and Dict.victimExpectedDifficulty(w) or expectedDifficulty(w)   -- v13.9/v13.22: victim-aware difficulty when weakness data exists
            s += CONFIG.HardWeight * o.trap * tm * dif
            zb = (pressureBonus(w) + deadEndBonus(w)) * tm
            s += zb
        end
        -- v13.32: always-aggressive directive - spam/impossible/leaf-denial apply even when safe/struggling (the 0.95 gate below still filters every candidate, so this only re-ranks safe words)
        s += Dict.spamBonus(w)
        s += Dict.probeBonus(w)   -- v13.34: probe untried killer endings early in the match (trap scorer only)
        if CONFIG.Impossible and CONFIG.Impossible.Enabled then s += CONFIG.Impossible.Bonus * Dict.impossibleScore(w) end
        if State.victimLilyOn then s += CONFIG.LilyDenial.Bonus * Dict.leafDenial(w) end
        if State.alienOn then local ar = Dict.alienReadyNext(); local amul = ar == true and 2.2 or ar == false and 0.4 or 1.2; s += amul * (CONFIG.Alien.Bonus * alienExtDifficulty(w) + CONFIG.Alien.KillBonus * Dict.alienKillScore(w)) end   -- v13.27/v13.97: phase-scaled (ready x2.2 / off x0.4 / unknown x1.2), no longer safe-gated
        if State.rimeOn then s += Dict.rimeBonus(w) end   -- v13.95: Rime suffix-stack building / steal compounding (safe-gate re-ranks only, like Alien)
        if kind ~= "trusted" then s += (#w >= 5 and 0.6) or (#w <= 3 and -0.6) or 0 end
        if BadFam[w] then s -= CONFIG.BadFamilyPenalty end
        if kind ~= "trusted" then s += CONFIG.NonTrustedValidityWeight * math.log(pValid(w))
        else s += validW * math.log(pValid(w)) end
        if Good[w] then s += CONFIG.GoodBonus
        elseif r > CONFIG.TrustedRank then
            local tier = (r > CONFIG.ObscureRank) and CONFIG.ObscurePenalty or CONFIG.UnprovenPenalty
            s -= tier * math.min(1 + 0.4 * (State.matchMisses or 0), 2.2)
        end
        if kind == "trusted" and Dict.Enable and not Good[w] and not Dict.Enable[w] and not (Dict.Minerals and Dict.Minerals[w]) then s -= CONFIG.OffDictPenalty end
        if Dict.Minerals and Dict.Minerals[w] then s += CONFIG.MineralBonus end   -- v13.4
        if Dict.Ento and Dict.Ento[w] and (Good[w] or (Dict.Enable and Dict.Enable[w]) or pValid(w) >= 0.85 or State.locale == "es" or State.locale == "pt") then s += CONFIG.EntoBonus end   -- v13.21/v13.22: only list-plausible/proven ento words under en-us; unrestricted under es/pt
        s -= o.lenPenalty * math.max(0, #w - o.lenSoft)
        if hf then s += CONFIG.Hint:bonus(hf, w, pValid(w)) end
        s += math.random() * o.noise
        scored[idx] = {w = w, s = s, z = zb}
    end
    table.sort(scored, function(a, b) return a.s > b.s end)
    -- v11: when pressing the next player, never play a word the validity model doubts (a rejected word costs me strikes)
    local sv, gate = CONFIG.Survival, CONFIG.Gate
    local fragile = (sv and sv.Enabled and Me.hp ~= nil and Me.hp <= sv.AtHearts) and true or false
    local gated = (gate and gate.Enabled) and true or false
    local pressing = (o.exec or 0) >= 1 and trap
    local foe1 = State.victim and Foe.p[State.victim]
    local ahead = foe1 ~= nil and Me.hp ~= nil and foe1.hearts ~= nil and foe1.fails ~= nil and foe1.fails >= 1 and Me.hp > foe1.hearts   -- v13.64: winning-position aggression
    if pressing or fragile or gated then
        local minP = pressing and CONFIG.Execution.MinValid or 0
        if fragile then minP = math.max(minP, sv.MinValid) end
        if gated then minP = math.max(minP, (ahead and not fragile) and 0.88 or gate.MinValid) end   -- v13.64: when ahead on hearts and foe has failed, gate relaxes 0.95->0.88 (trap words in the .88-.95 band become playable; fragile/low-hp never relaxes)
        local shieldUp = State.myHDragon and State.myShieldUp -- v13.82 sleeve trick: shield negates the heart drop a threshold strike causes - spend its window on pressure (fragile caps at 0.92, else 0.88)
        if shieldUp then minP = math.min(minP, fragile and 0.92 or 0.88) end
        if not shieldUp and not fragile and State.lastHeartStrikes and State.strikes and State.lastHeartStrikes > 0 and State.strikes >= State.lastHeartStrikes - 1 then
            minP = math.max(minP, 0.97) -- v13.82: shield down + next strike drops a heart - survival-grade validity even at 2 hearts
        end
        local keep, bestPpool = {}, 0
        for _, e in ipairs(scored) do
            local pw = pValid(e.w)
            if pw > bestPpool then bestPpool = pw end
            local spammy = false -- v13.87: real-vocab spam-floored endings (ak/ez/iz class) bypass the gate at EN-cap validity - ak trap was fully dormant under es (kayak/anorak p=0.70 < 0.95 gate); Name-tier phantoms still excluded, fragile needs shield up
            local nameEz = (Dict.Name and Dict.Name[e.w] and #e.w >= 5 and e.w:sub(-2) == "ez" and Dict.Name[e.w] <= CONFIG.NameRankLimit)   -- v13.99: Hispanic surnames (fernandez/gonzalez/lopez class, Name-tier in the caps list) are real played words, not Name phantoms; ranked words (martinez r=10837) pass via the Rank clause - both were gate-blocked at the es 0.70 cap before
            if pw >= 0.70 and (not fragile or shieldUp) and ((not (Dict.Name and Dict.Name[e.w])) or nameEz) and ((Dict.Enable and Dict.Enable[e.w]) or Good[e.w] or (Dict.LocSet and Dict.LocSet[e.w]) or (Dict.Rank and Dict.Rank[e.w] and Dict.Rank[e.w] <= CONFIG.FallbackRank) or nameEz) then
                local S = CONFIG.Spam
                if S and S.Manual then spammy = ((S.Manual[e.w:sub(-2)] or 0) >= 0.6) or ((S.Manual[e.w:sub(-3)] or 0) >= 0.6) end
            end
            if pw >= minP or spammy then keep[#keep + 1] = e end
        end
        if #keep > 0 then
            scored = keep
        elseif bestPpool > 0 then
            local band = {}
            for _, e in ipairs(scored) do
                if pValid(e.w) >= bestPpool - 0.05 then band[#band + 1] = e end
            end
            if #band > 0 then scored = band end   -- v13.68: gate-empty fallback to the validity band (was fully unfiltered: sesquicentenary-class EN words won garbage pools under es after safer words were Bad-blocked)
        end
    end

    -- v9.1: foreign words compete in the same score. They carry the unranked rank cost and a validity cost from the
    -- observed accept rate, so they win only when their ending is clearly harder than the best English choice.
    if trap and not scarce and not o.safe and not o.careful and foreignAllowed()
        and not fragile and (not gated or foreignP() >= gate.MinValid) and ((o.exec or 0) == 0 or foreignP() >= CONFIG.Execution.MinValid) then
        local fp, added = foreignP(), 0
        for _, w in ipairs(Dict.ForeignEnds) do
            local len = #w
            if w:sub(1, plen) == prefix and w:find("^[a-z]+$") and len > plen and len >= CONFIG.MinWordLen and len <= maxLen -- v13.73: untypeable-char guard
                and len - plen <= maxRem and not Used[w] and not Bad[w] then
                local s = -o.rankWeight * math.log(CONFIG.RankLimit * 2)
                s += CONFIG.HardWeight * o.trap * expectedDifficulty(w)
                s += validW * math.log(fp) + CONFIG.Foreign.Bonus
                local zb = pressureBonus(w, fp)
                s += zb
                s -= o.lenPenalty * math.max(0, len - o.lenSoft)
                s += math.random() * o.noise
                scored[#scored + 1] = {w = w, s = s, foreign = true, z = zb}
                added += 1
            end
        end
        if added > 0 then table.sort(scored, function(a, b) return a.s > b.s end) end
    end

    -- Duplicate: when it should fire, the opponent gets the WHOLE word as the prefix, so the ending stops mattering.
    -- Words that qualify and leave few continuations are the deadliest; non-qualifying words are pushed down.
    if o.hydraP > 0 and kind == "trusted" and not o.safe then
        for k = 1, math.min(#scored, CONFIG.Hydra.TopN) do
            local e = scored[k]
            local ci = continuationInfo(e.w)
            local fp = HydraTrig.fireP(ci, e.w)   -- v12.6: probability that Duplicate really fires on this word; v13.89: opponent-locale aware
            if fp > 0.05 then
                local ending = trap and expectedDifficulty(e.w) or 0
                -- when it fires the ending is not the prompt (no Z bonus); when it does not, the normal ending score above stands
                local gain = CONFIG.HardWeight * o.trap * tm * (hydraDifficulty(ci, e.w) - ending) + CONFIG.Hydra.EligibleBonus - (e.z or 0)
                if HydraTrig.safePrefix(e.w) then gain += CONFIG.Hydra.SafeBonus end   -- v13.88: cross-locale-safe Duplicate words (fires in any opponent locale + forces a long continuation)
                if HydraTrig.isInflected(e.w) then gain += CONFIG.Hydra.InflectedBonus end   -- v13.89b: already-inflected play denies the copycat reply (expansions, not expansion)
                e.s += o.hydraP * (fp * gain - (1 - fp) * CONFIG.Hydra.IneligiblePenalty)
                e.hydra, e.hydraFP = ci, fp
            else
                e.s -= o.hydraP * CONFIG.Hydra.IneligiblePenalty
            end
        end
        table.sort(scored, function(a, b) return a.s > b.s end)
    end

    -- v12.7: TZ spam (CONFIG.TzSpam). Eligible proven words go to the top; Duplicate keeps priority only when it is nearly certain to fire.
    local TZ, tzPick = CONFIG.TzSpam, nil
    if TZ.Enabled and kind == "trusted" and not o.safe then
        local top = scored[1]
        local yield = top and top.hydraFP and top.hydraFP >= TZ.YieldToHydraFP and not TZ:ends(top.w)
        if not yield then
            for _, e in ipairs(scored) do
                if not e.foreign and not fragile and TZ:ends(e.w) and (pValid(e.w) >= TZ.MinValid or (pValid(e.w) >= (TZ.LocaleCapMinValid or 0.70) and Dict.Rank and Dict.Rank[e.w] and Dict.Rank[e.w] <= CONFIG.FallbackRank and ((Dict.Enable and Dict.Enable[e.w]) or Good[e.w] or (Dict.LocSet and Dict.LocSet[e.w])))) and (not tzPick or e.s > tzPick.s) then tzPick = e end   -- v14.01: cap-band tz forcing ALSO requires a common-word rank <=FallbackRank (bortz autopsy: obscure Enable tz word forced and rejected - kilohertz r=74776 still qualifies); v13.99: es/pt 0.70-cap Enable/Good/LocSet tz words qualify; never forced on the last heart
            end
            if tzPick then
                tzPick.s += TZ.Bonus
                table.sort(scored, function(a, b) return a.s > b.s end)
            end
        end
    end

    -- v14.00: NC trap (CONFIG.NcTrap). Eligible -nc words (zinc/sync/franc class) get hard priority like tzPick; eligibility mirrors the gate spammy class so a doubtful -nc fragment never forces. Never in safe/careful play, never on the last heart.
    local NT, ncPick = CONFIG.NcTrap, nil
    if NT and NT.Enabled and kind == "trusted" and not o.safe and not o.careful and not fragile then
        for _, e in ipairs(scored) do
            if not e.foreign and e.w:sub(-2) == "nc" and (pValid(e.w) >= 0.95 or (pValid(e.w) >= 0.70 and Dict.Rank and Dict.Rank[e.w] and Dict.Rank[e.w] <= CONFIG.FallbackRank and ((Dict.Enable and Dict.Enable[e.w]) or Good[e.w] or (Dict.LocSet and Dict.LocSet[e.w])))) and (not ncPick or e.s > ncPick.s) then ncPick = e end   -- v14.01: same common-rank requirement as tz cap-band (sync r=7725 / franc r=9458 still qualify)
        end
        if ncPick then
            ncPick.s += NT.Bonus
            table.sort(scored, function(a, b) return a.s > b.s end)
        end
    end

    local idx = 1
    if (trap or o.hydraP > 0) and not scarce then
        local roll = math.random()
        idx = (roll < o.pick[1] and 1) or (roll < o.pick[2] and 2) or 3
    end
    if trap and not scarce and CONFIG.ZPressure.Enabled and CONFIG.ZPressure.AlwaysTop and (scored[1].z or 0) > 0 then idx = 1 end
    if trap and (o.exec or 0) >= 2 then idx = 1 end
    if tzPick or ncPick then idx = 1 end   -- v14.00: NC trap forces top pick like tz
    local chosen = scored[math.min(idx, #scored)]
    State.lastHydra, State.lastHydraP = chosen.hydra, chosen.hydraFP
    State.lastForeign = chosen.foreign and chosen.w or nil
    if chosen.foreign then State.lastPool = "foreign" end
    return chosen.w
end

-- Picks a word for the phase; the length cap widens in steps only when nothing fits.
local function choosePrefixWord(prefix, budget, phase, safe, rare, careful)
    local o = {
        trap = phase.trap, rankWeight = phase.rankWeight, lenSoft = phase.lenSoft, lenPenalty = phase.lenPenalty,
        noise = phase.noise, pick = phase.pick, hydraP = safe and 0 or hydraProbability(),
        safe = safe, rare = rare, careful = careful, allowShort = false, exec = (safe and 0) or State.execLevel or 0,
    }
    local base = math.max(phase.maxLen, #prefix + 2)
    for widen = 0, 14, 2 do
        o.maxLen = math.min(CONFIG.MaxWordLen, base + widen)
        local w = pickWord(prefix, budget, o)
        if w then return w end
        if o.maxLen >= CONFIG.MaxWordLen then break end
    end
    o.allowShort, o.maxLen, o.ignoreRem = true, CONFIG.MaxWordLen, true -- v13.71: last pass ignores budget maxRem (ixo-class rem3+ words under time pressure)
    return pickWord(prefix, budget, o)
end

-- Dry run for checking the choice logic without typing anything.
local function dryPick(prefix, turn, hydraReady, careful, exec)
    if not Dict.Ready then return nil, "dictionary not ready" end
    prefix = prefix:lower()
    local savedTurns, savedFire, savedPrompt = State.matchTurns, Hydra.lastFireTurn, State.currentPrompt
    State.matchTurns = turn or 1
    State.currentPrompt = prefix
    Hydra.lastFireTurn = (hydraReady == false) and State.matchTurns or nil
    refreshUsedTally()
    ContCache = {}
    State.spamCache = {}   -- v14.01: dry-run spamBonus memo reset (prompt/context differ from live play)
    local phase = phaseFor(State.matchTurns)
    local rare = isRarePrompt(prefix)
    local savedExec = State.execLevel
    State.execLevel = exec or 0
    local w = choosePrefixWord(prefix, 10, phase, false, rare, careful)
    State.execLevel = savedExec
    local ci = w and continuationInfo(w) or nil
    State.matchTurns, Hydra.lastFireTurn, State.currentPrompt = savedTurns, savedFire, savedPrompt
    return w, ci, phase.name, rare
end

------------------------------------------------------------------ game state readers
local function findKeysFrame()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if not pg then return nil end
    for _, gui in ipairs(pg:GetChildren()) do
        if gui:IsA("ScreenGui") then
            local top = gui:FindFirstChild("TopBar")
            local input = top and top:FindFirstChild("AnswerInput")
            local keys = input and input:FindFirstChild("Keys")
            if keys then return keys end
        end
    end
    return nil
end

local function readTyped()
    local tb = Dict.findAnswerTextBox and Dict.findAnswerTextBox()
    if tb then
        local t = tb.Text
        if type(t) == "string" then return t:upper() end
    end
    local keys = findKeysFrame()
    if not keys then return nil end
    local parts, any = {}, false
    for _, c in ipairs(keys:GetChildren()) do
        if c:IsA("GuiObject") then
            local idx = tonumber(c.Name)
            local inner = c:FindFirstChild("Inner")
            local label = inner and inner:FindFirstChild("TextLabel")
            if idx and label then
                parts[idx] = label.Text
                any = true
            end
        end
    end
    if not any then return nil end
    local maxIdx = 0
    for k in pairs(parts) do if k > maxIdx then maxIdx = k end end
    local out = {}
    for k = 1, maxIdx do out[k] = parts[k] or "" end
    return table.concat(out)
end

-- v13.27: Keys-display read (spectator view of the current player's typed word; the TextBox only mirrors MY typing)
function Dict.readKeysDisplay()
    local keys = findKeysFrame()
    if not keys then return nil end
    local parts, any = {}, false
    for _, c in ipairs(keys:GetChildren()) do
        if c:IsA("GuiObject") then
            local idx = tonumber(c.Name)
            local inner = c:FindFirstChild("Inner")
            local label = inner and inner:FindFirstChild("TextLabel")
            if idx and label then
                parts[idx] = label.Text
                any = true
            end
        end
    end
    if not any then return nil end
    local maxIdx = 0
    for k in pairs(parts) do if k > maxIdx then maxIdx = k end end
    local out = {}
    for k = 1, maxIdx do out[k] = parts[k] or "" end
    return table.concat(out)
end

local function alive(sid)
    return State.session == sid and CONFIG.Enabled and not destroyed
        and LocalPlayer:GetAttribute("IsTurn") == true
end

------------------------------------------------------------------ v9: live prompt sync and last resort
local function lettersKey(s)
    local t = {}
    for c in s:gmatch(".") do t[#t + 1] = c end
    table.sort(t)
    return table.concat(t)
end

-- A pet ability can rewrite the prompt after the round announced it: Extend appends one letter, Glitch scrambles the letters.
local function explainedShift(announced, live)
    if #live == #announced + 1 and live:sub(1, #announced) == announced then return "extended" end
    if #live == #announced and #live >= 2 and live ~= announced and lettersKey(live) == lettersKey(announced) then return "scrambled" end
    return nil
end

local function readLivePrefix()
    local shown = readTyped()
    if type(shown) == "string" and shown:find("^%a+$") and #shown <= 8 then return shown:lower() end
    return nil
end

-- Waits for the round's own redraw to finish, then trusts the answer box only when two reads agree and the change
-- is one an ability can cause. A stale box (the previous player's word) never passes explainedShift.
local function settlePrefix(sid, announced)
    if not CONFIG.PrefixSync then return announced end
    local t0 = os.clock()
    while alive(sid) and os.clock() - t0 < CONFIG.PrefixSettle do task.wait(0.04) end
    if not alive(sid) then return announced end
    local a = readLivePrefix()
    task.wait(0.06)
    local b = readLivePrefix()
    local why = a and a == b and explainedShift(announced, a)
    if why then
        Stats.shifted += 1
        log("answer box shows %s (%s) but the round announced %s, playing the box", a, why, announced)
        return a
    end
    return announced
end

-- v11: rescue ladder (see CONFIG.Rescue). NS: the server has accepted only "nsa" and rejected ten others, so once "nsa" is used
-- nothing is left. Order: words the server accepted earlier that no list holds, then the most frequent raw tokens of the
-- frequency file. A failed guess becomes Bad and Used, so the next call returns the next candidate.
local RescueFreq

-- v12.9 rescue helpers. Methods on Dict because this chunk is near the 200 local limit.
-- Step 2: best unused word of the loaded lists for this prompt, ignoring phase length caps, MinWordLen and the budget cap
-- (the budget only prefers words that can be typed in time). Highest validity wins, shortest breaks ties.
function Dict.fbRelaxed(prefix, budget)
    local sorted = Dict.Sorted
    if not sorted then return nil end
    local plen = #prefix
    local maxRem = math.max(3, math.floor((math.max(budget or 6, 1) - 0.6) / (CONFIG.KeyDelayMean * 1.2)))
    local best, bestP, bestRem, short, shortRem, n = nil, 0, 0, nil, 0, 0
    local i, total = lowerBound(prefix), #sorted
    while i <= total do
        local w = sorted[i]
        if w:sub(1, plen) ~= prefix then break end
        local rem = #w - plen
        if rem >= 1 and not Used[w] and not Bad[w] then
            n += 1
            if not short or rem < shortRem then short, shortRem = w, rem end
            if rem <= maxRem and not (State.lilyAvoid and #w >= CONFIG.Lily.MinLen) then   -- v13.98: full-HP Lily - rescue does not stack wasted leaves either (shortest-word fallback below still answers)
                local p = pValid(w)
                if not best or p > bestP + 1e-9 or (p > bestP - 1e-9 and rem < bestRem) then
                    best, bestP, bestRem = w, p, rem
                end
            end
        end
        i += 1
    end
    if best then return best, bestP, n end
    if short then return short, pValid(short), n end
    return nil
end

-- Step 3 data: SOWPODS kept as one raw string plus first/last byte offsets per 1 and 2 letter prefix (no word table, a few KB of index).
function Dict.fbLoad()
    local cfg = CONFIG.Rescue.Sowpods
    if not (cfg and cfg.Enabled) then return 0, "off" end
    local ok, raw = pcall(readfile, FILES.Sowpods.Path)
    if not ok or type(raw) ~= "string" or #raw < FILES.Sowpods.MinSize then return 0, "file missing or too small" end
    local i1, i2, n, p1, p2 = {}, {}, 0, nil, nil
    for pos, w in raw:gmatch("()(%a+)") do
        n += 1
        local c1, c2 = w:sub(1, 1):lower(), w:sub(1, 2):lower()
        if c1 ~= p1 then
            if i1[c1] then return 0, "file is not sorted" end
            if p1 then i1[p1].e = pos - 1 end
            i1[c1] = {s = pos, e = #raw}
            p1 = c1
        end
        if c2 ~= p2 then
            if i2[c2] then return 0, "file is not sorted" end
            if p2 then i2[p2].e = pos - 1 end
            i2[c2] = {s = pos, e = #raw}
            p2 = c2
        end
        if n % 40000 == 0 then task.wait() end
    end
    Dict.Fb = {raw = raw, i1 = i1, i2 = i2, n = n}
    return n, "ok"
end

-- Step 3: unused SOWPODS word that no loaded list has. Shortest first (fewest keys). Server acceptance is unproven.
function Dict.fbSowpods(prefix, budget)
    local fb = Dict.Fb
    if not fb or prefix == "" then return nil end
    local b = (#prefix >= 2 and fb.i2[prefix:sub(1, 2)]) or fb.i1[prefix:sub(1, 1)]
    if not b then return nil end
    local plen = #prefix
    local minLen = math.max(CONFIG.Rescue.Sowpods.MinLen, plen + 1)
    local maxRem = math.max(3, math.floor((math.max(budget or 6, 1) - 0.6) / (CONFIG.KeyDelayMean * 1.2)))
    local valid = Dict.Valid
    local best, bestRem, short, shortRem, n = nil, 0, nil, 0, 0
    for w in fb.raw:sub(b.s, b.e):lower():gmatch("%a+") do
        local rem = #w - plen
        if rem >= 1 and #w >= minLen and #w <= 18 and w:sub(1, plen) == prefix
            and not (valid and valid[w]) and not Used[w] and not Bad[w] then
            n += 1
            if not short or rem < shortRem then short, shortRem = w, rem end
            if rem <= maxRem and (not best or rem < bestRem) then best, bestRem = w, rem end
        end
    end
    return best or short, n
end
local function aliveWords(prefix) return remainingFor(prefix) end

local function rescueWord(prefix, budget)
    local plen = #prefix
    local best
    for w in pairs(Good) do
        if #w > plen and w:sub(1, plen) == prefix and not Used[w] and not Bad[w] then
            if not best or #w < #best then best = w end
        end
    end
    if best then return best, "accepted by the server earlier" end
    local rl = CONFIG.Rescue.Relaxed
    if Dict.Ready and rl and rl.Enabled then
        local rw, rp, rn = Dict.fbRelaxed(prefix, budget)
        if rw and rp >= rl.MinP then return rw, string.format("relaxed list search, p=%.2f, %d candidate(s)", rp, rn) end
        local sw, sn = Dict.fbSowpods(prefix, budget)
        if sw then return sw, string.format("SOWPODS only, never tried on the server, %d candidate(s)", sn) end
        if rw then return rw, string.format("relaxed list search, low p=%.2f, %d candidate(s)", rp, rn) end
    end
    if not RescueFreq then
        local ok, txt = pcall(readfile, FILES.Freq.Path)
        if not ok or type(txt) ~= "string" then return nil end
        RescueFreq = txt
    end
    local pat = "\n" .. prefix .. "([a-z]*)\t"
    local pos, tries = 1, 0
    while tries < 600 do
        local s, e, rest = RescueFreq:find(pat, pos)
        if not s then break end
        tries += 1
        local w = prefix .. rest
        if #w >= math.max(CONFIG.LastResortMinLen, plen + 1) and not Used[w] and not Bad[w] then
            return w, "frequency token, in no word list"
        end
        pos = e
    end
    return nil
end

-- No word list has a word for this prompt. Take the most frequent raw token of the frequency file that starts with it.
-- Almost never accepted by the server; a timeout costs the same strike, so one guess is free.
local function lastResortWord(prefix)
    local ok, txt = pcall(readfile, FILES.Freq.Path)
    if not ok or type(txt) ~= "string" then return nil end
    local pat = "\n" .. prefix .. "([a-z]*)\t"
    local pos, tries = 1, 0
    while tries < 400 do
        local s, e, rest = txt:find(pat, pos)
        if not s then break end
        tries += 1
        local w = prefix .. rest
        if #w >= math.max(CONFIG.LastResortMinLen, #prefix + 1) and not Used[w] and not Bad[w] then return w end
        pos = e
    end
    return nil
end


------------------------------------------------------------------ input (through the game's own handlers)
-- v10: tryKeystroke is a Blocking game event. It updates the local answer box and then yields on a RemoteFunction round trip
-- (remoteFire("keyStroke") is InvokeServer). Waiting for that return tied every key to the server's latency: once the round trip
-- is longer than the planned key delay the pause drops to its 0.03 s floor and the pace becomes a flat round trip + 0.03 s,
-- slow and perfectly even. The call now runs in its own thread: the local part still happens at once and in order, and the
-- planned human pace no longer depends on the server.
local function press(key)
    local gen = Net.gen
    Net.inflight += 1
    Net.keys += 1
    Net.stamps[#Net.stamps + 1] = os.clock()
    task.spawn(function()
        local t0 = os.clock()
        local ok, err = pcall(event.fire, "tryKeystroke", key)
        local dt = os.clock() - t0
        if Net.gen == gen then Net.inflight = math.max(0, Net.inflight - 1) end
        if ok then
            if dt > 0.005 then Net.rtt = Net.rtt and (Net.rtt * 0.8 + dt * 0.2) or dt end
        else
            Net.errors += 1
            log("keystroke error: %s", tostring(err))
        end
    end)
    return 0
end

local function logKeyTiming(word)
    local st = Net.stamps
    Net.stamps = {}
    local n = #st
    if n < 2 then return end
    local sum, sq, mn = 0, 0, math.huge
    for i = 2, n do
        local g = st[i] - st[i - 1]
        sum += g
        sq += g * g
        if g < mn then mn = g end
    end
    local m = sum / (n - 1)
    local sd = math.sqrt(math.max(0, sq / (n - 1) - m * m))
    log("typing %s: %d keys, gap mean %.0f ms sd %.0f ms min %.0f ms, server round trip %.0f ms, mode %s",
        word, n, m * 1000, sd * 1000, mn * 1000, (Net.rtt or 0) * 1000, tostring(workspace:GetAttribute("Mode")))
end

--[[TIMING_BEGIN]]
-- Keystroke timing model: alternating hands and common letter pairs are quicker, repeated letters slower,
-- and the overall tempo drifts slowly through a word instead of jittering key by key.
local LEFT_HAND = "qwertasdfgzxcvb"
local COMMON_PAIRS = {}
for pair in ("th he in er an re on at en nd ti es or te of ed is it al ar st to nt ng se ha as ou io le ve co me de hi ri ro ic ne ea ra ce li ch ll be ma si om ur"):gmatch("%a+") do
    COMMON_PAIRS[pair] = true
end

local function keyFactor(prev, ch)
    if not prev then return 1.3 end
    local f
    if prev == ch then
        f = 1.25
    elseif (LEFT_HAND:find(prev, 1, true) ~= nil) ~= (LEFT_HAND:find(ch, 1, true) ~= nil) then
        f = 0.92
    else
        f = 1.08
    end
    if COMMON_PAIRS[prev .. ch] then f *= 0.92 end
    return f
end

local function nextTempo(t, lo)
    return clamp(t * 0.78 + 0.22 * lognormal(1, 0.6), lo or 0.75, 1.6)
end

-- v12.1: a value under the floor is reflected back above it instead of clamped, so gaps never pile up on one exact number
local function humanGap(x, lo)
    if x < lo then x = lo + (lo - x) * 0.5 + rand(0, 0.015) end
    return clamp(x, lo, CONFIG.KeyDelayMax)
end

local function keyDelay(mean, tempo, prev, ch, minScale)
    return humanGap(lognormal(mean * tempo * keyFactor(prev, ch), CONFIG.KeyDelaySigma),
        CONFIG.KeyDelayMin * (minScale or 1))
end
--[[TIMING_END]]

-- Decide where this word gets mistakes. Kinds:
--   neighbor: wrong key next to the right one, noticed, backspace
--   double:   letter pressed twice, noticed, backspace
--   swap:     next letter typed first, two backspaces, retype in order
--   late:     wrong key, one more letter typed, then noticed: two backspaces and retype
--   burst:    two or three wrong keys in a row, noticed, all of them erased and retyped
local function planTypos(letters)
    local n = #letters
    local plan = {}
    if n < 3 or math.random() > CONFIG.WordTypoChance then return plan end
    local want = 1
    if n >= 6 and math.random() < CONFIG.SecondTypoChance then
        want = 2
        if n >= 9 and math.random() < CONFIG.ThirdTypoChance then want = 3 end
    end
    local tries = 0
    while want > 0 and tries < 16 do
        tries += 1
        local i = math.random(1, n)
        local clear = true
        for d = -3, 3 do if plan[i + d] then clear = false end end
        if clear then
            local r = math.random()
            local kind
            if r < CONFIG.BurstShare then
                kind = "burst"
            else
                local q = (r - CONFIG.BurstShare) / (1 - CONFIG.BurstShare)
                kind = (q < 0.45 and "neighbor") or (q < 0.60 and "double") or (q < 0.80 and "swap") or "late"
            end
            local ch = letters:sub(i, i)
            if kind == "burst" and n - i + 1 < 2 then kind = "neighbor" end
            if (kind == "swap" or kind == "late") and i >= n then kind = "neighbor" end
            if kind == "swap" and ch == letters:sub(i + 1, i + 1) then kind = "neighbor" end
            if kind == "neighbor" and not KEY_NEIGHBORS[ch] then kind = "double" end
            plan[i] = kind
            want -= 1
        end
    end
    return plan
end

local function typeLetters(sid, letters, deadline, noTypo, speedScale)
    local n = #letters
    local base = CONFIG.KeyDelayMean * clamp(lognormal(1, CONFIG.WordSpeedSigma), n >= 10 and 0.90 or 0.75, n >= 10 and 1.25 or 1.3) * (speedScale or 1)   -- v13.30: long words keep a sane whole-word speed factor (no 0.75x sustained bursts)
    local plan = noTypo and {} or planTypos(letters)
    local prev, lastSpent, tempo = nil, 0, 1

    local function pause(seconds) task.wait(math.max(0.05, seconds)) end
    local function tap(key)
        if not alive(sid) then return false end
        lastSpent = press(key)
        return true
    end
    local function gap()
        pause(humanGap(lognormal(base, CONFIG.KeyDelaySigma), CONFIG.KeyDelayMin) - lastSpent)
        return alive(sid)
    end
    local function notice(extra)
        pause(rand(CONFIG.TypoNoticeMin, CONFIG.TypoNoticeMax) + (extra or 0))
        return alive(sid)
    end

    local i = 1
    while i <= n do
        if not alive(sid) then return false end
        if not Dict.waitNotChatting(sid, deadline) then return false end   -- v13.16: pause while user is chatting; resume same word after
        local ch = letters:sub(i, i)
        local remaining = n - i + 1
        local timeLeft = deadline - os.clock() - SUBMIT_RESERVE
        local mean, hurry = base, false
        if timeLeft < remaining * mean * 1.15 then
            -- v13.30: long words keep a sane floor even in hurry mode (previously collapsed toward ~50ms gaps = 200+ WPM bursts)
            local floorMean = math.max(CONFIG.KeyDelayMin, CONFIG.KeyDelayMean * 0.85)   -- v13.67: uniform hurry floor (was 0.78-mean for long / 0.85-min for short, letting short words burst toward ~50ms gaps)
            mean = math.max(floorMean, timeLeft / (remaining * 1.15))
            hurry = true
        end
        tempo = nextTempo(tempo, n >= 10 and 0.88 or 0.75)
        local delay = keyDelay(mean, tempo, prev, ch, hurry and (n >= 10 and 1 or 0.9) or 1)   -- v13.67: hurry factor 0.78->0.9 for short words (less burst compression)
        -- repeated-letter slowdown now lives in keyFactor
        if not hurry and math.random() < CONFIG.HesitationChance then
            delay += rand(CONFIG.HesitationMin, CONFIG.HesitationMax)
        end

        local kind = plan[i]
        if kind and (hurry or timeLeft < remaining * base + (kind == "burst" and 4.5 or 3.0)) then kind = nil end

        pause(delay - lastSpent)
        if not alive(sid) then return false end
        lastSpent = 0

        if kind then Stats.typos += 1 end
        local nx = letters:sub(i + 1, i + 1)
        if kind == "neighbor" then
            if not tap((neighbor(ch) or ch):upper()) or not notice() then return false end
            if not tap(-1) or not gap() then return false end
            if not tap(ch:upper()) then return false end
        elseif kind == "double" then
            if not tap(ch:upper()) or not gap() then return false end
            if not tap(ch:upper()) or not notice() then return false end
            if not tap(-1) then return false end
        elseif kind == "swap" then
            if not tap(nx:upper()) or not gap() then return false end
            if not tap(ch:upper()) or not notice(0.1) then return false end
            if not tap(-1) or not gap() then return false end
            if not tap(-1) or not gap() then return false end
            if not tap(ch:upper()) or not gap() then return false end
            if not tap(nx:upper()) then return false end
            i += 1
        elseif kind == "late" then
            if not tap((neighbor(ch) or ch):upper()) or not gap() then return false end
            if not tap(nx:upper()) or not notice(0.15) then return false end
            if not tap(-1) or not gap() then return false end
            if not tap(-1) or not gap() then return false end
            if not tap(ch:upper()) or not gap() then return false end
            if not tap(nx:upper()) then return false end
            i += 1
        elseif kind == "burst" then
            local k = math.min(math.random(2, math.max(2, CONFIG.BurstMax)), remaining)
            for j = 0, k - 1 do
                local c = letters:sub(i + j, i + j)
                if not tap((neighbor(c) or c):upper()) then return false end
                if j < k - 1 and not gap() then return false end
            end
            if not notice(0.1) then return false end
            for j = 1, k do
                if not tap(-1) then return false end
                if j < k and not gap() then return false end
            end
            if not gap() then return false end
            for j = 0, k - 1 do
                if not tap(letters:sub(i + j, i + j):upper()) then return false end
                if j < k - 1 and not gap() then return false end
            end
            ch = letters:sub(i + k - 1, i + k - 1)
            i += k - 1
        else
            if not tap(ch:upper()) then return false end
        end
        prev = ch
        i += 1
    end
    return true
end

local function backspaceTo(sid, targetLen)
    -- v13.7: verify passes - the display pops keys out over ~0.15s each, so a single read can miscount mid-animation and leave remnants for the retry to type onto (the sesqui retry typed 17 keys for a 6-letter word). Re-read and top up until the box really has targetLen letters; extra backspaces on an empty box are harmless.
    for _pass = 1, 3 do
        if not alive(sid) then return false end
        local shown = readTyped()
        local shownLen = shown and #shown or (State.pending and State.pending.word and #State.pending.word or targetLen)
        local count = shownLen - targetLen
        if count <= 0 then return true end
        for _ = 1, count do
            if not alive(sid) then return false end
            if not Dict.waitNotChatting(sid) then return false end   -- v13.16
            press(-1)
            task.wait(rand(0.07, 0.16))
        end
        task.wait(0.20)
    end
    return true
end

local function waitResult(sid, timeout)
    local t0 = os.clock()
    while os.clock() - t0 < timeout do
        local p = State.pending
        if p and p.result then return p.result end
        if not alive(sid) then return "ended" end
        task.wait(0.05)
    end
    return "timeout"
end

------------------------------------------------------------------ v12: Lily heal mode
-- Lily pet, ability "Bud" (ReplicatedStorage.Data.Config.abilityCollection.lily): a correct word of 10+ letters grows a leaf,
-- a strike removes one, and at 5 leaves "Bloom" heals 1 HP. Bloom does nothing when HP is already at MaxHP, so Lily can never lift
-- me above my maximum (2 hearts; only BlueCat's ExtraLife raises its owner's MaxHP to 3). 10+ letter words only help while I am hurt.
-- A pet that negates or disables another pet's ability (CONFIG.Lily.Negators) on an occupied seat switches the mode off.
-- Seats: MatchPets/<seat>/<slot>/Pet has the attribute PetId, and its PetAnchorWeld.Part0 is Chairs/<seat>. My seat is the chair my
-- character stands at.
local LilyConns = {}
local LilyApi = {}

local function lilyMaxHp() return Me.max or CONFIG.Lily.DefaultMaxHP end
local function lilyHurt() return Me.hp ~= nil and Me.hp < lilyMaxHp() end

local function lilyReset()
    Me.hp, Me.max = nil, nil
    Lily.lastKey = nil
end

local function chairPositions(tableModel)
    local out = {}
    local chairs = tableModel and tableModel:FindFirstChild("Chairs")
    if not chairs then return out end
    for _, c in ipairs(chairs:GetChildren()) do
        if c:IsA("BasePart") then out[#out + 1] = {name = c.Name, pos = c.Position} end
    end
    return out
end

-- Pure. The chair a position sits on, or nil when none is close enough or two are about equally close.
local function seatFromDistances(chairs, pos, radius)
    local best, bestD, secondD
    for _, c in ipairs(chairs) do
        local d = (c.pos - pos).Magnitude
        if not bestD or d < bestD then
            secondD = bestD
            best, bestD = c.name, d
        elseif not secondD or d < secondD then
            secondD = d
        end
    end
    if not best or bestD > radius then return nil end
    if secondD and secondD - bestD < radius * 0.5 then return nil end
    return best
end

local function playerRootPos(p)
    local ch = p.Character
    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
    return hrp and hrp.Position or nil
end

-- {[seatName] = {PetId, ...}}
local function readSeatPets(tableModel)
    local out = {}
    local folder = tableModel and tableModel:FindFirstChild("MatchPets")
    if not folder then return out end
    for _, seat in ipairs(folder:GetChildren()) do
        local ids = {}
        for _, slot in ipairs(seat:GetChildren()) do
            local pet = slot:FindFirstChild("Pet")
            local id = pet and pet:GetAttribute("PetId")
            if type(id) == "string" then ids[#ids + 1] = id end
        end
        out[seat.Name] = ids
    end
    return out
end

-- Pure. occupied: {[seat] = true} of seats that hold a player, or nil when that is unknown (then every seat counts).
local function lilyDecision(pets, mySeat, occupied, negators, hurt, mode)
    if not mySeat then return false, "my seat is unknown", false end
    local hasLily = false
    for _, id in ipairs(pets[mySeat] or {}) do
        if id == "Lily" then hasLily = true; break end
    end
    if not hasLily then return false, "no Lily equipped", false end
    for seat, ids in pairs(pets) do
        if seat ~= mySeat and (occupied == nil or occupied[seat]) then
            for _, id in ipairs(ids) do
                if negators[id] then return false, string.format("%s on seat %s can negate Lily", id, seat), false end
            end
        end
    end
    if mode ~= "always" and not hurt then return false, "full hearts", true end   -- v13.98: 3rd return = Lily equipped and not negated (full-HP avoidance still applies)
    return true, hurt and "hurt, growing leaves for Bloom" or "always mode", true
end

local function lilySnapshot()
    local tid = LocalPlayer:GetAttribute("InGame")
    if tid == nil then return nil, "not in a match" end
    local meta = workspace:FindFirstChild("Meta")
    local tables = meta and meta:FindFirstChild("Tables")
    local tableModel = tables and tables:FindFirstChild(tostring(tid))
    if not tableModel then return nil, "table model missing" end
    local chairs = chairPositions(tableModel)
    local radius = CONFIG.Lily.SeatRadius
    local myPos = playerRootPos(LocalPlayer)
    local mySeat = myPos and seatFromDistances(chairs, myPos, radius) or nil
    -- Seats that hold a player. One player who cannot be placed makes the answer unknown, which keeps every seat in play.
    local occupied, unknown = {}, false
    for _, p in ipairs(Players:GetPlayers()) do
        if p:GetAttribute("InGame") == tid then
            local pos = playerRootPos(p)
            local seat = pos and seatFromDistances(chairs, pos, radius) or nil
            if seat then occupied[seat] = true else unknown = true end
        end
    end
    return {tid = tid, mySeat = mySeat, pets = readSeatPets(tableModel), occupied = (not unknown) and occupied or nil, tableModel = tableModel}
end

-- Leaf count from the LilyLeaves folder the server parents under the pet model. Only used for the log; nil when unreadable.
local function lilyLeaves(snap)
    if not snap or not snap.mySeat then return nil end
    local folder = snap.tableModel:FindFirstChild("MatchPets")
    local seat = folder and folder:FindFirstChild(snap.mySeat)
    if not seat then return nil end
    for _, slot in ipairs(seat:GetChildren()) do
        local pet = slot:FindFirstChild("Pet")
        if pet and pet:GetAttribute("PetId") == "Lily" then
            local leaves = pet:FindFirstChild("LilyLeaves")
            return leaves and #leaves:GetChildren() or 0
        end
    end
    return nil
end

-- True when this turn should play a 10+ letter word. Logs only when the answer or its reason changes.
local function lilyCheck()
    local L = CONFIG.Lily
    local active, reason, snap, equipped = false, "disabled", nil, false
    local prevLeaves, prevHp = State.lilyLeaves, State.lilyPrevHp   -- v14.01: leaf-loss detection for compensation farming (captured before the defaults reset below)
    State.lilyEquipped, State.lilyAvoid, State.lilyLeaves = false, false, nil   -- v13.98 defaults; overwritten below when a snapshot exists
    if L.Enabled then
        local why
        snap, why = lilySnapshot()
        if snap then
            active, reason, equipped = lilyDecision(snap.pets, snap.mySeat, snap.occupied, L.Negators, lilyHurt(), L.Mode)
            State.myPetCount = snap.mySeat and #(snap.pets[snap.mySeat] or {}) or nil
            if snap.mySeat then   -- v13.90d: which pet(s) command Duplicate planning (PetId strings are pet names: Lily/Alien/Hydra)
                local ids = snap.pets[snap.mySeat] or {}
                local hasHydra = false
                for _, id in ipairs(ids) do
                    if id == "Hydra" or id:lower():find("hydra", 1, true) then hasHydra = true; break end
                end
                State.hasHydraPet = hasHydra
                State.myPetIds = table.concat(ids, ",")
            else
                State.hasHydraPet = nil
            end
        else
            reason = why
            State.myPetCount = nil
            State.hasHydraPet = nil
        end
        State.lilyEquipped = equipped or false   -- v13.98: equipped/not-negated regardless of hurt (drives full-HP avoidance)
        State.lilyLeaves = snap and lilyLeaves(snap) or nil
        if prevLeaves ~= nil and State.lilyLeaves ~= nil and State.lilyLeaves < prevLeaves and not (Me.hp ~= nil and prevHp ~= nil and Me.hp > prevHp) then State.lilyCompensateTarget = prevLeaves end   -- v14.01: leaves dropped without an hp gain = a strike took one (Bloom resets also drop leaves but raise hp) - farm it back
        if State.lilyCompensateTarget ~= nil and State.lilyLeaves ~= nil and State.lilyLeaves >= State.lilyCompensateTarget then State.lilyCompensateTarget = nil end
        State.lilyPrevHp = Me.hp
        State.lilyAvoid = State.lilyEquipped and L.AvoidFullHP and L.Mode ~= "always" and not lilyHurt() and (State.lilyLeaves == nil or State.lilyLeaves >= (L.BankLeaves or 4))   -- v14.01: stop stacking only once the bank is full at full hearts (5th leaf = wasted Bloom); below bank, long words are deliberate farming. Unknown leaves keep the old full-HP avoidance
    end
    local key = tostring(active) .. "|" .. reason
    if Lily.lastKey ~= key then
        Lily.lastKey = key
        local leaves = snap and lilyLeaves(snap)
        log("Lily %s: %s (hearts %s/%s, leaves %s)", active and "ON" or "off", reason,
            Me.hp and tostring(Me.hp) or "?", tostring(lilyMaxHp()), leaves and tostring(leaves) or "?")
    end
    Lily.active, Lily.reason = active, reason
    local hkey = tostring(State.hasHydraPet) .. "|" .. tostring(State.myPetIds)   -- v13.90d: log Duplicate-planning state when it changes (verifies the Hydra PetId string live)
    if Lily.hydraKey ~= hkey then
        Lily.hydraKey = hkey
        log("Duplicate planning %s (my pets: %s)", State.hasHydraPet and "ON" or "off", State.myPetIds or "?")
    end
    return active
end

-- Seconds a word with `rem` letters left to type is expected to take, typo allowance included. Uncalibrated.
local function lilyTypingSeconds(rem)
    return rem * CONFIG.KeyDelayMean * 1.25 + CONFIG.ThinkMax + CONFIG.ThinkPerLetter * rem + CONFIG.SubmitMax + 0.8
end

-- Best 10+ letter word for the prefix, or nil when none passes every gate (then normal play takes over).
local function pickLilyWord(prefix, budget, minP, frac)   -- v13.98: optional relaxed gates for the desperate rescue
    local L = CONFIG.Lily
    local sorted, plen = Dict.Sorted, #prefix
    local maxLen = math.min(L.MaxLen, CONFIG.MaxWordLen)
    local minLen = math.max(L.MinLen, plen + 1)
    local usable = budget * (frac or L.BudgetFraction)
    State.lastHydra, State.lastForeign, State.lastPool = nil, nil, "lily"
    local best, bestScore, pool = nil, nil, 0
    local trapW, lenPen = L.TrapWeight, L.LenPenalty -- v13.85 sleeve trick: last heart -> pure heal mode (no trap value, shortest safe 10+ wins)
    if Me.hp ~= nil and Me.hp <= 1 then trapW, lenPen = 0, 0.5 end
    local i, total = lowerBound(prefix), #sorted
    while i <= total do
        local w = sorted[i]
        if w:sub(1, plen) ~= prefix then break end
        local len = #w
        if len >= minLen and len <= maxLen and not Used[w] and not Bad[w]
            and lilyTypingSeconds(len) <= usable and not w:find("[^a-z]") then
            local p = pValid(w)
            if p >= (minP or L.MinValid) and (minP == nil or Good[w] or (Dict.Enable and Dict.Enable[w]) or (Dict.LocSet and Dict.LocSet[w])) then   -- v14.01: relaxed picks require real-vocab class (see DesperateMinValid note)
                pool += 1
                local r = Dict.Rank[w] or CONFIG.RankLimit * 2
                local s = L.ValidityWeight * math.log(p) - L.RankWeight * math.log(r) - lenPen * (len - L.MinLen)
                s += trapW * (Dict.victimExpectedDifficulty and Dict.victimExpectedDifficulty(w) or expectedDifficulty(w))   -- v13.90d: trap value vs the victim's inferred locale, same as normal play (was merged-list expectedDifficulty)
                if Good[w] then s += CONFIG.GoodBonus end
                if BadFam[w] then s -= CONFIG.BadFamilyPenalty end
                s += math.random() * L.Noise
                if bestScore == nil or s > bestScore then best, bestScore = w, s end
            end
        end
        i += 1
    end
    return best, pool
end

-- My own hearts, from the same events the game's heart bar listens to. Unknown (nil) counts as full.
local function lilyOnDamage(uid)
    if uid ~= LocalPlayer.UserId then return end
    local m = lilyMaxHp()
    Me.hp = math.max(0, (Me.hp or m) - 1)
    State.heartsLost = (State.heartsLost or 0) + 1   -- v13.18: survives reloads via carried state
    State.lastHeartStrikes = State.strikes   -- v13.59: learned heart-drop threshold for shield-pop detection
    if State.myHDragon then State.myShieldUp = false; State.myShieldDownRound = Foe.round; log("HeartDragon shield was down (heart lost)") end   -- v13.59
    log("hearts: I have %s/%s", tostring(Me.hp), tostring(m))
end

local function lilyOnRegen(uid)
    if uid ~= LocalPlayer.UserId then return end
    local m = lilyMaxHp()
    Me.hp = math.min(m, (Me.hp or m) + 1)
    log("hearts: healed, I have %s/%s", tostring(Me.hp), tostring(m))
end

local function lilyOnSetHealth(uid, n)
    if uid ~= LocalPlayer.UserId or type(n) ~= "number" then return end
    Me.max, Me.hp = n, n
    log("hearts: set to %s", tostring(n))
end

-- Leaving a match clears the heart count. A changed table id also means a new match: clear Used (v13.3 - stale Used across matches blocked every proven continuation on prompts like ak, and endGame does not fire on every leave path).
State.lastInGameId = LocalPlayer:GetAttribute("InGame")
LilyConns[#LilyConns + 1] = LocalPlayer:GetAttributeChangedSignal("InGame"):Connect(function()
    local nowId = LocalPlayer:GetAttribute("InGame")
    if nowId ~= State.lastInGameId then
        State.lastInGameId = nowId
        Used = {}
        State.heartsLost = 0   -- v13.31: new table = new match counters (idle/endGame resets miss quick re-joins; stale heartsLost kept safe mode on forever)
        State.matchTurns = 0
        State.matchMisses = 0
        State.matchForeign = 0
    end
    if nowId == nil then lilyReset() end
end)

LilyApi.Me = Me
LilyApi.State = Lily
LilyApi.Check = lilyCheck
LilyApi.Snapshot = lilySnapshot
LilyApi.Decision = lilyDecision
LilyApi.SeatFromDistances = seatFromDistances
LilyApi.Pick = pickLilyWord
LilyApi.OnDamage, LilyApi.OnRegen, LilyApi.OnSetHealth = lilyOnDamage, lilyOnRegen, lilyOnSetHealth
LilyApi.Reset = lilyReset
-- For a script started in the middle of a match, when I already lost hearts: FTW_AutoType.Lily.SetHearts(1)
LilyApi.SetHearts = function(hp, max)
    if max then Me.max = max end
    Me.hp = hp
end
LilyApi.Disconnect = function()
    for _, c in ipairs(LilyConns) do pcall(function() c:Disconnect() end) end
    LilyConns = {}
end

-- v13.8: Extraterrestrial (Alien) detection, mirroring lilyCheck: my seat's pets contain Alien and no occupied enemy seat holds a negator pet. Method on LilyApi because this chunk is near the 200 local limit.
function LilyApi.AlienCheck()
    if not (CONFIG.Alien and CONFIG.Alien.Enabled) then State.alienOn = false; return false end
    local snap, why = lilySnapshot()
    local active, reason = false, "no snapshot"
    if snap and snap.mySeat then
        local has = false
        for _, id in ipairs(snap.pets[snap.mySeat] or {}) do
            if id == "Alien" then has = true; break end
        end
        if not has then
            reason = "no Alien equipped"
        else
            local negSeat = nil
            for seat, ids in pairs(snap.pets) do
                if seat ~= snap.mySeat and (snap.occupied == nil or snap.occupied[seat]) then
                    for _, id in ipairs(ids) do
                        if CONFIG.Lily.Negators[id] then negSeat = seat; break end
                    end
                end
                if negSeat then break end
            end
            if negSeat then
                reason = "negated by a pet on seat " .. tostring(negSeat)
            else
                active, reason = true, "Alien equipped: Extend pressure on"
            end
        end
    elseif snap then
        reason = "my seat is unknown"
    else
        reason = why or "no snapshot"
    end
    local key = tostring(active) .. "|" .. reason
    if State.alienKey ~= key then
        State.alienKey = key
        log("Alien %s: %s", active and "ON" or "off", reason)
    end
    State.alienOn = active
    return active
end

-- v13.95: Rime detection, mirroring AlienCheck: my seat's pets contain Rime and no occupied enemy
-- seat holds a negator pet. Stack counting lives in Dict.rimeNote (answerReceived hook).
function LilyApi.RimeCheck()
    if not (CONFIG.Rime and CONFIG.Rime.Enabled) then State.rimeOn = false; return false end
    local snap, why = lilySnapshot()
    local active, reason = false, "no snapshot"
    if snap and snap.mySeat then
        local has = false
        for _, id in ipairs(snap.pets[snap.mySeat] or {}) do
            if id == "Rime" then has = true; break end
        end
        if not has then
            reason = "no Rime equipped"
        else
            local negSeat = nil
            for seat, ids in pairs(snap.pets) do
                if seat ~= snap.mySeat and (snap.occupied == nil or snap.occupied[seat]) then
                    for _, id in ipairs(ids) do
                        if CONFIG.Lily.Negators[id] then negSeat = seat; break end
                    end
                end
                if negSeat then break end
            end
            if negSeat then
                reason = "negated by a pet on seat " .. tostring(negSeat)
            else
                active, reason = true, "Rime equipped: Shadow stacks on"
            end
        end
    elseif snap then
        reason = "my seat is unknown"
    else
        reason = why or "no snapshot"
    end
    local key = tostring(active) .. "|" .. reason
    if State.rimeKey ~= key then
        State.rimeKey = key
        log("Rime %s: %s", active and "ON" or "off", reason)
    end
    State.rimeOn = active
    return active
end

-- v13.95: victim (next player) Rime check, mirroring VictimLilyCheck: their 3rd suffix stack
-- steals 6s from MY next round, so Finist raises trap pressure (victimExpectedDifficulty already
-- in the scorers; being flagged here mainly drives the log + future tuning). Not negated by my pets.
function LilyApi.VictimRimeCheck()
    local on = false
    local snap = lilySnapshot()
    if snap and snap.mySeat and snap.occupied then
        local seats = {}
        for seat in pairs(snap.occupied) do seats[#seats + 1] = tonumber(seat) end
        table.sort(seats)
        local myN = tonumber(snap.mySeat)
        local vSeat = nil
        for _, s in ipairs(seats) do
            if s > myN then vSeat = s; break end
        end
        if not vSeat then vSeat = seats[1] end
        if vSeat and vSeat ~= myN then
            for _, id in ipairs(snap.pets[tostring(vSeat)] or {}) do
                if id == "Rime" then on = true; break end
            end
            if on then
                for _, id in ipairs(snap.pets[snap.mySeat] or {}) do
                    if CONFIG.Lily.Negators[id] then on = false; break end
                end
            end
        end
    end
    if State.victimRimeOn ~= on then
        State.victimRimeOn = on
        if on then log("victim Rime: ON (their suffix stacks steal MY 6s - keep pressure on)") end
    end
    return on
end

-- v13.25: does the victim (next player after me) have Lily equipped (and not negated by my own pets)? Seat order is cyclic; with 2 players the victim is simply the other occupied seat.
function LilyApi.VictimLilyCheck()
    local on = false
    local snap = lilySnapshot()
    if snap and snap.mySeat and snap.occupied then
        local seats = {}
        for seat in pairs(snap.occupied) do seats[#seats + 1] = tonumber(seat) end
        table.sort(seats)
        local myN = tonumber(snap.mySeat)
        local vSeat = nil
        for _, s in ipairs(seats) do
            if s > myN then vSeat = s; break end
        end
        if not vSeat then vSeat = seats[1] end
        if vSeat and vSeat ~= myN then
            for _, id in ipairs(snap.pets[tostring(vSeat)] or {}) do
                if id == "Lily" then on = true; break end
            end
            if on then
                for _, id in ipairs(snap.pets[snap.mySeat] or {}) do
                    if CONFIG.Lily.Negators[id] then on = false; break end
                end
            end
        end
    end
    if State.victimLilyOn ~= on then
        State.victimLilyOn = on
        if on then log("victim Lily: ON (leaf-denial scoring active)") end
    end
    return on
end

-- v13.59: HeartDragon shield tracking (user now runs HeartDragon: play perfectly with it equipped).
-- My shield: HeartDragonCheck mirrors AlienCheck (my seat pets contain HeartDragon, no enemy negator).
-- Shield state is behavioral: takeDamage (heart drop) proves shield was DOWN; a strike at/past the
-- learned heart threshold with no heart drop in 1.2s proves it POPPED (negated). Recharge assumed after
-- CONFIG.ShieldDragon.RechargeRounds (unmeasured - pet config not located in client modules).
function LilyApi.HeartDragonCheck()
    if not (CONFIG.ShieldDragon and CONFIG.ShieldDragon.Enabled) then State.myHDragon = false; return false end
    local snap = lilySnapshot()
    local active = false
    if snap and snap.mySeat then
        for _, id in ipairs(snap.pets[snap.mySeat] or {}) do
            if id == "HeartDragon" then active = true; break end
        end
        if active then
            for seat, ids in pairs(snap.pets) do
                if seat ~= snap.mySeat and (snap.occupied == nil or snap.occupied[seat]) then
                    for _, id in ipairs(ids) do
                        if CONFIG.Lily.Negators[id] then active = false; break end
                    end
                end
                if not active then break end
            end
        end
    end
    if active and not State.myHDragon then
        State.myShieldUp = true   -- fresh equip: assume charged (first pop/heart-drop corrects this)
        log("HeartDragon equipped: shield tracking on (assumes charged)")
    end
    State.myHDragon = active
    if active and not State.myShieldUp and State.myShieldDownRound and (Foe.round - State.myShieldDownRound) >= (CONFIG.ShieldDragon.RechargeRounds or 8) then
        State.myShieldUp = true
        log("HeartDragon shield assumed recharged (%d rounds)", CONFIG.ShieldDragon.RechargeRounds or 8)
    end
    return active
end

-- v13.59: victim HeartDragon? Mirrors VictimLilyCheck seat math; per-foe shield state on the Foe entry.
function LilyApi.VictimHeartDragonCheck()
    local vid = State.victim
    local f = vid and Foe.p[vid]
    if not f then return false end
    local on = false
    local snap = lilySnapshot()
    if snap and snap.mySeat and snap.occupied then
        local seats = {}
        for seat in pairs(snap.occupied) do seats[#seats + 1] = tonumber(seat) end
        table.sort(seats)
        local myN = tonumber(snap.mySeat)
        local vSeat = nil
        for _, s in ipairs(seats) do if s > myN then vSeat = s; break end end
        if not vSeat then vSeat = seats[1] end
        if vSeat and vSeat ~= myN then
            for _, id in ipairs(snap.pets[tostring(vSeat)] or {}) do
                if id == "HeartDragon" then on = true; break end
            end
        end
    end
    if on and not f.hdragon then
        f.hdragon = true
        if f.shieldUp == nil then f.shieldUp = true end
        log("victim HeartDragon: ON (shield tracking on %s)", tostring(f.name))
    elseif not on and f.hdragon then
        f.hdragon = false
    end
    if f.hdragon and f.shieldUp == false and f.shieldDownRound and (Foe.round - f.shieldDownRound) >= (CONFIG.ShieldDragon and CONFIG.ShieldDragon.RechargeRounds or 8) then
        f.shieldUp = true -- v13.79: assumed recharge (mirrors my-shield logic; was tracked down forever after first heart drop, so pop arming/burst windows never re-opened)
        log("victim HeartDragon shield assumed recharged")
    end
    return on
end

------------------------------------------------------------------ turn logic
local function runChoices(sid, prompt)
    local letters = {}
    for i = 1, 4 do
        local c = prompt.Choices[i]
        if type(c) == "string" and c:find("^%a+$") then letters[#letters + 1] = c:lower() end
    end
    if #letters == 0 then log("letter choices unreadable"); return false end   -- v13.39: caller falls through to normal typing instead of idling the turn
    local best, bestScore = letters[1], nil
    for _, c in ipairs(letters) do
        local sc = Dict.Ready and (Dict.Count[c] or 0) or 0
        if CONFIG.ChoicesMode == "hardest" then sc = -sc end
        if bestScore == nil or sc > bestScore then best, bestScore = c, sc end
    end
    task.wait(rand(0.4, 0.9))
    Dict.waitNotChatting(sid)   -- v13.16: don't fire the choice while the user is mid-chat
    if not alive(sid) then return end
    log("choosing letter %s from %s", best, table.concat(letters, ","))
    pcall(event.remoteFire, "chooseLetter", best)
    return true
end

local function runTurn(sid, prompt, seconds, t0)
    local waited = os.clock()
    while State.session == sid and LocalPlayer:GetAttribute("IsTurn") ~= true and os.clock() - waited < 1.0 do
        task.wait(0.03)
    end
    if not alive(sid) then log("turn aborted before start: session changed (sid %s)", tostring(sid)); return end   -- v13.39: silent-exit diagnostics
    Stats.turns += 1
    Net.gen += 1
    Net.inflight = 0
    Net.stamps = {}
    State.matchTurns += 1
    local turnNo = State.matchTurns

    local okPing, ping = pcall(function() return LocalPlayer:GetNetworkPing() end)
    local margin = CONFIG.SafetyMargin + ((okPing and type(ping) == "number") and ping * 2 or 0.2)
    local deadline = t0 + seconds - margin

    if type(prompt.Choices) == "table" then
        if runChoices(sid, prompt) then return end   -- v13.39: unreadable choices fall through to normal typing
    end

    local question = prompt.QuestionLabel
    local unknownQ = question ~= nil and question ~= DEFAULT_QUESTION
    if unknownQ and not CONFIG.TypeOnUnknownQuestion then
        log("unknown question type %q, playing best-effort", tostring(question))   -- v13.14: was skip-turn (guaranteed timeout strike); best-effort word instead, category rejects never mark Bad (see result handling)
    end

    local prefix = type(prompt.RequiredLetter) == "string" and prompt.RequiredLetter:lower() or ""
    if prefix:find("[^a-z]") then prefix = "" end
    local categoryWord = nil
    if unknownQ then categoryWord = Dict.categoryWord(question, prefix) end
    if prefix == "" and not categoryWord then
        log("unusable prompt %q", tostring(prompt.RequiredLetter))
        return
    end

    while not Dict.Ready and alive(sid) and os.clock() < deadline do task.wait(0.1) end
    if not Dict.Ready then   -- v13.37: never leave a turn unplayed for a slow load (reload gaps stalled the gel turn): one-shot freq rescue instead of skipping
        local lw = lastResortWord(prefix)
        log("dictionary not ready, %s", lw and ("last-resort guess " .. lw .. " for " .. prefix) or "skipping turn")
        if not lw then return end
        if not typeLetters(sid, lw, deadline, true, nil) then Stats.aborted += 1; return end
        task.wait(0.05)
        pcall(event.fire, "tryAnswer")
        return
    end

    local settleT0 = os.clock()
    prefix = settlePrefix(sid, prefix)
    local settleSpent = os.clock() - settleT0
    if not alive(sid) then return end

    local phase = phaseFor(turnNo)
    do
        local lvl, foe = execLevel()
        State.execLevel = lvl
        if foe then
            log("next player %s: %d heart(s), %d turns, %d lost a life, median answer %s, pressure %s",
                foe.name, foe.hearts, foe.turns, foe.fails, foeMedianText(foe), EXEC_NAMES[lvl + 1])
        end
    end
    local lilyOk, lilyOn = pcall(lilyCheck)
    if not lilyOk then log("Lily check failed: %s", tostring(lilyOn)); lilyOn = false end
    -- v13.8: Extraterrestrial (Alien) extension pressure applies to this turn's picks
    local alienOk, alienErr = pcall(LilyApi.AlienCheck)
    if not alienOk then log("Alien check failed: %s", tostring(alienErr)); State.alienOn = false end
    local rimeOk, rimeErr = pcall(LilyApi.RimeCheck)   -- v13.95: Rime Shadow stacks apply to this turn's picks
    if not rimeOk then log("Rime check failed: %s", tostring(rimeErr)); State.rimeOn = false end
    pcall(LilyApi.VictimRimeCheck)   -- v13.95: victim Rime steals my time - awareness log/state
    State.alienExtCache = {}
    State.alienKillCache = {}   -- v13.19
    pcall(LilyApi.VictimLilyCheck)   -- v13.25: leaf-denial scoring vs healing victim
    pcall(LilyApi.HeartDragonCheck)   -- v13.59: my shield state
    pcall(LilyApi.VictimHeartDragonCheck)   -- v13.59: victim shield state
    State.leafCache3 = {}
    local rare = isRarePrompt(prefix)
    local maxAttempts = rare and CONFIG.RareMaxRetries or CONFIG.MaxRetries
    local replans, lastResorts = 0, 0
    refreshUsedTally()
    Dict.refreshBadTally() -- v13.80: Bad-aware alive estimates for trap scoring this turn
    if not rare and aliveWords(prefix) > 120 then maxAttempts = math.max(maxAttempts, 2) end -- v13.71: large-pool prompts (er class) get one careful retry after a rejection instead of giving up
    ContCache = {}

    -- v12.8: Hint pet. The hint is sent when my answer begins, so give it a moment to arrive before the word is chosen.
    local HT, hintSpent = CONFIG.Hint, 0
    if HT.Enabled and State.hintScan then
        local hw0 = os.clock()
        local cap = math.min(HT.WaitMax, math.max(0, deadline - hw0) * 0.2)
        pcall(State.hintScan)
        if HT:expected(State) then
            while alive(sid) and not HT:active(State, prefix) and os.clock() - hw0 < cap do task.wait(0.05) end
            pcall(State.hintScan)
        end
        hintSpent = os.clock() - hw0
        local hf0 = HT:active(State, prefix)
        if hf0 then log("hint pet active for %s: %s (waited %.2fs)", prefix, hf0, hintSpent) end
        if not alive(sid) then return end
    end

    -- v13.2: win-rate guardrails. After 2 misses this match, stop trapping and play safe short words. On a dead prompt (see Dict.promptIsDead) only server-proven words are played, or a single guess.
    local struggling = (State.matchMisses or 0) >= 2 or (State.strikes or 0) >= 2 or (Me.hp ~= nil and Me.hp <= 1) or (State.heartsLost or 0) >= 1   -- v13.6/v13.18: play safe on the last heart, even if hp tracking reset on reload
    local deadPrompt = Dict.promptIsDead(prefix) or #prefix >= 4   -- v13.7: 4+ letter prompts (sesq, Duplicate whole-word prefixes) are always sparse
    local usePhase = phase
    if struggling then
        usePhase = {name = phase.name, maxLen = phase.maxLen, trap = phase.trap, rankWeight = phase.rankWeight, lenSoft = phase.lenSoft, lenPenalty = phase.lenPenalty, noise = phase.noise, pick = phase.pick}   -- v13.32: always-aggressive directive - struggling no longer halves trap (gates/proven-first carry the safety)
    end

    local attempts = 0
    while alive(sid) and attempts <= maxAttempts do
        attempts += 1
        local budget = deadline - os.clock()
        State.currentPrompt = prefix   -- v13.58: loop-break tracking (spamBonus/rare branch discount words ending in the prompt we just received when its pool is nearly dry)
        State.spamCache = {}   -- v14.01: per-attempt spamBonus memo reset (Used/Bad changed since last attempt)
        if attempts > 1 and budget < (rare and 1.2 or CONFIG.MinRetryBudget) then break end

        -- first retry keeps the trap with well-known words; later retries drop the trap and play it safe
        local careful = attempts == 2 and not rare
        local safe = attempts > 2 and not rare   -- v13.31: struggling no longer forces safe mode (trap halved via usePhase instead)
        local word, lilyPick, guessPick = nil, nil, false
        local leafNow = State.lilyLeaves or 0   -- v14.01: leaf bank farming (bank to BankLeaves even at full hearts from match start; compensate after strikes)
        local bankWanted = CONFIG.Lily.BankEnabled and State.lilyEquipped and State.lilyLeaves ~= nil and leafNow < (CONFIG.Lily.BankLeaves or 4)
        local compWanted = State.lilyCompensateTarget ~= nil and leafNow < State.lilyCompensateTarget
        if (lilyOn or bankWanted or compWanted) and (not struggling or lilyHurt() or compWanted) and not deadPrompt and attempts <= CONFIG.Lily.MaxAttempts and (attempts == 1 or budget >= CONFIG.Lily.RetryMinBudget) then -- v13.85: Lily sleeve trick - heal farming stays available while struggling when hurt (was disabled exactly at 1 heart, where struggling is always true). v14.01: bank/compensation farming joins lilyOn; compensation bypasses the struggling gate (a strike is exactly when struggling turns on)
            local lw, lpool = pickLilyWord(prefix, budget)
            if lw then
                word, lilyPick = lw, true
                log("Lily pick %s (%d letters) from %d candidate(s)", lw, #lw, lpool)
            else
                if (State.lilyLeaves or 0) >= 3 or compWanted then   -- v13.98: 1-2 long words from Bloom - finish the heal with the relaxed gates instead of waiting for a strict-safe word. v14.01: also when compensating a strike-lost leaf
                    local lw3, lp3 = pickLilyWord(prefix, budget, CONFIG.Lily.DesperateMinValid, CONFIG.Lily.DesperateBudgetFraction)
                    if lw3 then word, lilyPick = lw3, true; log("Lily finishing pick %s (%d letters, leaves %s) from %d candidate(s)", lw3, #lw3, tostring(State.lilyLeaves), lp3 or 0) end
                end
                if not word then log("Lily: no safe %d+ letter word for %s with %.1fs left, normal play", CONFIG.Lily.MinLen, prefix, budget) end
            end
        end
        if unknownQ and categoryWord and not word then
            word = categoryWord   -- v13.14: category fit beats everything except an already-picked Lily word
            guessPick = true
        end
        local impMinP = CONFIG.Impossible.MinP -- v13.85: common prompts (not rare/dead, no shield) require 0.97 for killer gambles - LocSet-floor phantom ez words burned strikes on easy prompts (borrachez/grosez autopsy)
        if (struggling or (State.heartsLost or 0) >= 1) and not (State.myHDragon and State.myShieldUp) then impMinP = CONFIG.Impossible.MinPLastHeart
        elseif not (rare or deadPrompt) and not (State.myHDragon and State.myShieldUp) then impMinP = 0.97 end
        if not word and CONFIG.Impossible and CONFIG.Impossible.Enabled and not unknownQ then
            local kw = Dict.killerWord(prefix, budget, usePhase, impMinP) -- v13.82: shield up -> last-heart killer threshold bypassed (shield eats the heart if the gamble strikes)   -- v13.31: impossible-prompt killer beats proven-first
            if kw then
                word = kw
                log("killer word %s for %s (zero-continuation handover)", kw, prefix)
            end
        end
        if not word then
            local pw = Dict.bestProvenWord(prefix, budget, usePhase, safe)   -- v13.14: server-proven words first
            if pw then
                word = pw
                log("proven word %s for %s", pw, prefix)
            end
        end
        if deadPrompt and not word then
            word = Dict.bestGoodContinuation(prefix)
            if word then
                log("dead prompt %s: playing proven word %s", prefix, word)
            else
                -- v13.3: no proven word left - guess the shortest untried word (likeliest to be in the server's dictionary), still one shot only via guessPick below.
                word = Dict.deadGuessContinuation(prefix)
                if word then log("dead prompt %s: no proven word left, guessing shortest untried %s", prefix, word) end
            end
        end
        if not word then word = choosePrefixWord(prefix, budget, usePhase, safe, rare, careful) end
        if not word and careful then word = choosePrefixWord(prefix, budget, usePhase, true, rare, false) end
        if not word then
            Stats.noWord += 1
            log("no safe candidate for prefix %s (about %d word(s) left), rescue ladder", prefix, aliveWords(prefix))
            if lastResorts >= CONFIG.Rescue.MaxGuesses then return end
            if lastResorts >= 1 and (State.strikes or 0) >= CONFIG.Rescue.StopAtStrikes then
                log("rescue stopped: %d strikes, the strike UI has 5 slots", State.strikes or 0)
                return
            end
            local kind
            if State.lilyEquipped and (lilyHurt() or State.lilyCompensateTarget ~= nil) then   -- v13.98 desperate Lily rescue: hurt and nothing normal answers this prompt - a correct 10+ word answers AND grows a leaf (at leaves 3-4 this heals). v14.01: also while compensating a strike-lost leaf
                local lw2, lp2 = pickLilyWord(prefix, budget, CONFIG.Lily.DesperateMinValid, CONFIG.Lily.DesperateBudgetFraction)
                if lw2 then word, kind, lilyPick = lw2, "desperate Lily long word", true; log("desperate Lily rescue %s for %s (hearts %s/%s, leaves %s, %d candidate(s))", lw2, prefix, tostring(Me.hp), tostring(lilyMaxHp()), tostring(State.lilyLeaves), lp2 or 0) end
            end
            if not word then word, kind = rescueWord(prefix, budget) end
            if not word then word = Dict.deadGuessContinuation(prefix) kind = word and "dead-pool last resort (incl. synthesized extension)" or nil end -- v13.71: try the dead-pool guesser before giving up
            if not word then log("rescue found nothing for %s", prefix); return end
            lastResorts += 1
            Stats.lastResort += 1
            log("rescue %d/%d for %s: %s (%s)", lastResorts, CONFIG.Rescue.MaxGuesses, prefix, word, kind)
            if kind ~= "accepted by the server earlier" then guessPick = true end
        end
        if deadPrompt and not Good[word] then guessPick = true end
        if State.lastPool == "rare" and not Good[word] then guessPick = true end   -- v13.7: unproven rare-pool guesses are one-shot (the sesq turn burned two strikes on two tier-6 guesses)
        -- v13.12: garbage retry reverted (see result handling)
        -- v13.18/v13.20: garbage-prompt abstention - when the best available guess is a coin flip or worse, typing it only adds a strike on top of the timeout strike; idle instead. Category fits are exempt (their acceptance is category-scoped, not general-validity-scoped).
        if guessPick and not Good[word] and pValid(word) < 0.60 and word ~= categoryWord and not deadPrompt and not rare and not lilyPick and aliveWords(prefix) > 48 and not (State.myHDragon and State.myShieldUp) then   -- v13.98: never abstain on rare prompts (oni/ich class) or Lily picks - take the best shot, idling is a certain strike   -- v13.35: never abstain on dead prompts - the leta turn proved the timeout strike/heart lands anyway, so the one-shot guess is free (abstention only helps where a safer retry path exists). v13.39: also never abstain on THIN pools (<=48 words left: xy/dh class - the best remaining guess is the only shot and idling just eats the strike). v13.59: never abstain while my HeartDragon shield is up (a wrong guess costs a strike, the shield eats the heart - free lottery)
            log("garbage prompt %s: abstaining (guess %s p=%.2f likelier to add a strike than save the turn)", prefix, word, pValid(word))
            return
        end
        local hfa = CONFIG.Hint.Enabled and CONFIG.Hint:active(State, prefix)
        if hfa then
            local follows = word:sub(1, #hfa) == hfa
            log("hint %s: %s %s", hfa, word, follows and "follows the hint" or "does not follow the hint")
            CONFIG.Hint:record({kind = "pick", turn = turnNo, prefix = prefix, hint = hfa, word = word, follows = follows, attempt = attempts})
        end
        local hy = State.lastHydra
        log("turn %d [%s%s]: prefix=%s word=%s budget=%.1fs attempt=%d hardness=%.2f pool=%s hydra=%s p=%.2f tier=%d zleft=%s mode=%s",
            turnNo, phase.name, rare and ",rare" or "", prefix, word, budget, attempts,
            expectedDifficulty(word), State.lastPool or "?", hy and (hy.total .. "/" .. hy.common .. string.format(" raw=%d fire=%.2f forms=%d mass=%.1f", hy.raw or 0, State.lastHydraP or 0, hy.forms or 0, hy.mass or 0)) or "-",
            pValid(word), tierOf(word), zLeftText(), tostring(workspace:GetAttribute("Mode")))

        local think
        if attempts > 1 then
            think = rare and rand(0.2, 0.4) or rand(0.35, 0.8)
        elseif rare then
            think = rand(0.3, 0.7)
        else
            think = rand(CONFIG.ThinkMin, CONFIG.ThinkMax) + CONFIG.ThinkPerLetter * #word
            if math.random() < CONFIG.LongThinkChance then think += rand(0.35, 0.8) end
        end
        task.wait(math.min(math.max(0, think - (attempts == 1 and (settleSpent + hintSpent) or 0)), math.max(0, budget) * 0.35))
        if not alive(sid) then return end

        -- first attempt only: the answer box is untouched, so any change in it is the game's, not my typing
        if CONFIG.PrefixSync and attempts == 1 and replans < CONFIG.MaxReplans then
            local live = readLivePrefix()
            local why = live and live ~= prefix and explainedShift(prefix, live)
            if why then
                replans += 1
                Stats.shifted += 1
                log("answer box changed to %s (%s) before typing, replanning from %s", live, why, prefix)
                prefix = live
                rare = isRarePrompt(prefix)
                deadPrompt = Dict.promptIsDead(prefix) or #prefix >= 4
                if unknownQ then categoryWord = Dict.categoryWord(question, prefix) end   -- v13.14: re-derive category fit for the shifted prefix
                maxAttempts = rare and CONFIG.RareMaxRetries or CONFIG.MaxRetries
                attempts -= 1
                continue
            end
        end

        -- v13.0: the answer box starts empty (the game shows the prompt above it), so type the whole word.
        -- v13.37: if the window already shows a complete usable word (prefilled/duplicated/manual), submit THAT instead of retyping over it - the script used to ignore/fight words already in the box. Used/Bad words stay excluded (server rejects replays).
        local bw = nil
        if attempts == 1 then
            local shown0 = readTyped()
            if type(shown0) == "string" then
                local cand = shown0:lower()
                if #cand > #prefix and cand:sub(1, #prefix) == prefix and Dict.Valid and Dict.Valid[cand] and not Used[cand] and not Bad[cand] and pValid(cand) >= 0.60 then
                    bw = cand
                    word = cand
                    log("answer box already shows usable word %s, submitting it as-is", cand)
                end
            end
        end
        local typedOk = true
        if not bw then typedOk = typeLetters(sid, word, deadline, attempts > 1 or rare, nil) end -- v13.1: no speedup for rare prompts; same 85 WPM (hurry mode still compresses if the deadline truly requires it)
        if not typedOk then
            Stats.aborted += 1
            log("typing aborted before submit (chat pause past deadline, session change, or manual interference in box) word=%s shown=%s", tostring(word), tostring(readTyped()))
            return
        end

        task.wait(0.06)
        local shown = readTyped()
        if shown and shown ~= word:upper() then
            local want = word:upper()
            local lcp = 0
            while lcp < #shown and lcp < #want and shown:sub(lcp + 1, lcp + 1) == want:sub(lcp + 1, lcp + 1) do
                lcp += 1
            end
            log("display mismatch shown=%s want=%s, repairing", shown, want)
            if not backspaceTo(sid, lcp) then return end
            if not typeLetters(sid, word:sub(lcp + 1), deadline) then return end
        end

        task.wait(rand(CONFIG.SubmitMin, CONFIG.SubmitMax))
        if not alive(sid) then return end

        -- keys are fired without waiting for the server, so every one must be delivered before Enter
        local flushT0 = os.clock()
        while Net.inflight > 0 and alive(sid) and os.clock() - flushT0 < CONFIG.InFlightWait do task.wait(0.02) end
        if not alive(sid) then return end
        logKeyTiming(word)

        State.pending = {word = word, result = nil}
        pcall(event.fire, "tryAnswer")
        local res = waitResult(sid, 2.5)
        log("result for %s: %s", word, tostring(res))
        State.lastResult = res
        if lilyPick then
            Lily.tried += 1
            if res == "correct" then Lily.ok += 1 end
            log("Lily word %s: %s (%d tried, %d accepted this session)", word, tostring(res), Lily.tried, Lily.ok)
        end
        if State.lastForeign == word and (res == "correct" or res == "invalid") then
            State.matchForeign = (State.matchForeign or 0) + 1
            if res == "correct" then ForeignStat.ok += 1 else ForeignStat.bad += 1 end
            saveForeignStats()
            log("foreign word %s %s (own results: accepted %d, rejected %d, rate %.2f)", word,
                res == "correct" and "ACCEPTED" or "REJECTED", ForeignStat.ok, ForeignStat.bad, foreignP())
        end

        if res == "correct" or res == "ended" then
            Used[word] = true
            if res == "correct" then Stats.correct += 1; pcall(noteOutcome, word, true) end
            State.lastMine = {word = word, t = os.clock(), turn = turnNo}
            return
        elseif res == "invalid" or res == "used" then
            Stats.rejected += 1
            Used[word] = true
            if res == "invalid" and not unknownQ then   -- v13.14: category rejects never poison Bad/matchMisses
                Bad[word] = true
                addFamily(BadFam, word)
                pcall(noteOutcome, word, false)
                saveBad()
                State.matchMisses = (State.matchMisses or 0) + 1
                if State.lilyEquipped then State.lilyCompensateTarget = math.max(State.lilyCompensateTarget or 0, State.lilyLeaves or CONFIG.Lily.BankLeaves or 4) end   -- v14.01: strike took a leaf - farm it back next turns (lilyCheck drop detection also sets this; covers unreadable counts)
            end
            -- v13.0: the box holds the whole word now, so clear it completely before the next attempt.
            if not backspaceTo(sid, 0) then return end
            -- v13.2: an unproven guess gets one shot, and any word gets at most one retry. Further submissions into a rejecting prompt only burn more strikes.
            -- v13.12: garbage retries reverted - the ak turn at 181 burned three strikes on akc/akh/ako where one guess + timeout would have cost two; with hit rates this low, extra guesses are net-negative strikes.
            -- v13.94: exception - abundant dead prompts (under autopsy: 1,357 candidates, first guess 'unders' rejected, script abandoned a saveable turn and user hand-typed the salvage) get ONE retry while budget remains; thin pools (ak/sesq class, aliveWords<=48) keep the one-shot rule
            local retryGood = Dict.bestGoodContinuation(prefix)   -- v14.01: retry only into a server-proven word (or a strong dead-pool guess) - v13.98's any-distinct-candidate rule double-struck on fragment retries last match (anseatico p.90 LocSet, kathak tier6)
            local retryDead = nil
            if deadPrompt and aliveWords(prefix) > 48 then local dg0 = Dict.deadGuessContinuation(prefix); if dg0 ~= nil and dg0 ~= word and pValid(dg0) >= 0.90 then retryDead = dg0 end end
            local retryPool = (retryGood ~= nil and retryGood ~= word) or (retryDead ~= nil)
            if (guessPick and not (attempts == 1 and retryPool and (deadline - os.clock()) >= CONFIG.MinRetryBudget)) or attempts >= 2 then return end
        else
            return
        end
    end
end

------------------------------------------------------------------ event wiring
-- Learn which endings the server really uses as prompts from the transition after my own word.
local function sortedLetters(s)
    local t = {}
    for c in s:gmatch(".") do t[#t + 1] = c end
    table.sort(t)
    return table.concat(t)
end

-- Prompts that an opponent's pet can explain (Glitch scrambles the prefix, Extend adds a letter) say nothing
-- about which endings the server replaces, so they must not count against my ending.
local function explainedByAbility(w, nxt)
    for k = 1, 3 do
        if #w >= k then
            local suf = w:sub(-k)
            if k >= 2 and #nxt == k and sortedLetters(nxt) == sortedLetters(suf) then return "scrambled" end
            if #nxt == k + 1 and (nxt:sub(1, k) == suf or nxt:sub(2) == suf) then return "extended" end
        end
    end
    return nil
end

-- v11: learn which ending the server hands over from EVERY word (mine and the opponents'), not only after my own.
-- Moves the 1/2/3 letter weights once enough handovers are seen, and measures how often sparse endings are handed out.
local function applyHandoverWeights()
    local H = CONFIG.Handover
    if not H.Enabled or Handover.n < H.MinObs then return end
    local sum = 0
    for k = 1, 3 do sum += Handover.k[k] + HANDOVER_PRIOR[k] * H.PriorStrength end
    for k = 1, 3 do CONFIG.SuffixWeights[k] = (Handover.k[k] + HANDOVER_PRIOR[k] * H.PriorStrength) / sum end
end

local function saveHandover()
    Handover.dirty = false
    pcall(function() if not isfolder("Typing_Script_Improved") then makefolder("Typing_Script_Improved") end end)
    local ok, json = pcall(HttpService.JSONEncode, HttpService, {
        n = Handover.n, k = Handover.k, other = Handover.other,
        sparseOffered = Handover.sparseOffered, sparseHanded = Handover.sparseHanded,
    })
    if ok then pcall(writefile, CONFIG.Handover.File, json) end
end

local HandoverSaving = false
local function markHandoverDirty()
    Handover.dirty = true
    if HandoverSaving then return end
    HandoverSaving = true
    task.delay(20, function()
        HandoverSaving = false
        if Handover.dirty then saveHandover() end
    end)
end

local function loadHandover()
    local ok, body = pcall(readfile, CONFIG.Handover.File)
    if not ok or type(body) ~= "string" then return end
    local okJ, d = pcall(HttpService.JSONDecode, HttpService, body)
    if not okJ or type(d) ~= "table" then return end
    Handover.n = tonumber(d.n) or 0
    Handover.other = tonumber(d.other) or 0
    Handover.sparseOffered = tonumber(d.sparseOffered) or 0
    Handover.sparseHanded = tonumber(d.sparseHanded) or 0
    if type(d.k) == "table" then
        for i = 1, 3 do Handover.k[i] = tonumber(d.k[i]) or 0 end
    end
    applyHandoverWeights()
end

local function learnAnyHandover(prompt, turnPlayer)
    local H = CONFIG.Handover
    local lc = State.lastCorrect
    State.lastCorrect = nil
    if not H.Enabled or not Dict.Ready or not lc or os.clock() - lc.t > 4 or prompt.Choices then return end
    local nxt = type(prompt.RequiredLetter) == "string" and prompt.RequiredLetter:lower() or nil
    if not nxt or nxt == "" or #nxt > 3 or nxt:find("[^a-z]") then return end
    local w = lc.w
    if #w < 2 or w:find("[^a-z]") then return end
    if #w > 3 and nxt == w then return end   -- Hydra Duplicate, not the server's choice
    local offered = false
    for k = 2, 3 do
        if #w >= k and staticCount(w:sub(-k)) < CONFIG.DeadEnd.SparseBelow then offered = true end
    end
    local L = #nxt
    if w:sub(-L) == nxt then
        logHandover(w, nxt, "ending", offered, turnPlayer == LocalPlayer)
        if offered then Handover.sparseOffered += 1 end
        Handover.n += 1
        Handover.k[L] += 1
        LenModel.add(#w, L)
        CountModel.add(w, L)
        if L >= 2 and staticCount(nxt) < CONFIG.DeadEnd.SparseBelow then Handover.sparseHanded += 1 end
    elseif explainedByAbility(w, nxt) then
        return
    else
        logHandover(w, nxt, "other", offered, turnPlayer == LocalPlayer)
        if offered then Handover.sparseOffered += 1 end
        Handover.other += 1
    end
    applyHandoverWeights()
    markHandoverDirty()
end

local function learnTransition(prompt, turnPlayer)
    local m = State.lastMine
    State.lastMine = nil
    if not m or turnPlayer == LocalPlayer or os.clock() - m.t > 4 then return end
    local nxt = type(prompt.RequiredLetter) == "string" and prompt.RequiredLetter:lower() or nil
    if not nxt then return end
    local w = m.word
    if CONFIG.TzSpam.Enabled and CONFIG.TzSpam:ends(w) then
        pcall(function()
            local T = CONFIG.TzSpam
            if not T.obs then
                local okR, d = pcall(function() return HttpService:JSONDecode(readfile(T.LogFile)) end)
                T.obs = (okR and type(d) == "table" and type(d.obs) == "table") and d.obs or {}
            end
            T.obs[#T.obs + 1] = {t = os.time(), turn = m.turn, word = w, handed = nxt,
                opp = (typeof(turnPlayer) == "Instance") and turnPlayer.UserId or nil, duplicate = (#w > 3 and nxt == w) or nil}
            if #T.obs > T.MaxObs then table.remove(T.obs, 1) end
            log("TZ spam: %s handed prompt %s (turn %s)", w, tostring(nxt), tostring(m.turn))
            local dir = T.LogFile:match("^(.*)/[^/]+$")
            if dir and not isfolder(dir) then makefolder(dir) end
            writefile(T.LogFile, HttpService:JSONEncode({obs = T.obs}))
        end)
    end

    -- The whole word became the prompt: my Hydra's Duplicate fired. Not a server replacement.
    if #w > 3 and nxt == w then
        Hydra.fires += 1
        if Hydra.lastFireTurn and m.turn and m.turn > Hydra.lastFireTurn then
            local gap = m.turn - Hydra.lastFireTurn
            Hydra.gap = Hydra.gap and math.min(Hydra.gap, gap) or gap
        end
        Hydra.lastFireTurn = m.turn
        if m.turn then   -- v13.90: learn rotation phase from observed fires; an off-phase fire invalidates it (falls back to gap logic)
            local everyP = Hydra.gap and math.min(CONFIG.Hydra.Every, Hydra.gap) or CONFIG.Hydra.Every
            local ph = ((m.turn - 1) % everyP) + 1
            if Hydra.phase and Hydra.phase ~= ph then Hydra.phase = nil elseif not Hydra.phase then Hydra.phase = ph end
        end
        local ci = continuationInfo(w)
        log("Hydra fired on %s (turn %s, raw %d, continuations %d/%d, plain forms %d, answer mass %.1f)", w, tostring(m.turn), ci.raw or 0, ci.total, ci.common, ci.forms or 0, ci.mass or 0)
        if CONFIG.Hydra.Trigger.Enabled then HydraTrig.add(w, ci.raw or 0, true, m.turn) end
        return
    end

    local matched = false
    for k = 1, 3 do
        if #w >= k and w:sub(-k) == nxt then matched = true end
    end
    if matched then
        PromptStats.accepted[nxt] = (PromptStats.accepted[nxt] or 0) + 1
        -- v12.6: a ready Duplicate that did not fire is evidence about the trigger too
        if CONFIG.Hydra.Trigger.Enabled and #w > 3 and HydraTrig.readyAt(m.turn) then
            local ci = continuationInfo(w)
            if (ci.raw or 0) >= CONFIG.Hydra.Trigger.MinObsRaw then
                log("Hydra did not fire on %s (turn %s, raw %d, model said %.2f)", w, tostring(m.turn), ci.raw or 0, HydraTrig.fireP(ci, w))
                HydraTrig.add(w, ci.raw or 0, false, m.turn)
            end
        end
    else
        local why = explainedByAbility(w, nxt)
        if why then
            log("prompt %s looks %s from the ending of %s, not counted", nxt, why, w)
            return
        end
        local l = w:sub(-1)
        PromptStats.fallback[l] = (PromptStats.fallback[l] or 0) + 1
        Stats.replaced += 1
        log("server replaced the ending of %s with prompt %s", w, nxt)
    end
    savePromptStats()
end

local function noteOpponentTurn(prompt, turnPlayer, seconds)
    local O = CONFIG.Opponent
    if not O.Enabled or turnPlayer == LocalPlayer or typeof(turnPlayer) ~= "Instance" or prompt.Choices then return end
    local p = type(prompt.RequiredLetter) == "string" and prompt.RequiredLetter:lower() or nil
    if not p or p == "" or p:find("[^a-z]") then return end
    local uid, now = turnPlayer.UserId, os.clock()
    local last = Opp.records[#Opp.records]
    if last and last.uid == uid and last.prompt == p and now - last.t < 1.5 then return end   -- same turn announced twice
    Opp.records[#Opp.records + 1] = {uid = uid, prompt = p, t = now, limit = (tonumber(seconds) or 14) + 3, failed = false}
    if #Opp.records > 12 then table.remove(Opp.records, 1) end
    local st = Opp.stats[p]
    if not st then st = {n = 0, f = 0}; Opp.stats[p] = st end
    st.n += 1
    Opp.turns += 1
    markOppDirty()
end

-- takeDamage carries the UserId of the player who lost a life. It is matched to that player's most recent turn.
local function onTakeDamage(uid)
    if not CONFIG.Opponent.Enabled or type(uid) ~= "number" or uid == LocalPlayer.UserId then return end
    local now = os.clock()
    for i = #Opp.records, 1, -1 do
        local rec = Opp.records[i]
        if rec.uid == uid and not rec.failed and now - rec.t <= rec.limit then
            rec.failed = true
            local st = Opp.stats[rec.prompt]
            st.f += 1
            Opp.fails += 1
            local fv = Foe.p[uid]
            if fv and uid == State.victim then
                local wk = fv.weak or {}
                fv.weak = wk
                wk[rec.prompt] = (wk[rec.prompt] or 0) + (CONFIG.Victim and CONFIG.Victim.FailWeight or 2)
            end
            log("opponent %d lost a life on prompt %s (%d of %d turns with it, global rate %.0f%%)",
                uid, rec.prompt, st.f, st.n, 100 * oppGlobalRate())
            markOppDirty()
            return
        end
    end
end

local function resetMatch()
    State.matchTurns = 0
    State.matchMisses = 0
    State.matchForeign = 0
    resetFoes()
    Hydra.lastFireTurn = nil
    Hydra.phase = nil   -- v13.90: rotation phase is per-match; relearn from this match's first fire
    State.rimeStacks = 0   -- v13.95: Rime stack counter is per-match (new ability instance each match)
    lilyReset()
end

local function onUpdateRound(prompt, _, turnPlayer, seconds)
    if type(prompt) == "table" then pcall(learnTransition, prompt, turnPlayer) end
    if type(prompt) == "table" then pcall(noteOpponentTurn, prompt, turnPlayer, seconds) end
    if type(prompt) == "table" then pcall(learnAnyHandover, prompt, turnPlayer) end
    if type(prompt) == "table" then pcall(foeTurn, prompt, turnPlayer) end
    local now = os.clock()
    if State.lastRoundClock and now - State.lastRoundClock > CONFIG.NewMatchIdle then resetMatch() end
    State.lastRoundClock = now
    State.session += 1
    State.pending = nil
    if not CONFIG.Enabled or destroyed then return end
    if turnPlayer ~= LocalPlayer or type(prompt) ~= "table" then return end
    local sid = State.session
    task.spawn(runTurn, sid, prompt, tonumber(seconds) or 14, os.clock())
end

local function onCorrect(word, censored)
    pcall(foeAnswered)
    -- v13.2: the game's "correct" reply now carries a message GUID in arg1 (see tableHandler correct(a1, a2)); the revealed word itself arrives via the local "answerReceived" event below. Only treat arg1 as a word when it actually looks like one - previously the GUID was stored as the "word", so pending results never became "correct" (0 correct in 84 logged turns) and outcome learning never ran.
    if type(word) ~= "string" then return end
    local w = word:lower()
    if #w < 2 or #w > 18 or w:find("[^a-z]") then return end
    if censored ~= true and not w:find("#", 1, true) then
        Used[w] = true
        local mine = State.pending and State.pending.word == w
        if mine or ((State.locale == "es" or State.locale == "pt") and Dict.LocSet and Dict.LocSet[w]) or ((State.locale ~= "es" and State.locale ~= "pt") and Dict.Enable and Dict.Enable[w]) or (Dict.Name and Dict.Name[w]) or ((State.locale ~= "es" and State.locale ~= "pt") and Dict.Rank and Dict.Rank[w] and Dict.Rank[w] <= 120000) then markGood(w) end   -- v13.18/v13.24/v13.66: es/pt marking gated to LocSet (cross-locale opponent words no longer poison Good - icon/zezayerez autopsy)
    end
    if censored ~= true and not w:find("#", 1, true) then State.lastCorrect = {w = w, t = os.clock()} end
    local p = State.pending
    if p and not p.result and censored ~= true and w == p.word then p.result = "correct" end
end

local function onStrike(_, _, alreadyUsed)
    local p = State.pending
    if p and not p.result then p.result = alreadyUsed and "used" or "invalid" end
end

local function onEndGame()
    State.session += 1
    State.pending = nil
    Used = {}
    resetMatch()
end

local function connectRemote(name, fn)
    local ok, c = pcall(event.remoteConnect, name, fn)
    if ok and c then Conns[#Conns + 1] = c else log("could not connect %s: %s", name, tostring(c)) end
end

connectRemote("updateRound", onUpdateRound)
connectRemote("correct", onCorrect)
connectRemote("strike", onStrike)
connectRemote("endGame", onEndGame)
connectRemote("takeDamage", onTakeDamage)
connectRemote("updateStrikes", function(n)
    local prevStrikes = State.strikes
    State.strikes = tonumber(n) or 0
    log("strikes now %s", tostring(n))
    if State.myHDragon and State.myShieldUp and prevStrikes ~= nil and State.strikes > prevStrikes and State.strikes >= (State.lastHeartStrikes or 3) then   -- v13.59: strike at/past heart threshold with shield up - negation check
        local hpBefore = Me.hp
        task.delay(1.2, function()
            if State.myHDragon and State.myShieldUp and Me.hp == hpBefore then
                State.myShieldUp = false
                State.myShieldDownRound = Foe.round
                if State.myLastPopRound then local iv = Foe.round - State.myLastPopRound if iv >= 3 and iv <= 30 then CONFIG.ShieldDragon.RechargeRounds = math.max(4, math.min(20, iv)) end end -- v13.82: learn actual recharge interval from observed pops (was fixed estimate)
                State.myLastPopRound = Foe.round
                log("HeartDragon shield popped (negated a heart at %s strikes)", tostring(State.strikes))
            end
        end)
    end
end)
connectRemote("takeDamage", foeDamage)
connectRemote("regenerate", foeRegen)
connectRemote("takeDamage", lilyOnDamage)
connectRemote("regenerate", lilyOnRegen)
connectRemote("setHealth", lilyOnSetHealth)

-- v13.2: tableHandler fires this local event with the revealed word when an answer is accepted (in correct() and revealAnswer()). It is the reliable "that word was accepted" signal in the current game flow, for my words and opponents' words alike (both matter: accepted words are server-proven and used this match).
do
    local okConn, c = pcall(event.connect, "answerReceived", function(text, censored)
        if type(text) ~= "string" then return end
        local w = text:lower()
        if #w < 2 or #w > 18 or w:find("[^a-z]") then return end
        Used[w] = true
        local mine2 = State.pending and State.pending.word == w
        local fturn = Foe.turn
        if not mine2 and fturn and fturn.uid and fturn.uid ~= LocalPlayer.UserId then Dict.checkIndo(fturn.uid, w) end   -- v13.49: opponent-word Indonesian flagging
        if not mine2 and fturn and fturn.uid and fturn.uid ~= LocalPlayer.UserId then   -- v13.89: opponent-locale evidence ( Hydra targeting): exclusive-list answers only
            local lists = HydraTrig._safeLists
            if lists then
                local inEn = lists.en and HydraTrig.inList(lists.en, w) or false
                local inEs = lists.es and HydraTrig.inList(lists.es, w) or false
                if inEn ~= inEs then
                    local f = foeGet(fturn.uid)
                    f.lang = f.lang or {en = 0, es = 0}
                    if inEs then f.lang.es += 1 else f.lang.en += 1 end
                end
            end
        end
        if censored ~= true and (mine2 or ((State.locale == "es" or State.locale == "pt") and Dict.LocSet and Dict.LocSet[w]) or ((State.locale ~= "es" and State.locale ~= "pt") and Dict.Enable and Dict.Enable[w]) or (Dict.Name and Dict.Name[w]) or ((State.locale ~= "es" and State.locale ~= "pt") and Dict.Rank and Dict.Rank[w] and Dict.Rank[w] <= 120000)) then markGood(w) end   -- v13.18/v13.24/v13.66: es/pt marking gated to LocSet
        if mine2 or (fturn and fturn.uid == LocalPlayer.UserId) then Dict.rimeNote(w) end   -- v13.95: my accepted word (script or manual) feeds Rime stacks exactly once
        State.lastCorrect = {w = w, t = os.clock()}
        local p = State.pending
        if p and not p.result and w == p.word then p.result = "correct" end
    end)
    if okConn and c then Conns[#Conns + 1] = c else log("could not connect answerReceived: %s", tostring(c)) end
end

------------------------------------------------------------------ v10.1: anti-AFK
local AntiAfk = {nudges = 0, blocked = 0, threshold = 900, lastNudge = nil}
local baseFire = genv.FTW_BaseEventFire or event.fire
genv.FTW_BaseEventFire = baseFire
AntiAfk.base = baseFire

-- The game's idle loop (keyHandler) ends with event.fire("teleport", "Afk"). The AFK station uses remoteFire instead, so a
-- deliberate trip to the AFK server is not affected.
local function guardedFire(name, ...)
    local first = ...
    if not destroyed and CONFIG.AntiAFK.Enabled and CONFIG.AntiAFK.BlockAfkTeleport and name == "teleport" and first == "Afk" then
        AntiAfk.blocked += 1
        log("blocked the game's idle teleport to the AFK server (%d)", AntiAfk.blocked)
        return
    end
    return AntiAfk.base(name, ...)
end
if CONFIG.AntiAFK.Enabled and CONFIG.AntiAFK.BlockAfkTeleport then event.fire = guardedFire end

local VirtualInput = game:GetService("VirtualInputManager")
local function nudge()
    local key = CONFIG.AntiAFK.NudgeKey
    local ok = pcall(function()
        VirtualInput:SendKeyEvent(true, key, false, game)
        task.wait(0.05 + math.random() * 0.05)
        VirtualInput:SendKeyEvent(false, key, false, game)
    end)
    if ok then
        AntiAfk.nudges += 1
        AntiAfk.lastNudge = os.clock()
    end
    return ok
end

local function readAfkThreshold()
    local ok, cfg = pcall(function() return require(ReplicatedStorage.Data.Config.configuration) end)
    local t = ok and type(cfg) == "table" and type(cfg.AFK) == "table" and tonumber(cfg.AFK.Threshold) or nil
    return t or 900
end

task.spawn(function()
    AntiAfk.threshold = readAfkThreshold()
    task.wait(1)
    while not destroyed do
        if CONFIG.AntiAFK.Enabled and CONFIG.AntiAFK.Nudge then nudge() end
        local every = math.min(CONFIG.AntiAFK.NudgeEvery, AntiAfk.threshold / 3)
        task.wait(every * (0.85 + math.random() * 0.3))
    end
end)

local idleConn
if CONFIG.AntiAFK.RobloxIdle then
    local okVU, VU = pcall(game.GetService, game, "VirtualUser")
    if okVU and VU then
        idleConn = LocalPlayer.Idled:Connect(function()
            if destroyed or not CONFIG.AntiAFK.Enabled then return end
            pcall(function()
                VU:CaptureController()
                VU:ClickButton2(Vector2.new(0, 0))
            end)
        end)
    end
end

local function toggle()
    CONFIG.Enabled = not CONFIG.Enabled
    State.session += 1
    notify(CONFIG.Enabled and "Auto type ON" or "Auto type OFF")
    log("enabled = %s", tostring(CONFIG.Enabled))
end

local inputConn = UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == CONFIG.ToggleKey then toggle() end
end)

-- v12.8: Hint pet reader. Labels are found by their text; new labels are checked when they appear (and once more 0.15 s later, in case the
-- text is set after creation), and State.hintScan checks every label once (called twice per turn).
State.hintConns = {}
do
    local H = CONFIG.Hint
    local function textual(inst) return inst:IsA("TextLabel") or inst:IsA("TextBox") end
    local function consider(inst)
        local okT, text = pcall(function() return inst.Text end)
        if not okT or type(text) ~= "string" or #text < 6 then return end
        local letters = H:parse(text)
        if not letters then return end
        if State.hintLabel == inst and State.hint and State.hint.full == letters then return end
        State.hintLabel = inst
        State.hint = {full = letters, t = os.clock(), turn = State.matchTurns}
        State.hintTurn = State.matchTurns
        local okP, where = pcall(function() return inst:GetFullName() end)
        log("hint pet: %s (my turn %d, label %s)", letters, State.matchTurns, okP and where or "?")
        H:record({kind = "hint", full = letters, turn = State.matchTurns, raw = text:sub(1, 80), path = okP and where or nil})
    end
    State.hintScan = function()
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        if not pg then return end
        for _, d in ipairs(pg:GetDescendants()) do
            if textual(d) then consider(d) end
        end
    end
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if pg then
        State.hintConns[1] = pg.DescendantAdded:Connect(function(d)
            if not H.Enabled or not textual(d) then return end
            consider(d)
            task.delay(0.15, function() if d.Parent then consider(d) end end)
        end)
    end
end

local function Destroy()
    destroyed = true
    for _, c in ipairs(State.hintConns or {}) do pcall(function() c:Disconnect() end) end
    CONFIG.Enabled = false
    State.session += 1
    for _, c in ipairs(Conns) do pcall(event.disconnect, c) end
    pcall(function() inputConn:Disconnect() end)
    pcall(LilyApi.Disconnect)
    pcall(saveGood)
    pcall(saveOpp)
    pcall(saveHandover)
    pcall(saveLat)
    pcall(flushHandoverLog)
    pcall(function() if idleConn then idleConn:Disconnect() end end)
    if event.fire == guardedFire then event.fire = baseFire end
    if genv.FTW_AutoType and genv.FTW_AutoType.Id == Destroy then genv.FTW_AutoType = nil end
end

------------------------------------------------------------------ v13.90f: GUI translator (ES -> EN)
-- Renders Spanish UI text in English so the user can read menus/prompts/ability text: built-in
-- phrase dictionary first, then a cached MyMemory web fallback for other Spanish-looking labels
-- (multi-word only, quest-style; single prompt words and TextBox input are never touched).
-- Applied translations are remembered per instance: when the game sets a new string it differs
-- from what we wrote and gets translated again. Loops exit when this generation is replaced.
-- v13.91: whole-game coverage - scans PlayerGui AND Workspace (signs/leaderboards/overheads),
-- and appends a trailing space to every final English string: verified live that Text="Invite"
-- renders localized "Invitar" under es-es while "Invite " renders English (space breaks the
-- localization key match). Per-instance Text-changed hooks fix labels the game rewrites.
local GuiTranslator = {
    cache = {}, applied = setmetatable({}, {__mode = "k"}), appliedTip = setmetatable({}, {__mode = "k"}),
    hooked = setmetatable({}, {__mode = "k"}),
    queue = {}, queued = {}, failAt = {}, saves = 0, lastScan = 0, lastWsScan = 0, started = false,
    CacheFile = "AutoTypeWords/translate_cache.json",
    ZWSP = "\u{200B}",
    dict = {
        ["tienda"] = "Store", ["mascotas"] = "Pets", ["mascota"] = "Pet", ["perfil"] = "Profile",
        ["inventario"] = "Inventory", ["ajustes"] = "Settings", ["salir"] = "Leave", ["jugar"] = "Play",
        ["gratis"] = "Free", ["comprar"] = "Buy", ["vender"] = "Sell", ["equipar"] = "Equip",
        ["desequipar"] = "Unequip", ["nivel"] = "Level", ["racha"] = "Streak", ["victorias"] = "Wins",
        ["derrotas"] = "Losses", ["jugadores"] = "Players", ["jugador"] = "Player", ["palabra"] = "Word",
        ["palabras"] = "Words", ["vida"] = "Life", ["vidas"] = "Lives", ["corazones"] = "Hearts",
        ["reclamar"] = "Claim", ["recompensa"] = "Reward", ["recompensas"] = "Rewards", ["misión"] = "Mission",
        ["misiones"] = "Missions", ["temporada"] = "Season", ["evento"] = "Event", ["eventos"] = "Events",
        ["ayuda"] = "Help", ["nombre"] = "Name", ["buscar"] = "Search", ["cargando"] = "Loading",
        ["siguiente"] = "Next", ["anterior"] = "Previous", ["atrás"] = "Back", ["continuar"] = "Continue",
        ["cancelar"] = "Cancel", ["confirmar"] = "Confirm", ["eliminar"] = "Delete", ["guardar"] = "Save",
        ["cerrar"] = "Close", ["invitar"] = "Invite", ["amigos"] = "Friends", ["clasificación"] = "Leaderboard",
        ["habilidad"] = "Ability", ["habilidades"] = "Abilities", ["ronda"] = "Round", ["partida"] = "Match",
        ["puntuación"] = "Score", ["puntos"] = "Points", ["monedas"] = "Coins", ["gemas"] = "Gems",
        ["tiempo"] = "Time", ["segundos"] = "Seconds", ["tu turno"] = "Your turn", ["es tu turno"] = "It's your turn",
        ["ganaste"] = "You won", ["perdiste"] = "You lost", ["fin del juego"] = "Game over",
        ["por favor espera"] = "Please wait", ["buena suerte"] = "Good luck", ["¡buena suerte!"] = "Good luck!",
        ["abrir"] = "Open", ["girar"] = "Spin", ["mejorar"] = "Upgrade",
        ["has perdido una vida"] = "You lost a life", ["esperando a otros jugadores"] = "Waiting for other players",
        ["esperando jugadores"] = "Waiting for players", ["sin conexión"] = "No connection",
    },
    strong = {
        turno = true, esperando = true, jugador = true, jugadores = true, palabra = true, palabras = true,
        mascota = true, mascotas = true, tienda = true, vida = true, vidas = true, ["corazón"] = true,
        corazones = true, nivel = true, ["puntuación"] = true, recompensa = true, recompensas = true,
        ["misión"] = true, evento = true, eventos = true, partida = true, ronda = true, suerte = true,
        nombre = true, buscar = true, cargando = true, gratis = true, comprar = true, vender = true,
        salir = true, jugar = true, perfil = true, inventario = true, ajustes = true, amigos = true,
        habilidad = true, clase = true, tiempo = true, segundos = true, puntos = true, monedas = true,
        gemas = true, ganado = true, perdido = true, victoria = true, derrota = true, empieza = true,
        siguiente = true, anterior = true, continuar = true, reclamar = true, equipar = true, invitar = true,
        temporada = true, racha = true, victorias = true, derrotas = true, ["conexión"] = true, espera = true,
        abrir = true, cerrar = true, girar = true, mejorar = true, jefe = true, pelea = true,
    },
}
function GuiTranslator.alive()
    local cur = getgenv().FTW_AutoType
    return cur ~= nil and cur.Translate == GuiTranslator
end
function GuiTranslator.dictTranslate(t)
    local en = GuiTranslator.dict[t:lower()]
    if not en then return nil end
    if t == t:upper() and t:lower() ~= t then return en:upper() end
    return en
end
function GuiTranslator.looksSpanish(t)
    local words, strong = 0, 0
    local accent = t:find("[áéíóúñü¡¿]") ~= nil
    for tok in t:lower():gmatch("[%a]+") do
        words += 1
        if GuiTranslator.strong[tok] then strong += 1 end
    end
    return (words >= 2 and (strong >= 1 or accent)) or strong >= 2 or (strong >= 1 and t:find("%d") ~= nil)   -- v13.91: "Nivel 69" class (one strong word + number)
end
function GuiTranslator.fetch(q)
    local enc = q:gsub("([^%w%-_%.~])", function(c) return string.format("%%%02X", c:byte()) end)
    local url = "https://api.mymemory.translated.net/get?q=" .. enc .. "&langpair=es|en"
    local ok, res = pcall(request, {Url = url, Method = "GET"})
    local en = nil
    if ok and type(res) == "table" and res.StatusCode == 200 and type(res.Body) == "string" then
        local okJ, d = pcall(function() return HttpService:JSONDecode(res.Body) end)
        if okJ and type(d) == "table" and type(d.responseData) == "table" then
            local txt = d.responseData.translatedText
            if type(txt) == "string" and txt ~= "" and txt ~= q and not txt:find("MYMEMORY WARNING", 1, true) and not txt:find("INVALID", 1, true) then
                txt = txt:gsub("&#39;", "'"):gsub("&quot;", '"'):gsub("&amp;", "&")
                en = txt
            end
        end
    end
    if not en then GuiTranslator.failAt[q] = os.clock() + 180 end
    return en
end
function GuiTranslator.enqueue(q)
    if GuiTranslator.queued[q] or GuiTranslator.cache[q] then return end
    local fa = GuiTranslator.failAt[q]
    if fa and os.clock() < fa then return end
    GuiTranslator.queued[q] = true
    GuiTranslator.queue[#GuiTranslator.queue + 1] = q
end
-- v13.91: Roblox renders GuiObject.Text through the game's localization table when Text exactly
-- matches a key (Text="Invite" displays "Invitar" under es-es; verified live). Appending a
-- ZERO-WIDTH space breaks the key match so the (English) source renders as-is. So EVERY lettered
-- label gets its final English text + ZWSP, Spanish-baked sources go through
-- dict/MT first. Our own written form is recognized (applied + ZWSP) and the
-- underlying source recovered by stripping it, so a later MT cache hit still upgrades it.
-- v13.92: suffix is U+200B, not a plain space - a plain trailing space visibly shifts
-- centered text (user: "text moved a bit"); ZWSP also breaks the key (verified) at zero width.
-- One trailing plain space from the old suffix is stripped for lookup so old writes migrate.
function GuiTranslator.scanOne(d, prop, applied)
    local t = d[prop]   -- v14.01: direct read - Text/ToolTip are always readable on the TextLabel/TextButton/GuiButton instances scanRoot passes; the per-label pcall+closure was pure overhead at scan scale
    if type(t) ~= "string" or t == "" then return end
    if not t:find("[%a\128-\255]") then return end   -- numbers/punctuation-only: nothing to render in English
    if prop == "Text" and not GuiTranslator.hooked[d] and d.Parent ~= nil then
        GuiTranslator.hooked[d] = true
        pcall(function()
            d:GetPropertyChangedSignal("Text"):Connect(function()
                if GuiTranslator.alive() then GuiTranslator.scanOne(d, "Text", GuiTranslator.applied) end   -- v14.01: synchronous rewrite - task.defer left one rendered frame of Spanish peeking on every game-side text update. Re-entry-safe: our own write re-triggers scanOne, which sees applied[d]==t and writes nothing
            end)
        end)
    end
    local ZWSP = GuiTranslator.ZWSP
    local src = t
    if applied[d] == t then   -- recover underlying source from our written form (strip suffix ZWSP + first internal breaker)
        if src:sub(-3) == ZWSP then src = src:sub(1, -4) end
        src = src:gsub(ZWSP, "", 1)
    end
    if src:sub(-1) == " " then src = src:sub(1, -2) end   -- v13.92: strip ONE legacy trailing space (old suffix / migration)
    local en = GuiTranslator.cache[src] or GuiTranslator.dictTranslate(src)
    if applied[d] == t and not en and not (GuiTranslator.failAt[src] and os.clock() >= GuiTranslator.failAt[src]) then return end   -- v14.01 lag: already our written form and still no translation - skip Lvl/number/MT re-checks on every scan (a later cache hit makes en non-nil and falls through to upgrade; an expired MT failure falls through to re-enqueue)
    if not en and src:find("Lvl") then   -- v13.91: "Lvl.16"/"Lvl 16" localize by format substitution (trailing space does NOT break it, verified live); rewrite to plain "Level N" (also inside RichText layers)
        local pat = src:gsub("Lvl%.?%s*(%d[%d,%.]*)", "Level %1")
        if pat ~= src then en = pat end
    end
    if not en then   -- v13.91: "<dictword> <number>" labels (Nivel 69 -> Level 69)
        local wpart, num = src:match("^([%a\128-\255 ]-)%s+(%d[%d,%.]*)$")
        if wpart then
            local base = GuiTranslator.dictTranslate(wpart:match("^%s*(.-)%s*$") or wpart)
            if base then en = base .. " " .. num end
        end
    end
    if not en and GuiTranslator.looksSpanish(src) then GuiTranslator.enqueue(src) end
    local written = (en or src)
    if not written:find("<", 1, true) then   -- v13.93: format-pattern keys ("Day {n}", "Time Boost x{n}") ignore trailing ZWSP (verified live); a ZWSP after the first word breaks them at zero width ("Day<ZWSP> 3" renders English). RichText (contains <) keeps suffix-only to avoid breaking tags
        local sp = written:find(" ")
        if sp and written:sub(sp - 3, sp - 1) ~= ZWSP then written = written:sub(1, sp - 1) .. ZWSP .. written:sub(sp) end   -- v14.02: ZWSP is 3 bytes; the 3 bytes immediately before the space must be compared - the old sub(sp-1,sp+2) misaligned comparison always failed and re-inserted a ZWSP on every pass (harmless under task.defer, an infinite write loop once the hook went synchronous)
    end
    if written:sub(-3) ~= ZWSP then written ..= ZWSP end   -- v13.92: zero-width suffix (a plain space shifts centered text)
    if t ~= written then
        applied[d] = written   -- v14.02: set BEFORE writing so the synchronous TextChanged re-entry recognizes our form via applied[d]==t and terminates (setting it after the write left re-entry unable to recover the source)
        local okW = pcall(function() d[prop] = written end)
        if not okW then applied[d] = nil end
    end
end
function GuiTranslator.scanRoot(root, inWorkspace)
    if not root then return end
    local ok, list = pcall(function() return root:GetDescendants() end)
    if not ok or type(list) ~= "table" then return end
    for _, d in ipairs(list) do
        if d:IsA("TextLabel") or d:IsA("TextButton") then
            local nm = d.Name:lower()
            if not nm:find("prompt", 1, true) and not nm:find("answer", 1, true) then
                GuiTranslator.scanOne(d, "Text", GuiTranslator.applied)
                if d:IsA("GuiButton") then GuiTranslator.scanOne(d, "ToolTip", GuiTranslator.appliedTip) end
            end
        end
    end
    --[[ inWorkspace unused: gating lives in scan() ]]
end
function GuiTranslator.scan()
    local now = os.clock()
    if now - GuiTranslator.lastScan < 1.0 then return end   -- v14.01: 0.4s throttle let DescendantAdded bursts re-scan PlayerGui ~2.5x/s; 1.0s (hooks handle per-label updates instantly now, scans are just catch-up)
    GuiTranslator.lastScan = now
    GuiTranslator.scanRoot(LocalPlayer:FindFirstChild("PlayerGui"), false)
    if now - GuiTranslator.lastWsScan >= 20 then   -- v14.01: workspace GetDescendants every 5s was a major lag source in this place; signs/leaderboards change rarely, 20s catch-up is plenty
        GuiTranslator.lastWsScan = now
        GuiTranslator.scanRoot(workspace, true)   -- v13.91: signs/leaderboards/overheads live in Workspace (SurfaceGui/BillboardGui)
    end
end
function GuiTranslator.loadCache()
    local ok, body = pcall(readfile, GuiTranslator.CacheFile)
    if ok and type(body) == "string" then
        local okJ, d = pcall(function() return HttpService:JSONDecode(body) end)
        if okJ and type(d) == "table" then GuiTranslator.cache = d end
    end
end
function GuiTranslator.saveCache()
    local ok, json = pcall(function() return HttpService:JSONEncode(GuiTranslator.cache) end)
    if ok then pcall(writefile, GuiTranslator.CacheFile, json) end
end
function GuiTranslator.Start()
    local C = CONFIG.TranslateEN
    if not C or not C.Enabled or GuiTranslator.started then return end
    GuiTranslator.started = true
    GuiTranslator.loadCache()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if pg then pg.DescendantAdded:Connect(function() GuiTranslator.scan() end) end
    -- v14.01: workspace.DescendantAdded deliberately NOT connected - it fires for every leaf/effect/pet spawn and forced constant scan pressure; the 20s workspace catch-up scan covers signs/overheads
    task.spawn(function()
        while GuiTranslator.alive() do
            GuiTranslator.scan()
            task.wait(2)
        end
    end)
    task.spawn(function()
        while GuiTranslator.alive() do
            local q = table.remove(GuiTranslator.queue, 1)
            if q then
                GuiTranslator.queued[q] = nil
                local en = GuiTranslator.fetch(q)
                if en then
                    GuiTranslator.cache[q] = en
                    GuiTranslator.saves += 1
                    if GuiTranslator.saves >= 10 then GuiTranslator.saves = 0; GuiTranslator.saveCache() end
                end
                task.wait(0.2)
            else
                task.wait(0.5)
            end
        end
    end)
    log("GUI translator on (ES->EN dictionary + web fallback): %d cached phrase(s)", (function() local n = 0 for _ in pairs(GuiTranslator.cache) do n += 1 end return n end)())
end

genv.FTW_AutoType = {
    Id = Destroy,
    Config = CONFIG,
    Stats = Stats,
    Dict = Dict,
    Log = LogBuf,
    PromptStats = PromptStats,
    Used = function() return Used end,
    Hydra = Hydra,
    State = State,
    Pick = dryPick,
    Rescue = rescueWord,
    Foreign = ForeignStat,
    Opponent = Opp,
    Latency = Lat,
    LatAdjust = latAdjust,
    AntiAfk = AntiAfk,
    NudgeNow = nudge,
    Net = Net,
    ForeignP = foreignP,
    PValid = pValid,
    TierOf = tierOf,
    TierStat = TierStat,
    PhaseFor = phaseFor,
    Explain = explainedByAbility,
    Foe = Foe,
    Handover = Handover,
    CountModel = CountModel,
    HandProbs = LenModel.probs,
    Remaining = remainingFor,
    HydraProfile = continuationInfo,
    HydraTrigger = HydraTrig,
    Translate = GuiTranslator,
    DeadEndProb = deadEndProb,
    DeadEndBonus = deadEndBonus,
    SparseConfidence = sparseConfidence,
    ExecLevel = execLevel,
    Rescue = rescueWord,
    Lily = LilyApi,
    Toggle = toggle,
    Destroy = Destroy,
}
GuiTranslator.Start()   -- v13.90f

------------------------------------------------------------------ startup
do
    -- v13.22: locale-scoped Bad/Good pools. The server validates against the player's language dictionary (LocaleId), so words rejected/proven under en-us must not block or boost picks under es/pt (and vice versa).
    State.locale = tostring(LocalPlayer.LocaleId or ""):lower():sub(1, 2)
    if State.locale == "es" or State.locale == "pt" then
        FILES.Bad = "AutoTypeWords/bad_words_" .. State.locale .. ".txt"
        FILES.Good = "AutoTypeWords/good_words_" .. State.locale .. ".txt"
        log("locale %s: using separate %s Bad/Good pools (validator is language-scoped)", State.locale, State.locale)
    end
end
loadBad()
loadGood()
for w in pairs(Bad) do Good[w] = nil end   -- v13.18: server-rejected for the user beats opponent-proven (yeso/yesca-class words)
GoodDirty = true
loadPromptStats()
loadTierStats()
loadForeignStats()
loadOpp()
loadLat()
loadHandover()
do
    local okS, seeded = pcall(LenModel.seed)
    log("length model seeded from %d logged handovers%s", okS and seeded or 0, okS and "" or (" (failed: " .. tostring(seeded) .. ")"))
    log("length model (word length, handovers, 1/2/3-letter share in percent): %s", LenModel.describe())
end
task.spawn(function()
    local ok, info = loadDictionary()
    if ok then
        log("dictionary ready: %s", info)
        local okC, nC = pcall(CountModel.seed)
        log("count model seeded from %d logged handovers%s", okC and nC or 0, okC and "" or (" (failed: " .. tostring(nC) .. ")"))
        if okC then
            log("%s", CountModel.describe())
            pcall(CountModel.watch)
        end
        local okF, errF = pcall(loadForeign)
        if not okF then log("foreign words failed: %s", tostring(errF)) end
        local okB, nB, whyB = pcall(Dict.fbLoad)
        log("rescue index: %s", okB and (nB .. " SOWPODS words, " .. tostring(whyB)) or ("failed: " .. tostring(nB)))
        notify("Auto type ready (F6 toggles)")
    else
        log("dictionary failed: %s", tostring(info))
        notify("Dictionary failed to load")
    end
end)
log("v14.02 loaded (hint reader: " .. (CONFIG.Hint.Enabled and "on" or "off") .. ", TZ spam: " .. (CONFIG.TzSpam.Enabled and "on" or "off") .. ", count model: %s, Lily mode: %s, gate %s, survival %s), waiting for dictionary", CONFIG.Handover.CountModel.Enabled and "on" or "off", CONFIG.Lily.Enabled and CONFIG.Lily.Mode or "off", CONFIG.Gate and CONFIG.Gate.Enabled and tostring(CONFIG.Gate.MinValid) or "off", CONFIG.Survival and CONFIG.Survival.Enabled and ("<=" .. tostring(CONFIG.Survival.AtHearts) .. " hearts") or "off")
