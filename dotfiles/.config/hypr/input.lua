-- -----------------------------------------------------
-- Input
-- -----------------------------------------------------

hl.config({
    input = {
        kb_layout    = "us",
        kb_variant   = "",
        kb_model     = "",
        kb_options   = "grp:alt_shift_toggle",
        kb_rules     = "",

        follow_mouse = 1,

        sensitivity  = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad     = {
            natural_scroll = true,
        },
    },
})

-- ML4W touchpad toggle (written by ~/.config/ml4w/scripts/ml4w-toggle-touchpad).
-- Always set the touchpad state explicitly so a previous disabled state cannot
-- persist across reloads.
local touchpad_disabled = false
local touchpad_state = io.open(os.getenv("HOME") .. "/.cache/ml4w-touchpad-disabled", "r")
if touchpad_state then
    local line = touchpad_state:read("*l")
    touchpad_state:close()
    touchpad_disabled = (line == "1")
end
hl.device({
    name = "asup1208:00-093a:3011-touchpad",
    enabled = not touchpad_disabled,
})
