hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@74", position = "0x0", scale = 1 })
hl.monitor({ output = "HDMI-A-2", mode = "1920x1080@60", position = "0x1080", scale = 1, transform = 2 })

hl.device({ name = "epic-mouse-v1", sensitivity = -0.5 })

return "-1920x720"
