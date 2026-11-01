#!/usr/bin/env bash
# Checks that Sorted Out's server answers, and keeps notice.json (which the app reads whenever our
# server does not answer) in step with it:
#
# - Down on two checks a minute apart: posts an outage notice, and fails this run, so GitHub
#   emails the repository owner. Once per outage, not every five minutes.
# - Up again: removes that notice. A notice someone wrote by hand (no "auto") is left alone.
#
# Run by .github/workflows/watch.yml every five minutes. Commits and pushes from the runner.
set -euo pipefail
cd "$(dirname "$0")"

API=https://api.lifeledzer.com/health
SITE=https://lifeledzer.com/

up() { curl -fsS -m 15 -o /dev/null "$API" && curl -fsS -m 15 -o /dev/null "$SITE"; }

# Two checks a minute apart, so a deploy's few-second restart is never called an outage.
state=up
if ! up; then sleep 60; up || state=down; fi
echo "Server is $state"

auto_notice() { [ -f notice.json ] && grep -q '"auto": *true' notice.json; }

publish() {  # <commit message>
  git config user.name "status-watch"
  git config user.email "status-watch@users.noreply.github.com"
  git add -A
  git commit -q --allow-empty -m "$1"
  git push -q
}

if [ "$state" = down ]; then
  if [ ! -f notice.json ]; then
    now=$(date -u +%Y-%m-%dT%H:%M:%SZ)
    cat > notice.json <<JSON
{
  "id": "outage-$now",
  "level": "warning",
  "title": "Groups are down for now",
  "message": "Sorted Out's server isn't answering, and we've been alerted. Your spends are safe on your phone. Groups will be back on their own; there's nothing you need to do.",
  "until": "$(date -u -d '+7 days' +%Y-%m-%dT%H:%M:%SZ)",
  "auto": true
}
JSON
    publish "Server down since $now: outage notice posted"
    echo "::error::api.lifeledzer.com is not answering. Outage notice posted for the app."
    exit 1
  fi
elif auto_notice; then
  git rm -q notice.json
  publish "Server back: outage notice removed"
fi

# GitHub stops scheduled workflows in a repository with no commits for 60 days.
if [ $(( $(date +%s) - $(git log -1 --format=%ct) )) -gt $(( 30 * 86400 )) ]; then
  publish "Still watching"
fi
