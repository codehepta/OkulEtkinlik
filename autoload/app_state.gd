extends Node
## Uygulama durumu: etkin profil ve ekranlar arası geçiş.
## Sahneleri kendisi yönetir (scene_root altında tek ekran); testlerde scene_root değiştirilebilir.

const SCENES: Dictionary = {
	"splash": "res://scenes/ui/splash.tscn",
	"profile_select": "res://scenes/ui/profile_select.tscn",
	"profile_create": "res://scenes/ui/profile_create.tscn",
	"world_map": "res://scenes/ui/world_map.tscn",
	"region_path": "res://scenes/ui/region_path.tscn",
	"lesson": "res://scenes/ui/lesson_runner.tscn",
	"result": "res://scenes/ui/result.tscn",
	"album": "res://scenes/ui/sticker_album.tscn",
	"parent_gate": "res://scenes/ui/parent_gate.tscn",
	"parent_panel": "res://scenes/ui/parent_panel.tscn",
	"first_setup": "res://scenes/ui/first_setup.tscn",
	"session_end": "res://scenes/ui/session_end.tscn",
	"tree_house": "res://scenes/ui/tree_house.tscn",
}

## Testlerde sahne tablosu değiştirilebilir (varsayılan: SCENES).
var scenes: Dictionary = SCENES.duplicate()

## Etkin profil kimliği ("" = seçili profil yok).
var profile_id: String = ""
## Etkin profilin sınıfı (0 = bilinmiyor); SubtitleBubble okur.
var active_grade: int = 0

## Testlerde sahte düğümlerle değiştirilir.
var progress: Node = Progress
var session_timer: Node = SessionTimer
var narrator: Node = Narrator
var audio: Node = AudioDirector
var save: Node = SaveService
var content: Node = ContentDB
## Çıkartma listesi dosyası; testlerde değiştirilir.
var stickers_path: String = "res://content/stickers.json"
## Ekran animasyonu ve bekleme çarpanı (1 = normal); testlerde 0.
var anim_scale: float = 1.0
## Ekranların ekleneceği düğüm; boşsa get_tree().root.
var scene_root: Node = null

## B2: Bilge'nin istek balonu bu oturumda gösterildi mi? Profil seçilince yeni oturum başlar.
var wish_shown: bool = false

## Son başarısız goto'nun nedeni (dosya henüz yoksa); hata günlüğünü kirletmez.
var last_error: String = ""

var _current: Node = null
var _current_name: String = ""

## Altyazı balonunun katmanı: bütün ekranların (katman 0) üstünde.
const SUBTITLE_LAYER: int = 10
const SUBTITLE_SCENE: String = "res://scenes/components/subtitle_bubble.tscn"

func _ready() -> void:
	# Kayıtlı ses seviyelerini açılışta uygula.
	audio.apply_volumes(save.data["settings"] as Dictionary)
	# Yalnızca gerçek autoload kil temasını kurar ve tek altyazı balonunu takar; testlerin kurduğu örnekler bunları yapmaz.
	if get_tree().root.get_node_or_null("AppState") == self:
		ClayStyle.install()
		_mount_subtitle_bubble()

## Uygulama geneli tek altyazı balonu: alt orta, dokunmaları geçirir (spec §6, sessiz yol).
func _mount_subtitle_bubble() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.name = "SubtitleLayer"
	layer.layer = SUBTITLE_LAYER
	add_child(layer)
	var bubble: Control = (load(SUBTITLE_SCENE) as PackedScene).instantiate() as Control
	bubble.name = "SubtitleBubble"
	layer.add_child(bubble)

func current_scene_name() -> String:
	return _current_name

func current_scene() -> Node:
	return _current

## Ana sahne olarak açılan ekranı (Splash) AppState'e tanıtır; sonraki goto onu kaldırır.
func adopt_scene(scene_name: String, node: Node) -> void:
	_current = node
	_current_name = scene_name

## Çocuğun oynadığı ekranlar: süre dolduysa buralara girilmez (spec §3.6).
const PLAY_SCENES: Array[String] = ["world_map", "region_path", "lesson", "result", "album", "tree_house"]

func goto(scene: String, args: Dictionary = {}) -> void:
	if PLAY_SCENES.has(scene) and profile_id != "" and session_timer.is_locked() and not _is_final_result(scene, args):
		scene = "session_end"
		args = {}
	if not scenes.has(scene):
		push_error("AppState: bilinmeyen sahne: %s" % scene)
		return
	last_error = ""
	var path: String = str(scenes[scene])
	if not ResourceLoader.exists(path):
		last_error = "sahne dosyası yok: %s" % path
		return
	var packed: PackedScene = load(path) as PackedScene
	var node: Node = packed.instantiate()
	if "app" in node:
		node.set("app", self)
	var host: Node = scene_root if scene_root != null else get_tree().root
	var use_root: bool = scene_root == null
	if is_instance_valid(_current):
		_current.queue_free()
	host.add_child(node)
	if use_root:
		get_tree().current_scene = node
	_current = node
	_current_name = scene
	if node.has_method("enter"):
		node.call("enter", args)

## Süre dolduğu için biten dersin sonucu (R6) kilitliyken de açılır; sonuç ekranı kendisi
## oturum sonuna geçer: durak tamamlandıysa sırayı oynatıp, yarım kaldıysa hemen
## ({"saved": ...} ile). Düğmeleri başka oyun ekranına geçemez (kilit korur).
func _is_final_result(scene: String, args: Dictionary) -> bool:
	return scene == "result" and bool(args.get("time_up", false))

## Ayarlardaki "hareketi azalt" seçeneği.
func reduce_motion() -> bool:
	var settings: Variant = save.data.get("settings", {})
	return settings is Dictionary and bool((settings as Dictionary).get("reduce_motion", false))

## Etkin profilin sınıfı (kayıttan okunur; bulunamazsa active_grade).
func current_grade() -> int:
	for p: Dictionary in progress.profiles():
		if str(p["id"]) == profile_id:
			return int(p["grade"])
	return active_grade

## Profili etkinleştirir, sınıfını ayarlar ve süre sayacını yeniden başlatır.
func select_profile(id: String) -> void:
	session_timer.stop()
	profile_id = id
	wish_shown = false
	active_grade = 0
	for p: Dictionary in progress.profiles():
		if str(p["id"]) == id:
			active_grade = int(p["grade"])
	session_timer.start(id)

## Profil seçildikten ya da oluşturulduktan sonra: kilitliyse session_end, değilse world_map.
func enter_after_profile() -> void:
	if session_timer.is_locked():
		goto("session_end")
	else:
		goto("world_map")
