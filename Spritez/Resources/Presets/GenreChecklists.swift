import Foundation

enum GenreChecklists {

    static func checklist(for genre: GameGenre) -> [ChecklistCategory] {
        switch genre {
        case .platformer:     return platformer
        case .topDownRPG:     return topDownRPG
        case .dungeonCrawler: return dungeonCrawler
        case .puzzle:         return puzzle
        case .shootEmUp:      return shootEmUp
        }
    }

    // MARK: - Platformer

    private static let platformer: [ChecklistCategory] = [
        ChecklistCategory(name: "Characters", items: [
            item("Player — Idle",        1, 2,  "Weight on one foot, subtle breathing cycle"),
            item("Player — Walk",        1, 6,  "Contact → down → pass → up poses"),
            item("Player — Run",         2, 8,  "Faster cadence, forward lean"),
            item("Player — Jump (rise)", 1, 2,  "Anticipation crouch → launch"),
            item("Player — Fall",        1, 2,  "Arms out, slight forward tilt"),
            item("Player — Land",        1, 1,  "Squash frame, one frame only"),
            item("Player — Attack",      2, 4,  "Wind-up + hit + follow-through"),
            item("Player — Hurt",        1, 2,  "Flash white or stagger recoil"),
            item("Player — Death",       2, 6,  "Collapse or explosion sequence"),
            item("Enemy A — Idle+Walk",  1, 4,  "Simple 4-frame walk cycle"),
            item("Enemy B — Idle+Walk",  2, 4,  "Different silhouette to Enemy A"),
            item("Enemy C — Idle+Walk",  2, 4,  "Flying or ranged variant"),
            item("Boss — Full set",      3, 8,  "Idle, attack, hurt, death phases"),
        ]),
        ChecklistCategory(name: "Environment", items: [
            item("Ground tile — center",   1, 1, "Tileable; design with edges that connect"),
            item("Ground tile — edges",    1, 4, "Left, right, top-left, top-right corners"),
            item("Platform tile",          1, 1, "Thin floating platform, one tile tall"),
            item("BG layer 1 — sky/walls", 1, 1, "Far background, very simple"),
            item("BG layer 2 — midground", 2, 1, "Trees, buildings, slightly detailed"),
            item("BG layer 3 — foreground detail", 3, 1, "Parallax foreground props"),
            item("Hazard — spikes/lava",   1, 2, "Animated hazard that kills player"),
            item("Ladder or vine",         2, 2, "Vertical traversal object"),
            item("Decorative prop set",    3, 4, "Crates, barrels, mushrooms, etc."),
        ]),
        ChecklistCategory(name: "Objects", items: [
            item("Coin / collectible",    1, 4,  "4-frame spin animation"),
            item("Health pickup",         1, 2,  "Heart or potion, idle + collect"),
            item("Weapon / power-up",     2, 2,  "Glowing idle state"),
            item("Chest — closed+open",   2, 4,  "2 frames each state"),
            item("Door — closed+open",    2, 4,  "Transition animation optional"),
            item("Checkpoint flag",       2, 4,  "Inactive grey → active color"),
        ]),
        ChecklistCategory(name: "UI & HUD", items: [
            item("Health bar / hearts",   1, 1, "Full, half, empty states"),
            item("Score / coin font",     1, 1, "Full 0–9 digit set + symbols"),
            item("Pause menu bg",         2, 1, "Semi-transparent overlay"),
            item("Button icons",          2, 4, "Jump, attack, menu icons"),
            item("Game over screen",      2, 1, "Text area + background"),
            item("Title screen",          3, 1, "Logo + background"),
        ]),
        ChecklistCategory(name: "Effects", items: [
            item("Jump dust puff",     1, 3, "Rises and fades"),
            item("Landing impact",     1, 3, "Expands outward quickly"),
            item("Hit / impact spark", 1, 4, "Radiating lines or stars"),
            item("Coin collect burst", 2, 4, "Sparkle ring"),
            item("Death explosion",    2, 6, "Expands then disappears"),
        ]),
    ]

    // MARK: - Top-Down RPG

