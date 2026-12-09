-- Upstream's install recipe. This must be registered before vim.pack.add, since
-- add() fires PackChanged itself. The call blocks until the binary is written,
-- so a pack update cannot exit with a half-downloaded library.
vim.api.nvim_create_autocmd("PackChanged", {
	desc = "Download the fff.nvim binary on install and update",
	group = vim.api.nvim_create_augroup("fff-pack-changed", { clear = true }),
	callback = function(ev)
		local kind = ev.data.kind
		if ev.data.spec.name ~= "fff.nvim" or (kind ~= "install" and kind ~= "update") then
			return
		end
		if not ev.data.active then
			vim.cmd.packadd("fff.nvim")
		end
		require("fff.download").download_or_build_binary()
	end,
})

vim.pack.add({
	{ src = "https://github.com/dmtrKovalenko/fff.nvim", version = "v0.11.0" },
})

-- PackChanged only fires on install/update. If the binary download failed then,
-- or the plugin directory was copied in from another config, nothing would ever
-- retry and fff's UIEnter initializer would error on every startup. Heal that
-- here, before UIEnter runs. The check is just a stat when the binary is present.
local fff_download = require("fff.download")
if not vim.uv.fs_stat(fff_download.get_binary_path()) then
	local finished, ok, err
	fff_download.ensure_downloaded({
		force = true,
		extra_curl_args = { "--retry", "5", "--retry-delay", "1", "--connect-timeout", "10", "--max-time", "120" },
	}, function(success, failure)
		finished, ok, err = true, success, failure
	end)
	if not vim.wait(180000, function() return finished end, 100) then
		vim.notify("fff.nvim: binary download timed out", vim.log.levels.ERROR)
	elseif not ok then
		-- The prebuilt asset is normally reachable; fall back to a local build.
		finished = false
		fff_download.build_binary(function(success, failure)
			finished, ok, err = true, success, failure
		end)
		if not vim.wait(180000, function() return finished end, 100) then
			vim.notify("fff.nvim: local build timed out", vim.log.levels.ERROR)
		elseif not ok then
			vim.notify("fff.nvim: could not install Rust backend: " .. (err or "unknown error"), vim.log.levels.ERROR)
		end
	end
end

-- Only what differs from fff's own defaults: a shell prompt, a taller picker
-- with the prompt on top, a bigger preview read, and the vim-flavoured keys.
require("fff").setup({
	prompt = "> ",
	layout = {
		height = 0.85,
		width = 0.85,
		prompt_position = "top",
		preview_size = 0.45,
	},
	preview = {
		max_size = 15 * 1024 * 1024,
		chunk_size = 16384,
	},
	keymaps = {
		close = { "<Esc>", "<C-c>" },
		select = { "<CR>", "<C-o>" },
		move_up = { "<Up>", "<C-p>", "<C-k>" },
		move_down = { "<Down>", "<C-n>", "<C-j>" },
		preview_scroll_up = { "<C-u>", "<PageUp>" },
		preview_scroll_down = { "<C-d>", "<PageDown>" },
	},
})

-- stylua: ignore start
vim.keymap.set("n", "<leader><space>", function() require("fff").find_files() end, { desc = "Smart Find Files" })
vim.keymap.set("n", "<leader>/", function() require("fff").live_grep() end, { desc = "Grep" })
vim.keymap.set("n", "<leader>ff", function() require("fff").find_files() end, { desc = "Find Files" })
vim.keymap.set("n", "<leader>fg", function() require("fff").live_grep() end, { desc = "Grep" })
vim.keymap.set({ "n", "x" }, "<leader>fw", function() require("fff").live_grep_under_cursor() end, { desc = "Grep Word" })
vim.keymap.set("n", "<leader>fc", function() require("fff").find_files_in_dir(vim.fn.stdpath("config")) end, { desc = "Find Config File" })
vim.keymap.set("n", "<leader>fr", function() require("config.lists").recent() end, { desc = "Recent Files" })
vim.keymap.set("n", "<leader>fR", function() require("fff").resume() end, { desc = "Resume Last Search" })
-- stylua: ignore end
