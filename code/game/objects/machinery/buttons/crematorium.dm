// Burns whatever's inside of a crematorium.
/obj/machinery/button/crematorium
	name = "crematorium igniter"
	desc = "Burn baby burn!"
	icon = 'icons/obj/power.dmi'
	icon_state = "crema_switch"
	req_access = list(ACCESS_CREMATORIUM)

	id = 1
	active_icon_state = "crema_switch"
	press_time = 0

/obj/machinery/button/crematorium/press(mob/user)
	for(var/obj/structure/body_container/crematorium/crematorium in GLOBL.movable_atom_list)
		if(crematorium.id == id && !crematorium.cremating)
			crematorium.cremate(user)