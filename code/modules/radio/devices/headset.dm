/obj/item/radio/headset
	name = "radio headset"
	desc = "An updated, modular intercom that fits over the head. Takes encryption keys"
	icon_state = "headset"
	item_state = "headset"
	matter_amounts = /datum/design/autolathe/radio_headset::materials
	subspace_transmission = 1
	canhear_range = 0 // can't hear headsets from very far away

	slot_flags = SLOT_EARS
	maxf = 1489

	var/translate_binary = 0
	var/translate_hive = 0
	var/obj/item/encryptionkey/keyslot1 = null
	var/obj/item/encryptionkey/keyslot2 = null

	var/ks1type = /obj/item/encryptionkey
	var/ks2type = null

/obj/item/radio/headset/initialise()
	. = ..()
	if(ks1type)
		keyslot1 = new ks1type(src)
	if(ks2type)
		keyslot2 = new ks2type(src)
	recalculateChannels()

/obj/item/radio/headset/Destroy()
	QDEL_NULL(keyslot1)
	QDEL_NULL(keyslot2)
	return ..()

/obj/item/radio/headset/receive_range(freq, level)
	if(ishuman(src.loc))
		var/mob/living/carbon/human/H = src.loc
		if(H.l_ear == src || H.r_ear == src)
			return ..(freq, level)
	return -1

// Syndicate
/obj/item/radio/headset/syndicate
	origin_tech = alist(/decl/tech/syndicate = 3)
	syndie = 1
	ks1type = /obj/item/encryptionkey/syndicate

// Binary
/obj/item/radio/headset/binary
	origin_tech = alist(/decl/tech/syndicate = 3)
	ks1type = /obj/item/encryptionkey/binary

// Security
/obj/item/radio/headset/sec
	name = "security radio headset"
	desc = "This is used by your elite security force. To access the security channel, use :s."
	icon_state = "sec_headset"
	item_state = "headset"
	ks2type = /obj/item/encryptionkey/sec

// Security Paramedic (MedSec)
/obj/item/radio/headset/sec_para
	name = "security paramedic radio headset"
	desc = "This is used by the medic for security. To access the security channel, use :s. For medical, use :m."
	icon_state = "sec_headset"
	item_state = "headset"
	ks2type = /obj/item/encryptionkey/sec_para

// Engineering
/obj/item/radio/headset/engi
	name = "engineering radio headset"
	desc = "When the engineers wish to chat like girls. To access the engineering channel, use :e. "
	icon_state = "eng_headset"
	item_state = "headset"
	ks2type = /obj/item/encryptionkey/engi

// Roboticist (EngSci)
/obj/item/radio/headset/robo
	name = "robotics radio headset"
	desc = "Made specifically for the Roboticists who cannot decide between departments. To access the science channel, use :n. For engineering, use :e."
	icon_state = "rob_headset"
	item_state = "headset"
	ks2type = /obj/item/encryptionkey/robo

// Medical
/obj/item/radio/headset/med
	name = "medical radio headset"
	desc = "A headset for the trained staff of the medbay. To access the medical channel, use :m."
	icon_state = "med_headset"
	item_state = "headset"
	ks2type = /obj/item/encryptionkey/med

// MedSci
/obj/item/radio/headset/medsci
	name = "medical research radio headset"
	desc = "A headset that is a result of the mating between medical and science. To access the medical channel, use :m. For science, use :n."
	icon_state = "med_headset"
	item_state = "headset"
	ks2type = /obj/item/encryptionkey/medsci

// Science
/obj/item/radio/headset/sci
	name = "science radio headset"
	desc = "A sciency headset. Like usual. To access the science channel, use :n."
	icon_state = "com_headset"
	item_state = "headset"
	ks2type = /obj/item/encryptionkey/sci

// Xenoarch (MinSci)
/obj/item/radio/headset/xenoarch
	name = "xenoarchaeology radio headset"
	desc = "A longer range sciency headset. Unlike usual. To access the science channel, use :n. For mining, use :x."
	icon_state = "com_headset"
	item_state = "headset"
	ks2type = /obj/item/encryptionkey/xenoarch

// Command
/obj/item/radio/headset/com
	name = "command radio headset"
	desc = "A headset with a commanding channel. To access the Command channel, use :c."
	icon_state = "com_headset"
	item_state = "headset"
	ks2type = /obj/item/encryptionkey/com

/obj/item/radio/headset/heads/captain
	name = "captain radio headset"
	desc = "The headset of the boss. Channels are as follows: :c - Command, :s - Security, :e - Engineering, :u - Supply, :v - Service, :m - Medical, :n - Science, :x - Mining."
	icon_state = "com_headset"
	item_state = "headset"
	ks2type = /obj/item/encryptionkey/heads/captain

/obj/item/radio/headset/heads/rd
	name = "research director radio headset"
	desc = "Headset of the researching God. To access the science channel, use :n. For command, use :c."
	icon_state = "com_headset"
	item_state = "headset"
	ks2type = /obj/item/encryptionkey/heads/rd

/obj/item/radio/headset/heads/hos
	name = "head of security radio headset"
	desc = "The headset of the man who protects your worthless lives. To access the security channel, use :s. For command, use :c."
	icon_state = "com_headset"
	item_state = "headset"
	ks2type = /obj/item/encryptionkey/heads/hos

