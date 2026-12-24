/*
 * Slag Sprayer
 *
 * What ember hivebots are armed with. It works like a shotgun, and blasts out a spread of glowing slag all at once.
 * This sets people alight, but there's never enough of it to burn them badly.
 */
#define SLAG_MAX_FIRE_STACKS 2 // Any more than this is hot enough to hurt people while they burn.

/obj/projectile/hivebotbullet/slag
	name = "slag"
	icon = 'icons/effects/effects.dmi'
	icon_state = "explosion_particle"

	damage = 1
	damage_type = BURN
	range = 4

// They're all fired from the same place at once, so they'd knock each other out of the air otherwise.
/obj/projectile/hivebotbullet/slag/CanPass(atom/movable/mover, turf/target, height = 0, air_group = 0)
	return istype(mover, /obj/projectile/hivebotbullet/slag) || ..()

// Only humans put themselves out again, so nobody else can be set alight.
/obj/projectile/hivebotbullet/slag/on_hit(atom/target, blocked = 0)
	. = ..()
	if(!. || !ishuman(target))
		return
	var/mob/living/carbon/human/victim = target
	if(victim.fire_stacks < SLAG_MAX_FIRE_STACKS)
		victim.adjust_fire_stacks(min(1, SLAG_MAX_FIRE_STACKS - victim.fire_stacks))
	victim.IgniteMob()

/obj/item/gun/energy/hivebot/slag
	name = "slag sprayer"
	desc = "A pair of short barrels that are fed by a hivebot's furnace. It blasts out a spread of hot slag, which doesn't go very far."
	icon_state = "slag_sprayer"
	fire_sound_text = "blast"

	fire_modes = list(/decl/fire_mode/energy/hivebot/slag)

/obj/item/gun/energy/hivebot/slag/special_check(mob/living/user)
	var/mob/living/silicon/robot/hivebot/hivebot = user
	if(istype(hivebot) && hivebot.get_ember_model()?.is_furnace_out())
		to_chat(user, SPAN_WARNING("Your furnace is out."))
		return FALSE
	return ..()

// Every bit of slag is fired at the same time, so there's only one bang.
/obj/item/gun/energy/hivebot/slag/handle_post_fire(atom/target, mob/user, point_blank = FALSE, reflex = FALSE, show_message = TRUE)
	if(show_message)
		return ..()

/decl/fire_mode/energy/hivebot/slag
	name = "slag"
	projectile_type = /obj/projectile/hivebotbullet/slag

	burst = 8
	burst_delay = 0
	shot_spread = 22
	fire_delay = 3 SECONDS

/*
 * The summoned one's version, which works in the same way.
 */
/datum/component/ranged_attacker/hivebot/slag/initialise(burst_shots, spread)
	. = ..()
	ammo_type = /obj/projectile/hivebotbullet/slag
	fire_sound = null // This only plays once, instead of for every shot.

/datum/component/ranged_attacker/hivebot/slag/perform_attack(atom/target)
	set waitfor = FALSE

	var/mob/living/parent = parent_datum
	playsound(parent, 'sound/weapons/gun/gunshot.ogg', 100, 1)
	parent.set_light(4, 2, HIVEBOT_GUNFIRE_COLOUR)
	var/turf/target_turf = GET_TURF(target)
	for(var/i in 1 to burst_shots)
		fire_shot(target_turf)
	sleep(HIVEBOT_BLAST_LIGHT_TIME)
	if(!GC_DESTROYED(src))
		parent.set_light(0)

#undef SLAG_MAX_FIRE_STACKS