/*
 * Money Bag
 */
/obj/item/moneybag
	icon = 'icons/obj/storage/storage.dmi'
	name = "money bag"
	icon_state = "moneybag"
	obj_flags = OBJ_FLAG_CONDUCT
	force = 10.0
	throwforce = 2.0
	w_class = WEIGHT_CLASS_BULKY

/obj/item/moneybag/attack_hand(mob/user)
	var/list/num_coins_by_material = list()

	for(var/obj/item/coin/C in contents)
		num_coins_by_material[C.material.type]++

	var/dat = "<b>The contents of the moneybag reveal...</b><br>"
	for(var/material_type in num_coins_by_material)
		var/decl/material/material = GET_DECL_INSTANCE(material_type)
		dat += "[material.name] coins: [num_coins_by_material[material_type]] <A href='byond://?src=\ref[src];remove=[material_type]'>Remove one</A><br>"
	SHOW_BROWSER(user, dat, "window=moneybag")

/obj/item/moneybag/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/coin) && !isrobot(user)) // Cyborgs can't let go of their modules.
		to_chat(user, SPAN_INFO("You add \the [I] into the bag."))
		user.drop_item()
		I.forceMove(src)
		return TRUE

	if(istype(I, /obj/item/moneybag))
		for(var/obj/O in I)
			O.forceMove(src)
		to_chat(user, SPAN_INFO("You empty \the [I] into the bag."))
		return TRUE

	return ..()

/obj/item/moneybag/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	user.set_machine(src)
	add_fingerprint(user)

	if(topic.has("remove"))
		var/obj/item/coin/coin = null
		var/decl/material/material = GET_DECL_INSTANCE(topic.get_path("remove"))
		coin = locate(material.coin_path, contents)
		if(isnull(coin))
			return
		coin.forceMove(loc)

/*
 * Vault Money Bag
 */
/obj/item/moneybag/vault/initialise()
	. = ..()
	new /obj/item/coin/silver(src)
	new /obj/item/coin/silver(src)
	new /obj/item/coin/silver(src)
	new /obj/item/coin/silver(src)
	new /obj/item/coin/gold(src)
	new /obj/item/coin/gold(src)
	new /obj/item/coin/adamantine(src)
	new /obj/item/coin/mythril(src)