/obj/structure/girder
	icon_state = "girder"
	anchored = TRUE
	density = TRUE
	layer = 2

	var/state = 0
	var/health = 200

/obj/structure/girder/bullet_act(var/obj/projectile/Proj)
	if(istype(Proj, /obj/projectile/energy))
		health -= Proj.damage
		..()
		if(health <= 0)
			new /obj/item/stack/sheet/steel(GET_TURF(src))
			qdel(src)

		return

/obj/structure/girder/attack_tool(obj/item/tool, mob/user)
	if(iswrench(tool) && state == 0)
		var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(anchored)
			if(wrench.do_job(tool, user, src, 4 SECONDS, SPAN_INFO("Now disassembling the girder..."), volume = 100))
				to_chat(user, SPAN_INFO("You disassemble the girder!"))
				dismantle()
			return TRUE

		if(wrench.do_job(tool, user, src, 4 SECONDS, SPAN_INFO("Now securing the girder..."), volume = 100))
			to_chat(user, SPAN_INFO("You secure the girder!"))
			new /obj/structure/girder(loc)
			qdel(src)
		return TRUE

	if(iscrowbar(tool) && state == 0 && anchored)
		var/decl/tool/crowbar/crowbar = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(crowbar.do_job(tool, user, src, 4 SECONDS, SPAN_INFO("Now dislodging the girder..."), volume = 100))
			to_chat(user, SPAN_INFO("You dislodge the girder!"))
			new /obj/structure/girder/displaced(loc)
			qdel(src)
		return TRUE

	return ..()

/obj/structure/girder/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/pickaxe/plasmacutter))
		to_chat(user, SPAN_INFO("Now slicing apart the girder..."))
		if(do_after(user, 3 SECONDS, src, bar_over_user = TRUE) && !GC_DESTROYED(src))
			to_chat(user, SPAN_INFO("You slice apart the girder!"))
			dismantle()
		return TRUE

	if(istype(I, /obj/item/pickaxe/drill/diamond))
		to_chat(user, SPAN_INFO("You drill through the girder!"))
		dismantle()
		return TRUE

	if(istype(I, /obj/item/stack/sheet/plasteel))
		add_plasteel(I, user)
		return TRUE

	if(istype(I, /obj/item/stack/sheet))
		var/obj/item/stack/sheet/sheets = I
		if(anchored && isnotnull(sheets.material?.wall_path))
			add_plating(sheets, user)
			return TRUE
		if(!anchored && isnotnull(sheets.material?.wall_false_path))
			add_false_wall(sheets, user)
			return TRUE

	if(istype(I, /obj/item/pipe))
		var/obj/item/pipe/pipe = I
		if(pipe.fitting.fits_in_girders)
			user.drop_item()
			pipe.forceMove(loc)
			to_chat(user, SPAN_INFO("You fit the pipe into \the [src]!"))
			return TRUE

	return ..()

// Breaks this down into a sheet of steel.
/obj/structure/girder/proc/dismantle()
	new /obj/item/stack/sheet/steel(GET_TURF(src))
	qdel(src)

// Uses some plasteel to reinforce this.
/obj/structure/girder/proc/add_plasteel(obj/item/stack/sheet/plasteel/plasteel, mob/user)
	to_chat(user, SPAN_INFO("Now reinforcing the girder..."))
	if(!do_after(user, 6 SECONDS, src, bar_over_user = TRUE) || GC_DESTROYED(src) || !plasteel.use(1))
		return
	to_chat(user, SPAN_INFO("You reinforce the girder!"))
	new /obj/structure/girder/reinforced(loc)
	qdel(src)

// Uses some sheets to turn this into a wall.
/obj/structure/girder/proc/add_plating(obj/item/stack/sheet/sheets, mob/user)
	if(sheets.amount < 2)
		to_chat(user, SPAN_WARNING("You require more [sheets.name] to do that!"))
		return
	var/wall_path = sheets.material.wall_path
	to_chat(user, SPAN_INFO("Now adding plating..."))
	if(!do_after(user, 4 SECONDS, src, bar_over_user = TRUE) || GC_DESTROYED(src) || !sheets.use(2))
		return
	to_chat(user, SPAN_INFO("You add the plating!"))
	become_wall(wall_path, user)

// Uses some sheets to turn this into a false wall.
/obj/structure/girder/proc/add_false_wall(obj/item/stack/sheet/sheets, mob/user)
	var/false_wall_path = sheets.material.wall_false_path
	if(!sheets.use(2))
		to_chat(user, SPAN_WARNING("You require more [sheets.name] to do that!"))
		return
	to_chat(user, SPAN_INFO("You create a false wall! Push on it to open or close the passage."))
	var/obj/structure/falsewall/false_wall = new false_wall_path(loc)
	false_wall.add_hiddenprint(user)
	qdel(src)

