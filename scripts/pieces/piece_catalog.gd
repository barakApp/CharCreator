class_name PieceCatalog
extends RefCounted
## Every style slot and its choices. Slot order is the order shown in the Style tab.
## Head-box landmarks (Skinny Egg): eyes at y = -0.22, x = +-0.2; mouth at y = -0.34; face at z = +0.5.

const EYE_Y := -0.22
const EYE_X := 0.2
const MOUTH_Y := -0.34
const DARK := Color(0.06, 0.06, 0.08)
const GOLD := Color(0.95, 0.75, 0.25)

## slot -> [label, default piece id]
const SLOTS := {
	&"top": ["Top", &"tee"],
	&"bottom": ["Bottom", &"pants"],
	&"shoes": ["Shoes", &"shoes"],
	&"hair": ["Hair", &"none"],
	&"facial_hair": ["Facial hair", &"none"],
	&"hat": ["Hat", &"none"],
	&"glasses": ["Glasses", &"none"],
	&"extra": ["Extra", &"none"],
}

static var _all := {}


static func options(slot: StringName) -> Array[Piece]:
	if _all.is_empty():
		_build()
	var out: Array[Piece] = []
	out.assign(_all[slot])
	return out


static func find(slot: StringName, id: StringName) -> Piece:
	for p in options(slot):
		if p.id == id:
			return p
	return null


