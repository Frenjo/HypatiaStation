/*
 * Wood
 */
var/list/wood_icons = list(
	"wood", "wood-broken", "wood-broken2", "wood-broken3", "wood-broken4",
	"wood-broken5", "wood-broken6", "wood-broken7"
)

/turf/open/floor/wood
	name = "wood floor"
	icon_state = "wood"
	tile_path = /obj/item/stack/tile/wood

/turf/open/floor/wood/attack_tool(obj/item/tool, mob/user)
	if(iscrowbar(tool))
		var/decl/tool/crowbar/crowbar = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(crowbar.do_job(tool, user, src, message = SPAN_WARNING("You forcefully pry off the planks, destroying them in the process."), volume = 80))
			make_plating()
		return TRUE

	if(isscrewdriver(tool))
		var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(screwdriver.do_job(tool, user, src, message = SPAN_INFO("You unscrew the planks."), volume = 80))
			new tile_path(src)
			make_plating()
		return TRUE

	return ..()

/turf/open/floor/wood/update_icon()
	. = ..()
	if(!.)
		return FALSE
	if(broken || burnt)
		return FALSE

	if(!(icon_state in wood_icons))
		icon_state = "wood"
		//to_world("[icon_state]y's got [icon_state]")

/turf/open/floor/wood/break_tile()
	. = ..()
	if(.)
		icon_state = "wood-broken"

/turf/open/floor/wood/burn_tile()
	. = ..()
	if(.)
		icon_state = "wood-broken"