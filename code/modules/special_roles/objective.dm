//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:31
GLOBAL_GLOBL_LIST_NEW(all_objectives)

/datum/objective
	var/datum/mind/owner = null			//Who owns the objective.
	var/special_role = null				//The typepath of the special role that it came from, if there is one.
	var/explanation_text = "Nothing"	//What that person is supposed to do.
	var/datum/mind/target = null		//If they are focused on a particular person.
	var/target_amount = 0				//If they are focused on a particular number. Steal objectives have their own counter.
	var/completed = 0					//currently only used for custom objectives.

/datum/objective/New(text)
	GLOBL.all_objectives |= src
	if(text)
		explanation_text = text
	..()

/datum/objective/Destroy()
	GLOBL.all_objectives.Remove(src)
	return ..()

/datum/objective/proc/check_completion()
	return completed

/datum/objective/proc/find_target()
	var/list/possible_targets = list()
	for_no_type_check(var/datum/mind/possible_target, global.PCticker.minds)
		// Anyone without a job isn't part of the crew.
		if(possible_target != owner && isnotnull(possible_target.assigned_job) && possible_target.current?.is_person() && possible_target.current.stat != DEAD)
			possible_targets += possible_target
	if(length(possible_targets))
		target = pick(possible_targets)

/datum/objective/proc/find_target_by_role(role, role_type = 0)//Option sets either to check assigned role or special role. Default to assigned.
	for_no_type_check(var/datum/mind/possible_target, global.PCticker.minds)
		if(possible_target == owner || !possible_target.current?.is_person())
			continue

		if(!role_type && possible_target.assigned_job?.title == role)
			target = possible_target
			break

		if(role_type && possible_target.has_special_role(role))
			target = possible_target
			break

/datum/objective/assassinate

/datum/objective/assassinate/find_target()
	..()
	if(target && target.current)
		explanation_text = "Assassinate [target.current.real_name], the [target.assigned_job.title]."
	else
		explanation_text = "Free Objective"
	return target

/datum/objective/assassinate/find_target_by_role(role, role_type = 0)
	..(role, role_type)
	if(target?.current)
		explanation_text = "Assassinate [target.current.real_name], the [!role_type ? target.assigned_job.title : target.get_special_role_name()]."
	else
		explanation_text = "Free Objective"
	return target

/datum/objective/assassinate/check_completion()
	if(target && target.current)
		if(target.current.stat == DEAD || issilicon(target.current) || isbrain(target.current) || isremotelevel(target.current.z) || !target.current.ckey) //Borgs/brains/AIs count as dead for traitor objectives. --NeoFite
			return TRUE
		return FALSE
	return TRUE


/datum/objective/mutiny

/datum/objective/mutiny/find_target()
	..()
	if(target && target.current)
		explanation_text = "Assassinate [target.current.real_name], the [target.assigned_job.title]."
	else
		explanation_text = "Free Objective"
	return target

/datum/objective/mutiny/find_target_by_role(role, role_type = 0)
	..(role, role_type)
	if(target && target.current)
		explanation_text = "Assassinate [target.current.real_name], the [!role_type ? target.assigned_job.title : target.get_special_role_name()]."
	else
		explanation_text = "Free Objective"
	return target

/datum/objective/mutiny/check_completion()
	if(target && target.current)
		if(target.current.stat == DEAD || !target.current.is_person() || !target.current.ckey)
			return 1
		var/turf/T = GET_TURF(target.current)
		if(isnotnull(T) && isnotstationlevel(T.z))			//If they leave the station they count as dead for this
			return 2
		return 0
	return 1


/datum/objective/mutiny/rp

/datum/objective/mutiny/rp/find_target()
	..()
	if(target && target.current)
		explanation_text = "Assassinate, capture or convert [target.current.real_name], the [target.assigned_job.title]."
	else
		explanation_text = "Free Objective"
	return target

