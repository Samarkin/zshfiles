# Shortcuts for frequent commands

if which eza > /dev/null 2>&1; then
  alias ls='eza --classify=auto'
elif ls --version 2>&1 | grep -q 'GNU\|BusyBox'; then
  alias ls='ls -F --color=auto'
else
  alias ls='ls -FG'
fi

alias grep='grep --color=auto'
alias rgi='rg --no-ignore'
alias cd..='cd ..'

# Succeed only if the input consists of printable ASCII, tabs, CRs, and newlines.
# Otherwise print every other character and return 1, or return 2 on a read error.
function check-ascii {
  local matches st match char code name
  local -A descriptions
  # Match a byte along with any UTF-8 continuation bytes that follow it
  matches=$(LC_ALL=C command grep -aHno $'[^\t\r -~][\x80-\xBF]*' -- "$@")
  st=$?

  for match in ${(f)matches}; do
    char=${match##*:}
    # Decode each distinct character only once to avoid spawning redundant processes
    if (( ! ${+descriptions[$char]} )); then
      if code=$(print -rn -- $char | iconv -f UTF-8 -t UTF-32BE 2>/dev/null); then
        code=$(print -rn -- $code | od -An -tx1)
        descriptions[$char]=$(printf 'U+%04X' 0x${code//[[:space:]]/})
        # Append the Unicode name where ICU tools are installed
        if command -v uconv > /dev/null; then
          name=$(print -rn -- $char | uconv -f utf-8 -t utf-8 -x any-name 2>/dev/null) &&
            descriptions[$char]+=" ${${name#??\{}%\}}"
        fi
      else
        code=$(print -rn -- $char | od -An -tx1)
        descriptions[$char]="bytes${(U)code}"
      fi
    fi
    print -r -- "${match%:*}: ${descriptions[$char]}"
  done

  # Invert the status of grep, but relay its errors
  (( st > 1 )) && return $st
  (( st == 1 ))
}
