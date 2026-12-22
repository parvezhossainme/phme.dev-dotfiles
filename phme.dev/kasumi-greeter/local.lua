-- Keyboard and monitors for the login screen, same syntax as your Hyprland config.
-- Created once by scripts/greeter.sh, never overwritten.
hl.config({ input = {
	kb_layout = "us",
	kb_variant = "",
	kb_options = "grp:alt_shift_toggle",
} })
hl.monitor({ output = "eDP-1", mode = "2560x1600@165.00", position = "4480x-40", scale = 1.66667 })
