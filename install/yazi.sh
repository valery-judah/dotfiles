# Step "yazi": the yazi plugins and flavor listed in yazi/package.toml. `ya pkg` puts them in
# the repo's yazi/plugins and yazi/flavors, where git ignores them (except the repo's own).

step_yazi() {
  local action=install output names
  section "yazi plugins and flavor"
  if ! have ya; then
    warn "yazi isn't installed, so its plugins weren't either"
    hint "Install yazi (it's in the Brewfile), then run ./install.sh yazi"
    return 0
  fi
  if [ "$UPDATE" = 1 ]; then
    action=upgrade
  fi
  # ya prints a few lines for every package, each time; show them only when it fails. It uses
  # the repo's folder, whether or not ~/.config/yazi links to it yet.
  if ! output=$(YAZI_CONFIG_HOME=$DOTFILES_DIR/yazi ya pkg "$action" 2>&1); then
    printf '%s\n' "$output"
    fail "ya pkg $action failed; see its messages above"
    return 0
  fi
  names=$(yazi_packages | sed 's/.*|//' | paste -s -d ',' - | sed 's/,/, /g')
  ok "installed at the versions in yazi/package.toml: $names"
  if [ "$UPDATE" = 1 ] \
    && ! git -C "$DOTFILES_DIR" diff --quiet -- yazi/package.toml 2>/dev/null; then
    info "yazi/package.toml has new versions: commit it"
  fi
}
