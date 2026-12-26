/obj/machinery/power/apc/proc/get_malf_status(mob/user)
	if(user.mind?.has_special_role(/decl/special_role/malf_ai) && isAI(user))
		var/mob/living/silicon/ai/ai = user
		if(malfai == (ai.parent || ai))
			if(src.occupant == user)
				return 3 // 3 = User is shunted in this APC
			else if(istype(user.loc, /obj/machinery/power/apc))
				return 4 // 4 = User is shunted in another APC
			else
				return 2 // 2 = APC hacked by user, and user is in its core.
		else
			return 1 // 1 = APC not hacked.
	else
		return 0 // 0 = User is not a Malf AI

// Updates whether this APC counts towards the malfunctioning AI's takeover.
/obj/machinery/power/apc/proc/update_hacked_status()
	var/decl/special_role/malf_ai/malf_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	if(isnotnull(malfai) && operating && !(stat & BROKEN) && isstationlevel(z))
		malf_role.hacked_apcs |= src
	else
		malf_role.hacked_apcs.Remove(src)

/obj/machinery/power/apc/proc/malfoccupy(mob/living/silicon/ai/malf)
	if(!istype(malf))
		return
	if(istype(malf.loc, /obj/machinery/power/apc)) // Already in an APC
		to_chat(malf, SPAN_WARNING("You must evacuate your current apc first."))
		return
	if(isnotstationlevel(src.z))
		return
	src.occupant = new /mob/living/silicon/ai(src, malf.laws, null, 1)
	src.occupant.adjustOxyLoss(malf.getOxyLoss())
	if(!findtext(src.occupant.name,"APC Copy"))
		src.occupant.name = "[malf.name] APC Copy"
	if(malf.parent)
		src.occupant.parent = malf.parent
	else
		src.occupant.parent = malf
	malf.mind.transfer_to(src.occupant)
	src.occupant.eyeobj.name = "[src.occupant.name] (AI Eye)"
	if(malf.parent)
		qdel(malf)
	src.occupant.verbs += /mob/living/silicon/ai/proc/corereturn
	src.occupant.verbs += /mob/living/silicon/ai/proc/system_override
	src.occupant.cancel_camera()

/obj/machinery/power/apc/proc/malfvacate(forced)
	if(!src.occupant)
		return
	if(src.occupant.parent && src.occupant.parent.stat != DEAD)
		src.occupant.mind.transfer_to(src.occupant.parent)
		src.occupant.parent.adjustOxyLoss(src.occupant.getOxyLoss())
		src.occupant.parent.cancel_camera()
		qdel(src.occupant)
		if(IS_SEC_LEVEL(/decl/security_level/delta))
			var/decl/special_role/malf_ai/malf_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
			for(var/obj/item/pinpointer/point in GLOBL.movable_atom_list)
				for(var/datum/mind/AI_mind in get_antagonists(/decl/special_role/malf_ai))
					var/mob/living/silicon/ai/A = malf_role.get_ai_body(AI_mind)
					if(isnotnull(A) && A.stat != DEAD)
						point.thing_to_find = A //The pinpointer tracks the AI back into its core.
	else
		to_chat(src.occupant, SPAN_WARNING("Primary core damaged, unable to return core processes."))
		if(forced)
			occupant.forceMove(loc)
			src.occupant.death()
			src.occupant.gib()
			var/obj/item/disk/nuclear/disk = locate()
			for(var/obj/item/pinpointer/point in GLOBL.movable_atom_list)
				point.thing_to_find = disk //the pinpointer will go back to pointing at the nuke disc.