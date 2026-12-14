class_name EquipmentData
extends ItemData

enum Slot { HEAD, ARMOR, BOOTS, CAPE, AMULET, RING, WEAPON, SHIELD }

const SLOT_NAMES := ["Cabeça", "Armadura", "Botas", "Capa", "Amuleto", "Anel", "Arma", "Escudo"]

@export var slot: Slot = Slot.WEAPON
@export var bonuses := StatBlock.new()

func _init() -> void:
	category = Category.EQUIPMENT

func get_bonus(stat: StatBlock.Type) -> int:
	return 0 if bonuses == null else bonuses.get_value(stat)
