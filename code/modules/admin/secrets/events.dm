/*
 * Event Secrets
 *
 * Most of these just start a random event.
 */
/decl/hierarchy/admin_secret/event
	// The typepath of the event to start.
	var/event_type = null
	// What the other admins are told, after the user's name.
	var/admin_message = null
	// What the log says, after the user's name. This is as well as the usual message for using a secret.
	var/log_message = null

/decl/hierarchy/admin_secret/event/execute(mob/user, datum/admins/admin)
	if(isnotnull(log_message))
		log_admin("[key_name(user)] [log_message]")
	message_admins("[key_name_admin(user)] [admin_message]")
	new event_type()
	return TRUE

/decl/hierarchy/admin_secret/event/gravity
	name = "Toggle Station Artificial Gravity"
	feedback_code = "Grav"

/decl/hierarchy/admin_secret/event/gravity/can_activate(mob/user)
	if(isnull(global.PCticker?.mode))
		to_chat(user, "Please wait until the game starts! Not sure how it will work otherwise.")
		return FALSE
	return TRUE

/decl/hierarchy/admin_secret/event/gravity/execute(mob/user, datum/admins/admin)
	global.PCticker.gravity_is_on = !global.PCticker.gravity_is_on
	for_no_type_check(var/area/A, GLOBL.area_list)
		A.set_gravity(global.PCticker.gravity_is_on)

	var/state = global.PCticker.gravity_is_on ? "on" : "off"
	log_admin("[key_name(user)] toggled gravity [state].")
	message_admins(SPAN_INFO("[key_name_admin(user)] toggled gravity [state]."))
	if(global.PCticker.gravity_is_on)
		priority_announce("Gravity generators are again functioning within normal parameters. Sorry for any inconvenience.")
	else
		priority_announce("Feedback surge detected in mass-distributions systems. Artifical gravity has been disabled whilst the system reinitializes. Further failures may result in a gravitational collapse and formation of blackholes. Have a nice day.")
	return TRUE

/decl/hierarchy/admin_secret/event/meteor_wave
	name = "Spawn a Wave of Meteors"
	note = "<i>(aka lagocolyptic shower)</i>"
	feedback_code = "Meteor"
	event_type = /datum/round_event/meteor_wave
	admin_message = "spawned a meteor wave."
	log_message = "spawned a meteor wave"

/decl/hierarchy/admin_secret/event/gravitational_anomaly
	name = "Spawn a Gravitational Anomaly"
	note = "<i>(aka lagitational anomolag)</i>"
	feedback_code = "GA"
	event_type = /datum/round_event/gravitational_anomaly
	admin_message = "has spawned a gravitational anomaly."

/decl/hierarchy/admin_secret/event/wormholes
	name = "Spawn Wormholes"
	feedback_code = "STA"
	event_type = /datum/round_event/wormholes
	admin_message = "has spawned wormholes."

/decl/hierarchy/admin_secret/event/blob
	name = "Spawn Blob"
	feedback_code = "Blob"
	event_type = /datum/round_event/blob
	admin_message = "spawned a blob."
	log_message = "spawned a blob"

/decl/hierarchy/admin_secret/event/aliens
	name = "Trigger a Xenomorph Infestation"
	feedback_code = "Aliens"
	event_type = /datum/round_event/alien_infestation
	admin_message = "attempted an alien infestation"
	log_message = "spawned an alien infestation"

/decl/hierarchy/admin_secret/event/borers
	name = "Trigger a Cortical Borer Infestation"
	feedback_code = "Borers"
	event_type = /datum/round_event/borer_infestation
	admin_message = "spawned a cortical borer infestation."
	log_message = "spawned a cortical borer infestation."

// TODO: This doesn't actually do anything, other than being logged.
/decl/hierarchy/admin_secret/event/silent_alien
	name = "Spawn an Alien Silently"

/decl/hierarchy/admin_secret/event/silent_alien/execute(mob/user, datum/admins/admin)
	return TRUE

/decl/hierarchy/admin_secret/event/spiders
	name = "Trigger a Spider Infestation"
	feedback_code = "SL"
	event_type = /datum/round_event/spider_infestation
	admin_message = "has spawned spiders."

// These share a line in the panel.
/decl/hierarchy/admin_secret/event/send_in
	name = "Send In a"

/decl/hierarchy/admin_secret/event/send_in/space_ninja
	name = "Space Ninja"
	feedback_code = "SN"
	event_type = /datum/round_event/space_ninja
	admin_message = "attempted to send in a space ninja."

/decl/hierarchy/admin_secret/event/send_in/space_ninja/execute(mob/user, datum/admins/admin)
	if(!GLOBL.toggle_space_ninja)
		return FALSE
	return ..()

/decl/hierarchy/admin_secret/event/send_in/strike_team
	name = "Strike Team"
	feedback_code = "Strike"
	manual_feedback = TRUE

/decl/hierarchy/admin_secret/event/send_in/strike_team/execute(mob/user, datum/admins/admin)
	if(user.client.strike_team())
		record_feedback()
	return TRUE

/decl/hierarchy/admin_secret/event/carp
	name = "Trigger a Carp Migration"
	feedback_code = "C"
	event_type = /datum/round_event/carp_migration
	admin_message = "has spawned carp."

/decl/hierarchy/admin_secret/event/carp/execute(mob/user, datum/admins/admin)
	var/choice = input(user, "You sure you want to spawn carp?") in list("Badmin", "Cancel")
	if(choice == "Badmin")
		..()
	return TRUE

