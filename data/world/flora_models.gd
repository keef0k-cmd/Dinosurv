class_name FloraModels
extends RefCounted

const MODELS: Dictionary = {
	"birch_tree_1": {"file": "res://assets/models/flora/birch_trees/birch_trees.fbx", "node": "BirchTree_1", "height": 5.45, "category": "tree", "biomes": ["forest", "grass"], "card": false},
	"birch_tree_2": {"file": "res://assets/models/flora/birch_trees/birch_trees.fbx", "node": "BirchTree_2", "height": 5.75, "category": "tree", "biomes": ["forest", "grass"], "card": false},
	"birch_tree_3": {"file": "res://assets/models/flora/birch_trees/birch_trees.fbx", "node": "BirchTree_3", "height": 7.57, "category": "tree", "biomes": ["forest", "grass"], "card": false},
	"birch_tree_4": {"file": "res://assets/models/flora/birch_trees/birch_trees.fbx", "node": "BirchTree_4", "height": 4.21, "category": "tree", "biomes": ["forest", "grass"], "card": false},
	"birch_tree_5": {"file": "res://assets/models/flora/birch_trees/birch_trees.fbx", "node": "BirchTree_5", "height": 5.52, "category": "tree", "biomes": ["forest", "grass"], "card": false},
	"normal_tree_1": {"file": "res://assets/models/flora/normal_trees/normal_trees.fbx", "node": "NormalTree_1", "height": 6.87, "category": "tree", "biomes": ["forest", "grass"], "card": false},
	"normal_tree_2": {"file": "res://assets/models/flora/normal_trees/normal_trees.fbx", "node": "NormalTree_2", "height": 6.56, "category": "tree", "biomes": ["forest", "grass"], "card": false},
	"normal_tree_3": {"file": "res://assets/models/flora/normal_trees/normal_trees.fbx", "node": "NormalTree_3", "height": 5.28, "category": "tree", "biomes": ["forest", "grass"], "card": false},
	"normal_tree_4": {"file": "res://assets/models/flora/normal_trees/normal_trees.fbx", "node": "NormalTree_4", "height": 5.10, "category": "tree", "biomes": ["forest", "grass"], "card": false},
	"normal_tree_5": {"file": "res://assets/models/flora/normal_trees/normal_trees.fbx", "node": "NormalTree_5", "height": 2.98, "category": "tree", "biomes": ["forest", "grass"], "card": false},
	"maple_tree_1": {"file": "res://assets/models/flora/maple_trees/maple_trees.fbx", "node": "MapleTree_1", "height": 6.64, "category": "tree", "biomes": ["forest", "grass"], "card": false},
	"maple_tree_2": {"file": "res://assets/models/flora/maple_trees/maple_trees.fbx", "node": "MapleTree_2", "height": 6.71, "category": "tree", "biomes": ["forest", "grass"], "card": false},
	"maple_tree_3": {"file": "res://assets/models/flora/maple_trees/maple_trees.fbx", "node": "MapleTree_3", "height": 6.99, "category": "tree", "biomes": ["forest", "grass"], "card": false},
	"maple_tree_4": {"file": "res://assets/models/flora/maple_trees/maple_trees.fbx", "node": "MapleTree_4", "height": 3.59, "category": "tree", "biomes": ["forest", "grass"], "card": false},
	"maple_tree_5": {"file": "res://assets/models/flora/maple_trees/maple_trees.fbx", "node": "MapleTree_5", "height": 7.28, "category": "tree", "biomes": ["forest", "grass"], "card": false},
	"pine_tree_1": {"file": "res://assets/models/flora/pine_trees/pine_trees.fbx", "node": "PineTree_1", "height": 4.50, "category": "tree", "biomes": ["forest"], "card": false},
	"pine_tree_2": {"file": "res://assets/models/flora/pine_trees/pine_trees.fbx", "node": "PineTree_2", "height": 6.91, "category": "tree", "biomes": ["forest"], "card": false},
	"pine_tree_3": {"file": "res://assets/models/flora/pine_trees/pine_trees.fbx", "node": "PineTree_3", "height": 2.35, "category": "tree", "biomes": ["forest"], "card": false},
	"pine_tree_4": {"file": "res://assets/models/flora/pine_trees/pine_trees.fbx", "node": "PineTree_4", "height": 4.48, "category": "tree", "biomes": ["forest"], "card": false},
	"pine_tree_5": {"file": "res://assets/models/flora/pine_trees/pine_trees.fbx", "node": "PineTree_5", "height": 4.30, "category": "tree", "biomes": ["forest"], "card": false},
	"palm_tree_1": {"file": "res://assets/models/flora/palm_trees/palm_trees.fbx", "node": "PalmTree_1", "height": 5.10, "category": "tree", "biomes": ["sand"], "card": false},
	"palm_tree_2": {"file": "res://assets/models/flora/palm_trees/palm_trees.fbx", "node": "PalmTree_2", "height": 5.28, "category": "tree", "biomes": ["sand"], "card": false},
	"palm_tree_3": {"file": "res://assets/models/flora/palm_trees/palm_trees.fbx", "node": "PalmTree_3", "height": 4.67, "category": "tree", "biomes": ["sand"], "card": false},
	"palm_tree_4": {"file": "res://assets/models/flora/palm_trees/palm_trees.fbx", "node": "PalmTree_4", "height": 3.65, "category": "tree", "biomes": ["sand"], "card": false},
	"palm_tree_5": {"file": "res://assets/models/flora/palm_trees/palm_trees.fbx", "node": "PalmTree_5", "height": 1.80, "category": "tree", "biomes": ["sand"], "card": false},
	"dead_tree_1": {"file": "res://assets/models/flora/dead_trees/dead_trees.fbx", "node": "DeadTree_1", "height": 6.20, "category": "tree", "biomes": ["stone", "snow"], "card": false},
	"dead_tree_2": {"file": "res://assets/models/flora/dead_trees/dead_trees.fbx", "node": "DeadTree_2", "height": 6.20, "category": "tree", "biomes": ["stone", "snow"], "card": false},
	"dead_tree_3": {"file": "res://assets/models/flora/dead_trees/dead_trees.fbx", "node": "DeadTree_3", "height": 4.96, "category": "tree", "biomes": ["stone", "snow"], "card": false},
	"dead_tree_4": {"file": "res://assets/models/flora/dead_trees/dead_trees.fbx", "node": "DeadTree_4", "height": 4.61, "category": "tree", "biomes": ["stone", "snow"], "card": false},
	"dead_tree_5": {"file": "res://assets/models/flora/dead_trees/dead_trees.fbx", "node": "DeadTree_5", "height": 2.60, "category": "tree", "biomes": ["stone", "snow"], "card": false},
	"dead_tree_6": {"file": "res://assets/models/flora/more_dead_trees/more_dead_trees.fbx", "node": "DeadTree_6", "height": 6.41, "category": "tree", "biomes": ["stone", "snow"], "card": false},
	"dead_tree_7": {"file": "res://assets/models/flora/more_dead_trees/more_dead_trees.fbx", "node": "DeadTree_7", "height": 6.31, "category": "tree", "biomes": ["stone", "snow"], "card": false},
	"dead_tree_8": {"file": "res://assets/models/flora/more_dead_trees/more_dead_trees.fbx", "node": "DeadTree_8", "height": 6.28, "category": "tree", "biomes": ["stone", "snow"], "card": false},
	"dead_tree_9": {"file": "res://assets/models/flora/more_dead_trees/more_dead_trees.fbx", "node": "DeadTree_9", "height": 3.30, "category": "tree", "biomes": ["stone", "snow"], "card": false},
	"dead_tree_10": {"file": "res://assets/models/flora/more_dead_trees/more_dead_trees.fbx", "node": "DeadTree_10", "height": 7.13, "category": "tree", "biomes": ["stone", "snow"], "card": false},
	"rock_1": {"file": "res://assets/models/flora/rocks/rocks.fbx", "node": "Rock_1", "height": 1.08, "category": "rock", "biomes": [], "card": false},
	"rock_2": {"file": "res://assets/models/flora/rocks/rocks.fbx", "node": "Rock_2", "height": 1.12, "category": "rock", "biomes": [], "card": false},
	"rock_3": {"file": "res://assets/models/flora/rocks/rocks.fbx", "node": "Rock_3", "height": 1.31, "category": "rock", "biomes": [], "card": false},
	"rock_4": {"file": "res://assets/models/flora/rocks/rocks.fbx", "node": "Rock_4", "height": 2.15, "category": "rock", "biomes": [], "card": false},
	"rock_5": {"file": "res://assets/models/flora/rocks/rocks.fbx", "node": "Rock_5", "height": 1.69, "category": "rock", "biomes": [], "card": false},
	"bush": {"file": "res://assets/models/flora/bushes/bushes.fbx", "node": "Bush", "height": 1.47, "category": "bush", "biomes": ["forest", "grass"], "card": true},
	"bush_flowers": {"file": "res://assets/models/flora/bushes/bushes.fbx", "node": "Bush_Flowers", "height": 1.48, "category": "bush", "biomes": ["forest", "grass"], "card": true},
	"bush_plant_1": {"file": "res://assets/models/flora/bushes/bushes.fbx", "node": "Plant_1", "height": 0.88, "category": "bush", "biomes": ["forest", "grass"], "card": true},
	"flower_bush_plant_flowers": {"file": "res://assets/models/flora/flower_bushes/flower_bushes.fbx", "node": "Plant_Flowers", "height": 1.49, "category": "bush", "biomes": ["forest", "grass"], "card": true},
	"flower_bush_plant_2": {"file": "res://assets/models/flora/flower_bushes/flower_bushes.fbx", "node": "Plant_2", "height": 0.66, "category": "bush", "biomes": ["forest", "grass"], "card": true},
	"flower_bush_petals_1": {"file": "res://assets/models/flora/flower_bushes/flower_bushes.fbx", "node": "Petals_1", "height": 0.97, "category": "bush", "biomes": ["forest", "grass"], "card": true},
	"flower_1": {"file": "res://assets/models/flora/flowers/flowers.fbx", "node": "Flower_1", "height": 0.4894, "category": "flower", "biomes": ["forest", "grass"], "card": true},
	"flower_2": {"file": "res://assets/models/flora/flowers/flowers.fbx", "node": "Flower_2", "height": 0.3613, "category": "flower", "biomes": ["forest", "grass"], "card": true},
	"flower_1_clump": {"file": "res://assets/models/flora/flowers/flowers.fbx", "node": "Flower_1_Clump", "height": 0.6713, "category": "flower", "biomes": ["forest", "grass"], "card": true},
	"flower_2_clump": {"file": "res://assets/models/flora/flowers/flowers.fbx", "node": "Flower_2_Clump", "height": 0.4508, "category": "flower", "biomes": ["forest", "grass"], "card": true},
	"flower_3_clump": {"file": "res://assets/models/flora/flowers/flowers.fbx", "node": "Flower_3_Clump", "height": 0.4508, "category": "flower", "biomes": ["forest", "grass"], "card": true},
	"flower_4_clump": {"file": "res://assets/models/flora/flowers/flowers.fbx", "node": "Flower_4_Clump", "height": 0.4508, "category": "flower", "biomes": ["forest", "grass"], "card": true},
	"flower_5_clump": {"file": "res://assets/models/flora/flowers/flowers.fbx", "node": "Flower_5_Clump", "height": 0.4508, "category": "flower", "biomes": ["forest", "grass"], "card": true},
	"grass_large": {"file": "res://assets/models/flora/grass/grass.fbx", "node": "Grass_Large_Extruded", "height": 0.51, "category": "grass", "biomes": ["forest", "grass"], "card": true},
	"grass_small": {"file": "res://assets/models/flora/grass/grass.fbx", "node": "Grass_Small", "height": 0.39, "category": "grass", "biomes": ["forest", "grass"], "card": true},
	"grass_dry_1": {"file": "res://assets/models/flora/grass/Free Pack - Stylized Grass.fbx", "node": "SM_Grass_01", "height": 0.42, "category": "grass", "biomes": ["dirt", "stone", "sand"], "card": true},
	"grass_dry_2": {"file": "res://assets/models/flora/grass/Free Pack - Stylized Grass.fbx", "node": "SM_Grass_02", "height": 0.34, "category": "grass", "biomes": ["dirt", "stone", "sand"], "card": true},
	"grass_dry_3": {"file": "res://assets/models/flora/grass/Free Pack - Stylized Grass.fbx", "node": "SM_Grass_03", "height": 0.28, "category": "grass", "biomes": ["dirt", "stone", "sand"], "card": true},
}

static func has(key: String) -> bool:
	return MODELS.has(key)

static func get_model(key: String) -> Variant:
	return MODELS.get(key, null)

static func keys() -> Array:
	return MODELS.keys()

static func all() -> Dictionary:
	return MODELS

static func by_category(category: String) -> Array:
	var out: Array = []
	for key in MODELS:
		if MODELS[key]["category"] == category:
			out.append(key)
	return out

static func for_biome(biome: String) -> Array:
	var out: Array = []
	for key in MODELS:
		var biomes: Array = MODELS[key]["biomes"]
		if biomes.is_empty() or biomes.has(biome):
			out.append(key)
	return out
