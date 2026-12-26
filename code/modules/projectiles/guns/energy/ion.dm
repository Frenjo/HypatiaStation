/obj/item/gun/energy/ion
	name = "ion rifle"
	desc = "A man portable anti-armour weapon designed to disable mechanical threats."
	icon_state = "ionrifle"

	w_class = WEIGHT_CLASS_BULKY
	slot_flags = SLOT_BACK
	matter_amounts = /datum/design/weapon/ion_rifle::materials
	origin_tech = alist(/decl/tech/magnets = 4, /decl/tech/combat = 2)

	fire_modes = list(/decl/fire_mode/energy/ion)

/obj/item/gun/energy/ion/emp_act(severity)
	if(severity <= 2)
		. = ..()