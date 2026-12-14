class_name CombatUI
extends Control

signal combat_finished(won: bool, remaining_hp: int)

@onready var enemy_label: Label = %EnemyLabel
@onready var result_label: Label = %ResultLabel
@onready var player_label: Label = %PlayerLabel
@onready var hand_box: HBoxContainer = %HandBox
@onready var end_turn_button: Button = %EndTurnButton
@onready var continue_button: Button = %ContinueButton

var combat := CombatManager.new()

func _ready() -> void:
	add_child(combat)
	combat.state_changed.connect(func(_s): refresh())
	end_turn_button.pressed.connect(_on_end_turn_pressed)
	continue_button.pressed.connect(_on_continue_pressed)
	continue_button.hide()

func begin(deck: Array[CardData], enemy_data: EnemyData, hp: int, max_hp: int) -> void:
	combat.start(deck, enemy_data, hp, max_hp)

func _on_card_pressed(card: CardData) -> void:
	combat.play_card(card)
	refresh()

func _on_end_turn_pressed() -> void:
	combat.end_turn()
	refresh()

func _on_continue_pressed() -> void:
	combat_finished.emit(combat.state == CombatManager.State.WON, combat.player.hp)

func refresh() -> void:
	enemy_label.text = "%s  |  HP: %d  |  Bloqueio: %d\n%s\nIntenção: %s" % [
		combat.enemy_data.enemy_name, combat.enemy.hp, combat.enemy.block,
		combat.enemy.get_status_text(), combat.current_intent.get_description()]
	player_label.text = "HP: %d   Bloqueio: %d   Stamina: %d/%d   Fadiga: %d\n%s" % [
		combat.player.hp, combat.player.block, combat.stamina,
		CombatManager.MAX_STAMINA, combat.deck.fatigue, combat.player.get_status_text()]

	var my_turn := combat.state == CombatManager.State.PLAYER_TURN
	end_turn_button.disabled = not my_turn

	for child in hand_box.get_children():
		hand_box.remove_child(child)
		child.queue_free()

	for card in combat.deck.hand:
		var button := Button.new()
		button.text = "%s\n\nCusto: %d\n\n%s" % [card.card_name, card.cost, card.get_description()]
		button.custom_minimum_size = Vector2(130, 180)
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.disabled = not my_turn or card.cost > combat.stamina
		button.pressed.connect(_on_card_pressed.bind(card))
		hand_box.add_child(button)

	match combat.state:
		CombatManager.State.WON:
			result_label.text = "VITÓRIA!"
		CombatManager.State.LOST:
			result_label.text = "DERROTA..."
		_:
			result_label.text = ""
	var finished := combat.state in [CombatManager.State.WON, CombatManager.State.LOST]
	continue_button.visible = finished
	if combat.state == CombatManager.State.LOST:
		continue_button.text = "Carregar último jogo salvo" if GameState.has_save_point else "Recomeçar"
	else:
		continue_button.text = "Continuar"
