// Взято из code\game\machinery\computer\orders\order_items\mining\order_consumables.dm и отредактированно под расу синтов
/datum/orderable_item/consumables/survival_pen/get_purchased_item(mob/living/user, obj/item/card/id/card)
	var/buyer_species = trimtext(find_record(card.registered_account?.account_holder)?.species)
	for(var/synth_type in typesof(/datum/species/synthetic))
		var/datum/species/synth_prototype = GLOB.species_prototypes[synth_type]
		if(cmptext(buyer_species, synth_prototype.name))
			return /obj/item/reagent_containers/hypospray/medipen/survival/synthcare
	return ..()


/datum/orderable_item/consumables/luxury_pen/get_purchased_item(mob/living/user, obj/item/card/id/card)
	var/buyer_species = trimtext(find_record(card.registered_account?.account_holder)?.species)
	for(var/synth_type in typesof(/datum/species/synthetic))
		var/datum/species/synth_prototype = GLOB.species_prototypes[synth_type]
		if(cmptext(buyer_species, synth_prototype.name))
			return /obj/item/reagent_containers/hypospray/medipen/survival/luxury/synthcare
	return ..()

