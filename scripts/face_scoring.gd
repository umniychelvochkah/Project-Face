class_name FaceScoring
extends RefCounted

const GROUPS := {
	"shape": ["head_shape", "face_shape", "head_width", "head_height", "jaw_width", "chin_length", "cheekbones",
		"forehead_height", "neck_width", "age", "ear_size", "ear_height"],
	"eyes": ["eye_type", "eye_spacing", "eye_size", "eye_height", "eye_tilt", "eyelid", "pupil_size"],
	"brows": ["brow_type", "brow_height", "brow_angle", "brow_thickness", "brow_spacing"],
	"nose": ["nose_type", "nose_length", "nose_width", "nose_tip"],
	"mouth": ["mouth_type", "mouth_width", "mouth_height", "lip_thickness", "smile"],
	"hair": ["hair_style", "hair_color", "facial_hair"],
	"style": ["skin", "eye_color", "glasses", "outfit"],
}

const GROUP_ORDER := ["shape", "eyes", "brows", "nose", "mouth", "hair", "style"]

const HAIR_GROUPS := {0: 0, 1: 1, 2: 2, 3: 2, 4: 3, 5: 4, 6: 4, 7: 4, 8: 3, 9: 4, 10: 2, 11: 4, 12: 2, 13: 4, 14: 2, 15: 4}


static func group_of(key: String) -> String:
	for g in GROUPS:
		if key in GROUPS[g]:
			return g
	return "style"


static func compare(target: Dictionary, player: Dictionary) -> Dictionary:
	var total_w := 0.0
	var total_s := 0.0
	var group_w := {}
	var group_s := {}
	for g in GROUP_ORDER:
		group_w[g] = 0.0
		group_s[g] = 0.0

	for def in FaceDefs.continuous():
		var key: String = def["key"]
		var w: float = def["weight"]
		var a := float(target.get(key, def["default"]))
		var b := float(player.get(key, def["default"]))
		var span: float = float(def["max"]) - float(def["min"])
		var d := absf(a - b) / span
		var sim := clampf(1.0 - d * 2.2, 0.0, 1.0)
		var g := group_of(key)
		total_w += w
		total_s += w * sim
		group_w[g] += w
		group_s[g] += w * sim

	for def in FaceDefs.discrete():
		var key: String = def["key"]
		var w: float = def["weight"]
		if w == 0.0:
			continue
		var a := int(target.get(key, def["default"]))
		var b := int(player.get(key, def["default"]))
		var sim := _discrete_similarity(key, a, b)
		var g := group_of(key)
		total_w += w
		total_s += w * sim
		group_w[g] += w
		group_s[g] += w * sim

	var ratio: float = 0.0 if total_w <= 0.0 else total_s / total_w
	var score := int(round(pow(clampf(ratio, 0.0, 1.0), 1.2) * 100.0))

	var groups := {}
	for g in GROUP_ORDER:
		var gr: float = 0.0 if group_w[g] <= 0.0 else float(group_s[g]) / float(group_w[g])
		groups[g] = int(round(pow(clampf(gr, 0.0, 1.0), 1.2) * 100.0))

	var mismatches: Array = []
	for g in GROUP_ORDER:
		var pct: int = groups[g]
		if pct < 96:
			mismatches.append({"key": g, "pct": pct})
	mismatches.sort_custom(func(a, b): return a["pct"] < b["pct"])
	if mismatches.size() > 3:
		mismatches.resize(3)

	return {
		"score": clampi(score, 0, 100),
		"groups": groups,
		"mismatches": mismatches,
	}


static func _discrete_similarity(key: String, a: int, b: int) -> float:
	if a == b:
		return 1.0
	match key:
		"skin", "hair_color", "eye_color":
			var diff := FaceDefs.option_color(key, a) - FaceDefs.option_color(key, b)
			return clampf(1.0 - Vector3(diff.r, diff.g, diff.b).length() * 1.65, 0.0, 0.98)
		"head_shape", "face_shape":
			var shapes := FaceRenderer.HEAD if key == "head_shape" else FaceRenderer.CONTOUR
			return clampf(1.0 - shapes[a].distance_to(shapes[b]) * 3.5, 0.0, 0.95)
		"hair_style":
			var ga: int = HAIR_GROUPS.get(a, 0)
			var gb: int = HAIR_GROUPS.get(b, 0)
			if ga == gb:
				return 0.50
			if absf(float(ga - gb)) == 1.0:
				return 0.20
			return 0.03
		"facial_hair":
			if a == 0 or b == 0:
				return 0.05 if absf(float(a - b)) > 1.0 else 0.25
			return 0.40
		"glasses":
			if a > 0 and b > 0:
				return 0.35
			return 0.03
		"outfit":
			return 0.10
	return 0.10


static func grade_key(score: int) -> String:
	if score >= 95:
		return "grade_4"
	if score >= 80:
		return "grade_3"
	if score >= 68:
		return "grade_2"
	if score >= 45:
		return "grade_1"
	return "grade_0"


static func stars(score: int) -> int:
	if score >= 80:
		return 3
	if score >= 68:
		return 2
	if score >= 45:
		return 1
	return 0
