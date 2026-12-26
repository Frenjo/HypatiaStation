/obj/item/assembly
	name = "assembly"
	desc = "A small electronic device that should never exist."
	icon = 'icons/obj/items/assemblies/new_assemblies.dmi'
	icon_state = ""
	obj_flags = OBJ_FLAG_CONDUCT
	w_class = WEIGHT_CLASS_SMALL
	matter_amounts = alist(/decl/material/plastic = 100)
	throwforce = 2
	throw_speed = 3
	throw_range = 10
	origin_tech = alist(/decl/tech/magnets = 1)

	var/secured = 1
	var/list/attached_overlays = null
	var/obj/item/assembly_holder/holder = null
	var/cooldown = 0	//To prevent spam
	var/wires = WIRE_RECEIVE | WIRE_PULSE

//What the device does when turned on
/obj/item/assembly/proc/activate()
	return

//Called when another assembly acts on this one, var/radio will determine where it came from for wire calcs
/obj/item/assembly/proc/pulsed(radio = 0)
	return

//Called when this device attempts to act on another device, var/radio determines if it was sent via radio or direct
/obj/item/assembly/proc/pulse(radio = 0)
	return

//Code that has to happen when the assembly is un\secured goes here
/obj/item/assembly/proc/toggle_secure()
	return

//Called when an assembly is attacked by another
/obj/item/assembly/proc/attach_assembly(obj/A, mob/user)
	return

//Called via spawn(10) to have it count down the cooldown var
/obj/item/assembly/proc/process_cooldown()
	return

//Called when the holder is moved
/obj/item/assembly/proc/holder_movement()
	return

//Called when attack_self is called
/obj/item/assembly/can_handle_topic(mob/user)
	. = ..()
	if(!.)
		return
	if(!user.is_free_to_act() || !in_range(loc, user))
		return FALSE

/obj/item/assembly/interact(mob/user)
	return

/obj/item/assembly/process_cooldown()
	cooldown--
	if(cooldown <= 0)
		return FALSE
	spawn(10)
		process_cooldown()
	return TRUE

/obj/item/assembly/pulsed(radio = 0)
	if(holder && (wires & WIRE_RECEIVE))
		activate()
	if(radio && (wires & WIRE_RADIO_RECEIVE))
		activate()
	return TRUE

/obj/item/assembly/pulse(radio = 0)
	if(holder && (wires & WIRE_PULSE))
		holder.process_activation(src, 1, 0)
	if(holder && (wires & WIRE_PULSE_SPECIAL))
		holder.process_activation(src, 0, 1)
//	if(radio && (wires & WIRE_RADIO_PULSE))
		//Not sure what goes here quite yet send signal?
	return TRUE

/obj/item/assembly/activate()
	if(!secured || (cooldown > 0))
		return FALSE
	cooldown = 2
	spawn(10)
		process_cooldown()
	return TRUE

/obj/item/assembly/toggle_secure()
	secured = !secured
	update_icon()
	return secured

/obj/item/assembly/attach_assembly(obj/item/assembly/A, mob/user)
	holder = new/obj/item/assembly_holder(GET_TURF(src))
	if(holder.attach(A, src, user))
		to_chat(user, SPAN_INFO("You attach \the [A] to \the [src]!"))
		return TRUE
	return FALSE

/obj/item/assembly/attack_tool(obj/item/tool, mob/user)
	if(isscrewdriver(tool))
		var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(screwdriver.do_job(tool, user, src))
			to_chat(user, SPAN_INFO("\The [src] [toggle_secure() ? "is ready" : "can now be attached"]!"))
		return TRUE

	return ..()

/obj/item/assembly/attack_by(obj/item/I, mob/user)
	if(isassembly(I))
		var/obj/item/assembly/other = I
		if(!other.secured && !secured)
			attach_assembly(other, user)
			return TRUE

	return ..()

/obj/item/assembly/process()
	return PROCESS_KILL

/obj/item/assembly/get_examine_text(mob/user)
	. = ..()
	if(!in_range(src, user) && loc != user)
		return

	if(secured)
		. += SPAN_INFO("It is ready!")
	else
		. += SPAN_INFO("It can be attached!")

/obj/item/assembly/attack_self(mob/user)
	if(!user)
		return FALSE
	user.set_machine(src)
	interact(user)
	return TRUE

/obj/item/assembly/interact(mob/user)
	return //HTML MENU FOR WIRES GOES HERE

/*
	var/small_icon_state = null//If this obj will go inside the assembly use this for icons
	var/list/small_icon_state_overlays = null//Same here
	var/obj/holder = null
	var/cooldown = 0//To prevent spam

	proc
		Activate()//Called when this assembly is pulsed by another one
		Process_cooldown()//Call this via spawn(10) to have it count down the cooldown var
		Attach_Holder(var/obj/H, var/mob/user)//Called when an assembly holder attempts to attach, sets src's loc in here


	Activate()
		if(cooldown > 0)
			return 0
		cooldown = 2
		spawn(10)
			Process_cooldown()
		//Rest of code here
		return 0


	Process_cooldown()
		cooldown--
		if(cooldown <= 0)	return 0
		spawn(10)
			Process_cooldown()
		return 1


	Attach_Holder(var/obj/H, var/mob/user)
		if(!H)	return 0
		if(!H.IsAssemblyHolder())	return 0
		//Remember to have it set its loc somewhere in here
*/