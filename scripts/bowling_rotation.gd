extends RefCounted
class_name BowlingRotation

static func get_max_overs_per_bowler(match_overs: int, bowler_count: int = 5) -> int:
	if match_overs <= 0 or bowler_count <= 0:
		return 0
	return int(ceil(float(match_overs) / float(bowler_count)))

static func select_next_bowler(
		bowler_indices: Array[int],
		overs_bowled: Dictionary,
		current_index: int,
		max_overs_per_bowler: int
	) -> int:
	if bowler_indices.size() < 2 or max_overs_per_bowler <= 0:
		return -1
	for offset in range(1, bowler_indices.size() + 1):
		var candidate: int = bowler_indices[(bowler_indices.find(current_index) + offset) % bowler_indices.size()]
		if candidate == current_index:
			continue
		if int(overs_bowled.get(candidate, 0)) < max_overs_per_bowler:
			return candidate
	return -1

static func record_completed_over(overs_bowled: Dictionary, bowler_index: int) -> Dictionary:
	var updated := overs_bowled.duplicate()
	updated[bowler_index] = int(updated.get(bowler_index, 0)) + 1
	return updated
