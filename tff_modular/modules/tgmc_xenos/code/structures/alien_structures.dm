/// TGMC_XENOS (old nova sector xenos)

/obj/structure/alien/egg/tgmc
	child_path = /obj/item/clothing/mask/facehugger/tgmc

	var/leap_range = 2
	var/return_timer

/obj/structure/alien/egg/tgmc/Grow()
	. = ..()
	proximity_monitor.set_range(leap_range - 1)

/obj/structure/alien/egg/tgmc/finish_bursting(kill = TRUE)
	if(child)
		var/obj/item/clothing/mask/facehugger/tgmc/child_hugger = child
		child_hugger.forceMove(get_turf(src))
		if(istype(child_hugger, child_path))
			if(kill)
				child_hugger.die()
			else
				if(!child_hugger.ProximityLeap(leap_range))
					return_timer = addtimer(CALLBACK(src, PROC_REF(return_child)), 15 SECONDS, TIMER_UNIQUE|TIMER_OVERRIDE|TIMER_DELETE_ME)
	return ..()

/obj/structure/alien/egg/tgmc/proc/return_child(obj/item/clothing/mask/facehugger/hugger)
	if(isnull(hugger))
		hugger = locate(child_path) in loc

	if(isnull(hugger) || !istype(hugger, child_path))
		return FALSE

	hugger.forceMove(src)
	child = hugger
	proximity_monitor.set_range(leap_range - 1)

	status = "grown"
	update_appearance()
	return TRUE

/obj/structure/alien/egg/tgmc/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(istype(tool, child_path))
		return return_child(tool) ? ITEM_INTERACT_SUCCESS : ITEM_INTERACT_FAILURE
	return ..()


// Температура при которой резина начинает получать урон поднята до ~72 градусов. Иначе на какой-нибудь серенити обычный атмос улицы будет убивать резину
/obj/structure/alien/weeds/should_atmos_process(datum/gas_mixture/air, exposed_temperature)
	return exposed_temperature > 345


// Дверка для ксенов!!
/obj/structure/mineral_door/tgmc_xeno
	name = "resin door"
	icon_state = "resin"
	max_integrity = 200
	armor_type = /datum/armor/tgmc_xeno_door

	close_delay = 7 SECONDS
	openSound = /datum/sound_effect/tgmc_xeno_door
	closeSound = /datum/sound_effect/tgmc_xeno_door
	sheetType = /obj/item/stack/sheet/animalhide/xeno
	sheetAmount = 1

/datum/sound_effect/tgmc_xeno_door
	file_paths = list(
		'tff_modular/modules/tgmc_xenos/sound/alien_resin_move1.ogg',
		'tff_modular/modules/tgmc_xenos/sound/alien_resin_move2.ogg',
	)

/datum/armor/tgmc_xeno_door
	melee = 20
	bullet = 40
	energy = 50
	bomb = 20
	fire = 20
	acid = 100

/obj/structure/mineral_door/tgmc_xeno/TryToSwitchState(atom/user)
	if(isSwitchingStates || !anchored)
		return
	if(istgmcalien(user))
		SwitchState()

/obj/structure/mineral_door/tgmc_xeno/CanAllowThrough(atom/movable/mover, border_dir)
	. = ..()
	if(.)
		return
	// Ларвы должны уметь проползать под дверкой
	if(istype(mover, /mob/living/carbon/alien/larva/tgmc))
		return TRUE

/obj/structure/mineral_door/tgmc_xeno/attack_alien(mob/living/carbon/alien/adult/user, list/modifiers)
	if(!user.combat_mode)
		TryToSwitchState(user)
		return
	return ..()

// При ломании ничего не должно падать на пол
/obj/structure/mineral_door/tgmc_xeno/atom_deconstruct(disassembled)
	return

// Киркой нельзя вскопать
/obj/structure/mineral_door/tgmc_xeno/pickaxe_door(mob/living/user, obj/item/I)
	return

// Велдер тоже не особо поможет
/obj/structure/mineral_door/tgmc_xeno/welder_act(mob/living/user, obj/item/I)
	return

// Дверку нельзя разобрать инструментами
/obj/structure/mineral_door/tgmc_xeno/wrench_act(mob/living/user, obj/item/tool)
	return
