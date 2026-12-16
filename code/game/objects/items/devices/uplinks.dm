/*
 * The number of crystals and the welcome message are stored under the datum of every game mode.
 * The items are in code\modules\uplink.
 */
/obj/item/uplink
	var/welcome	// The welcome message shown at the top of the window.
	var/uses	// The number of telecrystals left.

/obj/item/uplink/New()
	. = ..()
	welcome = global.PCticker.mode.uplink_welcome
	uses = global.PCticker.mode.uplink_uses

// HIDDEN UPLINK - Can be stored in anything but the host item has to have a trigger for it.
/* How to create an uplink in 3 easy steps!

 1. All obj/item 's have a hidden_uplink var. By default it's null. Give the item one with "new(src)", it must be in it's contents. Feel free to add "uses".

 2. Code in the triggers. Use check_trigger for this, I recommend closing the item's menu with "CLOSE_BROWSER(usr, "window=windowname") if it returns true.
 The var/value is the value that will be compared with the var/target. If they are equal it will activate the menu.

 3. If you want the menu to stay until the users locks his uplink, add an active_uplink_check(mob/user as mob) in your interact/attack_hand proc.
 Then check if it's true, if true return. This will stop the normal menu appearing and will instead show the uplink menu.
*/

/obj/item/uplink/hidden
	name = "Hidden Uplink."
	desc = "There is something wrong if you're examining this."
	var/active = 0

// The hidden uplink MUST be inside an obj/item's contents.
/obj/item/uplink/hidden/initialise()
	. = ..()
	if(!isitem(loc))
		return INITIALISE_QDEL

// Toggles the uplink on and off. Normally this will bypass the item's normal functions and go to the uplink menu, if activated.
/obj/item/uplink/hidden/proc/toggle()
	active = !active

// Directly trigger the uplink. Turn on if it isn't already.
/obj/item/uplink/hidden/proc/trigger(mob/user)
	if(!active)
		toggle()
	interact(user)

// Checks to see if the value meets the target. Like a frequency being a traitor_frequency, in order to unlock a headset.
// If true, it accesses trigger() and returns 1. If it fails, it returns false. Use this to see if you need to close the
// current item's menu.
/obj/item/uplink/hidden/proc/check_trigger(mob/user, value, target)
	if(value == target)
		trigger(user)
		return 1
	return 0

// Returns every category and its items for the window. These are the same for every uplink, so they're only built once.
/obj/item/uplink/hidden/proc/get_ui_categories()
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
/obj/item/uplink/hidden/proc/get_random_item()
	RETURN_TYPE(/decl/hierarchy/uplink_item)

	var/list/decl/hierarchy/uplink_item/affordable_items = list()
	for_no_type_check(var/decl/hierarchy/uplink_item/item, GET_DECL_SUBTYPE_INSTANCES(/decl/hierarchy/uplink_item))
		if(item.can_buy(src))
			affordable_items.Add(item)
	return safepick(affordable_items)

/*
	NANO UI FOR UPLINK WOOP WOOP
*/
/obj/item/uplink/hidden/ui_interact(mob/user, ui_key = "main", datum/nanoui/ui = null)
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
/obj/item/uplink/hidden/get_nanoui_status(mob/user)
	if(user.restrained() || user.lying)
		return STATUS_UPDATE
	return STATUS_INTERACTIVE

/obj/item/uplink/hidden/interact(mob/user)
	ui_interact(user)

/obj/item/uplink/hidden/can_handle_topic(mob/user)
	. = ..()
	if(!.)
		return
	if(isnull(loc) || !active || !ishuman(user) || user.stat || user.restrained())
		return FALSE
	// The item that this is hidden in must be held, worn or on a nearby turf.
	if(loc.loc != user && !(isturf(loc.loc) && in_range(loc, user)))
		return FALSE

// The purchasing code.
/obj/item/uplink/hidden/handle_topic(mob/user, datum/topic_input/topic, topic_result)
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

// I placed this here because of how relevant it is.
// You place this in your uplinkable item to check if an uplink is active or not.
// If it is, it will display the uplink menu and return 1, else it'll return false.
// If it returns true, I recommend closing the item's normal menu with "CLOSE_BROWSER(user, "window=name")"
/obj/item/proc/active_uplink_check(mob/user)
	// Activates the uplink if it's active
	if(src.hidden_uplink)
		if(src.hidden_uplink.active)
			src.hidden_uplink.trigger(user)
			return 1
	return 0

// PRESET UPLINKS
// A collection of preset uplinks.
//
// Includes normal radio uplink, multitool uplink,
// implant uplink (not the implant tool) and a preset headset uplink.

/obj/item/radio/uplink/New()
	. = ..()
	hidden_uplink = new /obj/item/uplink/hidden(src)
	icon_state = "radio"

/obj/item/radio/uplink/attack_self(mob/user)
	if(hidden_uplink)
		hidden_uplink.trigger(user)

/obj/item/multitool/uplink/New()
	. = ..()
	hidden_uplink = new /obj/item/uplink/hidden(src)

/obj/item/multitool/uplink/attack_self(mob/user)
	if(hidden_uplink)
		hidden_uplink.trigger(user)

/obj/item/radio/headset/uplink
	traitor_frequency = 1445

/obj/item/radio/headset/uplink/New()
	. = ..()
	hidden_uplink = new /obj/item/uplink/hidden(src)
	hidden_uplink.uses = 10