/datum/objective/mutiny/rp/find_target_by_role(role, role_type=0)
	..(role, role_type)
	if(target && target.current)
		explanation_text = "Assassinate, capture or convert [target.current.real_name], the [!role_type ? target.assigned_job.title : target.get_special_role_name()]."
	else
		explanation_text = "Free Objective"
	return target

// less violent rev objectives
/datum/objective/mutiny/rp/check_completion()
	if(isnotnull(target?.current))
		//assume that only carbon mobs can become rev heads for now
		var/mob/living/carbon/human/head_of_staff = target.current
		if(!head_of_staff.is_person() || head_of_staff.stat == DEAD || isnotnull(head_of_staff.handcuffed))
			return 1
		// Check if they're converted
		if(target.has_special_role(/decl/special_role/revolutionary/head))
			return 1
		var/turf/T = GET_TURF(target.current)
		if(isnotnull(T) && isnotstationlevel(T.z)) // If they leave the station they count as dead for this.
			return 2
		return 0
	return 1


/datum/objective/anti_revolution/execute

/datum/objective/anti_revolution/execute/find_target()
	..()
	if(isnotnull(target?.current))
		explanation_text = "[target.current.real_name], the [target.assigned_job.title] has extracted confidential information above their clearance. Execute \him[target.current]."
	else
		explanation_text = "Free Objective"
	return target

/datum/objective/anti_revolution/execute/find_target_by_role(role, role_type = 0)
	..(role, role_type)
	if(isnotnull(target?.current))
		explanation_text = "[target.current.real_name], the [!role_type ? target.assigned_job.title : target.get_special_role_name()] has extracted confidential information above their clearance. Execute \him[target.current]."
	else
		explanation_text = "Free Objective"
	return target

/datum/objective/anti_revolution/execute/check_completion()
	if(isnotnull(target?.current))
		if(target.current.stat == DEAD || !target.current.is_person())
			return TRUE
		return FALSE
	return TRUE


/datum/objective/anti_revolution/brig
	var/already_completed = 0

/datum/objective/anti_revolution/brig/find_target()
	..()
	if(isnotnull(target?.current))
		explanation_text = "Brig [target.current.real_name], the [target.assigned_job.title] for 20 minutes to set an example."
	else
		explanation_text = "Free Objective"
	return target

/datum/objective/anti_revolution/brig/find_target_by_role(role, role_type=0)
	..(role, role_type)
	if(isnotnull(target?.current))
		explanation_text = "Brig [target.current.real_name], the [!role_type ? target.assigned_job.title : target.get_special_role_name()] for 20 minutes to set an example."
	else
		explanation_text = "Free Objective"
	return target

/datum/objective/anti_revolution/brig/check_completion()
	if(already_completed)
		return TRUE

	if(isnotnull(target?.current))
		if(target.current.stat == DEAD)
			return FALSE
		if(target.is_brigged(10 * 60 * 10))
			already_completed = 1
			return TRUE
		return FALSE
	return FALSE


/datum/objective/anti_revolution/demote

/datum/objective/anti_revolution/demote/find_target()
	..()
	if(isnotnull(target?.current))
		explanation_text = "[target.current.real_name], the [target.assigned_job.title]  has been classified as harmful to NanoTrasen's goals. Demote \him[target.current] to assistant."
	else
		explanation_text = "Free Objective"
	return target

/datum/objective/anti_revolution/demote/find_target_by_role(role, role_type = 0)
	..(role, role_type)
	if(isnotnull(target?.current))
		explanation_text = "[target.current.real_name], the [!role_type ? target.assigned_job.title : target.get_special_role_name()] has been classified as harmful to NanoTrasen's goals. Demote \him[target.current] to assistant."
	else
		explanation_text = "Free Objective"
	return target

