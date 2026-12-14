-- Check for plugin updates on startup and install them in the background,
-- reporting each stage through fidget toasts instead of lazy's focus-stealing
-- message/float. Equivalent to running `:Lazy` + `U` by hand.

local M = {}

-- Skip if another nvim instance started an update this recently. Prevents two
-- instances (e.g. several tmux panes opened at once) racing on the same git
-- repos and lazy-lock.json.
local COOLDOWN_SECONDS = 5 * 60
local stamp_path = vim.fn.stdpath("state") .. "/lazy-auto-update.stamp"
local CLIENT = "lazy.nvim"

local function recently_ran()
	local stat = vim.uv.fs_stat(stamp_path)
	return stat and (os.time() - stat.mtime.sec) < COOLDOWN_SECONDS
end

local function touch_stamp()
	local f = io.open(stamp_path, "w")
	if f then
		f:write(tostring(os.time()))
		f:close()
	end
end

local function notify(msg, level)
	require("fidget").notify(msg, level or vim.log.levels.INFO, { group = CLIENT, annote = CLIENT })
end

-- Plugins whose last manage run produced a task error.
local function failed_plugins(names)
	local Plugin = require("lazy.core.plugin")
	local Config = require("lazy.core.config")
	local failed = {}
	for _, name in ipairs(names) do
		local plugin = Config.plugins[name]
		if plugin and Plugin.has_errors(plugin) then
			table.insert(failed, name)
		end
	end
	return failed
end

local function pending_updates()
	local names = {}
	for name, plugin in pairs(require("lazy.core.config").plugins) do
		if plugin._.updates then
			table.insert(names, name)
		end
	end
	table.sort(names)
	return names
end

local function run_update(names)
	local handle = require("fidget.progress.handle").create({
		title = "Updating plugins",
		message = #names .. " pending: " .. table.concat(names, ", "),
		lsp_client = { name = CLIENT },
	})

	require("lazy.manage")
		.update({ show = false, plugins = names })
		:wait(function()
			local failed = failed_plugins(names)
			if #failed > 0 then
				handle.message = "finished with errors"
				handle:cancel()
				notify(
					"Update failed for: " .. table.concat(failed, ", ") .. "\nRun :Lazy to see details.",
					vim.log.levels.ERROR
				)
			else
				handle.message = "done"
				handle:finish()
				notify(("Updated %d plugin%s. Restart nvim to apply."):format(#names, #names == 1 and "" or "s"))
			end
		end)
end

function M.run()
	if #vim.api.nvim_list_uis() == 0 or recently_ran() then
		return
	end
	touch_stamp()

	local handle = require("fidget.progress.handle").create({
		title = "Checking for plugin updates",
		message = "fetching…",
		lsp_client = { name = CLIENT },
	})

	require("lazy.manage")
		.check({ show = false })
		:wait(function()
			local names = pending_updates()
			if #names == 0 then
				handle.message = "all plugins up to date"
				handle:finish()
				return
			end
			handle.message = #names .. " update" .. (#names == 1 and "" or "s") .. " available"
			handle:finish()
			run_update(names)
		end)
end

function M.setup()
	vim.api.nvim_create_autocmd("User", {
		pattern = "VeryLazy",
		once = true,
		group = vim.api.nvim_create_augroup("LazyAutoUpdate", {}),
		callback = function()
			-- Let the UI settle before kicking off git work.
			vim.defer_fn(M.run, 1000)
		end,
	})
end

return M
