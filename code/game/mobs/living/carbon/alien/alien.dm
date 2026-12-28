/mob/living/carbon/alien
	name = "alien"
	desc = "What IS that?"
	icon = 'icons/mob/simple/alien.dmi'
	icon_state = "alien"
	pass_flags = PASS_FLAG_TABLE
	melee_damage_lower = 1
	melee_damage_upper = 3
	attacktext = "bites"
	attack_sound = null
	friendly = "nuzzles"
	wall_smash = 0

	hud_type = /datum/hud/alien

	var/adult_form
	var/dead_icon
	var/amount_grown = 0
	var/max_grown = 10
	var/language // Typepath of the language it knows from birth, if any.

/mob/living/carbon/alien/get_innate_traits()
	var/static/list/innate_traits = list(/decl/trait/ventcrawler)
	return innate_traits

/mob/living/carbon/alien/get_innate_actions()
	var/static/list/innate_actions = list(/datum/action/ability/innate/evolve, /datum/action/ability/innate/hide/xenomorph)
	return innate_actions

/mob/living/carbon/alien/New()
	. = ..()

	create_reagents(100)

	name = "[initial(name)] ([rand(1, 1000)])"
	real_name = name
	regenerate_icons()

	if(language)
		add_language(language)

	gender = NEUTER

/mob/living/carbon/alien/Login()
	. = ..()
	client.show_all_host_icons()

//This is fine, works the same as a human
/mob/living/carbon/alien/Bump(atom/movable/AM, yes)
	spawn(0)
		if((!(yes) || now_pushing))
			return
		now_pushing = 1
		if(isliving(AM))
			var/mob/living/tmob = AM
			if(ishuman(tmob) && (MUTATION_FAT in tmob.mutations))
				if(prob(70))
					to_chat(src, SPAN_DANGER("You fail to push [tmob]'s fat ass out of the way."))
					now_pushing = 0
					return
				if(!(tmob.status_flags & CANPUSH))
					now_pushing = 0
					return
			tmob.LAssailant = src

		now_pushing = 0
		..()
		if(!ismovable(AM))
			return
		if(!(now_pushing))
			now_pushing = 1
			if(!(AM.anchored))
				var/t = get_dir(src, AM)
				step(AM, t)
			now_pushing = null
		return

/mob/living/carbon/alien/Stat()
	..()
	stat(null, "Progress: [amount_grown]/[max_grown]")

/mob/living/carbon/alien/restrained()
	return FALSE

/mob/living/carbon/alien/show_inv(mob/user)
	return //Consider adding cuffs and hats to this, for the sake of fun.