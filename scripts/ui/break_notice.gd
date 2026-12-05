extends RefCounted
## Harita, albüm ve ağaç ev girişi: ekranın giriş satırı, ardından süre azaldıysa (günde bir kez)
## "Birazdan dinlenme zamanı." (R6). Süre azalmadıysa giriş satırı eskisi gibi beklenmeden okunur.

const NarrationWait: GDScript = preload("res://scripts/ui/narration_wait.gd")
const LINE: String = "vo.mola.birazdan"

static func intro(host: Node, app: Node, intro_id: String) -> void:
	var timer: Node = app.session_timer
	if not timer.near_end_due():
		app.narrator.say(intro_id)
		return
	await NarrationWait.say(host, app.narrator, intro_id)
	if not is_instance_valid(host) or not host.is_inside_tree() or not timer.near_end_due():
		return
	timer.mark_near_end_said()
	app.narrator.say(LINE)
