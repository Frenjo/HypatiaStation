/*
 * Action Check Flags
 * These are used by /datum/action/var/check_flags.
 */
#define ACTION_CHECK_CONSCIOUS	BITFLAG(0) // The owner must be conscious.
#define ACTION_CHECK_RESTRAINED	BITFLAG(1) // The owner must not be restrained.
#define ACTION_CHECK_STUNNED	BITFLAG(2) // The owner must not be stunned.
#define ACTION_CHECK_LYING		BITFLAG(3) // The owner must not be lying down.