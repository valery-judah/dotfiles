# Every zsh reads this file, scripts included, so it stays this small.
#
# Ubuntu's /etc/zsh/zshrc runs compinit before ~/.zshrc does, unless this is set. oh-my-zsh runs
# it again (shell/zsh/core.zsh), so a new shell would do the work twice, and the first run asks
# a question when other users can write to a folder of completions.
skip_global_compinit=1
