extends RefCounted
# Coordinates: ground/sections use 64 px tiles; shelf heights use pixels.
const Expedition = preload("res://scripts/expedition/catalog.gd")
const Expert = preload("res://scripts/expedition/expert.gd")
const FIRST_EXPEDITION = 100
const FIRST_EXPERT = 200
const FIRST_FLIGHT = 13
const FIRST_DIVE = 18
const FIRST_CITY = 23
const FIRST_JOURNEY = 28
const FIRST_TIDES = 78
const FIRST_GUSTS = 83
const FIRST_CURVES = 88
const Springs = preload("res://scripts/chapters/springs.gd")
const Wind = preload("res://scripts/chapters/wind.gd")
const Belts = preload("res://scripts/chapters/belts.gd")
const Lifts = preload("res://scripts/chapters/lifts.gd")
const Beams = preload("res://scripts/chapters/beams.gd")
const Moon = preload("res://scripts/chapters/moon.gd")
const Magnets = preload("res://scripts/chapters/magnets.gd")
const Switches = preload("res://scripts/chapters/switches.gd")
const Portals = preload("res://scripts/chapters/portals.gd")
const Shields = preload("res://scripts/chapters/shields.gd")
const Tides = preload("res://scripts/chapters/tides.gd")
const Gusts = preload("res://scripts/chapters/gusts.gd")
const Curves = preload("res://scripts/chapters/curves.gd")
const Rocks = preload("res://scripts/chapters/rocks.gd")
const Finale = preload("res://scripts/chapters/finale.gd")
const NAMES = ["Meadow postcard", "Amber dunes", "Violet summit", "Windmill heights", "Forest secrets", "Frost pass", "Lava workshop", "Home above the clouds", "Mushroom ravine", "Crimson orchard", "Crystal foundry", "Frozen causeway", "Starlight citadel", "Cloud runway", "Balloon windway", "Bee ridge", "Storm corridor", "Star harbor", "Coral shallows", "Shrimp lagoon", "Crab reef", "Tidal cavern", "Pearl trench", "Sunrise avenue", "Glass towers", "Market ring road", "Neon junction", "Midnight boulevard"] + Springs.NAMES + Wind.NAMES + Belts.NAMES + Lifts.NAMES + Beams.NAMES + Moon.NAMES + Magnets.NAMES + Switches.NAMES + Portals.NAMES + Shields.NAMES + Tides.NAMES + Gusts.NAMES + Curves.NAMES + Rocks.NAMES + Finale.NAMES + Expedition.NAMES + Expert.NAMES
const THEMES = ["grass", "sand", "purple", "grass", "grass", "snow", "stone", "purple", "grass", "sand", "stone", "snow", "purple", "grass", "sand", "grass", "stone", "purple", "sand", "sand", "sand", "stone", "purple", "stone", "stone", "stone", "stone", "stone"] + ["grass", "sand", "stone", "grass", "purple"] + ["grass", "sand", "grass", "grass", "purple"] + ["stone", "stone", "sand", "stone", "purple"] + ["stone", "stone", "stone", "purple", "stone"] + ["stone", "stone", "sand", "purple", "stone"] + ["stone", "stone", "purple", "stone", "purple"] + ["stone", "stone", "purple", "sand", "stone"] + ["stone", "purple", "stone", "sand", "purple"] + ["grass", "grass", "grass", "purple", "purple"] + ["stone", "stone", "sand", "purple", "stone"] + ["snow", "snow", "snow", "snow", "snow"] + ["grass", "grass", "stone", "purple", "stone"] + ["stone", "stone", "stone", "stone", "stone"] + ["stone", "stone", "stone", "purple", "stone"] + ["grass", "purple"] + Expedition.THEMES + Expert.THEMES

