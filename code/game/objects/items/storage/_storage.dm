// To clarify:
// For use_to_pickup and allow_quick_gather functionality,
// see /datum/storage and item/attackby() (code/game/objects/items/_item.dm)
// Do not remove this functionality without good reason, cough reagent_containers cough.
// -Sayu

/obj/item/storage
	name = "storage"
	icon = 'icons/obj/storage/storage.dmi'

	storage_type = /datum/storage

// Returns this thing's storage, if it can hold items.
/atom/proc/get_storage()
	RETURN_TYPE(/datum/storage)

	return null

/obj/get_storage()
	return storage

// Returns the storage which this is directly inside of, if there is any.
/atom/proc/get_containing_storage()
	RETURN_TYPE(/datum/storage)

	return loc?.get_storage()

//Returns the storage depth of an atom. This is the number of storage items the atom is contained in before reaching toplevel (the area).
//Returns -1 if the atom was not found on container.
/atom/proc/storage_depth(atom/container)
	var/depth = 0
	var/atom/cur_atom = src

	while(cur_atom && !(cur_atom in container.contents))
		if(isarea(cur_atom))
			return -1
		if(isnotnull(cur_atom.get_containing_storage()))
			depth++
		cur_atom = cur_atom.loc

	if(isnull(cur_atom))
		return -1	//inside something with a null loc.

	return depth

//Like storage depth, but returns the depth to the nearest turf
//Returns -1 if no top level turf (a loc was null somewhere, or a non-turf atom's loc was an area somehow).
/atom/proc/storage_depth_turf()
	var/depth = 0
	var/atom/cur_atom = src

	while(cur_atom && !isturf(cur_atom))
		if(isarea(cur_atom))
			return -1
		if(isnotnull(cur_atom.get_containing_storage()))
			depth++
		cur_atom = cur_atom.loc

	if(isnull(cur_atom))
		return -1	//inside something with a null loc.

	return depth