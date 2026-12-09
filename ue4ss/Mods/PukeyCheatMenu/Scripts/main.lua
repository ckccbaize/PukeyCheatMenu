local PF = require("PukeyFramework")

PF.Log.Info("CheatMenu", "=== PukeyCheatMenu v0.5.0 (Gothic Compact Layout) Initializing ===")

local state = {
    speedIndex         = 1,
    speedSteps         = { 1.0, 2.0, 3.0, 0.5 },
    godMode            = false,
    ignoreTrickAlcohol = false,
    unlimitedHand      = false,
    lastMessage        = "按 F1 显示/隐藏菜单 | 支持点击或快捷键 F2-F6",
}

local uiRefs = {}
local menuPanel = nil

local function emit(out, msg)
    state.lastMessage = tostring(msg)
    print("[CheatMenu] " .. state.lastMessage .. "\n")
    if out and out:IsValid() then out:Log(state.lastMessage) end
    if uiRefs.statusTxt then uiRefs.statusTxt.set("状态: " .. state.lastMessage) end
end

local function reveal_glasses(out)
    local report = PF.Game.RevealAllGlasses(true)
    if #report == 0 then
        emit(out, "桌面暂无酒杯（进入发杯阶段后再试）")
        return
    end
    emit(out, string.format("已透视并翻开桌面 %d 个酒杯！", #report))
end

local function toggle_godmode(out)
    state.godMode = not state.godMode
    if state.godMode then
        PF.Game.SetPlayerAlcohol(0, true)
        PF.Values.Lock("Bacchus_PlayerAlcoholZero", 300, function()
            local st = PF.Game.GetPlayerStatus()
            if PF.Conn.IsValid(st) then
                local cur = PF.Values.Get(st, "AlcoholCurrent") or 0
                if cur > 0 then
                    PF.Game.SetPlayerAlcohol(0, true)
                end
            end
        end)
        emit(out, "防醉防吐锁：【已开启】(酒精自动归零)")
    else
        PF.Values.Unlock("Bacchus_PlayerAlcoholZero")
        emit(out, "防醉防吐锁：已关闭")
    end
    if uiRefs.btnGod then
        uiRefs.btnGod.setActive(state.godMode)
        uiRefs.btnGod.setLabel(state.godMode and "防醉锁【开】" or "防醉防吐锁", "[F3]")
    end
end

local function cycle_speed(out)
    state.speedIndex = (state.speedIndex % #state.speedSteps) + 1
    local scale = state.speedSteps[state.speedIndex]
    PF.Gameplay.SetTimeDilation(scale)
    emit(out, string.format("游戏倍速已切换为 %.1fx", scale))
    if uiRefs.btnSpeed then
        uiRefs.btnSpeed.setLabel(string.format("倍速 %.1fx", scale), "[F4]")
    end
end

local function toggle_ignore_trick_alcohol(out)
    state.ignoreTrickAlcohol = not state.ignoreTrickAlcohol
    local cnt = PF.Game.SetIgnoreTrickAlcohol(state.ignoreTrickAlcohol)
    if state.ignoreTrickAlcohol then
        PF.Values.Lock("Bacchus_IgnoreTrickAlcohol", 1000, function()
            PF.Game.SetIgnoreTrickAlcohol(true)
        end)
        emit(out, string.format("无视把戏醉度：【已开启】(已解除 %d 张卡牌限制)", cnt))
    else
        PF.Values.Unlock("Bacchus_IgnoreTrickAlcohol")
        emit(out, "无视把戏醉度：已关闭并还原")
    end
    if uiRefs.btnIgnoreTrick then
        uiRefs.btnIgnoreTrick.setActive(state.ignoreTrickAlcohol)
        uiRefs.btnIgnoreTrick.setLabel(state.ignoreTrickAlcohol and "无视醉度【开】" or "无视把戏醉度")
    end
end

local function toggle_unlimited_hand(out)
    state.unlimitedHand = not state.unlimitedHand
    local ok = PF.Game.SetUnlimitedHandLimit(state.unlimitedHand)
    if state.unlimitedHand then
        PF.Values.Lock("Bacchus_UnlimitedHand", 1000, function()
            PF.Game.SetUnlimitedHandLimit(true)
        end)
        emit(out, ok and "手牌无上限：【已开启】(上限设为 99)" or "未进入对局")
    else
        PF.Values.Unlock("Bacchus_UnlimitedHand")
        emit(out, "手牌无上限：已关闭并还原")
    end
    if uiRefs.btnHandLimit then
        uiRefs.btnHandLimit.setActive(state.unlimitedHand)
        uiRefs.btnHandLimit.setLabel(state.unlimitedHand and "手牌上限【99】" or "手牌无上限")
    end
end

local function boost_coin_and_unseal(out)
    local okCoin = PF.Game.AddCoins(100)
    local okUnseal = PF.Game.ClearTrickRestrictions()
    emit(out, string.format("硬币 +100 (%s) | 解封把戏 (%s)",
        okCoin and "成功" or "未进局", okUnseal and "成功" or "未进局"))
end

local function bust_fam(out)
    local ok, err = PF.Game.BustBartender()
    emit(out, ok and "已一键灌醉酒鬼女神！" or ("灌醉失败: " .. tostring(err)))
end

-- 构建游戏内哥特画框紧凑双列菜单
menuPanel = PF.UI.CreateInGamePanel("PukeyCheatMenuUMG", function(p)
    uiRefs = {}

    uiRefs.matchInfo = p:AddText("回合: --  |  硬币: 0  |  手牌上限: --", 10, PF.UI.Colors.Gold, 2, 4)
    uiRefs.playerBar = p:AddProgressBar("玩家酒精  0 / 100", PF.UI.Colors.Mint)
    uiRefs.famBar    = p:AddProgressBar("酒鬼女神  0 / 100", PF.UI.Colors.Violet)

    p:AddSection("◆ 桌面酒杯实时透视 (从左到右 1-3)")
    uiRefs.glassCard = p:AddCardBox()

    p:AddSection("◆ 核心作弊功能")
    -- 第 1 排：全宽主按钮（透视翻杯）
    uiRefs.btnReveal = p:AddButton("透视并翻开桌面所有酒杯", "[F2]", function() reveal_glasses() end)

    -- 第 2 排：双列（防醉锁 | 游戏倍速）
    local row2 = p:AddButtonRow({
        { label = state.godMode and "防醉锁【开】" or "防醉防吐锁", hotkey = "[F3]", onClick = function() toggle_godmode() end },
        { label = string.format("倍速 %.1fx", state.speedSteps[state.speedIndex]), hotkey = "[F4]", onClick = function() cycle_speed() end },
    })
    uiRefs.btnGod, uiRefs.btnSpeed = row2[1], row2[2]
    if uiRefs.btnGod then uiRefs.btnGod.setActive(state.godMode) end

    -- 第 3 排：双列（无视把戏醉酒度 | 手牌无上限）
    local row3 = p:AddButtonRow({
        { label = state.ignoreTrickAlcohol and "无视醉度【开】" or "无视把戏醉度", onClick = function() toggle_ignore_trick_alcohol() end },
        { label = state.unlimitedHand and "手牌上限【99】" or "手牌无上限", onClick = function() toggle_unlimited_hand() end },
    })
    uiRefs.btnIgnoreTrick, uiRefs.btnHandLimit = row3[1], row3[2]
    if uiRefs.btnIgnoreTrick then uiRefs.btnIgnoreTrick.setActive(state.ignoreTrickAlcohol) end
    if uiRefs.btnHandLimit then uiRefs.btnHandLimit.setActive(state.unlimitedHand) end

    -- 第 4 排：双列（硬币+100&解封 | 一键灌醉女神）
    local row4 = p:AddButtonRow({
        { label = "硬币+100&解封", hotkey = "[F5]", onClick = function() boost_coin_and_unseal() end },
        { label = "一键灌醉女神", hotkey = "[F6]", onClick = function() bust_fam() end },
    })
    uiRefs.btnCoin, uiRefs.btnBust = row4[1], row4[2]

    p:AddSection("◆ 快捷数值微调")
    p:AddQuickRow({
        { label = "酒精归零", onClick = function()
            local ok = PF.Game.SetPlayerAlcohol(0, true)
            emit(nil, ok and "玩家酒精已归零" or "未进入对局")
        end },
        { label = "上限999", onClick = function()
            local ok = PF.Game.SetPlayerAlcoholMax(999)
            emit(nil, ok and "玩家酒量上限设为 999" or "未进入对局")
        end },
        { label = "硬币999", onClick = function()
            local ok = PF.Game.SetCoins(999)
            emit(nil, ok and "玩家硬币设为 999" or "未进入对局")
        end },
        { label = "女神+30", onClick = function()
            local bStat = PF.Game.ReadStatus(PF.Game.GetBartenderStatus())
            if bStat then
                PF.Game.SetBartenderAlcohol(bStat.alcohol + 30, true)
                emit(nil, "酒鬼女神酒精 +30")
            else
                emit(nil, "未进入对局")
            end
        end },
    })

    uiRefs.statusTxt = p:AddText("状态: " .. state.lastMessage, 9, PF.UI.Colors.TextMuted, 5, 0)
end)

local function refresh_live_ui()
    if not menuPanel.visible or not menuPanel:IsAlive() then return end

    local pStat = PF.Game.ReadStatus(PF.Game.GetPlayerStatus())
    local bStat = PF.Game.ReadStatus(PF.Game.GetBartenderStatus())
    local sub   = PF.Game.GetMainSubsystem()
    local turn  = PF.Conn.IsValid(sub) and (PF.Values.Get(sub, "CurrentTurn") or 0) or 0
    local coins = PF.Game.GetCoins()
    local hLim  = PF.Game.GetHandLimit()

    if pStat and bStat then
        if uiRefs.matchInfo then
            uiRefs.matchInfo.set(string.format("回合: %d  |  硬币: %d  |  手牌上限: %d", turn, coins, hLim))
        end
        if uiRefs.playerBar then
            local pPct = pStat.alcoholMax > 0 and (pStat.alcohol / pStat.alcoholMax) or 0
            local pCol = pPct >= 0.75 and PF.UI.Colors.Danger or PF.UI.Colors.Mint
            uiRefs.playerBar.set(string.format("玩家酒精  %d / %d", pStat.alcohol, pStat.alcoholMax), pPct, pCol)
        end
        if uiRefs.famBar then
            local bPct = bStat.alcoholMax > 0 and (bStat.alcohol / bStat.alcoholMax) or 0
            local bCol = bPct >= 0.75 and PF.UI.Colors.NeonRose or PF.UI.Colors.Violet
            local bTag = bStat.busted and " [已吐]" or ""
            uiRefs.famBar.set(string.format("酒鬼女神  %d / %d%s", bStat.alcohol, bStat.alcoholMax, bTag), bPct, bCol)
        end
    else
        if uiRefs.matchInfo then
            uiRefs.matchInfo.set(string.format("等待进入牌桌  |  硬币: %d  |  手牌上限: %d", coins, hLim))
        end
    end

    if uiRefs.glassCard then
        local glasses = PF.Game.RevealAllGlasses(false)
        if #glasses == 0 then
            uiRefs.glassCard.set("当前桌面暂无酒杯", PF.UI.Colors.TextMuted)
        else
            local lines = {}
            for i, g in ipairs(glasses) do
                if i > 8 then break end
                local icon = g.isSpecial and "★" or (g.finalAlcohol >= 30 and "☠" or (g.finalAlcohol <= 10 and "✦" or "◆"))
                local multTag = (g.mult and g.mult ~= 1.0) and string.format(" (x%.1f)", g.mult) or ""
                table.insert(lines, string.format("#%d %s %s  |  酒精:%d%s  TP:%d", g.index, icon, g.name, g.finalAlcohol, multTag, g.tp))
            end
            uiRefs.glassCard.set(table.concat(lines, "\n"), PF.UI.Colors.TextLight)
        end
    end
end

menuPanel:SetOnTick(refresh_live_ui)

-- 绑定热键 F1 - F6
PF.Gameplay.BindKey(Key.F1, {}, "CheatMenu_Toggle", function()
    menuPanel:Toggle()
    if menuPanel.visible then
        refresh_live_ui()
    end
end)
PF.Gameplay.BindKey(Key.F2, {}, "CheatMenu_Reveal",   function() reveal_glasses() end)
PF.Gameplay.BindKey(Key.F3, {}, "CheatMenu_GodMode",  function() toggle_godmode() end)
PF.Gameplay.BindKey(Key.F4, {}, "CheatMenu_Speed",    function() cycle_speed() end)
PF.Gameplay.BindKey(Key.F5, {}, "CheatMenu_TPUnseal", function() boost_coin_and_unseal() end)
PF.Gameplay.BindKey(Key.F6, {}, "CheatMenu_BustFam",  function() bust_fam() end)

-- 控制台指令
PF.Gameplay.RegisterCommand("cheat_reveal",       "Reveal all glasses",             function(p, fc, out) reveal_glasses(out) end)
PF.Gameplay.RegisterCommand("cheat_godmode",      "Toggle alcohol lock",            function(p, fc, out) toggle_godmode(out) end)
PF.Gameplay.RegisterCommand("cheat_ignore_trick", "Toggle ignore trick alcohol",    function(p, fc, out) toggle_ignore_trick_alcohol(out) end)
PF.Gameplay.RegisterCommand("cheat_hand_limit",   "Toggle unlimited hand limit",    function(p, fc, out) toggle_unlimited_hand(out) end)
PF.Gameplay.RegisterCommand("cheat_unseal",       "Add Coins + unseal tricks",      function(p, fc, out) boost_coin_and_unseal(out) end)
PF.Gameplay.RegisterCommand("cheat_bust_fam",     "Instant bust bartender",         function(p, fc, out) bust_fam(out) end)

PF.Log.Info("CheatMenu", "PukeyCheatMenu v0.5 ready! Press F1 in-game to open menu.")
