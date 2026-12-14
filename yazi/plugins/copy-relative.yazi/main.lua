-- Copy paths relative to the git repository root.
--   plugin copy-relative      the selected files, or the file under the cursor
--   plugin copy-relative dir  the current directory
-- Outside a git repository, the path is copied from home (~/...).

local M = {}

local state = ya.sync(function(_, what)
	local tab = cx.active
	if what == "dir" then
		return { tostring(tab.current.cwd) }
	end

	-- tab.selected yields the selected files; each has a url.
	local paths = {}
	for _, file in pairs(tab.selected) do
		paths[#paths + 1] = tostring(file.url)
	end
	if #paths == 0 and tab.current.hovered then
		paths[1] = tostring(tab.current.hovered.url)
	end
	return paths
end)

local function git_root(dir)
	local out = Command("git")
		:arg({ "-C", dir, "rev-parse", "--show-toplevel" })
		:stdout(Command.PIPED)
		:stderr(Command.NULL)
		:output()
	if out and out.status.success then
		local root = out.stdout:gsub("%s+$", "")
		return root ~= "" and root or nil
	end
end

local function starts_with(s, prefix) return s:sub(1, #prefix) == prefix end

local function relative(path, is_dir, roots)
	local dir = is_dir and path or (path:match("^(.*)/[^/]*$") or path)
	if roots[dir] == nil then
		roots[dir] = git_root(dir) or false
	end

	local root = roots[dir]
	if root then
		if path == root then
			return "."
		elseif starts_with(path, root .. "/") then
			return path:sub(#root + 2)
		end
	end

	local home = os.getenv("HOME")
	if home and (path == home or starts_with(path, home .. "/")) then
		return "~" .. path:sub(#home + 1)
	end
	return path
end

function M:entry(job)
	ya.emit("escape", { visual = true })

	local is_dir = job.args[1] == "dir"
	local paths = state(is_dir and "dir" or "files")
	if #paths == 0 then
		return
	end

	local roots, out = {}, {}
	for i, p in ipairs(paths) do
		out[i] = relative(p, is_dir, roots)
	end

	ya.clipboard(table.concat(out, "\n"))
	local content = #out == 1 and out[1] or (#out .. " paths")
	ya.notify { title = "Copied", content = content, timeout = 2 }
end

return M
