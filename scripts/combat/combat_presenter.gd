class_name CombatPresenter
extends RefCounted

## Shared command surface for one fight or a short run.
## CombatState still owns the rules. The HTML bridge only calls these two.


func apply_command(_raw: String) -> void:
	push_error("CombatPresenter: apply_command is not implemented")


func snapshot_json() -> String:
	push_error("CombatPresenter: snapshot_json is not implemented")
	return "{}"
