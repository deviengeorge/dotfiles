# Open a folder in Neovim with its own working directory
nvf() {
  local target="${1:-.}"
  # Convert to absolute path (Zsh built‑in, handles symlinks)
  local abs_path=${target:A}

  if [[ ! -d "$abs_path" ]]; then
    echo "Error: '$target' is not a directory." >&2
    return 1
  fi

  # Launch Neovim: first change cwd, then open the folder
  nvim --cmd "cd $abs_path" "$abs_path"
}
