// These may have some say.dm bugs regarding understanding common,
// might be worth adapting the bugs into a feature and using these
// subtypes as a basis for non-common-speaking alien foreigners. ~ Z

/mob/living/carbon/human/dummy
	real_name = "Test Dummy"

/mob/living/carbon/human/dummy/New()
	. = ..()
	add_trait(/decl/trait/godmode, /mob/living/carbon/human/dummy)

/mob/living/carbon/human/dummy/mannequin/New()
	. = ..()
	GLOBL.mob_list.Remove(src)
	GLOBL.dead_mob_list.Remove(src)
	GLOBL.living_mob_list.Remove(src)
	delete_inventory()

/mob/living/carbon/human/soghun/New(new_loc)
	h_style = "Soghun Horns"
	..(new_loc, /decl/species/soghun)

/mob/living/carbon/human/tajaran/New(new_loc)
	h_style = "Tajaran Ears"
	..(new_loc, /decl/species/tajaran)

/mob/living/carbon/human/skrell/New(new_loc)
	h_style = "Skrell Male Tentacles"
	..(new_loc, /decl/species/skrell)

/mob/living/carbon/human/machine/New(new_loc)
	h_style = "blue IPC screen"
	..(new_loc, /decl/species/machine)

/mob/living/carbon/human/vox/New(new_loc)
	h_style = "Short Vox Quills"
	..(new_loc, /decl/species/vox)

/mob/living/carbon/human/voxarmalis/New(new_loc)
	h_style = "Bald"
	..(new_loc, /decl/species/vox/armalis)

/mob/living/carbon/human/diona/New(new_loc)
	h_style = "Bald"
	..(new_loc, /decl/species/diona)

/mob/living/carbon/human/obsedai/New(new_loc)
	h_style = "Bald"
	..(new_loc, /decl/species/obsedai)

/mob/living/carbon/human/plasmalin/New(new_loc)
	h_style = "Bald"
	..(new_loc, /decl/species/plasmalin)