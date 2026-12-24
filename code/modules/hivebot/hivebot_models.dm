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
		/obj/item/hivebot_conduit_layer
	)
	emag_modules = list()

	sprite_path = 'icons/mob/silicon/hivebot.dmi'
	sprites = list("Default" = "basic")
	model_select_sprite = "basic"

	var/max_health = 80
	var/movement_delay = 0 // How much slower than other hivebots we move.
	var/has_gathering_modules = TRUE

	// Every model but unformatted has these too, so that any hivebot can gather materials.
	var/static/list/gathering_modules = list(
		/obj/item/pickaxe/drill/robot,
		/obj/item/bag/ore
	)

/obj/item/robot_model/hivebot/New()
	. = ..()
	if(!has_gathering_modules)
		return
	for(var/path in gathering_modules)
		modules.Add(new path(src))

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
	has_gathering_modules = FALSE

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

	sprites = list("Default" = "engineering")
	model_select_sprite = "engineering"

	action_types = list(/datum/action/robot_sight/meson)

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

/*
 * Security Hivebot Model
 *
 * Recovering Site Security lets hivebots pick this.
 */
/obj/item/robot_model/hivebot/security
	name = "security hivebot model"
	display_name = "Security"

	model_icon = "security"

	basic_modules = list(
		/obj/item/flash,
		/obj/item/fire_extinguisher/mini,
		/obj/item/handcuffs/robot,
		/obj/item/melee/baton/loaded,
		/obj/item/gun/energy/taser/robot,
		/obj/item/gun/energy/hivebot/security,
		/obj/item/crowbar
	)

	sprites = list("Default" = "security")
	model_select_sprite = "security"

	can_be_pushed = FALSE

/*
 * Janitor Hivebot Model
 *
 * Recovering Self-Maintenance lets hivebots pick this.
 */
/obj/item/robot_model/hivebot/janitor
	name = "janitor hivebot model"
	display_name = "Janitor"

	model_icon = "janitorial"

	basic_modules = list(
		/obj/item/flash,
		/obj/item/fire_extinguisher/mini,
		/obj/item/soap/nanotrasen,
		/obj/item/bag/trash,
		/obj/item/lightreplacer
	)

	sprites = list("Default" = "janitor")
	model_select_sprite = "janitor"

/obj/item/robot_model/hivebot/janitor/on_move(mob/living/silicon/robot/robby)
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
		/obj/item/hivebot_conduit_layer
	)

	sprites = list("Default" = "strong")
	model_select_sprite = "strong"

	can_be_pushed = FALSE
	max_health = 160
	movement_delay = 1