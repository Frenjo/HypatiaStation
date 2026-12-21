/decl/blood_rune/manifest
	name = "manifest"
	words = list("blood", "see", "travel")
	incantation = "Gal'h'rfikk harfrandid mud%gib!"

	tome_order = 12
	tome_name = "Ghost Manifest"
	tome_heading = "Manifest a ghost"
	tome_description = "Unlike the Raise Dead rune, this rune does not require any special preparations or vessels. Instead of using full lifeforce of a sacrifice, it will drain YOUR lifeforce. Stand on the rune and invoke it. If theres a ghost standing over the rune, it will materialise, and will live as long as you dont move off the rune or die. You can put a paper with a name on the rune to make the new body look like that person."

/decl/blood_rune/manifest/invoke(mob/living/user, obj/effect/rune/blood/source)
	if(user.loc != source.loc)
		fizzle(user, source)
		return
	var/mob/dead/ghost/spirit = find_spirit(source.loc)
	if(isnull(spirit) || jobban_isbanned(spirit, /decl/special_role/cultist::ban_name))
		fizzle(user, source)
		return

	chant(user, source)
	var/mob/living/carbon/human/dummy/D = new /mob/living/carbon/human/dummy(source.loc)
	user.visible_message(
		SPAN_WARNING("A shape forms in the center of the rune. A shape of... a man."),
		SPAN_WARNING("A shape forms in the center of the rune. A shape of... a man."),
		SPAN_WARNING("You hear liquid flowing.")
	)
	D.real_name = "[pick(GLOBL.first_names_male)] [pick(GLOBL.last_names)]"
	for(var/obj/item/paper/P in source.loc)
		if(P.info)
			D.real_name = copytext(P.info, findtext(P.info, ">") + 1, findtext(P.info, "<", 2))
			break
	D.universal_speak = 1
	D.remove_trait(/decl/trait/godmode, /mob/living/carbon/human/dummy)
	D.s_tone = 35
	D.b_eyes = 200
	D.r_eyes = 200
	D.g_eyes = 200
	D.underwear = 0

	D.key = spirit.key

	var/decl/special_role/cultist/cultist_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
	cultist_role.convert(D.mind)
	show_allegiance(D)

	// They only last for as long as somebody is feeding the rune.
	while(!GC_DESTROYED(source) && !GC_DESTROYED(user) && user.stat == CONSCIOUS && isnotnull(user.client) && user.loc == source.loc)
		user.take_organ_damage(1, 0)
		sleep(30)
	if(!GC_DESTROYED(D))
		D.visible_message(
			SPAN_WARNING("[D] slowly dissipates into dust and bones."),
			SPAN_WARNING("You feel pain, as bonds formed between your soul and this homunculus break."),
			SPAN_WARNING("You hear a faint rustle.")
		)
		D.dust()