/var/global/list/reg_dna = list()

// Few global vars to track the blob.
// These were moved from gamemodes/blob/blob.dm so the file could be unticked properly.
GLOBAL_GLOBL_LIST_NEW(blobs)
GLOBAL_GLOBL_LIST_NEW(blob_cores)
GLOBAL_GLOBL_LIST_NEW(blob_nodes)

// Faction related lists.
// These were moved from the game ticker controller due to initialisation order changes.
// TODO: Move these somewhere more proper later.
GLOBAL_GLOBL_LIST_NEW(factions)				// list of all factions
GLOBAL_GLOBL_LIST_NEW(available_factions)	// list of factions with openings
GLOBAL_GLOBL_LIST_NEW(syndicate_coalition)	// list of traitor-compatible factions

GLOBAL_GLOBL_LIST_NEW(all_dreams)

// The names of variables which should never be copied from one atom to another.
GLOBAL_GLOBL_LIST_INIT(uncopyable_vars, list(
	"type", "loc", "locs", "vars", "parent", "parent_type", "verbs", "ckey", "key", "pixloc",
	"current_area", "power_usage", // Machines keep track of their own area and power usage.
	"viewing_clients", // Clients are only ever looking through the original.
	"weak_reference", // A copy has to make its own.
	"datum_components", "storage" // These belong to whatever they were made for, so a copy has to make its own in New().
))