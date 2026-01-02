ISSUENR=0

jirac() {
  jiratype=$1
  export summary=$2
  extras=$3
  templ="Story-tpl.md"
  
  ls ~/.config/.jira/${jiratype}-tpl.md 2>&1 >/dev/null
  retVal=$?

  if [ $retVal -eq 0 ]; then
    templ=~/.config/.jira/${jiratype}-tpl.md
  fi

  if [ -z "$summary" ]; then
    echo "Usage: jirac TYPE 'Summary'"
    return
  fi

  ISSUER=$(cat $templ | envsubst | jira issue create \
    -t"${jiratype}" -s "${summary}" \
    -a$(jira me) --template - $extras)

  ISSUENR=$(echo $ISSUER|grep -E 'browse/[a-zA-Z0-9-]+'|sed -E 's/.*browse\/([a-zA-Z0-9-]+)/\1/')
  jira issue move $ISSUENR "Backlog"

  read -q "REPLY?Do you want to edit issue $ISSUENR? "
  echo    # (optional) move to a new line
  if [[ $REPLY =~ ^[Yy]$ ]]
  then
    jira issue edit $ISSUENR
  fi
}

jiran() {
  jirac $@
  jira issue move $ISSUENR "In Progress"
}

jira_get_nr() {
  git rev-parse --abbrev-ref HEAD|grep -E '^[a-zA-Z]+-[0-9]+-'|sed -E 's/^([a-zA-Z]+-[0-9]+)-.*/\1/'
}

jiracm() {
  comment=$1
  if [[ $1 =~ ^[a-zA-Z]+-[0-9]+ ]]; then
    comment=$2
    ISSUENR=$1
  else
    ISSUENR=$(jira_get_nr)
  fi

  if [ -z $comment ]; then
    echo "Please supply a comment"
    return
  fi

  if [ -z $ISSUENR ]; then
    echo "Could not find issue id"
    return
  fi

  echo "Issue: $ISSUENR"
  jira issue comment add $ISSUENR $comment
}

jirawl() {
  worklog=$1
  comment=$2
  if [[ $1 =~ ^[a-zA-Z]+-[0-9]+ ]]; then
    comment=$3
    worklog=$2
    ISSUENR=$1
  else
    ISSUENR=$(jira_get_nr)
  fi

  if [ -z $comment ]; then
    echo "Please supply a comment"
    return
  fi

  if [ -z $ISSUENR ]; then
    echo "Could not find issue id"
    return
  fi

  echo "Issue: $ISSUENR"
  jira issue worklog add $ISSUENR $worklog $comment
}

jiram() {
  if [[ $1 =~ ^[a-zA-Z]+-[0-9]+ ]]; then
    ISSUENR=$1
  else
    ISSUENR=$(jira_get_nr)
  fi

  if [ -z $ISSUENR ]; then
    echo "Could not find issue id"
    return
  fi

  echo "Issue: $ISSUENR"
  jira issue move $ISSUENR
}

#alias jirasp="jira sprint list --current -a$(jira me)"
