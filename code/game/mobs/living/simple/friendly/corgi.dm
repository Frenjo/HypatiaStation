//Corgi
/mob/living/simple/corgi
	name = "\improper corgi"
	real_name = "corgi"
	desc = "It's a corgi."
	icon_state = "corgi"
	icon_living = "corgi"
	icon_dead = "corgi_dead"
	speak = list("YAP", "Woof!", "Bark!", "AUUUUUU")
	speak_emote = list("barks", "woofs")
	emote_hear = list("barks.", "woofs.", "yaps.","pants.")
	emote_see = list("shakes its head.", "shivers.")
	speak_chance = 1
	turns_per_move = 10
	meat_type = /obj/item/reagent_holder/food/snacks/meat/slab/corgi
	meat_amount = 3
	response_help  = "pets the"
	response_disarm = "bops the"
	response_harm   = "kicks the"
	see_in_dark = 5
	var/obj/item/inventory_head
	var/obj/item/inventory_back
	var/facehugger

// Facehuggers can still get onto our face.
/mob/living/simple/corgi/get_inventory_slots()
	var/static/list/slots = list(SLOT_ID_WEAR_MASK)
	return slots

/*
/mob/living/simple/corgi/Life()
	..()
	regenerate_icons()

/mob/living/simple/corgi/show_inv(mob/user)
	user.set_machine(src)
	if(user.stat) return

	var/dat = 	"<div align='center'><b>Inventory of [name]</b></div><p>"
	if(inventory_head)
		dat +=	"<br><b>Head:</b> [inventory_head] (<a href='byond://?src=\ref[src];remove_inv=head'>Remove</a>)"
	else
		dat +=	"<br><b>Head:</b> <a href='byond://?src=\ref[src];add_inv=head'>Nothing</a>"
	if(inventory_back)
		dat +=	"<br><b>Back:</b> [inventory_back] (<a href='byond://?src=\ref[src];remove_inv=back'>Remove</a>)"
	else
		dat +=	"<br><b>Back:</b> <a href='byond://?src=\ref[src];add_inv=back'>Nothing</a>"

	SHOW_BROWSER(user, dat, "window=mob[name];size=325x500")
	onclose(user, "mob[real_name]")
	return

/mob/living/simple/corgi/attacked_by(obj/item/I, mob/living/user, def_zone)
	// A helmet and armour give 100% protection.
	if(!istype(inventory_head, /obj/item/clothing/head/helmet) || !istype(inventory_back, /obj/item/clothing/suit/armor))
		return ..()

	if(I.force)
		to_chat(user, SPAN_WARNING("This animal is wearing too much armor. You can't cause it any damage."))
		visible_message(SPAN_WARNING("[user] hits [src] with \the [I], however [src] is too armored."))
	else
		to_chat(user, SPAN_WARNING("This animal is wearing too much armor. You can't reach its skin."))
		visible_message(SPAN_WARNING("[user] gently taps [src] with \the [I]."))
	if(prob(15))
		custom_emote(EMOTE_VISIBLE, "looks at [user] with [pick("an amused", "an annoyed", "a confused", "a resentful", "a happy", "an excited")] expression on its face.")
	return TRUE

/mob/living/simple/corgi/Topic(href, href_list)
	if(usr.stat) return

	//Removing from inventory
	if(href_list["remove_inv"])
		if(!Adjacent(usr) || !(ishuman(usr) || isprimitive(usr) || isrobot(usr) ||  isalienadult(usr)))
			return
		var/remove_from = href_list["remove_inv"]
		switch(remove_from)
			if("head")
				if(inventory_head)
					name = real_name
					desc = initial(desc)
					speak = list("YAP", "Woof!", "Bark!", "AUUUUUU")
					speak_emote = list("barks", "woofs")
					emote_hear = list("barks.", "woofs.", "yaps.","pants.")
					emote_see = list("shakes its head.", "shivers.")
					desc = "It's a corgi."
					SetLuminosity(0)
					inventory_head.forceMove(loc)
					inventory_head = null
				else
					to_chat(usr, "\red There is nothing to remove from its [remove_from].")
					return
			if("back")
				if(inventory_back)
					inventory_back.forceMove(loc)
					inventory_back = null
				else
					to_chat(usr, "\red There is nothing to remove from its [remove_from].")
					return

		//show_inv(usr) //Commented out because changing Ian's  name and then calling up his inventory opens a new inventory...which is annoying.

	//Adding things to inventory
	else if(href_list["add_inv"])
		if(!Adjacent(usr) || !(ishuman(usr) || isprimitive(usr) || isrobot(usr) ||  isalienadult(usr)))
			return
		var/add_to = href_list["add_inv"]
		if(!usr.get_active_hand())
			to_chat(usr, "\red You have nothing in your hand to put on its [add_to].")
			return
		switch(add_to)
			if("head")
				if(inventory_head)
					to_chat(usr, "\red It's is already wearing something.")
					return
				else
					place_on_head(usr.get_active_hand())

					var/obj/item/item_to_add = usr.get_active_hand()
					if(!item_to_add)
						return

					//Corgis are supposed to be simpler, so only a select few objects can actually be put
					//to be compatible with them. The objects are below.
					//Many  hats added, Some will probably be removed, just want to see which ones are popular.

					var/list/allowed_types = list(
						/obj/item/clothing/head/helmet,
						/obj/item/clothing/glasses/sunglasses,
						/obj/item/clothing/head/caphat,
						/obj/item/clothing/head/collectable/captain,
						/obj/item/clothing/head/that,
						/obj/item/clothing/head/that,
						/obj/item/clothing/head/kitty,
						/obj/item/clothing/head/collectable/kitty,
						/obj/item/clothing/head/rabbitears,
						/obj/item/clothing/head/collectable/rabbitears,
						/obj/item/clothing/head/beret,
						/obj/item/clothing/head/collectable/beret,
						/obj/item/clothing/head/det_hat,
						/obj/item/clothing/head/nursehat,
						/obj/item/clothing/head/pirate,
						/obj/item/clothing/head/collectable/pirate,
						/obj/item/clothing/head/ushanka,
						/obj/item/clothing/head/chefhat,
						/obj/item/clothing/head/collectable/chef,
						/obj/item/clothing/head/collectable/police,
						/obj/item/clothing/head/wizard/fake,
						/obj/item/clothing/head/wizard,
						/obj/item/clothing/head/collectable/wizard,
						/obj/item/clothing/head/hardhat,
						/obj/item/clothing/head/collectable/hardhat,
						/obj/item/clothing/head/hardhat/white,
						/obj/item/bedsheet,
						/obj/item/clothing/head/helmet/space/santahat,
						/obj/item/clothing/head/collectable/paper,
						/obj/item/clothing/head/soft
					)

					if( ! ( item_to_add.type in allowed_types ) )
						to_chat(usr, "\red It doesn't seem too keen on wearing that item.")
						return

					usr.drop_item()

					place_on_head(item_to_add)

			if("back")
				if(inventory_back)
					to_chat(usr, "\red It's already wearing something.")
					return
				else
					var/obj/item/item_to_add = usr.get_active_hand()
					if(!item_to_add)
						return

					//Corgis are supposed to be simpler, so only a select few objects can actually be put
					//to be compatible with them. The objects are below.

					var/list/allowed_types = list(
						/obj/item/clothing/suit/armor/vest,
						/obj/item/radio
					)

					if( ! ( item_to_add.type in allowed_types ) )
						to_chat(usr, "\red This object won't fit.")
						return

					usr.drop_item()
					item_to_add.forceMove(src)
					src.inventory_back = item_to_add
					regenerate_icons()

		//show_inv(usr) //Commented out because changing Ian's  name and then calling up his inventory opens a new inventory...which is annoying.
	else
		..()

/mob/living/simple/corgi/proc/place_on_head(obj/item/item_to_add)
	item_to_add.forceMove(src)
	src.inventory_head = item_to_add
	regenerate_icons()

	//Various hats and items (worn on his head) change Ian's behaviour. His attributes are reset when a HAT is removed.
	switch(inventory_head && inventory_head.type)
		if(/obj/item/clothing/head/caphat, /obj/item/clothing/head/collectable/captain)
			name = "Captain [real_name]"
			desc = "Probably better than the last captain."
		if(/obj/item/clothing/head/kitty, /obj/item/clothing/head/collectable/kitty)
			name = "Runtime"
			emote_see = list("coughs up a furball.", "stretches.")
			emote_hear = list("purrs.")
			speak = list("Purrr", "Meow!", "MAOOOOOW!", "HISSSSS", "MEEEEEEW")
			desc = "It's a cute little kitty-cat! ... wait ... what the hell?"
		if(/obj/item/clothing/head/rabbitears, /obj/item/clothing/head/collectable/rabbitears)
			name = "Hoppy"
			emote_see = list("twitches its nose.", "hops around a bit.")
			desc = "This is hoppy. It's a corgi-...urmm... bunny rabbit"
		if(/obj/item/clothing/head/beret, /obj/item/clothing/head/collectable/beret)
			name = "Yann"
			desc = "Mon dieu! C'est un chien!"
			speak = list("le woof!", "le bark!", "JAPPE!!")
			emote_see = list("cowers in fear.", "surrenders.", "plays dead.","looks as though there is a wall in front of him.")
		if(/obj/item/clothing/head/det_hat)
			name = "Detective [real_name]"
			desc = "[name] sees through your lies..."
			emote_see = list("investigates the area.","sniffs around for clues.","searches for scooby snacks.")
		if(/obj/item/clothing/head/nursehat)
			name = "Nurse [real_name]"
			desc = "[name] needs 100cc of beef jerky...STAT!"
		if(/obj/item/clothing/head/pirate, /obj/item/clothing/head/collectable/pirate)
			name = "[pick("Ol'","Scurvy","Black","Rum","Gammy","Bloody","Gangrene","Death","Long-John")] [pick("kibble","leg","beard","tooth","poop-deck","Threepwood","Le Chuck","corsair","Silver","Crusoe")]"
			desc = "Yaarghh!! Thar' be a scurvy dog!"
			emote_see = list("hunts for treasure.","stares coldly...","gnashes his tiny corgi teeth.")
			emote_hear = list("growls ferociously.", "snarls.")
			speak = list("Arrrrgh!!","Grrrrrr!")
		if(/obj/item/clothing/head/ushanka)
			name = "[pick("Comrade","Commissar","Glorious Leader")] [real_name]"
			desc = "A follower of Karl Barx."
			emote_see = list("contemplates the failings of the capitalist economic model.", "ponders the pros and cons of vangaurdism.")
		if(/obj/item/clothing/head/collectable/police)
			name = "Officer [real_name]"
			emote_see = list("drools.","looks for donuts.")
			desc = "Stop right there criminal scum!"
		if(/obj/item/clothing/head/wizard/fake,	/obj/item/clothing/head/wizard,	/obj/item/clothing/head/collectable/wizard)
			name = "Grandwizard [real_name]"
			speak = list("YAP", "Woof!", "Bark!", "AUUUUUU", "EI  NATH!")
		if(/obj/item/bedsheet)
			name = "\improper Ghost"
			speak = list("WoooOOOooo~","AUUUUUUUUUUUUUUUUUU")
			emote_see = list("stumbles around.", "shivers.")
			emote_hear = list("howls.","groans.")
			desc = "Spooky!"
		if(/obj/item/clothing/head/helmet/space/santahat)
			name = "Rudolph the Red-Nosed Corgi"
			emote_hear = list("barks christmas songs.", "yaps.")
			desc = "He has a very shiny nose."
			SetLuminosity(6)
		if(/obj/item/clothing/head/soft)
			name = "Corgi Tech [real_name]"
			desc = "The reason your yellow gloves have chew-marks."
*/


