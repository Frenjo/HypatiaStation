/*
 * Archaeological Finds
 *
 * Every kind of thing that can be dug up, see /decl/xenoarch_digsite for where they're found.
 */
/decl/archaeological_find
	var/item_type = "object" // What it's called, in both its name and its description.
	var/uses_item_name = FALSE // Whether it's called the same thing as the item that it turned out to be.
	var/has_prefix = TRUE // Whether a word like "Ancient" goes in front of its name.

	// The items that this could be, along with how likely each one is.
	// Anything without these stays as an /obj/item/archaeological_find.
	var/list/possible_items = null
	var/new_icon = null
	var/new_icon_state = null

	// What goes in the description.
	var/has_material = TRUE // Whether it says what this is made of and what it's decorated with.
	var/engraving_chance = 0
	var/additional_desc = null

	var/talking_chance = 5
	var/responsive_reagent = "mercury" // The type of suspension field that stops this from crumbling.

/*
 * setup_find()
 *
 * Turns the provided placeholder into this find.
 * Returns the finished item, which is either the placeholder itself or whatever replaced it.
 */
/decl/archaeological_find/proc/setup_find(obj/item/archaeological_find/placeholder)
	RETURN_TYPE(/obj/item)

	var/obj/item/item = create_item(placeholder.loc) || placeholder
	var/found_type = get_item_type(item)
	var/is_engraved = prob(engraving_chance)

	item.name = has_prefix ? "[pick("Strange", "Ancient", "Alien", "")] [found_type]" : found_type
	item.desc = get_description(found_type, is_engraved)
	if(isnotnull(new_icon))
		item.icon = new_icon
	var/found_icon_state = get_icon_state()
	if(isnotnull(found_icon_state))
		item.icon_state = found_icon_state

	if(prob(talking_chance))
		item.listening_to_players = TRUE
		if(prob(25))
			item.speaking_to_players = TRUE
			START_PROCESSING(PCobj, item)
	return item

// Creates the item that this find really is, or returns null if it's only a placeholder.
/decl/archaeological_find/proc/create_item(atom/location)
	RETURN_TYPE(/obj/item)

	if(!length(possible_items))
		return null
	var/item_path = pickweight(possible_items)
	return new item_path(location)

/decl/archaeological_find/proc/get_item_type(obj/item/item)
	return uses_item_name ? item.name : item_type

/decl/archaeological_find/proc/get_icon_state()
	return new_icon_state

/decl/archaeological_find/proc/get_additional_desc(found_type, is_engraved)
	return additional_desc

/decl/archaeological_find/proc/get_description(found_type, is_engraved)
	var/list/sentences = list()
	if(has_material)
		sentences.Add(get_material_desc(found_type))
	if(is_engraved)
		sentences.Add(get_engraving_desc())
	var/extra_desc = get_additional_desc(found_type, is_engraved)
	if(extra_desc)
		sentences.Add(extra_desc)

	if(!length(sentences))
		return "This item is completely [pick("alien", "bizarre")]."
	return jointext(sentences, " ")

/decl/archaeological_find/proc/get_material_desc(found_type)
	var/condition = prob(40) ? "[pick("rusted", "dusty", "archaic", "fragile")] " : ""
	var/material = pick("cordite", "quadrinium", "steel", "titanium", "aluminium", "ferritic-alloy", "plasteel", "duranium")
	. = "A [condition][found_type] made of [material], all craftsmanship is of [pick("the lowest", "low", "average", "high", "the highest")] quality."

	var/list/decorations = list()
	if(prob(30))
		decorations.Add("is encrusted with [pick("", "synthetic ", "multi-faceted ", "uncut ", "sparkling ")][pick("rubies", "emeralds", "diamonds", "opals", "lapiz lazuli")]")
	if(prob(30))
		decorations.Add("is studded with [pick("gold", "silver", "aluminium", "titanium")]")
	if(prob(30))
		decorations.Add("is encircled with bands of [pick("quadrinium", "cordite", "ferritic-alloy", "plasteel", "duranium")]")
	if(prob(30))
		decorations.Add("menaces with spikes of [pick("solid plasma", "uranium", "white pearl", "black steel")]")
	if(length(decorations))
		. += " It [english_list(decorations)]."

/decl/archaeological_find/proc/get_engraving_desc()
	. = "[pick("Engraved", "Carved", "Etched")] on the item is [pick("an image of", "a frieze of", "a depiction of")] \
	[pick("an alien humanoid", "an amorphic blob", "a short, hairy being", "a rodent-like creature", "a robot", "a primate", "a reptilian alien", "an unidentifiable object", "a statue", "a starship", "unusual devices", "a structure")] \
	[pick("surrounded by", "being held aloft by", "being struck by", "being examined by", "communicating with")] \
	[pick("alien humanoids", "amorphic blobs", "short, hairy beings", "rodent-like creatures", "robots", "primates", "reptilian aliens")]"
	if(prob(50))
		. += ", [pick("they seem to be enjoying themselves", "they seem extremely angry", "they look pensive", "they are making gestures of supplication", "the scene is one of subtle horror", "the scene conveys a sense of desperation", "the scene is completely bizarre")]"
	. += "."

// Completely unknown alien device
/decl/archaeological_find/unknown