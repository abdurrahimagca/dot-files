#!/bin/sh
# Writes each space's active tab name into a $tab token for the sidebar.
# Runs once per herdr event; no loop.
herdr workspace list 2>/dev/null | jq -r '.result.workspaces[] | "\(.workspace_id) \(.active_tab_id)"' |
while read -r ws tab; do
  name=$(herdr tab list --workspace "$ws" 2>/dev/null |
    jq -r --arg t "$tab" '.result.tabs[] | select(.tab_id==$t) | .label' | sed 's/^\[[0-9]*\] //')
  [ -n "$name" ] && herdr workspace report-metadata "$ws" --source tabsync --token "tab=$name" >/dev/null 2>&1
done
