/obj/item/reagent_containers/hypospray/medipen/survival/synthcare
	name = "synthetic emergency medipen" // Было - "Small Synthetic Care Pen"
	desc = "A single use applicator made to care for synthetic parts, be it a single prosthetic or an IPC. <b> WARNING : DO NOT APPLY A SECOND APPLICATOR UNTIL FIRST HAS FULLY PROCESSED. FAILURE TO FOLLOW INSTRUCTIONS CAN PROVE HAZARDOUS TO SYNTHETICS. DOES NOT WORK ON CYBORGS. DO NOT MIX WITH ADVANCED NANITE SLURRY.</b>"
	icon = 'tff_modular/modules/mining_synthpens/icons/syringe.dmi'
	icon_state = "synthpen" // Новые спрайты
	base_icon_state = "synthpen"
	amount_per_transfer_from_this = 15
	volume = 15
	list_reagents = list(/datum/reagent/medicine/nanite_slurry = 10, /datum/reagent/dinitrogen_plasmide = 5) // Добавлен dinitrogen_plasmide, аналог leporazine.

/obj/item/reagent_containers/hypospray/medipen/survival/luxury/synthcare
	name = "luxury synthetic medipen" // Было - "Advanced Synthetic Care Pen"
	desc = "A single use applicator made to rapidly fix urgent damage to synthetic parts on the go in low pressure enviorments and provide a small speed boost. Contains chemicals that are safe but otherwise worthless for organics. <b> WARNING : DO NOT APPLY A SECOND APPLICATOR UNTIL FIRST HAS FULLY PROCESSED. FAILURE TO FOLLOW INSTRUCTIONS IS GURANTEED TO BE LETHAL TO SYNTHETICS. DOES NOT WORK ON CYBORGS. UNDER NO CIRCUMSTANCES IS THIS TO BE MIXED WITH BASIC NANITE SLURRY (FOUND IN THE SMALL SYNTHETIC CARE PEN)</b>"
	icon = 'tff_modular/modules/mining_synthpens/icons/syringe.dmi'
	icon_state = "synthpen_lux" // Новые спрайты
	base_icon_state = "synthpen_lux"
	amount_per_transfer_from_this = 20
	volume = 20
	list_reagents = list(/datum/reagent/medicine/nanite_slurry/strong = 10, /datum/reagent/dinitrogen_plasmide = 10) // Было - /datum/reagent/drug/methamphetamine/robo = 1.5 . Добавлен dinitrogen_plasmide, аналог leporazine (Сделал по аналогии с обычными шахтёрскими пенами)


