vim.pack.add({
	{ src = "https://github.com/supermaven-inc/supermaven-nvim" },
})

-- blink-cmp-supermaven provides completions without the nvim-cmp source.
local logger = require("supermaven-nvim.logger")
local warn = logger.warn
function logger:warn(message)
	if vim.startswith(message, "nvim-cmp is not available, but inline completion is disabled.") then
		return
	end
	return warn(self, message)
end

require("supermaven-nvim").setup({
	disable_inline_completion = true,
	disable_keymaps = true,
})
