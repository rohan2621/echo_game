extends Panel

@onready var animated_sprite_2d: AnimatedSprite2D = $Emote/AnimatedSprite2D
@onready var emote_timer: Timer = $Emote/EmoteTimer

var idle_emotes: Array[String] = ["idle", "smile", "ear_wave", "blink"]


func _ready() -> void:
	animated_sprite_2d.play("idle")
	emote_timer.start()


func play_emote(animation: String) -> void:
	animated_sprite_2d.play(animation)


func _on_emote_timer_timeout() -> void:
	var index = randi_range(0, idle_emotes.size() - 1)

	animated_sprite_2d.play(idle_emotes[index])

	emote_timer.start()