//IAN! SQUEEEEEEEEE~
/mob/living/simple/corgi/Ian
	name = "Ian"
	real_name = "Ian"	//Intended to hold the name without altering it.
	gender = MALE
	desc = "It's a corgi."
	var/turns_since_scan = 0
	var/obj/movement_target
	response_help  = "pets"
	response_disarm = "bops"
	response_harm   = "kicks"

/mob/living/simple/corgi/Ian/Life()
	..()

	//Feeding, chasing food, FOOOOODDDD
	if(!stat && !resting && !buckled)
		turns_since_scan++
		if(turns_since_scan > 5)
			turns_since_scan = 0
			if((movement_target) && !(isturf(movement_target.loc) || ishuman(movement_target.loc) ))
				movement_target = null
				stop_automated_movement = FALSE
			if(!movement_target || !(movement_target.loc in oview(src, 3)))
				movement_target = null
				stop_automated_movement = FALSE
				for(var/obj/item/reagent_holder/food/snacks/S in oview(src, 3))
					if(isturf(S.loc) || ishuman(S.loc))
						movement_target = S
						break
			if(movement_target)
				stop_automated_movement = TRUE
				step_to(src, movement_target, 1)
				sleep(3)
				step_to(src, movement_target, 1)
				sleep(3)
				step_to(src, movement_target, 1)

				if(movement_target)		//Not redundant due to sleeps, Item can be gone in 6 decisecomds
					if(movement_target.loc.x < src.x)
						dir = WEST
					else if(movement_target.loc.x > src.x)
						dir = EAST
					else if(movement_target.loc.y < src.y)
						dir = SOUTH
					else if(movement_target.loc.y > src.y)
						dir = NORTH
					else
						dir = SOUTH

					if(isturf(movement_target.loc))
						movement_target.attack_animal(src)
					else if(ishuman(movement_target.loc))
						if(prob(20))
							custom_emote(EMOTE_VISIBLE, "stares at \the [movement_target] that [movement_target.loc] has with a sad puppy-face.")

		if(prob(1))
			custom_emote(EMOTE_VISIBLE, pick("dances around.", "chases its tail."))
			spawn(0)
				for(var/i in list(1,2,4,8,4,2,1,2,4,8,4,2,1,2,4,8,4,2))
					dir = i
					sleep(1)

