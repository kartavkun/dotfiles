hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

local hostname_file = io.open("/proc/sys/kernel/hostname", "r")
local hostname = hostname_file and hostname_file:read("*l")
if hostname_file then
    hostname_file:close()
end

local os_release = io.open("/etc/os-release", "r")
local os_id
if os_release then
    os_id = ("\n" .. os_release:read("*a") .. "\n"):match("\nID=\"?([%w_.-]+)\"?\n")
    os_release:close()
end

local ipad_position = "auto"
if hostname == "raptiloide" then
    ipad_position = require("hyprcfgs.hosts.raptiloide")
elseif os_id == "arch" then
    ipad_position = require("hyprcfgs.hosts.arch-desktop")
end

hl.monitor({ output = "ipad", mode = "1920x1440@60", position = ipad_position, scale = 1 })
