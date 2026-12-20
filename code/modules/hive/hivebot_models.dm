/*
 * Basic Hivebot Model
 *
 * Every other hivebot model is a subtype of this one.
 */
/obj/item/robot_model/hivebot
	name = "basic hivebot model"
	display_name = "Basic"

	model_icon = "standard"

	basic_modules = list(
		/obj/item/flash,
		/obj/item/melee/baton/loaded,
		/obj/item/fire_extinguisher,
		/obj/item/pickaxe/drill/robot,
		/obj/item/bag/ore,
		/obj/item/bag/sheetsnatcher/robot
	)
	emag_modules = list()

	sprite_path = 'icons/mob/silicon/hivebot.dmi'
	sprites = list("Default" = "basic")

/obj/item/robot_model/hivebot/add_languages(mob/living/silicon/robot/robby)
	. = ..()
	robby.remove_language(/decl/language/binary)
	robby.remove_language(/decl/language/binary/drone)
	robby.add_language(/decl/language/binary/trinary)

/obj/item/robot_model/hivebot/on_move(mob/living/silicon/robot/robby)
	. = ..()
	pick_up_ore(robby)