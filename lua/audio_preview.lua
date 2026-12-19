local M = {}

M.extensions = { "wav", "mp3", "ogg", "oga", "opus", "flac", "m4a", "aac", "aif", "aiff", "wma" }

function M.setup()
	local group = vim.api.nvim_create_augroup("AudioPlayback", { clear = true })
	local patterns = {}
	for _, ext in ipairs(M.extensions) do
		patterns[#patterns + 1] = "*." .. ext:gsub("%a", function(c)
			return "[" .. c .. c:upper() .. "]"
		end)
	end
	vim.api.nvim_create_autocmd("BufReadCmd", {
		group = group,
		pattern = patterns,
		callback = function(event)
			local buf = event.buf
			local filename = vim.api.nvim_buf_get_name(buf)
			local job
			vim.bo[buf].buftype = "nofile"
			vim.bo[buf].bufhidden = "wipe"
			vim.bo[buf].swapfile = false
			vim.bo[buf].filetype = "audio"

			local function render(status)
				if not vim.api.nvim_buf_is_valid(buf) then return end
				vim.bo[buf].modifiable = true
				vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
					"Audio: " .. vim.fs.basename(filename), "", status, "",
					"<Space>  Play / stop", "r        Restart", "s        Stop",
					"-        Return to directory",
				})
				vim.bo[buf].modified = false
				vim.bo[buf].modifiable = false
			end

			local function stop()
				local previous = job
				job = nil
				if previous then vim.fn.jobstop(previous) end
				render("Stopped")
			end

			local function play()
				stop()
				if vim.fn.executable("ffplay") ~= 1 then
					render("Playback requires ffplay: brew install ffmpeg")
					return
				end
				local errors = {}
				job = vim.fn.jobstart({ "ffplay", "-nodisp", "-autoexit", "-loglevel", "error", "-i", filename }, {
					on_stderr = function(_, data)
						for _, line in ipairs(data) do
							if line ~= "" and #errors < 8 then errors[#errors + 1] = line end
						end
					end,
					on_exit = function(id, code)
						if job ~= id then return end
						job = nil
						render(code == 0 and "Finished" or ("Playback failed: " .. table.concat(errors, " ")))
					end,
				})
				if job <= 0 then
					job = nil
					render("Could not start ffplay")
				else
					render("Playing")
				end
			end

			vim.keymap.set("n", "<Space>", function()
				if job then stop() else play() end
			end, { buffer = buf, desc = "Play / stop audio" })
			vim.keymap.set("n", "r", play, { buffer = buf, desc = "Restart audio" })
			vim.keymap.set("n", "s", stop, { buffer = buf, desc = "Stop audio" })
			vim.api.nvim_create_autocmd({ "BufWinLeave", "BufUnload" }, {
				group = group, buffer = buf, callback = stop,
			})
			play()
		end,
	})
end

return M
