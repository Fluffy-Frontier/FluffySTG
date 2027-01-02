// Соответствующий файл Nova: modular_nova/master_files/code/modules/cargo/packs/companies/ammo.dm

// Переопределение для пакета Vitezstvi shrapnel grenade shells: помечает как контрабанду
/datum/supply_pack/companies/mags_and_ammo/vitezstvi/grenade_shells/shrapnel
	order_flags = ORDER_GOODY | ORDER_CONTRABAND

// Переопределение для пакета Vitezstvi phosphor grenade shells: помечает как контрабанду
/datum/supply_pack/companies/mags_and_ammo/vitezstvi/grenade_shells/phosphor
	order_flags = ORDER_GOODY | ORDER_CONTRABAND

/datum/supply_pack/companies/mags_and_ammo/vitezstvi/shot_shells/suppressor
	contains = list(/obj/item/ammo_box/advanced/s12gauge/suppressor)

// Переопределение для пакета Sol grenade drum: помечает как контрабанду
/datum/supply_pack/companies/mags_and_ammo/sol_grenade_drum
	order_flags = ORDER_GOODY | ORDER_CONTRABAND

// Переопределение для пакета HC surplus Lanca magazine: помечает как контрабанду.
/datum/supply_pack/companies/mags_and_ammo/hc_surplus/lanca
	order_flags = parent_type::order_flags | ORDER_CONTRABAND

// Переопределение для пакета HC surplus AMR magazine: помечает как контрабанду.
/datum/supply_pack/companies/mags_and_ammo/hc_surplus/amr_magazine
	order_flags = parent_type::order_flags | ORDER_CONTRABAND

//Pretty evil shitttt about special ammo
/datum/supply_pack/companies/machines/vitezstvi/ammo_disk/variant
	order_flags = ORDER_INVISIBLE

/datum/supply_pack/companies/machines/vitezstvi/ammo_disk/lethal_gimmick
	order_flags = ORDER_INVISIBLE

/datum/supply_pack/companies/mags_and_ammo/vitezstvi/ammo_boxes/peacekeeper_hp
	order_flags = ORDER_INVISIBLE

/datum/supply_pack/companies/mags_and_ammo/vitezstvi/ammo_boxes/peacekeeper_ap
	order_flags = ORDER_INVISIBLE

/datum/supply_pack/companies/mags_and_ammo/vitezstvi/ammo_boxes/auto10mm_hp
	order_flags = ORDER_INVISIBLE

/datum/supply_pack/companies/mags_and_ammo/vitezstvi/ammo_boxes/auto10mm_ap
	order_flags = ORDER_INVISIBLE

/datum/supply_pack/companies/mags_and_ammo/vitezstvi/ammo_boxes/strilka_ap
	order_flags = ORDER_INVISIBLE

/datum/supply_pack/companies/mags_and_ammo/vitezstvi/ammo_boxes/sol35_ripper
	order_flags = ORDER_INVISIBLE

/datum/supply_pack/companies/mags_and_ammo/vitezstvi/ammo_boxes/sol40_flame
	order_flags = ORDER_INVISIBLE

/datum/supply_pack/companies/mags_and_ammo/vitezstvi/ammo_boxes/sol40_pierce
	order_flags = ORDER_INVISIBLE

/datum/supply_pack/companies/mags_and_ammo/vitezstvi/ammo_boxes/trappiste585_incendiary
	order_flags = ORDER_INVISIBLE
