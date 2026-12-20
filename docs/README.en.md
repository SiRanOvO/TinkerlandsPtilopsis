# Ptilopsis: Among the Clouds

[简体中文](../README.md) · **English** · [Download the mod](https://github.com/SiRanOvO/TinkerlandsPtilopsis/releases/latest) · [Release notes](RELEASE-NOTES.md) · [Credits](CREDITS.md)

This mod is inspired by Ptilopsis’s *Among the Clouds* outfit in *Arknights*.

Ptilopsis travels with you through caves, aboard ships and across islands. She can attack nearby enemies with her zither. When you drop to half health, she stops attacking to heal you.

**Version 1.0.0 · Single-player only.** Tested on Tinkerlands 0.4.2.1, Steam public build. You cannot summon Ptilopsis in multiplayer. The mod runs on its own. JEI and SiRan’s QoL are optional.

<p align="center">
  <img src="https://github.com/SiRanOvO/TinkerlandsPtilopsis/releases/download/v1.0.0/summon-token.gif" width="720" alt="Using Ptilopsis's Token opens the book and summons Ptilopsis in a ring of blue light">
</p>

## Installation and first summon

1. Close Tinkerlands, download [`Ptilopsis_Among_the_Clouds_1.0.0.zip`](https://github.com/SiRanOvO/TinkerlandsPtilopsis/releases/download/v1.0.0/Ptilopsis_Among_the_Clouds_1.0.0.zip) from [GitHub Releases](https://github.com/SiRanOvO/TinkerlandsPtilopsis/releases/latest) and put it in the game's `mods` folder. Keep the ZIP intact. Repacking can break voice playback.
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

If you used a test build, remove the old `TrailCompanion` or `Ptilopsis_Among_the_Clouds` ZIP first. Keep only one copy. Existing tokens still work.

## Tactics and healing

Walk up to Ptilopsis and use the normal NPC interaction key. Choose **Engage** to let her attack nearby enemies in sight or **Heal only** to hold fire. Both modes heal automatically.

<p align="center">
  <img src="https://github.com/SiRanOvO/TinkerlandsPtilopsis/releases/download/v1.0.0/screenshot-conversation-en.png" width="840" alt="Ptilopsis's dialogue with the Engage, Heal only, Skills and Gift options">
</p>

When you are at **50% HP or less**, within range and in line of sight, the first note takes effect immediately. **Skills** shows both abilities. A check mark identifies the active one and the triangle beside Enkephalin shows its mastery rank.

| Amity and skill | Range | Notes | Total HP | Total MP | Cooldown |
| --- | ---: | --- | ---: | ---: | ---: |
| Below 60% · First aid | 7.5 tiles | 3 at 0.75 s intervals | 15% | 15% | 20 s |
| At least 60% · Enkephalin | 10 tiles | 12 at 0.5 s intervals | 30% | 20% | 30 s |
| Enkephalin M1 | 10 tiles | 13 at 0.5 s intervals | 32.5% | 20% | 27 s |
| Enkephalin M2 | 10 tiles | 14 at 0.5 s intervals | 35% | 20% | 23 s |
| Enkephalin M3 | 10 tiles | 20 at 0.4 s intervals | 50% | 30% | 20 s |

Percentages apply to your maximum HP and MP. Healing is rounded once, then spread across the notes. First aid restores MP on every note. Enkephalin restores it every third note. Each MP pulse restores 5% of your maximum MP, rounded to at least one point. Neither bar can exceed its maximum.

The cooldown starts on the first note. Dismissing Ptilopsis, changing areas, moving out of range or breaking line of sight interrupts the remaining notes. Resummoning her, reloading a save or training a skill keeps its existing cooldown. Training during a performance affects the next cast.

<p align="center">
  <img src="https://github.com/SiRanOvO/TinkerlandsPtilopsis/releases/download/v1.0.0/screenshot-skills-en.png" width="840" alt="The Skills page shows First aid and the active Enkephalin skill at Mastery 3">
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

At **100% amity**, **Training** replaces **Gift**. The gift that reaches 100% does not count as a training session. Put the materials in your character's inventory. Hover over Training to compare the amounts you have with the amounts required. Each click spends the full cost of one rank. All three sessions can take place on the same day. The button disappears at M3.

<p align="center">
  <img src="https://github.com/SiRanOvO/TinkerlandsPtilopsis/releases/download/v1.0.0/screenshot-training-en.png" width="840" alt="At full amity, hovering over Training previews the effects and materials for Mastery 2">
</p>

| Rank | Materials | Where to look |
| --- | --- | --- |
| M1 | 6 Circuitry Pieces, 3 Musical Potions | Guardian Robots drop Circuitry Pieces. Each Musical Potion takes 2 Golden Trumpets, 2 Green Neonshrooms and 1 Empty Bottle. |
| M2 | 8 Tricolor Crystals, 6 Spiritual Residues | Mine in the tricolor area or look for Rainbow Chests. Living Secrets, Biting Tomes and Living Enigmas can drop Spiritual Residue. |
| M3 | 1 Music Box, 1 Fire Gem, 1 Frost Gem, 1 Sparking Gem | Buy the Music Box from the Carpenter. The Red, Blue and Yellow Trichroma Ghosts drop the three gems respectively. |

If any matching material is marked as a favorite or carries extra item data, put that stack in storage first. Training will not take the remaining materials if anything is missing.

## Dialogue and sound

Ptilopsis introduces herself in chat when you first summon her. If chat messages are disabled, you will hear her introduction the first time you speak in person.

At 60% amity or higher, casual conversations, greetings on resummoning and idle remarks each have a 10% chance to draw from four extra lines. They are available to everyone. Chat and in-person conversations share the last selection to avoid repeats. The introduction, travel, combat, healing and gift reactions keep their dedicated lines.

Seven Japanese recordings cover the introduction, assistant greeting, deep sleep, resummoning, healing, Heal only and Arts Unit activation. Other interactions use short cues. Each recorded line finishes and leaves a one-second gap. Commands still take effect immediately. Additional sounds during that interval are skipped.

With SiRan’s QoL, open **Main menu → Mod Settings → Ptilopsis**. Voice volume defaults to 45. Setting it to zero mutes playback immediately. Turning off chat messages keeps in-person dialogue available. The volume slider needs QoL 1.6.0 or later. Both preferences are saved locally in `Ptilopsis.ini`. The mod uses Simplified Chinese in either Chinese setting and English in all other languages.

## Saves and recovery

Your character keeps the following state, tactics, introduction, mastery rank and healing cooldown. The game manages amity and daily gifts.

If the latest companion record is missing or damaged, the mod automatically recovers the previous valid record of the same format when loading the character. Progress returns to that point. The next normal game save writes the restored state to disk. If both records are unreadable or the format is incompatible, the token displays a warning and leaves the records untouched. Keep a copy of your character file before checking your backups or switching to a compatible mod version. The internal backup lives in the same character file and cannot recover the entire file if it is lost.

[Build from source](BUILD.md)
