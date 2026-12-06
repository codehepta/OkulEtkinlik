extends GutTest
## InterruptPolicy (R1): ilk yanlıştan sonraki yönergenin hangi sınıfta ne zaman kesilebileceği.

func test_only_grade1_replays_stimulus() -> void:
	assert_true(InterruptPolicy.replays_stimulus(1), "1. sınıfta hedef uyaran yeniden çalar")
	assert_false(InterruptPolicy.replays_stimulus(2))
	assert_false(InterruptPolicy.replays_stimulus(3))

func test_grade1_released_after_all_lines() -> void:
	assert_eq(InterruptPolicy.release_delay(1), -1.0, "1. sınıf: bütün satırlar bitince bırakılır")

func test_grade2_and_3_released_after_interrupt_delay() -> void:
	assert_eq(InterruptPolicy.release_delay(2), MotivationConfig.INTERRUPT_AFTER_S)
	assert_eq(InterruptPolicy.release_delay(3), MotivationConfig.INTERRUPT_AFTER_S)

func test_interrupt_delay_is_one_second() -> void:
	assert_eq(MotivationConfig.INTERRUPT_AFTER_S, 1.0)
