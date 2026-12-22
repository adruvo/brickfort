extends GdUnitTestSuite
## A real mouse that reports itself during a touch must not reach the game (TouchGuard).


func _touch(pressed: bool, index: int = 0) -> InputEventScreenTouch:
	var event: InputEventScreenTouch = InputEventScreenTouch.new()
	event.pressed = pressed
	event.index = index
	return event


func _motion(device: int = 0) -> InputEventMouseMotion:
	var event: InputEventMouseMotion = InputEventMouseMotion.new()
	event.device = device
	return event


func test_the_mouse_is_free_without_a_finger() -> void:
	var guard: TouchGuard = TouchGuard.new()
	assert_bool(guard.blocks(_motion())).is_false()
	guard.blocks(_touch(true))
	guard.blocks(_touch(false))
	assert_bool(guard.blocks(_motion())).is_false()


func test_a_finger_shuts_the_real_mouse_out() -> void:
	var guard: TouchGuard = TouchGuard.new()
	assert_bool(guard.blocks(_touch(true))).is_false()
	assert_bool(guard.blocks(_motion())).is_true()
	assert_bool(guard.blocks(_motion())).is_true()
	assert_bool(guard.blocks(_motion(InputEvent.DEVICE_ID_EMULATION))).is_false()


func test_two_fingers_have_to_leave() -> void:
	var guard: TouchGuard = TouchGuard.new()
	guard.blocks(_touch(true, 0))
	guard.blocks(_touch(true, 1))
	guard.blocks(_touch(false, 0))
	assert_bool(guard.blocks(_motion())).is_true()
	guard.blocks(_touch(false, 1))
	assert_bool(guard.blocks(_motion())).is_false()


func test_a_click_or_a_lost_window_ends_the_touch() -> void:
	var guard: TouchGuard = TouchGuard.new()
	guard.blocks(_touch(true))
	assert_bool(guard.blocks(InputEventMouseButton.new())).is_false()
	assert_bool(guard.blocks(_motion())).is_false()
	guard.blocks(_touch(true))
	guard.release()
	assert_bool(guard.blocks(_motion())).is_false()
