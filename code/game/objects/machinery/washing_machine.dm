/obj/machinery/washing_machine
	name = "washing machine"
	icon = 'icons/obj/machines/washing_machine.dmi'
	icon_state = "wm_10"
	density = TRUE
	anchored = TRUE

	machinery_flags = MACHINERY_FLAG_HAS_PANEL | MACHINERY_FLAG_CAN_DISMANTLE
	board_path = /obj/item/circuitboard/washing_machine
	var/state = 1
	//1 = empty, open door
	//2 = empty, closed door
	//3 = full, open door
	//4 = full, closed door
	//5 = running
	//6 = blood, open door
	//7 = blood, closed door
	//8 = blood, running
	var/hacked = 1 //Bleh, screw hacking, let's have it hacked by default.
	//0 = not hacked
	//1 = hacked
	var/gibs_ready = 0
	var/obj/crayon

/obj/machinery/washing_machine/can_dismantle(mob/user)
	if(state == 5 || state == 8)
		FEEDBACK_WAIT_TO_FINISH(user)
		return FALSE
	return ..()

/obj/machinery/washing_machine/on_panel_toggled(mob/user)
	update_icon()

/obj/machinery/washing_machine/verb/start()
	set category = null
	set name = "Start Washing"
	set src in oview(1)

	if(!isliving(usr)) //ew ew ew usr, but it's the only way to check.
		return

	if(state != 4)
		to_chat(usr, SPAN_WARNING("The washing machine cannot run in this state."))
		return

	if( locate(/mob,contents) )
		state = 8
	else
		state = 5
	update_icon()
	sleep(200)
	for(var/atom/A in contents)
		A.clean_blood()

	for(var/obj/item/I in contents)
		I.decontaminate()

	//Tanning!
	for(var/obj/item/stack/sheet/hairlesshide/HH in contents)
		var/obj/item/stack/sheet/wetleather/WL = new(src)
		WL.amount = HH.amount
		qdel(HH)


	if(crayon)
		var/wash_color
		if(istype(crayon,/obj/item/toy/crayon))
			var/obj/item/toy/crayon/CR = crayon
			wash_color = CR.colourName
		else if(istype(crayon,/obj/item/stamp))
			var/obj/item/stamp/ST = crayon
			wash_color = ST.item_color

		if(wash_color)
			var/new_jumpsuit_icon_state = ""
			var/new_jumpsuit_item_state = ""
			var/new_jumpsuit_name = ""
			var/new_glove_icon_state = ""
			var/new_glove_item_state = ""
			var/new_glove_name = ""
			var/new_shoe_icon_state = ""
			var/new_shoe_name = ""
			var/new_sheet_icon_state = ""
			var/new_sheet_name = ""
			var/new_softcap_icon_state = ""
			var/new_softcap_name = ""
			var/new_desc = "The colors are a bit dodgy."
			for(var/T in typesof(/obj/item/clothing/under))
				var/obj/item/clothing/under/J = new T
				//to_world("DEBUG: [color] == [J.color]")
				if(wash_color == J.item_color)
					new_jumpsuit_icon_state = J.icon_state
					new_jumpsuit_item_state = J.item_state
					new_jumpsuit_name = J.name
					qdel(J)
					//to_world("DEBUG: YUP! [new_icon_state] and [new_item_state]")
					break
				qdel(J)
			for(var/T in typesof(/obj/item/clothing/gloves))
				var/obj/item/clothing/gloves/G = new T
				//to_world("DEBUG: [color] == [J.color]")
				if(wash_color == G.item_color)
					new_glove_icon_state = G.icon_state
					new_glove_item_state = G.item_state
					new_glove_name = G.name
					qdel(G)
					//to_world("DEBUG: YUP! [new_icon_state] and [new_item_state]")
					break
				qdel(G)
			for(var/T in typesof(/obj/item/clothing/shoes))
				var/obj/item/clothing/shoes/S = new T
				//to_world("DEBUG: [color] == [J.color]")
				if(wash_color == S.item_color)
					new_shoe_icon_state = S.icon_state
					new_shoe_name = S.name
					qdel(S)
					//to_world("DEBUG: YUP! [new_icon_state] and [new_item_state]")
					break
				qdel(S)
			for(var/T in typesof(/obj/item/bedsheet))
				var/obj/item/bedsheet/B = new T
				//to_world("DEBUG: [color] == [J.color]")
				if(wash_color == B.item_color)
					new_sheet_icon_state = B.icon_state
					new_sheet_name = B.name
					qdel(B)
					//to_world("DEBUG: YUP! [new_icon_state] and [new_item_state]")
					break
				qdel(B)
			for(var/T in typesof(/obj/item/clothing/head/soft))
				var/obj/item/clothing/head/soft/H = new T
				//to_world("DEBUG: [color] == [J.color]")
				if(wash_color == H.item_color)
					new_softcap_icon_state = H.icon_state
					new_softcap_name = H.name
					qdel(H)
					//to_world("DEBUG: YUP! [new_icon_state] and [new_item_state]")
					break
				qdel(H)
			if(new_jumpsuit_icon_state && new_jumpsuit_item_state && new_jumpsuit_name)
				for(var/obj/item/clothing/under/J in contents)
					//to_world("DEBUG: YUP! FOUND IT!")
					J.item_state = new_jumpsuit_item_state
					J.icon_state = new_jumpsuit_icon_state
					J.item_color = wash_color
					J.name = new_jumpsuit_name
					J.desc = new_desc
			if(new_glove_icon_state && new_glove_item_state && new_glove_name)
				for(var/obj/item/clothing/gloves/G in contents)
					//to_world("DEBUG: YUP! FOUND IT!")
					G.item_state = new_glove_item_state
					G.icon_state = new_glove_icon_state
					G.item_color = wash_color
					G.name = new_glove_name
					G.desc = new_desc
			if(new_shoe_icon_state && new_shoe_name)
				for(var/obj/item/clothing/shoes/S in contents)
					//to_world("DEBUG: YUP! FOUND IT!")
					if (S.chained == 1)
						S.chained = 0
						S.slowdown = SHOES_SLOWDOWN
						new /obj/item/handcuffs( src )
					S.icon_state = new_shoe_icon_state
					S.item_color = wash_color
					S.name = new_shoe_name
					S.desc = new_desc
			if(new_sheet_icon_state && new_sheet_name)
				for(var/obj/item/bedsheet/B in contents)
					//to_world("DEBUG: YUP! FOUND IT!")
					B.icon_state = new_sheet_icon_state
					B.item_color = wash_color
					B.name = new_sheet_name
					B.desc = new_desc
			if(new_softcap_icon_state && new_softcap_name)
				for(var/obj/item/clothing/head/soft/H in contents)
					//to_world("DEBUG: YUP! FOUND IT!")
					H.icon_state = new_softcap_icon_state
					H.item_color = wash_color
					H.name = new_softcap_name
					H.desc = new_desc
		qdel(crayon)
		crayon = null


	if( locate(/mob,contents) )
		state = 7
		gibs_ready = 1
	else
		state = 4
	update_icon()

