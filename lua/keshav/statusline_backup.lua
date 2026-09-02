local M = {}

local lsp_progress = {}
local progress_sequence = 0

local modes = {
	["n"] = "NORMAL",
	["no"] = "OP-PENDING",
	["v"] = "VISUAL",
	["V"] = "V-LINE",
	["\22"] = "V-BLOCK",
	["s"] = "SELECT",
	["S"] = "S-LINE",
	["\19"] = "S-BLOCK",
	["i"] = "INSERT",
	["ic"] = "INSERT",
	["R"] = "REPLACE",
	["Rv"] = "V-REPLACE",
	["c"] = "COMMAND",
	["cv"] = "EX",
	["ce"] = "EX",
	["r"] = "PROMPT",
	["rm"] = "MORE",
	["r?"] = "CONFIRM",
	["!"] = "SHELL",
	["t"] = "TERMINAL",
}

local function escape(text)
	local escaped = tostring(text):gsub("%%", "%%%%")
	return escaped
end

local function highlight(name, text)
	return "%#" .. name .. "#" .. escape(text) .. "%*"
end

local function status_buffer()
	local winid = tonumber(vim.g.statusline_winid)
	if winid and vim.api.nvim_win_is_valid(winid) then
		return vim.api.nvim_win_get_buf(winid), winid
	end
	return vim.api.nvim_get_current_buf(), vim.api.nvim_get_current_win()
end

local function diagnostic_status(bufnr)
	local labels = {
		{ vim.diagnostic.severity.ERROR, "E", "DiagnosticError" },
		{ vim.diagnostic.severity.WARN, "W", "DiagnosticWarn" },
		{ vim.diagnostic.severity.INFO, "I", "DiagnosticInfo" },
		{ vim.diagnostic.severity.HINT, "H", "DiagnosticHint" },
	}
	local result = {}

	for _, item in ipairs(labels) do
		local count = #vim.diagnostic.get(bufnr, { severity = item[1] })
		if count > 0 then
			table.insert(result, highlight(item[3], item[2] .. ":" .. count))
		end
	end

	return table.concat(result, " ")
end

local function lsp_status(bufnr)
	local names = {}
	for _, client in ipairs(vim.lsp.get_clients({ bufnr = bufnr })) do
		table.insert(names, client.name)
	end
	table.sort(names)
	return table.concat(names, ",")
end

local function lsp_progress_status(bufnr)
	local attached = {}
	for _, client in ipairs(vim.lsp.get_clients({ bufnr = bufnr })) do
		attached[client.id] = true
	end

	local latest
	for _, progress in pairs(lsp_progress) do
		if attached[progress.client_id] and (not latest or progress.sequence > latest.sequence) then
			latest = progress
		end
	end
	if not latest then
		return ""
	end

	local label = latest.message or latest.title or "Loading"
	label = vim.fn.strcharpart(label, 0, 32)
	if type(latest.percentage) ~= "number" then
		return "LSP … " .. label
	end

	local percentage = math.min(100, math.max(0, math.floor(latest.percentage)))
	local width = 8
	local filled = math.floor(percentage * width / 100)
	local bar = string.rep("━", filled) .. string.rep("·", width - filled)
	return ("LSP [%s] %d%% %s"):format(bar, percentage, label)
end

function M.render()
	local bufnr, winid = status_buffer()
	local mode = modes[vim.api.nvim_get_mode().mode] or vim.api.nvim_get_mode().mode:upper()
	local name = vim.api.nvim_buf_get_name(bufnr)
	local filename = name == "" and "[No Name]" or vim.fn.fnamemodify(name, ":~:.")
	local flags = (vim.bo[bufnr].modified and " [+]" or "") .. (vim.bo[bufnr].readonly and " [RO]" or "")
	local branch = vim.b[bufnr].gitsigns_head or ""
	local diagnostics = diagnostic_status(bufnr)
	local clients = lsp_status(bufnr)
	local progress = lsp_progress_status(bufnr)
	local filetype = vim.bo[bufnr].filetype ~= "" and vim.bo[bufnr].filetype or "none"
	local cursor = vim.api.nvim_win_get_cursor(winid)
	local line = math.max(cursor[1], 1)
	local line_count = math.max(vim.api.nvim_buf_line_count(bufnr), 1)
	local percentage = math.floor(line * 100 / line_count)

	local left = {
		highlight("StatusLineMode", " " .. mode .. " "),
		escape(" " .. filename .. flags .. " "),
	}
	if branch ~= "" then
		table.insert(left, highlight("StatusLineGit", "  " .. branch .. " "))
	end
	if diagnostics ~= "" then
		table.insert(left, " " .. diagnostics .. " ")
	end
	if clients ~= "" then
		table.insert(left, highlight("StatusLineLsp", "  " .. clients .. " "))
	end
	if progress ~= "" then
		table.insert(left, highlight("StatusLineLspProgress", "  " .. progress .. " "))
	end

	local right = escape((" %s  %d:%d  %d%% "):format(filetype, line, cursor[2] + 1, percentage))
	return table.concat(left) .. "%=" .. right
end

local function apply_highlights()
	vim.api.nvim_set_hl(0, "StatusLineMode", { link = "Search" })
	vim.api.nvim_set_hl(0, "StatusLineGit", { link = "Special" })
	vim.api.nvim_set_hl(0, "StatusLineLsp", { link = "DiagnosticInfo" })
	vim.api.nvim_set_hl(0, "StatusLineLspProgress", { link = "DiagnosticWarn" })
end

function M.setup()
	apply_highlights()
	vim.o.statusline = "%!v:lua.require'keshav.statusline'.render()"

	local group = vim.api.nvim_create_augroup("keshav_statusline", { clear = true })
	vim.api.nvim_create_autocmd("ColorScheme", {
		group = group,
		callback = apply_highlights,
	})

	vim.api.nvim_create_autocmd("LspProgress", {
		group = group,
		callback = function(event)
			local data = event.data
			local params = data and data.params
			local value = params and params.value
			if type(value) ~= "table" then
				return
			end

			local key = data.client_id .. ":" .. tostring(params.token)
			if value.kind == "end" then
				lsp_progress[key] = nil
			else
				progress_sequence = progress_sequence + 1
				local previous = lsp_progress[key] or {}
				lsp_progress[key] = {
					client_id = data.client_id,
					title = value.title or previous.title,
					message = value.message or previous.message,
					percentage = value.percentage or previous.percentage,
					sequence = progress_sequence,
				}
			end
			vim.cmd.redrawstatus()
		end,
	})

	vim.api.nvim_create_autocmd("LspDetach", {
		group = group,
		callback = function(event)
			local client_id = event.data and event.data.client_id
			for key, progress in pairs(lsp_progress) do
				if progress.client_id == client_id then
					lsp_progress[key] = nil
				end
			end
		end,
	})
end

return M
