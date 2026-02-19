# RoEQ

A [Windower 4](http://www.windower.net/) addon for Final Fantasy XI that lets you accept or remove individual Records of Eminence objectives by quest ID, and echoes the ID whenever you accept a quest manually through the game UI.

**Author:** Khudzu
**Version:** 1.0
**Command:** `roeq`

---

## Commands

| Command | Description |
|---|---|
| `roeq setq <id>` | Accept a single RoE objective by its numeric quest ID |
| `roeq removeq <id>` | Remove a single RoE objective by its numeric quest ID |
| `roeq help` | Display the in-game command list |

### Examples

```
roeq setq 1234
roeq removeq 1234
```

---

## Manual Accept Detection

Whenever you accept a RoE objective through the game UI (not via this addon), the quest ID will be printed to the chat log. This makes it easy to discover IDs for quests you want to track.

---

## Notes

- `setq` will silently do nothing if the quest is already active, already completed, or falls in the reserved daily/weekly objective ID range (4008–4021).
- `removeq` will silently do nothing if the provided ID is not a valid number.
- Quest IDs can be discovered by accepting objectives manually and reading the ID from the chat log output.

Some of this code was borrowed from the [ROE](https://github.com/Windower/Lua/blob/dev/addons/roe/roe.lua) plugin by Cair.

If anyone has a list of all RoE quest ids please let me know and I can add them to this project. This plugin could be used to build this list by going through each quest and manually accepting. Since the id is printed note can be taken that way