/datum/objective/anti_revolution/demote/check_completion()
	if(ishuman(target?.current))
		var/mob/living/carbon/human/H = target.current
		var/obj/item/card/id/I = H.id_store
		if(istype(I, /obj/item/pda))
			var/obj/item/pda/P = I
			I = P.id

		if(!istype(I))
			return TRUE

		if(I.assignment == "Assistant")
			return TRUE
		else
			return FALSE
	return TRUE


/datum/objective/debrain//I want braaaainssss

/datum/objective/debrain/find_target()
	..()
	if(isnotnull(target?.current))
		explanation_text = "Steal the brain of [target.current.real_name]."
	else
		explanation_text = "Free Objective"
	return target

/datum/objective/debrain/find_target_by_role(role, role_type = 0)
	..(role, role_type)
	if(isnotnull(target?.current))
		explanation_text = "Steal the brain of [target.current.real_name] the [!role_type ? target.assigned_job.title : target.get_special_role_name()]."
	else
		explanation_text = "Free Objective"
	return target

/datum/objective/debrain/check_completion()
	if(isnull(target))//If it's a free objective.
		return TRUE
	if(isnull(owner.current) || owner.current.stat == DEAD)//If you're otherwise dead.
		return FALSE
	if(isnull(target.current) || !isbrain(target.current))
		return FALSE
	var/atom/A = target.current
	while(A.loc)			//check to see if the brainmob is on our person
		A = A.loc
		if(A == owner.current)
			return TRUE
	return FALSE


/datum/objective/protect//The opposite of killing a dude.

/datum/objective/protect/find_target()
	..()
	if(isnotnull(target?.current))
		explanation_text = "Protect [target.current.real_name], the [target.assigned_job.title]."
	else
		explanation_text = "Free Objective"
	return target

/datum/objective/protect/find_target_by_role(role, role_type = 0)
	..(role, role_type)
	if(isnotnull(target?.current))
		explanation_text = "Protect [target.current.real_name], the [!role_type ? target.assigned_job.title : target.get_special_role_name()]."
	else
		explanation_text = "Free Objective"
	return target

/datum/objective/protect/check_completion()
	if(isnull(target))	//If it's a free objective.
		return TRUE
	if(isnotnull(target.current))
		if(target.current.stat == DEAD || issilicon(target.current) || isbrain(target.current))
			return FALSE
		return TRUE
	return FALSE


/datum/objective/hijack
	explanation_text = "Hijack the emergency shuttle by escaping alone."

/datum/objective/hijack/check_completion()
	if(isnull(owner.current) || owner.current.stat)
		return FALSE
	if(!global.PCemergency.returned())
		return FALSE
	if(issilicon(owner.current))
		return FALSE
	var/area/shuttle = locate(/area/shuttle/escape/centcom)
	var/list/protected_mobs = list(/mob/living/silicon/ai, /mob/living/silicon/pai)
	for(var/mob/living/player in GLOBL.player_list)
		if(player.type in protected_mobs)
			continue
		if(isnotnull(player.mind) && (player.mind != owner))
			if(player.stat != DEAD)			//they're not dead!
				if(GET_TURF(player) in shuttle)
					return FALSE
	return TRUE


/datum/objective/block
	explanation_text = "Do not allow any organic lifeforms to escape on the shuttle alive."

/datum/objective/block/check_completion()
	if(!issilicon(owner.current))
		return FALSE
	if(!global.PCemergency.returned())
		return FALSE
	if(isnull(owner.current))
		return FALSE
	var/area/shuttle = locate(/area/shuttle/escape/centcom)
	var/list/protected_mobs = list(/mob/living/silicon/ai, /mob/living/silicon/pai, /mob/living/silicon/robot)
	for(var/mob/living/player in GLOBL.player_list)
		if(player.type in protected_mobs)
			continue
		if(isnotnull(player.mind))
			if(player.stat != DEAD)
				if(GET_TURF(player) in shuttle)
					return FALSE
	return TRUE


/datum/objective/silence
	explanation_text = "Do not allow anyone to escape the station.  Only allow the shuttle to be called when everyone is dead and your story is the only one left."

