/decl/hierarchy
	var/name = "Hierarchy"
	var/sort_children = TRUE // If TRUE, children are sorted by name. If FALSE, they stay in the order that they're defined.
	var/decl/hierarchy/parent
	var/list/decl/hierarchy/children

/decl/hierarchy/New()
	. = ..()
	children = list()
	for(var/subtype in subtypesof(type))
		var/decl/hierarchy/child = GET_DECL_INSTANCE(subtype)
		if(child.parent_type != type) // This is a grandchild, so it belongs to one of the children instead.
			continue
		child.parent = src
		if(sort_children)
			dd_insertObjectList(children, child)
		else
			children.Add(child)

/decl/hierarchy/proc/is_category()
	return length(children)

/decl/hierarchy/dd_SortValue()
	return name