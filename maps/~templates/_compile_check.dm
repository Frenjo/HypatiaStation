/*
 * Template Compile Check
 *
 * Map templates are only read when they're loaded, so the compiler doesn't notice if something in one of them stops existing.
 * To check them, uncomment the line below and compile. Any broken paths or variables will show up as errors.
 *
 * This adds every template as an extra level, so remember to comment it out again afterwards.
 */
//#define CHECK_MAP_TEMPLATES

#ifdef CHECK_MAP_TEMPLATES
	#warn CHECK_MAP_TEMPLATES is enabled, this build is only for checking map templates.
	// Every map template's .dmm file should be included here.
	#include "bases\syndicate_mothership.dmm"
	#include "bases\vox_skipjack.dmm"
	#include "bases\wizard_den.dmm"
	#include "holodeck\basketball_court.dmm"
	#include "holodeck\beach.dmm"
	#include "holodeck\boxing_court.dmm"
	#include "holodeck\burn_test.dmm"
	#include "holodeck\desert.dmm"
	#include "holodeck\empty_court.dmm"
	#include "holodeck\meeting_hall.dmm"
	#include "holodeck\picnic_area.dmm"
	#include "holodeck\plating.dmm"
	#include "holodeck\snow_field.dmm"
	#include "holodeck\space.dmm"
	#include "holodeck\theatre.dmm"
	#include "holodeck\thunderdome_court.dmm"
	#include "holodeck\wildlife.dmm"
	#include "ruins\abandoned_teleporter.dmm"
	#include "ruins\bananium_shuttle.dmm"
	#include "ruins\derelict.dmm"
	#include "ruins\dj_station.dmm"
	#include "ruins\white_ship.dmm"
	// The other away missions still use some things that don't exist, so they aren't included.
	#include "..\RandomZLevels\assistantChamber.dmm"
	#include "..\RandomZLevels\beach.dmm"
	#include "..\RandomZLevels\example.dmm"
#endif