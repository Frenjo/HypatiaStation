/obj/item/stack/nanopaste
	name = "nanopaste"
	desc = "A tube of paste containing swarms of repair nanites. Very effective in repairing robotic machinery."
	icon = 'icons/obj/items/stacks/nanopaste.dmi'
	icon_state = "tube"

	matter_amounts = /datum/design/medical/nanopaste::materials
	origin_tech = /datum/design/medical/nanopaste::req_tech

	singular_name = "nanite swarm"
	amount = 10

/obj/item/stack/nanopaste/attack(mob/living/M, mob/user)
	if(!istype(M) || !istype(user))
		return FALSE

	if(isrobot(M))	//Repairing cyborgs
		var/mob/living/silicon/robot/R = M
		if(R.getBruteLoss() || R.getFireLoss())
			R.adjustBruteLoss(-15)
			R.adjustFireLoss(-15)
			R.updatehealth()
			use(1)
			user.visible_message(
				SPAN_NOTICE("\The [user] applied some [src] at [R]'s damaged areas."),
				SPAN_NOTICE("You apply some [src] at [R]'s damaged areas.")
			)
		else
			to_chat(user, SPAN_NOTICE("All [R]'s systems are nominal."))

	if(ishuman(M))		//Repairing robolimbs
		var/mob/living/carbon/human/H = M
		var/obj/item/organ/external/S = H.get_organ(user.get_target_zone())

		if(S.open == 1)
			if(S && (S.status & ORGAN_ROBOT))
				if(S.get_damage())
					S.heal_damage(15, 15, robo_repair = 1)
					H.updatehealth()
					use(1)
					user.visible_message(
						SPAN_NOTICE("\The [user] applies some nanite paste at[user != M ? " \the [M]'s" : " \the"][S.display_name] with \the [src]."),
						SPAN_NOTICE("You apply some nanite paste at [user == M ? "your" : "[M]'s"] [S.display_name].")
					)
				else
					to_chat(user, SPAN_NOTICE("Nothing to fix here."))
		else
			if(can_operate(H))
				if(do_surgery(H, user, src))
					return
			else
				to_chat(user, SPAN_NOTICE("Nothing to fix in here."))