#define NANITE_SLURRY_ORGANIC_PURGE_RATE 4
#define NANITE_SLURRY_ORGANIC_VOMIT_CHANCE 25

/datum/reagent/medicine/nanite_slurry/strong
	name = "Super Nanite Slurry"
	description = "A localized swarm of advanced nanomachines specialized in repairing mechanical parts rapidly. While concentrated amounts will safely purge from an organic host, in a synthetic host the friction will cause them to overheat and melt violently."
	overdose_threshold = 11
	/// How much brute and burn individually is healed per tick
	healing = 3 // Было - healing = 5 . Слишком быстрый отхил.
	/// How much body temperature is increased by per overdose cycle on robotic bodyparts.
	temperature_change = 100
	metabolization_rate = 0.9 * REAGENTS_METABOLISM // Было - metabolization_rate = 1.25 * REAGENTS_METABOLISM . Слишком быстро выветривается.

/datum/reagent/medicine/nanite_slurry/strong/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick)
	var/heal_amount = healing * REM * seconds_per_tick
	affected_mob.heal_bodypart_damage(heal_amount, heal_amount, required_bodytype = BODYTYPE_ROBOTIC)
	return ..()

/datum/reagent/medicine/nanite_slurry/strong/overdose_start(mob/living/affected_mob)
	if(affected_mob.mob_biotypes & MOB_ROBOTIC)
		to_chat(affected_mob, span_danger("The nanomachines inside you are overheating due to the high concentration, you have mere moments to live!"))
	else
		to_chat(affected_mob, span_danger("Your stomach lurches as concentrations of nanites begin disposing of themselves."))

/datum/reagent/medicine/nanite_slurry/strong/overdose_process(mob/living/carbon/affected_mob, seconds_per_tick, times_fired) // Mostly to treat a synthetic being EMP'd
	if(affected_mob.mob_biotypes & MOB_ROBOTIC)
		affected_mob.adjust_bodytemperature(temperature_change * REM * seconds_per_tick) // Overheats
		affected_mob.take_bodypart_damage(burn = (healing * REM * seconds_per_tick) * 1.5) // Burns up
		return ..()
	affected_mob.reagents.remove_reagent(type, NANITE_SLURRY_ORGANIC_PURGE_RATE) //gets removed from organics very fast
	if(prob(NANITE_SLURRY_ORGANIC_VOMIT_CHANCE))
		affected_mob.vomit(vomit_type = /obj/effect/decal/cleanable/chem_pile)
	return TRUE

#undef NANITE_SLURRY_ORGANIC_PURGE_RATE
#undef NANITE_SLURRY_ORGANIC_VOMIT_CHANCE

// Врыв при смешении двух реагентов
/datum/chemical_reaction/reagent_explosion/nanite_mismatch //these nanite types are not compatible with each other! do not mix!!!
	required_reagents = list(/datum/reagent/medicine/nanite_slurry/strong = 1, /datum/reagent/medicine/nanite_slurry = 1)
	strengthdiv = 3
	modifier = 3

