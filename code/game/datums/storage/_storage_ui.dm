/*
 * Storage UI
 *
 * The window which shows what's inside of a storage datum to whoever has it open.
 */
/datum/storage_ui
	var/datum/storage/storage // The storage which this is showing the contents of.

	var/list/is_seeing = list() // List of mobs which are currently seeing the contents of the storage.
	var/atom/movable/screen/storage/boxes = null
	var/atom/movable/screen/close/closer = null

/datum/storage_ui/New(datum/storage/new_storage)
	. = ..()
	storage = new_storage

	boxes = new /atom/movable/screen/storage()
	boxes.name = "storage"
	boxes.master = storage.holder
	boxes.icon_state = "block"
	boxes.screen_loc = "7,7 to 10,8"

	closer = new /atom/movable/screen/close()
	closer.master = storage.holder
	closer.icon_state = "x"
	update_layout()

/datum/storage_ui/Destroy()
	QDEL_NULL(boxes)
	QDEL_NULL(closer)
	is_seeing.Cut()
	storage = null
	return ..()

/datum/storage_ui/proc/show_to(mob/user)
	var/list/contents = storage.get_displayed_contents()
	user.client.screen.Remove(boxes)
	user.client.screen.Remove(closer)
	user.client.screen.Remove(contents)
	user.client.screen.Add(boxes)
	user.client.screen.Add(closer)
	user.client.screen.Add(contents)
	user.s_active = storage
	is_seeing |= user

/datum/storage_ui/proc/hide_from(mob/user)
	if(isnull(user.client))
		return
	user.client.screen.Remove(boxes)
	user.client.screen.Remove(closer)
	user.client.screen.Remove(storage.get_displayed_contents())
	if(user.s_active == storage)
		user.s_active = null
	is_seeing.Remove(user)

// Returns everyone who is still looking at this, and forgets about anyone who isn't.
/datum/storage_ui/proc/get_viewers()
	RETURN_TYPE(/list)

	var/list/viewers = list()
	for(var/mob/M in is_seeing)
		if(M.s_active == storage && isnotnull(M.client))
			viewers |= M
		else
			is_seeing.Remove(M)
	return viewers

//This proc determines the size of the inventory to be displayed. Please touch it only if you know what you're doing.
/datum/storage_ui/proc/update_layout()
	var/adjusted_contents = length(storage.get_displayed_contents())

	//Numbered contents display
	var/list/datum/numbered_display/numbered_contents
	if(storage.display_contents_with_number)
		numbered_contents = get_numbered_contents()
		adjusted_contents = length(numbered_contents)

	var/row_num = 0
	var/col_count = min(7, storage.storage_slots) - 1
	if(adjusted_contents > 7)
		row_num = round((adjusted_contents - 1) / 7) // 7 is the maximum allowed width.
	standard_orient_objs(row_num, col_count, numbered_contents)

// Groups the contents by type.
/datum/storage_ui/proc/get_numbered_contents()
	RETURN_TYPE(/list/datum/numbered_display)

	. = list()
	for(var/obj/item/I in storage.get_displayed_contents())
		var/found = FALSE
		for(var/datum/numbered_display/ND in .)
			if(ND.sample_object.type == I.type)
				ND.number++
				found = TRUE
				break
		if(!found)
			. += new /datum/numbered_display(I)

//This proc draws out the inventory and places the items on it. tx and ty are the upper left tile and mx, my are the bottom right.
//The numbers are calculated from the bottom-left The bottom-left slot being 1,1.
/datum/storage_ui/proc/orient_objs(tx, ty, mx, my)
	var/cx = tx
	var/cy = ty
	boxes.screen_loc = "[tx]:,[ty] to [mx],[my]"
	for(var/obj/O in storage.get_displayed_contents())
		O.screen_loc = "[cx],[cy]"
		O.layer_to_hud()
		cx++
		if(cx > mx)
			cx = tx
			cy--
	closer.screen_loc = "[mx + 1],[my]"

//This proc draws out the inventory and places the items on it. It uses the standard position.
/datum/storage_ui/proc/standard_orient_objs(rows, cols, list/obj/item/display_contents)
	var/cx = 4
	var/cy = 2 + rows
	boxes.screen_loc = "4:16,2:16 to [4 + cols]:16,[2 + rows]:16"

	if(storage.display_contents_with_number)
		for(var/datum/numbered_display/ND in display_contents)
			ND.sample_object.screen_loc = "[cx]:16,[cy]:16"
			ND.sample_object.maptext = "<font color='white'>[(ND.number > 1)? "[ND.number]" : ""]</font>"
			ND.sample_object.layer_to_hud()
			cx++
			if(cx > (4 + cols))
				cx = 4
				cy--
	else
		for(var/obj/O in storage.get_displayed_contents())
			O.screen_loc = "[cx]:16,[cy]:16"
			O.maptext = ""
			O.layer_to_hud()
			cx++
			if(cx > (4 + cols))
				cx = 4
				cy--
	closer.screen_loc = "[4 + cols + 1]:16,2:16"

/datum/numbered_display
	var/obj/item/sample_object
	var/number

/datum/numbered_display/New(obj/item/sample)
	if(!istype(sample))
		qdel(src)
	sample_object = sample
	number = 1