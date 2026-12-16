// Marauder
/obj/mecha/combat/marauder
	name = "\improper Marauder"
	desc = "Heavy-duty, combat exosuit, developed after the Durand model. Rarely found among civilian populations."
	icon_state = "marauder"
	infra_luminosity = 3

	force = 45

	health = 500
	move_delay = 0.5 SECONDS
	max_temperature = 60000
	deflect_chance = 25
	damage_resistance = alist(brute = 50, fire = 30, bullet = 55, laser = 40, energy = 30, bomb = 30)
	internal_damage_threshold = 25

	operation_req_access = list(ACCESS_CENT_SPECOPS)
	add_req_access = FALSE

	max_equip = 5
	mecha_type = MECHA_TYPE_MARAUDER

	wreckage = /obj/structure/mecha_wreckage/marauder

	zoom_capable = TRUE

	var/thrusters = 0
	var/smoke = 5
	COOLDOWN_DECLARE(smoke_cooldown)
	var/datum/effect/system/smoke_spread/smoke_system

/obj/mecha/combat/marauder/initialise()
	. = ..()
	smoke_system = new /datum/effect/system/smoke_spread(src)
	smoke_system.set_up(3, 0, src)
	smoke_system.attach(src)

/obj/mecha/combat/marauder/Destroy()
	QDEL_NULL(smoke_system)
	return ..()

/obj/mecha/combat/marauder/proc/toggle_thrusters()
	if(get_charge() > 0)
		thrusters = !thrusters
		balloon_alert(occupant, "[thrusters ? "en" : "dis"]abled thrusters")
		send_byjax(occupant, "exosuit.browser", "thrusters_command", "[thrusters ? "Dis" : "En"]able Thrusters")
		log_message("Toggled thrusters.")
		update_actions()

/obj/mecha/combat/marauder/proc/smoke()
	if(!COOLDOWN_FINISHED(src, smoke_cooldown))
		return
	if(smoke <= 0)
		return

	smoke_system.start()
	smoke--
	COOLDOWN_START(src, smoke_cooldown, 10 SECONDS)
	update_actions()

/obj/mecha/combat/marauder/get_action_types()
	. = ..()
	. += /datum/action/mecha/thrusters
	. += /datum/action/mecha/smoke

/datum/action/mecha/thrusters
	name = "Toggle Thrusters"
	toggle_icon_state = "thrusters"

/datum/action/mecha/thrusters/is_active()
	var/obj/mecha/combat/marauder/mech = target
	return mech.thrusters

/datum/action/mecha/thrusters/trigger()
	. = ..()
	if(!.)
		return
	var/obj/mecha/combat/marauder/mech = target
	mech.toggle_thrusters()

/datum/action/mecha/smoke
	name = "Smoke"
	button_icon_state = "smoke"

/datum/action/mecha/smoke/is_available()
	var/obj/mecha/combat/marauder/mech = target
	return ..() && mech.smoke > 0 && COOLDOWN_FINISHED(mech, smoke_cooldown)

/datum/action/mecha/smoke/trigger()
	. = ..()
	if(!.)
		return
	var/obj/mecha/combat/marauder/mech = target
	mech.smoke()

