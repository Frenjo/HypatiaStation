/obj/item/mecha_equipment/shield_droid
	name = "exosuit shield droid"
	icon_state = "shield_droid"

	equip_cooldown = 1 SECOND
	energy_drain = 50
	selectable = FALSE
	toggleable = TRUE

	allow_duplicates = FALSE

	var/obj/item/shield_projector/shield = null
	var/shield_type
	var/icon/drone_overlay

/obj/item/mecha_equipment/shield_droid/initialise()
	. = ..()
	shield = new shield_type(src)
	shield.shield_regen_delay = equip_cooldown
	shield.my_tool = src

/obj/item/mecha_equipment/shield_droid/critfail()
	. = ..()
	shield.adjust_health(-200)

/obj/item/mecha_equipment/shield_droid/Destroy()
	chassis?.remove_overlay(drone_overlay)
	QDEL_NULL(shield)
	return ..()

/obj/item/mecha_equipment/shield_droid/attach(obj/mecha/M)
	. = ..()
	if(isnotnull(chassis))
		shield.shield_health = shield.shield_health / 2
		shield.forceMove(chassis)

		drone_overlay = new /icon(icon, icon_state = "shield_droid_idle")
		M.add_overlay(drone_overlay)

/obj/item/mecha_equipment/shield_droid/detach()
	chassis.remove_overlay(drone_overlay)
	. = ..()
	shield.destroy_shields()
	shield.shield_health = shield.max_shield_health
	shield.forceMove(src)

/obj/item/mecha_equipment/shield_droid/handle_movement_action()
	if(isnotnull(chassis))
		shield.update_shield_positions()

// Called whenever our shield processes, even if it's turned off.
/obj/item/mecha_equipment/shield_droid/proc/on_shield_process()
	if(isnotnull(chassis) && shield.loc != src && shield.loc != chassis)
		shield.forceMove(src)
	if(!shield.active)
		set_ready_state(1)
		return

	set_ready_state(0)
	if(chassis?.has_charge(2000)) // Stops at 2000 charge.
		chassis.use_power(energy_drain)
	else
		shield.destroy_shields()
		set_ready_state(1)
		log_message("Power lost.")

// Called whenever our shield is damaged or recharges.
/obj/item/mecha_equipment/shield_droid/proc/on_shield_adjusted()
	chassis?.use_power(energy_drain)
	if(!shield.active && shield.shield_health < shield.shield_regen_amount)
		log_message("Shield overloaded.")
		chassis?.use_power(energy_drain * 4)

/obj/item/mecha_equipment/shield_droid/is_active()
	return shield.active

/obj/item/mecha_equipment/shield_droid/get_button_icon_state()
	return is_active() ? "shield_droid_idle" : "shield_droid"

/obj/item/mecha_equipment/shield_droid/toggle_active()
	if(isnull(chassis))
		return
	shield.attack_self(chassis.occupant)
	if(shield.active)
		set_ready_state(0)
		log_message("Activated.")
	else
		set_ready_state(1)
		log_message("Deactivated.")

// Linear
/obj/item/mecha_equipment/shield_droid/linear
	name = "exosuit linear shield droid"
	desc = "An automated shield droid that forms a rectangular, unidirectionally projectile-blocking wall in front of an exosuit."

	matter_amounts = /datum/design/mechfab/equipment/general/linear_shield_droid::materials
	origin_tech = /datum/design/mechfab/equipment/general/linear_shield_droid::req_tech

	shield_type = /obj/item/shield_projector/line/exosuit

// Omnidirectional
/obj/item/mecha_equipment/shield_droid/omnidirectional
	name = "exosuit omnidirectional shield droid"
	desc = "An automated shield droid that forms a rectangular, unidirectionally projectile-blocking wall around an exosuit."

	matter_amounts = /datum/design/mechfab/equipment/general/omnidirectional_shield_droid::materials
	origin_tech = /datum/design/mechfab/equipment/general/omnidirectional_shield_droid::req_tech

	shield_type = /obj/item/shield_projector/rectangle/weak/exosuit