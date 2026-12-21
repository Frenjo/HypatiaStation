// Wire flags for /datum/wires/airlock.
#define AIRLOCK_WIRE_IDSCAN BITFLAG(0)
#define AIRLOCK_WIRE_MAIN_POWER1 BITFLAG(1)
#define AIRLOCK_WIRE_MAIN_POWER2 BITFLAG(2)
#define AIRLOCK_WIRE_DOOR_BOLTS BITFLAG(3)
#define AIRLOCK_WIRE_BACKUP_POWER1 BITFLAG(4)
#define AIRLOCK_WIRE_BACKUP_POWER2 BITFLAG(5)
#define AIRLOCK_WIRE_OPEN_DOOR BITFLAG(6)
#define AIRLOCK_WIRE_AI_CONTROL BITFLAG(7)
#define AIRLOCK_WIRE_ELECTRIFY BITFLAG(8)
#define AIRLOCK_WIRE_SAFETY BITFLAG(9)
#define AIRLOCK_WIRE_SPEED BITFLAG(10)
#define AIRLOCK_WIRE_LIGHT BITFLAG(11)

// aiControlDisabled:
// If -1, the control is enabled but the AI had bypassed it earlier, so if it is disabled again the AI would have no trouble getting back in.
// If 0, AI control is enabled.
// If 1, AI control is disabled until the AI hacks back in and disables the lock.
// If 2, the AI has bypassed the lock.
#define AIRLOCK_AI_CONTROL_BYPASSED			-1
#define AIRLOCK_AI_CONTROL_ENABLED			0
#define AIRLOCK_AI_CONTROL_HACK_REQUIRED	1
#define AIRLOCK_AI_CONTROL_HACKED			2

// The states a layered airlock's overlays are built for.
#define AIRLOCK_STATE_CLOSED 1
#define AIRLOCK_STATE_OPEN 2
#define AIRLOCK_STATE_OPENING 3
#define AIRLOCK_STATE_CLOSING 4
#define AIRLOCK_STATE_DENY 5
#define AIRLOCK_STATE_SPARK 6