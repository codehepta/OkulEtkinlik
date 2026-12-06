class_name BilgeWish
extends RefCounted
## B2: Bilge'nin küçük istekleri. Haritada ve patikada oturumda en çok bir kez, çocuğun hemen
## yapabileceği bir şey ister: bir bölgeye gitmek, Ağaç Evi'ne bakmak ya da kurulmuş bir yapıya
## dokunmak. Seçim deterministiktir (gün sayısı); gelecekteki bir ödül ya da kurulmamış bir yapı
## hiçbir zaman seçilmez. Sahnesiz, saf mantık.

## İstek yapılınca (yalnızca patikadaki yapı dokunuşunda) Bilge'nin teşekkürü.
const THANKS_LINE: String = "vo.bilge.istek.oldu"

const VOICE: Dictionary = {
	"region": "vo.bilge.istek.bolge",
	"tree_house": "vo.bilge.istek.agac_evi",
	"toy": "vo.bilge.istek.yapi",
}

## Balon gösterilebilir mi? Bu oturumda gösterilmediyse, ön uyarı penceresinde değilsek ve süre
## dolmamışsa.
static func can_show(shown_this_session: bool, near_end: bool, locked: bool) -> bool:
	return not shown_this_session and not near_end and not locked

## Harita isteği: adaylar sırayla içeriği olan ders bölgeleri, sonra Ağaç Evi; gün sırayla döner.
static func pick_map(day: int, regions: PackedStringArray) -> Dictionary:
	var candidates: Array[Dictionary] = []
	for subject: String in regions:
		candidates.append({"kind": "region", "target": subject})
	candidates.append({"kind": "tree_house", "target": ""})
	return candidates[posmod(day, candidates.size())].duplicate()

## Patika isteği: yalnızca bu patikada kurulmuş (ve dokunulabilen) yapılardan biri; yoksa {}.
static func pick_path(day: int, built: PackedStringArray) -> Dictionary:
	if built.is_empty():
		return {}
	return {"kind": "toy", "target": built[posmod(day, built.size())]}

## İsteğin türüne göre Bilge'nin (yalnızca dokununca okunan) satırı; bilinmeyen türde "".
static func voice_for(kind: String) -> String:
	return str(VOICE.get(kind, ""))
