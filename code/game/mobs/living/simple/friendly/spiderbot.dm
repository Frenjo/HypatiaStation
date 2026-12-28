/mob/living/simple/spiderbot
	min_oxy = 0
	max_tox = 0
	max_co2 = 0
	minbodytemp = 0
	maxbodytemp = 500
	pass_flags = PASS_FLAG_TABLE // Pass through tables!

	name = "Spider-bot"
	desc = "A skittering robotic friend!"
	icon = 'icons/mob/silicon/robot/spiderbot.dmi'
	icon_state = "spiderbot-chassis"
	icon_living = "spiderbot-chassis"
	wander = FALSE
	can_rest = FALSE

	health = 10
	maxHealth = 10
	deletes_on_death = TRUE

	attacktext = "shocks"
	attacktext = "shocks"
	melee_damage_lower = 1
	melee_damage_upper = 3

	response_help  = "pets"
	response_disarm = "shoos"
	response_harm   = "stomps on"

	speed = -1                    //Spiderbots gotta go fast.
	//pass_flags = PASS_FLAG_TABLE      //Maybe griefy?
	speak_emote = list("beeps","clicks","chirps")

	req_access = list(ACCESS_ROBOTICS) //Access needed to pop out the brain.

	var/obj/item/radio/borg/radio = null
	var/mob/living/silicon/ai/connected_ai = null
	var/obj/item/cell/cell = null
	var/obj/machinery/camera/camera = null
	var/obj/item/mmi/mmi = null

	var/obj/item/held_item = null //Storage for single item they can hold.
	var/emagged = 0               //IS WE EXPLODEN?
	var/syndie = 0                //IS WE SYNDICAT? (currently unused)

/mob/living/simple/spiderbot/get_innate_traits()
	var/static/list/innate_traits = list(/decl/trait/small, /decl/trait/ventcrawler)
	return innate_traits

/mob/living/simple/spiderbot/get_innate_actions()
	var/static/list/innate_actions = list(/datum/action/ability/innate/hide)
	return innate_actions

/mob/living/simple/spiderbot/attack_emag(obj/item/card/emag/emag, mob/user, uses)
	if(emagged)
		to_chat(user, SPAN_DANGER("\The [src] is already overloaded - better run."))
		return FALSE

	emagged = TRUE
	to_chat(user, SPAN_WARNING("You short out the security protocols and overload \the [src]'s cell, priming it to explode in a short time."))
	spawn(10 SECONDS)
		to_chat(src, SPAN_WARNING("Your cell seems to be outputting a lot of power..."))
	spawn(20 SECONDS)
		to_chat(src, SPAN_DANGER("Internal heat sensors are spiking! Something is badly wrong with your cell!"))
	spawn(30 SECONDS)
		explode()
	return TRUE

/mob/living/simple/spiderbot/attack_tool(obj/item/tool, mob/user)
	if(iswelder(tool))
		if(health >= maxHealth)
			to_chat(user, SPAN_INFO("\The [src] is undamaged!"))
			return TRUE
		var/decl/tool/welder/welder = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(welder.do_job(
			tool, user, src,
			message = SPAN_INFO("You spot-weld some of the damage on \the [src]!"),
			others_message = SPAN_INFO("[user] spot-welds some of the damage on \the [src]!"),
			heard_message = SPAN_WARNING("You hear welding.")
		))
			repair_damage(pick(1, 1, 1, 2, 2, 3))
			add_fingerprint(user)
		return TRUE

	return ..()

/mob/living/simple/spiderbot/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/mmi))
		var/obj/item/mmi/B = I
		if(isnotnull(mmi)) // There's already a brain in it.
			to_chat(user, SPAN_WARNING("There's already a brain in [src]!"))
			return TRUE
		if(isnull(B.brainmob))
			to_chat(user, SPAN_WARNING("Sticking an empty MMI into the frame would sort of defeat the purpose."))
			return TRUE
		if(!B.brainmob.key)
			var/ghost_can_reenter = FALSE
			if(B.brainmob.mind)
				for(var/mob/dead/ghost/G in GLOBL.player_list)
					if(G.can_reenter_corpse && G.mind == B.brainmob.mind)
						ghost_can_reenter = TRUE
						break
			if(!ghost_can_reenter)
				to_chat(user, SPAN_NOTICE("[I] is completely unresponsive; there's no point."))
				return TRUE

		if(B.brainmob.stat == DEAD)
			to_chat(user, SPAN_WARNING("[I] is dead. Sticking it into the frame would sort of defeat the purpose."))
			return TRUE

		if(jobban_isbanned(B.brainmob, "Robot"))
			to_chat(user, SPAN_WARNING("[I] does not seem to fit."))
			return TRUE

		to_chat(user, SPAN_INFO("You install \the [I] in \the [src]!"))
		user.drop_item()
		mmi = I
		transfer_personality(I)
		I.forceMove(src)
		update_icon()
		return TRUE

	if(istype(I, /obj/item/card/id) || istype(I, /obj/item/pda))
		if(isnull(mmi))
			to_chat(user, SPAN_WARNING("There's no reason to swipe your ID - the spiderbot has no brain to remove."))
			return TRUE

		if(!(ACCESS_ROBOTICS in I.get_access()))
			to_chat(user, SPAN_WARNING("You swipe your card, with no effect."))
			return TRUE

		to_chat(user, SPAN_INFO("You swipe your access card and pop the brain out of \the [src]."))
		eject_brain()
		if(isnotnull(held_item))
			held_item.forceMove(loc)
			held_item = null
		return TRUE

	return ..()

