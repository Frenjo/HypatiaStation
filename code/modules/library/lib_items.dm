/* Library Items
 *
 * Contains:
 *		Bookcase
 *		Book
 *		Barcode Scanner
 */

/*
 * Bookcase
 */
/obj/structure/bookcase
	name = "bookcase"
	icon = 'icons/obj/library.dmi'
	icon_state = "book-0"
	anchored = TRUE
	density = TRUE
	opacity = TRUE

/obj/structure/bookcase/initialise()
	. = ..()
	add_component(/datum/component/renameable, "%NAME% (%LABEL%)", MAX_MESSAGE_LEN)
	for(var/obj/item/I in loc)
		if(istype(I, /obj/item/book))
			I.forceMove(src)
	update_icon()

/obj/structure/bookcase/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/book))
		user.drop_item()
		I.forceMove(src)
		update_icon()
		return TRUE

	return ..()

/obj/structure/bookcase/attack_hand(mob/user)
	if(length(contents))
		var/obj/item/book/choice = input(user, "Which book would you like to remove from the shelf?") in contents
		if(choice)
			if(!usr.canmove || usr.stat || usr.restrained() || !in_range(loc, usr))
				return
			if(ishuman(user))
				if(!user.get_active_hand())
					user.put_in_hands(choice)
			else
				choice.forceMove(GET_TURF(src))
			update_icon()

/obj/structure/bookcase/ex_act(severity)
	switch(severity)
		if(EX_ACT_DEVASTATING)
			for(var/obj/item/book/b in contents)
				qdel(b)
			qdel(src)
			return
		if(EX_ACT_HEAVY)
			for(var/obj/item/book/b in contents)
				if(prob(50))
					b.forceMove(GET_TURF(src))
				else qdel(b)
			qdel(src)
			return
		if(EX_ACT_LIGHT)
			if(prob(50))
				for(var/obj/item/book/b in contents)
					b.forceMove(GET_TURF(src))
				qdel(src)
			return
		else
	return

/obj/structure/bookcase/update_icon()
	if(length(contents) < 5)
		icon_state = "book-[length(contents)]"
	else
		icon_state = "book-5"


/obj/structure/bookcase/manuals/medical
	name = "Medical Manuals bookcase"

/obj/structure/bookcase/manuals/medical/initialise()
	. = ..()
	new /obj/item/book/manual/medical_cloning(src)
	new /obj/item/book/manual/medical_diagnostics_manual(src)
	new /obj/item/book/manual/medical_diagnostics_manual(src)
	new /obj/item/book/manual/medical_diagnostics_manual(src)
	update_icon()

/obj/structure/bookcase/manuals/engineering
	name = "Engineering Manuals bookcase"

/obj/structure/bookcase/manuals/engineering/initialise()
	. = ..()
	new /obj/item/book/manual/engineering_construction(src)
	new /obj/item/book/manual/engineering_particle_accelerator(src)
	new /obj/item/book/manual/engineering_hacking(src)
	new /obj/item/book/manual/engineering_guide(src)
	new /obj/item/book/manual/atmospipes(src)
	new /obj/item/book/manual/engineering_singularity_safety(src)
	new /obj/item/book/manual/evaguide(src)
	update_icon()

/obj/structure/bookcase/manuals/research_and_development
	name = "R&D Manuals bookcase"

/obj/structure/bookcase/manuals/research_and_development/initialise()
	. = ..()
	new /obj/item/book/manual/research_and_development(src)
	update_icon()

/*
 * Book
 */
/obj/item/book
	name = "book"
	icon = 'icons/obj/library.dmi'
	icon_state ="book"
	throw_speed = 1
	throw_range = 5
	w_class = WEIGHT_CLASS_NORMAL //upped to three because books are, y'know, pretty big. (and you could hide them inside eachother recursively forever)
	attack_verb = list("bashed", "whacked", "educated")
	var/dat			 	// Actual page content
	var/due_date = 0	// Game time in 1/10th seconds
	var/author		 	// Who wrote the thing, can be changed by pen or PC. It is not automatically assigned
	var/unique = FALSE	// FALSE - Normal book, TRUE - Should not be treated as normal book, unable to be copied, unable to be modified
	var/title		 	// The real name of the book.
	var/carved = FALSE	 // Has the book been hollowed out for use as a secret storage item?
	var/obj/item/store	//What's in the book?

/obj/item/book/get_examine_text(mob/user)
	. = ..()
	if(!unique && !carved)
		. += SPAN_INFO("Its title, contents and author can be changed with a pen.")

/obj/item/book/attack_self(mob/user)
	if(carved)
		if(store)
			to_chat(user, SPAN_NOTICE("[store] falls out of [title]!"))
			store.forceMove(GET_TURF(src))
			store = null
			return
		else
			to_chat(user, SPAN_NOTICE("The pages of [title] have been cut out!"))
			return
	if(src.dat)
		if(!user.can_read())
			to_chat(user, SPAN_WARNING("[title] is full of unintelligible symbols!"))
			return
		SHOW_BROWSER(user, "<TT><I>Penned by [author].</I></TT> <BR>" + "[dat]", "window=book")
		user.visible_message("[user] opens a book titled \"[src.title]\" and begins reading intently.")
		onclose(user, "book")
	else
		to_chat(user, "This book is completely blank!")

