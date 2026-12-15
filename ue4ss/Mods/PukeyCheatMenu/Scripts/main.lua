local PF = require("PukeyFramework")

-- Optional cross-Lua-state client; direct F1 mode remains available without it.
do
    local path = "ue4ss/Mods/PukeyModManager/Scripts/client.lua"
    local f = io.open(path, "rb")
    if f then
        f:close()
        local ok, client = pcall(dofile, path)
        if ok and type(client) == "table" then
            client.Init(PF)
            PF.ModManager = client
        else
            PF.Log.Warn("CheatMenu", "Mod Manager client could not load: " .. tostring(client))
        end
    end
end

PF.Log.Info("CheatMenu", "=== PukeyCheatMenu v0.6.0 (Mod Manager + Press-to-Bind + i18n) Initializing ===")

-- 配置文件路径（自动持久化语言与按键绑定）
local CONFIG_PATH = "ue4ss/Mods/PukeyCheatMenu/user_config.ini"

local DEFAULT_KEYS = {
    toggle  = "F1",
    reveal  = "F2",
    godmode = "F3",
    speed   = "F4",
    coin    = "F5",
    bust    = "F6",
}

-- 全键盘可绑定安全按键池（自动避开 F8/F9/F10/F11 框架与控制台热键）
local KEY_POOL = {
    { name = "F1",        code = Key.F1 },
    { name = "F2",        code = Key.F2 },
    { name = "F3",        code = Key.F3 },
    { name = "F4",        code = Key.F4 },
    { name = "F5",        code = Key.F5 },
    { name = "F6",        code = Key.F6 },
    { name = "F7",        code = Key.F7 },
    { name = "F12",       code = Key.F12 },
    { name = "INS",       code = Key.INS },
    { name = "DEL",       code = Key.DEL },
    { name = "HOME",      code = Key.HOME },
    { name = "END",       code = Key.END },
    { name = "PGUP",      code = Key.PAGE_UP },
    { name = "PGDN",      code = Key.PAGE_DOWN },
    { name = "NUM0",      code = Key.NUM_ZERO },
    { name = "NUM1",      code = Key.NUM_ONE },
    { name = "NUM2",      code = Key.NUM_TWO },
    { name = "NUM3",      code = Key.NUM_THREE },
    { name = "NUM4",      code = Key.NUM_FOUR },
    { name = "NUM5",      code = Key.NUM_FIVE },
    { name = "NUM6",      code = Key.NUM_SIX },
    { name = "NUM7",      code = Key.NUM_SEVEN },
    { name = "NUM8",      code = Key.NUM_EIGHT },
    { name = "NUM9",      code = Key.NUM_NINE },
    { name = "0",         code = Key.ZERO },
    { name = "1",         code = Key.ONE },
    { name = "2",         code = Key.TWO },
    { name = "3",         code = Key.THREE },
    { name = "4",         code = Key.FOUR },
    { name = "5",         code = Key.FIVE },
    { name = "6",         code = Key.SIX },
    { name = "7",         code = Key.SEVEN },
    { name = "8",         code = Key.EIGHT },
    { name = "9",         code = Key.NINE },
    { name = "A", code = Key.A }, { name = "B", code = Key.B }, { name = "C", code = Key.C },
    { name = "D", code = Key.D }, { name = "E", code = Key.E }, { name = "F", code = Key.F },
    { name = "G", code = Key.G }, { name = "H", code = Key.H }, { name = "I", code = Key.I },
    { name = "J", code = Key.J }, { name = "K", code = Key.K }, { name = "L", code = Key.L },
    { name = "M", code = Key.M }, { name = "N", code = Key.N }, { name = "O", code = Key.O },
    { name = "P", code = Key.P }, { name = "Q", code = Key.Q }, { name = "R", code = Key.R },
    { name = "S", code = Key.S }, { name = "T", code = Key.T }, { name = "U", code = Key.U },
    { name = "V", code = Key.V }, { name = "W", code = Key.W }, { name = "X", code = Key.X },
    { name = "Y", code = Key.Y }, { name = "Z", code = Key.Z },
}

