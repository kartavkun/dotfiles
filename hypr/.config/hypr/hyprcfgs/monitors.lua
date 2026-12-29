hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

local hostname_file = io.open("/proc/sys/kernel/hostname", "r")
local hostname = hostname_file and hostname_file:read("*l")
if hostname_file then
    hostname_file:close()
end

if hostname == "bashka" then
    local bashka = require("hyprcfgs.hosts.bashka")
    bashka.apply(bashka.current_mode())
else
    local ipad_position = "auto"
    if hostname == "raptiloide" then
        ipad_position = require("hyprcfgs.hosts.raptiloide")
    end

    hl.monitor({ output = "ipad", mode = "1920x1440@60", position = ipad_position, scale = 1 })
end
