/*
 * Coordinator Hivebots
 *
 * While somebody's using one, friendly silicons and people with robotic hands around it work faster at mining, building,
 * unpacking kits and tool jobs.
 */
#define COORDINATOR_RANGE 7
#define COORDINATOR_WORK_TIME 0.75 // How much of the usual time a job takes.
#define COORDINATOR_CHARGE 50 // How much charge helping with a job takes from the coordinator's cell.
#define COORDINATOR_CHEVRON_INTERVAL (0.7 SECONDS)

/mob/living/start_work(time)
	. = ..()
	if(!has_robotic_hands())
		return
	var/turf/turf = GET_TURF(src)
	// Coordinators only exist in hives that have woken up, which is far fewer things to check than everything nearby.
	for_no_type_check(var/datum/hivebot_hive/hivebot_hive, GLOBL.awakened_hivebot_hives)
		for_no_type_check(var/mob/living/silicon/robot/hivebot/coordinator, hivebot_hive.hivebots)
			var/turf/coordinator_turf = GET_TURF(coordinator)
			if(coordinator_turf?.z == turf?.z && get_dist(coordinator_turf, turf) <= COORDINATOR_RANGE && coordinator.can_coordinate(src))
				coordinator.coordinate(src, . * COORDINATOR_WORK_TIME)
				return . * COORDINATOR_WORK_TIME

// Returns TRUE if coordinators can help us, as the hands that we're working with are robotic.
/mob/living/proc/has_robotic_hands()
	return FALSE

/mob/living/silicon/robot/has_robotic_hands()
	return TRUE

// Robotic species have robotic limbs too, so this covers them.
/mob/living/carbon/human/has_robotic_hands()
	var/obj/item/organ/external/active_hand = get_active_hand_organ()
	var/obj/item/organ/external/active_arm = get_organ(hand ? "l_arm" : "r_arm")
	return (active_hand?.status & ORGAN_ROBOT) || (active_arm?.status & ORGAN_ROBOT)

// Returns TRUE if we can help them work faster.
/mob/living/silicon/robot/hivebot/proc/can_coordinate(mob/living/worker)
	if(worker == src || !istype(model, /obj/item/robot_model/hivebot/coordinator) || isnull(hivebot_hive) || stat != CONSCIOUS || !has_power || is_empty_shell())
		return FALSE
	var/datum/hivebot_hive/worker_hive = worker.get_hivebot_hive()
	if(isnotnull(worker_hive))
		return worker_hive == hivebot_hive
	if(hivebot_hive.is_hostile) // A hostile hive only helps its own hivebots.
		return FALSE
	if(isrobot(worker))
		var/mob/living/silicon/robot/robby = worker
		return !robby.emagged
	return TRUE

// Helps them with a job that'll take this long, with chevrons rising from them until it's done or they move.
/mob/living/silicon/robot/hivebot/proc/coordinate(mob/living/worker, time)
	set waitfor = FALSE

	cell?.use(COORDINATOR_CHARGE)
	var/turf/turf = GET_TURF(worker)
	for(var/elapsed = 0; elapsed < time; elapsed += COORDINATOR_CHEVRON_INTERVAL)
		if(GC_DESTROYED(worker) || GET_TURF(worker) != turf)
			return
		new /obj/effect/hivebot_chevron(turf)
		sleep(COORDINATOR_CHEVRON_INTERVAL)

/obj/effect/hivebot_chevron
	name = "chevron"
	icon = 'icons/mob/silicon/hivebot.dmi'
	icon_state = "coordination"
	layer = FLY_LAYER
	mouse_opacity = FALSE
	anchored = TRUE

/obj/effect/hivebot_chevron/New()
	. = ..()
	pixel_x = rand(-12, 12)
	pixel_y = rand(-9, 0)
	QDEL_IN(src, 1.4 SECONDS) // As long as its animation.

#undef COORDINATOR_CHEVRON_INTERVAL
#undef COORDINATOR_CHARGE
#undef COORDINATOR_WORK_TIME
#undef COORDINATOR_RANGE