local I18N = {
    zh = {
        title           = "酒鬼女神作弊菜单",
        btn_settings    = "设置",
        btn_back        = "返回",
        sec_xray        = "◆ 桌面酒杯实时透视 (从左到右 1-3)",
        sec_core        = "◆ 核心作弊功能",
        sec_quick       = "◆ 快捷数值微调",
        sec_lang        = "◆ 语言设置 / Language",
        sec_keys        = "◆ 按键绑定 (点击后按下对应按键，ESC取消)",
        press_key       = "请按键...",
        btn_reveal      = "透视并翻开桌面所有酒杯",
        btn_god_off     = "防醉防吐锁",
        btn_god_on      = "防醉锁【开】",
        btn_speed       = "倍速 %.1fx",
        btn_trick_off   = "无视把戏醉度",
        btn_trick_on    = "无视醉度【开】",
        btn_hand_off    = "手牌无上限",
        btn_hand_on     = "手牌上限【99】",
        btn_coin        = "硬币+100&解封",
        btn_bust        = "一键灌醉女神",
        btn_open_door   = "全钥匙/一键开门",
        btn_event090    = "触发 EVENT_090",
        q_zero          = "酒精归零",
        q_bust_self     = "灌醉自己",
        q_max           = "上限999",
        q_coin          = "硬币999",
        q_fam           = "女神+30",
        k_toggle        = "开关菜单",
        k_reveal        = "透视酒杯",
        k_godmode       = "防醉锁",
        k_speed         = "游戏倍速",
        k_coin          = "硬币解封",
        k_bust          = "灌醉女神",
        btn_reset_keys  = "重置默认按键 (F1 - F6)",
        match_line      = "回合: %d  |  硬币: %d  |  手牌上限: %d",
        wait_line       = "等待进入牌桌  |  硬币: %d  |  手牌上限: %d",
        player_bar      = "玩家酒精  %d / %d",
        fam_bar         = "酒鬼女神  %d / %d%s",
        busted_tag      = " [已吐]",
        no_glass        = "当前桌面暂无酒杯",
        glass_line      = "#%d %s %s  |  酒精:%d%s  TP:%d",
        status_prefix   = "状态: ",
        msg_ready       = "就绪 | 支持点击菜单或快捷键",
        msg_no_glass    = "桌面暂无酒杯（进入发杯阶段后再试）",
        msg_revealed    = "已透视并翻开桌面 %d 个酒杯！",
        msg_god_on      = "防醉防吐锁：【已开启】",
        msg_god_off     = "防醉防吐锁：已关闭",
        msg_speed       = "游戏倍速已切换为 %.1fx",
        msg_trick_on    = "无视把戏醉度：【已开启】(%d 张)",
        msg_trick_off   = "无视把戏醉度：已关闭并还原",
        msg_hand_on     = "手牌无上限：【已开启】(上限 99)",
        msg_hand_off    = "手牌无上限：已关闭并还原",
        msg_coin_ok     = "硬币 +100 & 解封把戏完成",
        msg_bust_ok     = "已一键灌醉酒鬼女神！",
        msg_bust_self   = "已一键灌醉自己！",
        msg_door_ok     = "已发放 %d 把钥匙并尝试解锁后屋门",
        msg_event090_ok = "已直接触发剧情: %s",
        msg_event090_er = "触发 EVENT_090 失败: %s",
        msg_not_in      = "未进入对局",
        msg_zero        = "玩家酒精已归零",
        msg_max         = "玩家酒量上限设为 999",
        msg_coin999     = "玩家硬币设为 999",
        msg_fam30       = "酒鬼女神酒精 +30",
        msg_wait_key    = "请按下键盘上要绑定给「%s」的按键 (ESC 取消)",
        msg_key_cancel  = "已取消按键绑定",
        msg_key_changed = "按键已绑定并保存: %s -> [%s]",
        msg_key_reset   = "所有按键已重置为默认 (F1-F6)",
    },
    en = {
        title           = "Pukey Cheat Menu (Unofficial)",
        btn_settings    = "Settings",
        btn_back        = "Back",
        sec_xray        = "◆ Board Glasses X-Ray (Left to Right)",
        sec_core        = "◆ Core Cheats",
        sec_quick       = "◆ Quick Value Tweaks",
        sec_lang        = "◆ Language / 语言",
        sec_keys        = "◆ Keybinds (Click then press key, ESC cancel)",
        press_key       = "Press key...",
        btn_reveal      = "Reveal All Board Glasses",
        btn_god_off     = "Anti-Drunk Lock",
        btn_god_on      = "Anti-Drunk [ON]",
        btn_speed       = "Speed %.1fx",
        btn_trick_off   = "Ignore Trick Alc",
        btn_trick_on    = "Ignore Alc [ON]",
        btn_hand_off    = "Unlimited Hand",
        btn_hand_on     = "Hand Limit [99]",
        btn_coin        = "+100 Coin&Unseal",
        btn_bust        = "Instant Bust Fam",
        btn_open_door   = "All Keys / Door",
        btn_event090    = "Trigger EVENT_090",
        q_zero          = "Alc = 0",
        q_bust_self     = "Bust Self",
        q_max           = "Max 999",
        q_coin          = "Coin 999",
        q_fam           = "Fam +30",
        k_toggle        = "Toggle UI",
        k_reveal        = "Reveal",
        k_godmode       = "Anti-Drunk",
        k_speed         = "Speed",
        k_coin          = "Coin+Unseal",
        k_bust          = "Bust Fam",
        btn_reset_keys  = "Reset Default Keybinds (F1 - F6)",
        match_line      = "Turn: %d  |  Coins: %d  |  Hand Limit: %d",
        wait_line       = "Waiting for match  |  Coins: %d  |  Hand: %d",
        player_bar      = "Player Alcohol  %d / %d",
        fam_bar         = "Femme Sour  %d / %d%s",
        busted_tag      = " [BUSTED]",
        no_glass        = "No glasses on board",
        glass_line      = "#%d %s %s  |  ALC:%d%s  TP:%d",
        status_prefix   = "Status: ",
        msg_ready       = "Ready | Click buttons or use hotkeys",
        msg_no_glass    = "No glasses on board yet",
        msg_revealed    = "Revealed %d glasses on board!",
        msg_god_on      = "Anti-Drunk Lock: [ON]",
        msg_god_off     = "Anti-Drunk Lock: OFF",
        msg_speed       = "Game speed set to %.1fx",
        msg_trick_on    = "Ignore Trick Alcohol: [ON] (%d cards)",
        msg_trick_off   = "Ignore Trick Alcohol: Restored",
        msg_hand_on     = "Unlimited Hand: [ON] (Limit 99)",
        msg_hand_off    = "Unlimited Hand: Restored",
        msg_coin_ok     = "+100 Coins & Tricks Unsealed",
        msg_bust_ok     = "Femme Sour busted!",
        msg_bust_self   = "Player busted!",
        msg_door_ok     = "Granted %d key(s) & unlocked BackRoomDoor",
        msg_event090_ok = "Triggered script: %s",
        msg_event090_er = "Failed to trigger EVENT_090: %s",
        msg_not_in      = "Not in an active match",
        msg_zero        = "Player alcohol set to 0",
        msg_max         = "Player alcohol max set to 999",
        msg_coin999     = "Player coins set to 999",
        msg_fam30       = "Femme Sour alcohol +30",
        msg_wait_key    = "Press any key for '%s' (ESC to cancel)",
        msg_key_cancel  = "Keybind cancelled",
        msg_key_changed = "Keybind saved: %s -> [%s]",
        msg_key_reset   = "Keybinds reset to defaults (F1-F6)",
    },
}

