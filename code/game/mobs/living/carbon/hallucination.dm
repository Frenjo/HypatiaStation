/*
Ideas for the subtle effects of hallucination:

Light up oxygen/plasma indicators (done)
Cause health to look critical/dead, even when standing (done)
Characters silently watching you
Brief flashes of fire/space/bombs/c4/dangerous shit (done)
Items that are rare/traitorous/don't exist appearing in your inventory slots (done)
Strange audio (should be rare) (done)
Gunshots/explosions/opening doors/less rare audio (done)

*/

/mob/living/carbon
	var/hal_screwyhud = 0 //1 - critical, 2 - dead, 3 - oxygen indicator, 4 - toxin indicator
	var/hal_crit = FALSE
	var/handling_hal = FALSE
	var/list/decl/hallucination/active_hallucinations // The hallucinations that are currently happening.

/mob/living/carbon/proc/handle_hallucinations()
	if(handling_hal)
		return
	handling_hal = TRUE
	while(hallucination > 20)
		sleep(rand(200, 500) / (hallucination / 25))
		var/decl/hallucination/picked = pick_hallucination()
		picked?.affect(src)
	handling_hal = FALSE

// Picks a random hallucination based on their chances, or null if nothing should happen this time.
/mob/living/carbon/proc/pick_hallucination()
	RETURN_TYPE(/decl/hallucination)

	var/roll = rand(1, 100)
	for_no_type_check(var/decl/hallucination/H, GET_DECL_SUBTYPE_INSTANCES(/decl/hallucination))
		roll -= H.chance
		if(roll <= 0)
			return H
	return null

/*obj/machinery/proc/mockpanel(list/buttons,start_txt,end_txt,list/mid_txts)

	if(!mocktxt)

		mocktxt = ""

		var/possible_txt = list("Launch Escape Pods","Self-Destruct Sequence","\[Swipe ID\]","De-Monkify",\
		"Reticulate Splines","Plasma","Open Valve","Lockdown","Nerf Airflow","Kill Traitor","Nihilism",\
		"OBJECTION!","Arrest Stephen Bowman","Engage Anti-Trenna Defenses","Increase Captain IQ","Retrieve Arms",\
		"Play Charades","Oxygen","Inject BeAcOs","Ninja Lizards","Limit Break","Build Sentry")

		if(mid_txts)
			while(length(mid_txts))
				var/mid_txt = pick(mid_txts)
				mocktxt += mid_txt
				mid_txts -= mid_txt

		while(length(buttons))

			var/button = pick(buttons)

			var/button_txt = pick(possible_txt)

			mocktxt += "<a href='byond://?src=\ref[src];[button]'>[button_txt]</a><br>"

			buttons -= button
			possible_txt -= button_txt

	return start_txt + mocktxt + end_txt + "</TT></BODY></HTML>"

proc/check_panel(mob/M)
	if(ishuman(M) || isAI(M))
		if(M.hallucination < 15)
			return 1
	return 0*/

/obj/effect/fake_attacker
	icon = null
	icon_state = null
	name = ""
	desc = ""
	density = FALSE
	anchored = TRUE
	opacity = FALSE

	var/mob/living/carbon/human/my_target = null
	var/weapon_name = null
	var/obj/item/weap = null
	var/image/stand_icon = null
	var/image/currentimage = null
	var/icon/base = null
	var/s_tone
	var/mob/living/clone = null
	var/image/left
	var/image/right
	var/image/up
	var/collapse
	var/image/down

	var/health = 100

// Only the person hallucinating this can see it, so this doesn't go on to hit it in front of everybody else.
/obj/effect/fake_attacker/attack_by(obj/item/I, mob/user)
	if(..())
		return TRUE

	step_away(src, my_target, 2)
	for(var/mob/M in oviewers(world.view, my_target))
		to_chat(M, SPAN_DANGER("[my_target] flails around wildly."))
	my_target.show_message(SPAN_DANGER("[src] has been attacked by [my_target]!"), 1) //Lazy.
	health -= I.force
	return TRUE

/obj/effect/fake_attacker/Crossed(mob/M, somenumber)
	if(M == my_target)
		step_away(src, my_target, 2)
		if(prob(30))
			for(var/mob/O in oviewers(world.view, my_target))
				to_chat(O, SPAN_DANGER("[my_target] stumbles around."))

/obj/effect/fake_attacker/New()
	..()
	spawn(300)
		if(my_target)
			my_target.hallucinations -= src
		qdel(src)
	step_away(src, my_target, 2)
	spawn attack_loop()


/obj/effect/fake_attacker/proc/updateimage()
	//	del src.currentimage
	if(src.dir == NORTH)
		qdel(src.currentimage)
		src.currentimage = new /image(up, src)
	else if(src.dir == SOUTH)
		qdel(src.currentimage)
		src.currentimage = new /image(down, src)
	else if(src.dir == EAST)
		qdel(src.currentimage)
		src.currentimage = new /image(right, src)
	else if(src.dir == WEST)
		qdel(src.currentimage)
		src.currentimage = new /image(left, src)
	my_target << currentimage

