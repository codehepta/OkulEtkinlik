class_name ToySteps
extends RefCounted
## Oyuncak adım sözlüğü: yapı ve süslerin dokunma tepkilerini tanımlayan adımlar. Saf mantık.
## Adım ya düz bir tür ("glow") ya da `sound:<sfx anahtarı>` biçimindedir.

const KINDS: Array[String] = ["glow", "dim", "wobble", "swing", "spin", "sparkle", "visitor", "sound"]
const SOUND_PREFIX: String = "sound:"

## {"kind": tür, "sfx": ses anahtarı}; geçersiz adımda kind "" olur.
static func parse(step: String) -> Dictionary:
	if step.begins_with(SOUND_PREFIX):
		var sfx: String = step.substr(SOUND_PREFIX.length())
		if sfx != "":
			return {"kind": "sound", "sfx": sfx}
		return {"kind": "", "sfx": ""}
	if step != "sound" and KINDS.has(step):
		return {"kind": step, "sfx": ""}
	return {"kind": "", "sfx": ""}

static func valid(step: String) -> bool:
	return str(parse(step)["kind"]) != ""

## Döngüsel sonraki indeks; count 0 ise 0.
static func next_index(i: int, count: int) -> int:
	if count <= 0:
		return 0
	return (i + 1) % count
