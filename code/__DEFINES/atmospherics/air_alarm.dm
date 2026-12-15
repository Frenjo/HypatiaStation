/*
 * Air Alarm Defines
 *
 * Moved here because they're used in several places.
 */
// Wire flags for /datum/wires/alarm.
#define AIR_ALARM_WIRE_IDSCAN BITFLAG(0)
#define AIR_ALARM_WIRE_POWER BITFLAG(1)
#define AIR_ALARM_WIRE_SYPHON BITFLAG(2)
#define AIR_ALARM_WIRE_AI_CONTROL BITFLAG(3)
#define AIR_ALARM_WIRE_AALARM BITFLAG(4)

#define AIR_ALARM_SCREEN_MAIN 1
#define AIR_ALARM_SCREEN_VENT 2
#define AIR_ALARM_SCREEN_SCRUB 3
#define AIR_ALARM_SCREEN_MODE 4
#define AIR_ALARM_SCREEN_SENSORS 5

#define AIR_ALARM_REPORT_TIMEOUT 100

#define AIR_ALARM_RCON_NO 1
#define AIR_ALARM_RCON_AUTO 2
#define AIR_ALARM_RCON_YES 3

//1000 joules equates to about 1 degree every 2 seconds for a single tile of air.
#define AIR_ALARM_MAX_ENERGY_CHANGE 1000

#define AIR_ALARM_MAX_TEMPERATURE 90
#define AIR_ALARM_MIN_TEMPERATURE -40