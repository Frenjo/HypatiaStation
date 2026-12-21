/obj/item/assembly/shock_kit
	name = "electrohelmet assembly"
	desc = "This appears to be made from both an electropack and a helmet."
	icon_state = "shock_kit"
	var/obj/item/clothing/head/helmet/part1 = null
	var/obj/item/radio/electropack/part2 = null
	var/status = 0
	w_class = WEIGHT_CLASS_HUGE
	obj_flags = OBJ_FLAG_CONDUCT

/obj/item/assembly/shock_kit/Destroy()
	QDEL_NULL(part1)
	QDEL_NULL(part2)
	return ..()

/obj/item/assembly/shock_kit/attack_tool(obj/item/tool, mob/user)
	if(iswrench(tool) && !status)
		var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(wrench.do_job(tool, user, src))
			var/turf/T = GET_TURF(src)
			part1?.forceMove(T)
			part2?.forceMove(T)
			part1?.master = null
			part2?.master = null
			part1 = null
			part2 = null
			qdel(src)
		return TRUE

	if(isscrewdriver(tool))
		var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(screwdriver.do_job(tool, user, src, message = SPAN_NOTICE("[src] is now [status ? "unsecured" : "secured"]!")))
			status = !status
			add_fingerprint(user)
		return TRUE

	return ..()

/obj/item/assembly/shock_kit/attack_self(mob/user)
	part1.attack_self(user, status)
	part2.attack_self(user, status)
	add_fingerprint(user)
	return

/obj/item/assembly/shock_kit/receive_signal()
	if(!..())
		return
	if(istype(loc, /obj/structure/stool/bed/chair/e_chair))
		var/obj/structure/stool/bed/chair/e_chair/C = loc
		C.shock()