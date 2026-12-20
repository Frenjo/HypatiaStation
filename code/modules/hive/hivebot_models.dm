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
		/obj/item/bag/sheetsnatcher/robot,
		/obj/item/hive_conduit_layer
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

/*
 * Engineering Hivebot Model
 */
/obj/item/robot_model/hivebot/engineering
	name = "engineering hivebot model"
	display_name = "Engineering"

	model_icon = "engineering"

	basic_modules = list(
		/obj/item/flash,
		/obj/item/fire_extinguisher,
		/obj/item/robot_module/sight/meson,
		/obj/item/welding_torch/industrial,
		/obj/item/screwdriver,
		/obj/item/wrench,
		/obj/item/crowbar,
		/obj/item/wirecutters,
		/obj/item/multitool,
		/obj/item/t_scanner,
		/obj/item/gas_analyser,
		/obj/item/pickaxe/drill/robot,
		/obj/item/bag/ore,
		/obj/item/bag/sheetsnatcher/robot,
		/obj/item/hive_conduit_layer
	)

	sprites = list("Default" = "engineering")

	var/list/stack_types = list(
		/obj/item/stack/sheet/steel/cyborg,
		/obj/item/stack/sheet/glass/reinforced/cyborg,
		/obj/item/stack/cable_coil
	)

/obj/item/robot_model/hivebot/engineering/New()
	. = ..()
	for(var/path in stack_types)
		modules.Add(new path(src, 50))

/obj/item/robot_model/hivebot/engineering/respawn_consumable(mob/living/silicon/robot/robby)
	. = ..()
	for(var/path in stack_types)
		refill_stack(path, 50)