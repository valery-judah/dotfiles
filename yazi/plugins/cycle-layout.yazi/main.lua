--- @sync entry
-- Cycle the column widths (parent, current, preview) through a list of layouts.
-- The first layout is the `ratio` Yazi started with (yazi.toml, default 1:4:3).

local LAYOUTS = {
	{ name = "wide preview", ratio = { 1, 2, 5 } },
	{ name = "no preview", ratio = { 1, 4, 0 } },
	{ name = "no parent", ratio = { 0, 1, 1 } },
}

local function entry(st)
	if not st.layouts then
		local r = rt.mgr.ratio
		st.layouts = { { name = "default", ratio = { r[1], r[2], r[3] } } }
		for _, l in ipairs(LAYOUTS) do
			st.layouts[#st.layouts + 1] = l
		end
		st.i = 1
	end

	st.i = st.i % #st.layouts + 1
	local l = st.layouts[st.i]
	rt.mgr.ratio = { l.ratio[1], l.ratio[2], l.ratio[3] }
	ya.emit("app:resize", {})
	ya.notify { title = "Layout", content = l.name, timeout = 1 }
end

return { entry = entry }
