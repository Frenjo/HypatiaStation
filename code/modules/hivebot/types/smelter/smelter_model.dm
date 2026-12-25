/*
 * Smelter Hivebot Model
 *
 * Recovering Expansion lets hivebots pick this. It's a walking furnace, which smelts any ore that it walks over straight into its sheet
 * snatcher. Anybody else can use ore on it too. See slag_sprayer.dm for its weapon.
 */
#define SMELT_CHARGE 10 // How much of the hivebot's own charge each sheet uses.
#define FURNACE_OUT_TIME (30 SECONDS)
#define FURNACE_WARNING_COOLDOWN (10 SECONDS)

/obj/item/robot_model/hivebot/smelter
	name = "smelter hivebot model"
	display_name = "Smelter"

	model_icon = "miner"

	basic_modules = list(
		/obj/item/flash,
		/obj/item/crowbar,
		/obj/item/pickaxe/hivebot_cutter,
		/obj/item/bag/sheetsnatcher/robot/hivebot,
		/obj/item/gun/energy/hivebot/slag
	)

	sprites = list("Default" = "smelter")
	model_select_sprite = "smelter"

	action_types = list(/datum/action/robot_sight/meson)

	// What each type of ore is smelted into.
	var/static/list/ore_sheets = list(
		/obj/item/ore/iron = /obj/item/stack/sheet/steel,
		/obj/item/ore/glass = /obj/item/stack/sheet/glass,
		/obj/item/ore/gold = /obj/item/stack/sheet/gold,
		/obj/item/ore/silver = /obj/item/stack/sheet/silver,
		/obj/item/ore/plasma = /obj/item/stack/sheet/plasma,
		/obj/item/ore/diamond = /obj/item/stack/sheet/diamond,
		/obj/item/ore/uranium = /obj/item/stack/sheet/uranium,
		/obj/item/ore/bananium = /obj/item/stack/sheet/bananium,
		/obj/item/ore/tranquilite = /obj/item/stack/sheet/tranquilite
	)
	var/relight_time = 0 // When our furnace will be lit again after somebody's put it out.

	COOLDOWN_DECLARE(warning_cooldown)

/obj/item/robot_model/hivebot/smelter/on_move(mob/living/silicon/robot/robby)
	. = ..()
	smelt_floor(robby)

/obj/item/pickaxe/hivebot_cutter
	name = "ember cutter"
	desc = "A cutter that's kept hot by a hivebot's ember furnace. It melts through rock, but not walls."
	icon_state = "plasmacutter"
	item_state = "gun"
	damtype = "fire"
	attack_verb = list("burned", "seared", "cut")
	matter_amounts = null

	dig_time = 1 SECOND
	drill_sound = 'sound/items/Welder.ogg'
	drill_verb = "cutting"

/*
 * The Furnace
 */
/obj/item/robot_model/hivebot/smelter/proc/is_furnace_out()
	return world.time < relight_time

// Returns why the furnace can't smelt anything, or null if it can.
/obj/item/robot_model/hivebot/smelter/proc/get_furnace_problem(mob/living/silicon/robot/hivebot/hivebot)
	if(is_furnace_out() || !hivebot.is_lit() || !hivebot.has_power)
		return "The ember furnace is out."
	if(hivebot.cell?.charge < SMELT_CHARGE)
		return "There isn't enough charge to smelt anything."
	var/datum/storage/bag/sheet_snatcher/storage = get_sheet_storage(hivebot)
	if(isnull(storage) || storage.get_sheet_count() >= storage.capacity)
		return "There isn't room for any more sheets."
	return null

/obj/item/robot_model/hivebot/smelter/proc/get_sheet_storage(mob/living/silicon/robot/hivebot/hivebot)
	RETURN_TYPE(/datum/storage/bag/sheet_snatcher)

	var/obj/item/bag/sheetsnatcher/snatcher = locate() in hivebot.model.modules
	return snatcher?.storage

// Smelts everything that we can out of a list. Returns how much ore was used.
/obj/item/robot_model/hivebot/smelter/proc/smelt(list/things, mob/living/silicon/robot/hivebot/hivebot)
	. = 0
	for(var/obj/item/ore/ore in things)
		var/sheet_type = ore_sheets[ore.type]
		if(isnull(sheet_type))
			continue
		if(!make_sheet(sheet_type, hivebot))
			break
		qdel(ore)
		.++
	if(.)
		playsound(hivebot, 'sound/items/Welder2.ogg', 25, 1)

// Adds a sheet to the hivebot's sheet snatcher. Returns TRUE if there was enough room and charge for it.
/obj/item/robot_model/hivebot/smelter/proc/make_sheet(sheet_type, mob/living/silicon/robot/hivebot/hivebot)
	if(isnotnull(get_furnace_problem(hivebot)) || !hivebot.cell.use(SMELT_CHARGE))
		return FALSE
	get_sheet_storage(hivebot).add_new_sheets(sheet_type, 1, hivebot)
	return TRUE

