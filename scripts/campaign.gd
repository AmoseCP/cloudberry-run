extends RefCounted

# Each entry contains a title, the last legacy index in its range, and the
# representative sections to play. Legacy indices remain the save keys.
const Levels = preload("res://scripts/levels.gd")

const TRAILS = [
	["Meadow to violet summit", 2, [0, 2]],
	["Windmill heights", 3, [3]],
	["Forest secrets", 4, [4]],
	["Frost pass", 5, [5]],
	["Lava workshop", 6, [6]],
	["Home above the clouds", 7, [7]],
	["Mushroom ravine", 8, [8]],
	["Crimson orchard", 9, [9]],
	["Crystal foundry", 10, [10]],
	["Frozen causeway", 11, [11]],
	["Starlight citadel", 12, [12]],
	["Cloud runway to star harbor", 17, [13, 17]],
	["Coral sea crossing", 22, [18, 22]],
	["Cross-town drive", 27, [23, 27]],
	["Spring canyon", 32, [28, 32]],
	["Wind valley", 37, [33, 37]],
	["Conveyor works", 42, [38, 42]],
	["Deep mine lifts", 47, [43, 47]],
	["Beam laboratory", 52, [48, 52]],
	["Moon base", 57, [53, 57]],
	["Magnetic station", 62, [58, 62]],
	["Switch ruins", 67, [63, 67]],
	["Portal gardens", 72, [68, 72]],
	["Shield docks", 77, [73, 77]],
	["Glacial currents", 82, [78, 82]],
	["High-altitude crossing", 87, [83, 87]],
	["Mountain roads", 92, [88, 92]],
	["Rockfall fortress", 97, [93, 97]],
	["Cloudberry homecoming", 99, [98, 99]],
	["Climb to the bell tower", 104, [100, 104]],
	["Harbor rope crossing", 109, [105, 109]],
	["Warehouse relay", 114, [110, 114]],
	["Gravity corridors", 119, [115, 119]],
	["Marsh crossing", 124, [120, 124]],
	["Deep sea dive", 129, [125, 129]],
	["Tidal caverns", 134, [130, 134]],
	["Ridge voyage", 139, [135, 139]],
	["Dusk delivery", 144, [140, 144]],
	["Rainy hilltown", 149, [145, 149]],
	["Power the district", 154, [150, 154]],
	["Echo hall", 159, [155, 159]],
	["Light the lighthouse", 164, [160, 164]],
	["Bridge repair", 169, [165, 169]],
	["Old town map tour", 174, [170, 174]],
	["Stormy rooftops", 179, [175, 179]],
	["Amphibious rescue", 184, [180, 184]],
	["Rooftop teamwork", 189, [185, 189]],
	["Night freight terminal", 194, [190, 194]],
	["Cloud assembly", 195, [195]],
	["Undersea handoff", 196, [196]],
	["Hilltown finish", 197, [197]],
	["Mechanism relay", 198, [198]],
	["Cloudberry returns", 199, [199]],
	["Stormspine summit", 200, [200]],
	["Zero hour vault", 201, [201]],
]
const PAGE_ENDS = [27, 52, 77, 99, 124, 149, 174, 201]

static func trail_for_section(section: int) -> int:
	for index in range(TRAILS.size()):
		if section <= TRAILS[index][1]: return index
	return TRAILS.size() - 1

static func page_for_trail(trail: int) -> int:
	for page in range(PAGE_ENDS.size()):
		if TRAILS[trail][1] <= PAGE_ENDS[page]: return page
	return PAGE_ENDS.size() - 1

static func is_expert(trail: int) -> bool:
	return TRAILS[trail][1] >= Levels.FIRST_EXPERT

static func gem_total(trail: int) -> int:
	return TRAILS[trail][2].size() * 3

static func record_total(trail: int, records: Dictionary) -> int:
	var total := 0
	for section in TRAILS[trail][2]:
		total += int(records.get(str(section), 0))
	return total
