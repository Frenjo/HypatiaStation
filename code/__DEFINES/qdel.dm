// Used to determine if an object has been destroyed by qdel.
// The outer brackets are needed so that !GC_DESTROYED(X) negates the whole check, not just isnull(X).
#define GC_DESTROYED(X) (isnull(X) || isnotnull(X.gc_destroyed))

// This exists to simplify the many repeated lines of this that are littered throughout the codebase.
#define QDEL_NULL(X) \
qdel(X); \
X = null;

// Used for properly calling qdel() on list entries.
// The list can be null by the end, as things like components remove themselves from it when they're deleted.
#define QDEL_LIST(X) \
if(isnotnull(X)) \
{ \
	for(var/I in X) \
		qdel(I); \
	X?.Cut(); \
}

// Deletes something after a delay, without holding up whatever called it.
#define QDEL_IN(ITEM, TIME) qdel_in(ITEM, TIME)