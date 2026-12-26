//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:31

//  Beacon randomly spawns in space
//	When a non-traitor (no special role in /mind) uses it, he is given the choice to become a traitor
//	If he accepts there is a random chance he will be accepted, rejected, or rejected and killed
//	Bringing certain items can help improve the chance to become a traitor

/obj/machinery/syndicate_beacon
	name = "ominous beacon"
	desc = "This looks suspicious..."
	icon = 'icons/obj/items/devices/device.dmi'
	icon_state = "syndbeacon"

	anchored = TRUE
	density = TRUE

	var/temptext = ""
	var/selfdestructing = 0
	var/charges = 1

/obj/machinery/syndicate_beacon/attack_hand(mob/user)
	usr.set_machine(src)
	var/dat = "<font color=#005500><i>Scanning [pick("retina pattern", "voice print", "fingerprints", "dna sequence")]...<br>Identity confirmed,<br></i></font>"
	if(user.is_person() || isAI(user))
		if(is_special_character(user))
			dat += "<font color=#07700><i>Operative record found. Greetings, Agent [user.name].</i></font><br>"
		else if(charges < 1)
			dat += "<TT>Connection severed.</TT><BR>"
		else
			var/honorific = "Mr."
			if(user.gender == FEMALE)
				honorific = "Ms."
			dat += "<font color=red><i>Identity not found in operative database. What can the Syndicate do for you today, [honorific] [user.name]?</i></font><br>"
			if(!selfdestructing)
				dat += "<br><br><A href='byond://?src=\ref[src];betraitor=1;traitormob=\ref[user]'>\"[pick("I want to switch teams.", "I want to work for you.", "Let me join you.", "I can be of use to you.", "You want me working for you, and here's why...", "Give me an objective.", "How's the 401k over at the Syndicate?")]\"</A><BR>"
	dat += temptext
	SHOW_BROWSER(user, dat, "window=syndbeacon")
	onclose(user, "syndbeacon")

/obj/machinery/syndicate_beacon/Topic(href, href_list)
	. = ..()
	if(href_list["betraitor"])
		if(charges < 1)
			src.updateUsrDialog()
			return
		var/mob/M = locate(href_list["traitormob"])
		if(M.mind.has_special_role(/decl/special_role/traitor) || M.mind.has_special_role(/decl/special_role/operative) \
		|| M.mind.has_special_role(/decl/special_role/syndicate_commando))
			temptext = "<i>We have no need for you at this time. Have a pleasant day.</i><br>"
			src.updateUsrDialog()
			return
		charges -= 1
		if(prob(50))
			temptext = "<font color=red><i><b>Double-crosser. You planned to betray us from the start. Allow us to repay the favor in kind.</b></i></font>"
			src.updateUsrDialog()
			spawn(rand(50, 200))
				selfdestruct()
			return
		if(M.is_person())
			var/decl/special_role/traitor/traitor_role = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
			var/mob/living/carbon/human/N = M
			traitor_role.setup(N, TRAITOR_BEACON)
			to_chat(M, "<B>You have joined the ranks of the Syndicate and become a traitor to the station!</B>")
			message_admins("[N]/([N.ckey]) has accepted a traitor objective from a Syndicate beacon.")

	src.add_fingerprint(usr)
	src.updateUsrDialog()
	return

/obj/machinery/syndicate_beacon/proc/selfdestruct()
	selfdestructing = 1
	spawn()
		explosion(src.loc, rand(3,8), rand(1,3), 1, 10)


#define SCREWED 32
/obj/machinery/singularity_beacon //not the best place for it but it's a hack job anyway -- Urist
	name = "ominous beacon"
	desc = "This looks suspicious..."
	icon = 'icons/obj/singularity.dmi'
	icon_state = "beacon"

	anchored = FALSE
	density = TRUE
	layer = MOB_LAYER - 0.1 //so people can't hide it and it's REALLY OBVIOUS
	stat = 0

	var/active = 0 //It doesn't use up power, so use_power wouldn't really suit it
	var/icontype = "beacon"
	var/obj/structure/cable/attached = null

/obj/machinery/singularity_beacon/Destroy()
	if(active)
		Deactivate()
	attached = null
	return ..()

/obj/machinery/singularity_beacon/proc/Activate(mob/user = null)
	if(!checkWirePower())
		if(user)
			to_chat(user, SPAN_WARNING("The connected wire doesn't have enough current."))
		return
	for(var/obj/singularity/singulo in GLOBL.movable_atom_list)
		if(singulo.z == z)
			singulo.target = src
	icon_state = "[icontype]1"
	active = 1
	if(user)
		to_chat(user, SPAN_INFO("You activate the beacon."))

/obj/machinery/singularity_beacon/proc/Deactivate(mob/user = null)
	for(var/obj/singularity/singulo in GLOBL.movable_atom_list)
		if(singulo.target == src)
			singulo.target = null
	icon_state = "[icontype]0"
	active = 0
	if(user)
		to_chat(user, SPAN_INFO("You deactivate the beacon."))

/obj/machinery/singularity_beacon/attack_ai(mob/user)
	return

/obj/machinery/singularity_beacon/attack_hand(mob/user)
	if(stat & SCREWED)
		return active ? Deactivate(user) : Activate(user)
	else
		to_chat(user, SPAN_WARNING("You need to screw the beacon to the floor first!"))
		return

/obj/machinery/singularity_beacon/attack_tool(obj/item/tool, mob/user)
	if(isscrewdriver(tool))
		if(active)
			to_chat(user, SPAN_WARNING("You need to deactivate the beacon first!"))
			return TRUE

		var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(stat & SCREWED)
			if(screwdriver.do_job(tool, user, src, message = SPAN_INFO("You unscrew the beacon from the floor.")))
				stat &= ~SCREWED
				anchored = FALSE
				attached = null
			return TRUE

		var/turf/T = loc
		if(isturf(T) && !T.intact)
			attached = locate() in T
		if(isnull(attached))
			to_chat(user, SPAN_WARNING("This device must be placed over an exposed cable."))
			return TRUE

		if(screwdriver.do_job(tool, user, src, message = SPAN_INFO("You screw the beacon to the floor and attach the cable.")))
			stat |= SCREWED
			anchored = TRUE
		return TRUE

	return ..()

/*
* Added for a simple way to check power. Verifies that the beacon
* is connected to a wire, the wire is part of a powernet (that part's
* sort of redundant, since all wires either join or create one when placed)
* and that the powernet has at least 1500 power units available for use.
* Doesn't use them, though, just makes sure they're there.
* - QualityVan, Aug 11 2012
*/
/obj/machinery/singularity_beacon/proc/checkWirePower()
	if(!attached)
		return FALSE
	var/datum/powernet/PN = attached.get_powernet()
	if(!PN)
		return FALSE
	if(PN.avail < 1500)
		return FALSE
	return TRUE

/obj/machinery/singularity_beacon/process()
	if(!active)
		return
	else
		if(!checkWirePower())
			Deactivate()
	return

/obj/machinery/singularity_beacon/syndicate
	icontype = "beaconsynd"
	icon_state = "beaconsynd0"
#undef SCREWED