# Sticks & Stones - Design Document

**Version:** 0.1 (DRAFT - Everything subject to change)
**Target Mode:** Multiplayer Domination
**Core Concept:** Primitive start -> Resource control warfare -> Escalation into armor

---

## 1. THE VISION

Every domination match starts the same way: two teams with nothing but boots and bolt-actions.
No tanks. No artillery. No air support. Just infantry fighting over dirt.

As teams capture and hold domination zones, they earn **Scrap** -- the only path to
better equipment. The more territory you control, the faster you escalate.

This creates three distinct phases in every match:

| Phase | Name | What's Happening |
|-------|------|-----------------|
| 1 | **Sticks & Stones** | Primitive infantry only. Bolt-action rifles, grenades, maybe bayonets. Raw positioning and tactics win. |
| 2 | **Scrap War** | Mid-tier unlocks start coming in. SMGs, MGs, mortars, light vehicles. Teams fight to control resource flow. |
| 3 | **Iron Rain** | Armor and advanced units hit the field. The team with better resource control has escalation advantage. |

The win condition remains standard domination ticket bleed.

---

## 2. HOW IT MAPS TO THE ENGINE

### 2.1 The "Scrap" Resource

**Reality check:** Gates of Hell does NOT support creating brand-new custom resource types
in multiplayer. The engine has fixed resource types: **MP (Manpower)** and **CP (Command Points)**.

**Our approach -- Repurpose + Rename:**

| Strategy | How |
|----------|-----|
| **Rename MP to "Scrap"** | Use localization files (`desc.lng` / `.pot` files) to rename "Manpower" to "Scrap" in all UI text |
| **Tie income to zone control** | Domination already generates resources from captured zones. We lean into this HARD by making zone income the primary/only source of Scrap |
| **Start with near-zero resources** | Set starting MP very low via lobby settings or game config. Players can only afford primitive units at match start |
| **Price primitive units dirt-cheap** | Basic rifle infantry costs almost nothing, so you can field them immediately |
| **Price advanced units sky-high** | Tanks and elite units cost massive amounts of Scrap, requiring sustained zone control to afford |

This way, "Scrap" isn't a new resource -- it's Manpower wearing a trench coat. But to the
player, the experience is identical to what you described.

### 2.2 Unit Timer Gating (Escalation Pacing)

The game has a **Unit Timer Factor** that controls how long before units unlock.
Combined with the **war period system** (early/mid/late), we can create hard time gates:

| Phase | Time Window | What Unlocks |
|-------|-------------|-------------|
| Phase 1 | 0:00 - ~5:00 | Primitive infantry only (early-war loadouts, stripped down) |
| Phase 2 | ~5:00 - ~12:00 | SMGs, MGs, mortars, light vehicles, basic AT |
| Phase 3 | ~12:00+ | Medium/heavy armor, artillery, elite infantry |

The exact timing is controlled via the unit `.set` files in `set/multiplayer/units/`.

### 2.3 Unit Availability (Mirror Faction)

Using `units_ger.set` (the ONLY unit file for v0.1), we control:

- **Which units exist** in the call-in menu
- **What they cost** (Scrap/MP)
- **Their cooldown delay** (`cd()` = seconds before the unit unlocks)
- **Phase gating** (Phase 1: cd=0, Phase 2: cd=300-600, Phase 3: cd=900+)
- No doctrines for v0.1 -- the phase system IS the progression

Both teams select Germany in the lobby for perfect mirror balance.

### 2.4 Downgraded Loadouts (Primitive Phase)

Using the **breed system** (`set/breed/mp/`), we create stripped-down infantry:

**Phase 1 "Primitive" breeds:**
- Bolt-action rifles only (K98, Mosin-Nagant)
- Reduced ammo counts
- No automatic weapons
- Basic grenades (maybe limited count)
- No AT weapons
- Minimal equipment (no binoculars, no radios)
- Could strip helmets and give side caps for visual distinction

**Phase 2 "Upgraded" breeds:**
- SMGs (MP40, PPSh)
- MG teams (MG42, DP-28)
- Basic AT (Panzerfaust, PTRD)
- Mortars
- Engineers with mines

**Phase 3 "Advanced" breeds:**
- Elite infantry with StG 44 / AVT-40
- Snipers
- Panzerschreck / flamethrower teams
- Officers with call-in abilities

### 2.5 Vehicle Escalation

Controlled via `.def` files in `entity/-vehicle/` and cost settings:

| Phase | Vehicles Available |
|-------|--------------------|
| Phase 1 | **NONE** -- Infantry only |
| Phase 2 | Light vehicles: Sdkfz 222, BA-64, halftracks. Maybe a light tank (Panzer II, T-60) |
| Phase 3 | Medium armor (Panzer IV, T-34), Heavy armor (Tiger, IS-2), SPGs, artillery |

---

## 3. FILE MAPPING

Here's exactly which game files control each feature:

### Unit Rosters & Costs (Mirror Faction - Germany only for v0.1)
```
mod/resource/set/multiplayer/units/late/units_ger.set      <- THE unit roster (both teams use this)
mod/resource/set/multiplayer/units/late/inf_ger.set        <- Infantry breed definitions
mod/resource/set/multiplayer/units/late/settings_inf.set   <- Infantry settings
```

### Infantry Loadouts & Breeds
```
mod/resource/set/breed/mp/ger/late/    <- German infantry (all phases use late-period breeds)
```
*Note: Soviet files are unused in v0.1 since both teams play as Germany.*

