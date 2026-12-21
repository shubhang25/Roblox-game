# Roblox Arena Matchmaking Game (WIP)

A Roblox multiplayer arena combat framework written in Luau. It features pad-based matchmaking for **1v1, 2v2, and 3v3** duels, dynamic arena allocation, and persistent player stats powered by Roblox `DataStoreService`.

> **Status:** Work in Progress / Unfinished — core server-side matchmaking and leaderboard persistence scripts are implemented, with combat mechanics, UI, and a few bug fixes still pending.

---

## Features

- **Multi-Mode Matchmaking (`MatchmakingCore.lua`)**
  - Supports **1v1**, **2v2**, and **3v3** queues triggered by stepping onto dedicated lobby pads.
  - Distance-based queue validation (`PAD_RADIUS = 8` studs) runs every second to automatically drop players who walk away or disconnect.
  - Dynamic arena reservation using an `IsBusy` boolean attribute so multiple matches can run in parallel.
  - Win detection via `Humanoid.Died` connections, plus a configurable match timer (`Match_time_limit = 60` seconds) for draw handling.
  - Automatic post-match cleanup: disconnects event listeners, restores players to `MaxHealth`, teleports them back to `LobbySpawn`, and frees the arena.
- **Persistent Leaderboard (`LeaderboardManager.lua`)**
  - Initializes a `leaderstats` folder (`Wins` and `Kills`) for every player on join.
  - Loads player data from `DataStoreService` (`FighterData_v1`) using `pcall` error handling and `Player_<UserId>` keys.
  - Saves active players' stats during server shutdown via `game:BindToClose` with parallel `task.spawn` calls.

---

## Repository Structure

```text
.
├── LeaderboardManager.lua   # DataStore loading/saving and leaderstats setup
├── MatchmakingCore.lua      # Queue pads, arena allocation, and match lifecycle
└── README.md
```

---

## Required Roblox Studio Setup

Place both scripts in **ServerScriptService**, then build the following hierarchy in **Workspace**:

```text
Workspace
├── LobbySpawn                 (BasePart / SpawnLocation)
├── QueuePads                  (Folder)
│   ├── Pad1v1                 (BasePart)
│   ├── Pad2v2                 (BasePart)
│   └── Pad3v3                 (BasePart)
└── Arenas                     (Folder)
    ├── Arena1v1               (Model — Attribute: IsBusy = false)
    │   ├── Spawn1             (BasePart)
    │   └── Spawn2             (BasePart)
    ├── Arena2v2               (Model — Attribute: IsBusy = false)
    │   ├── T1_Spawn1          (BasePart)
    │   ├── T1_Spawn2          (BasePart)
    │   ├── T2_Spawn1          (BasePart)
    │   └── T2_Spawn2          (BasePart)
    └── Arena3v3               (Model — Attribute: IsBusy = false)
        ├── T1_Spawn1          (BasePart)
        ├── T1_Spawn2          (BasePart)
        ├── T1_Spawn3          (BasePart)
        ├── T2_Spawn1          (BasePart)
        ├── T2_Spawn2          (BasePart)
        └── T2_Spawn3          (BasePart)
```

> **Note:** You can add multiple arenas per mode (e.g., `Arena1v1_A`, `Arena1v1_B`) as long as each model's name contains the expected tag (`Arena1v1`, `Arena2v2`, or `Arena3v3`) and includes the boolean attribute `IsBusy` set to `false`.

To enable `DataStoreService` testing in Roblox Studio, turn on **Game Settings → Security → Enable Studio Access to API Services**.

---

## Configuration

Adjustable constants in `MatchmakingCore.lua`:

| Variable | Default | Description |
| :--- | :--- | :--- |
| `Match_time_limit` | `60` | Maximum match duration (seconds) before declaring a draw |
| `PAD_RADIUS` | `8` | Maximum distance (studs) from a queue pad before a player is removed from queue |

---

## Known Issues & To-Do

### Bugs in Current Scripts
- **`LeaderboardManager.lua`**
  - `kills.Name` is set to `"KIlls"` (typo with capital `I`), which mismatches `player.leaderstats.Kills.Value` in `BindToClose`.
- **`MatchmakingCore.lua`**
  - Syntax typo on `pad3v3`: `Workspace:WaitForChild(("QueuePads"):WaitForChild("Pad3v3"))` has an extra opening parenthesis.
  - Stray `-` character inside `start2v2Match`.
  - In the 1v1 matchmaking loop, `p2` is assigned `queue1v1[1]` instead of `queue1v1[2]`.
  - In `start1v1Match`, `hum2.Died` does not set `matchActive = false`.
  - In `start1v1Match`, the timeout branch calls `endMatch(player1, player2, arena, deathconnections)` instead of `endMatch({p1, p2}, arena, deathconnections)`.
  - `pad2v2.Touched` does not check `not table.find(queue3v3, player)`.

### Planned Features
- Save player data on `Players.PlayerRemoving` in addition to `BindToClose`.
- Track and increment `Kills` during matches.
- Add weapons/combat system and player HP/round UI.
- Add visual queue counters and match countdown timers in the lobby/HUD.
````[cite: 1, 2, 3]
