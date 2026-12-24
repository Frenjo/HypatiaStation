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

/mob/living/carbon/human/monkey
	name = "monkey"
	voice_name = "monkey"

	var/list/uni_append = list(0x12C, 0x4E2) // Small appearance modifier for different species, used as the last blocks of its unique identifiers.

/mob/living/carbon/human/monkey/New(new_loc, new_species = /decl/species/monkey)
	if(name == initial(name)) // Anything with its own name keeps it.
		name = "[name] ([rand(1, 1000)])"
	real_name = name
	h_style = "Bald"
	gender = pick(MALE, FEMALE)

	dna = new /datum/dna(null)
	dna.ResetSE()
	dna.ResetUI()
	dna.unique_enzymes = md5(name)
	dna.SetSEState(GLOBL.dna_data.monkey_block, 1)
	dna.SetSEValueRange(GLOBL.dna_data.monkey_block, 0xDAC, 0xFFF)
	dna.SetUIState(DNA_UI_GENDER, gender != MALE, 1)
	for(var/b in 1 to length(uni_append))
		dna.SetUIValue(DNA_UI_LENGTH - (length(uni_append) - b), uni_append[b], 1)
	dna.UpdateUI()
	active_genes.Add(/decl/gene/monkey) // Otherwise nothing would happen when it's switched off.
	..(new_loc, new_species)

// The bar's own monkey, dressed for the job.
/mob/living/carbon/human/monkey/punpun/New(new_loc)
	name = "Pun Pun"
	..(new_loc)
	equip_to_slot_or_del(new /obj/item/clothing/under/waiter(src), SLOT_ID_WEAR_UNIFORM)

/mob/living/carbon/human/monkey/farwa
	name = "farwa"
	voice_name = "farwa"
	uni_append = list(0x0A0, 0xE00) // 0A0E00

/mob/living/carbon/human/monkey/farwa/New(new_loc)
	..(new_loc, /decl/species/monkey/farwa)

/mob/living/carbon/human/monkey/neaera
	name = "neaera"
	voice_name = "neaera"
	uni_append = list(0x01C, 0xC92) // 01CC92

/mob/living/carbon/human/monkey/neaera/New(new_loc)
	..(new_loc, /decl/species/monkey/neaera)

/mob/living/carbon/human/monkey/stok
	name = "stok"
	voice_name = "stok"
	uni_append = list(0x044, 0xC5D) // 044C5D

/mob/living/carbon/human/monkey/stok/New(new_loc)
	..(new_loc, /decl/species/monkey/stok)