local state = {
    modEnabled         = true,
    lang               = "zh",
    page               = "main", -- "main" | "settings"
    keys               = {},
    listeningAction    = nil,    -- 当前正在等待键盘录入的功能名
    listeningLabelKey  = nil,
    speedIndex         = 1,
    speedSteps         = { 1.0, 2.0, 3.0, 0.5 },
    godMode            = false,
    ignoreTrickAlcohol = false,
    unlimitedHand      = false,
    lastMessage        = "",
}

for k, v in pairs(DEFAULT_KEYS) do state.keys[k] = v end

local function T(key)
    local dict = I18N[state.lang] or I18N.zh
    return dict[key] or key
end

local function load_config()
    local f = io.open(CONFIG_PATH, "r")
    if not f then return end
    for line in f:lines() do
        local k, v = line:match("^%s*([%w_]+)%s*=%s*([%w_]+)%s*$")
        if k == "enabled" then
            state.modEnabled = v ~= "0"
        elseif k == "lang" and I18N[v] then
            state.lang = v
        elseif k and k:sub(1, 4) == "key_" then
            local action = k:sub(5)
            if DEFAULT_KEYS[action] then
                state.keys[action] = v
            end
        end
    end
    f:close()
end

local function save_config()
    local f = io.open(CONFIG_PATH, "w")
    if not f then return end
    f:write("enabled=" .. (state.modEnabled and "1" or "0") .. "\n")
    f:write("lang=" .. state.lang .. "\n")
    for _, act in ipairs({ "toggle", "reveal", "godmode", "speed", "coin", "bust" }) do
        f:write("key_" .. act .. "=" .. tostring(state.keys[act] or DEFAULT_KEYS[act]) .. "\n")
    end
    f:close()
end