    private static let topDownRPG: [ChecklistCategory] = [
        ChecklistCategory(name: "Characters", items: [
            item("Player — Walk (4 dirs)",     1, 12, "3 frames × 4 directions (down/up/left/right)"),
            item("Player — Idle (4 dirs)",     1, 4,  "Facing sprite per direction"),
            item("Player — Attack (2 dirs)",   2, 6,  "Sword/staff swing"),
            item("Player — Hurt",              1, 2,  "Flash/recoil"),
            item("NPC — Villager walk",        1, 8,  "Simple 2-dir walk cycle"),
            item("NPC — Merchant idle",        2, 2,  "Subtle animation"),
            item("Enemy — Slime/basic",        1, 4,  "Bounce cycle"),
            item("Enemy — Guard walk",         2, 8,  "4-dir patrol"),
            item("Boss — Full set",            3, 10, "Idle, charge, attack, die"),
        ]),
        ChecklistCategory(name: "Environment", items: [
            item("Grass tile",            1, 1, "Base ground"),
            item("Dirt path tile",        1, 2, "Straight + corner variants"),
            item("Water tile",            2, 4, "Animated shimmer"),
            item("Tree — trunk+crown",    1, 2, "Separate layers for depth"),
            item("Building exterior",     1, 4, "Wall tile, door, window"),
            item("Interior floor tile",   2, 1, "Wood or stone"),
            item("Interior wall tile",    2, 1, "Seamless pattern"),
            item("Transition stairs/door",2, 2, "Entry/exit markers"),
        ]),
        ChecklistCategory(name: "Objects", items: [
            item("Chest — closed+open", 1, 4, "Treasure chest"),
            item("Item — key",          1, 1, "Collectible key"),
            item("Item — potion",       1, 2, "Health/mana restore"),
            item("Item — weapon",       2, 1, "Sword, staff, bow sprite"),
            item("Campfire",            2, 4, "4-frame flame loop"),
            item("Sign / notice board", 2, 1, "Interactable prop"),
        ]),
        ChecklistCategory(name: "UI & HUD", items: [
            item("HP / MP bars",        1, 1, "Horizontal fill bars"),
            item("Mini-map frame",      2, 1, "HUD overlay panel"),
            item("Dialogue box",        1, 1, "Text background panel"),
            item("Inventory grid cell", 2, 1, "Item slot tile"),
            item("Menu cursor",         2, 2, "Pointing hand or arrow"),
        ]),
        ChecklistCategory(name: "Effects", items: [
            item("Spell cast burst",   2, 6, "Expanding ring"),
            item("Levelup aura",       3, 6, "Rising stars"),
            item("Hit flash",          1, 2, "White flash overlay"),
            item("Foot steps dust",    2, 3, "Tiny puff per step"),
        ]),
    ]

    // MARK: - Dungeon Crawler

    private static let dungeonCrawler: [ChecklistCategory] = [
        ChecklistCategory(name: "Characters", items: [
            item("Player — Idle",       1, 2, "Torch glow flicker optional"),
            item("Player — Walk",       1, 4, "4-dir or 8-dir set"),
            item("Player — Attack",     1, 4, "Melee swing"),
            item("Player — Death",      2, 6, "Crumple sequence"),
            item("Skeleton — Idle",     1, 2, "Rattle animation"),
            item("Skeleton — Walk",     1, 4, "Bone-clacking walk"),
            item("Slime — Idle+Split",  1, 4, "Wobble; splits into 2 on death"),
            item("Ghost — Float",       2, 4, "Ghostly weave"),
            item("Boss — 3 phases",     3,12, "Phase 1/2/3 art variants"),
        ]),
        ChecklistCategory(name: "Dungeon Tiles", items: [
            item("Floor tile",          1, 1, "Stone floor, seamless"),
            item("Wall tile — front",   1, 1, "Front-facing wall face"),
            item("Wall tile — top",     1, 1, "Top cap for wall"),
            item("Door — wood",         1, 4, "Closed + open"),
            item("Pit / void tile",     2, 1, "Black with subtle edge"),
            item("Lava / acid pool",    2, 4, "Animated bubbling"),
            item("Pressure plate",      2, 2, "Up + depressed"),
            item("Spike trap",          1, 4, "Extend + retract"),
            item("Torch wall prop",     1, 4, "Flame flicker"),
        ]),
        ChecklistCategory(name: "Objects", items: [
            item("Chest — plain/magic", 1, 4, "Rarity tiers via color"),
            item("Potion — health/mp",  1, 2, "Glowing liquid"),
            item("Scroll",              2, 1, "Rolled parchment"),
            item("Keystone",            2, 2, "Magical rune key"),
            item("Altar",               3, 2, "Idle + activated"),
        ]),
        ChecklistCategory(name: "UI & HUD", items: [
            item("HP / MP orbs",        1, 4, "Circular fill animation"),
            item("Turn counter icon",   1, 1, "Hourglass or clock"),
            item("Inventory screen",    2, 1, "Grid panel background"),
            item("Floor depth display", 2, 1, "B1, B2 … indicator"),
        ]),
        ChecklistCategory(name: "Effects", items: [
            item("Magic projectile",   1, 4, "Ball of light"),
            item("Explosion",          1, 6, "Expanding ring + fade"),
            item("Heal sparkle",       2, 4, "Rising green stars"),
            item("Unlock burst",       2, 4, "Key + shine"),
        ]),
    ]

    // MARK: - Puzzle

