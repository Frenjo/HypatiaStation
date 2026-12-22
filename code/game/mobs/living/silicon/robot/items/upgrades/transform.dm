/*
 * Transform Upgrades
 * (Model Pickers)
 */
// Standard
/obj/item/robot_upgrade/transform
	name = "robot model transformer (Standard)"
	desc = "Transforms a robot to the standard model."
	icon_state = "transform_standard" //upgrade1

	var/new_model_type = /obj/item/robot_model/standard

/obj/item/robot_upgrade/transform/action(mob/living/silicon/robot/robby, mob/living/user)
	if(!..())
		return FALSE
	if(isnull(new_model_type))
		return FALSE
	if(istype(robby, /mob/living/silicon/robot/hivebot)) // Hivebots only take hivebot models.
		to_chat(user, SPAN_WARNING("\The [src] isn't compatible with \the [robby]!"))
		return FALSE

	robby.transform_to_model(new_model_type)
	return TRUE

// Syndicate
/obj/item/robot_upgrade/transform/syndicate
	name = "robot model transformer (Syndicate)"
	desc = "Transforms a robot to the Syndicate model."
	icon_state = "transform_syndicate" //upgrade3

	origin_tech = alist(/decl/tech/combat = 5, /decl/tech/syndicate = 6)

	new_model_type = /obj/item/robot_model/syndicate