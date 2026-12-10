/obj/machinery/photocopier
	var/allow_admin_blanks = FALSE

/obj/machinery/photocopier/Initialize(mapload)
	. = ..()
	if(is_centcom_level(src.z))
		allow_admin_blanks = TRUE

// Так же ради этого изменено ui_static_data в code\modules\paperwork\photocopier.dm
