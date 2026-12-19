local M = {}

M.extensions = { "png", "jpg", "jpeg", "gif", "webp", "avif", "bmp", "ico", "tif", "tiff", "svg" }

function M.command(file)
	-- Symbol output works inside Neovim's terminal, including in Rex/tmux.
	return { "chafa", "--format=symbols", "--colors=full", "--probe=off", "--animate=off", "--", file }
end

function M.setup()
	local patterns = {}
	for _, ext in ipairs(M.extensions) do
		patterns[#patterns + 1] = "*." .. ext:gsub("%a", function(c)
			return "[" .. c .. c:upper() .. "]"
		end)
	end
	vim.api.nvim_create_autocmd("BufReadCmd", {
		group = vim.api.nvim_create_augroup("ImagePreview", { clear = true }),
		pattern = patterns,
		callback = function(event)
			local buf = event.buf
			local filename = vim.api.nvim_buf_get_name(buf)
			vim.bo[buf].swapfile = false
			vim.bo[buf].buftype = "nofile"
			if vim.fn.executable("chafa") ~= 1 then
				vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "Image preview requires chafa: brew install chafa" })
				vim.bo[buf].modifiable = false
				return
			end
			-- Keep the image's filename, but use a terminal buffer so ANSI colors render
			-- and :write cannot accidentally overwrite the original image.
			vim.api.nvim_buf_call(buf, function()
				vim.fn.jobstart(M.command(filename), { term = true })
			end)
			-- Starting a terminal renames the buffer to term://<cwd>//... .
			-- Restore the file path so Oil finds its parent and selects the image.
			vim.api.nvim_buf_set_name(buf, filename)
			vim.bo[buf].filetype = "image"
			vim.bo[buf].modified = false
		end,
	})
end

return M
