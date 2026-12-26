// Этот файл содержит переопределения для пакетов модсьютов из Nova modular.
// Соответствующий файл Nova: modular_nova/master_files/code/modules/cargo/packs/companies/modsuits.dm

// Переопределение для security plating pack: добавляет доступ к робототехнике.
/datum/supply_pack/companies/modsuits/plating/security
	access_view = ACCESS_ROBOTICS
	access = ACCESS_ROBOTICS

/datum/supply_pack/companies/modsuits/novelty_modules/atrocinator
	//contraband = TRUE

/datum/supply_pack/companies/modsuits/novelty_modules/tanner
	//contraband = TRUE

/datum/supply_pack/companies/modsuits/novelty_modules/rave
	//contraband = TRUE

/datum/supply_pack/companies/modsuits/anomalock
	order_flags = ORDER_INVISIBLE
