/*
 * Diona Organs
 *
 * Dionaea are really a group of nymphs, so their organs and limbs can turn back into one after being taken out.
 * The nutrient vessel and response node are what let them live off radiation and light, and stop working if they're broken.
 * The rest don't do anything by themselves yet.
 *
 * These work the same way as they last did on Nebula, before it stopped having playable dionaea.
 */
/obj/item/organ/internal/diona
	name = "diona nymph"
	icon = 'icons/obj/objects.dmi'
	icon_state = "nymph"
	decays = FALSE
	nymph_chance = 50

/obj/item/organ/internal/diona/process()
	return

/obj/item/organ/internal/diona/strata
	name = "neural strata"
	organ_tag = "neural strata"
	parent_organ = "chest"

/obj/item/organ/internal/diona/bladder
	name = "gas bladder"
	organ_tag = "gas bladder"
	parent_organ = "head"

/obj/item/organ/internal/diona/polyp
	name = "polyp segment"
	organ_tag = "polyp segment"
	parent_organ = "groin"

/obj/item/organ/internal/diona/ligament
	name = "anchoring ligament"
	organ_tag = "anchoring ligament"
	parent_organ = "groin"

// Turns radiation into food.
/obj/item/organ/internal/diona/nutrients
	name = "nutrient vessel"
	organ_tag = "nutrient vessel"
	organ_function = /decl/organ_function/radiation_absorption
	icon = 'icons/mob/simple/alien.dmi'
	icon_state = "claw"
	parent_organ = "chest"
	nymph_chance = 0

// Turns light into food.
/obj/item/organ/internal/diona/node
	name = "response node"
	organ_tag = "response node"
	icon = 'icons/mob/simple/alien.dmi'
	icon_state = "claw"
	parent_organ = "head"
	nymph_chance = 0

/obj/item/organ/internal/diona/node/process()
	if(isnull(owner) || !is_working())
		return
	if(!isturf(owner.loc)) // It's dark in here.
		return
	var/turf/T = owner.loc
	var/light_amount = T.get_lumcount() * 10
	owner.nutrition = clamp(owner.nutrition + light_amount, 0, MAX_ABSORBED_NUTRITION)
	owner.shock_stage = max(owner.shock_stage - light_amount, 0)

/*
 * Diona Limbs
 */
/obj/item/organ/external/chest/diona
	name = "core trunk"
	display_name = "core trunk"
	max_damage = 200
	nymph_chance = 50

/obj/item/organ/external/groin/diona
	name = "fork"
	display_name = "fork"
	max_damage = 100
	nymph_chance = 50

/obj/item/organ/external/head/diona
	max_damage = 50
	nymph_chance = 50

/obj/item/organ/external/l_arm/diona
	name = "left upper tendril"
	display_name = "left upper tendril"
	max_damage = 35
	nymph_chance = 50

/obj/item/organ/external/r_arm/diona
	name = "right upper tendril"
	display_name = "right upper tendril"
	max_damage = 35
	nymph_chance = 50

/obj/item/organ/external/l_leg/diona
	name = "left lower tendril"
	display_name = "left lower tendril"
	max_damage = 35
	nymph_chance = 50

/obj/item/organ/external/r_leg/diona
	name = "right lower tendril"
	display_name = "right lower tendril"
	max_damage = 35
	nymph_chance = 50

/obj/item/organ/external/l_foot/diona
	max_damage = 20
	nymph_chance = 50

/obj/item/organ/external/r_foot/diona
	max_damage = 20
	nymph_chance = 50

/obj/item/organ/external/l_hand/diona
	name = "left grasper"
	display_name = "left grasper"
	nymph_chance = 50

/obj/item/organ/external/r_hand/diona
	name = "right grasper"
	display_name = "right grasper"
	nymph_chance = 50

//GOLEM ORGANS.
/obj/item/organ/internal/brain/golem
	name = "golem chem"
	desc = "A tightly furled roll of paper, covered with indecipherable runes."
	icon = 'icons/obj/wizard.dmi'
	icon_state = "scroll"