static func course(index: int) -> Dictionary:
	var courses := [
		{
			"length": 140, "gaps": [[27, 28], [53, 55], [84, 86], [112, 114]],
			"checkpoints": [46, 96], "ice": [], "vents": [], "bridges": [],
			"shelves": [[14, 448, 4], [18, 368, 3], [57, 528, 3], [61, 448, 3], [65, 368, 3], [102, 448, 4], [106, 368, 3]],
			"lifts": [[12, 560, 400, 4.8], [100, 560, 400, 4.5]],
			"gems": [[19, 326], [66, 326], [107, 326]],
			"enemies": [[36, 34, 39], [74, 72, 78], [125, 122, 129]],
			"spikes": [77, 126],
			"signs": [[4, "WINDMILL HEIGHTS\nRide the lifts for the high trail."], [11, "UP & DOWN\nStep onto the wooden lift.\nThe low trail is always open."], [57, "BONUS TRAIL\nHigher ground, brighter berries."]]
		},
		{
			"length": 156, "gaps": [[26, 28], [65, 67], [104, 106], [137, 139]],
			"checkpoints": [57, 113], "ice": [], "vents": [], "bridges": [], "lifts": [],
			"shelves": [[12, 528, 3], [16, 448, 3], [20, 368, 3], [42, 528, 3], [46, 448, 4], [77, 528, 3], [81, 448, 3], [85, 368, 3], [120, 528, 3], [124, 448, 3], [128, 368, 3]],
			"key": [48, 408], "gate": 61,
			"key_route": [[43.5, 504], [47.5, 424]],
			"gems": [[21, 326], [86, 326], [129, 326]],
			"enemies": [[34, 32, 37], [96, 93, 99], [146, 144, 149]],
			"spikes": [98, 148],
			"signs": [[4, "FOREST SECRETS\nFind the golden key to open the gate."], [38, "KEY TRAIL  UP\nHop onto the wooden ledges.\nDrop right for the shortcut back."], [58, "LOCKED GATE\nGolden key: on the treetop trail behind you."]]
		},
		{
			"length": 164, "gaps": [[38, 39], [77, 79], [119, 121], [145, 147]],
			"checkpoints": [54, 110], "ice": [[10, 24], [32, 38], [65, 77], [93, 103], [132, 145]],
			"vents": [], "bridges": [], "lifts": [[94, 560, 400, 5.0]],
			"shelves": [[25, 528, 3], [29, 448, 3], [57, 528, 3], [61, 448, 3], [96, 448, 3], [100, 368, 3], [150, 528, 3], [154, 448, 3]],
			"gems": [[30, 406], [101, 326], [155, 406]],
			"enemies": [[47, 44, 49], [86, 83, 89], [127, 125, 129]],
			"spikes": [88, 127],
			"signs": [[4, "FROST PASS\nBlue ice is slippery. Steer back to brake."], [9, "SAFE PRACTICE LAKE\nTry releasing the stick.\nStone patches have normal grip."], [70, "BRAKE EARLY\nKeep your jump for the edge."]]
		},
		{
			"length": 180, "gaps": [[33, 36], [78, 82], [123, 127], [158, 160]],
			"checkpoints": [60, 116], "ice": [], "lifts": [],
			"bridges": [[33, 4], [78, 5], [123, 5]],
			"vents": [[22, 0.0], [53, 1.5], [94, 0.7], [144, 2.2], [169, 0.0]],
			"shelves": [[10, 528, 3], [14, 448, 3], [65, 528, 3], [69, 448, 3], [102, 528, 3], [106, 448, 3], [149, 528, 3], [153, 448, 3]],
			"gems": [[15, 406], [70, 406], [107, 406]],
			"enemies": [[44, 42, 47], [136, 133, 138]], "spikes": [],
			"signs": [[4, "LAVA WORKSHOP\nWatch the lights before you cross."], [18, "FIRE CYCLE\nSAFE > ! WARNING > FIRE\nWait for SAFE to cross."], [29, "CRUMBLING BRIDGE\nRun across before it drops.\nIt rebuilds after a short rest."]]
		},
		{
			"length": 204, "gaps": [[30, 32], [71, 73], [111, 113], [140, 144], [177, 181]],
			"checkpoints": [66, 134], "ice": [[49, 61], [99, 111]],
			"lifts": [[14, 560, 400, 4.5], [116, 560, 400, 4.0]],
			"bridges": [[140, 5], [177, 5]], "vents": [[151, 0.0], [166, 2.0]],
			"shelves": [[16, 448, 4], [20, 368, 3], [80, 528, 3], [84, 448, 4], [118, 448, 3], [122, 368, 3], [187, 528, 3], [191, 448, 3]],
			"key": [86, 408], "gate": 94, "key_route": [[81.5, 504], [85.5, 424]],
			"gems": [[21, 326], [123, 326], [192, 406]],
			"enemies": [[40, 37, 43], [127, 125, 130]], "spikes": [39],
			"signs": [[4, "HOME ABOVE THE CLOUDS\nOne last trail. Bring your best jumps!"], [77, "A KEY AMONG THE CLOUDS\nTake the upper path, then drop right."], [136, "THE FINAL CROSSING\nBridges, fire, and a home in the sky."]]
		}
	]
	return courses[index - 3] if index < 8 else expansion(index - 8)

