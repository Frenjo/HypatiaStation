/*
 * Uplinks
 *
 * These are hidden inside of other items, which need a way to unlock them. To hide one in an item:
 *	1. Set the item's hidden_uplink to a new uplink inside of it. Every item has this variable.
 *	2. Call check_trigger() whenever something which could unlock it is entered, such as a code or frequency.
 *		If this returns TRUE, then the uplink's window has been opened, so the item's own window should be closed.
 *	3. Call active_uplink_check() before opening the item's own window, and don't open it if that returns TRUE.
 *		This shows the uplink's window instead until it's locked again.
 *
 * The welcome message and default number of telecrystals are set by the game mode.
 */
/obj/item/uplink
	name = "Hidden Uplink."
	desc = "There is something wrong if you're examining this."

	var/welcome			// The welcome message shown at the top of the window.
	var/uses			// The number of telecrystals left.
	var/active = FALSE	// Whether this is unlocked.
	var/memory_text		// What the owner remembers about how to unlock this.

/obj/item/uplink/New(atom/new_loc, telecrystals)
	. = ..()
	welcome = global.PCticker.mode.uplink_welcome
	uses = isnull(telecrystals) ? global.PCticker.mode.uplink_uses : telecrystals

// The hidden uplink MUST be inside an obj/item's contents.
/obj/item/uplink/initialise()
	. = ..()
	if(!isitem(loc))
		return INITIALISE_QDEL

// The item that this is hidden in has to forget about it, otherwise it'll keep trying to open a deleted uplink.
/obj/item/uplink/Destroy()
	var/obj/item/host = loc
	if(istype(host) && host.hidden_uplink == src)
		host.hidden_uplink = null
	return ..()

// Toggles the uplink on and off. Normally this will bypass the item's normal functions and go to the uplink menu, if activated.
/obj/item/uplink/proc/toggle()
	active = !active

// Directly trigger the uplink. Turn on if it isn't already.
/obj/item/uplink/proc/trigger(mob/user)
	if(!active)
		toggle()
	interact(user)

// Unlocks the uplink if the value matches the target, like a headset's frequency matching its traitor_frequency.
// Returns TRUE if it was unlocked, FALSE if not.
/obj/item/uplink/proc/check_trigger(mob/user, value, target)
	if(value != target)
		return FALSE
	trigger(user)
	return TRUE

// Returns every category and its items for the window. These are the same for every uplink, so they're only built once.
/obj/item/uplink/proc/get_ui_categories()
	RETURN_TYPE(/list)

	var/static/list/ui_categories
	if(isnull(ui_categories))
		ui_categories = list()
		var/decl/hierarchy/uplink_item/all_items = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		for_no_type_check(var/decl/hierarchy/uplink_item/category, all_items.children)
			var/list/ui_items = list()
			for_no_type_check(var/decl/hierarchy/uplink_item/item, category.children)
				ui_items.Add(list(list("name" = item.name, "cost" = item.cost, "type" = "[item.type]")))
			ui_categories.Add(list(list("name" = category.name, "items" = ui_items)))
	return ui_categories

// Returns a random item that the uplink has enough crystals for, or null if there aren't any.
/obj/item/uplink/proc/get_random_item()
	RETURN_TYPE(/decl/hierarchy/uplink_item)

	var/list/decl/hierarchy/uplink_item/affordable_items = list()
	for_no_type_check(var/decl/hierarchy/uplink_item/item, GET_DECL_SUBTYPE_INSTANCES(/decl/hierarchy/uplink_item))
		if(item.can_buy(src))
			affordable_items.Add(item)
	return safepick(affordable_items)

/*
	NANO UI FOR UPLINK WOOP WOOP
*/
/obj/item/uplink/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null)
	var/alist/data = alist(
		"crystals" = uses,
		"categories" = get_ui_categories(),
		"welcome" = welcome
	)

	// update the ui if it exists, returns null if no ui is passed/found
	ui = global.PCnanoui.try_update_ui(user, src, ui_key, ui, data)
	if(isnull(ui))
		// the ui does not exist, so we'll create a new() one
		// for a list of parameters and their descriptions see the code docs in \code\modules\nano\nanoui.dm
		ui = new /datum/nanoui(user, src, ui_key, "uplink.tmpl", "Syndicate Uplink", 450, 600)
		// when the ui is first opened this is the data it will use
		ui.set_initial_data(data)
		// open the new ui window
		ui.open()

// You know what if they have the uplink open let them use the UI.
// The distance is checked by can_handle_topic() instead.
/obj/item/uplink/get_nanoui_status(mob/user)
	if(user.restrained() || user.is_lying_down())
		return STATUS_UPDATE
	return STATUS_INTERACTIVE

/obj/item/uplink/interact(mob/user)
	ui_interact(user)

/obj/item/uplink/can_handle_topic(mob/user)
	. = ..()
	if(!.)
		return
	if(isnull(loc) || !active || !user.is_person() || user.stat || user.restrained())
		return FALSE
	// The item that this is hidden in must be held, worn or on a nearby turf.
	if(loc.loc != user && !(isturf(loc.loc) && in_range(loc, user)))
		return FALSE

// The purchasing code.
/obj/item/uplink/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	user.set_machine(src)
	if(topic.has("lock"))
		toggle()
		global.PCnanoui.close_user_uis(user, src, "main")
	else if(topic.has("buy_random"))
		var/decl/hierarchy/uplink_item/random_item = get_random_item()
		random_item?.buy(src, user, TRUE)
	else if(topic.has("buy_item"))
		var/item_type = topic.get_path("buy_item")
		if(ispath(item_type, /decl/hierarchy/uplink_item)) // The link could have been tampered with.
			var/decl/hierarchy/uplink_item/item = GET_DECL_INSTANCE(item_type)
			item.buy(src, user)

// Opens the uplink that's hidden in this item, if there is one and it's unlocked.
// Returns TRUE if it was opened, FALSE if not.
/obj/item/proc/active_uplink_check(mob/user)
	if(!hidden_uplink?.active)
		return FALSE
	hidden_uplink.trigger(user)
	return TRUE

/*
 * Preset Uplinks
 *
 * The uplink implant is in code\game\objects\items\implants\uplink.dm.
 */
/obj/item/radio/uplink/New(atom/new_loc, telecrystals)
	. = ..()
	hidden_uplink = new /obj/item/uplink(src, telecrystals)
	icon_state = "radio"

/obj/item/radio/uplink/attack_self(mob/user)
	hidden_uplink?.trigger(user)

/obj/item/multitool/uplink/New()
	. = ..()
	hidden_uplink = new /obj/item/uplink(src)

/obj/item/multitool/uplink/attack_self(mob/user)
	hidden_uplink?.trigger(user)

/obj/item/radio/headset/uplink
	traitor_frequency = 1445

/obj/item/radio/headset/uplink/New()
	. = ..()
	hidden_uplink = new /obj/item/uplink(src, 10)