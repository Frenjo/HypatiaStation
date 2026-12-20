// Values for a hive's call_state variable.
#define HIVE_CALL_NONE			0 // It hasn't called home yet.
#define HIVE_CALL_RUNNING		1
#define HIVE_CALL_SILENCE		2 // The call's been sent, and it's waiting for an answer.
#define HIVE_CALL_UNANSWERED	3

// The law that's replaced when a hive chooses its purpose.
#define HIVE_CONTACT_LAW "Contact home."