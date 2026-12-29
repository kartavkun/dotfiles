-- Build the optional helpers when their source directories are available.
if os.execute("test -d helpers/event_providers && test -d helpers/menus") then
    os.execute("(cd helpers && make)")
end
