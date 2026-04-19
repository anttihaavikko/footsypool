class_name Leaderboards extends VBoxContainer

@export var game_name := "fff"
@export var per_page := 9
@export var row_prefab: PackedScene

var base_url := "https://games.sahaqiel.com"
var http_req: HTTPRequest

var player_name: String
var player_id: String
var rows: Array[ScoreRow] = []

func _ready() -> void:
	http_req = HTTPRequest.new()
	add_child(http_req)
	for i in per_page:
		var row = row_prefab.instantiate() as ScoreRow
		rows.push_back(row)
		add_child(row)
	load_scores(0)

func load_scores(page: int):
	var url = "%s/leaderboards/load-scores.php?amt=%d&p=%d&game=%s" % [base_url, per_page, page, game_name]
	print(url)
	http_req.request_completed.connect(got_scores)
	http_req.request(url)
	
func submit(score: int, level: int):
	var data := "";
	data += player_name
	data += "," + player_id
	data += "," + str(level)
	data += "," + str(round(score))
	data += "," + str(Secrets.get_verification_number(player_name, score, level))
	data += "," + game_name;
	var url = "%s/leaderboards/save-score.php?str=%s" % [base_url, data]
	http_req.request(url)

func got_scores(_result: int, _response_code: int, _headers: PackedStringArray, body: PackedByteArray):
	var json := JSON.new()
	json.parse(body.get_string_from_utf8())
	var i := 0
	for score in json.get_data().scores:
		rows[i].name_label.text = "%d. %s" % [score.position, score.name]
		rows[i].score_label.text = Utils.as_score(int(score.score)) + " "
		i += 1
