/obj/item/gun/projectile/detective
	desc = "A cheap Martian knock-off of a Smith & Wesson Model 10. Uses .38-Special rounds."
	name = "revolver"
	icon_state = "detective"

	origin_tech = alist(/decl/tech/materials = 2, /decl/tech/combat = 2)

	ammo_type = /obj/item/ammo_casing/c38
	calibre = "38"
	max_shells = 6

/obj/item/gun/projectile/detective/special_check(mob/living/user)
	. = ..()
	if(!.)
		return FALSE
	if(calibre != initial(calibre) && prob(70 - (length(loaded) * 10))) // Minimum probability of 10, maximum of 60.
		handle_post_fire(user, user, point_blank = TRUE)
		to_chat(user, SPAN_DANGER("\The [src] blows up in your face!"))
		user.take_organ_damage(0, 20)
		user.drop_item()
		qdel(src)
		return FALSE
	return TRUE

/obj/item/gun/projectile/detective/attack_tool(obj/item/tool, mob/user)
	if(isscrewdriver(tool))
		var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		switch(calibre)
			if("38")
				if(length(loaded))
					to_chat(user, SPAN_NOTICE("You begin to reinforce the barrel of [src]."))
					go_off(user)
					return TRUE
				if(!screwdriver.do_job(tool, user, src, 3 SECONDS, SPAN_NOTICE("You begin to reinforce the barrel of [src].")) || calibre != "38")
					return TRUE
				if(length(loaded))
					to_chat(user, SPAN_NOTICE("You can't modify it!"))
					return TRUE
				calibre = "357"
				desc += " The barrel and chamber assembly seems to have been modified."
				to_chat(user, SPAN_WARNING("You reinforce the barrel of \the [src]! Now it will fire .357 rounds."))

			if("357")
				if(length(loaded))
					to_chat(user, SPAN_NOTICE("You begin to revert the modifications to \the [src]."))
					go_off(user)
					return TRUE
				if(!screwdriver.do_job(tool, user, src, 3 SECONDS, SPAN_NOTICE("You begin to revert the modifications to \the [src].")) || calibre != "357")
					return TRUE
				if(length(loaded))
					to_chat(user, SPAN_NOTICE("You can't modify it!"))
					return TRUE
				calibre = "38"
				desc = initial(desc)
				to_chat(user, SPAN_WARNING("You remove the modifications from \the [src]! Now it will fire .38 rounds."))
		return TRUE
	return ..()

/obj/item/gun/projectile/detective/proc/go_off(mob/user)
	afterattack(user, user)	//you know the drill
	playsound(user, fire_sound, 50, 1)
	user.visible_message(
		SPAN_DANGER("[src] goes off!"),
		SPAN_DANGER("[src] goes off in your face!")
	)

/obj/item/gun/projectile/detective/get_examine_text(mob/user)
	. = ..()
	if(istype(user.mind?.assigned_job, /datum/job/detective))
		. += SPAN_INFO("You can name it by right-clicking it.")

/obj/item/gun/projectile/detective/verb/rename_gun()
	set category = null
	set name = "Name Gun"
	set desc = "Click to rename your gun. If you're the detective."

	var/mob/M = usr
	if(isnull(M.mind))
		return FALSE
	if(!istype(M.mind.assigned_job, /datum/job/detective))
		to_chat(M, SPAN_NOTICE("You don't feel cool enough to name this gun, chump."))
		return FALSE

	var/input = stripped_input(usr,"What do you want to name the gun?", ,"", MAX_NAME_LEN)

	if(isnotnull(src) && input && !M.stat && in_range(M, src))
		name = input
		to_chat(M, "You name the gun [input]. Say hello to your new friend.")
		return TRUE

