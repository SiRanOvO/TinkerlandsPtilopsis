# Ptilopsis: Among the Clouds

[简体中文](../README.md) · **English** · [Download the mod](https://github.com/SiRanOvO/TinkerlandsPtilopsis/releases/latest) · [Release notes](https://github.com/SiRanOvO/TinkerlandsPtilopsis/releases) · [Credits](CREDITS.md)

This mod brings Ptilopsis to Tinkerlands in her *Among the Clouds* outfit from *Arknights*. Special thanks to **Sheiny** for sharing the pixel art that inspired Ptilopsis’s portrait.

Ptilopsis travels with you through caves, aboard ships and across islands. She can attack nearby enemies with her zither. When you drop to half health, she stops attacking to heal you.

**Version 1.2.0 · Single-player only.** Tested on the Steam public release of Tinkerlands 0.4.2.1. You cannot summon Ptilopsis in multiplayer. The mod runs on its own. Optional integrations let you look up training materials with [JEI](https://github.com/SiRanOvO/TinkerlandsJustEnoughItems/releases/latest) and adjust chat and voice settings with [SiRan’s QoL](https://github.com/SiRanOvO/TinkerlandsQualityOfLife/releases/latest).

<p align="center">
  <img src="https://github.com/SiRanOvO/TinkerlandsPtilopsis/releases/download/v1.0.1/summon-token.gif" width="720" alt="Using Ptilopsis's Token opens the book and summons Ptilopsis in a ring of blue light">
</p>

## Installation and first summon

1. Close Tinkerlands, download [`Ptilopsis_Among_the_Clouds_1.2.0.zip`](https://github.com/SiRanOvO/TinkerlandsPtilopsis/releases/download/v1.2.0/Ptilopsis_Among_the_Clouds_1.2.0.zip) and put it in the game's `mods` folder. Keep the ZIP intact. Repacking can break voice playback.
2. Craft **Ptilopsis's Token** at a **Working Table**. With JEI installed, search for `Ptilopsis` to view the recipe.
3. Put the book on your hotbar, select it and use it once. Ptilopsis follows you even when you switch to a weapon. She needs no housing. Use the same book again to dismiss her. The token stays in your inventory.

| Ingredient | Quantity | Where to look |
| --- | ---: | --- |
| Stack of Books | 1 | Carpenter or Librarian |
| Mineral Silk | 4 | Spider Mini |
| Gold Ingot | 2 | Smelt gold ore |
| Rune Shard | 3 | Mimic |
| HP Potion | 3 | Potions |
| MP Potion | 3 | Potions |

When upgrading, remove the old `TrailCompanion` or `Ptilopsis_Among_the_Clouds` ZIP first. Keep only one copy. Existing tokens still work. Previously crafted question-mark items are not converted into tokens.

## Tactics and healing

Walk up to Ptilopsis and use the normal NPC interaction key. Choose **Engage** to let her attack nearby enemies in sight or **Heal only** to hold fire. Both modes heal automatically.

Ptilopsis takes no enemy damage while following you. She targets enemies within three tiles of you first, then bosses, then other enemies. Within each group she picks the enemy closest to you. Targets must be in her line of sight, less than 15 tiles from you and at most 18 tiles from her. With a steady target she fires a magic bolt about every 0.6 seconds.

Base damage is 20 plus 66% of your maximum HP. Unlocking Enkephalin adds 10%, then each mastery rank adds another 10 percentage points. Round the result to the nearest integer. At 500 maximum HP, this gives 350 initially, 385 when Enkephalin unlocks and 490 at M3. Bonuses, critical hits and enemy defence affect the damage dealt.

<p align="center">
  <img src="https://github.com/SiRanOvO/TinkerlandsPtilopsis/releases/download/v1.0.3/screenshot-conversation-en.png" width="840" alt="Ptilopsis's dialogue with the Engage, Heal only, Skills and Gift options">
</p>

When you are at **50% HP or less**, within range and in line of sight, the first note takes effect immediately. **Skills** shows both abilities. A check mark identifies the active one and the triangle beside Enkephalin shows its mastery rank.

| Amity and skill | Range | Notes | Total HP | Total MP | Cooldown |
| --- | ---: | --- | ---: | ---: | ---: |
| Below 60% · First aid | 7.5 tiles | 3 at 0.5 s intervals | 50% | 40% | 12 s |
| At least 60% · Enkephalin | 10 tiles | 12 at 0.3 s intervals | 70% | 55% | 16 s |
| Enkephalin M1 | 10 tiles | 13 at 0.3 s intervals | 80% | 65% | 14 s |
| Enkephalin M2 | 10 tiles | 14 at 0.3 s intervals | 90% | 75% | 12 s |
| Enkephalin M3 | 10 tiles | 20 at 0.25 s intervals | 100% | 90% | 10 s |

Percentages apply to your maximum HP and MP. Each total is rounded before it is split across the notes. **The first note of Enkephalin delivers a quarter of the cast’s total HP recovery.** The remaining notes share the rest. At 500 maximum HP, the first note at M3 restores up to 125 HP. First aid restores HP and MP on every note. Enkephalin restores MP every third note. Neither bar can exceed its maximum.

The first note locks on to you and starts the cooldown. You can dash, ride out of range or move behind a wall in the same area without losing the remaining notes. Dismissal, changing areas or player death interrupts the cast. Resummoning her, reloading a save or training a skill keeps its existing cooldown. Training during a performance affects the next cast.

<p align="center">
  <img src="https://github.com/SiRanOvO/TinkerlandsPtilopsis/releases/download/v1.1.0/screenshot-skills-en.png" width="840" alt="Hovering over Enkephalin in Skills shows the effects and materials for Mastery 1">
</p>

## Gifts, the Codex and training

After your first summon, open the NPC tab in the **Codex** and select Ptilopsis to see her amity and gift preferences. Undiscovered items may appear as question marks. You can still view her entry after dismissing her.

Select **Gift** during a conversation, put one item in the gift box and confirm. The usual daily gift limit applies.

| Preference | Items | Default amity change |
| --- | --- | ---: |
| Likes | Life Flower, Stack of Books, Circuitry Piece, Cake, Golden Crab | +7 |
| Dislikes | Bomb, Poison Stem, Cursed Cloth, Dubious Food | −7 |
| Neutral | Other eligible gifts | +3 |

If you enable **Five Gift Amity** in SiRan’s QoL, each accepted regular gift adds 20 points.

Open **Skills** and hover over **Enkephalin** to preview the next rank’s healing, cooldown, basic attack bonus and materials. The bonus is relative to her initial attack damage.

At **100% amity**, **Training** replaces **Gift**. The gift that reaches 100% does not count as a training session. Put the materials in your character’s inventory. Hover over **Training** for the same preview, then click the button to spend the full cost of one rank. All three sessions can take place on the same day. The button disappears at M3.

With **JEI** installed, move the pointer onto a material in either preview and click the row to see its recipe or where to find it. Click an ingredient to look it up in turn. Press Esc or click outside the window to go back. Looking up a material costs nothing. Tested with JEI 1.11.0.

<p align="center">
  <img src="https://github.com/SiRanOvO/TinkerlandsPtilopsis/releases/download/v1.1.0/screenshot-training-en.png" width="840" alt="Hovering over Training shows the healing, basic attack bonus and material counts for Mastery 2">
</p>

| Rank | Materials | Where to look |
| --- | --- | --- |
| M1 | 6 Circuitry Pieces, 3 Musical Potions | Guardian Robots drop Circuitry Pieces. Each Musical Potion takes 2 Golden Trumpets, 2 Green Neonshrooms and 1 Empty Bottle. |
| M2 | 8 Tricolor Crystals, 6 Spiritual Residues | Mine in the tricolor area or look for Rainbow Chests. Living Secrets, Biting Tomes and Living Enigmas can drop Spiritual Residue. |
| M3 | 1 Music Box, 1 Fire Gem, 1 Frost Gem, 1 Sparking Gem | Buy the Music Box from the Carpenter. The Red, Blue and Yellow Trichroma Ghosts drop the three gems respectively. |

The preview counts usable items only. A favorite stack or one with extra item data marks the whole row **Protected**. Put that stack in storage first. If any material is missing or protected, you keep all your materials.

## Gifts from Ptilopsis

At **100% amity**, Ptilopsis brings you a gift when you return together from the caves on your home island or sail home from another island. It goes straight into your inventory, even with chat off. If your inventory is full or a matching stack is protected, she holds on to the gift until you can take it.

She picks at random from 40 items, including matcha, carrot cake, potions, seeds, pearls and a penguin plushie. Finish the bookmark conversation to add a Stack of Books to the pool. She skips the last five items she gave you.

After each gift, Ptilopsis waits **15 to 30 minutes** before she can offer another. The wait varies and includes time offline. She’ll bring the next gift when you return together after that.

<p align="center">
  <img src="https://github.com/SiRanOvO/TinkerlandsPtilopsis/releases/download/v1.2.0/screenshot-present-en.png" width="840" alt="Ptilopsis gives you an Energy Drink aboard the ship on your return home">
</p>

## Dialogue and sound

Ptilopsis introduces herself in chat when you first summon her. If chat messages are disabled, she introduces herself the first time you speak in person.

Ptilopsis may greet you at dawn or dusk. She also reacts when you defeat a boss for the first time, when she treats you at critical HP and when you meet again after respawning. With chat off, speak to her within a minute to catch her most recent greeting, victory remark or comment on your return.

At 60% amity or higher, casual conversations, greetings on resummoning and idle remarks each have a 10% chance to draw from four extra lines. They are available to everyone. Chat and in-person conversations share the last selection to avoid repeats. At full amity, chat with her on the surface of your home island to hear about tea and tuning her zither. If she falls asleep mid-sentence, she may pick up where she left off the next time you talk.

Seven Japanese recordings cover the introduction, assistant greeting, deep sleep, resummoning, healing, Heal only and Arts Unit activation. Other lines appear as text. Ptilopsis follows you silently. Background music softens while she speaks and fades back in afterwards. Each recorded line finishes and leaves a one-second gap. Commands still take effect immediately. Additional sounds during that interval are skipped.

With SiRan’s QoL, open **Main menu → Mod Settings → Ptilopsis**. Preferences are saved locally in `Ptilopsis.ini`. The mod uses Simplified Chinese in either Chinese setting and English in all other languages.

- **Voice volume** defaults to 70. Set it to zero to mute playback immediately. The slider needs QoL 1.6.0 or later.
- Turn off **Chat messages** to hide Ptilopsis’s lines in chat. You can still speak to her in person.
- **Companion voice** controls automatic voice lines while travelling, fighting and healing. Both switches default to on. When upgrading, Companion voice starts with your previous chat setting. You can change them independently.

## Saves and recovery

Your character saves whether Ptilopsis is following you, her tactics, introduction, mastery rank, healing cooldown and progress in the bookmark conversation. Your save also keeps any gift she’s holding for you, the next gift time and the last five gifts you received. The game manages amity and daily gifts.

If the latest companion record is missing or damaged, the mod automatically recovers the previous valid record of the same format when loading the character. Progress returns to that point. The next normal game save writes the restored state to disk. If both records are unreadable or the format is incompatible, the token displays a warning and leaves the records untouched. Keep a copy of your character file before checking your backups or switching to a compatible mod version. The internal backup lives in the same character file and cannot recover the entire file if it is lost.

[Build from source](BUILD.md)
