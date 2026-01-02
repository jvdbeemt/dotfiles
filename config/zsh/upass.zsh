load_secrets() {
  local category=default
	while [[ $# -gt 0 ]]; do
		case $1 in
		--verbose)
			VERBOSE=1
			shift
			;;
		--*)
			log_error "load_secrets: Unknown option: $1"
			return 1
			;;
		*)
			category="$1"
			shift
			;;
		esac
	done


  if [ "$category" = "default" ]; then
    source ~/.config/secrets/default*.zsh
  elif [ ! -f ~/.config/secrets/$category.zsh ]; then
    echo "load_secrets: Secret file $category does not exist"
  else
    source ~/.config/secrets/$category.zsh
  fi
}
