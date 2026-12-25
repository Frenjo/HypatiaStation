//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:32

var/cultwords = list()
var/runedec = 0
var/engwords = list(
	"travel", "blood", "join", "hell", "destroy",
	"technology", "self", "see", "other", "hide"
)

/client/proc/check_words() // -- Urist
	set category = PANEL_SPECIAL_VERBS
	set name = "Check Rune Words"
	set desc = "Check the rune-word meaning"

	if(!cultwords["travel"])
		runerandom()
	for(var/word in engwords)
		to_chat(usr, "[cultwords[word]] is [word]")

/proc/runerandom() //randomizes word meaning
	var/list/runewords = list("ire", "ego", "nahlizet", "certum", "veri", "jatkaa", "mgar", "balaq", "karazet", "geeri") //"orkan" and "allaq" removed.
	for(var/word in engwords)
		cultwords[word] = pick(runewords)
		runewords -= cultwords[word]

/obj/item/tome
	name = "arcane tome"
	icon = 'icons/obj/weapons/weapons.dmi'
	icon_state ="tome"
	throw_speed = 1
	throw_range = 5
	w_class = WEIGHT_CLASS_SMALL
	var/list/words = list(
		"ire" = "ire",
		"ego" = "ego",
		"nahlizet" = "nahlizet",
		"certum" = "certum",
		"veri" = "veri",
		"jatkaa" = "jatkaa",
		"balaq" = "balaq",
		"mgar" = "mgar",
		"karazet" = "karazet",
		"geeri" = "geeri"
	)
	hostile_use = TRUE

