//todo
/datum/artifact_effect/cellcharge
	effecttype = "cellcharge"
	effect_type = 3

/datum/artifact_effect/cellcharge/DoEffectTouch(mob/user)
	if(user)
		if(isrobot(user))
			var/mob/living/silicon/robot/R = user
			for(var/obj/item/cell/D in R.contents)
				D.charge = min(D.charge + rand() * 100 + 50, D.maxcharge)
				to_chat(R, SPAN_INFO("SYSTEM ALERT: Large energy boost detected!"))
			return TRUE

/datum/artifact_effect/cellcharge/DoEffectAura()
	if(holder)
		for(var/obj/machinery/power/apc/C in range(200, holder))
			for(var/obj/item/cell/B in C.contents)
				B.charge = min(B.charge + 25, B.maxcharge)
		for(var/obj/machinery/power/smes/S in range(effectrange, holder))
			S.charge = min(S.charge + 25, S.capacity)
		for(var/mob/living/silicon/robot/M in GLOBL.mob_list)
			for(var/obj/item/cell/D in M.contents)
				D.charge = min(D.charge + 25, D.maxcharge)
				to_chat(M, SPAN_INFO("SYSTEM ALERT: Energy boost detected!"))
		return TRUE

/datum/artifact_effect/cellcharge/DoEffectPulse()
	if(holder)
		for(var/obj/machinery/power/apc/C in range(200, holder))
			for(var/obj/item/cell/B in C.contents)
				B.charge = min(B.charge + rand() * 100, B.maxcharge)
		for(var/obj/machinery/power/smes/S in range(effectrange, holder))
			S.charge = min(S.charge + 250, S.capacity)
		for(var/mob/living/silicon/robot/M in GLOBL.mob_list)
			for(var/obj/item/cell/D in M.contents)
				D.charge = min(D.charge + rand() * 100, D.maxcharge)
				to_chat(M, SPAN_INFO("SYSTEM ALERT: Energy boost detected!"))
		return TRUE