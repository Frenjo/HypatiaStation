/* Stack type objects!
 * Contains:
 * 		Stacks
 * 		Recipe datum
 * 		Recipe list datum
 */

/*
 * Stacks
 */
/obj/item/stack
	gender = PLURAL
	origin_tech = alist(/decl/tech/materials = 1)
	var/list/datum/recipes
	var/singular_name
	var/amount = 1
	var/max_amount //also see stack recipes initialisation, param "max_res_amount" must be equal to this max_amount

/obj/item/stack/New(loc, amount = null)
	..()
	if(amount)
		src.amount = amount
	return

/obj/item/stack/Destroy()
	if(src && usr && usr.machine == src)
		CLOSE_BROWSER(usr, "window=stack")
	recipes = null
	return ..()

/obj/item/stack/get_examine_text(mob/user)
	. = ..()
	if(!in_range(src, user))
		return
	. += SPAN_INFO("There are <em>[amount]</em> [singular_name]\s in the stack.")

/obj/item/stack/attack_self(mob/user)
	list_recipes(user)

// Shows how many are left in the corner of the stack, for when it's on someone's screen.
/obj/item/stack/proc/show_amount()
	maptext = "<span style='text-align: right; color: white; -dm-text-outline: 1px #000'>[amount]</span>"

/obj/item/stack/proc/list_recipes(mob/user, recipes_sublist)
	if(!recipes)
		return

	if(!src || amount <= 0)
		CLOSE_BROWSER(user, "window=stack")

	user.set_machine(src) //for correct work of onclose
	var/list/recipe_list = recipes
	if(recipes_sublist && recipe_list[recipes_sublist] && istype(recipe_list[recipes_sublist], /datum/stack_recipe_list))
		var/datum/stack_recipe_list/srl = recipe_list[recipes_sublist]
		recipe_list = srl.recipes
	var/t1 = "<HTML><HEAD><title>Constructions from [src]</title></HEAD><body><TT>Amount Left: [src.amount]<br>"
	for(var/i in 1 to length(recipe_list))
		var/E = recipe_list[i]
		if(isnull(E))
			t1 += "<hr>"
			continue

		if(i > 1 && isnotnull(recipe_list[i - 1]))
			t1 += "<br>"

		if(istype(E, /datum/stack_recipe_list))
			var/datum/stack_recipe_list/srl = E
			if(src.amount >= srl.req_amount)
				t1 += "<a href='byond://?src=\ref[src];sublist=[i]'>[srl.title] ([srl.req_amount] [src.singular_name]\s)</a>"
			else
				t1 += "[srl.title] ([srl.req_amount] [src.singular_name]\s)<br>"

		if(istype(E, /datum/stack_recipe))
			var/datum/stack_recipe/R = E
			var/max_multiplier = round(src.amount / R.req_amount)
			var/title
			var/can_build = 1
			can_build = can_build && (max_multiplier>0)
			/*
			if (R.one_per_turf)
				can_build = can_build && !(locate(R.result_type) in usr.loc)
			if (R.on_floor)
				can_build = can_build && isfloorturf(usr.loc)
			*/
			if(R.res_amount > 1)
				title += "[R.res_amount]x [R.title]\s"
			else
				title += "[R.title]"
			title += " ([R.req_amount] [src.singular_name]\s)"
			if(can_build)
				t1 += "<A href='byond://?src=\ref[src];sublist=[recipes_sublist];make=[i]'>[title]</A>  "
			else
				t1 += "[title]"
				continue
			if(R.max_res_amount>1 && max_multiplier>1)
				max_multiplier = min(max_multiplier, round(R.max_res_amount/R.res_amount))
				t1 += " |"
				var/list/multipliers = list(5, 10, 25)
				for(var/n in multipliers)
					if(max_multiplier>=n)
						t1 += " <A href='byond://?src=\ref[src];make=[i];multiplier=[n]'>[n*R.res_amount]x</A>"
				if(!(max_multiplier in multipliers))
					t1 += " <A href='byond://?src=\ref[src];make=[i];multiplier=[max_multiplier]'>[max_multiplier*R.res_amount]x</A>"

	t1 += "</TT></body></HTML>"
	SHOW_BROWSER(user, t1, "window=stack")
	onclose(user, "stack")
	return

/obj/item/stack/can_handle_topic(mob/user)
	. = ..()
	if(!.)
		return
	if(user.restrained() || user.stat || user.get_active_hand() != src)
		return FALSE

