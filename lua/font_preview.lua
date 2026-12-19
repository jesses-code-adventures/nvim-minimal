local M = {}

M.extensions = { "ttf", "otf", "ttc", "otc" }

function M.command(file)
	local script = assert(vim.api.nvim_get_runtime_file("scripts/font-preview.bash", false)[1])
	return { "bash", script, file }
end

function M.setup()
	local patterns = {}
	for _, ext in ipairs(M.extensions) do
		patterns[#patterns + 1] = "*." .. ext:gsub("%a", function(c)
			return "[" .. c .. c:upper() .. "]"
		end)
	end
	vim.api.nvim_create_autocmd("BufReadCmd", {
		group = vim.api.nvim_create_augroup("FontPreview", { clear = true }),
		pattern = patterns,
		callback = function(event)
			local buf = event.buf
			local filename = vim.api.nvim_buf_get_name(buf)
			vim.bo[buf].swapfile = false
			vim.bo[buf].buftype = "nofile"
			vim.api.nvim_buf_call(buf, function()
				vim.fn.jobstart(M.command(filename), { term = true })
			end)
			-- Preserve the original path for Oil's parent directory and selection.
			vim.api.nvim_buf_set_name(buf, filename)
			vim.bo[buf].filetype = "font"
			vim.bo[buf].modified = false
		end,
	})
end

return M