/obj/item/book/attack_tool(obj/item/tool, mob/user)
	if(iswirecutter(tool) && !carved)
		var/decl/tool/wirecutters/wirecutters = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(wirecutters.do_job(tool, user, src, 3 SECONDS, SPAN_NOTICE("You begin to carve out [title].")) && !carved)
			carve_out(user)
		return TRUE

	return ..()

/obj/item/book/attack_by(obj/item/I, mob/user)
	if(carved)
		if(I.storage?.use_to_pickup || isrobot(user)) // Cyborgs can't let go of their modules.
			return ..()
		if(isnotnull(store))
			to_chat(user, SPAN_NOTICE("There's already something in [title]!"))
		else if(I.w_class < 3)
			user.drop_item()
			I.forceMove(src)
			store = I
			to_chat(user, SPAN_NOTICE("You put [I] in [title]."))
		else
			to_chat(user, SPAN_NOTICE("[I] won't fit in [title]."))
		return TRUE

	if(istype(I, /obj/item/pen))
		if(!user.can_write())
			return TRUE
		if(unique)
			to_chat(user, "These pages don't seem to take the ink well. Looks like you can't modify it.")
			return TRUE
		var/choice = input(user, "What would you like to change?") in list("Title", "Contents", "Author", "Cancel")
		switch(choice)
			if("Title")
				var/newtitle = reject_bad_text(stripped_input(user, "Write a new title:"))
				if(!newtitle)
					to_chat(user, "The title is invalid.")
				else
					name = newtitle
					title = newtitle
			if("Contents")
				var/content = strip_html(input(user, "Write your book's contents (HTML NOT allowed):"), 8192)
				if(!content)
					to_chat(user, "The content is invalid.")
				else
					dat += content
			if("Author")
				var/newauthor = stripped_input(user, "Write the author's name:")
				if(!newauthor)
					to_chat(user, "The name is invalid.")
				else
					author = newauthor
		return TRUE

	if(istype(I, /obj/item/barcodescanner))
		var/obj/item/barcodescanner/scanner = I
		if(isnull(scanner.computer))
			to_chat(user, "[I]'s screen flashes: 'No associated computer found!'")
			return TRUE
		scanner.book = src
		switch(scanner.mode)
			if(0)
				to_chat(user, "[I]'s screen flashes: 'Book stored in buffer.'")
			if(1)
				scanner.computer.buffer_book = name
				to_chat(user, "[I]'s screen flashes: 'Book stored in buffer. Book title stored in associated computer buffer.'")
			if(2)
				for(var/datum/borrowbook/b in scanner.computer.checkouts)
					if(b.bookname == name)
						scanner.computer.checkouts.Remove(b)
						to_chat(user, "[I]'s screen flashes: 'Book stored in buffer. Book has been checked in.'")
						return TRUE
				to_chat(user, "[I]'s screen flashes: 'Book stored in buffer. No active check-out record found for current title.'")
			if(3)
				if(src in scanner.computer.inventory)
					to_chat(user, "[I]'s screen flashes: 'Book stored in buffer. Title already present in inventory, aborting to avoid duplicate entry.'")
					return TRUE
				scanner.computer.inventory.Add(src)
				to_chat(user, "[I]'s screen flashes: 'Book stored in buffer. Title added to general inventory.'")
		return TRUE

	if(istype(I, /obj/item/kitchenknife))
		to_chat(user, SPAN_NOTICE("You begin to carve out [title]."))
		if(do_after(user, 3 SECONDS, src, bar_over_user = TRUE) && !GC_DESTROYED(src) && !carved)
			carve_out(user)
		return TRUE

	return ..()

/obj/item/book/proc/carve_out(mob/user)
	to_chat(user, SPAN_NOTICE("You carve out the pages from [title]! You didn't want to read it anyway."))
	carved = TRUE


/*
 * Barcode Scanner
 */
/obj/item/barcodescanner
	name = "barcode scanner"
	icon = 'icons/obj/library.dmi'
	icon_state ="scanner"
	throw_speed = 1
	throw_range = 5
	w_class = WEIGHT_CLASS_TINY
	var/obj/machinery/librarycomp/computer // Associated computer - Modes 1 to 3 use this
	var/obj/item/book/book	 //  Currently scanned book
	var/mode = 0 					// 0 - Scan only, 1 - Scan and Set Buffer, 2 - Scan and Attempt to Check In, 3 - Scan and Attempt to Add to Inventory

/obj/item/barcodescanner/attack_self(mob/user)
	mode += 1
	if(mode > 3)
		mode = 0
	to_chat(user, "[src] Status Display:")
	var/modedesc
	switch(mode)
		if(0)
			modedesc = "Scan book to local buffer."
		if(1)
			modedesc = "Scan book to local buffer and set associated computer buffer to match."
		if(2)
			modedesc = "Scan book to local buffer, attempt to check in scanned book."
		if(3)
			modedesc = "Scan book to local buffer, attempt to add book to general inventory."
		else
			modedesc = "ERROR"
	to_chat(user, " - Mode [mode] : [modedesc]")
	if(src.computer)
		to_chat(user, "<font color=green>Computer has been associated with this unit.</font>")
	else
		to_chat(user, "<font color=red>No associated computer found. Only local scans will function properly.</font>")
	to_chat(user, "<br>")