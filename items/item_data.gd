class_name ItemData
extends Resource

# categorias provisórias, ajuste quando definir os itens de verdade
enum Category { EQUIPMENT, UPGRADE, TOOL, KEY }

@export var item_name := ""
@export_multiline var description := ""
@export var category: Category = Category.UPGRADE
