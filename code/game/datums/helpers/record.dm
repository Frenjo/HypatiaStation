//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:31

/datum/record
	var/name = "record"
	var/list/fields = list()

/datum/record/Destroy()
	GLOBL.data_core.general -= src
	GLOBL.data_core.medical -= src
	GLOBL.data_core.security -= src
	GLOBL.data_core.locked -= src
	return ..()