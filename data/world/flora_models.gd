class_name FloraModels
extends RefCounted

const MODELS: Dictionary = {
	"birch_tree_1": {"file": "res://assets/models/flora/kenney_trees/tree_thin.glb", "node": "tree_thin", "height": 5.45, "category": "tree", "biomes": ["forest", "grass"], "card": false},
	"birch_tree_2": {"file": "res://assets/models/flora/kenney_trees/tree_small.glb", "node": "tree_small", "height": 4.0, "category": "tree", "biomes": ["forest", "grass"], "card": false},
	"birch_tree_3": {"file": "res://assets/models/flora/kenney_trees/tree_default.glb", "node": "tree_default", "height": 5.0, "category": "tree", "biomes": ["forest", "grass"], "card": false},
	"birch_tree_4": {"file": "res://assets/models/flora/kenney_trees/tree_tall.glb", "node": "tree_tall", "height": 6.4, "category": "tree", "biomes": ["forest", "grass"], "card": false},
	"birch_tree_5": {"file": "res://assets/models/flora/kenney_trees/tree_detailed.glb", "node": "tree_detailed", "height": 4.6, "category": "tree", "biomes": ["forest", "grass"], "card": false},
	"normal_tree_1": {"file": "res://assets/models/flora/kenney_trees/tree_default.glb", "node": "tree_default", "height": 5.5, "category": "tree", "biomes": ["forest", "grass"], "card": false},
	"normal_tree_2": {"file": "res://assets/models/flora/kenney_trees/tree_detailed.glb", "node": "tree_detailed", "height": 4.9, "category": "tree", "biomes": ["forest", "grass"], "card": false},
	"normal_tree_3": {"file": "res://assets/models/flora/kenney_trees/tree_thin.glb", "node": "tree_thin", "height": 6.2, "category": "tree", "biomes": ["forest", "grass"], "card": false},
	"normal_tree_4": {"file": "res://assets/models/flora/kenney_trees/tree_tall.glb", "node": "tree_tall", "height": 7.2, "category": "tree", "biomes": ["forest", "grass"], "card": false},
	"normal_tree_5": {"file": "res://assets/models/flora/kenney_trees/tree_default.glb", "node": "tree_default", "height": 4.5, "category": "tree", "biomes": ["forest", "grass"], "card": false},
	"maple_tree_1": {"file": "res://assets/models/flora/kenney_trees/tree_oak.glb", "node": "tree_oak", "height": 5.2, "category": "tree", "biomes": ["forest", "grass"], "card": false},
	"maple_tree_2": {"file": "res://assets/models/flora/kenney_trees/tree_fat.glb", "node": "tree_fat", "height": 4.8, "category": "tree", "biomes": ["forest", "grass"], "card": false},
	"maple_tree_3": {"file": "res://assets/models/flora/kenney_trees/tree_detailed.glb", "node": "tree_detailed", "height": 5.8, "category": "tree", "biomes": ["forest", "grass"], "card": false},
	"maple_tree_4": {"file": "res://assets/models/flora/kenney_trees/tree_oak.glb", "node": "tree_oak", "height": 4.4, "category": "tree", "biomes": ["forest", "grass"], "card": false},
	"maple_tree_5": {"file": "res://assets/models/flora/kenney_trees/tree_small.glb", "node": "tree_small", "height": 3.8, "category": "tree", "biomes": ["forest", "grass"], "card": false},
	"pine_tree_1": {"file": "res://assets/models/flora/kenney_trees/tree_pineDefaultA.glb", "node": "tree_pineDefaultA", "height": 5.2, "category": "tree", "biomes": ["forest"], "card": false},
	"pine_tree_2": {"file": "res://assets/models/flora/kenney_trees/tree_pineTallA.glb", "node": "tree_pineTallA", "height": 6.8, "category": "tree", "biomes": ["forest"], "card": false},
	"pine_tree_3": {"file": "res://assets/models/flora/kenney_trees/tree_pineRoundA.glb", "node": "tree_pineRoundA", "height": 4.6, "category": "tree", "biomes": ["forest"], "card": false},
	"pine_tree_4": {"file": "res://assets/models/flora/kenney_trees/tree_pineSmallA.glb", "node": "tree_pineSmallA", "height": 3.0, "category": "tree", "biomes": ["forest"], "card": false},
	"pine_tree_5": {"file": "res://assets/models/flora/kenney_trees/tree_pineTallA.glb", "node": "tree_pineTallA", "height": 5.6, "category": "tree", "biomes": ["forest"], "card": false},
	"palm_tree_1": {"file": "res://assets/models/flora/kenney_trees/tree_palm.glb", "node": "tree_palm", "height": 5.10, "category": "tree", "biomes": ["sand"], "card": false},
	"palm_tree_2": {"file": "res://assets/models/flora/kenney_trees/tree_palmTall.glb", "node": "tree_palmTall", "height": 6.0, "category": "tree", "biomes": ["sand"], "card": false},
	"palm_tree_3": {"file": "res://assets/models/flora/kenney_trees/tree_palmShort.glb", "node": "tree_palmShort", "height": 4.2, "category": "tree", "biomes": ["sand"], "card": false},
	"palm_tree_4": {"file": "res://assets/models/flora/kenney_trees/tree_palm.glb", "node": "tree_palm", "height": 5.6, "category": "tree", "biomes": ["sand"], "card": false},
	"palm_tree_5": {"file": "res://assets/models/flora/kenney_trees/tree_palmTall.glb", "node": "tree_palmTall", "height": 5.0, "category": "tree", "biomes": ["sand"], "card": false},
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
