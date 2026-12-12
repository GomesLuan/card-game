class_name CombatManager
extends Node

signal state_changed(new_state: State)

enum State { PLAYER_TURN, ENEMY_TURN, WON, LOST }

const HAND_SIZE := 5
const MAX_STAMINA := 3

var deck := Deck.new()
var state: State
var stamina: int

var player: Combatant
var enemy: Combatant
var enemy_data: EnemyData
var current_intent: EnemyAction
var _intent_index := 0

func start(cards: Array[CardData], data: EnemyData, hp: int, max_hp: int) -> void:
	player = Combatant.new(max_hp)
	player.hp = hp
	enemy_data = data
	enemy = Combatant.new(data.max_hp)
	deck.setup(cards)
	deck.reshuffled.connect(_on_fatigue)
	_start_player_turn()

func _start_player_turn() -> void:
	state = State.PLAYER_TURN
	stamina = MAX_STAMINA
	player.block = 0
	_pick_next_intent()
	deck.draw_cards(HAND_SIZE)
	if player.is_dead():
		_set_state(State.LOST)
		return
	state_changed.emit(state)

func play_card(card: CardData) -> bool:
	if state != State.PLAYER_TURN or card.cost > stamina:
		return false
	stamina -= card.cost
	for effect in card.effects:
		effect.apply(player, enemy)
	deck.play_card(card)
	if enemy.is_dead():
		_set_state(State.WON)
	return true

func end_turn() -> void:
	if state != State.PLAYER_TURN:
		return
	deck.discard_hand()
	_set_state(State.ENEMY_TURN)
	_enemy_turn()

func _enemy_turn() -> void:
	player.clear_fresh()
	enemy.clear_fresh()
	enemy.block = 0
	for effect in current_intent.effects:
		effect.apply(enemy, player)
	if player.is_dead():
		_set_state(State.LOST)
		return
	player.tick_statuses()
	enemy.tick_statuses()
	_start_player_turn()

func _pick_next_intent() -> void:
	current_intent = enemy_data.pattern[_intent_index]
	_intent_index = (_intent_index + 1) % enemy_data.pattern.size()

func _on_fatigue(level: int) -> void:
	player.lose_hp(level)  # punição provisória

func _set_state(s: State) -> void:
	state = s
	state_changed.emit(s)
