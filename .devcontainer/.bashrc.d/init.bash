for script in "$HOME"/.bashrc.d/*.sh; do
    [[ -f "$script" && -r "$script" ]] || continue
    source "$script"
done
unset script
