vim.pack.add({
	{ src = "https://github.com/loctvl842/monokai-pro.nvim" },
})

local monokai = require("monokai-pro")

monokai.setup({
	override_palette = function(filter)
		if filter == "light" then
			-- Match the Monokai Pro Light Sun palette in Kitty.
			return {
				background = "#f8efe7",
				text = "#2c232e",
				dark1 = "#ede3da",
				dark2 = "#d9cbc3",
				accent1 = "#b2365c",
				accent2 = "#a34924",
				accent3 = "#925400",
				accent4 = "#176e5b",
				accent5 = "#205f9b",
				accent6 = "#6851a2",
				dimmed1 = "#72696d",
				dimmed2 = "#82777c",
				dimmed3 = "#6d6467",
				dimmed4 = "#beafa9",
				dimmed5 = "#d9cbc3",
			}
		end
	end,
})

local filters = { light = "light", dark = "classic" }
monokai.set_filter(filters[vim.o.background])

vim.api.nvim_create_autocmd("OptionSet", {
	group = vim.api.nvim_create_augroup("MonokaiAppearance", { clear = true }),
	pattern = "background",
	nested = true,
	callback = function()
		local filter = filters[vim.o.background]
		if vim.g.colors_name == "monokai-pro" and monokai.get_config().filter ~= filter then
			monokai.set_filter(filter)
		end
	end,
})