static func _build() -> void:
	var V := func(x, y, z) -> Vector3: return Vector3(x, y, z)
	var buzz := ["sphere", V.call(0, 0.17, -0.03), V.call(1.1, 0.72, 1.1), V.call(-14, 0, 0), &"hair"]

	_all[&"top"] = [
		OutfitPiece.new(&"none", "None", []),
		OutfitPiece.new(&"tank", "Tank top", [&"torso"]),
		OutfitPiece.new(&"tee", "T-shirt", [&"torso", &"upper_arm"]),
		OutfitPiece.new(&"long", "Long sleeves", [&"torso", &"upper_arm", &"forearm"]),
	]
	_all[&"bottom"] = [
		OutfitPiece.new(&"none", "None", []),
		OutfitPiece.new(&"briefs", "Briefs", [&"hips"]),
		OutfitPiece.new(&"shorts", "Shorts", [&"hips", &"thigh"]),
		OutfitPiece.new(&"pants", "Pants", [&"hips", &"thigh", &"calf"]),
	]
	_all[&"shoes"] = [
		OutfitPiece.new(&"none", "Barefoot", []),
		OutfitPiece.new(&"shoes", "Shoes", [&"foot"]),
		OutfitPiece.new(&"boots", "Boots", [&"foot", &"calf"]),
	]
	_all[&"hair"] = [
		PropPiece.new(&"none", "None", &"head", []),
		PropPiece.new(&"buzz", "Buzz cut", &"head", [buzz]),
		PropPiece.new(&"swoop", "Swoop", &"head", [buzz,
			["sphere", V.call(0.12, 0.38, 0.3), V.call(0.6, 0.28, 0.45), V.call(0, 0, 18), &"hair"]]),
		PropPiece.new(&"mohawk", "Mohawk", &"head", [
			["sphere", V.call(0, 0.42, -0.02), V.call(0.16, 0.5, 1.0), V.call(-10, 0, 0), &"hair"]]),
		PropPiece.new(&"spikes", "Spikes", &"head", [buzz,
			["cone", V.call(0, 0.55, 0.05), V.call(0.2, 0.3, 0.2), V.call(10, 0, 0), &"hair"],
			["cone", V.call(-0.25, 0.48, 0.05), V.call(0.2, 0.3, 0.2), V.call(10, 0, 30), &"hair"],
			["cone", V.call(0.25, 0.48, 0.05), V.call(0.2, 0.3, 0.2), V.call(10, 0, -30), &"hair"],
			["cone", V.call(0, 0.5, -0.25), V.call(0.2, 0.3, 0.2), V.call(-35, 0, 0), &"hair"],
			["cone", V.call(-0.22, 0.42, -0.22), V.call(0.2, 0.3, 0.2), V.call(-30, 0, 30), &"hair"],
			["cone", V.call(0.22, 0.42, -0.22), V.call(0.2, 0.3, 0.2), V.call(-30, 0, -30), &"hair"]]),
		PropPiece.new(&"afro", "Afro", &"head", [
			["sphere", V.call(0, 0.28, -0.08), V.call(1.5, 1.0, 1.4), Vector3.ZERO, &"hair"]]),
		PropPiece.new(&"ponytail", "Ponytail", &"head", [buzz,
			["sphere", V.call(0, 0.12, -0.55), V.call(0.3, 0.3, 0.3), Vector3.ZERO, &"hair"],
			["capsule", V.call(0, -0.2, -0.62), V.call(0.6, 0.6, 0.6), V.call(-10, 0, 0), &"hair"]]),
		PropPiece.new(&"long", "Long", &"head", [buzz,
			["sphere", V.call(0, -0.1, -0.28), V.call(1.1, 1.15, 0.65), Vector3.ZERO, &"hair"]]),
	]
	_all[&"facial_hair"] = [
		PropPiece.new(&"none", "None", &"head", []),
		PropPiece.new(&"mustache", "Mustache", &"head", [
			["sphere", V.call(0, MOUTH_Y + 0.03, 0.44), V.call(0.3, 0.06, 0.1), Vector3.ZERO, &"hair"]]),
		PropPiece.new(&"goatee", "Goatee", &"head", [
			["sphere", V.call(0, MOUTH_Y - 0.05, 0.4), V.call(0.12, 0.12, 0.1), Vector3.ZERO, &"hair"]]),
		PropPiece.new(&"beard", "Full beard", &"head", [
			["sphere", V.call(0, MOUTH_Y - 0.06, 0.15), V.call(0.62, 0.36, 0.62), Vector3.ZERO, &"hair"]]),
	]
	_all[&"hat"] = [
		PropPiece.new(&"none", "None", &"head", []),
		PropPiece.new(&"cap", "Cap", &"head", [
			["sphere", V.call(0, 0.28, -0.02), V.call(1.08, 0.62, 1.08)],
			["cylinder", V.call(0, 0.1, 0.48), V.call(0.6, 0.03, 0.45), V.call(-8, 0, 0)]]),
		PropPiece.new(&"beanie", "Beanie", &"head", [
			["sphere", V.call(0, 0.26, -0.02), V.call(1.1, 0.78, 1.1)],
			["sphere", V.call(0, 0.66, -0.02), V.call(0.2, 0.2, 0.2)]]),
		PropPiece.new(&"top_hat", "Top hat", &"head", [
			["cylinder", V.call(0, 0.42, 0), V.call(1.15, 0.03, 1.15), Vector3.ZERO, DARK],
			["cylinder", V.call(0, 0.72, 0), V.call(0.7, 0.6, 0.7), Vector3.ZERO, DARK],
			["cylinder", V.call(0, 0.5, 0), V.call(0.72, 0.1, 0.72)]]),
		PropPiece.new(&"crown", "Crown", &"head", [
			["cylinder", V.call(0, 0.5, 0), V.call(0.62, 0.18, 0.62), Vector3.ZERO, GOLD],
			["cone", V.call(0, 0.66, 0.28), V.call(0.12, 0.16, 0.12), Vector3.ZERO, GOLD],
			["cone", V.call(0.27, 0.66, 0.09), V.call(0.12, 0.16, 0.12), Vector3.ZERO, GOLD],
			["cone", V.call(-0.27, 0.66, 0.09), V.call(0.12, 0.16, 0.12), Vector3.ZERO, GOLD],
			["cone", V.call(0.17, 0.66, -0.23), V.call(0.12, 0.16, 0.12), Vector3.ZERO, GOLD],
			["cone", V.call(-0.17, 0.66, -0.23), V.call(0.12, 0.16, 0.12), Vector3.ZERO, GOLD]]),
	]
	var bridge := ["box", V.call(0, EYE_Y, 0.48), V.call(0.12, 0.02, 0.02)]
	_all[&"glasses"] = [
		PropPiece.new(&"none", "None", &"head", []),
		PropPiece.new(&"round", "Round", &"head", [bridge,
			["torus", V.call(-EYE_X, EYE_Y, 0.45), V.call(0.22, 0.22, 0.22), V.call(90, 0, 0)],
			["torus", V.call(EYE_X, EYE_Y, 0.45), V.call(0.22, 0.22, 0.22), V.call(90, 0, 0)]]),
		PropPiece.new(&"square", "Square", &"head", [bridge,
			["box", V.call(-EYE_X, EYE_Y, 0.45), V.call(0.22, 0.15, 0.03)],
			["box", V.call(EYE_X, EYE_Y, 0.45), V.call(0.22, 0.15, 0.03)]]),
		PropPiece.new(&"shades", "Sunglasses", &"head", [bridge,
			["sphere", V.call(-EYE_X, EYE_Y, 0.46), V.call(0.24, 0.15, 0.05), Vector3.ZERO, DARK],
			["sphere", V.call(EYE_X, EYE_Y, 0.46), V.call(0.24, 0.15, 0.05), Vector3.ZERO, DARK]]),
	]
	_all[&"extra"] = [
		PropPiece.new(&"none", "None", &"chest", []),
		PropPiece.new(&"scarf", "Scarf", &"chest", [
			["torus", V.call(0, 0.46, 0.02), V.call(0.8, 1.2, 1.15)],
			["capsule", V.call(0.15, 0.12, 0.55), V.call(0.6, 0.55, 0.3), V.call(0, 0, 8)]]),
		PropPiece.new(&"backpack", "Backpack", &"chest", [
			["box", V.call(0, -0.05, -0.72), V.call(0.7, 0.85, 0.4)],
			["box", V.call(0, -0.25, -0.95), V.call(0.5, 0.35, 0.12)]]),
		PropPiece.new(&"chain", "Gold chain", &"chest", [
			["torus", V.call(0, 0.32, 0.18), V.call(0.55, 0.3, 0.7), V.call(-25, 0, 0), GOLD]]),
	]
