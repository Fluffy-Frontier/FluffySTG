
/obj/item/assembly/signaler/internal/mod_springlock
	var/obj/item/mod/module/springlock/remote/linked_module

/obj/item/assembly/signaler/internal/mod_springlock/Destroy()
	linked_module = null
	return ..()

/obj/item/assembly/signaler/internal/mod_springlock/ui_state(mob/user)
	return GLOB.hands_state

/obj/item/assembly/signaler/internal/mod_springlock/ui_status(mob/user, datum/ui_state/state)
	if(!linked_module || !user.is_holding(linked_module))
		return UI_CLOSE
	return linked_module.ui_status(user, state)

/obj/item/assembly/signaler/internal/mod_springlock/can_interact(mob/user)
	return linked_module && user.is_holding(linked_module)

/obj/item/assembly/signaler/internal/mod_springlock/receive_signal(datum/signal/signal)
	if(!signal || signal.data["code"] != code)
		return FALSE
	linked_module?.on_signal_received()
	return TRUE


// Модуль Убийца
/obj/item/mod/module/springlock/remote
	name = "\improper Assassination MOD Module"
	desc = "A compact, moisture-insulated springlock mechanism outfitted with a remote signal receiver \
		and a holographic shell. Can be disguised to mimic any standard MODsuit module."
	icon_state = "springlock"
	module_type = MODULE_USABLE
	allow_flags = list(MODULE_ALLOW_INACTIVE)
	complexity = 1
	step_change = 1
	incompatible_modules = list(/obj/item/mod/module/springlock)

	var/obj/item/assembly/signaler/internal/mod_springlock/internal_signaler
	var/original_name
	var/original_desc
	var/original_icon
	var/original_icon_state

/obj/item/mod/module/springlock/remote/Initialize(mapload)
	. = ..()
	original_name = name
	original_desc = desc
	original_icon = icon
	original_icon_state = icon_state

	internal_signaler = new(src)
	internal_signaler.linked_module = src

/obj/item/mod/module/springlock/remote/Destroy()
	QDEL_NULL(internal_signaler)
	return ..()

// Вода не активирует
/obj/item/mod/module/springlock/remote/on_part_activation()
	return

/obj/item/mod/module/springlock/remote/on_part_deactivation(deleting = FALSE)
	return

// Ручная активация даже в выключенном моде
/obj/item/mod/module/springlock/remote/on_use(mob/activator)
	if(!mod?.wearer)
		return FALSE
	trigger_springlock()
	return TRUE

// Активация по сигналеру, но только когда мод включен
/obj/item/mod/module/springlock/remote/proc/on_signal_received()
	if(!mod?.active)
		return
	trigger_springlock()

/obj/item/mod/module/springlock/remote/proc/trigger_springlock()
	if(set_off || !mod?.wearer || mod.wearer.stat == DEAD)
		return
	if(mod.active)
		snap_signal()
	else
		set_off = TRUE
		to_chat(mod.wearer, span_danger("[src] makes an ominous click sound..."))
		playsound(src, 'sound/items/modsuit/springlock.ogg', 75, TRUE)
		addtimer(CALLBACK(src, PROC_REF(snap_shut)), rand(3 SECONDS, 5 SECONDS))

// Меню настройки сигнала и маскировки при нажатии в рук
/obj/item/mod/module/springlock/remote/attack_self(mob/user, modifiers)
	if(mod)
		return ..()

	var/list/choices = list(
		"Configure Signal" = image(icon = 'icons/obj/devices/new_assemblies.dmi', icon_state = "signaller"),
		"Disguise Module" = image(icon = 'icons/obj/clothing/modsuit/mod_modules.dmi', icon_state = "chameleon"),
		"Reset Disguise" = image(icon = original_icon, icon_state = original_icon_state),
	)

	var/choice = show_radial_menu(user, src, choices, require_near = TRUE)
	switch(choice)
		if("Configure Signal")
			internal_signaler?.ui_interact(user)
			return TRUE
		if("Disguise Module")
			choose_disguise(user)
			return TRUE
		if("Reset Disguise")
			reset_disguise(user)
			return TRUE

/obj/item/mod/module/springlock/remote/proc/choose_disguise(mob/user)
	var/static/list/disguise_options
	if(!disguise_options)
		disguise_options = list()
		var/base_name = /obj/item/mod/module::name
		for(var/obj/item/mod/module/mod_type as anything in subtypesof(/obj/item/mod/module))
			if(ispath(mod_type, /obj/item/mod/module/springlock))
				continue
			var/init_name = initial(mod_type.name)
			var/init_icon_state = initial(mod_type.icon_state)
			if(!init_name || !init_icon_state || init_name == base_name)
				continue
			disguise_options[init_name] = mod_type

	var/picked_name = tgui_input_list(user, "Select a module to disguise as", "Module Disguise", sort_list(disguise_options))
	if(!picked_name || mod || !user.is_holding(src))
		return

	var/obj/item/mod/module/chosen_type = disguise_options[picked_name]
	name = initial(chosen_type.name)
	desc = initial(chosen_type.desc)
	icon = initial(chosen_type.icon)
	icon_state = initial(chosen_type.icon_state)
	overlay_state_inactive = initial(chosen_type.overlay_state_inactive)
	overlay_state_active = initial(chosen_type.overlay_state_active)

	update_appearance()
	balloon_alert(user, "disguised as [name]")

/obj/item/mod/module/springlock/remote/proc/reset_disguise(mob/user)
	name = original_name
	desc = original_desc
	icon = original_icon
	icon_state = original_icon_state
	overlay_state_inactive = initial(overlay_state_inactive)
	overlay_state_active = initial(overlay_state_active)

	update_appearance()
	balloon_alert(user, "disguise cleared")

/obj/item/storage/box/syndie_kit/assassination_module
	name = "assassination module kit"
	desc = "A sleek black box containing a disguised springlock MODsuit module and a paired remote signaller."

/obj/item/storage/box/syndie_kit/assassination_module/PopulateContents()
	var/obj/item/mod/module/springlock/remote/module = new(src)
	var/obj/item/assembly/signaler/signaler = new(src)

	var/paired_freq = sanitize_frequency(rand(MIN_FREE_FREQ, MAX_FREE_FREQ), free = TRUE)
	var/paired_code = rand(1, 100)

	if(module.internal_signaler)
		module.internal_signaler.set_frequency(paired_freq)
		module.internal_signaler.code = paired_code

	signaler.set_frequency(paired_freq)
	signaler.code = paired_code
