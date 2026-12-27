/proc/istool(obj/item/I)
	return istype(I) && length(I.tool_types) // If it has any tool types at all then it's a tool of some kind.

/proc/iswrench(obj/item/I)
	return istype(I) && I.has_tool_type(/decl/tool/wrench)

/proc/isscrewdriver(obj/item/I)
	return istype(I) && I.has_tool_type(/decl/tool/screwdriver)

/proc/iscrowbar(obj/item/I)
	return istype(I) && I.has_tool_type(/decl/tool/crowbar)

/proc/iswirecutter(obj/item/I)
	return istype(I) && I.has_tool_type(/decl/tool/wirecutters)

/proc/iswelder(obj/item/I)
	return istype(I) && I.has_tool_type(/decl/tool/welder)

/proc/ismultitool(obj/item/I)
	return istype(I) && I.has_tool_type(/decl/tool/multitool)

/proc/iscable(obj/item/I)
	return istype(I) && I.has_tool_type(/decl/tool/cable_coil)

/proc/isknife(obj/item/I)
	return istype(I) && I.has_tool_type(/decl/tool/knife)

/proc/isaxe(obj/item/I)
	return istype(I) && I.has_tool_type(/decl/tool/axe)

// Returns the tool type for jobs which either a knife or an axe can do, or null if this isn't one of them.
/proc/get_blade_type(obj/item/I)
	if(isknife(I))
		return GET_DECL_INSTANCE(/decl/tool/knife)
	if(isaxe(I))
		return GET_DECL_INSTANCE(/decl/tool/axe)

// Returns TRUE if this counts as the provided type of tool.
/obj/item/proc/has_tool_type(tool_type)
	return isnotnull(tool_types?[tool_type])

// Returns TRUE if the item matches the provided path, which can be either a type of tool or a type of item.
// This is for lists which can contain both, such as the steps for surgery and building exosuits.
/proc/is_tool_or_type(obj/item/I, path)
	if(ispath(path, /decl/tool))
		return istype(I) && I.has_tool_type(path)
	return istype(I, path)