/datum/objective/silence/check_completion()
	if(!global.PCemergency.returned())
		return FALSE

	for(var/mob/living/player in GLOBL.player_list)
		if(player == owner.current)
			continue
		if(isnotnull(player.mind))
			if(player.stat != DEAD)
				var/area/player_area = GET_AREA(player)
				if(isnull(player_area))
					continue
				if(HAS_AREA_FLAGS(player_area, AREA_FLAG_IS_CENTCOM))
					return FALSE
	return TRUE


/datum/objective/escape
	explanation_text = "Escape on the shuttle or an escape pod alive and free."


/datum/objective/escape/check_completion()
	if(issilicon(owner.current))
		return FALSE
	if(isbrain(owner.current))
		return FALSE
	if(!global.PCemergency.returned())
		return FALSE
	if(isnull(owner.current) || owner.current.stat == DEAD)
		return FALSE
	var/turf/location = GET_TURF(owner.current)
	if(isnull(location))
		return FALSE

	if(istype(location, /turf/open/floor/shuttle/red/brig)) // Fails traitors if they are in the shuttle brig -- Polymorph
		if(iscarbon(owner.current))
			var/mob/living/carbon/C = owner.current
			if(!C.handcuffed)
				return TRUE
		return FALSE

	var/area/check_area = GET_AREA(owner)
	if(HAS_AREA_FLAGS(check_area, AREA_FLAG_IS_CENTCOM))
		return TRUE
	else
		return FALSE


/datum/objective/survive
	explanation_text = "Stay alive until the end."

/datum/objective/survive/check_completion()
	if(isnull(owner.current) || owner.current.stat == DEAD || isbrain(owner.current))
		return FALSE		//Brains no longer win survive objectives. --NEO
	if(issilicon(owner.current) && owner.original != owner.current.get_weakref())
		return FALSE
	return TRUE

// Similar to the anti-rev objective, but for traitors
/datum/objective/brig
	var/already_completed = 0

/datum/objective/brig/find_target()
	..()
	if(isnotnull(target?.current))
		explanation_text = "Have [target.current.real_name], the [target.assigned_job.title] brigged for 10 minutes."
	else
		explanation_text = "Free Objective"
	return target

/datum/objective/brig/find_target_by_role(role, role_type = 0)
	..(role, role_type)
	if(isnotnull(target?.current))
		explanation_text = "Have [target.current.real_name], the [!role_type ? target.assigned_job.title : target.get_special_role_name()] brigged for 10 minutes."
	else
		explanation_text = "Free Objective"
	return target

/datum/objective/brig/check_completion()
	if(already_completed)
		return TRUE

	if(isnotnull(target?.current))
		if(target.current.stat == DEAD)
			return FALSE
		// Make the actual required time a bit shorter than the official time
		if(target.is_brigged(10 * 60 * 5))
			already_completed = 1
			return TRUE
		return FALSE
	return FALSE

// Harm a crew member, making an example of them
/datum/objective/harm
	var/already_completed = 0

/datum/objective/harm/find_target()
	..()
	if(isnotnull(target?.current))
		explanation_text = "Make an example of [target.current.real_name], the [target.assigned_job.title]. Break one of their bones, detach one of their limbs or disfigure their face. Make sure they're alive when you do it."
	else
		explanation_text = "Free Objective"
	return target


/datum/objective/harm/find_target_by_role(role, role_type = 0)
	..(role, role_type)
	if(isnotnull(target?.current))
		explanation_text = "Make an example of [target.current.real_name], the [!role_type ? target.assigned_job.title : target.get_special_role_name()]. Break one of their bones, detach one of their limbs or disfigure their face. Make sure they're alive when you do it."
	else
		explanation_text = "Free Objective"
	return target

