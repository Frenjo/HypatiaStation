//bitflags for mutations
// Extra powers:
#define LASER			BITFLAG(8)	// harm intent - click anywhere to shoot lasers from eyes
#define HEAL			BITFLAG(9)	// healing people with hands
#define SHADOW			BITFLAG(10)	// shadow teleportation (create in/out portals anywhere) (25%)
#define SCREAM			BITFLAG(11)	// supersonic screaming (25%)
#define EXPLOSIVE		BITFLAG(12)	// exploding on-demand (15%)
#define REGENERATION	BITFLAG(13)	// superhuman regeneration (30%)
#define REPROCESSOR		BITFLAG(14)	// eat anything (50%)
#define SHAPESHIFTING	BITFLAG(15)	// take on the appearance of anything (40%)
#define PHASING			BITFLAG(16)	// ability to phase through walls (40%)
#define SHIELD			BITFLAG(17)	// shielding from all projectile attacks (30%)
#define SHOCKWAVE		BITFLAG(18)	// attack a nearby tile and cause a massive shockwave, knocking most people on their asses (25%)
#define ELECTRICITY		BITFLAG(19)	// ability to shoot electric attacks (15%)

// mob/var/list/mutations

#define STRUCDNASIZE 27
#define UNIDNASIZE 13

// Generic mutations:
#define	MUTATION_TELEKINESIS		1
#define MUTATION_COLD_RESISTANCE	2
#define MUTATION_XRAY				3
#define MUTATION_HULK				4
#define MUTATION_FAT				6
#define MUTATION_HUSK				7
#define MUTATION_NO_CLONE			8

//2spooky
#define MUTATION_SKELETON	29
#define MUTATION_PLANT		30

// Other Mutations:
#define MUTATION_NO_BREATHE			100		// no need to breathe
#define MUTATION_REMOTE_VIEW		101		// remote viewing
#define MUTATION_REGENERATE			102		// health regen
#define MUTATION_NO_SLOWDOWN		103		// no slowdown
#define MUTATION_REMOTE_TALK		104		// remote talking
#define MUTATION_MORPH				105		// changing appearance
#define MUTATION_BLEND				106		// nothing (seriously nothing)
#define MUTATION_HALLUCINATION		107		// hallucinations
#define MUTATION_NO_FINGERPRINTS	108		// no fingerprints
#define MUTATION_SHOCK_PROOF		109		// insulated hands
#define MUTATION_SMALL_SIZE			110		// table climbing

// Disabilities.
#define EPILEPSY	BITFLAG(1)
#define COUGHING	BITFLAG(2)
#define TOURETTES	BITFLAG(3)
#define NERVOUS		BITFLAG(4)

// What each index means:
#define DNA_OFF_LOWERBOUND 1
#define DNA_OFF_UPPERBOUND 2
#define DNA_ON_LOWERBOUND  3
#define DNA_ON_UPPERBOUND  4

// Define block bounds (off-low,off-high,on-low,on-high)
// Used in setupgame.dm
#define DNA_DEFAULT_BOUNDS	list(1, 2049, 2050, 4095)
#define DNA_HARDER_BOUNDS	list(1, 3049, 3050, 4095)
#define DNA_HARD_BOUNDS		list(1, 3490, 3500, 4095)

// UI Indices (can change to mutblock style, if desired)
#define DNA_UI_HAIR_R		1
#define DNA_UI_HAIR_G		2
#define DNA_UI_HAIR_B		3
#define DNA_UI_BEARD_R		4
#define DNA_UI_BEARD_G		5
#define DNA_UI_BEARD_B		6
#define DNA_UI_SKIN_TONE	7
#define DNA_UI_SKIN_R		8
#define DNA_UI_SKIN_G		9
#define DNA_UI_SKIN_B		10
#define DNA_UI_EYES_R		11
#define DNA_UI_EYES_G		12
#define DNA_UI_EYES_B		13
#define DNA_UI_GENDER		14
#define DNA_UI_BEARD_STYLE	15
#define DNA_UI_HAIR_STYLE	16
#define DNA_UI_LENGTH		16 // Update this when you add something, or you WILL break shit.

#define DNA_SE_LENGTH 27
// For later:
//#define DNA_SE_LENGTH 50 // Was STRUCDNASIZE, size 27. 15 new blocks added = 42, plus room to grow.

/////////////////
// GENE DEFINES
/////////////////
// Skip checking if it's already active.
// Used for genes that check for value rather than a binary on/off.
#define GENE_ALWAYS_ACTIVATE 1

// Flags for domutcheck().
#define MUTCHK_FORCED	1

#define DNA_BLOCK_SIZE 3

// Buffer datatype flags.
#define DNA2_BUF_UI 1
#define DNA2_BUF_UE 2
#define DNA2_BUF_SE 4