    private static let puzzle: [ChecklistCategory] = [
        ChecklistCategory(name: "Game Pieces", items: [
            item("Tile A — base",        1, 1, "Primary interactive tile"),
            item("Tile B — variant",     1, 1, "Secondary tile type"),
            item("Tile C — special",     2, 1, "Power-up or wild tile"),
            item("Tile — locked state",  2, 2, "Locked + unlock animation"),
            item("Tile — match burst",   1, 4, "Pop / explode on match"),
            item("Board background",     1, 1, "Grid background"),
            item("Board border set",     1, 4, "Corners + edges"),
        ]),
        ChecklistCategory(name: "Characters / Mascots", items: [
            item("Player character idle",2, 2, "Reaction mascot"),
            item("Happy reaction",       2, 3, "Win / combo"),
            item("Sad reaction",         2, 3, "Lose / timeout"),
        ]),
        ChecklistCategory(name: "UI & HUD", items: [
            item("Score display panel",  1, 1, "Number panel"),
            item("Timer / progress bar", 1, 1, "Countdown display"),
            item("Level complete banner",1, 1, "Star or trophy display"),
            item("Level fail overlay",   1, 1, "Dim overlay + text"),
            item("Button — play/retry",  1, 2, "Normal + pressed states"),
            item("Star rating — 1/2/3",  2, 3, "Three star variants"),
        ]),
        ChecklistCategory(name: "Effects", items: [
            item("Combo text burst",     1, 4, "x2, x3, … pop"),
            item("Confetti particle",    2, 4, "Small colorful shreds"),
            item("Shockwave ring",       2, 4, "Expand + fade ring"),
        ]),
    ]

    // MARK: - Shoot 'Em Up

    private static let shootEmUp: [ChecklistCategory] = [
        ChecklistCategory(name: "Ships & Characters", items: [
            item("Player ship — idle",    1, 2, "Engine glow throb"),
            item("Player ship — tilt L/R",2, 2, "Bank left and right"),
            item("Player ship — shield",  2, 4, "Shield bubble flicker"),
            item("Player death",          1, 6, "Explosion sequence"),
            item("Enemy — fighter",       1, 2, "Basic enemy ship"),
            item("Enemy — cruiser",       2, 2, "Larger slow ship"),
            item("Enemy — bomber",        2, 4, "Drops pattern shots"),
            item("Boss ship — phase 1",   2, 4, "Main body"),
            item("Boss ship — phase 2",   3, 4, "Damaged variant"),
        ]),
        ChecklistCategory(name: "Projectiles", items: [
            item("Player bullet — basic", 1, 1, "Fast narrow shot"),
            item("Player bullet — spread",2, 2, "Wider angled shot"),
            item("Player laser",          2, 2, "Continuous beam"),
            item("Enemy bullet — basic",  1, 1, "Contrasting color to player"),
            item("Enemy bullet — aimed",  2, 2, "Tracking shot variant"),
            item("Boss projectile",       2, 4, "Larger scary shots"),
        ]),
        ChecklistCategory(name: "Environment", items: [
            item("Scrolling BG — space",  1, 1, "Star field or sky"),
            item("BG layer 2 — nebula",   2, 1, "Slower parallax cloud"),
            item("Asteroid field tiles",  2, 4, "Rotating rocks"),
            item("Terrain side panel",    3, 1, "Ground or building scroll"),
        ]),
        ChecklistCategory(name: "Power-ups", items: [
            item("Speed boost",     2, 2, "Lightning bolt icon"),
            item("Spread shot",     2, 2, "Triple arrow icon"),
            item("Bomb",            2, 2, "Screen-clear bomb pickup"),
            item("Shield orb",      2, 2, "Orbiting bubble"),
            item("Score multiplier",3, 2, "Coin or star pickup"),
        ]),
        ChecklistCategory(name: "UI & HUD", items: [
            item("Lives indicator",    1, 1, "Mini ship icon × 3"),
            item("Score panel",        1, 1, "Top banner display"),
            item("Boss health bar",    2, 1, "Distinctive bar style"),
            item("Stage clear banner", 2, 1, "Mission complete card"),
            item("Game over screen",   1, 1, "Score tally overlay"),
        ]),
        ChecklistCategory(name: "Effects", items: [
            item("Player bullet trail",  1, 2, "Glowing wake"),
            item("Enemy explosion",      1, 6, "Debris shards"),
            item("Player explosion",     1, 8, "Bigger + slower"),
            item("Thruster exhaust",     2, 4, "Engine flame"),
            item("Pickup sparkle",       2, 4, "Power-up collect burst"),
            item("Screen shake pulse",   3, 2, "Flash frame for hit"),
        ]),
    ]

    // MARK: - Helper

    private static func item(_ name: String, _ tier: Int, _ frames: Int, _ notes: String) -> ChecklistItem {
        let category = "" // category set at the ChecklistCategory level; not needed per-item
        return ChecklistItem(name: name, category: category, tier: tier,
                             recommendedFrames: frames, notes: notes)
    }
}