/decl/hierarchy/admin_secret/event/radiation
	name = "Irradiate The Station"
	feedback_code = "R"
	event_type = /datum/round_event/storm/radiation
	admin_message = "has irradiated the station."

/decl/hierarchy/admin_secret/event/prison_break
	name = "Trigger a Prison Break"
	feedback_code = "PB"
	event_type = /datum/round_event/prison_break
	admin_message = "has allowed a prison break."

/decl/hierarchy/admin_secret/event/virus
	name = "Trigger a Virus Outbreak"
	feedback_code = "V"

/decl/hierarchy/admin_secret/event/virus/execute(mob/user, datum/admins/admin)
	var/answer = alert(user, "Do you want this to be a greater disease or a lesser one?", null, "Greater", "Lesser")
	if(answer == "Lesser")
		virus2_lesser_infection()
		message_admins("[key_name_admin(user)] has triggered a lesser virus outbreak.")
	else
		virus2_greater_infection()
		message_admins("[key_name_admin(user)] has triggered a greater virus outbreak.")
	return TRUE

/decl/hierarchy/admin_secret/event/immovable_rod
	name = "Spawn an Immovable Rod"
	feedback_code = "IR"
	event_type = /datum/round_event/immovable_rod
	admin_message = "has sent an immovable rod to the station."

// These share a line in the panel.
/decl/hierarchy/admin_secret/event/ion_storm
	name = "Spawn an Ion Storm"

/decl/hierarchy/admin_secret/event/ion_storm/standard
	name = "Standard Ion Storm"
	button_text = "Standard"
	feedback_code = "I"
	event_type = /datum/round_event/storm/ion
	admin_message = "triggered an ion storm"

/decl/hierarchy/admin_secret/event/ion_storm/severe
	name = "Severe Ion Storm"
	button_text = "Severe"
	feedback_code = "ISL"
	event_type = /datum/round_event/storm/ion_large
	admin_message = "triggered a severe ion storm"

/decl/hierarchy/admin_secret/event/space_vines
	name = "Spawn Space-Vines"
	feedback_code = "K"
	event_type = /datum/round_event/spacevine
	admin_message = "has spawned spacevines"

/decl/hierarchy/admin_secret/event/communications_blackout
	name = "Trigger a Communications Blackout"
	feedback_code = "CB"

/decl/hierarchy/admin_secret/event/communications_blackout/execute(mob/user, datum/admins/admin)
	var/answer = alert(user, "Would you like to alert the crew?", "Alert", "Yes", "No")
	if(answer == "Yes")
		new /datum/round_event/communications_blackout()
	else
		new /datum/round_event/communications_blackout(TRUE)
	message_admins("[key_name_admin(user)] triggered a communications blackout.")
	return TRUE

/decl/hierarchy/admin_secret/event/processor_overload
	name = "Trigger a Processor Overload"
	feedback_code = "PO"
	event_type = /datum/round_event/processor_overload
	admin_message = "triggered a processor overload."

// These share a line in the panel.
/decl/hierarchy/admin_secret/event/electrical_storm
	name = "Spawn an Electrical Storm"

/decl/hierarchy/admin_secret/event/electrical_storm/standard
	name = "Standard Electrical Storm"
	button_text = "Standard"
	feedback_code = "EL"
	event_type = /datum/round_event/storm/electrical
	admin_message = "triggered an electrical storm."

/decl/hierarchy/admin_secret/event/electrical_storm/severe
	name = "Severe Electrical Storm"
	button_text = "Severe"
	feedback_code = "ESL"
	event_type = /datum/round_event/storm/electrical/large
	admin_message = "triggered a severe electrical storm."

// These share a line in the panel.
/decl/hierarchy/admin_secret/event/space_dust
	name = "Spawn Space Dust"
	feedback_code = "SD"

/decl/hierarchy/admin_secret/event/space_dust/weak
	name = "Weak Space Dust"
	button_text = "Weak"
	event_type = /datum/round_event/space_dust/weak
	admin_message = "triggered weak space dust."

/decl/hierarchy/admin_secret/event/space_dust/normal
	name = "Normal Space Dust"
	button_text = "Normal"
	event_type = /datum/round_event/space_dust
	admin_message = "triggered normal space dust."

/decl/hierarchy/admin_secret/event/space_dust/strong
	name = "Strong Space Dust"
	button_text = "Strong"
	event_type = /datum/round_event/space_dust/strong
	admin_message = "triggered strong space dust."

/decl/hierarchy/admin_secret/event/space_dust/super
	name = "Super Space Dust"
	button_text = "Super"
	event_type = /datum/round_event/space_dust/super
	admin_message = "triggered super space dust."

// These share a line in the panel.
/decl/hierarchy/admin_secret/event/portal_storm
	name = "Spawn a Portal Storm"

/decl/hierarchy/admin_secret/event/portal_storm/syndicate
	name = "Syndicate Portal Storm"
	button_text = "Syndicate"
	feedback_code = "SD"
	event_type = /datum/round_event/storm/portal/syndicate
	admin_message = "triggered a syndie portal storm."

/decl/hierarchy/admin_secret/event/portal_storm/narsie
	name = "Nar'sie Portal Storm"
	button_text = "Nar'sie"
	feedback_code = "SD"
	event_type = /datum/round_event/storm/portal/narsie
	admin_message = "triggered a cult portal storm."