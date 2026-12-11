class_name Deck
extends RefCounted

signal reshuffled(fatigue: int)

var draw_pile: Array[CardData] = []
var discard_pile: Array[CardData] = []
var hand: Array[CardData] = []
var fatigue: int = 0

func setup(cards: Array[CardData]) -> void:
	draw_pile = cards.duplicate()
	draw_pile.shuffle()
	discard_pile.clear()
	hand.clear()
	fatigue = 0

func draw_card() -> CardData:
	if draw_pile.is_empty():
		if discard_pile.is_empty():
			return null
		_reshuffle()
	var card: CardData = draw_pile.pop_back()
	hand.append(card)
	return card

func draw_cards(amount: int) -> void:
	for i in amount:
		draw_card()

func play_card(card: CardData) -> void:
	hand.erase(card)
	discard_pile.append(card)

func discard_hand() -> void:
	discard_pile.append_array(hand)
	hand.clear()

func _reshuffle() -> void:
	draw_pile = discard_pile.duplicate()
	discard_pile.clear()
	draw_pile.shuffle()
	fatigue += 1
	reshuffled.emit(fatigue)