/mob/living/simple/spiderbot/proc/transfer_personality(obj/item/mmi/M)

		src.mind = M.brainmob.mind
		src.mind.key = M.brainmob.key
		src.ckey = M.brainmob.ckey
		src.name = "Spider-bot ([M.brainmob.name])"

/mob/living/simple/spiderbot/proc/explode() //When emagged.
	visible_message(SPAN_DANGER("[src] makes an odd warbling noise, fizzles, and explodes!"))
	explosion(GET_TURF(src), -1, -1, 3, 5)
	death()

/mob/living/simple/spiderbot/proc/update_icon()
	if(mmi)
		if(istype(mmi,/obj/item/mmi))
			icon_state = "spiderbot-chassis-mmi"
			icon_living = "spiderbot-chassis-mmi"
		if(istype(mmi, /obj/item/mmi/digital/positronic))
			icon_state = "spiderbot-chassis-posi"
			icon_living = "spiderbot-chassis-posi"

	else
		icon_state = "spiderbot-chassis"
		icon_living = "spiderbot-chassis"

/mob/living/simple/spiderbot/proc/eject_brain()
	if(mmi)
		var/turf/T = GET_TURF(src)
		if(isnotnull(T))
			mmi.forceMove(T)
		if(mind)
			mind.transfer_to(mmi.brainmob)
		mmi = null
		src.name = "Spider-bot"
		update_icon()

/mob/living/simple/spiderbot/Destroy()
	eject_brain()
	return ..()

/mob/living/simple/spiderbot/New()

	radio = new /obj/item/radio/borg(src)
	camera = new /obj/machinery/camera(src)
	camera.c_tag = "Spiderbot-[real_name]"
	camera.network = list("SS13")

	..()

// Everything inside of us is built in, besides the small item that we can carry.
/mob/living/simple/spiderbot/get_vent_item_problem()
	return null

// The brain inside of us survives, so it has to be out before we die.
/mob/living/simple/spiderbot/death(gibbed)
	eject_brain()
	return ..()

/mob/living/simple/spiderbot/drop_loot(gibbed)
	..()
	if(camera)
		camera.status = 0

	held_item?.forceMove(loc)
	held_item = null

	robogibs(loc, viruses)

//Cannibalized from the parrot mob. ~Zuhayr
/mob/living/simple/spiderbot/verb/drop_held_item()
	set name = "Drop held item"
	set category = "Spiderbot"
	set desc = "Drop the item you're holding."

	if(stat)
		return

	if(!held_item)
		to_chat(usr, SPAN_WARNING("You have nothing to drop!"))
		return 0

	if(istype(held_item, /obj/item/grenade))
		visible_message("\red [src] launches \the [held_item]!", "\red You launch \the [held_item]!", "You hear a skittering noise and a thump!")
		var/obj/item/grenade/G = held_item
		G.forceMove(loc)
		G.prime()
		held_item = null
		return 1

	visible_message("\blue [src] drops \the [held_item]!", "\blue You drop \the [held_item]!", "You hear a skittering noise and a soft thump.")

	held_item.forceMove(loc)
	held_item = null
	return 1

/mob/living/simple/spiderbot/verb/get_item()
	set name = "Pick up item"
	set category = "Spiderbot"
	set desc = "Allows you to take a nearby small item."

	if(stat)
		return -1

	if(held_item)
		to_chat(src, SPAN_WARNING("You are already holding \the [held_item]."))
		return 1

	var/list/items = list()
	for(var/obj/item/I in view(1,src))
		if(I.loc != src && I.w_class <= 2)
			items.Add(I)

	var/obj/selection = input(src, "Select an item.", "Pickup") in items

	if(selection)
		for(var/obj/item/I in view(1, src))
			if(selection == I)
				held_item = selection
				selection.forceMove(src)
				visible_message("\blue [src] scoops up \the [held_item]!", "\blue You grab \the [held_item]!", "You hear a skittering noise and a clink.")
				return held_item
		to_chat(src, SPAN_WARNING("\The [selection] is too far away."))
		return 0

	to_chat(src, SPAN_WARNING("There is nothing of interest to take."))
	return 0

/mob/living/simple/spiderbot/get_examine_text(mob/user)
	. = ..()
	if(isnotnull(held_item))
		. += SPAN_INFO("It is carrying [icon2html(held_item, user)] <em>\a [held_item]</em>.")