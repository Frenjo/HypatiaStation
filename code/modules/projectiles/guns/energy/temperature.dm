/obj/item/gun/energy/temperature
	name = "temperature gun"
	desc = "A gun that changes temperatures."
	icon_state = "freezegun"

	matter_amounts = /datum/design/weapon/temp_gun::materials
	origin_tech = /datum/design/weapon/temp_gun::req_tech

	fire_modes = list(/decl/fire_mode/energy/temperature)

	var/temperature = T20C
	var/current_temperature = T20C

/obj/item/gun/energy/temperature/initialise()
	. = ..()
	START_PROCESSING(PCobj, src)

/obj/item/gun/energy/temperature/Destroy()
	STOP_PROCESSING(PCobj, src)
	return ..()

/obj/item/gun/energy/temperature/load_into_chamber()
	. = ..()
	if(!.)
		return
	var/obj/projectile/temp/shot = in_chamber
	shot.temperature = temperature

/obj/item/gun/energy/temperature/attack_self(mob/living/user)
	user.set_machine(src)
	var/temp_text = ""
	if(temperature > (T0C - 50))
		temp_text = "<FONT color=black>[temperature] ([round(temperature-T0C)]&deg;C) ([round(temperature*1.8-459.67)]&deg;F)</FONT>"
	else
		temp_text = "<FONT color=blue>[temperature] ([round(temperature-T0C)]&deg;C) ([round(temperature*1.8-459.67)]&deg;F)</FONT>"

	var/dat = {"<B>Freeze Gun Configuration: </B><BR>
	Current output temperature: [temp_text]<BR>
	Target output temperature: <A href='byond://?src=\ref[src];temp=-100'>-</A> <A href='byond://?src=\ref[src];temp=-10'>-</A> <A href='byond://?src=\ref[src];temp=-1'>-</A> [current_temperature] <A href='byond://?src=\ref[src];temp=1'>+</A> <A href='byond://?src=\ref[src];temp=10'>+</A> <A href='byond://?src=\ref[src];temp=100'>+</A><BR>
	"}

	SHOW_BROWSER(user, dat, "window=freezegun;size=450x300;can_resize=1;can_close=1;can_minimize=1")
	onclose(user, "window=freezegun", src)

/obj/item/gun/energy/temperature/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	user.set_machine(src)
	add_fingerprint(user)

	if(topic.has("temp"))
		var/amount = topic.get_num("temp")
		if(amount > 0)
			current_temperature = min(500, current_temperature + amount)
		else
			current_temperature = max(0, current_temperature + amount)

	if(ismob(loc))
		attack_self(loc)

/obj/item/gun/energy/temperature/process()
	// More extreme temperatures cost more.
	if(temperature <= 100 || temperature > 400)
		charge_cost = 1000
	else if(temperature <= 250 || temperature > 300)
		charge_cost = 500
	else
		charge_cost = 100

	if(current_temperature != temperature)
		var/difference = abs(current_temperature - temperature)
		if(difference >= 10)
			if(current_temperature < temperature)
				temperature -= 10
			else
				temperature += 10
		else
			temperature = current_temperature