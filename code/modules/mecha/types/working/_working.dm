/obj/mecha/working
	internal_damage_threshold = 60

	var/list/atom/movable/cargo = list()
	var/cargo_capacity = 5

/obj/mecha/working/Destroy()
	unload_all_cargo()
	return ..()

/obj/mecha/working/Exit(atom/movable/O)
	if(isnotnull(O) && (O in cargo))
		return FALSE
	return ..()

/obj/mecha/working/get_ui_cargo_height()
	return 48 + (max(ceil(cargo_capacity / 2), 1) * 24) // The cargo is in two columns.

/obj/mecha/working/get_ui_data()
	. = ..()
	var/list/cargo_data = list()
	for_no_type_check(var/atom/movable/mover, cargo)
		cargo_data += list(alist("id" = "\ref[mover]", "name" = mover.name))
	.["cargo"] = cargo_data
	.["cargo_capacity"] = cargo_capacity

/obj/mecha/working/handle_pilot_topic(mob/user, datum/topic_input/topic)
	. = ..()
	if(topic.has("drop_from_cargo"))
		var/atom/movable/mover = topic.get_and_locate("drop_from_cargo")
		if(isnotnull(mover) && (mover in cargo))
			occupant_message(SPAN_INFO("You unload [mover]."))
			mover.forceMove(GET_TURF(src))
			cargo.Remove(mover)
			log_message("Unloaded [mover]. Cargo compartment capacity: [cargo_capacity - length(cargo)]")

/obj/mecha/working/proc/unload_all_cargo()
	if(isemptylist(cargo))
		return
	for_no_type_check(var/atom/movable/mover, cargo) // Dumps contents of stored cargo.
		mover.forceMove(loc)
		cargo.Remove(mover)
		step_rand(mover)