/obj/item/robot_model/hivebot/smelter/proc/smelt_floor(mob/living/silicon/robot/hivebot/hivebot)
	if(!isturf(hivebot.loc) || hivebot.stat != CONSCIOUS)
		return
	var/list/obj/item/ore/ores = list()
	for(var/obj/item/ore/ore in hivebot.loc)
		if(isnotnull(ore_sheets[ore.type]))
			ores += ore
	if(!length(ores))
		return
	var/problem = get_furnace_problem(hivebot)
	if(isnull(problem))
		smelt(ores, hivebot)
	else if(COOLDOWN_FINISHED(src, warning_cooldown))
		COOLDOWN_START(src, warning_cooldown, FURNACE_WARNING_COOLDOWN)
		to_chat(hivebot, SPAN_WARNING(problem))

// Smelts some ore, or everything in an ore satchel, for somebody else. The hivebot keeps the sheets.
/obj/item/robot_model/hivebot/smelter/proc/take_ore(obj/item/I, mob/user, mob/living/silicon/robot/hivebot/hivebot)
	var/problem = get_furnace_problem(hivebot)
	if(isnotnull(problem))
		to_chat(user, SPAN_WARNING(problem))
		return
	var/list/obj/item/things = list(I)
	if(istype(I, /obj/item/bag/ore))
		I.storage.hide_from(user)
		things = I.contents.Copy()
	var/amount = smelt(things, hivebot)
	if(!amount)
		to_chat(user, SPAN_WARNING("[hivebot] can't smelt \the [I]."))
		return
	user.visible_message(
		SPAN_INFO("[user] puts some ore into [hivebot]'s ember furnace."),
		SPAN_INFO("You put [amount] piece\s of ore into [hivebot]'s ember furnace.")
	)

// Puts the furnace out for a while. Being put out again starts the wait from the beginning.
/obj/item/robot_model/hivebot/smelter/proc/put_furnace_out(mob/living/silicon/robot/hivebot/hivebot)
	set waitfor = FALSE

	var/was_out = is_furnace_out()
	relight_time = world.time + FURNACE_OUT_TIME
	if(was_out)
		return
	hivebot.visible_message(
		SPAN_WARNING("[hivebot]'s ember furnace hisses and goes out!"),
		SPAN_WARNING("Your ember furnace has been put out! It'll take [round(FURNACE_OUT_TIME / (1 SECOND))] seconds to light again.")
	)
	hivebot.updateicon()
	while(is_furnace_out())
		sleep(relight_time - world.time)
		if(GC_DESTROYED(src))
			return
	if(GC_DESTROYED(hivebot))
		return
	to_chat(hivebot, SPAN_INFO("Your ember furnace lights itself again."))
	hivebot.updateicon()

// Adds some sheets that have just been made, instead of ones that somebody's holding. Returns how many there was room for.
/datum/storage/bag/sheet_snatcher/proc/add_new_sheets(sheet_type, amount, mob/user)
	. = min(amount, capacity - get_sheet_count())
	if(. <= 0)
		return 0
	var/obj/item/stack/sheet/sheets = null
	for(var/obj/item/stack/sheet/other in holder.contents)
		if(other.type == sheet_type)
			sheets = other
			break
	if(isnull(sheets))
		new sheet_type(holder, .)
	else
		sheets.amount += .
	refresh_ui(user)
	holder.update_icon()

/*
 * The Hivebot
 */
// Returns our model if we're a smelter, as nobody else has a furnace.
/mob/living/silicon/robot/hivebot/proc/get_smelter_model()
	RETURN_TYPE(/obj/item/robot_model/hivebot/smelter)

	return istype(model, /obj/item/robot_model/hivebot/smelter) ? model : null

/mob/living/silicon/robot/hivebot/get_eyes_state()
	. = ..()
	var/obj/item/robot_model/hivebot/smelter/smelter = get_smelter_model()
	if(isnull(smelter))
		return
	if(smelter.is_furnace_out())
		. += "-cold"
	else if(isnotnull(installed_jetpack()))
		. += "-jetpack" // The furnace's glow would show through it otherwise.

/mob/living/silicon/robot/hivebot/on_doused()
	. = ..()
	get_smelter_model()?.put_furnace_out(src)

/mob/living/silicon/robot/hivebot/fire_act()
	if(isnull(get_smelter_model()))
		return ..()

/mob/living/silicon/robot/hivebot/attack_by(obj/item/I, mob/user)
	var/obj/item/robot_model/hivebot/smelter/smelter = get_smelter_model()
	if(isnull(smelter) || user.a_intent == INTENT_HARM || (!istype(I, /obj/item/ore) && !istype(I, /obj/item/bag/ore)))
		return ..()
	smelter.take_ore(I, user, src)
	return TRUE

#undef SMELT_CHARGE
#undef FURNACE_OUT_TIME
#undef FURNACE_WARNING_COOLDOWN