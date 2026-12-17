#!/usr/bin/env bash
# Claude Code status line: reads session JSON on stdin, prints one line.
# Uses the terminal's 16 ANSI colours so it follows the current theme.

IFS=$'\x1f' read -r dir model effort ctx h5 h5_reset d7 d7_reset cost < <(
  jq -r '[
    (.workspace.current_dir // .cwd // ""),
    (.model.display_name // "?"),
    (.effort.level // ""),
    (.context_window.used_percentage // 0 | floor),
    (.rate_limits.five_hour.used_percentage // "" | if . == "" then . else floor end),
    (.rate_limits.five_hour.resets_at // "" | if . == "" then . else floor end),
    (.rate_limits.seven_day.used_percentage // "" | if . == "" then . else floor end),
    (.rate_limits.seven_day.resets_at // "" | if . == "" then . else floor end),
    (.cost.total_cost_usd // 0)
  ] | map(tostring) | join("\u001f")'
)

reset=$'\e[0m' bold=$'\e[1m' dim=$'\e[2m' italic=$'\e[3m'
red=$'\e[31m' green=$'\e[32m' yellow=$'\e[33m' cyan=$'\e[36m'
sep="  ${dim}│${reset}  "

# level <percent>: sets $colour by how close to the limit we are
level() {
  if (($1 >= 80)); then colour=$red
  elif (($1 >= 50)); then colour=$yellow
  else colour=$green; fi
}

# until_reset <epoch>: sets $left to a short countdown, e.g. 2h05m
until_reset() {
  local s=$(($1 - EPOCHSECONDS))
  ((s < 0)) && s=0
  if ((s >= 86400)); then left="$((s / 86400))d$((s % 86400 / 3600))h"
  elif ((s >= 3600)); then printf -v left '%dh%02dm' $((s / 3600)) $((s % 3600 / 60))
  else left="$((s / 60))m"; fi
}

# Directory and git, styled like the starship prompt
out="${bold}${cyan}${dir##*/}${reset}"
if status=$(git --no-optional-locks -C "$dir" status --porcelain=v2 --branch 2>/dev/null); then
  branch='' oid='' ahead=0 behind=0 changed=0 untracked=0
  while IFS= read -r line; do
    case $line in
      '# branch.oid '*) oid=${line#\# branch.oid } ;;
      '# branch.head '*) branch=${line#\# branch.head } ;;
      '# branch.ab '*)
        read -r _ _ ahead behind <<<"$line"
        ahead=${ahead#+} behind=${behind#-} ;;
      '? '*) ((untracked++)) ;;
      [12u]' '*) ((changed++)) ;;
    esac
  done <<<"$status"
  [[ $branch == '(detached)' ]] && branch=${oid:0:7}
  out+=" ${italic}${cyan}${branch}${reset}"
  ((changed)) && out+=" ${yellow}●${changed}${reset}"
  ((untracked)) && out+=" ${dim}?${untracked}${reset}"
  ((ahead)) && out+=" ${cyan}⇡${ahead}${reset}"
  ((behind)) && out+=" ${cyan}⇣${behind}${reset}"
fi

out+="${sep}${model}"
[[ $effort ]] && out+=" ${dim}${effort}${reset}"

# Context window bar, 10 cells
level "$ctx"
filled=$(((ctx + 5) / 10))
((filled > 10)) && filled=10
printf -v on '%*s' "$filled" ''
printf -v off '%*s' $((10 - filled)) ''
out+="${sep}${colour}${on// /━}${reset}${dim}${off// /━}${reset} ${colour}${ctx}%${reset}"

# Plan limits when available, otherwise session cost
if [[ $h5 || $d7 ]]; then
  limits=''
  if [[ $h5 ]]; then
    level "$h5"
    limits+="${dim}5h${reset} ${colour}${h5}%${reset}"
    [[ $h5_reset ]] && until_reset "$h5_reset" && limits+=" ${dim}${left}${reset}"
  fi
  if [[ $d7 ]]; then
    level "$d7"
    limits+="${limits:+  }${dim}7d${reset} ${colour}${d7}%${reset}"
    # The weekly reset only matters once you're getting close
    ((d7 >= 50)) && [[ $d7_reset ]] && until_reset "$d7_reset" && limits+=" ${dim}${left}${reset}"
  fi
  out+="${sep}${limits}"
else
  LC_ALL=C printf -v cost '%.2f' "$cost"
  out+="${sep}${dim}\$${cost}${reset}"
fi

printf '%s\n' "$out"
