extends Area2D
signal collected
var taken: bool = false
var elapsed: float = 0.0
func _ready() -> void:
    body_entered.connect(_on_body_entered)
func _process(delta: float) -> void:
    elapsed += delta
    $Visual.position.y = sin(elapsed * 3.0) * 4.0
func _on_body_entered(body: Node2D) -> void:
    if taken or not body.is_in_group("player") or body.is_dead:
        return
    taken = true
    hide()
    set_deferred("monitoring", false)
    collected.emit()
    queue_free()
