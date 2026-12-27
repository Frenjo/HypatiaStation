// Starts us breathing from the provided tank, or stops us if there isn't one.
/mob/living/carbon/proc/set_internal(obj/item/tank/new_tank)
	var/obj/item/tank/old_tank = internal
	internal = new_tank
	old_tank?.update_item_actions()
	new_tank?.update_item_actions()