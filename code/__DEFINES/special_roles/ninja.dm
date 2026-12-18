/// Used in unlocking the kamikaze mode
#define NINJA_KAMIKAZE_UNLOCK 7

// Used to determine active controller of the suit
/// Ninja (the wearer of the suit) controls the suit
#define NINJA_WEARER_CONTROL 1
/// The AI installed in the suit controls the suit
#define NINJA_AI_CONTROL 0

// Ninja types
/// Heel (like, evil bad ninja)
#define NINJA_HEEL 1
/// Face (good friendly ninja)
#define NINJA_FACE 2

/// How many seconds there are between each time that the suit processes, see /datum/process/obj.
#define NINJA_SUIT_PROCESS_SECONDS 2

// SpiderOS's pages.
// The kamikaze unlock depends on these numbers, so they shouldn't be changed.
#define SPIDEROS_PAGE_AIR 1
#define SPIDEROS_PAGE_MESSENGER 2
#define SPIDEROS_PAGE_MEDICAL 3
#define SPIDEROS_PAGE_MANUAL 4
#define SPIDEROS_PAGE_AI 5
#define SPIDEROS_PAGE_ABILITIES 6
#define SPIDEROS_PAGE_RESEARCH 7
#define SPIDEROS_PAGE_HIDDEN 32