/obj/machinery/washing_machine/verb/climb_out()
	set category = null
	set name = "Climb Out"
	set src in usr.loc

	sleep(20)
	if(state in list(1,3,6) )
		usr.forceMove(loc)


/obj/machinery/washing_machine/update_icon()
	icon_state = "wm_[state][panel_open]"

/obj/machinery/washing_machine/attack_grab(obj/item/grab/grab, mob/user, mob/grabbed)
	if(state == 1 && hacked && ishuman(grab.assailant) && iscorgi(grabbed))
		grabbed.forceMove(src)
		qdel(grab)
		state = 3
		update_icon()
		return TRUE

	return ..()

/obj/machinery/washing_machine/attack_by(obj/item/I, mob/user)
	/*if(isscrewdriver(I))
		panel = !panel
		to_chat(user, "\blue you [panel ? "open" : "close"] the [src]'s maintenance panel")*/
	if(istype(I, /obj/item/toy/crayon) || istype(I, /obj/item/stamp))
		if((state in list(1, 3, 6)) && isnull(crayon))
			user.drop_item()
			crayon = I
			crayon.forceMove(src)
			update_icon()
			return TRUE
		return ..()

	if(istype(I, /obj/item/stack/sheet/hairlesshide) || \
		istype(I, /obj/item/clothing/under) || \
		istype(I, /obj/item/clothing/mask) || \
		istype(I, /obj/item/clothing/head) || \
		istype(I, /obj/item/clothing/gloves) || \
		istype(I, /obj/item/clothing/shoes) || \
		istype(I, /obj/item/clothing/suit) || \
		istype(I, /obj/item/bedsheet))

		//YES, it's hardcoded... saves a var/can_be_washed for every single clothing item.
		if(istype(I, /obj/item/clothing/suit/space))
			to_chat(user, SPAN_WARNING("This item does not fit."))
			return TRUE
		if(istype(I, /obj/item/clothing/suit/syndicatefake))
			to_chat(user, SPAN_WARNING("This item does not fit."))
			return TRUE