// Returns the page that describes every rune, which is the same for every tome.
/obj/item/tome/proc/get_scriptures()
	var/static/scriptures = null
	if(isnotnull(scriptures))
		return scriptures

	var/contents = ""
	var/descriptions = ""
	for_no_type_check(var/decl/blood_rune/rune, get_ordered_decls(/decl/blood_rune, "tome_order"))
		contents += "<b>[rune.tome_name]: </b>[rune.get_tome_words()]<br>"
		descriptions += "<h3>[rune.tome_heading || rune.tome_name]</h3>[rune.tome_description]<br>"

	scriptures = {"<html>
		<head>
		<style>
		h1 {font-size: 25px; margin: 15px 0px 5px;}
		h2 {font-size: 20px; margin: 15px 0px 5px;}
		li {margin: 2px 0px 2px 15px;}
		ul {list-style: none; margin: 5px; padding: 0px;}
		ol {margin: 5px; padding: 0px 15px;}
		</style>
		</head>
		<body>
		<h1>The scriptures of Nar-Sie, The One Who Sees, The Geometer of Blood.</h1>

		<i>The book is written in an unknown dialect, there are lots of pictures of various complex geometric shapes. You find some notes in english that give you basic understanding of the many runes written in the book. The notes give you an understanding what the words for the runes should be. However, you do not know how to write all these words in this dialect.</i><br>
		<i>Below is the summary of the runes.</i> <br>
		<h2>Contents</h2>
		<p>[contents]</p>
		<h2>Rune Descriptions</h2>
		[descriptions]
		</body>
		</html>
	"}
	return scriptures

// Returns the page where cultists keep track of what they think each word means.
/obj/item/tome/proc/get_notes()
	. = "<br><b>Word translation notes</b> <br>"
	for(var/i in 1 to length(words))
		. += "[words[i]] is <a href='byond://?src=\ref[src];number=[i];action=change'>[words[words[i]]]</A> <A href='byond://?src=\ref[src];number=[i];action=clear'>Clear</A><BR>"

/obj/item/tome/can_handle_topic(mob/user)
	. = ..()
	if(!.)
		return
	if(loc != user)
		return FALSE
	if(user.stat || user.restrained())
		return FALSE

/obj/item/tome/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	var/number = topic.get_num("number")
	switch(topic.get_str("action"))
		if("clear")
			words[words[number]] = words[number]
		if("change")
			words[words[number]] = input(user, "Enter the translation for [words[number]]", "Word notes") in engwords
			for (var/w in words)
				if((words[w] == words[words[number]]) && (w != words[number]))
					words[w] = w

	SHOW_BROWSER(user, get_notes(), "window=notes")

/obj/item/tome/attack(mob/living/M, mob/living/user)
	M.attack_log += "\[[time_stamp()]\] <font color='orange'>Has had the [name] used on him by [user.name] ([user.ckey])</font>"
	user.attack_log += "\[[time_stamp()]\] <font color='red'>Used [name] on [M.name] ([M.ckey])</font>"
	msg_admin_attack("[user.name] ([user.ckey]) used [name] on [M.name] ([M.ckey]) (<A href='byond://?_src_=holder;adminplayerobservecoodjump=1;X=[user.x];Y=[user.y];Z=[user.z]'>JMP</a>)")

	if(istype(M, /mob/dead))
		M.invisibility = 0
		user.visible_message(
			SPAN_WARNING("[user] drags the ghost to our plane of reality!"),
			SPAN_WARNING("You drag the ghost to our plane of reality!")
		)
		return
	if(!istype(M))
		return
	if(!iscultist(user))
		return ..()
	if(iscultist(M))
		return
	M.take_organ_damage(0, rand(5, 20)) //really lucky - 5 hits for a crit
	M.visible_message(SPAN_DANGER("[user] beats [M] with the arcane tome!")) // This is visible from M for consistency with other attacks.
	to_chat(user, SPAN_WARNING("You feel searing heat inside!")) // This has always confused me. Why does the person DOING the beating feel searing heat?

/obj/item/tome/attack_self(mob/living/user)
	if(!user.canmove || user.stat || user.restrained())
		return

	if(!cultwords["travel"])
		runerandom()
	if(!iscultist(user))
		to_chat(user, "The book seems full of illegible scribbles. Is this a joke?")
		return
	if(!isturf(user.loc))
		to_chat(user, SPAN_WARNING("You do not have enough space to write a proper rune."))
		return
	if(length(GLOBL.rune_list) >= 26 + runedec + length(get_antagonists(/decl/special_role/cultist))) //including the useless rune at the secret room, shouldn't count against the limit of 25 runes - Urist
		alert(user, "The cloth of reality can't take that much of a strain. Remove some runes first!")
		return

	var/choice = alert(user, "You open the tome", , "Read it", "Scribe a rune", "Notes")
	if(user.get_active_hand() != src)
		return
	switch(choice)
		if("Read it")
			SHOW_BROWSER(user, get_scriptures(), "window=Arcane Tome")
		if("Notes")
			SHOW_BROWSER(user, get_notes(), "window=notes")
		if("Scribe a rune")
			scribe_rune(user)

/obj/item/tome/proc/scribe_rune(mob/living/user)
	var/word1 = choose_word(user, "Write your first rune:")
	var/word2 = choose_word(user, "Write your second rune:")
	var/word3 = choose_word(user, "Write your third rune:")
	if(user.get_active_hand() != src)
		return

	visible_message(
		SPAN_WARNING("[user] slices open a finger and begins to chant and paint symbols on the floor."),
		SPAN_WARNING("You hear chanting.")
	)
	to_chat(user, SPAN_WARNING("You slice open one of your fingers and begin drawing a rune on the floor whilst chanting the ritual that binds your life essence with the dark arcane energies flowing through the surrounding world."))
	user.take_overall_damage((rand(9) + 1) / 10) // 0.1 to 1.0 damage
	if(!do_after(user, 50) || user.get_active_hand() != src)
		return

	to_chat(user, SPAN_WARNING("You finish drawing the arcane markings of the Geometer."))
	draw_rune(user, word1, word2, word3)

// Cultists choose from what they think the words mean, so this returns the real word behind it.
/obj/item/tome/proc/choose_word(mob/living/user, message)
	var/list/meanings = list()
	for(var/word in words)
		meanings[words[word]] = word
	return meanings[input(user, message, "Rune Scribing") in meanings]

/obj/item/tome/proc/draw_rune(mob/living/carbon/user, word1, word2, word3)
	var/obj/effect/rune/blood/rune = new /obj/effect/rune/blood(user.loc)
	rune.set_words(word1, word2, word3)
	rune.check_icon()
	if(iscarbon(user))
		rune.blood_DNA = list()
		rune.blood_DNA[user.dna.unique_enzymes] = user.dna.b_type

/obj/item/tome/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/tome)) // sanity check to prevent a runtime error
		var/obj/item/tome/tome = I
		if(alert(user, "Copy the runes from your tome?", , "Copy", "Cancel") != "Copy")
			return TRUE
		for(var/w in words)
			words[w] = tome.words[w]
		to_chat(user, "You copy the translation notes from your tome.")
		return TRUE

	return ..()

/obj/item/tome/get_examine_text(mob/user)
	. = ..()
	if(!iscultist(user))
		. += "An old, dusty tome with frayed edges and a sinister looking cover."
	else
		. += SPAN_WARNING("The scriptures of Nar-Sie, The One Who Sees, The Geometer of Blood. Contains the details of every ritual his followers could think of. Most of these are useless, though.")

/obj/item/tome/imbued //admin tome, spawns working runes without waiting
	var/cultistsonly = 1

/obj/item/tome/imbued/attack_self(mob/living/user)
	if(cultistsonly && !iscultist(user))
		return
	if(!isturf(user.loc))
		to_chat(user, SPAN_WARNING("You do not have enough space to write a proper rune."))
		return
	if(!cultwords["travel"])
		runerandom()

	var/list/choices = list()
	for_no_type_check(var/decl/blood_rune/listed_rune, get_ordered_decls(/decl/blood_rune, "tome_order"))
		choices[listed_rune.name] = listed_rune
	var/decl/blood_rune/rune = choices[input(user, "Choose a rune to scribe", "Rune Scribing") in choices] //not cancellable.
	if(isnull(rune))
		return

	var/list/rune_words = list()
	for(var/word in rune.words)
		rune_words += cultwords[word]
	if(rune.has_destination)
		rune_words += input(user, "Select the last rune", "Rune Scribing") in words
	draw_rune(user, rune_words[1], rune_words[2], rune_words[3])