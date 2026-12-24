




/datum/uplink_item/ammo/shotgun/buck_traitor
	name = "12g Buckshot Drum"
	desc = "An additional 8-round buckshot magazine for use with the Bulldog shotgun. Front towards enemy."
	item = /obj/item/ammo_box/magazine/m12g
	cost = 1




/datum/uplink_item/ammo/shotgun/empty_traitor
	name = "Empty 12g Drum"
	desc = "An empty 8-round magazine for use in the Bulldog shotgun. \
			Ammunition not included."
	cost = 1
	item = /obj/item/ammo_box/magazine/m12g/empty

/datum/uplink_item/ammo/milspec_buck
	cost = /datum/uplink_item/medium_cost/ammunition::cost+1
	limited_stock = 3

/datum/uplink_item/ammo/milspec_slugs
	cost = /datum/uplink_item/medium_cost/ammunition::cost+1
	limited_stock = 3


/datum/uplink_item/ammo/pistolap
	name = "9mm Armour Piercing Magazine"
	desc = "An additional 8-round 9mm magazine, compatible with the Makarov pistol. \
			These rounds are less effective at injuring the target but penetrate protective gear."
	item = /obj/item/ammo_box/magazine/m9mm/ap
	purchasable_from = ~UPLINK_ALL_SYNDIE_OPS
	cost = 1

/datum/uplink_item/ammo/pistolhp
	name = "9mm Hollow Point Magazine"
	desc = "An additional 8-round 9mm magazine, compatible with the Makarov pistol. \
			These rounds are more damaging but ineffective against armour."
	item = /obj/item/ammo_box/magazine/m9mm/hp
	purchasable_from = ~UPLINK_ALL_SYNDIE_OPS
	cost = 1

/datum/uplink_item/ammo/pistolfire
	name = "9mm Incendiary Magazine"
	desc = "An additional 8-round 9mm magazine, compatible with the Makarov pistol. \
			Loaded with incendiary rounds which inflict little damage, but ignite the target."
	item = /obj/item/ammo_box/magazine/m9mm/fire
	purchasable_from = ~UPLINK_ALL_SYNDIE_OPS
	cost = 1

/datum/uplink_item/ammo/revolver
	name = ".357 Speed Loader"
	desc = "A speed loader that contains seven additional .357 Magnum rounds; usable with the Syndicate revolver. \
			For when you really need a lot of things dead."
	item = /obj/item/ammo_box/speedloader/c357
	purchasable_from = ~(UPLINK_ALL_SYNDIE_OPS | UPLINK_SPY) //nukies get their own version
	uplink_item_flags = SYNDIE_TRIPS_CONTRABAND
	cost = 1
