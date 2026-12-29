hl.monitor({ output = "eDP-1", mode = "2560x1600", position = "0x0", scale = 1 })

hl.config({
    input = { touchpad = { tap_to_click = false, clickfinger_behavior = true } },
})
hl.device({ name = "apple-spi-trackpad", accel_profile = "adaptive", sensitivity = 0 })
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -d apple-panel-bl set +5%"))
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -d apple-panel-bl set 5%-"))

hl.monitor({ output = "ipad", mode = "1920x1440@60", position = "-1920x0", scale = 1 })
