// These are all styled in the same way as _std/core.dm as they're intended to look like part of the language.

/*
 * Atom Helpers
 *
 * Fun if you want to typecast atoms without writing long path-filled lines.
 */
#define isatom(X) istype(X, /atom)
#define ismovable(X) istype(X, /atom/movable)

/*
 * Client Helpers
 *
 * Fun if you want to typecast clients without writing long path-filled lines.
 */
#define isclient(X) istype(X, /client)

/*
 * Datum Helpers
 *
 * Fun if you want to typecast datums without writing long path-filled lines.
 */
#define isdatum(X) istype(X, /datum)

#define isorgan(X) istype(X, /obj/item/organ/external)

/*
 * Mob Helpers
 *
 * Fun if you want to typecast humans/monkeys/etc without writing long path-filled lines.
 */
//#define ismob(X) istype(X, /mob) // Built-in.

// Dead
#define isghost(X) istype(X, /mob/dead/ghost)
#define isnewplayer(X) istype(X, /mob/dead/new_player)
#define isaieye(X) istype(X, /mob/dead/ai_eye)

// Living
#define isliving(X) istype(X, /mob/living)
#define isbrain(X) istype(X, /mob/living/brain)
#define isbot(X) istype(X, /mob/living/bot)

// Carbon
#define iscarbon(X) istype(X, /mob/living/carbon)
#define ishuman(X) istype(X, /mob/living/carbon/human)
#define isprimitive(X) istype(X, /mob/living/carbon/primitive)
#define ismonkey(X) istype(X, /mob/living/carbon/primitive/monkey)
#define isnymph(X) istype(X, /mob/living/carbon/primitive/nymph)
#define isalien(X) istype(X, /mob/living/carbon/alien)
#define islarva(X) istype(X, /mob/living/carbon/alien/larva)

// Silicon
#define issilicon(X) istype(X, /mob/living/silicon)
#define isAI(X) istype(X, /mob/living/silicon/ai)
#define ispAI(X) istype(X, /mob/living/silicon/pai)
#define isrobot(X) istype(X, /mob/living/silicon/robot)
#define isdrone(X) istype(X, /mob/living/silicon/robot/drone)

// Simple
#define issimple(X) istype(X, /mob/living/simple)
#define iscorgi(X) istype(X, /mob/living/simple/corgi)
#define iscrab(X) istype(X, /mob/living/simple/crab)
#define iscat(X) istype(X, /mob/living/simple/cat)
#define ismouse(X) istype(X, /mob/living/simple/mouse)
#define isbear(X) istype(X, /mob/living/simple/hostile/bear)
#define iscarp(X) istype(X, /mob/living/simple/hostile/carp)
#define isswarmer(X) istype(X, /mob/living/simple/hostile/swarmer)
#define isclown(X) istype(X, /mob/living/simple/hostile/retaliate/clown)
#define isslime(X) istype(X, /mob/living/simple/slime)
#define isslimeadult(X) istype(X, /mob/living/simple/slime/adult)

/*
 * Object Helpers
 *
 * Fun if you want to typecast objects without writing long path-filled lines.
 */
#define isobj(X) istype(X, /obj) // The built-in does not behave as expected.
#define ismecha(X) istype(X, /obj/mecha)

#define isitem(X) istype(X, /obj/item)
#define isradio(X) istype(X, /obj/item/radio)
#define isMMI(X) istype(X, /obj/item/mmi)

#define isrune(X) istype(X, /obj/effect/rune)

/*
 * Turf Helpers
 *
 * Fun if you want to typecast turfs without writing long path-filled lines.
 */
//#define isturf(X) istype(X, /turf) // This built-in has slightly different behaviour but as long as nobody instantiates /atom it'll be fine.
#define isspace(X) istype(X, /turf/space)
#define isopenturf(X) istype(X, /turf/open)
#define isfloorturf(X) istype(X, /turf/open/floor)
#define isopenspace(X) istype(X, /turf/open/floor/open)

/*
 * Miscellaneous Helpers
*/
#define hasorgans(X)	ishuman(X)

// Z-level helpers
#define isstationlevel(LEVEL) (LEVEL in GLOBL.current_map.station_levels)
#define isnotstationlevel(LEVEL) !isstationlevel(LEVEL)

#define isplayerlevel(LEVEL) (LEVEL in GLOBL.current_map.player_levels)
#define isnotplayerlevel(LEVEL) !isplayerlevel(LEVEL)

#define isadminlevel(LEVEL) (LEVEL in GLOBL.current_map.admin_levels)
#define isnotadminlevel(LEVEL) !isadminlevel(LEVEL)

#define iscontactlevel(LEVEL) (LEVEL in GLOBL.current_map.contact_levels)
#define isnotcontactlevel(LEVEL) !iscontactlevel(LEVEL)

#define ismininglevel(LEVEL) (LEVEL in GLOBL.current_map.mining_levels)
#define isnotmininglevel(LEVEL) !ismininglevel(LEVEL)

#define istelecomslevel(LEVEL) (LEVEL in GLOBL.current_map.telecoms_levels)
#define isnottelecomslevel(LEVEL) !istelecomslevel(LEVEL)

// Away missions are loaded on top of the map's own levels.
#define isawaylevel(LEVEL) (LEVEL > length(GLOBL.current_map.levels))
#define isnotawaylevel(LEVEL) !isawaylevel(LEVEL)

// Anywhere cut off from the rest of the map, IE shuttle transit and away missions.
// Things inside of something else have a z of 0, which doesn't count.
#define isremotelevel(LEVEL) (LEVEL && isnotplayerlevel(LEVEL) && isnotadminlevel(LEVEL))
#define isnotremotelevel(LEVEL) !isremotelevel(LEVEL)