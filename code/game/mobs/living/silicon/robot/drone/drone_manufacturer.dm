/obj/machinery/drone_fabricator
	name = "drone fabricator"
	desc = "A large automated factory for producing maintenance drones."
	icon = 'icons/obj/machines/drone_fab.dmi'
	icon_state = "drone_fab_idle"
	density = TRUE
	anchored = TRUE
	bound_width = 64

	power_usage = alist(
		USE_POWER_IDLE = 20,
		USE_POWER_ACTIVE = 5000
	)

	var/produce_drones = FALSE
	COOLDOWN_DECLARE(build_time)
	var/drone_ready = FALSE

/obj/machinery/drone_fabricator/New()
	. = ..()
	produce_drones = CONFIG_GET(/decl/configuration_entry/allow_drone_spawn)

/obj/machinery/drone_fabricator/power_change()
	if(powered())
		stat &= ~NOPOWER
	else
		stat |= NOPOWER
	update_icon()

/obj/machinery/drone_fabricator/update_icon()
	if(stat & NOPOWER)
		icon_state = "drone_fab_nopower"
	else if(drone_ready)
		icon_state = "drone_fab_idle"
	else
		icon_state = "drone_fab_active"

/obj/machinery/drone_fabricator/process()
	if((stat & NOPOWER) || drone_ready || !COOLDOWN_FINISHED(src, build_time))
		return

	drone_ready = TRUE
	update_icon()
	visible_message("\The [src] voices a strident beep, indicating a drone chassis is prepared.")

/obj/machinery/drone_fabricator/get_examine_text(mob/user)
	. = ..()
	if(!produce_drones)
		return
	if(!drone_ready)
		return
	if(!isghost(user))
		return
	if(!CONFIG_GET(/decl/configuration_entry/allow_drone_spawn))
		return
	if(count_drones() >= CONFIG_GET(/decl/configuration_entry/max_maint_drones))
		return
	. += "<B>A drone is prepared. Press the 'Join As...' button to spawn as a maintenance drone.</B>"

/obj/machinery/drone_fabricator/proc/count_drones()
	var/drones = 0
	for(var/mob/living/silicon/robot/drone/D in GLOBL.mob_list)
		if(isnotnull(D.key) && isnotnull(D.client))
			drones++
	return drones

// Returns TRUE if there's a drone prepared which somebody could join as.
/obj/machinery/drone_fabricator/proc/has_drone_ready()
	return !(stat & NOPOWER) && produce_drones && drone_ready

/obj/machinery/drone_fabricator/proc/create_drone(client/player)
	if(!has_drone_ready())
		return

	if(!CONFIG_GET(/decl/configuration_entry/allow_drone_spawn) || count_drones() >= CONFIG_GET(/decl/configuration_entry/max_maint_drones))
		return

	if(isnull(player) || !isghost(player.mob))
		return

	visible_message("\The [src] churns and grinds as it lurches into motion, disgorging a shiny new drone after a few moments.")
	flick("h_lathe_leave", src)

	var/mob/living/silicon/robot/drone/new_drone = new /mob/living/silicon/robot/drone(GET_TURF(src))
	new_drone.transfer_personality(player)

	drone_ready = FALSE
	COOLDOWN_START(src, build_time, CONFIG_GET(/decl/configuration_entry/drone_build_time))
	update_icon()