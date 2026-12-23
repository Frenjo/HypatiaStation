/*
 * Monkey
 */
/decl/gene/monkey
	name = "Monkey"

/decl/gene/monkey/New()
	. = ..()
	block = GLOBL.dna_data.monkey_block

/decl/gene/monkey/can_activate(mob/M, flags)
	return ishuman(M) || isprimitive(M)

/decl/gene/monkey/activate(mob/living/M, connected, flags)
	if(!ishuman(M) || M.is_lesser_form())
		//testing("Cannot monkey-ify [M], type is [M.type].")
		return
	if(isnotnull(connected))
		make_monkey(M, connected)
		return
	spawn(0) // The animation takes a while, so this can't hold up whatever is checking our genes.
		make_monkey(M)

/decl/gene/monkey/proc/make_monkey(mob/living/carbon/human/person, obj/machinery/dna_scannernew/scanner)
	var/mob/living/carbon/primitive/new_body = person.monkeyise(instant = isnotnull(scanner))
	if(isnull(new_body))
		return
	new_body.take_overall_damage(40, 0)
	new_body.adjustToxLoss(20)
	scanner?.occupant = new_body

/decl/gene/monkey/deactivate(mob/living/M, connected, flags)
	if(!M.is_lesser_form())
		//testing("Cannot humanise [M], type is [M.type].")
		return
	if(isnotnull(connected))
		make_human(M, connected)
		return
	spawn(0)
		make_human(M)

/decl/gene/monkey/proc/make_human(mob/living/carbon/primitive/monkey, obj/machinery/dna_scannernew/scanner)
	var/mob/living/carbon/human/new_body = monkey.humanise(instant = isnotnull(scanner))
	if(isnotnull(new_body))
		scanner?.occupant = new_body