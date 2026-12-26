#define ALIEN_SELECT_AFK_BUFFER 1 // How many minutes that a person can be AFK before not being allowed to be an alien.

//mob/var/stat things
#define CONSCIOUS	0
#define UNCONSCIOUS	1
#define DEAD		2

//Bitflags defining which status effects could be or are inflicted on a mob
#define CANSTUN		BITFLAG(0)
#define CANWEAKEN	BITFLAG(1)
#define CANPARALYSE	BITFLAG(2)
#define CANPUSH		BITFLAG(3)
#define LEAPING		BITFLAG(4)

#define RESPAWN_WAIT	(30 MINUTES) // How long people have to be dead for before they can respawn.

// Stun(), Weaken(), Paralyse(), Sleeping() and similar all use steps, as they used to be counted down each time that Life() was called.
#define STATUS_STEP	(2 SECONDS)
// Converts a number of steps to how long they last. The first one was usually counted down early, which is why it's a second shorter.
// This has to be longer than a step, otherwise anything that's applied by every Life() would keep wearing off for a moment.
#define STATUS_STEPS(X)	((X) > 0 ? max((X) * STATUS_STEP - (1 SECOND), 2.5 SECONDS) : 0)

// Being dizzy or jittery uses a strength instead of steps, which goes down by 3 every step.
#define SHAKING_STRENGTH_DURATION	(STATUS_STEP / 3) // How long each point of strength lasts for.
#define SHAKING_MIN_STRENGTH	100 // Nothing happens until it's stronger than this.
#define SHAKING_MAX_STRENGTH	1000

#define STAMINA_LOSS_MAX		120
#define STAMINA_LOSS_COLLAPSE	100 // How much it takes to knock somebody over.
#define STAMINA_LOSS_SLOWDOWN	40 // How much it takes to slow somebody down.
#define STAMINA_RECOVERY_TIME	(10 SECONDS) // How long it takes to recover after the last hit.

//Grab levels
#define GRAB_PASSIVE	1
#define GRAB_AGGRESSIVE	2
#define GRAB_NECK		3
#define GRAB_UPGRADING	4
#define GRAB_KILL		5

#define AI_CAMERA_LUMINOSITY 6

#define BORGMESON	BITFLAG(0)
#define BORGTHERM	BITFLAG(1)
#define BORGXRAY	BITFLAG(2)
#define BORGNIGHT	BITFLAG(3)

#define HOSTILE_STANCE_IDLE			1
#define HOSTILE_STANCE_ALERT		2
#define HOSTILE_STANCE_ATTACK		3
#define HOSTILE_STANCE_ATTACKING	4
#define HOSTILE_STANCE_TIRED		5

#define LEFT	1
#define RIGHT	2

//Pulse levels, very simplified
#define PULSE_NONE		0	//so !M.pulse checks would be possible
#define PULSE_SLOW		1	//<60 bpm
#define PULSE_NORM		2	//60-90 bpm
#define PULSE_FAST		3	//90-120 bpm
#define PULSE_2FAST		4	//>120 bpm
#define PULSE_THREADY	5	//occurs during hypovolemic shock

//proc/get_pulse methods
#define GETPULSE_HAND	0	//less accurate (hand)
#define GETPULSE_TOOL	1	//more accurate (med scanner, sleeper, etc)

//These are used Bump() code for living mobs, in the mob_bump_flag, mob_swap_flags, and mob_push_flags vars to determine whom can bump/swap with whom.
#define HUMAN			BITFLAG(0)
#define MONKEY			BITFLAG(1)
#define ALIEN			BITFLAG(2)
#define ROBOT			BITFLAG(3)
#define SLIME			BITFLAG(4)
#define SIMPLE_ANIMAL	BITFLAG(5)
#define ALLMOBS			(HUMAN | MONKEY | ALIEN | ROBOT | SLIME | SIMPLE_ANIMAL)

#define AGE_MIN 17			//youngest a character can be
#define AGE_MAX 85			//oldest a character can be

// Incapacitation flags, used by the mob/proc/incapacitated() proc
#define INCAPACITATION_RESTRAINED			1
#define INCAPACITATION_BUCKLED_PARTIALLY	2
#define INCAPACITATION_BUCKLED_FULLY		4

#define INCAPACITATION_DEFAULT	(INCAPACITATION_RESTRAINED | INCAPACITATION_BUCKLED_FULLY)
#define INCAPACITATION_ALL		(INCAPACITATION_RESTRAINED | INCAPACITATION_BUCKLED_PARTIALLY | INCAPACITATION_BUCKLED_FULLY)

// Returned by mob/proc/buckled()
#define UNBUCKLED			0
#define PARTIALLY_BUCKLED	1
#define FULLY_BUCKLED		2

#define TK_MAXRANGE 15

// Sensor mode flags used by silicons.
#define SILICON_HUD_SECURITY 1 // Security HUD mode.
#define SILICON_HUD_MEDICAL 2 // Medical HUD mode.

// Used when resizing mobs, currently only used for robots and simple mobs.
#define RESIZE_DEFAULT_SIZE 1
#define RESIZE_DOUBLE_SIZE 2
#define RESIZE_HALF_SIZE 0.5

// Mob AI power restoration statuses.
#define AI_POWER_RESTORATION_OFF 0
#define AI_POWER_RESTORATION_START 1
#define AI_POWER_RESTORATION_SEARCH 2
#define AI_POWER_RESTORATION_FOUND 3

// The type of laws that silicons start with by default.
#define BASE_LAW_TYPE /datum/ai_laws/corporate

// Robot component installation statuses.
#define ROBOT_COMPONENT_BROKEN -1
#define ROBOT_COMPONENT_UNINSTALLED 0
#define ROBOT_COMPONENT_INSTALLED 1

// Robot component slots, which are the keys of a robot's components list.
#define ROBOT_SLOT_ACTUATOR "actuator"
#define ROBOT_SLOT_ARMOUR "armour"
#define ROBOT_SLOT_BINARY_LINK "comms"
#define ROBOT_SLOT_CAMERA "camera"
#define ROBOT_SLOT_CELL "power cell"
#define ROBOT_SLOT_DIAGNOSIS_UNIT "diagnosis unit"
#define ROBOT_SLOT_RADIO "radio"

// The most that a robot's parts and VTEC systems can take off of its movement delay together.
#define ROBOT_MAX_SPEED_BONUS 0.8

// How much power flying robots use for each tile that they move.
#define HOVER_MOVE_POWER_COST 2
#define HOVER_SPACE_POWER_COST 5

// Intent defines.
#define INTENT_HELP "help"
#define INTENT_DISARM "disarm"
#define INTENT_GRAB "grab"
#define INTENT_HARM "harm"

// Emote message types.
#define EMOTE_VISIBLE 1
#define EMOTE_AUDIBLE 2