/datum/objective/harm/check_completion()
	if(already_completed)
		return TRUE

	if(isnotnull(target?.current) && ishuman(target.current))
		if(target.current.stat == DEAD)
			return FALSE

		var/mob/living/carbon/human/H = target.current
		for(var/obj/item/organ/external/E in H.organs)
			if(E.status & ORGAN_BROKEN)
				already_completed = 1
				return TRUE
			if(E.status & ORGAN_DESTROYED && !E.amputated)
				already_completed = 1
				return TRUE

		var/obj/item/organ/external/head/head = H.get_organ("head")
		if(head.disfigured)
			return TRUE
	return FALSE


/datum/objective/nuclear
	explanation_text = "Destroy the station with a nuclear device."


/datum/objective/steal
	var/obj/item/steal_target
	var/target_name

	var/static/list/possible_items = list(
		"the captain's antique laser gun" = /obj/item/gun/energy/laser/captain,
		"a hand teleporter" = /obj/item/hand_teleporter,
		"an RCD" = /obj/item/rcd,
		"a jetpack" = /obj/item/tank/jetpack,
		"a captain's jumpsuit" = /obj/item/clothing/under/rank/captain,
		"a functional AI" = /obj/item/aicard,
		"a pair of magboots" = /obj/item/clothing/shoes/magboots,
		"the station blueprints" = /obj/item/blueprints,
		"a nasa voidsuit" = /obj/item/clothing/suit/space/nasavoid,
		"28 moles of plasma (full tank)" = /obj/item/tank,
		"a sample of slime extract" = /obj/item/slime_extract,
		"a piece of corgi meat" = /obj/item/reagent_holder/food/snacks/meat/slab/corgi,
		"a research director's jumpsuit" = /obj/item/clothing/under/rank/research_director,
		"a chief engineer's jumpsuit" = /obj/item/clothing/under/rank/chief_engineer,
		"a chief medical officer's jumpsuit" = /obj/item/clothing/under/rank/chief_medical_officer,
		"a head of security's jumpsuit" = /obj/item/clothing/under/rank/head_of_security,
		"a head of personnel's jumpsuit" = /obj/item/clothing/under/rank/head_of_personnel,
		"the hypospray" = /obj/item/reagent_holder/hypospray,
		"the captain's pinpointer" = /obj/item/pinpointer,
		"an ablative armor vest" = /obj/item/clothing/suit/armor/laserproof,
	)

	var/static/list/possible_items_special = list(
		/*"nuclear authentication disk" = /obj/item/disk/nuclear,*///Broken with the change to nuke disk making it respawn on z level change.
		"nuclear gun" = /obj/item/gun/energy/gun/nuclear,
		"diamond drill" = /obj/item/pickaxe/drill/diamond,
		"bag of holding" = /obj/item/backpack/holding,
		"hyper-capacity cell" = /obj/item/cell/hyper,
		"10 diamonds" = /obj/item/stack/sheet/diamond,
		"50 gold bars" = /obj/item/stack/sheet/gold,
		"25 refined uranium bars" = /obj/item/stack/sheet/uranium,
	)


/datum/objective/steal/proc/set_target(item_name)
	target_name = item_name
	steal_target = possible_items[target_name]
	if(isnull(steal_target))
		steal_target = possible_items_special[target_name]
	explanation_text = "Steal [target_name]."
	return steal_target


/datum/objective/steal/find_target()
	return set_target(pick(possible_items))


/datum/objective/steal/proc/select_target(mob/user)
	var/list/possible_items_all = possible_items + possible_items_special + "custom"
	var/new_target = input(user, "Select target:", "Objective target", steal_target) as null|anything in possible_items_all
	if(isnull(new_target))
		return
	if(new_target == "custom")
		var/obj/item/custom_target = input(user, "Select type:", "Type") as null|anything in typesof(/obj/item)
		if(isnull(custom_target))
			return
		var/obj/tmp_obj = new custom_target()
		var/custom_name = tmp_obj.name
		qdel(tmp_obj)
		custom_name = copytext(sanitize(input(user, "Enter target name:", "Objective target", custom_name) as text|null), 1, MAX_MESSAGE_LEN)
		if(isnull(custom_name))
			return
		target_name = custom_name
		steal_target = custom_target
		explanation_text = "Steal [target_name]."
	else
		set_target(new_target)
	return steal_target

