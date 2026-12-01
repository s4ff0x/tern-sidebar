#!/bin/sh
# Fake agents, to see and test the dots without a real agent.
#
#   sh fake-agents.sh              opens a "Dots demo" session with six tabs
#   sh fake-agents.sh TITLE PLAN   plays one fake agent in this terminal
#
# PLAN is a list of SECONDS:STATE steps, such as "1:working 4:done". The states are the ones
# of the Program Status Protocol (OSC 7501) that Tern reads: working, blocked, done, error, idle.

if [ $# -eq 0 ]; then
  self=$(cd "$(dirname "$0")" && pwd)/$(basename "$0")
  tern new session "Dots demo" -- sh "$self" "api: rate limits" "1:working" >/dev/null
  tern new tab "Dots demo" -- sh "$self" "checkout: tax bug" "1:working 7:blocked" >/dev/null
  tern new tab "Dots demo" -- sh "$self" "docs: install guide" "1:working 4:done" >/dev/null
  tern new tab "Dots demo" -- sh "$self" "ci: flaky e2e test" "2:working 10:error" >/dev/null
  tern new tab "Dots demo" -- sh "$self" "search: indexing" "" >/dev/null
  tern new tab "Dots demo" -- sh "$self" "db: orders schema" "5:working" >/dev/null
  echo "Expect, after ten seconds: blue, amber, green, red, no dot, blue."
  echo "The fake agents exit after ten minutes; close the session to end them sooner."
  exit
fi

printf '\033]2;%s\007' "$1"
start=$(date +%s)
for step in $2; do
  wait=$((start + ${step%%:*} - $(date +%s)))
  [ "$wait" -gt 0 ] && sleep "$wait"
  case "${step#*:}" in
    # A question for the user; title and msg are base64 ("Question", "Ok?").
    blocked) printf '\033]7501;state=blocked:id=q:kind=question:title=UXVlc3Rpb24=:msg=T2s/\007' ;;
    *) printf '\033]7501;state=%s\007' "${step#*:}" ;;
  esac
done
sleep 600
