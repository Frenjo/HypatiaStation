// Asks our player which camera they want to look through.
/mob/living/silicon/ai/proc/choose_camera()
	var/list/obj/machinery/camera/sorted_cameras = list()
	for_no_type_check(var/obj/machinery/camera/camera, global.CTcameranet.cameras)
		if(length(camera.network & network))
			sorted_cameras.Add(camera)
	camera_sort(sorted_cameras)

	var/list/options = list()
	for_no_type_check(var/obj/machinery/camera/camera, sorted_cameras)
		options["[camera.c_tag][(camera.can_use() ? null : " (Deactivated)")]"] = camera

	var/choice = input(src, "Which camera do you want to look through?", "Show Camera List") as null | anything in options
	if(isnotnull(choice))
		switchCamera(options[choice])

// Returns everybody that we could follow by their name, sorted with people first.
/mob/living/silicon/ai/proc/trackable_mobs()
	RETURN_TYPE(/list)

	var/list/name_counts = list()
	var/list/people = list()
	var/list/others = list()
	for(var/mob/living/M in GLOBL.mob_list)
		// Easy checks first.
		// Don't detect mobs on CentCom. The wizard's den is on an admin level as well, so we only need this.
		var/turf/T = GET_TURF(M)
		if(isnull(T))
			continue
		if(isnotplayerlevel(T.z))
			continue
		if(M == src)
			continue
		if(M.invisibility)//cloaked
			continue
		if(iscarbon(M))
			var/mob/living/carbon/C = M
			if(C.digitalcamo)
				continue

		// Human check
		var/human = M.is_person()
		if(human)
			var/mob/living/carbon/human/H = M
			//Cameras can't track people wearing an agent card or a ninja hood.
			if(istype(H.id_store?.get_id(), /obj/item/card/id/syndicate))
				continue
			if(istype(H.head, /obj/item/clothing/head/helmet/space/ninja))
				continue

		 // Now, are they viewable by a camera? (This is last because it's the most intensive check)
		if(!near_camera(M))
			continue

		var/name = M.name
		if(name in name_counts)
			name_counts[name]++
			name = "[name] ([name_counts[name]])"
		else
			name_counts[name] = 1
		if(human)
			people[name] = M
		else
			others[name] = M

	. = list()
	for(var/name in sortList(people) + sortList(others)) // Sorting only keeps the names.
		.[name] = people[name] || others[name]

// Asks our player who they want to follow.
/mob/living/silicon/ai/proc/choose_tracked_mob()
	var/list/targets = trackable_mobs()
	if(!length(targets))
		to_chat(src, SPAN_WARNING("There's nobody in view of any cameras."))
		return

	var/choice = input(src, "Who do you want to track?", "Track With Camera") as null | anything in targets
	if(isnotnull(choice))
		ai_actual_track(targets[choice])

/mob/living/silicon/ai/proc/ai_actual_track(mob/living/target)
	if(!istype(target))
		return
	var/mob/living/silicon/ai/U = usr

	U.cameraFollow = target
	//U << text("Now tracking [] on camera.", target.name)
	//if (U.machine == null)
	//	U.machine = U
	to_chat(U, SPAN_INFO("Now tracking [target.name] on camera."))

	spawn(0)
		while(U.cameraFollow == target)
			if(U.cameraFollow == null)
				return
			if(ishuman(target))
				var/mob/living/carbon/human/H = target
				if(istype(H.id_store?.get_id(), /obj/item/card/id/syndicate))
					to_chat(U, SPAN_WARNING("Follow camera mode terminated."))
					U.cameraFollow = null
					return
				if(istype(H.head, /obj/item/clothing/head/helmet/space/ninja))
					to_chat(U, SPAN_WARNING("Follow camera mode terminated."))
					U.cameraFollow = null
					return
				if(H.digitalcamo)
					to_chat(U, SPAN_WARNING("Follow camera mode terminated."))
					U.cameraFollow = null
					return

			if(istype(target.loc,/obj/effect/dummy))
				to_chat(U, SPAN_INFO("Follow camera mode ended."))
				U.cameraFollow = null
				return

			if(!near_camera(target))
				to_chat(U, SPAN_WARNING("Target is not near any active cameras."))
				sleep(100)
				continue

			if(U.eyeobj)
				U.eyeobj.setLoc(GET_TURF(target))
			else
				view_core()
				return
			sleep(10)

/proc/near_camera(mob/living/M)
	if(!isturf(M.loc))
		return FALSE
	if(isrobot(M))
		var/mob/living/silicon/robot/R = M
		if(!(R.camera && R.camera.can_use()) && !global.CTcameranet.is_on_viewable_turf(M))
			return FALSE
	else if(!global.CTcameranet.is_on_viewable_turf(M))
		return FALSE
	return TRUE

/obj/machinery/camera/attack_ai(mob/living/silicon/ai/user)
	if(!istype(user))
		return
	if(!can_use())
		return
	user.eyeobj.setLoc(GET_TURF(src))


/mob/living/silicon/ai/attack_ai(mob/user)
	if(user == src)
		choose_camera()

/proc/camera_sort(list/L)
	var/obj/machinery/camera/a
	var/obj/machinery/camera/b

	for(var/i = length(L), i > 0, i--)
		for(var/j in 1 to (i - 1))
			a = L[j]
			b = L[j + 1]
			if(a.c_tag_order != b.c_tag_order)
				if(a.c_tag_order > b.c_tag_order)
					L.Swap(j, j + 1)
			else
				if(sorttext(a.c_tag, b.c_tag) < 0)
					L.Swap(j, j + 1)
	return L
