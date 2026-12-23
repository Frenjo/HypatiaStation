/obj/item/gun/energy/pulse_rifle
	name = "pulse rifle"
	desc = "A heavy-duty, pulse-based energy weapon, preferred by front-line combat personnel."
	icon_state = "pulse"
	item_state = null	//so the human update icon uses the icon_state instead.

	force = 10

	fire_delay = 2.5 SECONDS

	cell_type = /obj/item/cell/super

	fire_modes = list(/decl/fire_mode/energy/destroy, /decl/fire_mode/energy/stun, /decl/fire_mode/energy/kill)

/obj/item/gun/energy/pulse_rifle/show_fire_mode(mob/living/user)
	to_chat(user, SPAN_WARNING("\The [src] is now set to [fire_mode.name]."))

/obj/item/gun/energy/pulse_rifle/isHandgun()
	return FALSE

/obj/item/gun/energy/pulse_rifle/cyborg
	use_robot_cell = TRUE

/obj/item/gun/energy/pulse_rifle/destroyer
	name = "pulse destroyer"
	desc = "A heavy-duty, pulse-based energy weapon."

	cell_type = /obj/item/cell/infinite

/obj/item/gun/energy/pulse_rifle/destroyer/attack_self(mob/living/user)
	to_chat(user, SPAN_WARNING("\The [src] has three settings, and they are all DESTROY."))

/obj/item/gun/energy/pulse_rifle/M1911
	name = "m1911-P"
	desc = "It's not the size of the gun, it's the size of the hole it puts through people."
	icon_state = "m1911-p"

	cell_type = /obj/item/cell/infinite

/obj/item/gun/energy/pulse_rifle/M1911/isHandgun()
	return TRUE