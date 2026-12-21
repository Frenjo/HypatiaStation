/////SINGULARITY SPAWNER
/obj/machinery/singularity_generator
	name = "gravitational singularity generator"
	desc = "An Odd Device which produces a Gravitational Singularity when set up."
	icon = 'icons/obj/singularity.dmi'
	icon_state = "TheSingGen"
	anchored = FALSE
	density = TRUE

	power_state = USE_POWER_OFF

	var/energy = 0

/obj/machinery/singularity_generator/process()
	var/turf/T = GET_TURF(src)
	if(src.energy >= 200)
		new /obj/singularity/(T, 50)
		if(src)
			qdel(src)

/obj/machinery/singularity_generator/attack_tool(obj/item/tool, mob/user)
	if(iswrench(tool))
		var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(wrench.do_job(
			tool, user, src,
			message = SPAN_NOTICE("You [anchored ? "unsecure" : "secure"] \the [src] [anchored ? "from" : "to"] the floor."),
			others_message = SPAN_NOTICE("[user] [anchored ? "unsecures" : "secures"] \the [src] [anchored ? "from" : "to"] the floor."),
			heard_message = SPAN_INFO("You hear a ratchet."),
			volume = 75
		))
			anchored = !anchored
		return TRUE

	return ..()