/obj/item/stack/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(topic.has("sublist") && !topic.has("make"))
		list_recipes(user, topic.get_num("sublist"))

	else if(topic.has("make"))
		if(amount < 1)
			qdel(src) //Never should happen

		var/list/recipes_list = recipes
		if(topic.has("sublist"))
			var/datum/stack_recipe_list/srl = recipes_list[topic.get_num("sublist")]
			recipes_list = srl.recipes
		var/datum/stack_recipe/R = recipes_list[topic.get_num("make")]
		var/multiplier = topic.get_num("multiplier")
		if(!multiplier)
			multiplier = 1
		if(amount < R.req_amount * multiplier)
			if(R.req_amount * multiplier > 1)
				to_chat(user, SPAN_WARNING("You haven't got enough [src] to build \the [R.req_amount * multiplier] [R.title]\s!"))
			else
				to_chat(user, SPAN_WARNING("You haven't got enough [src] to build \the [R.title]!"))
			return
		if(R.one_per_turf && (locate(R.result_type) in user.loc))
			to_chat(user, SPAN_WARNING("There is another [R.title] here!"))
			return
		if(R.on_floor && !isfloorturf(user.loc))
			to_chat(user, SPAN_WARNING("\The [R.title] must be constructed on the floor!"))
			return
		if(R.time)
			to_chat(user, SPAN_INFO("Building [R.title]..."))
			if(!do_after(user, R.time))
				return
		if(amount < R.req_amount * multiplier)
			return
		var/atom/O = new R.result_type(user.loc)
		O.set_dir(user.dir)
		if(R.max_res_amount > 1)
			var/obj/item/stack/new_item = O
			new_item.amount = R.res_amount * multiplier
			//new_item.add_to_stacks(usr)
		amount -= R.req_amount * multiplier
		if(amount <= 0)
			var/oldsrc = src
			qdel(src) //dont kill proc after del()
			user.before_take_item(oldsrc)
			qdel(oldsrc)
			if(isitem(O))
				user.put_in_hands(O)
		O.add_fingerprint(user)
		//BubbleWrap - so newly formed boxes are empty
		if(isnotnull(O.get_storage()))
			for(var/obj/item/I in O)
				qdel(I)
		//BubbleWrap END
	if(isnotnull(src) && user.machine == src) //do not reopen closed window
		spawn(0)
			interact(user)
			return
	return

/obj/item/stack/proc/use(used)
	if(amount < used)
		return FALSE
	amount -= used

	if(amount <= 0)
		var/oldsrc = src
		qdel(src) //dont kill proc after del()
		if(usr)
			usr.before_take_item(oldsrc)
		qdel(oldsrc)
	return TRUE

/obj/item/stack/proc/add(extra)
	if(amount + extra > max_amount)
		return FALSE
	else
		amount += extra
	return TRUE

/obj/item/stack/proc/add_to_stacks(mob/user)
	for(var/obj/item/stack/item in user.loc)
		if(item == src)
			continue
		if(!istype(item, type))
			continue
		if(item.amount >= item.max_amount)
			continue
		item.handle_attack(src, user)
		to_chat(user, "You add new [item.singular_name] to the stack. It now contains [item.amount] [item.singular_name]\s.")
		if(GC_DESTROYED(src)) // All of it's been added.
			break

// Uses up some of this to make something else, which takes its place in the user's hand if it was the last of it.
/obj/item/stack/proc/use_for(used, obj/item/new_item, mob/user)
	var/was_held = user.get_inactive_hand() == src
	if(use(used) && was_held && GC_DESTROYED(src) && !GC_DESTROYED(new_item))
		user.put_in_hands(new_item)

/obj/item/stack/attack_hand(mob/user)
	if(user.get_inactive_hand() == src)
		var/obj/item/stack/F = new src.type(user, 1)
		F.copy_evidences(src)
		user.put_in_hands(F)
		src.add_fingerprint(user)
		F.add_fingerprint(user)
		use(1)
		if(src && usr.machine == src)
			spawn(0)
				src.interact(usr)
	else
		..()
	return

/obj/item/stack/attackby(obj/item/W, mob/user)
	if(istype(W, src.type))
		var/obj/item/stack/S = W
		if(S.amount >= max_amount)
			return TRUE

		var/to_transfer
		if(user.get_inactive_hand()==src)
			to_transfer = 1
		else
			to_transfer = min(src.amount, S.max_amount - S.amount)
		S.add(to_transfer)

		if(S && usr.machine == S)
			spawn(0) S.interact(usr)
		src.use(to_transfer)

		if(src && usr.machine == src)
			spawn(0)
				src.interact(usr)

	else
		return ..()

/obj/item/stack/proc/copy_evidences(obj/item/stack/from)
	src.blood_DNA = from.blood_DNA
	src.fingerprints = from.fingerprints
	src.hidden_fingerprints = from.hidden_fingerprints
	src.last_fingerprints = from.last_fingerprints
	//TODO bloody overlay


/*
 * Recipe datum
 */
/datum/stack_recipe
	var/title = "ERROR"
	var/result_type
	var/req_amount = 1
	var/res_amount = 1
	var/max_res_amount = 1
	var/time = 0
	var/one_per_turf = 0
	var/on_floor = 0

/datum/stack_recipe/New(title, result_type, req_amount = 1, res_amount = 1, max_res_amount = 1, time = 0, one_per_turf = 0, on_floor = 0)
	src.title = title
	src.result_type = result_type
	src.req_amount = req_amount
	src.res_amount = res_amount
	src.max_res_amount = max_res_amount
	src.time = time
	src.one_per_turf = one_per_turf
	src.on_floor = on_floor


/*
 * Recipe list datum
 */
/datum/stack_recipe_list
	var/title = "ERROR"
	var/list/recipes = null
	var/req_amount = 1

/datum/stack_recipe_list/New(title, recipes, req_amount = 1)
	src.title = title
	src.recipes = recipes
	src.req_amount = req_amount