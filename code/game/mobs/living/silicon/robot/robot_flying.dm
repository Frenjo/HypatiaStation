/*
 * Flying Robots
 *
 * Robots which were built on an endoskeleton with a hover unit. They hover for as long as they're able to move, and land when they can't.
 */
/mob/living/silicon/robot
	var/hovering = FALSE // Whether we're off of the ground.

/mob/living/silicon/robot/is_airborne()
	return hovering

// Flying robots don't weigh much, so they can't push past anybody who's bigger than an animal.
/mob/living/silicon/robot/proc/make_lightweight()
	mob_bump_flag = SIMPLE_ANIMAL
	mob_swap_flags = MONKEY | SLIME | SIMPLE_ANIMAL
	mob_push_flags = MONKEY | SLIME | SIMPLE_ANIMAL

// Takes off or lands, depending on whether we're able to hover.
/mob/living/silicon/robot/proc/update_hovering()
	var/should_hover = frame_type::can_hover && canmove && has_power && stat != DEAD
	if(should_hover == hovering)
		return
	hovering = should_hover
	if(hovering)
		SET_PASS_FLAGS(src, PASS_FLAG_TABLE)
		start_floating_animation()
		animate(src, pixel_y = initial(pixel_y), time = 0.5 SECONDS, flags = ANIMATION_PARALLEL)
	else
		UNSET_PASS_FLAGS(src, PASS_FLAG_TABLE)
		stop_floating_animation(0.5 SECONDS)
		animate(src, pixel_y = initial(pixel_y) - 8, time = 0.5 SECONDS, flags = ANIMATION_PARALLEL)

// Hovering costs more power when we're moving, and even more when there's no gravity to push against.
/mob/living/silicon/robot/on_self_move()
	if(!hovering || isnull(cell))
		return
	var/cost = isspace(loc) || !lastarea?.has_gravity ? HOVER_SPACE_POWER_COST : HOVER_MOVE_POWER_COST
	cell.use(min(cost, cell.charge))