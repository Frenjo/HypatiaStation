/*
 * Hivebot Guns
 *
 * These fire the same shots as simple hivebots, but they're powered by the cell of whichever hivebot has them.
 */
/obj/item/gun/energy/hivebot
	name = "hivebot gun"
	desc = "A gun that's built into a hivebot's arm. It fires a lot of bullets, but not very accurately."
	icon = 'icons/mob/silicon/hivebot.dmi'
	icon_state = "hivebot_gun"

	use_robot_cell = TRUE

	fire_modes = list(/decl/fire_mode/energy/hivebot)

/obj/item/gun/energy/hivebot/interceptor
	icon_state = "hivebot_gun-interceptor"

	fire_modes = list(/decl/fire_mode/energy/hivebot, /decl/fire_mode/energy/hivebot/spray)

/obj/item/gun/energy/hivebot/strong
	fire_modes = list(/decl/fire_mode/energy/hivebot/strong)

/obj/item/gun/energy/hivebot/update_icon()
	return

/obj/item/gun/energy/hivebot/handle_post_fire(atom/target, mob/user, point_blank = FALSE, reflex = FALSE, show_message = TRUE)
	. = ..()
	if(show_message) // This is only the first shot of each burst.
		light_up(user)

// Lights up whoever's firing us until the burst is over.
/obj/item/gun/energy/hivebot/proc/light_up(mob/living/silicon/robot/robby)
	set waitfor = FALSE

	if(!istype(robby))
		return
	robby.set_light(4, 2, HIVEBOT_GUNFIRE_COLOUR)
	sleep(max(burst * burst_delay, HIVEBOT_BLAST_LIGHT_TIME)) // Some of them fire everything at once.
	if(!GC_DESTROYED(robby))
		robby.update_lamp()

/*
 * Fire Modes
 */
/decl/fire_mode/energy/hivebot
	name = "bursts"
	projectile_type = /obj/projectile/hivebotbullet
	charge_cost = 10
	fire_sound = 'sound/weapons/gun/gunshot.ogg'

	burst = /mob/living/simple/hostile/hivebot/range::burst_shots
	burst_delay = HIVEBOT_SHOT_DELAY
	shot_spread = /mob/living/simple/hostile/hivebot/range::shot_spread
	fire_delay = 2 SECONDS

/decl/fire_mode/energy/hivebot/spray
	name = "spray"

	burst = /mob/living/simple/hostile/hivebot/rapid::burst_shots
	shot_spread = /mob/living/simple/hostile/hivebot/rapid::shot_spread
	fire_delay = 4 SECONDS

/decl/fire_mode/energy/hivebot/strong
	burst = /mob/living/simple/hostile/hivebot/strong::burst_shots
	shot_spread = /mob/living/simple/hostile/hivebot/strong::shot_spread