/obj/item/radio/headset/heads/ce
	name = "chief engineer radio headset"
	desc = "The headset of the guy who is in charge of morons. To access the engineering channel, use :e. For command, use :c."
	icon_state = "com_headset"
	item_state = "headset"
	ks2type = /obj/item/encryptionkey/heads/ce

/obj/item/radio/headset/heads/cmo
	name = "chief medical officer radio headset"
	desc = "The headset of the highly trained medical chief. To access the medical channel, use :m. For command, use :c."
	icon_state = "com_headset"
	item_state = "headset"
	ks2type = /obj/item/encryptionkey/heads/cmo

/obj/item/radio/headset/heads/hop
	name = "head of personnel radio headset"
	desc = "The headset of the guy who will one day be Captain. Channels are as follows: :c - Command, :v - Service, :u - Supply, :x - Mining."
	icon_state = "com_headset"
	item_state = "headset"
	ks2type = /obj/item/encryptionkey/heads/hop

// Mining
/obj/item/radio/headset/mining
	name = "mining radio headset"
	desc = "Headset used by miners. How useless. To access the mining channel, use :x."
	icon_state = "mine_headset"
	item_state = "headset"
	ks2type = /obj/item/encryptionkey/mining

/obj/item/radio/headset/mining_foreman
	name = "mining foreman radio headset"
	desc = "Headset used by the Mining Foreman. How slightly less useless. To access the mining channel, use :x. For supply, use :u."
	icon_state = "mine_headset"
	item_state = "headset"
	ks2type = /obj/item/encryptionkey/mining_foreman

// Cargo
/obj/item/radio/headset/qm
	name = "quartermaster radio headset"
	desc = "The headset of the man who controls your toilet paper supply. To access the mining channel, use :x. For supply, use :u."
	icon_state = "cargo_headset"
	item_state = "headset"
	ks2type = /obj/item/encryptionkey/qm

/obj/item/radio/headset/cargo
	name = "supply radio headset"
	desc = "A headset used by the QM and his slaves. To access the supply channel, use :u."
	icon_state = "cargo_headset"
	item_state = "headset"
	ks2type = /obj/item/encryptionkey/cargo

// Service
/obj/item/radio/headset/service
	name = "service radio headset"
	desc = "A headset used by the servants of the Head of Personnel. To access the service channel, use :v."
	icon_state = "headset"
	item_state = "headset"
	ks2type = /obj/item/encryptionkey/service

// Response Team
/obj/item/radio/headset/ert
	name = "\improper CentCom response team radio headset"
	desc = "The headset of the boss's boss. Channels are as follows: :h - Response Team :c - Command, :s - Security, :e - Engineering, :x - Mining, :u - Supply, :v - Service, :m - Medical, :n - Science."
	icon_state = "com_headset"
	item_state = "headset"
	freerange = 1
	ks2type = /obj/item/encryptionkey/ert

/obj/item/radio/headset/attack_tool(obj/item/tool, mob/user)
	if(isscrewdriver(tool))
		if(isnull(keyslot1) && isnull(keyslot2))
			to_chat(user, SPAN_WARNING("This headset doesn't have any encryption keys! How useless..."))
			return TRUE

		var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(screwdriver.do_job(tool, user, src, message = SPAN_NOTICE("You pop the encryption keys out of the headset!")))
			for(var/ch_name in channels)
				unregister_radio(src, GLOBL.radio_channels[ch_name])
				secure_radio_connections[ch_name] = null
			
			if(isnotnull(keyslot1))
				keyslot1.forceMove(GET_TURF(user))
				keyslot1 = null
			if(isnotnull(keyslot2))
				keyslot2.forceMove(GET_TURF(user))
				keyslot2 = null
			
			recalculateChannels()
		return TRUE

	return ..()

/obj/item/radio/headset/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/encryptionkey))
		user.set_machine(src)
		if(keyslot1 && keyslot2)
			to_chat(user, SPAN_WARNING("The headset can't hold another key!"))
			return TRUE

		if(!keyslot1)
			user.drop_item()
			I.forceMove(src)
			keyslot1 = I
		else
			user.drop_item()
			I.forceMove(src)
			keyslot2 = I
		recalculateChannels()
		return TRUE

	return ..()

/obj/item/radio/headset/proc/recalculateChannels()
	src.channels = list()
	src.translate_binary = 0
	src.translate_hive = 0
	src.syndie = 0

	if(keyslot1)
		for(var/ch_name in keyslot1.channels)
			if(ch_name in src.channels)
				continue
			src.channels += ch_name
			src.channels[ch_name] = keyslot1.channels[ch_name]

		if(keyslot1.translate_binary)
			src.translate_binary = 1

		if(keyslot1.translate_hive)
			src.translate_hive = 1

		if(keyslot1.syndie)
			src.syndie = 1

	if(keyslot2)
		for(var/ch_name in keyslot2.channels)
			if(ch_name in src.channels)
				continue
			src.channels += ch_name
			src.channels[ch_name] = keyslot2.channels[ch_name]

		if(keyslot2.translate_binary)
			src.translate_binary = 1

		if(keyslot2.translate_hive)
			src.translate_hive = 1

		if(keyslot2.syndie)
			src.syndie = 1

	for(var/ch_name in channels)
		if(!global.CTradio)
			sleep(30) // Waiting for the radio_controller to be created.
		if(!global.CTradio)
			src.name = "broken radio headset"
			return

		secure_radio_connections[ch_name] = register_radio(src, null, GLOBL.radio_channels[ch_name], RADIO_CHAT)

	return