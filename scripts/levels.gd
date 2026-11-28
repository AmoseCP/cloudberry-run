extends RefCounted
# Coordinates: ground/sections use 64 px tiles; shelf heights use pixels.
const NAMES = ["Meadow postcard", "Amber dunes", "Violet summit", "Windmill heights", "Forest secrets", "Frost pass", "Lava workshop", "Home above the clouds"]
const THEMES = ["grass", "sand", "purple", "grass", "grass", "snow", "stone", "purple"]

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
	return courses[index - 3].duplicate(true)
