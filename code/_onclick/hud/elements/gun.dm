// The gun settings buttons.
/decl/hud_element/gun_mode
	screen_type = /atom/movable/screen/gun/mode
	uses_style = FALSE
	group = HUD_GROUP_PERMANENT

/decl/hud_element/gun_mode/setup(atom/movable/screen/screen, datum/hud/hud)
	var/mob/user = hud.owner
	hud.gun_setting_icon = screen
	if(user.client.gun_mode) // If in aim mode, correct the sprite.
		screen.set_dir(2)
	
	for(var/obj/item/gun/G in user) // If targeting someone, display the other buttons.
		if(isnull(G.aim_targets))
			continue
		hud.item_use_icon = new /atom/movable/screen/gun/item()
		if(user.client.target_can_click)
			hud.item_use_icon.set_dir(1)
		hud.adding.Add(hud.item_use_icon)
		hud.gun_move_icon = new /atom/movable/screen/gun/move()
		if(user.client.target_can_move)
			hud.gun_move_icon.set_dir(1)
			hud.gun_run_icon = new /atom/movable/screen/gun/run()
			if(user.client.target_can_run)
				hud.gun_run_icon.set_dir(1)
			hud.adding.Add(hud.gun_run_icon)
		hud.adding.Add(hud.gun_move_icon)