// Replaces this with a finished wall.
/obj/structure/girder/proc/become_wall(wall_path, mob/user)
	var/turf/T = GET_TURF(src)
	T.change_turf(wall_path)
	T.add_hiddenprint(user)
	qdel(src)


/obj/structure/girder/blob_act()
	if(prob(40))
		qdel(src)


/obj/structure/girder/ex_act(severity)
	switch(severity)
		if(EX_ACT_DEVASTATING)
			qdel(src)
			return
		if(EX_ACT_HEAVY)
			if (prob(30))
				var/remains = pick(/obj/item/stack/rods, /obj/item/stack/sheet/steel)
				new remains(loc)
				qdel(src)
			return
		if(EX_ACT_LIGHT)
			if (prob(5))
				var/remains = pick(/obj/item/stack/rods, /obj/item/stack/sheet/steel)
				new remains(loc)
				qdel(src)
			return
		else
	return

/obj/structure/girder/displaced
	name = "displaced girder"
	icon_state = "displaced"
	anchored = FALSE
	health = 50

/obj/structure/girder/reinforced
	name = "reinforced girder"
	icon_state = "reinforced"
	state = 2
	health = 500

/obj/structure/girder/reinforced/attack_tool(obj/item/tool, mob/user)
	if(isscrewdriver(tool) && state == 2)
		var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(screwdriver.do_job(tool, user, src, 4 SECONDS, SPAN_INFO("Now unsecuring support struts..."), volume = 100) && state == 2)
			to_chat(user, SPAN_INFO("You unsecure the support struts!"))
			state = 1
		return TRUE

	if(iswirecutter(tool) && state == 1)
		var/decl/tool/wirecutters/wirecutters = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(wirecutters.do_job(tool, user, src, 4 SECONDS, SPAN_INFO("Now removing support struts..."), volume = 100))
			to_chat(user, SPAN_INFO("You remove the support struts!"))
			new /obj/structure/girder(loc)
			qdel(src)
		return TRUE

	return ..()

/obj/structure/girder/reinforced/add_plasteel(obj/item/stack/sheet/plasteel/plasteel, mob/user)
	to_chat(user, SPAN_INFO("Now finalising a reinforced wall..."))
	if(!do_after(user, 5 SECONDS, src, bar_over_user = TRUE) || GC_DESTROYED(src) || !plasteel.use(1))
		return
	to_chat(user, SPAN_INFO("You fully reinforce the wall!"))
	become_wall(/turf/closed/wall/reinforced, user)

/obj/structure/cultgirder
	icon = 'icons/obj/cult.dmi'
	icon_state = "cultgirder"
	anchored = TRUE
	density = TRUE
	layer = 2
	var/health = 250

/obj/structure/cultgirder/attack_tool(obj/item/tool, mob/user)
	if(iswrench(tool))
		var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(wrench.do_job(tool, user, src, 4 SECONDS, SPAN_INFO("Now disassembling the girder..."), volume = 100))
			to_chat(user, SPAN_INFO("You disassemble the girder!"))
			dismantle()
		return TRUE

	return ..()

/obj/structure/cultgirder/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/pickaxe/plasmacutter))
		to_chat(user, SPAN_INFO("Now slicing apart the girder..."))
		if(do_after(user, 3 SECONDS, src, bar_over_user = TRUE) && !GC_DESTROYED(src))
			to_chat(user, SPAN_INFO("You slice apart the girder!"))
			dismantle()
		return TRUE

	if(istype(I, /obj/item/pickaxe/drill/diamond))
		to_chat(user, SPAN_INFO("You drill through the girder!"))
		dismantle()
		return TRUE

	return ..()

// Breaks this down into the remains that it was made from.
/obj/structure/cultgirder/proc/dismantle()
	new /obj/effect/decal/remains/human(GET_TURF(src))
	qdel(src)

/obj/structure/cultgirder/blob_act()
	if(prob(40))
		qdel(src)

/obj/structure/cultgirder/bullet_act(var/obj/projectile/Proj) //No beam check- How else will you destroy the cult girder with silver bullets?????
	health -= Proj.damage
	..()
	if(health <= 0)
		new /obj/item/stack/sheet/steel(GET_TURF(src))
		qdel(src)

	return

/obj/structure/cultgirder/ex_act(severity)
	switch(severity)
		if(EX_ACT_DEVASTATING)
			qdel(src)
			return
		if(EX_ACT_HEAVY)
			if(prob(30))
				new /obj/effect/decal/remains/human(loc)
				qdel(src)
			return
		if(EX_ACT_LIGHT)
			if(prob(5))
				new /obj/effect/decal/remains/human(loc)
				qdel(src)
			return
		else
	return