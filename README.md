# 🛡️ NetWars — Cybersecurity Education Deck-Building Game

A **Slay the Spire**-inspired deck-building game built in **Godot 4** that teaches
real-world cybersecurity awareness to non-technical users through gameplay.

---

## 🎮 Game Overview

Players battle through 8 progressively harder cybersecurity threats using
**knowledge-based cards**. The key mechanic: cards deal damage based on how
*relevant* they are to the current threat — not arbitrary numbers. Playing the
right defence against the right attack rewards players and teaches them why
specific countermeasures work in real life.

**PROTO**, your AI robot companion, explains every card in plain English and
links each defence to its real-world application.

---

## 📋 Quick Setup (Godot 4)

### Requirements
- **Godot Engine 4.2+** — Download free at [godotengine.org](https://godotengine.org)

### Steps
1. Download and extract this project folder
2. Open **Godot 4**
3. Click **"Import"** in the Project Manager
4. Navigate to the `NetWars/` folder and select `project.godot`
5. Click **"Import & Edit"**
6. Press **F5** (or click the ▶ Play button) to run the game

> No additional plugins or assets required — the game is fully code-driven.

---

## 🗂️ Project Structure

```
NetWars/
├── project.godot              ← Godot project config (autoloads registered here)
├── icon.svg                   ← Game icon
│
├── scripts/
│   ├── autoload/              ← Global singletons (auto-loaded)
│   │   ├── GameManager.gd     ← Player state, scene transitions, save/load
│   │   ├── CardDatabase.gd    ← All 60+ cards with educational content
│   │   └── LevelDatabase.gd   ← All 8 levels: enemies, stories, decks
│   │
│   └── scenes/                ← One script per scene
│       ├── MainMenu.gd        ← Title screen
│       ├── LevelSelect.gd     ← Mission selection grid
│       ├── StoryScene.gd      ← PROTO narrates the threat intro
│       ├── BattleScene.gd     ← Core gameplay loop
│       └── VictoryScene.gd    ← Win/lose results + learning summary
│
└── scenes/                    ← Minimal .tscn files (UI built in code)
    ├── MainMenu.tscn
    ├── LevelSelect.tscn
    ├── Story.tscn
    ├── Battle.tscn
    └── Victory.tscn
```

---

## 🃏 Card System

Every card has these key fields (defined in `CardDatabase.gd`):

| Field | Purpose |
|---|---|
| `effectiveness` | Dictionary mapping threat type → damage. High value = right card! |
| `effects` | `{damage, shield, draw, heal}` secondary effects |
| `proto_comment` | PROTO's dialogue for effective / neutral / trap plays |
| `tooltip` | Real-world security tip shown on hover |
| `is_trap` | If `true`, card represents a bad habit and hurts the player |

### Card Types
| Type | Colour | Role |
|---|---|---|
| Counter | 🔴 Red | Directly fights the specific threat |
| Prevention | 🔵 Blue | Blocks or reduces incoming damage |
| Detection | 🟡 Yellow | Reveals info; draws extra cards |
| Recovery | 🟢 Green | Heals HP; removes debuffs |
| Trap | 🟣 Purple | Bad habits — hurts the player! |

### How Damage Works
```
damage_dealt = card.effectiveness[enemy.threat_type]
             OR card.effectiveness["default"]   (fallback)
```
A card like "Report SMS" deals **20 damage** against a Smishing enemy,
but only **5 damage** against a Phishing enemy — because it's still
useful but not the *ideal* countermeasure.

This teaches players through natural feedback: right choice = visible reward.

---

## ⚔️ Battle Flow

```
Player Turn:
  1. Draw 5 cards (up to hand limit of 7)
  2. Gain 3 ⚡ Energy
  3. Play cards (1–2 energy each)
  4. Click "End Turn"

Enemy Turn:
  1. Enemy executes next attack from its pattern array
  2. Damage applied (reduced by Shield if any)
  3. PROTO explains the attack in plain English
  4. After ~1 second → back to Player Turn

Win condition:  Enemy HP reaches 0
Lose condition: Player HP reaches 0
```

---

## 🌍 The 8 Levels

| # | Threat | Key Learning | Difficulty |
|---|---|---|---|
| 1 | Smishing | Don't click SMS links; report to 7726 | Beginner |
| 2 | Phishing | Check URLs; verify senders; use password managers | Beginner |
| 3 | Brute Force | Strong unique passwords; MFA; account lockout | Intermediate |
| 4 | Social Engineering | Verify identity; never share passwords; official callback | Intermediate |
| 5 | Ransomware | 3-2-1 backups; disconnect network; don't pay | Advanced |
| 6 | SQL Injection | Input validation; prepared statements; least privilege | Advanced |
| 7 | Man-in-the-Middle | HTTPS; VPN on public WiFi; certificate warnings | Advanced |
| 8 | DDoS | CDN protection; rate limiting; incident response plan | Expert |

---

## ➕ Adding New Levels & Cards

### Add a new card (in `CardDatabase.gd`):
```gdscript
_card(
    "my_card_id",          # unique string ID
    "Card Display Name",   # shown on card
    "Short description.",  # 1 sentence on the card
    TYPE_COUNTER,          # TYPE_COUNTER / PREVENTION / DETECTION / RECOVERY / TRAP
    1,                     # energy cost (1 or 2)
    {                      # effectiveness per threat type
        "smishing": 18,
        "phishing": 10,
        "default":  3
    },
    {"damage":18, "shield":0, "draw":0, "heal":0},   # secondary effects
    {
        "effective": "PROTO says when this works well!",
        "neutral":   "PROTO says when it's only okay.",
        "trap":      ""   # only for trap cards
    },
    "Real-world tip shown in tooltip on hover.",
    false   # is_trap — set true for bad habit cards
)
```

### Add a new level (in `LevelDatabase.gd`):
```gdscript
levels[9] = {
    "id": 9,
    "name": "Zero-Day Exploit",
    "subtitle": "Unknown Vulnerability",
    "threat_type": "zero_day",   # must match effectiveness keys in cards
    "difficulty": "Expert",
    "difficulty_color": Color(1.0, 0.15, 0.15),
    "icon": "🔓",
    "enemy": {
        "name": "Zero-Day Bot",
        "description": "Exploiting an unknown software vulnerability.",
        "health": 130,
        "base_attack": 20,
        "defense": 18,
        "attack_pattern": ["exploit", "escalate", "exploit"],
        "attacks": {
            "exploit": {
                "damage": 20,
                "message": "Unknown vulnerability exploited!",
                "proto": "Patch quickly and monitor for anomalies."
            },
            "escalate": {
                "damage": 25,
                "message": "Privilege escalation in progress!",
                "effect": "drain_card",
                "proto": "Least privilege limits damage from escalation."
            }
        },
        "color": Color(0.9, 0.0, 0.5)
    },
    "story": [
        "⚠️ ZERO-DAY ALERT!",
        "A vulnerability was discovered in software you use...",
        # ... more story lines
    ],
    "starting_deck": ["security_patches", "waf", ...],
    "available_cards": ["security_patches", "waf", ...],
    "victory_message": "Zero-day patched! ...",
    "defeat_message": "Exploited. Apply patches immediately ...",
    "learning_summary": "ZERO-DAY: Keep software updated ...",
    "tip": "💡 Enable automatic updates everywhere!"
}
```
Then update `TOTAL_LEVELS = 9` at the top of `LevelDatabase.gd`.

---

## 🎨 Visual Customisation

All UI is **code-driven** in GDScript — no external assets needed.
To add sprites/art, replace the `ColorRect` placeholders in `BattleScene.gd`
with `Sprite2D` or `TextureRect` nodes and assign your textures.

For fonts: add a `.ttf` file to the project and use:
```gdscript
label.add_theme_font_override("font", load("res://fonts/MyFont.ttf"))
```

---

## 💾 Save System

Progress is saved automatically to `user://netwars_save.dat` (JSON format) after:
- Completing a level
- Unlocking the next level
- Updating score

To find save file location: **Project → Open User Data Folder** in the Godot editor.

---

## 🔊 Adding Audio (Optional)

The game has no audio yet. To add sound:
1. Create `scripts/autoload/AudioManager.gd` as an autoload
2. Use `AudioStreamPlayer` nodes for background music and SFX
3. Call `AudioManager.play_sfx("card_play")` from `BattleScene.gd`

---

## 📚 Educational Philosophy

This game follows these principles:

1. **Learning through consequence** — Wrong cards deal less damage; trap cards
   hurt the player. Failure teaches, not just victory.

2. **Contextual explanation** — PROTO explains *why* each defence works
   immediately after the player makes a choice, reinforcing the connection.

3. **Real-world actionability** — Every tooltip gives a specific, actionable
   step the player can take today (e.g. "Forward spam to 7726").

4. **Non-technical language** — All enemy descriptions, story lines, and PROTO
   dialogue avoid jargon and use plain everyday language.

5. **Progressive difficulty** — Levels escalate from personal threats
   (smishing, phishing) through technical threats (SQL injection, DDoS),
   matching the player's growing knowledge.

---

## 🤝 Contributing / Extending

This project is designed to be extended:
- Add more levels for new threat types (credential stuffing, deepfake scams,
  IoT vulnerabilities, insider threats, etc.)
- Localise PROTO's dialogue into other languages
- Add animated card effects using Godot's `Tween` system
- Add a "Campaign Mode" with persistent deck-building between levels
- Add multiplayer co-op for classroom use

---

*Built with Godot 4 — Free and Open Source Game Engine*
*Educational content based on NIST, OWASP, and SANS security frameworks*
