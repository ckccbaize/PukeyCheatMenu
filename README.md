# PukeyCheatMenu (Unofficial Fan Mod)

> **【非官方粉丝衍生作品 / Unofficial Fan-made Derivative Work】**
> 本模组为粉丝制作的非官方衍生作品，与 WHO YOU / Alliance Arts Inc. 无任何关联，未获得官方认可，亦不代表任何官方内容。需要正版《PUKEY GODDESS SHOT TRICK》方可运行。游戏中的饮酒表现均为虚构，请勿在现实中模仿；未满 20 岁或法定饮酒年龄者禁止饮酒。修改数值前建议备份存档（`%LOCALAPPDATA%\PUKEY_GODDESS_SHOT_TRICK\Saved\`）。
>
> *This mod is an unofficial fan-made derivative work and is not affiliated with or endorsed by WHO YOU / Alliance Arts Inc., nor does it represent any official content. Requires a legitimate copy of PUKEY GODDESS SHOT TRICK. All drinking depicted in the game is fictional. Do not imitate it in real life.*

---

## 效果预览 / Screenshots

### 游戏内作弊菜单总览 / In-Game Cheat Menu Overview

![游戏内作弊菜单](pic/作弊菜单.png)

| 酒精扫描 & 桌面酒杯透视 | 无视卡牌点数 / 封印解除 | 数值微调 & 游戏倍速 |
| :---: | :---: | :---: |
| ![酒精扫描](pic/酒精扫描.png) | ![无视卡牌点数](pic/无视卡牌点数.jpg) | ![数值修改](pic/数值修改.jpg) |

---

## 中文说明

### 1. 前置依赖
1. **RE-UE4SS（支持 UE 5.8）**：[experimental-latest](https://github.com/UE4SS-RE/RE-UE4SS/releases/tag/experimental-latest)
2. **PukeyModKit（核心框架）**：[ckccbaize/PukeyModKit](https://github.com/ckccbaize/PukeyModKit)

### 2. 安装方法
1. **安装前置加载器**：从 [RE-UE4SS experimental-latest](https://github.com/UE4SS-RE/RE-UE4SS/releases/tag/experimental-latest) 下载最新包，将 `dwmapi.dll` 与 `ue4ss/` 解压到游戏目录：
   `...\PUKEY_GODDESS_SHOT_TRICK\PUKEY_GODDESS_SHOT_TRICK\Binaries\Win64\`
2. **安装前置框架**：从 [PukeyModKit Releases](https://github.com/ckccbaize/PukeyModKit/releases/latest) 下载 `PukeyModKit.zip`，将压缩包内的 `ue4ss/` 文件夹解压覆盖到上述 `Binaries\Win64\` 目录。
3. **安装本模组**：从本仓库 [Releases](https://github.com/ckccbaize/PukeyCheatMenu/releases/latest) 下载 `PukeyCheatMenu.zip`，将压缩包内的 `ue4ss/` 解压覆盖到上述 `Binaries\Win64\` 目录。
4. **启用模组**：打开 `Binaries\Win64\ue4ss\Mods\mods.txt`，在 `; Built-in keybinds` 之前添加：
   ```ini
   PukeyModFramework : 1
   PukeyCheatMenu : 1
   ```
5. 推荐同时安装 **PukeyModManager**。启动游戏后点击首页左下角「模组管理 / MODS」，即可开启或关闭 CheatMenu，并点击「打开作弊菜单」进入功能页。菜单内提供「返回模组管理」和「关闭菜单」按钮；**F1** 仅作为可自定义的直接打开后备方式。

### 3. 功能与快捷键（支持鼠标直接点击游戏内菜单）
* **`F1`**：打开 / 隐藏游戏内原生 UMG 菜单
* **`F2`**：透视并翻开桌面所有酒杯（按镜头从左到右 1–3 显示酒名、酒精与 TP）
* **`F3`**：玩家防醉防吐锁（自动保持酒精为 0）
* **`F4`**：游戏倍速切换（`1.0x / 2.0x / 3.0x / 0.5x`）
* **`F5`**：硬币 +100 & 解除把戏封印/盖牌
* **`F6`**：一键灌醉酒鬼女神（直接拉满酒精并触发 Bust）
* **面板额外开关**：无视把戏醉度要求、手牌上限 99、酒精归零、上限 999、硬币 999、女神酒精 +30。

---

## English Guide

### 1. Requirements
1. **RE-UE4SS (UE 5.8 compatible)**: [experimental-latest](https://github.com/UE4SS-RE/RE-UE4SS/releases/tag/experimental-latest)
2. **PukeyModKit (Core Framework)**: [ckccbaize/PukeyModKit](https://github.com/ckccbaize/PukeyModKit)

### 2. Installation
1. **Install RE-UE4SS**: Download from [RE-UE4SS experimental-latest](https://github.com/UE4SS-RE/RE-UE4SS/releases/tag/experimental-latest) and extract `dwmapi.dll` + `ue4ss/` into:
   `...\PUKEY_GODDESS_SHOT_TRICK\PUKEY_GODDESS_SHOT_TRICK\Binaries\Win64\`
2. **Install Core Framework**: Download `PukeyModKit.zip` from [PukeyModKit Releases](https://github.com/ckccbaize/PukeyModKit/releases/latest) and extract its `ue4ss/` folder into `Binaries\Win64\`.
3. **Install This Mod**: Download `PukeyCheatMenu.zip` from [Releases](https://github.com/ckccbaize/PukeyCheatMenu/releases/latest) and extract its `ue4ss/` folder into `Binaries\Win64\`.
4. **Enable Mods**: Open `Binaries\Win64\ue4ss\Mods\mods.txt` and add before `; Built-in keybinds`:
   ```ini
   PukeyModFramework : 1
   PukeyCheatMenu : 1
   ```
5. **PukeyModManager is recommended.** Use the title-screen **Mod Manager / MODS** button to enable/disable CheatMenu and open its UI. The cheat menu includes visible **Back to Mod Manager** and **Close** controls; **`F1`** remains a configurable direct-open fallback.

### 3. Features & Hotkeys (Mouse-clickable in-game UMG panel)
* **`F1`**: Toggle in-game UMG menu
* **`F2`**: Reveal & flip all glasses on board (left-to-right 1–3 with alcohol & TP)
* **`F3`**: Player anti-drunk lock (keeps alcohol at 0)
* **`F4`**: Cycle game speed (`1.0x / 2.0x / 3.0x / 0.5x`)
* **`F5`**: Coins +100 & clear trick seals / face-down cards
* **`F6`**: Instant bust goddess
* **Extra UI Controls**: Ignore trick alcohol requirement, 99 hand limit, zero alcohol, 999 max alcohol, 999 coins, +30 goddess alcohol.
