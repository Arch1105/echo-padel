extends Node3D
class_name ReplayRecorder
## Records ball position, paddle positions, and audio events during a rally
## for playback as a data-driven replay after a point is won. All 3D audio
## from the original rally is re-emitted during playback for accessibility.

var is_recording: bool = false
var replay_data: Array = []

## Frame data recorded each update
class FrameData:
	var time: float
	var ball_pos: Vector3
	var player_col: int
	var player_row: int
	var bot_col: int
	var bot_row: int

## Audio event data
class AudioEvent:
	var time: float
	var type: String  # "bounce", "hit", "net_fault", "miss"
	var position: Vector3
	var is_3d: bool

func _process(delta: float) -> void:
	if not is_recording:
		return
	# Recording happens externally - this just processes the recorded data

func start_recording() -> void:
	is_recording = true
	replay_data.clear()

func stop_recording() -> void:
	is_recording = false

func record_frame(ball_pos: Vector3, player_col: int, player_row: int, bot_col: int, bot_row: int, time: float) -> void:
	if not is_recording:
		return
	var frame = FrameData.new()
	frame.time = time
	frame.ball_pos = ball_pos
	frame.player_col = player_col
	frame.player_row = player_row
	frame.bot_col = bot_col
	frame.bot_row = bot_row
	replay_data.append(frame)

func record_audio_event(event_type: String, position: Vector3, time: float, is_3d: bool = true) -> void:
	if not is_recording:
		return
	var event = AudioEvent.new()
	event.type = event_type
	event.position = position
	event.time = time
	event.is_3d = is_3d
	replay_data.append(event)

func has_replay_data() -> bool:
	return replay_data.size() > 0

func get_replay_data() -> Array:
	return replay_data

func clear_replay_data() -> void:
	replay_data.clear()
