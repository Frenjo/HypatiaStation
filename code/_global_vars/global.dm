//#define TESTING
//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:31

//////////////
var/skipupdate = 0
///////////////
var/event = 0
///////////////

var/datum/air_tunnel/air_tunnel1/SS13_airtunnel = null

var/datum/engine_eject/engine_eject_control = null
//var/goonsay_allowed = 0
var/dna_ident = 1
var/shuttle_frozen = 0
var/shuttle_left = 0

var/list/jobMax = list()
//list/traitobj = list()

var/shuttle_z = 2	//default
var/airtunnel_start = 68 // default
var/airtunnel_stop = 68 // default
var/airtunnel_bottom = 72 // default

//list/traitors = list()	//traitor list

var/shuttlecoming = 0

var/forceblob = 0
