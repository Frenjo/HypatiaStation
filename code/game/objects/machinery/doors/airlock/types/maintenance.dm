/obj/machinery/door/airlock/maintenance
	name = "Maintenance Access" // I debated standardising these as "Maintenance Airlock" like the others but decided against it.
	icon = 'icons/obj/doors/station/door_base.dmi'
	door_colour = "#777777"
	stripe_colour = "#c0a940"
	stripe_base = "stripe_light"
	assembly_type = /obj/structure/door_assembly/door_assembly_mai

/obj/machinery/door/airlock/maintenance/New()
	. = ..()
	GLOBL.maintenance_airlocks_list.Add(src)

/obj/machinery/door/airlock/maintenance/Destroy()
	GLOBL.maintenance_airlocks_list.Remove(src)
	return ..()

// Maintenance doors flash yellow if we have emergency maintenance access. -Frenjo
/obj/machinery/door/airlock/maintenance/has_emergency_access()
	return GLOBL.maint_all_access && isstationlevel(z)

/obj/machinery/door/airlock/maintenance/allowed(mob/M)
	if(GLOBL.maint_all_access && isstationlevel(M.z))
		return TRUE
	return ..(M)