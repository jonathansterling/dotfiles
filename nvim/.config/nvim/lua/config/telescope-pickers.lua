-- find_files/live_grep wrappers with toggleable file filters.
-- <C-s> hides rspec files, <C-b> hides structure.sql and migrations.
-- Each toggle flips its filter and reruns the search in place.
local M = {}

M.filters = {
	specs = {
		hidden = true,
		label = "specs",
		patterns = { "_spec%.rb$", "^spec/", "/spec/" },
	},
	db = {
		hidden = true,
		label = "db",
		patterns = { "structure%.sql$", "^db/migrate/", "/db/migrate/" },
	},
}

local filter_order = { "specs", "db" }

local filter_keys = {
	specs = "<C-s>",
	db = "<C-b>",
}

local function with_filters(opts, title)
	opts = opts or {}
	local patterns = {}
	local legend = {}
	for _, name in ipairs(filter_order) do
		local filter = M.filters[name]
		if filter.hidden then
			vim.list_extend(patterns, filter.patterns)
		end
		local icon = filter.hidden and "\u{f096}" or "\u{f14a}"
		table.insert(legend, filter_keys[name] .. " " .. filter.label .. " " .. icon)
	end
	if #patterns > 0 then
		opts.file_ignore_patterns = patterns
	end
	opts.prompt_title = title
	opts.results_title = table.concat(legend, "  |  ")
	return opts
end

function M.find_files(opts)
	require("telescope.builtin").find_files(with_filters(opts, "Find Files"))
end

function M.live_grep(opts)
	require("telescope.builtin").live_grep(with_filters(opts, "Live Grep"))
end

-- Builds the in-picker action: flip the named filter and relaunch the same
-- picker, preserving whatever was typed in the prompt
function M.toggle(filter_name, picker_name)
	return function(prompt_bufnr)
		local filter = M.filters[filter_name]
		filter.hidden = not filter.hidden
		local line = require("telescope.actions.state").get_current_line()
		require("telescope.actions").close(prompt_bufnr)
		M[picker_name]({ default_text = line })
	end
end

function M.mappings(picker_name)
	local keys = {}
	for name, key in pairs(filter_keys) do
		keys[key] = M.toggle(name, picker_name)
	end
	return { i = keys, n = keys }
end

return M