/datum/objective/steal/check_completion()
	if(isnull(steal_target) || isnull(owner.current))
		return FALSE
	if(!isliving(owner.current))
		return FALSE
	var/list/all_items = owner.current.get_contents()
	switch(target_name)
		if("28 moles of plasma (full tank)", "10 diamonds", "50 gold bars", "25 refined uranium bars")
			var/target_amount = text2num(target_name)//Non-numbers are ignored.
			var/found_amount = 0.0//Always starts as zero.

			for(var/obj/item/I in all_items) //Check for plasma tanks
				if(istype(I, steal_target))
					if(target_name == "28 moles of plasma (full tank)")
						var/obj/item/tank/tank = I
						found_amount += tank.air_contents.gas[/decl/xgm_gas/plasma]
					else
						var/obj/item/stack/stack = I
						found_amount += stack.amount
			return found_amount >= target_amount

		if("50 coins (in bag)")
			var/obj/item/moneybag/B = locate() in all_items
			if(isnotnull(B))
				var/target = text2num(target_name)
				var/found_amount = 0.0
				for(var/obj/item/coin/C in B)
					found_amount++
				return found_amount >= target

		if("a functional AI")
			for(var/obj/item/aicard/C in all_items) //Check for ai card
				for(var/mob/living/silicon/ai/M in C)
					if(isAI(M) && M.stat != DEAD) //See if any AI's are alive inside that card.
						return TRUE

			for(var/obj/item/clothing/suit/space/ninja/S in all_items) //Let an AI downloaded into a space ninja suit count
				if(isnotnull(S.AI) && S.AI.stat != DEAD)
					return TRUE

			for_no_type_check(var/mob/living/silicon/ai/ai, GLOBL.ai_list)
				if(isturf(ai.loc))
					var/area/check_area = GET_AREA(ai)
					if(HAS_AREA_FLAGS(check_area, AREA_FLAG_IS_CENTCOM))
						return TRUE

		else
			for(var/obj/I in all_items) //Check for items
				if(istype(I, steal_target))
					return TRUE
	return FALSE


/datum/objective/download

/datum/objective/download/proc/gen_amount_goal()
	target_amount = rand(10, 20)
	explanation_text = "Download [target_amount] research levels."
	return target_amount

/datum/objective/download/check_completion()
	if(!ishuman(owner.current))
		return FALSE
	if(isnull(owner.current) || owner.current.stat == DEAD)
		return FALSE
	var/mob/living/carbon/human/H = owner.current
	var/obj/item/clothing/suit/space/ninja/S = H.wear_suit
	if(!istype(S) || !S.is_suit_initialized)
		return FALSE
	var/current_amount
	if(!length(S.stored_research))
		return FALSE
	else
		for(var/tech_type, tech_level in S.stored_research)
			if(tech_level > 1)
				current_amount += (tech_level - 1)
	if(current_amount<target_amount)
		return FALSE
	return TRUE


/datum/objective/capture
/datum/objective/capture/proc/gen_amount_goal()
	target_amount = rand(5, 10)
	explanation_text = "Accumulate [target_amount] capture points."
	return target_amount