/obj/item/gun/projectile/detective/semiauto
	name = "\improper Colt M1911"
	desc = "A cheap Martian knock-off of a Colt M1911. Uses less-than-lethal .45 rounds."
	icon_state = "colt"

	ammo_type = /obj/item/ammo_casing/c45r
	calibre = ".45"
	max_shells = 7
	load_method = MAGAZINE
	mag_type = /obj/item/ammo_magazine/c45r/empty

/obj/item/gun/projectile/detective/semiauto/afterattack(atom/target, mob/living/user, flag)
	..()
	if(!length(loaded) && empty_mag)
		empty_mag.forceMove(GET_TURF(src))
		empty_mag = null
		to_chat(user, SPAN_NOTICE("The magazine falls out and clatters on the floor!"))

/obj/item/gun/projectile/mateba
	name = "mateba"
	desc = "When you absolutely, positively need a 10mm hole in the other guy. Uses .357 ammo."	//>10mm hole >.357
	icon_state = "mateba"

	origin_tech = alist(/decl/tech/materials = 2, /decl/tech/combat = 2)

// A gun to play Russian Roulette!
// You can spin the chamber to randomize the position of the bullet.
/obj/item/gun/projectile/russian
	name = "Russian Revolver"
	desc = "A Russian made revolver. Uses .357 ammo. It has a single slot in it's chamber for a bullet."

	origin_tech = alist(/decl/tech/materials = 2, /decl/tech/combat = 2)

	max_shells = 6

/obj/item/gun/projectile/russian/New()
	SHOULD_CALL_PARENT(FALSE)

	Spin()
	update_icon()

/obj/item/gun/projectile/russian/proc/Spin()
	for(var/obj/item/ammo_casing/AC in loaded)
		qdel(AC)
	loaded = list()
	var/random = rand(1, max_shells)
	for(var/i in 1 to max_shells)
		if(i != random)
			loaded.Add(i) // Basically null
		else
			loaded.Add(new ammo_type(src))

// Only ever loads a single bullet, then spins the chamber.
/obj/item/gun/projectile/russian/attack_by(obj/item/I, mob/user)
	if(!istype(I, /obj/item/ammo_magazine))
		return ..()

	var/obj/item/ammo_magazine/AM = I
	if(getAmmo() <= 0 && length(loaded) < max_shells)
		for(var/obj/item/ammo_casing/AC in AM.stored_ammo)
			if(AC.caliber != calibre)
				continue
			AC.forceMove(src)
			AM.stored_ammo -= AC
			loaded += AC
			AM.update_icon()
			user.visible_message(
				SPAN_WARNING("[user] loads a single bullet into the revolver and spins the chamber."),
				SPAN_WARNING("You load a single bullet into the chamber and spin it.")
			)
			Spin()
			update_icon()
			return TRUE

	// Nothing loaded, so it just spins.
	attack_self(user)
	update_icon()
	return TRUE

/obj/item/gun/projectile/russian/attack_self(mob/user)
	user.visible_message(
		SPAN_WARNING("[user] spins the chamber of the revolver."),
		SPAN_WARNING("You spin the revolver's chamber.")
	)
	if(getAmmo() > 0)
		Spin()

/obj/item/gun/projectile/russian/attack(atom/target, mob/living/user)
	if(!length(loaded))
		click_empty(user)
		return

	if(isliving(target) && isliving(user))
		if(target == user)
			var/obj/item/organ/external/affecting = user.get_target_zone()
			if(affecting == "head")
				var/obj/item/ammo_casing/AC = loaded[1]
				if(!load_into_chamber())
					click_empty(user)
					return
				if(isnull(in_chamber))
					return
				var/obj/projectile/P = new AC.projectile_type
				playsound(user, fire_sound, 50, 1)
				user.visible_message(
					SPAN_DANGER("[user.name] fires [src] at \his head!"),
					SPAN_DANGER("You fire [src] at your head!"),
					"You hear a [fire_sound_text]!"
				)
				if(!P.nodamage)
					user.apply_damage(300, BRUTE, affecting, sharp = 1) // You are dead, dead, dead.
				return
	..()