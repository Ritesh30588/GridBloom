extends Control

# GridBloom — UI Controller
# Handles score display

@onready var score_label := $ScoreLabel
@onready var best_label := $BestLabel
@onready var lines_label := $LinesLabel

var current_score := 0
var best_score := 0
var lines_cleared := 0

func _ready():
	update_display()

func update_display():
	if score_label:
		score_label.text = "Score: " + str(current_score)
	if best_label:
		best_label.text = "Best: " + str(best_score)
	if lines_label:
		lines_label.text = "Lines: " + str(lines_cleared)

func set_score(score: int):
	current_score = score
	update_display()

func set_best(score: int):
	best_score = score
	update_display()

func set_lines(lines: int):
	lines_cleared = lines
	update_display()