class_name ItemData
extends Resource

enum Category { EQUIPMENT, TOOL, KEY, CONSUMABLE }

const CATEGORY_NAMES := ["Equipamento", "Ferramenta", "Item-chave", "Consumível"]

@export var item_name := ""
@export_multiline var description := ""
@export var category: Category = Category.KEY
