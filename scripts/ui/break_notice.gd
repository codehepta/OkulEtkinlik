extends RefCounted
## Harita, albüm ve ağaç ev girişi: ekranın giriş satırı, ardından süre azaldıysa (günde bir kez)
## "Birazdan dinlenme zamanı." (R6). Süre azalmadıysa giriş satırı eskisi gibi beklenmeden okunur.

const NarrationWait: GDScript = preload("res://scripts/ui/narration_wait.gd")
const LINE: String = "vo.mola.birazdan"

## wait_intro: ön uyarı yoksa giriş satırının bitmesi de beklenir (ardından iş yapan çağıran için,
## ör. Bilge'nin istek balonu); en çok wait_timeout saniye.
static func intro(host: Node, app: Node, intro_id: String, wait_intro: bool = false, wait_timeout: float = 6.0) -> void:
	var timer: Node = app.session_timer
	if not timer.near_end_due():
		if wait_intro:
			await NarrationWait.say(host, app.narrator, intro_id, wait_timeout)
		else:
			app.narrator.say(intro_id)
		return
	await NarrationWait.say(host, app.narrator, intro_id)
	if not is_instance_valid(host) or not host.is_inside_tree() or not timer.near_end_due():
		return
	timer.mark_near_end_said()
	app.narrator.say(LINE)
