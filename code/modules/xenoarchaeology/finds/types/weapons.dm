// Knife
/decl/archaeological_find/knife
	possible_items = list(/obj/item/kitchenknife = 1)
	responsive_reagent = "iron"

/decl/archaeological_find/knife/get_item_type(obj/item/item)
	return pick("bladed knife", "serrated blade", "sharp cutting implement")

/decl/archaeological_find/knife/get_additional_desc(found_type, is_engraved)
	return "[pick("It doesn't look safe.", \
	"It looks wickedly jagged", \
	"There appear to be [pick("dark red", "dark purple", "dark green", "dark blue")] stains along the edges")]."

// Claymore
/decl/archaeological_find/claymore
	uses_item_name = TRUE
	has_prefix = FALSE
	possible_items = list(/obj/item/claymore = 1)
	responsive_reagent = "iron"

/decl/archaeological_find/claymore/create_item(atom/location)
	. = ..()
	var/obj/item/sword = .
	sword.force = 10

// Katana
/decl/archaeological_find/claymore/katana
	possible_items = list(/obj/item/katana = 1)

// Energy gun
/decl/archaeological_find/energy_gun
	item_type = "gun"
	possible_items = list(
		/obj/item/gun/energy/laser/practice = 1,
		/obj/item/gun/energy/laser = 1,
		/obj/item/gun/energy/xray = 1,
		/obj/item/gun/energy/laser/captain = 1
	)
	additional_desc = "This is an antique energy weapon, you're not sure if it will fire or not."
	responsive_reagent = "iron"

/decl/archaeological_find/energy_gun/get_icon_state()
	return "egun[rand(1, 6)]"

//5% chance to explode when first fired
//10% chance to have an unchargeable cell
//15% chance to gain a random amount of starting energy, otherwise start with an empty cell
/decl/archaeological_find/energy_gun/create_item(atom/location)
	var/obj/item/gun/energy/gun = ..()
	if(prob(5))
		gun.power_supply.rigged = TRUE
	if(prob(10))
		gun.power_supply.maxcharge = 0
	gun.power_supply.charge = prob(15) ? rand(0, gun.power_supply.maxcharge) : 0
	return gun

// Revolver
/decl/archaeological_find/revolver
	item_type = "gun"
	possible_items = list(/obj/item/gun/projectile = 1)
	new_icon = 'icons/obj/xenoarchaeology.dmi'
	responsive_reagent = "iron"

/decl/archaeological_find/revolver/get_icon_state()
	return "gun[rand(1, 4)]"

/decl/archaeological_find/revolver/create_item(atom/location)
	var/obj/item/gun/projectile/gun = ..()

	//33% chance to be able to reload the gun with human ammunition
	if(prob(66))
		gun.calibre = "999"

	//33% chance to fill it with a random amount of bullets
	gun.max_shells = rand(1, 12)
	var/num_bullets = prob(33) ? rand(1, gun.max_shells) : 0
	while(length(gun.loaded) > num_bullets)
		var/obj/item/bullet = gun.loaded[1]
		gun.loaded.Remove(bullet)
		bullet.forceMove(null)
	return gun