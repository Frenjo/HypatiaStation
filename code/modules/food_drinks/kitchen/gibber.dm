/obj/machinery/gibber
	name = "gibber"
	desc = "The name isn't descriptive enough?"
	icon = 'icons/obj/kitchen.dmi'
	icon_state = "grinder"
	density = TRUE
	anchored = TRUE

	machinery_flags = MACHINERY_FLAG_HAS_PANEL | MACHINERY_FLAG_CAN_DISMANTLE
	board_path = /obj/item/circuitboard/gibber

	power_usage = alist(
		USE_POWER_IDLE = 2,
		USE_POWER_ACTIVE = 500
	)

	var/operating = 0 //Is it on?
	var/dirty = 0 // Does it need cleaning?
	var/gibtime = 40 // Time from starting until meat appears
	var/mob/living/occupant // Mob who has been put inside

/obj/machinery/gibber/New()
	..()
	add_overlay("grjam")

/obj/machinery/gibber/can_dismantle(mob/user)
	if(operating)
		FEEDBACK_WAIT_TO_FINISH(user)
		return FALSE
	if(isnotnull(occupant))
		FEEDBACK_EMPTY_FIRST(user)
		return FALSE
	return ..()

/obj/machinery/gibber/update_icon()
	cut_overlays()
	if (dirty)
		add_overlay("grbloody")
	if(stat & (NOPOWER|BROKEN))
		return
	if (!occupant)
		add_overlay("grjam")
	else if (operating)
		add_overlay("gruse")
	else
		add_overlay("gridle")

/obj/machinery/gibber/relaymove(mob/user)
	src.go_out()
	return

/obj/machinery/gibber/attack_hand(mob/user)
	if(stat & (NOPOWER|BROKEN))
		return
	if(operating)
		to_chat(user, SPAN_WARNING("It's locked and running."))
		return
	else
		src.startgibbing(user)

/obj/machinery/gibber/attack_grab(obj/item/grab/grab, mob/user, mob/grabbed)
	if(isnotnull(occupant))
		to_chat(user, SPAN_WARNING("The gibber is full, empty it first!"))
		return TRUE

	if(!iscarbon(grabbed) && !issimple(grabbed))
		to_chat(user, SPAN_WARNING("This item is not suitable for the gibber!"))
		return TRUE

	if(grab.state < GRAB_AGGRESSIVE)
		to_chat(user, SPAN_WARNING("You need a better grip to do that!"))
		return TRUE

	if(grabbed.abiotic(TRUE))
		to_chat(user, SPAN_WARNING("Subject may not have abiotic items on."))
		return TRUE

	user.visible_message(SPAN_WARNING("[user] starts to put [grabbed] into the gibber!"))
	add_fingerprint(user)
	if(do_after(user, 3 SECONDS) && !GC_DESTROYED(grab) && grab.affecting == grabbed && isnull(occupant))
		user.visible_message(SPAN_WARNING("[user] stuffs [grabbed] into the gibber!"))
		grabbed.client?.set_eye(src, EYE_PERSPECTIVE)
		grabbed.forceMove(src)
		occupant = grabbed
		qdel(grab)
		update_icon()
	return TRUE

/obj/machinery/gibber/attack_by(obj/item/I, mob/user)
	if(isnotnull(occupant))
		to_chat(user, SPAN_WARNING("The gibber is full, empty it first!"))
	else
		to_chat(user, SPAN_WARNING("This item is not suitable for the gibber!"))
	return ..()

/obj/machinery/gibber/verb/eject()
	set category = null
	set name = "Empty Gibber"
	set src in oview(1)

	if(usr.stat != 0)
		return
	src.go_out()
	add_fingerprint(usr)
	return

/obj/machinery/gibber/proc/go_out()
	if (!src.occupant)
		return
	for(var/obj/O in src)
		O.forceMove(loc)
	occupant.client?.set_eye(occupant, MOB_PERSPECTIVE)
	occupant.forceMove(loc)
	src.occupant = null
	update_icon()
	return