//SYNTHETIC ORGANS.
/obj/item/organ/internal/brain/circuit
	name = /obj/item/mmi/digital/robot::name
	desc = /obj/item/mmi/digital/robot::desc
	icon = /obj/item/mmi/digital/robot::icon
	icon_state = /obj/item/mmi/digital/robot::icon_state
	digital_type = /obj/item/mmi/digital/robot

/obj/item/organ/internal/brain/positronic
	name = /obj/item/mmi/digital/positronic::name
	desc = /obj/item/mmi/digital/positronic::desc
	icon = /obj/item/mmi/digital/positronic::icon
	icon_state = /obj/item/mmi/digital/positronic::icon_state
	digital_type = /obj/item/mmi/digital/positronic

//SLIME PERSON ORGANS.
/obj/item/organ/internal/brain/slime
	name = "slime core"
	desc = "A complex, organic knot of jelly and crystalline particles."
	icon = 'icons/mob/simple/slimes.dmi'
	icon_state = "green slime extract"

/*
//CORTICAL BORER ORGANS.
/obj/item/organ/internal/borer
	name = "cortical borer"
	parent_organ = "head"

/obj/item/organ/internal/borer/process()
	// Borer husks regenerate health, feel no pain, and are resistant to stuns and brainloss.
	for(var/chem in list("tricordrazine","tramadol","hyperzine","alkysine"))
		if(owner.reagents.get_reagent_amount(chem) < 3)
			owner.reagents.add_reagent(chem, 5)

	// They're also super gross and ooze ichor.
	if(prob(5))
		var/obj/effect/decal/cleanable/blood/splatter/goo = new /obj/effect/decal/cleanable/blood/splatter(GET_TURF(owner))
		goo.name = "husk ichor"
		goo.desc = "It's thick and stinks of decay."
		goo.basecolor = "#412464"
		goo.update_icon()

/obj/item/organ/borer
	name = "cortical borer"
	icon = 'icons/obj/objects.dmi'
	icon_state = "borer"
	desc = "A disgusting space slug."

/obj/item/organ/borer/removed(var/mob/living/target,var/mob/living/user)
	..()

	var/mob/living/simple/borer/B = target.has_brain_worms()
	if(B)
		B.leave_host()
		B.ckey = target.ckey

	spawn(0)
		del(src)
*/

//XENOMORPH ORGANS
/obj/item/organ/internal/xenos
	name = "xeno organ"
	desc = "It smells like an accident in a chemical factory."
	icon_state = "xeno_node"

/obj/item/organ/internal/xenos/eggsac
	name = "egg sac"
	organ_tag = "egg sac"
	icon_state = "xeno_egg_sac"
	parent_organ = "chest"

/obj/item/organ/internal/xenos/plasmavessel
	name = "plasma vessel"
	organ_tag = "plasma vessel"
	icon_state = "xeno_plasma_vessel"
	parent_organ = "chest"
	var/stored_plasma = 0
	var/max_plasma = 500

/obj/item/organ/internal/xenos/plasmavessel/queen
	name = "bloated plasma vessel"
	stored_plasma = 200
	max_plasma = 500

/obj/item/organ/internal/xenos/plasmavessel/sentinel
	stored_plasma = 100
	max_plasma = 250

/obj/item/organ/internal/xenos/plasmavessel/hunter
	name = "tiny plasma vessel"
	stored_plasma = 100
	max_plasma = 150

/obj/item/organ/internal/xenos/acidgland
	name = "acid gland"
	organ_tag = "acid gland"
	icon_state = "xeno_acid_gland"
	parent_organ = "head"

/obj/item/organ/internal/xenos/hivenode
	name = "hive node"
	organ_tag = "hive node"
	parent_organ = "chest"

/obj/item/organ/internal/xenos/resinspinner
	name = "resin spinner"
	organ_tag = "resin spinner"
	parent_organ = "head"