/obj/mecha/combat/marauder/get_stats_part()
	. = ..()
	. += {"<b>Thrusters:</b> [thrusters ? "enabled" : "disabled"]
		<br>
		<b>Smoke:</b> [smoke]
	"}

/obj/mecha/combat/marauder/get_commands()
	. = {"<div class='wr'>
		<div class='header'>Special</div>
		<div class='links'>
		<a href='byond://?src=\ref[src];thrusters=1'><span id="thrusters_command">[thrusters ? "Dis" : "En"]able Thrusters</span></a><br>
		<a href='byond://?src=\ref[src];zoom=1'><span id="zoom_command">[zoom_mode ? "Dis" : "En"]able Zoom Mode</span></a><br>
		<a href='byond://?src=\ref[src];smoke=1'>Smoke</a>
		</div>
		</div>
	"}
	. += ..()

/obj/mecha/combat/marauder/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(topic.has("thrusters"))
		toggle_thrusters()
	else if(topic.has("smoke"))
		smoke()

/obj/mecha/combat/marauder/add_cell(obj/item/cell/C = null)
	if(isnotnull(C))
		C.forceMove(src)
		cell = C
		return
	cell = new /obj/item/cell/hyper(src)

// Equipped variant
/obj/mecha/combat/marauder/equipped
	starts_with = list(
		/obj/item/mecha_equipment/weapon/energy/pulse, /obj/item/mecha_equipment/weapon/ballistic/launcher/missile_rack,
		/obj/item/mecha_equipment/tesla_energy_relay, /obj/item/mecha_equipment/ranged_armour_booster,
		/obj/item/mecha_equipment/emp_insulation/hardened
	)

// Mauler
/obj/mecha/combat/marauder/mauler
	name = "\improper Mauler"
	desc = "Heavy-duty, combat exosuit, developed off of the existing Marauder model."
	icon_state = "mauler"

	activation_sound = 'sound/mecha/voice/nominalsyndi.ogg'
	activation_sound_volume = 90

	operation_req_access = list(ACCESS_SYNDICATE)

	wreckage = /obj/structure/mecha_wreckage/mauler

	zoom_sound = 'sound/mecha/voice/image_enhsyndi.ogg'
	zoom_sound_volume = 90.5

// Equipped variant
/obj/mecha/combat/marauder/mauler/equipped
	starts_with = list(
		/obj/item/mecha_equipment/weapon/energy/pulse, /obj/item/mecha_equipment/weapon/ballistic/launcher/missile_rack,
		/obj/item/mecha_equipment/tesla_energy_relay, /obj/item/mecha_equipment/ranged_armour_booster,
		/obj/item/mecha_equipment/emp_insulation/hardened
	)

// Seraph
/obj/mecha/combat/marauder/seraph
	name = "\improper Seraph"
	desc = "Heavy-duty, command-type exosuit. This is a custom model, utilized only by high-ranking military personnel."
	icon_state = "seraph"

	force = 55

	move_delay = 0.3 SECONDS
	health = 550
	internal_damage_threshold = 20

	operation_req_access = list(ACCESS_CENT_CREED)

	max_equip = 6

	wreckage = /obj/structure/mecha_wreckage/seraph

// Equipped variant
/obj/mecha/combat/marauder/seraph/equipped
	starts_with = list(
		/obj/item/mecha_equipment/weapon/ballistic/scattershot, /obj/item/mecha_equipment/weapon/ballistic/launcher/missile_rack,
		/obj/item/mecha_equipment/teleporter, /obj/item/mecha_equipment/tesla_energy_relay, /obj/item/mecha_equipment/ranged_armour_booster,
		/obj/item/mecha_equipment/emp_insulation/hardened
	)

// Fiend
/obj/mecha/combat/marauder/seraph/fiend
	name = "\improper Fiend"
	desc = "Heavy-duty, command-type exosuit, developed off of the existing Seraph model."
	icon_state = "fiend"

	activation_sound = 'sound/mecha/voice/nominalsyndi.ogg'
	activation_sound_volume = 90

	operation_req_access = list(ACCESS_SYNDICATE)

	wreckage = /obj/structure/mecha_wreckage/fiend

	zoom_sound = 'sound/mecha/voice/image_enhsyndi.ogg'
	zoom_sound_volume = 90.5

// Equipped variant
/obj/mecha/combat/marauder/seraph/fiend/equipped
	starts_with = list(
		/obj/item/mecha_equipment/weapon/ballistic/scattershot, /obj/item/mecha_equipment/weapon/ballistic/launcher/missile_rack,
		/obj/item/mecha_equipment/teleporter, /obj/item/mecha_equipment/tesla_energy_relay, /obj/item/mecha_equipment/ranged_armour_booster,
		/obj/item/mecha_equipment/emp_insulation/hardened
	)