/obj/effect/fake_attacker/proc/attack_loop()
	while(1)
		sleep(rand(5, 10))
		if(src.health < 0)
			collapse()
			continue
		if(get_dist(src, my_target) > 1)
			src.set_dir(get_dir(src, my_target))
			step_towards(src, my_target)
			updateimage()
		else
			if(prob(15))
				if(weapon_name)
					SOUND_TO(my_target, pick('sound/weapons/melee/genhit1.ogg', 'sound/weapons/melee/genhit2.ogg', 'sound/weapons/melee/genhit3.ogg'))
					my_target.show_message(SPAN_DANGER("[my_target] has been attacked with [weapon_name] by [src.name]!"), 1)
					my_target.halloss += 8
					if(prob(20))
						my_target.adjust_blurriness(3)
					if(prob(33))
						if(!locate(/obj/effect/overlay) in my_target.loc)
							fake_blood(my_target)
				else
					SOUND_TO(my_target, pick('sound/weapons/melee/punch1.ogg', 'sound/weapons/melee/punch2.ogg', 'sound/weapons/melee/punch3.ogg', 'sound/weapons/melee/punch4.ogg'))
					my_target.show_message(SPAN_DANGER("[src.name] has punched [my_target]!"), 1)
					my_target.halloss += 4
					if(prob(33))
						if(!locate(/obj/effect/overlay) in my_target.loc)
							fake_blood(my_target)

		if(prob(15))
			step_away(src, my_target, 2)

/obj/effect/fake_attacker/proc/collapse()
	collapse = 1
	updateimage()

/proc/fake_blood(mob/target)
	var/obj/effect/overlay/O = new /obj/effect/overlay(target.loc)
	O.name = "blood"
	var/image/I = image('icons/effects/decals/blood.dmi', O, "floor[rand(1, 7)]", O.dir, 1)
	target << I
	QDEL_IN(O, 30 SECONDS)

var/list/non_fakeattack_weapons = list(
	/obj/item/gun/projectile, /obj/item/ammo_magazine/a357,
	/obj/item/gun/energy/crossbow, /obj/item/melee/energy/sword,
	/obj/item/box/syndicate, /obj/item/box/emps,
	/obj/item/cartridge/syndicate, /obj/item/clothing/under/chameleon,
	/obj/item/clothing/shoes/syndigaloshes, /obj/item/card/id/syndicate,
	/obj/item/clothing/mask/gas/voice, /obj/item/clothing/glasses/thermal,
	/obj/item/chameleon, /obj/item/card/emag,
	/obj/item/toolbox/syndicate, /obj/item/ai_module,
	/obj/item/radio/headset/syndicate,	/obj/item/plastique,
	/obj/item/powersink, /obj/item/box/syndie_kit,
	/obj/item/toy/syndicateballoon, /obj/item/gun/energy/laser/captain,
	/obj/item/hand_teleporter, /obj/item/rcd, /obj/item/tank/jetpack,
	/obj/item/clothing/under/rank/captain, /obj/item/aicard,
	/obj/item/clothing/shoes/magboots, /obj/item/blueprints, /obj/item/disk/nuclear,
	/obj/item/clothing/suit/space/nasavoid, /obj/item/tank
)

/proc/fake_attack(mob/living/target)
//	var/list/possible_clones = list()
	var/mob/living/carbon/human/clone = null
	var/clone_weapon = null

	for(var/mob/living/carbon/human/H in GLOBL.living_mob_list)
		if(H.is_lesser_form())
			continue
		if(H.stat || H.lying)
			continue
//		possible_clones += H
		clone = H
		break	//changed the code a bit. Less randomised, but less work to do. Should be ok, world.contents aren't stored in any particular order.

//	if(!length(possible_clones))
//		return
//	clone = pick(possible_clones)
	if(!clone)
		return

	//var/obj/effect/fake_attacker/F = new/obj/effect/fake_attacker(outside_range(target))
	var/obj/effect/fake_attacker/F = new/obj/effect/fake_attacker(target.loc)
	if(clone.l_hand)
		if(!(locate(clone.l_hand) in non_fakeattack_weapons))
			clone_weapon = clone.l_hand.name
			F.weap = clone.l_hand
	else if (clone.r_hand)
		if(!(locate(clone.r_hand) in non_fakeattack_weapons))
			clone_weapon = clone.r_hand.name
			F.weap = clone.r_hand

	F.name = clone.name
	F.my_target = target
	F.weapon_name = clone_weapon
	target.hallucinations += F


	F.left = image(clone, dir = WEST)
	F.right = image(clone, dir = EAST)
	F.up = image(clone, dir = NORTH)
	F.down = image(clone, dir = SOUTH)

//	F.base = new /icon(clone.stand_icon)
//	F.currentimage = new /image(clone)

/*



	F.left = new /icon(clone.stand_icon,dir=WEST)
	for(var/icon/i in clone.overlays)
		F.left.Blend(i)
	F.up = new /icon(clone.stand_icon,dir=NORTH)
	for(var/icon/i in clone.overlays)
		F.up.Blend(i)
	F.down = new /icon(clone.stand_icon,dir=SOUTH)
	for(var/icon/i in clone.overlays)
		F.down.Blend(i)
	F.right = new /icon(clone.stand_icon,dir=EAST)
	for(var/icon/i in clone.overlays)
		F.right.Blend(i)

	target << F.up
	*/

	F.updateimage()