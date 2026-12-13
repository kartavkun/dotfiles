if vim.fn.has("nvim-0.12") == 0 then
	error("This configuration requires Neovim 0.12 or newer (vim.pack).")
end

require("config.options")
require("config.keymaps")
-- require("config.autocmds")

local plugins_dir = vim.fn.stdpath("config") .. "/lua/plugins"

for name, type in vim.fs.dir(plugins_dir) do
	if type == "file" and name:match("%.lua$") then
		require("plugins." .. name:gsub("%.lua$", ""))
	end
end