/mob/living/simple/corgi/attack_by(obj/item/I, mob/user) //Marker -Agouri
	if(istype(I, /obj/item/newspaper))
		if(!stat)
			user.visible_message(
				SPAN_INFO("[user] baps \the [src] on the nose with the rolled up [I]."),
				SPAN_INFO("You bap \the [src] on the nose with the rolled up [I].")
			)
			spawn(0)
				for(var/i in list(1, 2, 4, 8, 4, 2, 1, 2))
					set_dir(i)
					sleep(1)
		return TRUE

	return ..()

/mob/living/simple/corgi/regenerate_icons()
	overlays = list()

	if(inventory_head)
		var/head_icon_state = inventory_head.icon_state
		if(health <= 0)
			head_icon_state += "2"

		var/icon/head_icon = image('icons/mob/simple/corgi_head.dmi', head_icon_state)
		if(head_icon)
			add_overlay(head_icon)

	if(inventory_back)
		var/back_icon_state = inventory_back.icon_state
		if(health <= 0)
			back_icon_state += "2"

		var/icon/back_icon = image('icons/mob/simple/corgi_back.dmi', back_icon_state)
		if(back_icon)
			add_overlay(back_icon)

	if(facehugger)
		var/mutable_appearance/facehugger_overlay = mutable_appearance('icons/mob/on_mob/mask.dmi')
		if(istype(src, /mob/living/simple/corgi/puppy))
			facehugger_overlay.icon_state = "facehugger_corgipuppy"
		else
			facehugger_overlay.icon_state = "facehugger_corgi"
		add_overlay(facehugger_overlay)

	return

