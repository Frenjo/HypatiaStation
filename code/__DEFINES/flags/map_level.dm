/*
 * Map Level Flags
 */
#define MAP_LEVEL_FLAG_STATION BITFLAG(0) // The station itself.
#define MAP_LEVEL_FLAG_ADMIN BITFLAG(1) // Off-limits to normal play, IE CentCom and the antagonist bases.
#define MAP_LEVEL_FLAG_CONTACT BITFLAG(2) // Affected by things such as Code Red announcements.
#define MAP_LEVEL_FLAG_PLAYER BITFLAG(3) // Can typically be reached by players.
#define MAP_LEVEL_FLAG_MINING BITFLAG(4) // Has the mining and research outposts.
#define MAP_LEVEL_FLAG_TELECOMS BITFLAG(5) // Has the telecommunications satellite, whose relays can listen to the station.
#define MAP_LEVEL_FLAG_DEEP_SPACE BITFLAG(6) // Where failed teleports end up.
#define MAP_LEVEL_FLAG_EMPTY BITFLAG(7) // Has nothing but space and random ruins, things that fall out of a shuttle in transit end up here.
#define MAP_LEVEL_FLAG_RUINS BITFLAG(8) // Random space ruins can be placed here.
#define MAP_LEVEL_FLAG_AWAY BITFLAG(9) // Has an away mission.