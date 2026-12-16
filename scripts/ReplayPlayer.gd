extends Node3D
class_name ReplayPlayer
## Plays back a recorded replay with ball/paddle animations and re-emits
## all 3D audio events from the original rally for accessibility.

var ball: Ball
var player: PlayerController
var bot: BotAI

func _ready() -> void:
	var parent = get_parent()
	if parent:
		ball = parent.get_node_or_null("Ball")
		player = parent.get_node_or_null("Player")
		bot = parent.get_node_or_null("Bot")

var is_playing: bool = false
var replay_data: Array = []
var playback_time: float = 0.0
var frame_index: int = 0

signal replay_finished

func _process(delta: float) -> void:
	if not is_playing or replay_data.size() == 0:
		return

	playback_time += delta

	# Play back frames and audio events
	while frame_index < replay_data.size():
		var item = replay_data[frame_index]

		# Check if it's a frame or audio event by checking for attributes
		if item.has_method("get_class"):
			# It's one of our custom classes - check the type
			if item is ReplayRecorder.FrameData:
				if item.time <= playback_time:
					_play_frame(item)
					frame_index += 1
				else:
					break
			elif item is ReplayRecorder.AudioEvent:
				if item.time <= playback_time:
					_play_audio_event(item)
					frame_index += 1
				else:
					break
		else:
			frame_index += 1

	# Check if replay is finished
	if frame_index >= replay_data.size():
		is_playing = false
		replay_finished.emit()

func play_replay(data: Array, duration: float) -> void:
	replay_data = data
	playback_time = 0.0
	frame_index = 0
	is_playing = true

	# Calculate maximum time from replay data
	var max_time: float = 0.0
	for item in replay_data:
		if item is ReplayRecorder.FrameData or item is ReplayRecorder.AudioEvent:
			if item.time > max_time:
				max_time = item.time

	# Wait for replay to finish
	await get_tree().create_timer(max_time + 0.5).timeout
	is_playing = false
	replay_finished.emit()

func stop_replay() -> void:
	is_playing = false
	playback_time = 0.0
	frame_index = 0

func _play_frame(frame: ReplayRecorder.FrameData) -> void:
	# Update ball visual position
	if ball:
		ball.global_position = frame.ball_pos

	# Update paddle positions (without animation)
	if player and frame.player_col >= 0:
		player.current_col = frame.player_col
		player.current_row_local = frame.player_row
		player._snap_to_current_cell(false)

	if bot and frame.bot_col >= 0:
		bot.current_col = frame.bot_col
		bot.current_row_local = frame.bot_row
		bot._snap_to_current_cell(false)

func _play_audio_event(event: ReplayRecorder.AudioEvent) -> void:
	match event.type:
		"bounce":
			Sfx3D.play_at("bounce", event.position)
		"hit":
			Sfx3D.play_at("hit", event.position)
		"net_fault":
			Sfx3D.play_ui("net_fault")
		"miss":
			Sfx3D.play_ui("miss")
