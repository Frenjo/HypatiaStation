/* Table parts and rack parts
 * Contains:
 *		Table Parts
 *		Reinforced Table Parts
 *		Wooden Table Parts
 *		Operating Table Parts
 *		Rack Parts
 */

/*
 * Table Parts
 */
/obj/item/table_parts/attack_self(mob/user)
	new /obj/structure/table(user.loc)
	user.drop_item()
	qdel(src)
	return

/obj/item/table_parts/attack_tool(obj/item/tool, mob/user)
	if(iswrench(tool))
		var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(wrench.do_job(tool, user, src))
			new /obj/item/stack/sheet/steel(user.loc)
			qdel(src)
		return TRUE

	return ..()

/obj/item/table_parts/attack_by(obj/item/I, mob/user)
	if(type != /obj/item/table_parts) // Only plain ones can be turned into something else.
		return ..()

	if(istype(I, /obj/item/stack/rods))
		var/obj/item/stack/rods/rods = I
		if(!rods.use(4))
			to_chat(user, SPAN_WARNING("You need at least four rods to do this."))
			return TRUE
		new /obj/item/table_parts/reinforced(user.loc)
		to_chat(user, SPAN_NOTICE("You reinforce \the [src]."))
		qdel(src)
		return TRUE

	if(istype(I, /obj/item/stack/sheet/silver))
		var/obj/item/stack/sheet/silver/silver = I
		if(!silver.use(1))
			return TRUE
		new /obj/item/table_parts/operating(user.loc)
		to_chat(user, SPAN_NOTICE("You plate \the [src] with silver."))
		qdel(src)
		return TRUE

	return ..()

/*
 * Reinforced Table Parts
 */
/obj/item/table_parts/reinforced/attack_self(mob/user)
	new /obj/structure/table/reinforced(user.loc)
	user.drop_item()
	qdel(src)
	return

/obj/item/table_parts/reinforced/attack_tool(obj/item/tool, mob/user)
	if(iswrench(tool))
		var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(wrench.do_job(tool, user, src))
			new /obj/item/stack/sheet/steel(user.loc)
			new /obj/item/stack/rods(user.loc)
			qdel(src)
		return TRUE

	return ..()

/*
 * Wooden Table Parts
 */
/obj/item/table_parts/wood/attack_self(mob/user)
	new /obj/structure/table/woodentable(user.loc)
	user.drop_item()
	qdel(src)
	return

/obj/item/table_parts/wood/attack_tool(obj/item/tool, mob/user)
	if(iswrench(tool))
		var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(wrench.do_job(tool, user, src))
			new /obj/item/stack/sheet/wood(user.loc)
			qdel(src)
		return TRUE

	return ..()

/*
 * Operating Table Parts
 */
/obj/item/table_parts/operating/attack_self(mob/user)
	if(!isturf(user.loc))
		return
	if((locate(/obj/structure/table) in user.loc) || (locate(/obj/machinery/optable) in user.loc))
		to_chat(user, SPAN_WARNING("There's already a table here."))
		return
	var/obj/machinery/optable/table = new /obj/machinery/optable(user.loc)
	table.add_fingerprint(user)
	user.drop_item()
	qdel(src)

/obj/item/table_parts/operating/attack_tool(obj/item/tool, mob/user)
	if(iswrench(tool))
		var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(wrench.do_job(tool, user, src))
			new /obj/item/stack/sheet/steel(user.loc)
			new /obj/item/stack/sheet/silver(user.loc)
			qdel(src)
		return TRUE

	return ..()

/*
 * Rack Parts
 */
/obj/item/rack_parts/attack_self(mob/user)
	var/obj/structure/rack/R = new /obj/structure/rack(user.loc)
	R.add_fingerprint(user)
	user.drop_item()
	qdel(src)
	return

/obj/item/rack_parts/attack_tool(obj/item/tool, mob/user)
	if(iswrench(tool))
		var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(wrench.do_job(tool, user, src))
			new /obj/item/stack/sheet/steel(user.loc)
			qdel(src)
		return TRUE

	return ..()