//		if(istype(I, /obj/item/clothing/suit/powered))
//			to_chat(user, SPAN_WARNING("This item does not fit."))
//			return
		if(istype(I, /obj/item/clothing/suit/cyborg_suit))
			to_chat(user, SPAN_WARNING("This item does not fit."))
			return TRUE
		if(istype(I, /obj/item/clothing/suit/bomb_suit))
			to_chat(user, SPAN_WARNING("This item does not fit."))
			return TRUE
		if(istype(I, /obj/item/clothing/suit/armor))
			to_chat(user, SPAN_WARNING("This item does not fit."))
			return TRUE
		if(istype(I, /obj/item/clothing/mask/gas))
			to_chat(user, SPAN_WARNING("This item does not fit."))
			return TRUE
		if(istype(I, /obj/item/clothing/mask/cigarette))
			to_chat(user, SPAN_WARNING("This item does not fit."))
			return TRUE
		if(istype(I, /obj/item/clothing/head/syndicatefake))
			to_chat(user, SPAN_WARNING("This item does not fit."))
			return TRUE
//		if(istype(I, /obj/item/clothing/head/powered))
//			to_chat(user, SPAN_WARNING("This item does not fit."))
//			return
		if(istype(I, /obj/item/clothing/head/helmet))
			to_chat(user, SPAN_WARNING("This item does not fit."))
			return TRUE

		if(length(contents) < 5)
			if(state in list(1, 3))
				user.drop_item()
				I.forceMove(src)
				state = 3
			else
				to_chat(user, SPAN_WARNING("You can't put \the [I] in right now."))
		else
			to_chat(user, SPAN_WARNING("\The [src] is full."))
		update_icon()
		return TRUE

	return ..()

/obj/machinery/washing_machine/attack_hand(mob/user)
	switch(state)
		if(1)
			state = 2
		if(2)
			state = 1
			for_no_type_check(var/atom/movable/mover, src)
				mover.forceMove(loc)
		if(3)
			state = 4
		if(4)
			state = 3
			for_no_type_check(var/atom/movable/mover, src)
				mover.forceMove(loc)
			crayon = null
			state = 1
		if(5)
			to_chat(user, SPAN_WARNING("\The [src] is busy."))
		if(6)
			state = 7
		if(7)
			if(gibs_ready)
				gibs_ready = 0
				if(locate(/mob, contents))
					var/mob/living/L = locate(/mob/living, contents)
					L.gib()
			for_no_type_check(var/atom/movable/mover, src)
				mover.forceMove(loc)
			crayon = null
			state = 1


	update_icon()