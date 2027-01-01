/obj/effect/mob_spawn/ghost_role/robot/ghostcafe/special(mob/living/silicon/robot/spawned_robot, mob/mob_possessor, apply_prefs)
	var/timeofdeath = mob_possessor?.persistent_client?.time_of_death
	. = ..()
	spawned_robot.timeofdeath = timeofdeath

/obj/effect/mob_spawn/ghost_role/human/ghostcafe/special(mob/living/spawned_human, mob/mob_possessor, apply_prefs)
	var/timeofdeath = mob_possessor?.persistent_client?.time_of_death
	. = ..()
	spawned_human.timeofdeath = timeofdeath
