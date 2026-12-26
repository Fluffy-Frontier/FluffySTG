// Замена стандартного сурв пена на пен для синтетиков
/datum/outfit/job/miner/pre_equip(mob/living/carbon/human/H, visuals_only = FALSE)
	. = ..()
	if(visuals_only)
		return
	if(istype(H.dna?.species, /datum/species/synthetic))
		l_pocket = /obj/item/reagent_containers/hypospray/medipen/survival/synthcare
