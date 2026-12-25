// Chassis
/datum/component/construction/unordered/mecha_chassis/custom_action(key, obj/item/used_item, mob/living/user)
	var/atom/holder = parent_datum
	holder.balloon_alert_visible("connected [used_item.name]")
	holder.add_overlay(image(used_item.icon, used_item.icon_state + "+o"))
	user.drop_item()
	qdel(used_item)
	return TRUE

/datum/component/construction/unordered/mecha_chassis/spawn_result()
	var/obj/item/mecha_part/chassis/chassis = parent_datum
	if(isnotnull(chassis.target_icon)) // Those without one just keep showing their limbs.
		chassis.icon = chassis.target_icon
		chassis.overlays.len = 0
	return ..()