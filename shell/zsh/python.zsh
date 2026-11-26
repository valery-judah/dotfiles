# Python versions and environments are managed by uv. macOS has no `python` or `pip`
# commands, so point them at python3. Inside an active venv, python3 is the venv's Python.
alias python='python3'
alias pip='python3 -m pip'

# Disable the default virtualenv prompt modification
# Powerlevel10k and other zsh themes handle the virtualenv display natively,
# and modifying PS1 manually can break the VS Code terminal integration.
export VIRTUAL_ENV_DISABLE_PROMPT=1