/obj/machinery/gibber/proc/startgibbing(mob/user)
	if(src.operating)
		return
	if(!src.occupant)
		visible_message("\red You hear a loud metallic grinding sound.")
		return
	use_power(1000)
	visible_message("\red You hear a loud squelchy grinding sound.")
	src.operating = 1
	update_icon()

	var/totalslabs = 3
	var/obj/item/reagent_holder/food/snacks/meat/slab/allmeat[totalslabs]

	if(occupant.is_person())
		var/mob/living/carbon/human/H = src.occupant
		var/sourcename = H.real_name
		var/sourcejob = H.job
		var/sourcenutriment = H.nutrition / 15
		var/sourcetotalreagents = H.reagents.total_volume

		for(var/i in 1 to totalslabs)
			var/obj/item/reagent_holder/food/snacks/meat/slab/human/newmeat = new
			newmeat.name = sourcename + newmeat.name
			newmeat.subjectname = sourcename
			newmeat.subjectjob = sourcejob
			newmeat.reagents.add_reagent(/datum/reagent/nutriment, sourcenutriment / totalslabs) // Thehehe. Fat guys go first
			H.reagents.trans_to(newmeat, round (sourcetotalreagents / totalslabs, 1)) // Transfer all the reagents from the
			allmeat[i] = newmeat

		H.attack_log += "\[[time_stamp()]\] Was gibbed by <b>[user]/[user.ckey]</b>" //One shall not simply gib a mob unnoticed!
		user.attack_log += "\[[time_stamp()]\] Gibbed <b>[H]/[H.ckey]</b>"
		msg_admin_attack("[user.name] ([user.ckey]) gibbed [H] ([H.ckey]) (<A href='byond://?_src_=holder;adminplayerobservecoodjump=1;X=[user.x];Y=[user.y];Z=[user.z]'>JMP</a>)")

		H.death(1)
		H.ghostize()

	else if(iscarbon(occupant) || issimple(occupant))
		// I don't think /simple_animal actually did anything with their nutrition so it would just always be 400.
		var/nutrition = iscarbon(occupant) ? astype(occupant, /mob/living/carbon).nutrition : 400
		var/sourcename = occupant.name
		var/sourcenutriment = nutrition / 15
		var/sourcetotalreagents = 0

		if(occupant.is_lesser_form() || isalien(occupant)) // why are you gibbing aliens? oh well
			totalslabs = 3
			sourcetotalreagents = occupant.reagents.total_volume
		else if(istype(occupant, /mob/living/simple/cow) || isbear(occupant))
			totalslabs = 2
		else
			totalslabs = 1
			sourcenutriment = nutrition / 30 // small animals don't have as much nutrition

		for(var/i in 1 to totalslabs)
			var/obj/item/reagent_holder/food/snacks/meat/slab/newmeat = new /obj/item/reagent_holder/food/snacks/meat/slab()
			newmeat.name = "[sourcename]-[newmeat.name]"

			newmeat.reagents.add_reagent(/datum/reagent/nutriment, sourcenutriment / totalslabs)

			// Transfer reagents from the old mob to the meat
			if(iscarbon(occupant))
				occupant.reagents.trans_to(newmeat, round(sourcetotalreagents / totalslabs, 1))

			allmeat[i] = newmeat

		if(isnotnull(occupant.client)) // Gibbed a cow with a client in it? log that shit
			occupant.attack_log += "\[[time_stamp()]\] Was gibbed by <b>[user]/[user.ckey]</b>"
			user.attack_log += "\[[time_stamp()]\] Gibbed <b>[src.occupant]/[occupant.ckey]</b>"
			msg_admin_attack("\[[time_stamp()]\] <b>[key_name(user)]</b> gibbed <b>[key_name(occupant)]</b>")

		occupant.death(1)
		occupant.ghostize()

	QDEL_NULL(occupant)

	spawn(src.gibtime)
		playsound(src, 'sound/effects/splat.ogg', 50, 1)
		operating = 0
		for (var/i=1 to totalslabs)
			var/obj/item/meatslab = allmeat[i]
			var/turf/Tx = locate(src.x - i, src.y, src.z)
			meatslab.forceMove(loc)
			meatslab.throw_at(Tx,i,3)
			if (!Tx.density)
				new /obj/effect/decal/cleanable/blood/gibs(Tx,i)
		src.operating = 0
		update_icon()