static func expansion(chapter: int) -> Dictionary:
	var layouts := [
		{ "gaps": [[25, 26], [59, 61], [92, 94]], "powers": [[8, "grow"], [72, "grow"]], "spikes": [46, 81, 98],
			"signs": [[4, "Mushroom ravine"], [7, "A mushroom makes you bigger and absorbs one hit."]] },
		{ "gaps": [[30, 31], [60, 62], [93, 95]], "powers": [[8, "red"], [52, "red"], [87, "grow"]], "spikes": [25, 69, 101],
			"signs": [[4, "Crimson orchard"], [7, "Red star: touch enemies to defeat them for ten seconds."]] },
		{ "gaps": [[28, 30], [58, 62], [90, 92]], "bridges": [[58, 5]], "vents": [[37, 0.0], [83, 2.0]],
			"powers": [[8, "blaster"], [74, "blaster"]], "spikes": [49, 97],
			"signs": [[4, "Crystal foundry"], [7, "Blue crystal: press J or RB to fire."]] },
		{ "gaps": [[26, 28], [58, 60], [89, 93]], "bridges": [[89, 5]], "ice": [[10, 24], [51, 58], [83, 89]],
			"vents": [[68, 0.0]], "powers": [[8, "grow"], [38, "blaster"], [79, "red"]], "spikes": [34, 48, 99],
			"signs": [[4, "Frozen causeway"], [8, "Brake before the gap. Fire from solid ground."]] },
		{ "gaps": [[24, 26], [58, 62], [88, 92]], "bridges": [[58, 5], [88, 5]], "ice": [[49, 56]],
			"vents": [[36, 0.0], [69, 1.7], [100, 2.4]], "powers": [[8, "grow"], [40, "blaster"], [81, "red"]],
			"spikes": [29, 46, 83, 102], "signs": [[4, "Starlight citadel"], [55, "Cross before the bridge falls."]] }
	]
	var data := {
		"length": 114, "checkpoints": [42, 76], "ice": [], "vents": [], "bridges": [], "lifts": [],
		"shelves": [[12, 528, 3], [16, 448, 3], [32, 528, 3], [36, 448, 3], [64, 528, 3], [68, 448, 3]],
		"gems": [[17, 406], [37, 406], [69, 406]],
		"enemies": [[20, 18, 23], [39, 38, 40], [53, 51, 55], [72, 70, 73], [86, 84, 87], [105, 104, 108]]
	}
	data.merge(layouts[chapter], true)
	if chapter == 0: data.enemies[0] = [17, 15, 19]
	# Move the middle bonus route clear of the second approach in each layout.
	data.shelves[2][0] += chapter
	data.shelves[3][0] += chapter
	data.gems[1][0] += chapter
	return data
