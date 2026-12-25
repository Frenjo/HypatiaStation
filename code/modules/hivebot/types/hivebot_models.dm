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
		/obj/item/robot_analyser,
		/obj/item/crowbar,
		/obj/item/soap/nanotrasen,
		/obj/item/bag/sheetsnatcher/robot/hivebot,
		/obj/item/hivebot_conduit_layer,
		/obj/item/pickaxe/drill/robot,
		/obj/item/bag/ore
	)
	emag_modules = list()

	sprite_path = 'icons/mob/silicon/hivebot.dmi'
	sprites = list("Default" = "basic")
	model_select_sprite = "basic"

	var/max_health = 80
	var/movement_delay = 0 // How much slower than other hivebots we move.

/obj/item/robot_model/hivebot/add_languages(mob/living/silicon/robot/robby)
	. = ..()
	robby.remove_language(/decl/language/binary)
	robby.remove_language(/decl/language/binary/drone)
	robby.add_language(/decl/language/binary/trinary)

/obj/item/robot_model/hivebot/on_transform_to(mob/living/silicon/robot/hivebot/hivebot)
	. = ..()
	hivebot.set_max_health(max_health)

/obj/item/robot_model/hivebot/on_move(mob/living/silicon/robot/robby)
	. = ..()
	pick_up_ore(robby)

/*
 * Unformatted Hivebot Model
 *
 * New and reset hivebots have this until they pick a model.
 */
/obj/item/robot_model/hivebot/unformatted
	name = "unformatted hivebot model"
	display_name = "Unformatted"

	model_icon = "nomod"

	basic_modules = list()

/*
 * Assembler Hivebot Model
 */
/obj/item/robot_model/hivebot/assembler
	name = "assembler hivebot model"
	display_name = "Assembler"

	model_icon = "engineering"

	basic_modules = list(
		/obj/item/flash,
		/obj/item/fire_extinguisher,
		/obj/item/welding_torch/industrial,
		/obj/item/screwdriver,
		/obj/item/wrench,
		/obj/item/crowbar,
		/obj/item/wirecutters,
		/obj/item/multitool,
		/obj/item/rcd/hivebot,
		/obj/item/bag/sheetsnatcher/robot/hivebot,
		/obj/item/hivebot_conduit_layer
	)

	sprites = list("Default" = "assembler")
	model_select_sprite = "assembler"

	action_types = list(/datum/action/robot_sight/meson)

	var/list/stack_types = list(
		/obj/item/stack/sheet/steel/cyborg,
		/obj/item/stack/sheet/glass/reinforced/cyborg,
		/obj/item/stack/cable_coil
	)

/obj/item/robot_model/hivebot/assembler/New()
	. = ..()
	for(var/path in stack_types)
		modules.Add(new path(src, 50))

/obj/item/robot_model/hivebot/assembler/respawn_consumable(mob/living/silicon/robot/robby)
	. = ..()
	for(var/path in stack_types)
		refill_stack(path, 50)

/*
 * Interceptor Hivebot Model
 *
 * Recovering Site Security lets hivebots pick this.
 */
/obj/item/robot_model/hivebot/interceptor
	name = "interceptor hivebot model"
	display_name = "Interceptor"

	model_icon = "security"

	basic_modules = list(
		/obj/item/flash,
		/obj/item/fire_extinguisher/mini,
		/obj/item/handcuffs/robot,
		/obj/item/melee/baton/loaded,
		/obj/item/gun/energy/taser/robot,
		/obj/item/gun/energy/hivebot/interceptor,
		/obj/item/crowbar
	)

	sprites = list("Default" = "interceptor")
	model_select_sprite = "interceptor"

	can_be_pushed = FALSE

/*
 * Sweeper Hivebot Model
 *
 * Recovering Self-Maintenance lets hivebots pick this.
 */
/obj/item/robot_model/hivebot/sweeper
	name = "sweeper hivebot model"
	display_name = "Sweeper"

	model_icon = "janitorial"

	basic_modules = list(
		/obj/item/flash,
		/obj/item/fire_extinguisher/mini,
		/obj/item/soap/nanotrasen,
		/obj/item/bag/trash,
		/obj/item/lightreplacer
	)

	sprites = list("Default" = "sweeper")
	model_select_sprite = "sweeper"

/obj/item/robot_model/hivebot/sweeper/on_move(mob/living/silicon/robot/robby)
	. = ..()
	clean_floor(robby)

/*
 * Coordinator Hivebot Model
 *
 * Recovering Integration lets hivebots pick this. See hivebot_coordinator.dm for how it helps others.
 */
/obj/item/robot_model/hivebot/coordinator
	name = "coordinator hivebot model"
	display_name = "Coordinator"

	model_icon = "standard"

	basic_modules = list(
		/obj/item/flash,
		/obj/item/fire_extinguisher,
		/obj/item/welding_torch/industrial,
		/obj/item/rcd/hivebot,
		/obj/item/robot_analyser,
		/obj/item/bag/sheetsnatcher/robot/hivebot,
		/obj/item/hivebot_conduit_layer
	)

	sprites = list("Default" = "coordinator")
	model_select_sprite = "coordinator"

	max_health = 60

/*
 * Strong Hivebot Model
 *
 * Recovering Site Security lets hivebots pick this. It's tough and slow, can carry a kit and barely hurts anybody.
 */
/obj/item/robot_model/hivebot/strong
	name = "strong hivebot model"
	display_name = "Strong"

	model_icon = "standard"

	basic_modules = list(
		/obj/item/flash,
		/obj/item/fire_extinguisher,
		/obj/item/crowbar,
		/obj/item/gun/energy/hivebot/strong,
		/obj/item/hivebot_kit_carrier,
		/obj/item/bag/sheetsnatcher/robot/hivebot,
		/obj/item/hivebot_conduit_layer,
		/obj/item/pickaxe/drill/robot,
		/obj/item/bag/ore
	)

	sprites = list("Default" = "strong")
	model_select_sprite = "strong"

	can_be_pushed = FALSE
	max_health = 160
	movement_delay = 1