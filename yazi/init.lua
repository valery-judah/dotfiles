-- Bookmarks (yamb.yazi). Keep them in yazi's config folder, the same file `ug` reads in the
-- shell. yamb's own default is always ~/.config/yazi, which is wrong when YAZI_CONFIG_HOME or
-- XDG_CONFIG_HOME point elsewhere: bookmarks would be lost or saved where `ug` can't see them.
local config_dir = os.getenv("YAZI_CONFIG_HOME")
	or ((os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")) .. "/yazi")

require("yamb"):setup {
	path = config_dir .. "/bookmark",
	jump_notify = true,
	cli = "fzf",
}

-- Z (zoxide): add the folders visited in yazi to zoxide's list, so Z has places to offer.
require("zoxide"):setup {
	update_db = true,
}
