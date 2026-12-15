
// Fixes the desynchronizer being usable while the user is inside another desynchronizer's spacetime pocket.
// Vanilla desync() only checks its own sync_holder, so activating a second desynchronizer inside a
// sync_holder would rip the user out of it into a second pocket, leaving both timers running.

/obj/item/desynchronizer/desync(mob/living/user)
	if(istype(user.loc, /obj/effect/abstract/sync_holder))
		to_chat(user, span_userdanger("[src] sparks violently! You cannot desynchronize spacetime that is already desynchronized!"))
		playsound(src, SFX_SPARKS, 50, TRUE)
		new /obj/effect/particle_effect/sparks(drop_location())
		return
