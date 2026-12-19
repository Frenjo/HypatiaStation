//Speeds up chemical regeneration
/decl/changeling_power/chemical_synthesis
	name = "Rapid Chemical-Synthesis"
	desc = "We evolve new pathways for producing our necessary chemicals, permitting us to naturally create them faster."
	helptext = "Doubles the rate at which we naturally recharge chemicals."

	menu_order = 18
	genome_cost = 4

/decl/changeling_power/chemical_synthesis/on_gain(datum/changeling/changeling)
	changeling.chem_recharge_rate *= 2

//Increases maximum chemical storage
/decl/changeling_power/engorged_glands
	name = "Engorged Chemical Glands"
	desc = "Our chemical glands swell, permitting us to store more chemicals inside of them."
	helptext = "Allows us to store an extra 25 units of chemicals."

	menu_order = 19
	genome_cost = 4

/decl/changeling_power/engorged_glands/on_gain(datum/changeling/changeling)
	changeling.chem_storage += 25