load_config()
state.lastMessage = T("msg_ready")

local uiRefs = {}
local menuPanel = nil

local function emit(out, msg)
    state.lastMessage = tostring(msg)
    print("[CheatMenu] " .. state.lastMessage .. "\n")
    if out and out:IsValid() then out:Log(state.lastMessage) end
    if uiRefs.statusTxt then uiRefs.statusTxt.set(T("status_prefix") .. state.lastMessage) end
end

local function reveal_glasses(out)
    local report = PF.Game.RevealAllGlasses(true)
    if #report == 0 then
        emit(out, T("msg_no_glass"))
        return
    end
    emit(out, string.format(T("msg_revealed"), #report))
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
        emit(out, T("msg_god_on"))
    else
        PF.Values.Unlock("Bacchus_PlayerAlcoholZero")
        emit(out, T("msg_god_off"))
    end
    if uiRefs.btnGod then
        uiRefs.btnGod.setActive(state.godMode)
        uiRefs.btnGod.setLabel(state.godMode and T("btn_god_on") or T("btn_god_off"), "[" .. state.keys.godmode .. "]")
    end
end

local function cycle_speed(out)
    state.speedIndex = (state.speedIndex % #state.speedSteps) + 1
    local scale = state.speedSteps[state.speedIndex]
    PF.Gameplay.SetTimeDilation(scale)
    emit(out, string.format(T("msg_speed"), scale))
    if uiRefs.btnSpeed then
        uiRefs.btnSpeed.setLabel(string.format(T("btn_speed"), scale), "[" .. state.keys.speed .. "]")
    end
end

local function toggle_ignore_trick_alcohol(out)
    state.ignoreTrickAlcohol = not state.ignoreTrickAlcohol
    local cnt = PF.Game.SetIgnoreTrickAlcohol(state.ignoreTrickAlcohol)
    if state.ignoreTrickAlcohol then
        PF.Values.Lock("Bacchus_IgnoreTrickAlcohol", 1000, function()
            PF.Game.SetIgnoreTrickAlcohol(true)
        end)
        emit(out, string.format(T("msg_trick_on"), cnt))
    else
        PF.Values.Unlock("Bacchus_IgnoreTrickAlcohol")
        emit(out, T("msg_trick_off"))
    end
    if uiRefs.btnIgnoreTrick then
        uiRefs.btnIgnoreTrick.setActive(state.ignoreTrickAlcohol)
        uiRefs.btnIgnoreTrick.setLabel(state.ignoreTrickAlcohol and T("btn_trick_on") or T("btn_trick_off"))
    end
end

local function toggle_unlimited_hand(out)
    state.unlimitedHand = not state.unlimitedHand
    local ok = PF.Game.SetUnlimitedHandLimit(state.unlimitedHand)
    if state.unlimitedHand then
        PF.Values.Lock("Bacchus_UnlimitedHand", 1000, function()
            PF.Game.SetUnlimitedHandLimit(true)
        end)
        emit(out, ok and T("msg_hand_on") or T("msg_not_in"))
    else
        PF.Values.Unlock("Bacchus_UnlimitedHand")
        emit(out, T("msg_hand_off"))
    end
    if uiRefs.btnHandLimit then
        uiRefs.btnHandLimit.setActive(state.unlimitedHand)
        uiRefs.btnHandLimit.setLabel(state.unlimitedHand and T("btn_hand_on") or T("btn_hand_off"))
    end
end

local function boost_coin_and_unseal(out)
    local okCoin = PF.Game.AddCoins(100)
    PF.Game.ClearTrickRestrictions()
    emit(out, okCoin and T("msg_coin_ok") or T("msg_not_in"))
end

local function bust_fam(out)
    local ok, err = PF.Game.BustBartender()
    emit(out, ok and T("msg_bust_ok") or (T("msg_not_in") .. ": " .. tostring(err)))
end

local function bust_self(out)
    -- 若开启了防醉锁则自动先关闭，避免酒精被立刻拉回 0
    if state.godMode then
        state.godMode = false
        PF.Values.Unlock("Bacchus_PlayerAlcoholZero")
        if uiRefs.btnGod then
            uiRefs.btnGod.setActive(false)
            uiRefs.btnGod.setLabel(T("btn_god_off"), "[" .. state.keys.godmode .. "]")
        end
    end
    local ok, err = PF.Game.BustPlayer()
    emit(out, ok and T("msg_bust_self") or (T("msg_not_in") .. ": " .. tostring(err)))
end

local function unlock_keys_and_door(out)
    local granted, unlocked = PF.Game.GrantAllKeyItemsAndUnlockDoor()
    emit(out, string.format(T("msg_door_ok"), granted) .. (unlocked and " [OK]" or ""))
end

local function trigger_event_090(out)
    local ok, info = PF.Game.TriggerEvent090()
    if ok then
        emit(out, string.format(T("msg_event090_ok"), tostring(info)))
    else
        emit(out, string.format(T("msg_event090_er"), tostring(info)))
    end
end

-- 进入「按下对应按键」录入模式
local function start_listen_key(action, labelKey)
    state.listeningAction = action
    state.listeningLabelKey = labelKey
    emit(nil, string.format(T("msg_wait_key"), T(labelKey)))
    if menuPanel then menuPanel:Rebuild() end
end

local function apply_captured_key(keyName)
    local action = state.listeningAction
    local labelKey = state.listeningLabelKey
    if not action then return end

    local oldKey = state.keys[action]
    -- 若其他功能已占用该键，则与原键互换，避免重复冲突
    for otherAct, otherKey in pairs(state.keys) do
        if otherAct ~= action and otherKey == keyName then
            state.keys[otherAct] = oldKey
            break
        end
    end

    state.keys[action] = keyName
    state.listeningAction = nil
    state.listeningLabelKey = nil
    save_config()
    emit(nil, string.format(T("msg_key_changed"), T(labelKey), keyName))
    if menuPanel then menuPanel:Rebuild() end
end

local function cancel_listen_key()
    if not state.listeningAction then return end
    state.listeningAction = nil
    state.listeningLabelKey = nil
    emit(nil, T("msg_key_cancel"))
    if menuPanel then menuPanel:Rebuild() end
end

local function reset_all_keybinds()
    state.listeningAction = nil
    state.listeningLabelKey = nil
    for k, v in pairs(DEFAULT_KEYS) do state.keys[k] = v end
    save_config()
    emit(nil, T("msg_key_reset"))
    if menuPanel then menuPanel:Rebuild() end
end

local function set_language(lang)
    if state.lang == lang then return end
    state.lang = lang
    save_config()
    state.lastMessage = T("msg_ready")
    if menuPanel then
        menuPanel:SetTitle(T("title"))
        menuPanel:Rebuild()
    end
end

local function key_btn_spec(action, labelKey)
    local isWaiting = (state.listeningAction == action)
    return {
        label   = T(labelKey),
        hotkey  = isWaiting and T("press_key") or ("[" .. state.keys[action] .. "]"),
        onClick = function() start_listen_key(action, labelKey) end,
    }
end

local function set_mod_enabled(enabled)
    state.modEnabled = enabled == true
    if not state.modEnabled then
        -- 撤销可持续撤销的效果；不回滚硬币、酒精等已经发生的一次性修改。
        if state.godMode then toggle_godmode() end
        if state.ignoreTrickAlcohol then toggle_ignore_trick_alcohol() end
        if state.unlimitedHand then toggle_unlimited_hand() end
        state.speedIndex = 1
        PF.Gameplay.SetTimeDilation(1.0)
        state.listeningAction = nil
        state.listeningLabelKey = nil
        state.page = "main"
        if menuPanel then menuPanel:SetVisible(false) end
    end
    save_config()
    emit(nil, state.modEnabled and "CheatMenu 已开启" or "CheatMenu 已关闭，持续效果已撤销")
    PF.Log.Info("CheatMenu", "Mod enabled=" .. tostring(state.modEnabled) .. " (state saved)")
    return true
end

local function add_navigation_buttons(p)
    if PF.ModManager then
        p:AddButtonRow({
            { label = "返回模组管理", onClick = function()
                menuPanel:SetVisible(false)
                PF.ModManager.Open()
            end },
            { label = "关闭菜单", onClick = function() menuPanel:SetVisible(false) end },
        })
    else
        p:AddButton("关闭菜单", nil, function() menuPanel:SetVisible(false) end)
    end
end

-- 构建主页面与设置页面
local function build_menu_content(p)
    uiRefs = {}

    if state.page == "settings" then
        p:AddSection(T("sec_lang"))
        local langRow = p:AddButtonRow({
            { label = "中文 (简体)", onClick = function() set_language("zh") end },
            { label = "English",     onClick = function() set_language("en") end },
        })
        if langRow[1] then langRow[1].setActive(state.lang == "zh") end
        if langRow[2] then langRow[2].setActive(state.lang == "en") end

        p:AddSection(T("sec_keys"))
        local kr1 = p:AddButtonRow({ key_btn_spec("toggle",  "k_toggle"),  key_btn_spec("reveal", "k_reveal") })
        local kr2 = p:AddButtonRow({ key_btn_spec("godmode", "k_godmode"), key_btn_spec("speed",  "k_speed") })
        local kr3 = p:AddButtonRow({ key_btn_spec("coin",    "k_coin"),    key_btn_spec("bust",   "k_bust") })
        if kr1[1] then kr1[1].setActive(state.listeningAction == "toggle") end
        if kr1[2] then kr1[2].setActive(state.listeningAction == "reveal") end
        if kr2[1] then kr2[1].setActive(state.listeningAction == "godmode") end
        if kr2[2] then kr2[2].setActive(state.listeningAction == "speed") end
        if kr3[1] then kr3[1].setActive(state.listeningAction == "coin") end
        if kr3[2] then kr3[2].setActive(state.listeningAction == "bust") end

        p:AddButton(T("btn_reset_keys"), nil, function() reset_all_keybinds() end)
        add_navigation_buttons(p)
        uiRefs.statusTxt = p:AddText(T("status_prefix") .. state.lastMessage, 9, PF.UI.Colors.TextMuted, 6, 0)
        return
    end

    -- 主页面
    uiRefs.matchInfo = p:AddText(string.format(T("wait_line"), 0, 0), 10, PF.UI.Colors.Gold, 2, 4)
    uiRefs.playerBar = p:AddProgressBar(string.format(T("player_bar"), 0, 100), PF.UI.Colors.Mint)
    uiRefs.famBar    = p:AddProgressBar(string.format(T("fam_bar"), 0, 100, ""), PF.UI.Colors.Violet)

    p:AddSection(T("sec_xray"))
    uiRefs.glassCard = p:AddCardBox()

    p:AddSection(T("sec_core"))
    uiRefs.btnReveal = p:AddButton(T("btn_reveal"), "[" .. state.keys.reveal .. "]", function() reveal_glasses() end)

    local row2 = p:AddButtonRow({
        { label = state.godMode and T("btn_god_on") or T("btn_god_off"), hotkey = "[" .. state.keys.godmode .. "]", onClick = function() toggle_godmode() end },
        { label = string.format(T("btn_speed"), state.speedSteps[state.speedIndex]), hotkey = "[" .. state.keys.speed .. "]", onClick = function() cycle_speed() end },
    })
    uiRefs.btnGod, uiRefs.btnSpeed = row2[1], row2[2]
    if uiRefs.btnGod then uiRefs.btnGod.setActive(state.godMode) end

    local row3 = p:AddButtonRow({
        { label = state.ignoreTrickAlcohol and T("btn_trick_on") or T("btn_trick_off"), onClick = function() toggle_ignore_trick_alcohol() end },
        { label = state.unlimitedHand and T("btn_hand_on") or T("btn_hand_off"),        onClick = function() toggle_unlimited_hand() end },
    })
    uiRefs.btnIgnoreTrick, uiRefs.btnHandLimit = row3[1], row3[2]
    if uiRefs.btnIgnoreTrick then uiRefs.btnIgnoreTrick.setActive(state.ignoreTrickAlcohol) end
    if uiRefs.btnHandLimit then uiRefs.btnHandLimit.setActive(state.unlimitedHand) end

    local row4 = p:AddButtonRow({
        { label = T("btn_coin"), hotkey = "[" .. state.keys.coin .. "]", onClick = function() boost_coin_and_unseal() end },
        { label = T("btn_bust"), hotkey = "[" .. state.keys.bust .. "]", onClick = function() bust_fam() end },
    })
    uiRefs.btnCoin, uiRefs.btnBust = row4[1], row4[2]

    p:AddButtonRow({
        { label = T("btn_open_door"), onClick = function() unlock_keys_and_door() end },
        { label = T("btn_event090"),  onClick = function() trigger_event_090() end },
    })

    p:AddSection(T("sec_quick"))
    p:AddQuickRow({
        { label = T("q_zero"), onClick = function()
            local ok = PF.Game.SetPlayerAlcohol(0, true)
            emit(nil, ok and T("msg_zero") or T("msg_not_in"))
        end },
        { label = T("q_bust_self"), onClick = function()
            bust_self()
        end },
        { label = T("q_max"), onClick = function()
            local ok = PF.Game.SetPlayerAlcoholMax(999)
            emit(nil, ok and T("msg_max") or T("msg_not_in"))
        end },
        { label = T("q_coin"), onClick = function()
            local ok = PF.Game.SetCoins(999)
            emit(nil, ok and T("msg_coin999") or T("msg_not_in"))
        end },
        { label = T("q_fam"), onClick = function()
            local bStat = PF.Game.ReadStatus(PF.Game.GetBartenderStatus())
            if bStat then
                PF.Game.SetBartenderAlcohol(bStat.alcohol + 30, true)
                emit(nil, T("msg_fam30"))
            else
                emit(nil, T("msg_not_in"))
            end
        end },
    })

    add_navigation_buttons(p)
    uiRefs.statusTxt = p:AddText(T("status_prefix") .. state.lastMessage, 9, PF.UI.Colors.TextMuted, 5, 0)
end

menuPanel = PF.UI.CreateInGamePanel("PukeyCheatMenuUMG", build_menu_content, {
    title = T("title"),
    center = true,
    x = 0,
    y = 0,
    width = 520,
    angle = 0.0,
    headerButton = {
        label = function()
            return state.page == "settings" and T("btn_back") or T("btn_settings")
        end,
        onClick = function()
            state.listeningAction = nil
            state.listeningLabelKey = nil
            state.page = (state.page == "settings") and "main" or "settings"
            menuPanel:Rebuild()
        end,
    },
})

local function refresh_live_ui()
    if not menuPanel.visible or not menuPanel:IsAlive() or state.page ~= "main" then return end

    local pStat = PF.Game.ReadStatus(PF.Game.GetPlayerStatus())
    local bStat = PF.Game.ReadStatus(PF.Game.GetBartenderStatus())
    local sub   = PF.Game.GetMainSubsystem()
    local turn  = PF.Conn.IsValid(sub) and (PF.Values.Get(sub, "CurrentTurn") or 0) or 0
    local coins = PF.Game.GetCoins()
    local hLim  = PF.Game.GetHandLimit()

    if pStat and bStat then
        if uiRefs.matchInfo then
            uiRefs.matchInfo.set(string.format(T("match_line"), turn, coins, hLim))
        end
        if uiRefs.playerBar then
            local pPct = pStat.alcoholMax > 0 and (pStat.alcohol / pStat.alcoholMax) or 0
            local pCol = pPct >= 0.75 and PF.UI.Colors.Danger or PF.UI.Colors.Mint
            uiRefs.playerBar.set(string.format(T("player_bar"), pStat.alcohol, pStat.alcoholMax), pPct, pCol)
        end
        if uiRefs.famBar then
            local bPct = bStat.alcoholMax > 0 and (bStat.alcohol / bStat.alcoholMax) or 0
            local bCol = bPct >= 0.75 and PF.UI.Colors.NeonRose or PF.UI.Colors.Violet
            local bTag = bStat.busted and T("busted_tag") or ""
            uiRefs.famBar.set(string.format(T("fam_bar"), bStat.alcohol, bStat.alcoholMax, bTag), bPct, bCol)
        end
    else
        if uiRefs.matchInfo then
            uiRefs.matchInfo.set(string.format(T("wait_line"), coins, hLim))
        end
    end

    if uiRefs.glassCard then
        local glasses = PF.Game.RevealAllGlasses(false)
        if #glasses == 0 then
            uiRefs.glassCard.set(T("no_glass"), PF.UI.Colors.TextMuted)
        else
            local lines = {}
            for i, g in ipairs(glasses) do
                if i > 8 then break end
                local icon = g.isSpecial and "★" or (g.finalAlcohol >= 30 and "☠" or (g.finalAlcohol <= 10 and "✦" or "◆"))
                local multTag = (g.mult and g.mult ~= 1.0) and string.format(" (x%.1f)", g.mult) or ""
                table.insert(lines, string.format(T("glass_line"), g.index, icon, g.name, g.finalAlcohol, multTag, g.tp))
            end
            uiRefs.glassCard.set(table.concat(lines, "\n"), PF.UI.Colors.TextLight)
        end
    end
end

menuPanel:SetOnTick(refresh_live_ui)

-- 键盘按下分发：若处于「等待按键录入」状态则捕获并绑定；否则执行对应功能
local lastToggleTime = 0
local function dispatch_hotkey(keyName)
    if state.listeningAction then
        apply_captured_key(keyName)
        return
    end
    if not state.modEnabled then return end
    if keyName == state.keys.toggle then
        local now = os.clock()
        if (now - lastToggleTime) < 0.25 then return end
        lastToggleTime = now
        if menuPanel.visible then
            state.page = "main"
            state.listeningAction = nil
            state.listeningLabelKey = nil
            menuPanel:SetVisible(false)
        else
            state.page = "main"
            menuPanel:SetTitle(T("title"))
            menuPanel:SetVisible(true)
            refresh_live_ui()
        end
    elseif keyName == state.keys.reveal then
        reveal_glasses()
    elseif keyName == state.keys.godmode then
        toggle_godmode()
    elseif keyName == state.keys.speed then
        cycle_speed()
    elseif keyName == state.keys.coin then
        boost_coin_and_unseal()
    elseif keyName == state.keys.bust then
        bust_fam()
    end
end

for _, entry in ipairs(KEY_POOL) do
    if entry.code ~= nil then
        local kName = entry.name
        PF.Gameplay.BindKey(entry.code, {}, "CheatMenu_Key_" .. kName, function()
            dispatch_hotkey(kName)
        end)
    end
end

if Key.ESCAPE ~= nil then
    PF.Gameplay.BindKey(Key.ESCAPE, {}, "CheatMenu_Key_ESC", function()
        if state.listeningAction then
            cancel_listen_key()
        elseif menuPanel.visible then
            menuPanel:SetVisible(false)
        end
    end)
end

-- 控制台指令也遵循模组总开关。
local function when_enabled(fn)
    return function(p, fc, out)
        if not state.modEnabled then
            local msg = "CheatMenu is disabled in Mod Manager"
            print("[CheatMenu] " .. msg .. "\n")
            if out and out:IsValid() then out:Log(msg) end
            return
        end
        return fn(p, fc, out)
    end
end

PF.Gameplay.RegisterCommand("cheat_reveal",       "Reveal all glasses",             when_enabled(function(p, fc, out) reveal_glasses(out) end))
PF.Gameplay.RegisterCommand("cheat_godmode",      "Toggle alcohol lock",            when_enabled(function(p, fc, out) toggle_godmode(out) end))
PF.Gameplay.RegisterCommand("cheat_ignore_trick", "Toggle ignore trick alcohol",    when_enabled(function(p, fc, out) toggle_ignore_trick_alcohol(out) end))
PF.Gameplay.RegisterCommand("cheat_hand_limit",   "Toggle unlimited hand limit",    when_enabled(function(p, fc, out) toggle_unlimited_hand(out) end))
PF.Gameplay.RegisterCommand("cheat_unseal",       "Add Coins + unseal tricks",      when_enabled(function(p, fc, out) boost_coin_and_unseal(out) end))
PF.Gameplay.RegisterCommand("cheat_bust_fam",     "Instant bust bartender",         when_enabled(function(p, fc, out) bust_fam(out) end))
PF.Gameplay.RegisterCommand("cheat_bust_self",    "Instant bust player",            when_enabled(function(p, fc, out) bust_self(out) end))
PF.Gameplay.RegisterCommand("cheat_open_door",    "Grant all keys & unlock door",   when_enabled(function(p, fc, out) unlock_keys_and_door(out) end))
PF.Gameplay.RegisterCommand("cheat_event090",     "Trigger Event\\EVENT_090 script", when_enabled(function(p, fc, out) trigger_event_090(out) end))

if PF.ModManager then
    local ok, err = PF.ModManager.Register({
        id = "PukeyCheatMenu",
        name = "酒鬼女神作弊菜单",
        version = "0.6.0",
        description = "酒杯透视、数值调整与持续作弊效果；一次性数值修改不会在关闭时回滚。",
        isEnabled = function() return state.modEnabled end,
        setEnabled = set_mod_enabled,
        getDetail = function()
            local effects = {}
            if state.godMode then effects[#effects + 1] = "防醉锁" end
            if state.ignoreTrickAlcohol then effects[#effects + 1] = "无视醉度" end
            if state.unlimitedHand then effects[#effects + 1] = "手牌上限" end
            if state.speedIndex ~= 1 then effects[#effects + 1] = "倍速" end
            return #effects > 0 and ("生效中：" .. table.concat(effects, "、")) or "无持续效果"
        end,
        onOpen = function()
            if not state.modEnabled then return false, "CheatMenu is disabled" end
            state.page = "main"
            menuPanel:SetTitle(T("title"))
            return menuPanel:SetVisible(true)
        end,
        openLabel = "打开作弊菜单",
    })
    if not ok then PF.Log.Warn("CheatMenu", "Mod Manager registration failed: " .. tostring(err)) end
end

PF.Log.Info("CheatMenu", "PukeyCheatMenu v0.6.0 ready! Use the Mod Manager or [" .. state.keys.toggle .. "] to open the menu.")
