////////////////////////////////////
////////// Circuit Boards //////////
////////////////////////////////////
/datum/design/circuit
	req_tech = alist(/decl/tech/programming = 2)
	build_type = DESIGN_TYPE_IMPRINTER
	materials = alist(/decl/material/glass = 1 MATERIAL_SHEET, /datum/reagent/toxin/acid = 20)
	build_time = 1.6 SECONDS

	name_prefix = "Circuit Design"