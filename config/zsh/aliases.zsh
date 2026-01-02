function chrome() {
  if [ "$1" != "" ]; then
    /Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome --app="$1"
  fi
}

alias sternp=stern cluster-test -o json --template '{{ .Message }}'|jq -Cr '"\u001b[31m" + .ts + ": \u001b[32m" + .logging_pod + ": \u001b[0m" + ( .record.message // .msg)'
