extends RefCounted
class_name BattingPair

static func opposite_crease_z(current_z: float) -> float:
	return -7.0 if current_z > -2.0 else 2.1

static func next_batter_index(striker_index: int, non_striker_index: int, roster_size: int) -> int:
	var next_index := maxi(striker_index, non_striker_index) + 1
	return next_index if next_index < roster_size else -1

static func roles_swap_after_completed_runs(completed_runs: int) -> bool:
	return completed_runs > 0 and completed_runs % 2 == 1
