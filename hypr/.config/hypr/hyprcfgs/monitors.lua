hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

local hostname_file = io.open("/proc/sys/kernel/hostname", "r")
local hostname = hostname_file and hostname_file:read("*l")
if hostname_file then
    hostname_file:close()
end

local ipad_position = "auto"
if hostname == "raptiloide" then
    ipad_position = require("hyprcfgs.hosts.raptiloide")
elseif hostname == "bashka" then
    ipad_position = require("hyprcfgs.hosts.bashka")
end

hl.monitor({ output = "ipad", mode = "1920x1440@60", position = ipad_position, scale = 1 })
