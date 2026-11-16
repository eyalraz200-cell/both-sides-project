#!/bin/zsh
# Hourly — what launchd runs (com.bothsides.approve-hourly):
#   1. publish once the review issue says approve (approve_check.py)
#   2. catch-up: if the weekly refresh is overdue (last run > 7 days ago — the Mac was
#      shut down on Wednesday, so launchd skipped it), run it now. A run in progress
#      holds a lock file so two can't overlap.
export PATH="/Library/Frameworks/Python.framework/Versions/3.14/bin:/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin"   # the python3 that has openpyxl/openai/requests
cd "${0:a:h}" || exit 1
python3 approve_check.py

LOCK=_acled-filter/refresh.lock
LAST=_acled-filter/last-fetch.json
if [[ -e $LOCK ]] && kill -0 "$(cat $LOCK 2>/dev/null)" 2>/dev/null; then
  exit 0                                   # a refresh is running right now
fi
if [[ ! -e $LAST ]] || [[ -n $(find $LAST -mtime +7) ]]; then
  echo "==== $(date) catch-up: weekly refresh overdue"
  ./refresh_weekly.sh >> _acled-filter/launchd-weekly.log 2>&1
fi
# Monthly Fortress refresh: due on the 10th; overdue once this month's 10th has passed and the
# last export is older than that 10th (a shut-down Mac on the 10th, a moved folder, any miss).
LAST_TIUD=_acled-filter/last-tiud.json
DUE=$(date +%Y-%m-10)
if [[ $(date +%Y-%m-%d) > $DUE || $(date +%Y-%m-%d) == $DUE ]] && [[ ! -e $LAST_TIUD || $(python3 -c "import json;print(json.load(open('$LAST_TIUD')).get('run',''))") < $DUE ]]; then
  echo "==== $(date) catch-up: monthly Fortress refresh overdue"
  ./refresh_monthly.sh >> _acled-filter/launchd-monthly.log 2>&1
fi