### Vehicle Stats (if modifying armor/weapons/ammo)
```
mod/resource/entity/-vehicle/ger/      <- German vehicle .def files
mod/resource/entity/-vehicle/rus/      <- Soviet vehicle .def files
```

### Localization (Rename MP to "Scrap", unit descriptions)
```
mod/localization/default/interface/text/desc/
  desc_breed_mp_ger.pot                <- German breed descriptions
  desc_breed_mp_rus.pot                <- Soviet breed descriptions
  desc_squad_ger.pot                   <- German squad names
  desc_squad_rus.pot                   <- Soviet squad names
```

### UI Art (portraits, icons)
```
mod/resource/interface/scene/portrait_squad/  <- Squad preview images
mod/resource/interface/scene/unit_icon/       <- Call-in menu icons
```

---

## 4. BALANCE PHILOSOPHY

### Resource Flow
- **Starting Scrap**: Very low (enough for 2-3 primitive squads)
- **Zone income**: Significant -- holding 3+ zones should feel like a noticeable advantage
- **Phase 2 unit cost**: ~3-5x a primitive squad
- **Phase 3 unit cost**: ~10-20x a primitive squad (tanks are a BIG investment)

### Infantry Balance (Phase 1)
- Fights should last longer (bolt-actions = lower DPS)
- Positioning and cover matter MORE because individual shots matter more
- Grenades become your "heavy weapon"
- Flanking and numbers advantage are critical

### Escalation Balance
- A team that dominates zones should escalate ~2-3 minutes faster
- But a team that's behind should still be able to "stall" with smart primitive play
- First tank on the field should be scary but not game-ending (AT infantry exists in Phase 2)

---

## 5. IMPLEMENTATION PRIORITY

### Sprint 1: Core Skeleton (IN PROGRESS)
- [x] Extract vanilla multiplayer unit files
- [x] Decide on mirror-faction approach (both teams = Germany)
- [x] Build `units_ger.set` with 3-phase cd() gating system
- [x] Copy vanilla `inf_ger.set` and `settings_inf.set` to mod folder
- [ ] Test in-game: Deploy mod, start domination, verify phase timing works
- [ ] Verify all breed references in units_ger.set resolve correctly
- [ ] Tune starting costs if Phase 1 squads are too expensive/cheap

### Sprint 2: Balance & Polish
- [ ] Playtest: Is Phase 1 long enough? Adjust cd() values if needed
- [ ] Playtest: Do Phase 2 units feel like a real power spike?
- [ ] Playtest: Are tanks appropriately terrifying and expensive?
- [ ] Adjust breed costs in `inf_ger.set` if individual soldier prices need tuning
- [ ] Test escalation pacing across multiple maps

### Sprint 3: Polish & Feel
- [ ] Localization: Rename MP to Scrap everywhere
- [ ] Create custom squad portraits
- [ ] Write unit descriptions that fit the Sticks & Stones theme
- [ ] Fine-tune all balance numbers
- [ ] Create a recommended lobby settings preset

### Sprint 4: Workshop Release
- [ ] Final testing across multiple maps
- [ ] Write Steam Workshop description
- [ ] Create preview images
- [ ] Publish (private first, then public)

---

## 6. MIRROR FACTION APPROACH (v0.1)

**Decision:** Both teams play as Germany. One unit tree, perfect balance.

### Why Mirror?
- **Perfect balance by default** -- no asymmetry complaints, ever
- **Half the maintenance** -- one set of files to tune, not two
- **Faster iteration** -- change one number, both teams feel it
- **Simpler testing** -- any imbalance is map/positioning, not faction

### How It Works
1. We only modify German unit files (`units_ger.set`, `inf_ger.set`)
2. Soviet files (`units_rus.set`, `inf_rus.set`) are left vanilla (ignored)
3. In the lobby, **both teams select Germany**
4. Later we can rename the faction via localization (e.g., "Scrappers")

### When to Split Factions
If the mod is successful and we want asymmetric factions later, we:
1. Copy the tuned German files as a base for Soviets
2. Swap weapon/vehicle references to Soviet equivalents
3. Keep costs and timings identical, vary only flavor
4. That's a v2.0 goal, not v0.1

---

## 7. OPEN QUESTIONS

Things to figure out as we go:

1. ~~**Factions**: Start with just Germany vs USSR?~~ **RESOLVED: Mirror faction, both play Germany**
2. ~~**Doctrines**: Keep, modify, or disable?~~ **RESOLVED: Stripped for v0.1, phase system replaces them**
3. **Map compatibility**: Does this work on all domination maps or do we need specific ones?
4. ~~**Engineer gameplay**: Phase 1 or Phase 2?~~ **RESOLVED: Phase 1 (engineers), Phase 2 (pioneers with mines/flamers)**
5. ~~**Officer units**: Phase 3 only?~~ **RESOLVED: Phase 3, cd=900**
6. **Lobby settings**: Can we bake recommended settings into the mod or does the host need a guide?
7. **Scrap rename scope**: Can we rename MP globally or only in specific UI contexts?
8. ~~**Team asymmetry**: Should escalation paths feel different?~~ **RESOLVED: Not in v0.1, mirror balance**

---

## 7. REFERENCE MODS TO STUDY

Download and look at the file structure of these Workshop mods for inspiration:

- **MACE** - Major overhaul mod, good reference for unit roster restructuring
- **Finnish Infantry Overhaul** (Workshop ID: 2875301257) - Clean file structure example
- **Any Conquest overhaul mod** - For research tree and unit gating patterns

---

*This is a living document. Update as decisions are made.*