/datum/objective/capture/check_completion()//Basically runs through all the mobs in the area to determine how much they are worth.
	var/captured_amount = 0
	var/area/centcom/holding/A = locate()
	for(var/mob/living/carbon/human/M in A)//Humans.
		if(M.is_lesser_form())
			continue
		if(M.stat == DEAD)//Dead folks are worth less.
			captured_amount += 0.5
			continue
		captured_amount += 1
	for(var/mob/living/carbon/M in A)//Monkeys are almost worthless, you failure.
		if(M.is_lesser_form())
			captured_amount += 0.1
	for(var/mob/living/carbon/alien/larva/M in A)//Larva are important for research.
		if(M.stat == DEAD)
			captured_amount += 0.5
			continue
		captured_amount += 1
		/*for(var/mob/living/carbon/alien/humanoid/M in A)//Aliens are worth twice as much as humans.
			if(istype(M, /mob/living/carbon/alien/humanoid/queen))//Queens are worth three times as much as humans.
				if(M.stat==2)
					captured_amount+=1.5
				else
					captured_amount+=3
				continue
			if(M.stat==2)
				captured_amount+=1
				continue
			captured_amount+=2*/
	if(captured_amount < target_amount)
		return FALSE
	return TRUE


/datum/objective/absorb

/datum/objective/absorb/proc/gen_amount_goal(lowbound = 4, highbound = 6)
	target_amount = rand (lowbound, highbound)
	if(isnotnull(global.PCticker))
		var/n_p = 1 //autowin
		if(global.PCticker.current_state == GAME_STATE_SETTING_UP)
			for(var/mob/dead/new_player/P in GLOBL.dead_mob_list)
				if(isnotnull(P.client) && P.ready && P.mind != owner)
					n_p ++
		else if(global.PCticker.current_state == GAME_STATE_PLAYING)
			for(var/mob/living/carbon/human/P in GLOBL.player_list)
				if(P.is_lesser_form())
					continue
				if(isnotnull(P.client) && !P.mind.has_special_role(/decl/special_role/changeling) && P.mind != owner)
					n_p ++
		target_amount = min(target_amount, n_p)

	explanation_text = "Absorb [target_amount] compatible genomes."
	return target_amount

/datum/objective/absorb/check_completion()
	if(isnotnull(owner?.changeling) && owner.changeling.absorbed_dna && owner.changeling.absorbedcount >= target_amount)
		return TRUE
	else
		return FALSE



/* Isn't suited for global objectives
/*---------CULTIST----------*/

		eldergod
			explanation_text = "Summon Nar-Sie via the use of an appropriate rune. It will only work if nine cultists stand on and around it."

			check_completion()
				if(eldergod) //global var, defined in rune4.dm
					return 1
				return 0

		survivecult
			var/num_cult

			explanation_text = "Our knowledge must live on. Make sure at least 5 acolytes escape on the shuttle to spread their work on an another station."

			check_completion()
				//if(emergency_shuttle.location<2)
				if(emergency_shuttle.returned()) // Updated to reflect 'shuttles' port. -Frenjo
					return 0

				var/cultists_escaped = 0

				var/area/shuttle/escape/centcom/C = /area/shuttle/escape/centcom
				for_no_type_check(var/turf/T, get_area_turfs(C.type))
					for(var/mob/living/carbon/H in T)
						if(iscultist(H))
							cultists_escaped++

				if(cultists_escaped>=5)
					return 1

				return 0

		sacrifice //stolen from traitor target objective

			proc/find_target() //I don't know how to make it work with the rune otherwise, so I'll do it via a global var, sacrifice_target, defined in rune15.dm
				var/list/possible_targets = call(/datum/game_mode/cult/proc/get_unconvertables)()

				if(length(possible_targets))
					sacrifice_target = pick(possible_targets)

				if(sacrifice_target && sacrifice_target.current)
					explanation_text = "Sacrifice [sacrifice_target.current.real_name], the [sacrifice_target.assigned_role]. You will need the sacrifice rune (Hell join blood) and three acolytes to do so."
				else
					explanation_text = "Free Objective"

				return sacrifice_target

			check_completion() //again, calling on a global list defined in rune15.dm
				if(sacrifice_target.current in sacrificed)
					return 1
				else
					return 0

/*-------ENDOF CULTIST------*/
*/