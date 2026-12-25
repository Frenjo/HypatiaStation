/*
 * Hivebot Mainframe HUD
 *
 * A mainframe's screen has a build bar across the bottom, with a button for each structure's kit and our materials above it.
 */
#define BUILD_BUTTON_SPACING 34 // How many pixels there are from the start of one button to the next.
#define MATERIAL_SPACING 46

/datum/hud/hivebot_mainframe
	layout = /decl/hud_data/hivebot_mainframe

	// The blueprints in the build bar, from left to right.
	var/static/list/build_bar = list(
		/decl/hivebot_blueprint/silo,
		/decl/hivebot_blueprint/generator,
		/decl/hivebot_blueprint/recharger,
		/decl/hivebot_blueprint/relay,
		/decl/hivebot_blueprint/fabricator,
		/decl/hivebot_blueprint/radar,
		/decl/hivebot_blueprint/warp_beacon,
		/decl/hivebot_blueprint/array,
		/decl/hivebot_blueprint/solar,
		/decl/hivebot_blueprint/power_tap,
		/decl/hivebot_blueprint/transmitter
	)

	var/list/datum/component/material_container/material_containers = null // Where our materials are, which is only worked out once for each update.

/datum/hud/hivebot_mainframe/setup(ui_style, ui_colour, ui_alpha)
	var/offset = -length(build_bar) * BUILD_BUTTON_SPACING / 2 + 1
	for(var/blueprint_type in build_bar)
		add_updating_screen(new /atom/movable/screen/hivebot_build(null, GET_DECL_INSTANCE(blueprint_type)), UI_HIVEBOT_BUILD(offset))
		offset += BUILD_BUTTON_SPACING

	offset = -length(/datum/hivebot_hive::accepted_materials) * MATERIAL_SPACING / 2
	for_no_type_check(var/decl/material/material_type, /datum/hivebot_hive::accepted_materials)
		add_updating_screen(new /atom/movable/screen/hivebot_material(null, material_type), UI_HIVEBOT_MATERIAL(offset))
		offset += MATERIAL_SPACING
	. = ..()

/datum/hud/hivebot_mainframe/update_elements()
	if(isnull(owner.client)) // Our player's controlling a hivebot or has left, and they get a new screen when they come back.
		return
	var/mob/living/silicon/hivebot_mainframe/mainframe = owner
	material_containers = mainframe.hivebot_hive?.get_material_containers()
	. = ..()
	material_containers = null

/datum/hud/hivebot_mainframe/proc/add_updating_screen(atom/movable/screen/screen, screen_loc)
	screen.screen_loc = screen_loc
	adding.Add(screen)
	updating.Add(screen)
	screen.update_status(owner)

/decl/hud_data/hivebot_mainframe
	icon = 'icons/hud/robot/robot.dmi'

	elements = list(
		/decl/hud_element/health/robot,
		/decl/hud_element/blind,
		/decl/hud_element/flash,
		/decl/hud_element/languages/corner,
		/decl/hud_element/notes/corner
	)

/*
 * The button for making a structure's kit. This shows how many of the structure we have.
 * It's red if we don't have enough materials, and only shows an outline if we haven't recovered the system that it needs.
 */
/atom/movable/screen/hivebot_build
	icon = 'icons/hud/screen1_action.dmi'
	icon_state = "action_blank"
	mouse_over_pointer = MOUSE_HAND_POINTER

	maptext_width = 30
	maptext_height = 32

	var/decl/hivebot_blueprint/blueprint = null
	var/is_recovered = null // Whether our picture is of something that we can make, or null if it hasn't been drawn yet.

/atom/movable/screen/hivebot_build/New(loc, decl/hivebot_blueprint/new_blueprint)
	. = ..()
	blueprint = new_blueprint

/atom/movable/screen/hivebot_build/Click(location, control, params)
	. = ..()
	var/mob/living/silicon/hivebot_mainframe/mainframe = usr
	if(!. || !istype(mainframe) || mainframe.stat != CONSCIOUS)
		return FALSE

	mainframe.make_kit(blueprint)
	mainframe.hud_used?.update_elements() // Its materials have changed, which every button shows.
	return TRUE

/atom/movable/screen/hivebot_build/update_status(mob/living/silicon/hivebot_mainframe/owner)
	var/datum/hivebot_hive/hivebot_hive = owner.hivebot_hive
	if(isnull(hivebot_hive))
		return
	var/new_recovered = hivebot_hive.can_make_structure(blueprint)
	if(is_recovered != new_recovered)
		is_recovered = new_recovered
		cut_overlays()
		var/image/picture = image(blueprint.structure_type::icon, icon_state = blueprint.structure_type::icon_state)
		if(!is_recovered)
			picture.color = "#000000"
			picture.alpha = 140
		add_overlay(picture)
		name = "[get_title_text(blueprint.structure_type::name)] ([is_recovered ? get_cost_text(blueprint.kit_cost) : "Not Recovered"])"

	var/datum/hud/hivebot_mainframe/hud = owner.hud_used
	color = (!is_recovered || hivebot_hive.has_materials(blueprint.kit_cost, hud?.material_containers)) ? null : "#80000080" // The same as action buttons.
	var/count = hivebot_hive.count_structures(blueprint.structure_type)
	maptext = count ? "<span style='text-align: right; vertical-align: bottom; -dm-text-outline: 1px #000'>[count]</span>" : null

// Makes a structure's kit, or tells our player why we can't.
/mob/living/silicon/hivebot_mainframe/proc/make_kit(decl/hivebot_blueprint/blueprint)
	var/structure_name = blueprint.structure_type::name
	if(!hivebot_hive.can_make_structure(blueprint))
		to_chat(src, SPAN_WARNING("You need to recover [blueprint.required_system::name] before you can make a [structure_name]."))
		return
	var/obj/item/hivebot_kit/kit = hivebot_hive.make_kit(blueprint)
	if(isnull(kit))
		to_chat(src, SPAN_WARNING("A [structure_name] needs [get_cost_text(blueprint.kit_cost)]."))
		return
	to_chat(src, SPAN_INFO("You make \a [kit]."))

/*
 * How many sheets of a material we have.
 */
/atom/movable/screen/hivebot_material
	mouse_opacity = FALSE

	maptext_width = 32
	maptext_height = 32
	maptext_x = 24

	var/decl/material/material_type = null

/atom/movable/screen/hivebot_material/New(loc, new_material_type)
	. = ..()
	material_type = new_material_type
	var/obj/item/stack/sheet/sheet_path = material_type::sheet_path
	icon = sheet_path::icon
	icon_state = sheet_path::icon_state

/atom/movable/screen/hivebot_material/update_status(mob/living/silicon/hivebot_mainframe/owner)
	if(isnull(owner.hivebot_hive))
		return
	var/datum/hud/hivebot_mainframe/hud = owner.hud_used
	var/sheets = floor(owner.hivebot_hive.get_material_amount(material_type, hud?.material_containers) / material_type::per_unit)
	maptext = "<span style='vertical-align: middle; -dm-text-outline: 1px #000'>[sheets]</span>"

#undef BUILD_BUTTON_SPACING
#undef MATERIAL_SPACING