/mob/living/simple/corgi/puppy
	name = "\improper corgi puppy"
	real_name = "corgi"
	desc = "It's a corgi puppy."
	icon_state = "puppy"
	icon_living = "puppy"
	icon_dead = "puppy_dead"

//pupplies cannot wear anything.
/mob/living/simple/corgi/puppy/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(topic.has("remove_inv") || topic.has("add_inv"))
		to_chat(user, SPAN_WARNING("You can't fit this on \the [src]."))

//LISA! SQUEEEEEEEEE~
/mob/living/simple/corgi/Lisa
	name = "Lisa"
	real_name = "Lisa"
	gender = FEMALE
	desc = "It's a corgi with a cute pink bow."
	icon_state = "lisa"
	icon_living = "lisa"
	icon_dead = "lisa_dead"
	response_help  = "pets"
	response_disarm = "bops"
	response_harm   = "kicks"
	var/turns_since_scan = 0
	var/puppies = 0

//Lisa already has a cute bow!
/mob/living/simple/corgi/Lisa/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(topic.has("remove_inv") || topic.has("add_inv"))
		to_chat(user, SPAN_WARNING("\The [src] already has a cute bow!"))

/mob/living/simple/corgi/Lisa/Life()
	..()

	if(!stat && !resting && !buckled)
		turns_since_scan++
		if(turns_since_scan > 15)
			turns_since_scan = 0
			var/alone = 1
			var/ian = 0
			for(var/mob/M in oviewers(7, src))
				if(istype(M, /mob/living/simple/corgi/Ian))
					if(M.client)
						alone = 0
						break
					else
						ian = M
				else
					alone = 0
					break
			if(alone && ian && puppies < 4)
				if(near_camera(src) || near_camera(ian))
					return
				new /mob/living/simple/corgi/puppy(loc)


		if(prob(1))
			custom_emote(EMOTE_VISIBLE, pick("dances around.", "chases her tail."))
			spawn(0)
				for(var/i in list(1,2,4,8,4,2,1,2,4,8,4,2,1,2,4,8,4,2))
					dir = i
					sleep(1)
