/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<SPIDEROS>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
The suit's built-in computer.
*/

//=======//SUIT VERBS//=======//

/obj/item/clothing/suit/space/ninja/proc/spideros()
	set name = "Display SpiderOS"
	set desc = "Utilize built-in computer system."
	set category = "Ninja Equip"

	if(controller == NINJA_WEARER_CONTROL && !suit_busy && !kamikaze)
		display_spideros()
	else
		to_chat(affecting, SPAN_WARNING("The interface is locked!"))
	return

//=======//SPIDEROS PROC//=======//

/obj/item/clothing/suit/space/ninja/proc/display_spideros()
	if(!affecting)	return//If no mob is wearing the suit. I almost forgot about this variable.
	var/mob/living/carbon/human/U = affecting
	var/mob/living/silicon/ai/A = AI
	var/display_to = controller == NINJA_WEARER_CONTROL ? U : A//Who do we want to display certain messages to?

	var/dat = "<html><head><title>SpiderOS</title></head><body bgcolor=\"#3D5B43\" text=\"#B65B5B\"><style>a, a:link, a:visited, a:active, a:hover { color: #B65B5B; }img {border-style:none;}</style>"
	dat += "<a href='byond://?src=\ref[src];choice=Refresh'><img src=sos_7.png> Refresh</a>"
	if(spideros)
		dat += " | <a href='byond://?src=\ref[src];choice=Return'><img src=sos_1.png> Return</a>"
	dat += " | <a href='byond://?src=\ref[src];choice=Close'><img src=sos_8.png> Close</a>"
	dat += "<br>"
	if(controller == NINJA_WEARER_CONTROL)
		dat += "<h2 ALIGN=CENTER>SpiderOS v.1.337</h2>"
		dat += "Welcome, <b>[U.real_name]</b>.<br>"
	else
		dat += "<h2 ALIGN=CENTER>SpiderOS v.<b>ERR-RR00123</b></h2>"
	dat += "<br>"
	dat += "<img src=sos_10.png> Current Time: [worldtime2text()]<br>"
	dat += "<img src=sos_9.png> Battery Life: [round(cell.charge/100)]%<br>"
	dat += "<img src=sos_11.png> Smoke Bombs: \Roman [smoke_bombs]<br>"
	dat += "<img src=sos_14.png> pai Device: "
	if(pai)
		dat += "<a href='byond://?src=\ref[src];choice=Configure pAI'>Configure</a>"
		dat += " | "
		dat += "<a href='byond://?src=\ref[src];choice=Eject pAI'>Eject</a>"
	else
		dat += "None Detected"
	dat += "<br><br>"

	switch(spideros)
		if(0)
			dat += "<h4><img src=sos_1.png> Available Functions:</h4>"
			dat += "<ul>"
			dat += "<li><a href='byond://?src=\ref[src];choice=7'><img src=sos_4.png> Research Stored</a></li>"
			if(controller == NINJA_WEARER_CONTROL)
				if(AI)
					dat += "<li><a href='byond://?src=\ref[src];choice=5'><img src=sos_13.png> AI Status</a></li>"
			else
				dat += "<li><a href='byond://?src=\ref[src];choice=Shock'><img src=sos_4.png> Shock [U.real_name]</a></li>"
				dat += "<li><a href='byond://?src=\ref[src];choice=6'><img src=sos_6.png> Activate Abilities</a></li>"
			dat += "<li><a href='byond://?src=\ref[src];choice=3'><img src=sos_3.png> Medical Screen</a></li>"
			dat += "<li><a href='byond://?src=\ref[src];choice=1'><img src=sos_5.png> Atmos Scan</a></li>"
			dat += "<li><a href='byond://?src=\ref[src];choice=2'><img src=sos_12.png> Messenger</a></li>"
			if(controller == NINJA_WEARER_CONTROL)
				dat += "<li><a href='byond://?src=\ref[src];choice=4'><img src=sos_6.png> Other</a></li>"
			dat += "</ul>"
		if(3)
			dat += "<h4><img src=sos_3.png> Medical Report:</h4>"
			if(U.dna)
				dat += "<b>Fingerprints</b>: <i>[md5(U.dna.uni_identity)]</i><br>"
				dat += "<b>Unique identity</b>: <i>[U.dna.unique_enzymes]</i><br>"
			dat += "<h4>Overall Status: [U.stat > 1 ? "dead" : "[U.health]% healthy"]</h4>"
			dat += "<h4>Nutrition Status: [U.nutrition]</h4>"
			dat += "Oxygen loss: [U.getOxyLoss()]"
			dat += " | Toxin levels: [U.getToxLoss()]<br>"
			dat += "Burn severity: [U.getFireLoss()]"
			dat += " | Brute trauma: [U.getBruteLoss()]<br>"
			dat += "Radiation Level: [U.radiation] rad<br>"
			dat += "Body Temperature: [U.bodytemperature-T0C]&deg;C ([U.bodytemperature*1.8-459.67]&deg;F)<br>"

			for_no_type_check(var/datum/disease/D, U.viruses)
				dat += "Warning: Virus Detected. Name: [D.name].Type: [D.spread]. Stage: [D.stage]/[D.max_stages]. Possible Cure: [D.cure].<br>"
			dat += "<ul>"
			for_no_type_check(var/datum/reagent/R, reagents.reagent_list)
				if(istype(R, /datum/reagent/radium) && controller == NINJA_WEARER_CONTROL)//Can only directly inject radium when AI is in control.
					continue
				dat += "<li><a href='byond://?src=\ref[src];choice=Inject;name=[R.name];tag=[R.type]'><img src=sos_2.png> Inject [R.name]: [(reagents.get_reagent_amount(R.type) - (istype(R, /datum/reagent/radium) ? (adrenaline_boosts * adrenaline_inject_volume) : 0)) / (istype(R, /datum/reagent/nutriment) ? 5 : adrenaline_inject_volume)] left</a></li>"
			dat += "</ul>"
		if(1)
			dat += "<h4><img src=sos_5.png> Atmospheric Scan:</h4>"//Headers don't need breaks. They are automatically placed.
			var/turf/T = GET_TURF(U)
			if (isnull(T))
				dat += "Unable to obtain a reading."
			else
				var/datum/gas_mixture/environment = T.return_air()

				var/pressure = environment.return_pressure()
				var/total_moles = environment.total_moles

				dat += "Air Pressure: [round(pressure,0.1)] kPa"

				if(total_moles)
					var/decl/xgm_gas_data/gas_data = GET_DECL_INSTANCE(/decl/xgm_gas_data)
					for(var/gas_type, gas_moles in environment.gas)
						dat += "<li>[gas_data.name[gas_type]]: [round((gas_moles / total_moles) * 100)]%</li>"
					dat += "</ul>"
					dat += "Temperature: [round(environment.temperature-T0C)]&deg;C"
		if(2)
			if(kamikaze_unlock_tracker == NINJA_KAMIKAZE_UNLOCK || controller == NINJA_AI_CONTROL)
				dat += "<a href='byond://?src=\ref[src];choice=32'><img src=sos_1.png> Hidden Menu</a>"
			dat += "<h4><img src=sos_12.png> Anonymous Messenger:</h4>"//Anonymous because the receiver will not know the sender's identity.
			dat += "<h4><img src=sos_6.png> Detected PDAs:</h4>"
			dat += "<ul>"
			var/count = 0
			for (var/obj/item/pda/P in GLOBL.movable_atom_list)
				if (!P.owner||P.toff)
					continue
				dat += "<li><a href='byond://?src=\ref[src];choice=Message;target=\ref[P]'>[P]</a>"
				dat += "</li>"
				count++
			dat += "</ul>"
			if (count == 0)
				dat += "None detected.<br>"
		if(32)
			dat += "<h4><img src=sos_1.png> Hidden Menu:</h4>"
			if(controller == NINJA_WEARER_CONTROL)
				dat += "Please input password: "
				dat += "<a href='byond://?src=\ref[src];choice=Unlock Kamikaze'><b>HERE</b></a><br>"
				dat += "<br>"
				dat += "Remember, you will not be able to recharge energy during this function. If energy runs out, the suit will auto self-destruct.<br>"
				dat += "Use with caution. De-initialize the suit when energy is low."
			else
				//Only leaving this in for funnays. CAN'T LET YOU DO THAT STAR FOX
				dat += "<b>WARNING</b>: Hostile runtime intrusion detected: operation locked. The Spider Clan is watching you, <b>INTRUDER</b>."
				dat += "<b>ERROR</b>: TARANTULA.v.4.77.12 encryption algorithm detected. Unable to decrypt archive.<br>"
		if(4)
			dat += {"
					<h4><img src=sos_6.png> Ninja Manual:</h4>
					<h5>Who they are:</h5>
					Space ninjas are a special type of ninja, specifically one of the space-faring type. The vast majority of space ninjas belong to the Spider Clan, a cult-like sect, which has existed for several hundred years. The Spider Clan practice a sort of augmentation of human flesh in order to achieve a more perfect state of being and follow Postmodern Space Bushido. They also kill people for money. Their leaders are chosen from the oldest of the grand-masters, people that have lived a lot longer than any mortal man should.<br>Being a sect of technology-loving fanatics, the Spider Clan have the very best to choose from in terms of hardware--cybernetic implants, exoskeleton rigs, hyper-capacity batteries, and you get the idea. Some believe that much of the Spider Clan equipment is based on reverse-engineered alien technology while others doubt such claims.<br>Whatever the case, their technology is absolutely superb.
					<h5>How they relate to other SS13 organisations:</h5>
					<ul>
					<li>*<b>NanoTrasen</b> and the Syndicate are two sides of the same coin and that coin is valuable.</li>
					<li>*<b>The Space Wizard Federation</b> is a problem, mainly because they are an extremely dangerous group of unpredictable individuals--not to mention the wizards hate technology and are in direct opposition of the Spider Clan. Best avoided or left well-enough alone. How to battle: wizards possess several powerful abilities to steer clear off. Blind in particular is a nasty spell--jaunt away if you are blinded and never approach a wizard in melee. Stealth may also work if the wizard is not wearing thermal scanners--don't count on this. Run away if you feel threatened and await a better opportunity.</li>
					<li>*<b>Changeling Hivemind</b>: extremely dangerous and to be killed on sight. How to battle: they will likely try to absorb you. Adrenaline boost, then phase shift into them. If you get stung, use SpiderOS to inject counter-agents. Stealth may also work but detecting a changeling is the real battle.</li>
					<li>*<b>Xeno Hivemind</b>: their skulls make interesting kitchen decorations and are challenging to best, especially in larger nests. How to battle: they can see through your stealth guise and energy stars will not work on them. Best killed with a Phase Shift or at range. If you happen on a projectile stun weapon, use it and then close in to melee.</li>
					</ul>
					<h5>The reason they (you) are here:</h5>
					Space ninjas are renowned throughout the known controlled space as fearless spies, infiltrators, and assassins. They are sent on missions of varying nature by NanoTrasen, the Syndicate, and other shady organisations and people. To hire a space ninja means serious business.
					<h5>Their playstyle:</h5>
					A mix of traitor, changeling, and wizard. Ninjas rely on energy, or electricity to be precise, to keep their suits running (when out of energy, a suit hibernates). Suits gain energy from objects or creatures that contain electrical charge. APCs, cell batteries, rechargers, SMES batteries, cyborgs, mechs, and exposed wires are currently supported. Through energy ninjas gain access to special powers--while all powers are tied to the ninja suit, the most useful of them are verb activated--to help them in their mission.<br>It is a constant struggle for a ninja to remain hidden long enough to recharge the suit and accomplish their objective; despite their arsenal of abilities, ninjas can die like any other. Unlike wizards, ninjas do not possess good crowd control and are typically forced to play more subdued in order to achieve their goals. Some of their abilities are specifically designed to confuse and disorient others.<br>With that said, it should be perfectly possible to completely flip the fuck out and rampage as a ninja.
					<h5>Their powers:</h5>
					There are two primary types: Equipment and Abilties. Passive effect are always on. Active effect must be turned on and remain active only when there is energy to do so. Ability costs are listed next to them.
					<b>Equipment</b>: cannot be tracked by AI (passive), faster speed (passive), stealth (active), vision switch (passive if toggled), voice masking (passive), SpiderOS (passive if toggled), energy drain (passive if toggled).
					<ul>
					<li><i>Voice masking</i> generates a random name the ninja can use over the radio and in-person. Although, the former use is recommended.</li>
					<li><i>Toggling vision</i> cycles to one of the following: thermal, meson, or darkness vision. The starting mode allows one to scout the identity of those in view, revealing their role. Traitors, revolutionaries, wizards, and other such people will be made known to you.</li>
					<li><i>Stealth</i>, when activated, drains more battery charge and works similarly to a Syndicate cloak. The cloak will deactivate when most Abilities are utilized.</li>
					<li><i>On-board AI</i>: The suit is able to download an AI much like an intelicard. Check with SpiderOS for details once downloaded.</li>
					<li><i>SpiderOS</i> is a specialized, PDA-like screen that allows for a small variety of functions, such as injecting healing chemicals directly from the suit. You are using it now, if that was not already obvious. You may also download AI modules directly to the OS.</li>
					</ul>
					<b>Abilities</b>:
					<ul>
					<li>*<b>Phase Shift</b> (<i>400E</i>) is a unique power in that it can be used for both defense and offense. It takes you to any turf in view, but cannot be used on walls. It is possible to teleport with a target, provided you grab them before teleporting.</li>
					<li>*<b>Energy Blade</b> (<i>500E</i>) is a highly effective weapon. It is summoned directly to the ninja's hand and can also function as an EMAG for certain objects (doors/lockers/etc). You may also use it to cut through walls and disabled doors. Experiment! The blade will crit humans in two hits. This item cannot be placed in containers and when dropped or thrown disappears. Having an energy blade drains more power from the battery each tick.</li>
					<li>*<b>EM Pulse</b> (<i>2000E</i>) is a highly useful ability that will create an electromagnetic shockwave around the ninja, disabling technology whenever possible. If used properly it can render a security force effectively useless. Of course, getting beat up with a toolbox is not accounted for.</li>
					<li>*<b>Energy Star</b> (<i>800E</i>) is a ninja star made of green energy AND coated in poison. It works by picking a random living target within range and can be spammed to great effect in incapacitating foes. Just remember that the poison used is also used by the Xeno Hivemind (and will have no effect on them).</li>
					<li>*<b>Energy Net</b> (<i>7000E</i>) is a non-lethal solution to incapacitating humanoids. The net is made of non-harmful phase energy and will halt movement as long as it remains in effect--it can be destroyed. If the net is not destroyed, after a certain time it will teleport the target to a holding facility for the Spider Clan and then vanish. You will be notified if the net fails or succeeds in capturing a target in this manner. Combine with energy stars or stripping to ensure success. Abduction never looked this leet.</li>
					<li>*<b>Adrenaline Boost</b> (<i>1 E. Boost/3</i>) recovers the user from stun, weakness, and paralysis. Also injects 20 units of radium into the bloodstream.</li>
					<li>*<b>Smoke Bomb</b> (<i>1 Sm.Bomb/10</i>) is a weak but potentially useful ability. It creates harmful smoke and can be used in tandem with other powers to confuse enemies.</li>
					<li>*<b>???</b>: unleash the <b>True Ultimate Power!</b></li>
					<h4>IMPORTANT:</h4>
					<ul>
					<li>*Make sure to toggle Special Interaction from the Ninja Equipment menu to interact differently with certain objects.</li>
					<li>*Your starting power cell can be replaced if you find one with higher maximum energy capacity by clicking on your suit with the higher capacity cell.</li>
					<li>*Conserve your energy. Without it, you are very vulnerable.</li>
					<li>*Death before dishonour. If you die while the suit is active, it will explode and leave nothing behind.</li>
					</ul>
					That is all you will need to know. The rest will come with practice and talent. Good luck!
					<h4>Master /N</h4>
					"}//This has always bothered me but not anymore!
		if(5)
			var/laws
			dat += "<h4><img src=sos_13.png> AI Control:</h4>"
			//var/mob/living/silicon/ai/A = AI
			if(AI)//If an AI exists.
				dat += "Stored AI: <b>[A.name]</b><br>"
				dat += "System integrity: [(A.health+100)/2]%<br>"

				//I personally think this makes things a little more fun. Ninjas can override all but law 0.
				//if (A.laws.zeroth)
				//	laws += "<li>0: [A.laws.zeroth]</li>"

				for(var/index = 1, index <= length(A.laws.ion), index++)
					var/law = A.laws.ion[index]
					if (length(law) > 0)
						var/num = ionnum()
						laws += "<li>[num]. [law]</li>"

				var/number = 1
				for(var/index = 1, index <= length(A.laws.inherent), index++)
					var/law = A.laws.inherent[index]
					if (length(law) > 0)
						laws += "<li>[number]: [law]</li>"
						number++

				for(var/index = 1, index <= length(A.laws.supplied), index++)
					var/law = A.laws.supplied[index]
					if (length(law) > 0)
						laws += "<li>[number]: [law]</li>"
						number++

				dat += "<h4>Laws:</h4><ul>[laws]<li><a href='byond://?src=\ref[src];choice=Override AI Laws'><i>*Override Laws*</i></a></li></ul>"

				if (!flush)
					dat += "<A href='byond://?src=\ref[src];choice=Purge AI'>Purge AI</A><br>"
				else
					dat += "<b>Purge in progress...</b><br>"
				dat += " <A href='byond://?src=\ref[src];choice=Wireless AI'>[A.control_disabled ? "Enable" : "Disable"] Wireless Activity</A>"
		if(6)
			dat += "<h4><img src=sos_6.png> Activate Abilities:</h4>"
			dat += "<ul>"
			for(var/ability_name in ai_abilities)
				dat += "<li><a href='byond://?src=\ref[src];choice=Trigger Ability;name=[ability_name]'><img src=sos_13.png> [ability_name]</a></li>"
			dat += "</ul>"
		if(7)
			dat += "<h4><img src=sos_4.png> Research Stored:</h4>"
			if(t_disk)
				dat += "<a href='byond://?src=\ref[src];choice=Eject Disk'>Eject Disk</a><br>"
			dat += "<ul>"
			for_no_type_check_assoc(var/decl/tech/tech_type, tech_level, stored_research)
				dat += "<li>"
				dat += "[tech_type::name]: [tech_level]"
				if(t_disk)//If there is a disk inserted. We can either write or overwrite.
					dat += " <a href='byond://?src=\ref[src];choice=Copy to Disk;target=[tech_type]'><i>*Copy to Disk</i></a><br>"
				dat += "</li>"
			dat += "</ul>"
	dat += "</body></html>"

	//Setting the can>resize etc to 0 remove them from the drag bar but still allows the window to be draggable.
	SHOW_BROWSER(display_to, dat, "window=spideros;size=400x444;border=1;can_resize=1;can_minimize=0")

//=======//SPIDEROS TOPIC PROC//=======//

/obj/item/clothing/suit/space/ninja/Topic(href, href_list)
	..()
	var/mob/living/carbon/human/U = affecting
	var/mob/living/silicon/ai/A = AI
	var/display_to = controller == NINJA_WEARER_CONTROL ? U : A//Who do we want to display certain messages to?
	if(usr != display_to) // Only whoever is in control of the suit can use it.
		return

	if(controller == NINJA_WEARER_CONTROL)
		if(!affecting||U.stat||!is_suit_initialized)//Check to make sure the guy is wearing the suit after clicking and it's on.
			to_chat(U, SPAN_WARNING("Your suit must be worn and active to use this function."))
			CLOSE_BROWSER(U, "window=spideros") // Closes the window.
			return

		if(kamikaze_unlock_tracker != NINJA_KAMIKAZE_UNLOCK && href_list["choice"] != "Return")
			var/u1 = text2num(href_list["choice"])
			var/u2 = (u1 ? abs(abs(kamikaze_unlock_tracker - u1) - 2) : 1)
			kamikaze_unlock_tracker = (u2 ? 0 : kamikaze_unlock_tracker + 1)
			if(kamikaze_unlock_tracker == NINJA_KAMIKAZE_UNLOCK)
				to_chat(U, "Anonymous Messenger blinks.")

	else
		if(!affecting||A.stat||!is_suit_initialized||A.loc!=src)
			to_chat(A, SPAN_WARNING("This function is not available at this time."))
			CLOSE_BROWSER(A, "window=spideros") // Closes the window.
			return

	switch(href_list["choice"])
		if("Close")
			CLOSE_BROWSER(display_to, "window=spideros")
			return
		if("Refresh")//Refresh, goes to the end of the proc.
		if("Return")//Return
			if(spideros<=9)
				spideros=0
			else
				spideros = round(spideros/10)//Best way to do this, flooring to nearest integer.

		if("Shock")
			var/damage = min(cell.charge, rand(50,150))//Uses either the current energy left over or between 50 and 150.
			if(damage>1)//So they don't spam it when energy is a factor.
				spark_system.start()//SPARKS THERE SHALL BE SPARKS
				U.electrocute_act(damage, src,0.1,1)//The last argument is a safety for the human proc that checks for gloves.
				if(cell.charge < damage)
					cell.use(cell.charge)
				else
					cell.use(damage)
			else
				to_chat(A, "\red <b>ERROR</b>: \black Not enough energy remaining.")

		if("Message")
			var/obj/item/pda/P = locate(href_list["target"])
			var/t = input(U, "Please enter untraceable message.") as text
			t = copytext(sanitize(t), 1, MAX_MESSAGE_LEN)
			if(!t||U.stat||U.wear_suit!=src||!is_suit_initialized)//Wow, another one of these. Man...
				CLOSE_BROWSER(display_to, "window=spideros")
				return
			if(isnull(P)||P.toff)//So it doesn't freak out if the object no-longer exists.
				to_chat(display_to, SPAN_WARNING("Error: unable to deliver message."))
				display_spideros()
				return
			P.tnote += "<i><b>&larr; From [controller == NINJA_AI_CONTROL ? A :"an unknown source"]:</b></i><br>[t]<br>"
			if (!P.silent)
				playsound(P.loc, 'sound/machines/twobeep.ogg', 50, 1)
				for (var/mob/O in hearers(3, P.loc))
					O.show_message("[icon2html(P, O)] *[P.ttone]*")
			P.cut_overlays()
			P.add_overlay(image('icons/obj/items/devices/pda.dmi', "pda-r"))

		if("Inject")
			var/reagent_type = text2path(href_list["tag"])
			if( (reagent_type == /datum/reagent/radium ? (reagents.get_reagent_amount(/datum/reagent/radium))<=(adrenaline_boosts*adrenaline_inject_volume) : !reagents.get_reagent_amount(reagent_type)) )//Special case for radium. If there are only adrenaline_boosts*adrenaline_inject_volume radium units left.
				to_chat(display_to, SPAN_WARNING("Error: the suit cannot perform this function. Out of [href_list["name"]]."))
			else
				reagents.reaction(U, 2)
				reagents.trans_id_to(U, reagent_type, reagent_type == /datum/reagent/nutriment ? 5 : adrenaline_inject_volume)//Nutriment is a special case since it's very potent. Shouldn't influence actual refill amounts or anything.
				to_chat(display_to, "Injecting...")
				to_chat(U, "You feel a tiny prick and a sudden rush of substance in to your veins.")

		if("Trigger Ability")
			var/ability_name = href_list["name"]
			var/ability_proc = ai_abilities[ability_name]
			if(isnull(ability_proc))
				return
			var/proc_arguments//What arguments to later pass to the proc, if any.
			var/list/targets = list() // To later check for.
			var/safety = 0//To later make sure we're triggering the proc when needed.
			switch(ability_proc)//Special case.
				if(/obj/item/clothing/suit/space/ninja/proc/ninjashift)
					safety = 1
					for(var/turf/T in oview(5,loc))
						targets.Add(T)
				if(/obj/item/clothing/suit/space/ninja/proc/ninjanet)
					safety = 1
					for(var/mob/living/carbon/M in oview(5,loc))
						targets.Add(M)
			if(length(targets))//Let's create an argument for the proc if needed.
				proc_arguments = pick(targets)
				safety = 0
			if(!safety)
				to_chat(A, "You trigger [ability_name].")
				to_chat(U, "[ability_name] suddenly triggered!")
				call(src, ability_proc)(proc_arguments)
			else
				to_chat(A, "There are no potential [ability_proc == /obj/item/clothing/suit/space/ninja/proc/ninjashift ? "destinations" : "targets"] in view.")

		if("Unlock Kamikaze")
			if(input(U)== "Divine Wind")
				if(U.stat == CONSCIOUS && U.wear_suit == src && is_suit_initialized)
					if(cell.charge > 1 && !suit_busy)
						suit_busy = TRUE
						for(var/i = 0, i < 4, i++)
							if(GC_DESTROYED(src))
								return
							switch(i)
								if(0)
									to_chat(U, "\blue Engaging mode...<br>\black<b>CODE NAME</b>: \red <b>KAMIKAZE</b>")
								if(1)
									to_chat(U, "\blue Re-routing power nodes... <br>Unlocking limiter...")
								if(2)
									to_chat(U, "\blue Power nodes re-routed. <br>Limiter unlocked.")
								if(3)
									grant_kamikaze(U)//Give them verbs and change variables as necessary.
									U.regenerate_icons()//Update their clothing.
									ninjablade()//Summon two energy blades.
									message_admins(SPAN_INFO("[key_name_admin(U)] used KAMIKAZE mode."))//Let the admins know.
									suit_busy = FALSE
									return
							sleep(suit_action_delay)
					else
						to_chat(U, "\red <b>ERROR<b>: \black Unable to initiate mode.")
				else
					CLOSE_BROWSER(U, "window=spideros")
					suit_busy = FALSE
					return
			else
				to_chat(U, SPAN_WARNING("ERROR: WRONG PASSWORD!"))
				kamikaze_unlock_tracker = 0
				spideros = 0
			suit_busy = FALSE

		if("Eject Disk")
			var/turf/T = GET_TURF(src)
			if(!U.get_active_hand())
				U.put_in_hands(t_disk)
				t_disk.add_fingerprint(U)
				t_disk = null
			else
				if(isnotnull(T))
					t_disk.forceMove(T)
					t_disk = null
				else
					to_chat(U, "\red <b>ERROR<b>: \black Could not eject disk.")

		if("Copy to Disk")
			var/decl/tech/tech_type = text2path(href_list["target"])
			if(isnotnull(t_disk) && ispath(tech_type, /decl/tech))
				to_chat(U, "[tech_type::name] successfully [isnull(t_disk.stored) ? "copied" : "overwritten"] to disk.")
				t_disk.stored = tech_type
				t_disk.stored_level = stored_research[tech_type]

		if("Configure pAI")
			pai.attack_self(U)

		if("Eject pAI")
			var/turf/T = GET_TURF(src)
			if(!U.get_active_hand())
				U.put_in_hands(pai)
				pai.add_fingerprint(U)
				pai = null
			else
				if(isnotnull(T))
					pai.forceMove(T)
					pai = null
				else
					to_chat(U, "\red <b>ERROR<b>: \black Could not eject pAI card.")

		if("Override AI Laws")
			var/law_zero = A.laws.zeroth//Remembers law zero, if there is one.
			A.laws = new /datum/ai_laws/ninja_override
			A.set_zeroth_law(law_zero)//Adds back law zero if there was one.
			A.show_laws()
			to_chat(U, SPAN_INFO("Law Override: <b>SUCCESS</b>."))

		if("Purge AI")
			var/confirm = alert("Are you sure you want to purge the AI? This cannot be undone once started.", "Confirm purge", "Yes", "No")
			if(U.stat||U.wear_suit!=src||!is_suit_initialized)
				CLOSE_BROWSER(U, "window=spideros")
				return
			if(confirm == "Yes"&&AI)
				if(A.laws.zeroth)//Gives a few seconds to re-upload the AI somewhere before it takes full control.
					suit_busy = TRUE
					for(var/i = 0, i < 5, i++)
						if(AI==A)
							switch(i)
								if(0)
									to_chat(A, "\red <b>WARNING</b>: \black purge procedure detected. <br>Now hacking host...")
									to_chat(U, "\red <b>WARNING</b>: HACKING AT��TEMP� IN PR0GRESs!")
									spideros = 0
									kamikaze_unlock_tracker = 0
									CLOSE_BROWSER(U, "window=spideros")
								if(1)
									to_chat(A, "Disconnecting neural interface...")
									to_chat(U, SPAN_WARNING("<b>WAR�NING</b>: �R�O0�Gr�--S 2&3%"))
								if(2)
									to_chat(A, "Shutting down external protocol...")
									to_chat(U, SPAN_WARNING("<b>WARNING</b>: P����RֆGr�5S 677^%"))
									cancel_stealth()
								if(3)
									to_chat(A, "Connecting to kernel...")
									to_chat(U, SPAN_WARNING("<b>WARNING</b>: �R�r�R_404"))
									A.control_disabled = FALSE
								if(4)
									to_chat(A, "Connection established and secured. Menu updated.")
									to_chat(U, "\red <b>W�r#nING</b>: #%@!!WȆ|_4�54@ <br>Un�B88l3 T� L�-�o-L�CaT2 ##$!�RN�0..%..")
									grant_AI_verbs()
									return
							sleep(suit_action_delay)
						else	break
					suit_busy = FALSE
					to_chat(U, SPAN_INFO("Hacking attempt disconnected. Resuming normal operation."))
				else
					flush = 1
					A.suiciding = 1
					to_chat(A, "Your core files are being purged! This is the end...")
					spawn(0)
						display_spideros()//To refresh the screen and let this finish.
					while (A.stat != DEAD)
						A.adjustOxyLoss(2)
						A.updatehealth()
						sleep(10)
					killai()
					to_chat(U, "Artificial Intelligence was terminated. Rebooting...")
					flush = 0

		if("Wireless AI")
			A.control_disabled = !A.control_disabled
			to_chat(A, "AI wireless has been [A.control_disabled ? "disabled" : "enabled"].")
		else//If it's not a defined function, it's a menu.
			spideros=text2num(href_list["choice"])

	display_spideros()//Refreshes the screen by calling it again (which replaces current screen with new screen).
	return