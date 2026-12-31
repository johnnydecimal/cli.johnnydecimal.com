# SPDX-License-Identifier: MIT
# move.sh - move a file or a folder into an ID, and undo a move
# Part of the Johnny.Decimal command line. Sourced by bin/jd, which sets
# $_JD_CLI_VERSION, $_JD_CLI_HELP_URL and $_JD_CLI_DIR, and after
# lib/paths.sh, which returns the path of the journal.
#
# It defines _jd_move and _jd_undo, which nav.sh calls for 'jd move' and
# 'jd undo':
#
#   jd move <path> <id>        move the file or folder at <path> into
#                              the folder for <id>, an ID or a W number
#   jd move <path> <id>/<sub>  into a subfolder of it. jd creates the
#                              subfolder if it does not exist
#   jd move ... --as <name>    and rename it
#   jd undo move               undo the newest move not yet undone
#   jd undo move <path>        undo the move to <path>
#
# Every move is one line in the journal, journal.jsonl, and so is every
# undo. The journal is append only. It records where jd moved each
# file, and 'jd undo move' reads it to undo a move. If jd cannot write
# to the journal, jd moves nothing.
#
# The journal is state, in the XDG sense: it is what this machine did.
# So it is in $XDG_STATE_HOME/johnnydecimal, and it does not sync.
#
# The CLI moves and journals. It does not determine where a file
# belongs, and it writes nothing into the JDex. An agent that files a
# mess reads the JSON result and writes the note itself.
#
# Requires jq. Works in bash 3.2+ and zsh.

_jd_move_usage() {
  cat <<'EOF'
usage: <system> move <path> <id>[/<subfolder>] [--as <name>]

  jd move ~/Downloads/invoice.pdf 21.34     into the folder for 21.34
  jd move ~/Desktop/Photos W0189            a folder moves whole
  jd move ~/Downloads/x.pdf "21.34/Bank statements"
                                            into a subfolder of 21.34
  jd move ~/Downloads/x.pdf 21.34 --as "2024-03-14 Statement.pdf"
                                            with a new name

It moves the file or folder at <path> into the folder for <id>, and
prints the new path. <id> is an ID, like 21.34, or a W number, like
W0189. If an ID is in the JDex but has no folder, jd creates its folder.

<id>/<subfolder> moves it into a subfolder of the ID's folder, one level
down. jd creates the subfolder when it does not exist. An undo does not
delete the subfolder.

--as <name> renames it in the same move. The journal stores both names,
in 'from' and 'to', and 'jd undo move' restores the old name.

It exits with an error, and moves nothing, when:

  - the target folder already contains something with that name. With
    --as, the check is on the new name. Pick another name and try again
  - the file is an iCloud stub, a '.name.icloud' file that is not
    downloaded. Download it first. A Dropbox file that is online-only
    is not detected: jd moves the placeholder
  - the target folder is inside the thing you are moving
  - the path ends in '/'. 'Photos/' means something in Photos, not
    Photos itself. "$PWD/$f" with an empty $f ends in '/' this way.
    To move the folder, leave the '/' off
  - you are in the folder you are moving, or in a folder inside it. cd
    out of it first

Every move is one line in the journal: when, which system, the ID,
from, to, and whether a person or a program ran the command. 'jd undo
move' reads the journal. 'jd paths journal' prints where the journal
is. Nothing is written into the JDex.

      --as <name>     the new name. --as=<name> works too
      --dry-run       print what it would do, and move nothing
      --json          print one JSON object on stdout instead of the
                       usual lines. { "ok": true, ... } or, on error,
                       { "ok": false, "code": "...", ... }
EOF
}

_jd_undo_usage() {
  cat <<'EOF'
usage: <system> undo move [<path>]

  jd undo move                 undo the newest move in this system
                               that is not yet undone
  jd undo move ~/D25/.../invoice.pdf
                               undo the move to that path, whichever
                               system it is in

It reads the journal, moves the file or folder back to where it came
from, and prints that path. The undo is one more line in the journal.
The journal is never edited. 'jd paths journal' prints where the
journal is.

It exits with an error, and moves nothing, when:

  - the moved thing is no longer where jd moved it
  - something else is now where it came from

      --dry-run       print what it would do, and move nothing
      --json          print one JSON object on stdout instead of the
                       usual lines
EOF
}

# ------------------------------------------------------------ small parts

# Print what happened, on stderr, so that stdout stays the new path.
_jd_move_say() { printf '     %s\n' "$*" >&2; }

# Record an error's code and path for --json, then print it the normal
# way. $1 code, $2 path this error is about (may be empty), $3+ the
# message. Always returns 1, so a caller must still run 'return 1'.
_jd_move_fail() {
  _JD_MOVE_CODE=$1
  _JD_MOVE_PATH=$2
  shift 2
  _JD_MOVE_MSG=$*
  _jd_nav_err "$@"
}

# The absolute path of $1, with no trailing slash. The folder above $1
# must exist. If it does not, this prints nothing and returns 1.
_jd_move_abs() {
  local p=$1 d b
  case $p in
    */) p=${p%/} ;;
  esac
  d=$(dirname -- "$p")
  b=$(basename -- "$p")
  d=$(cd -- "$d" 2>/dev/null && pwd) || return 1
  case $d in
    /) printf '/%s' "$b" ;;
    *) printf '%s/%s' "$d" "$b" ;;
  esac
}

# Who ran the command. The shell hook sets JD_HOOK, and a person types
# into the shell. Anything else is a program: a script, cron, an agent.
_jd_move_by() {
  if [ -n "${JD_HOOK-}" ]; then printf 'person'; else printf 'program'; fi
}

_jd_move_now() { date -u +%Y-%m-%dT%H:%M:%SZ; }

_jd_move_host() { uname -n 2>/dev/null; }

# jd must be able to write a line to the journal before anything moves.
# Create its folder, then check that the journal is writable. $1 the
# journal path.
#
# The folder is created with mode 700, and so is every folder above it
# that is missing. The XDG spec requires that of a program that creates
# one. The umask is set in a subshell, so it has no effect after the
# folder is created.
_jd_move_journal_ready() {
  local j=$1 d
  d=$(dirname -- "$j")
  [ -d "$d" ] || (umask 077 && mkdir -p -- "$d") 2>/dev/null
  if [ -e "$j" ]; then
    [ -f "$j" ] && [ -w "$j" ]
  else
    [ -d "$d" ] && [ -w "$d" ]
  fi
}

# One journal line, as JSON. $1 sys, $2 id, $3 kind, $4 from, $5 to,
# $6 by, $7 at, $8 host, $9 undoes (may be empty).
_jd_move_line() {
  jq -cn \
    --arg at "$7" --arg sys "$1" --arg id "$2" --arg kind "$3" \
    --arg from "$4" --arg to "$5" --arg by "$6" --arg host "$8" \
    --arg undoes "$9" \
    '{at: $at, sys: $sys, id: $id, kind: $kind, from: $from, to: $to,
      by: $by, host: $host}
     + (if $undoes == "" then {} else {undoes: $undoes} end)'
}

# Append $2 to the journal $1.
_jd_move_journal_append() {
  printf '%s\n' "$2" >>"$1"
}

# The folder for an ID or a W number in the filesystem, in
# $_JD_MOVE_FOLDER. $1 root, $2 jdex, $3 the ID. For an ID in the JDex
# with no folder, it creates the folder, as 'jd 21.34' does. It sets a
# variable and does not print, so that a caller need not run it in a
# subshell, where the error code would be lost. Returns 1 when there is
# no one folder.
_jd_move_folder() {
  local root=$1 jdex=$2 id=$3 m n depth=3
  _JD_MOVE_FOLDER=''
  case $id in
    [0-9][0-9].[0-9][0-9])
      m=$(_jd_nav_find "$root" 3 d -name "$id" -o -name "$id$_JD_SEP*")
      ;;
    [Ww][0-9][0-9][0-9][0-9])
      depth=2
      m=$(_jd_nav_find "$root" 2 d -iname "$id" -o -iname "$id$_JD_SEP*" -o -iname "$id~*")
      ;;
    *)
      _jd_move_fail not_an_id '' "'$id' is not an ID or a W number - an ID is required, like 21.34 or W0189"
      return 1
      ;;
  esac
  if [ -z "$m" ]; then
    m=$(_jd_nav_taken "$root" "$depth" d "$id" | head -n 1)
    if [ -n "$m" ]; then
      _jd_move_fail folder_exists "$m" "$id already has a folder, but its name does not have the separator '$_JD_SEP': $m"
      return 1
    fi
    m=$(_jd_nav_make_id "$root" "$jdex" "$id")
    case $? in
      1) _jd_move_fail no_match '' "no match for $id"; return 1 ;;
      2) _JD_MOVE_CODE=no_category; _JD_MOVE_MSG="the JDex has $id but there is no folder for its category"; return 1 ;;
    esac
  fi
  n=$(printf '%s' "$m" | grep -c '^')
  if [ "$n" -gt 1 ]; then
    {
      printf 'jd: %s matches for %s:\n' "$n" "$id"
      printf '%s\n' "$m" | while IFS= read -r p; do
        printf '%s\n' "${p#"$root"/}"
      done | _jd_nav_tree
    } >&2
    _JD_MOVE_CODE=ambiguous
    _JD_MOVE_PATH=$(printf '%s' "$m" | head -1)
    _JD_MOVE_MSG="$n matches for $id"
    return 1
  fi
  _JD_MOVE_FOLDER=$m
}

# --------------------------------------------------------------- --json

# The success object. $1 'true' or 'false' for dryRun. The rest is in
# $_JD_MOVE_*, set by the caller.
#
#   kind      "file" or "folder"
#   name      the name it has at 'to'. With --as, the new name
#   folder    the folder it is in at 'to': the ID's folder, or the
#             subfolder
#   by        "person" from the shell, "program" from anything else
#   at        when the journal line was written. Empty in a dry run
#   journal   the journal file
#   undoes    for an undo, the 'at' of the move it undid
_jd_move_emit_ok() {
  jq -n \
    --arg sys "$_JD_MOVE_SYS" \
    --arg id "$_JD_MOVE_ID" \
    --arg kind "$_JD_MOVE_KIND" \
    --arg from "$_JD_MOVE_FROM" \
    --arg to "$_JD_MOVE_TO" \
    --arg name "$(basename -- "$_JD_MOVE_TO")" \
    --arg folder "$(dirname -- "$_JD_MOVE_TO")" \
    --arg by "$_JD_MOVE_BY" \
    --arg at "$_JD_MOVE_AT" \
    --arg journal "$_JD_MOVE_JOURNAL" \
    --arg undoes "$_JD_MOVE_UNDOES" \
    --argjson dryRun "$1" \
    '{ok: true, sys: $sys, id: $id, kind: $kind, from: $from, to: $to,
      name: $name, folder: $folder,
      by: $by, at: $at, dryRun: $dryRun, journal: $journal}
     + (if $undoes == "" then {} else {undoes: $undoes} end)'
}

# The error object, in the shape 'jd new' uses. 'code' is never empty:
# an agent branches on it.
_jd_move_emit_err() {
  local code=$_JD_MOVE_CODE message=$_JD_MOVE_MSG
  [ -n "$code" ] || code=unknown
  [ -n "$message" ] || message='see the message on stderr'
  jq -n \
    --arg code "$code" \
    --arg message "$message" \
    --arg path "$_JD_MOVE_PATH" \
    '{ok: false, code: $code, message: $message, path: $path}'
}

# ------------------------------------------------------------- the words

# Reset the state both commands share. $1 sys, $2 root, $3 jdex.
_jd_move_reset() {
  _JD_MOVE_SYS=$1
  _JD_MOVE_ROOT=$2
  _JD_MOVE_JDEX=$3
  _JD_MOVE_JSON=0
  _JD_MOVE_HELP=0
  _JD_MOVE_DRY=0
  _JD_MOVE_CODE=''
  _JD_MOVE_PATH=''
  _JD_MOVE_MSG=''
  _JD_MOVE_ID=''
  _JD_MOVE_KIND=''
  _JD_MOVE_FROM=''
  _JD_MOVE_TO=''
  _JD_MOVE_BY=''
  _JD_MOVE_AT=''
  _JD_MOVE_UNDOES=''
  _JD_MOVE_JOURNAL=$(_jd_paths_journal)
  _JD_MOVE_FOLDER=''
  _JD_MOVE_W1=''
  _JD_MOVE_W2=''
  _JD_MOVE_NWORDS=0
  _JD_MOVE_AS=''
  _JD_MOVE_AS_SET=0
  _JD_MOVE_MKDIR=''
}

# Read the flags, and up to two words, into $_JD_MOVE_W1 and
# $_JD_MOVE_W2. A flag can go anywhere. '--' ends the flags, so a path
# that starts with '-' can follow it. '--as <name>' and '--as=<name>'
# set $_JD_MOVE_AS. $@ the words.
_jd_move_words() {
  local end=0 w
  # --json first, so that jd prints a JSON error for a bad word too. Only
  # up to '--': after that every word is a path or an ID.
  for w in "$@"; do
    case $w in
      --) break ;;
      --json) _JD_MOVE_JSON=1 ;;
    esac
  done
  while [ $# -gt 0 ]; do
    if [ "$end" -eq 0 ]; then
      case $1 in
        --) end=1; shift; continue ;;
        help | --help) _JD_MOVE_HELP=1; shift; continue ;;
        --dry-run) _JD_MOVE_DRY=1; shift; continue ;;
        --json) _JD_MOVE_JSON=1; shift; continue ;;
        --as=*) _JD_MOVE_AS=${1#--as=}; _JD_MOVE_AS_SET=1; shift; continue ;;
        --as)
          [ $# -gt 1 ] || { _jd_move_fail no_value '' "'--as' requires a name: --as \"...\""; return 1; }
          _JD_MOVE_AS=$2
          _JD_MOVE_AS_SET=1
          shift 2
          continue
          ;;
        -*) _jd_move_fail unknown_option '' "unknown option '$1'"; return 1 ;;
      esac
    fi
    _JD_MOVE_NWORDS=$((_JD_MOVE_NWORDS + 1))
    case $_JD_MOVE_NWORDS in
      1) _JD_MOVE_W1=$1 ;;
      2) _JD_MOVE_W2=$1 ;;
      *) _jd_move_fail unexpected_word '' "unexpected word '$1'"; return 1 ;;
    esac
    shift
  done
}

# The checks that both commands run before anything else: jq and the
# journal.
#
# This is also where jd prints the one line about a journal that is
# still in ~/.jd, the old place. The line is printed here, so that it is
# printed once for a command that uses the journal, and never with the
# help.
_jd_move_gate() {
  command -v jq >/dev/null 2>&1 || { _jd_move_fail no_jq '' "jq is not installed"; return 1; }
  _jd_paths_note journal
  _jd_move_journal_ready "$_JD_MOVE_JOURNAL" || {
    _jd_move_fail journal_not_writable "$_JD_MOVE_JOURNAL" "cannot write the journal, so nothing was moved: $_JD_MOVE_JOURNAL"
    return 1
  }
}

# Move $_JD_MOVE_FROM to $_JD_MOVE_TO, then journal it. The move comes
# first, so that the journal never records a move that did not happen.
# If jd then cannot write the line to the journal, the thing has moved,
# and jd prints the line on stderr, so that the line is not lost.
_jd_move_do() {
  local line
  mv -- "$_JD_MOVE_FROM" "$_JD_MOVE_TO" || {
    _jd_move_fail move_failed "$_JD_MOVE_FROM" "could not move $_JD_MOVE_FROM"
    return 1
  }
  _JD_MOVE_AT=$(_jd_move_now)
  line=$(_jd_move_line "$_JD_MOVE_SYS" "$_JD_MOVE_ID" "$_JD_MOVE_KIND" \
    "$_JD_MOVE_FROM" "$_JD_MOVE_TO" "$_JD_MOVE_BY" "$_JD_MOVE_AT" \
    "$(_jd_move_host)" "$_JD_MOVE_UNDOES")
  _jd_move_journal_append "$_JD_MOVE_JOURNAL" "$line" || {
    _jd_move_fail journal_failed "$_JD_MOVE_TO" \
      "moved, but could not write the journal. The line was: $line"
    return 1
  }
}

# ------------------------------------------------------------------ move

# _jd_move is the entry point nav.sh calls for 'jd move'. $1 the sys id,
# $2 the root, $3 the jdex (may be empty), then the user's words.
_jd_move() {
  _jd_move_reset "$1" "$2" "$3"
  shift 3
  _jd_move_inner "$@"
  _JD_MOVE_STATUS=$?
  if [ "$_JD_MOVE_JSON" -eq 1 ] && [ "$_JD_MOVE_STATUS" -ne 0 ]; then
    _jd_move_emit_err
  fi
  return "$_JD_MOVE_STATUS"
}

# Check a name that will be part of a path: a subfolder, or the name
# from --as. $1 what it is, for the message, $2 the name. Returns 1 and
# records the error when it cannot be a name.
_jd_move_check_name() {
  case $2 in
    '') _jd_move_fail bad_name '' "the $1 is empty"; return 1 ;;
    . | ..) _jd_move_fail bad_name '' "'$2' cannot be a $1"; return 1 ;;
    */*) _jd_move_fail bad_name '' "a $1 cannot contain '/': '$2'"; return 1 ;;
  esac
}

# Whether the current folder is $1 or is inside it. $1 a folder, from
# _jd_move_abs.
_jd_move_holds_cwd() {
  local from=$1 from_p cwd cwd_p
  from_p=$(cd -- "$from" 2>/dev/null && pwd -P) || from_p=$from
  cwd=${PWD-}
  cwd_p=$(pwd -P 2>/dev/null) || cwd_p=$cwd
  case "$cwd/" in "$from"/* | "$from_p"/*) return 0 ;; esac
  case "$cwd_p/" in "$from"/* | "$from_p"/*) return 0 ;; esac
  return 1
}

_jd_move_inner() {
  local src id sub folder name

  _jd_move_words "$@" || return 1
  if [ "$_JD_MOVE_HELP" -eq 1 ]; then
    _jd_move_usage
    return 0
  fi
  _jd_move_gate || return 1

  src=$_JD_MOVE_W1
  id=$_JD_MOVE_W2
  [ -n "$src" ] || { _jd_move_usage >&2; _jd_move_fail no_path '' "a path and an ID are required: jd move <path> <id>"; return 1; }
  [ -n "$id" ] || { _jd_move_fail no_id '' "an ID is required: jd move <path> <id>"; return 1; }

  # '21.34/Bank statements' is the ID, then one subfolder. Only one level
  # is supported for now, so jd rejects a second '/'.
  sub=''
  case $id in
    */*)
      sub=${id#*/}
      id=${id%%/*}
      sub=${sub%/}
      _jd_move_check_name subfolder "$sub" || return 1
      ;;
  esac
  if [ "$_JD_MOVE_AS_SET" -eq 1 ]; then
    _jd_move_check_name 'new name' "$_JD_MOVE_AS" || return 1
  fi

  # The source. jd rejects a stub before any search.
  name=$(basename -- "${src%/}")
  case $name in
    .*.icloud)
      _jd_move_fail not_downloaded "$src" "$name is an iCloud stub that is not downloaded - download it first"
      return 1
      ;;
  esac
  # A path that ends in '/' means something in that folder, not the
  # folder. "$dir/$name" with an empty $name ends in '/' this way. So jd
  # rejects it, though the folder exists.
  case $src in
    */)
      _jd_move_fail ends_in_slash "$src" "$src ends in '/' - check the path. To move the folder, leave the '/' off"
      return 1
      ;;
  esac
  if [ ! -e "$src" ] && [ ! -L "$src" ]; then
    _jd_move_fail no_source "$src" "$src does not exist"
    return 1
  fi
  _JD_MOVE_FROM=$(_jd_move_abs "$src") || {
    _jd_move_fail no_source "$src" "$src does not exist"
    return 1
  }
  if [ -d "$_JD_MOVE_FROM" ] && [ ! -L "$_JD_MOVE_FROM" ]; then
    _JD_MOVE_KIND=folder
  else
    _JD_MOVE_KIND=file
  fi

  # jd rejects the current folder, or a folder that contains it. A move
  # of that folder moves the shell's working folder too, and that is
  # almost never what the user meant: "$PWD/$f" with an empty $f names
  # it. The check is on both the logical and the physical path, so it
  # also detects the folder through a symlink.
  if [ "$_JD_MOVE_KIND" = folder ] && _jd_move_holds_cwd "$_JD_MOVE_FROM"; then
    _jd_move_fail holds_cwd "$_JD_MOVE_FROM" "you are in $_JD_MOVE_FROM, or in a folder inside it - check the path. To move it, cd out of it first"
    return 1
  fi

  # The target folder.
  _jd_move_folder "$_JD_MOVE_ROOT" "$_JD_MOVE_JDEX" "$id" || return 1
  folder=$_JD_MOVE_FOLDER
  _JD_MOVE_ID=$(basename -- "$folder")
  _JD_MOVE_ID=${_JD_MOVE_ID%%[ _~-]*}

  # A folder cannot go inside itself. The check is on the ID's folder,
  # so it covers a subfolder too.
  case "$folder/" in
    "$_JD_MOVE_FROM"/*)
      _jd_move_fail nested "$folder" "the folder for $id is inside $_JD_MOVE_FROM, so it cannot move there"
      return 1
      ;;
  esac

  # The subfolder. One that exists must be a folder. jd creates one that
  # does not, after the checks and before the move.
  _JD_MOVE_MKDIR=''
  if [ -n "$sub" ]; then
    folder="$folder/$sub"
    if [ -e "$folder" ] || [ -L "$folder" ]; then
      if [ ! -d "$folder" ] || [ -L "$folder" ]; then
        _jd_move_fail not_a_folder "$folder" "$sub is not a folder: $folder"
        return 1
      fi
    else
      _JD_MOVE_MKDIR=$folder
    fi
  fi

  [ "$_JD_MOVE_AS_SET" -eq 1 ] && name=$_JD_MOVE_AS
  _JD_MOVE_TO="$folder/$name"

  # A thing that is already at the target cannot move there.
  if [ "$_JD_MOVE_FROM" = "$_JD_MOVE_TO" ]; then
    _jd_move_fail exists "$_JD_MOVE_TO" "$name is already in $folder"
    return 1
  fi
  if [ -e "$_JD_MOVE_TO" ] || [ -L "$_JD_MOVE_TO" ]; then
    _jd_move_fail exists "$_JD_MOVE_TO" "$name already exists in $folder - rename one of them and try again"
    return 1
  fi

  _JD_MOVE_BY=$(_jd_move_by)
  printf 'jd: move %s\n' "$(basename -- "$_JD_MOVE_FROM")" >&2
  _jd_move_say "from    $_JD_MOVE_FROM"
  [ -n "$_JD_MOVE_MKDIR" ] && _jd_move_say "creates $_JD_MOVE_MKDIR"
  _jd_move_say "to      $_JD_MOVE_TO"
  [ "$_JD_MOVE_AS_SET" -eq 1 ] && _jd_move_say "as      $_JD_MOVE_AS"

  if [ "$_JD_MOVE_DRY" -eq 1 ]; then
    _jd_move_say 'nothing was moved'
    [ "$_JD_MOVE_JSON" -eq 1 ] && _jd_move_emit_ok true
    return 0
  fi

  if [ -n "$_JD_MOVE_MKDIR" ]; then
    mkdir -- "$_JD_MOVE_MKDIR" || {
      _jd_move_fail mkdir_failed "$_JD_MOVE_MKDIR" "could not create $_JD_MOVE_MKDIR"
      return 1
    }
  fi
  _jd_move_do || return 1

  if [ "$_JD_MOVE_JSON" -eq 1 ]; then
    _jd_move_emit_ok false
    return 0
  fi
  printf '%s\n' "$_JD_MOVE_TO"
}

# ------------------------------------------------------------------ undo

# _jd_undo is the entry point nav.sh calls for 'jd undo'. The word after
# 'undo' is the noun, and 'move' is the only one. $1 the sys id, $2 the
# root, $3 the jdex, then the user's words.
_jd_undo() {
  _jd_move_reset "$1" "$2" "$3"
  shift 3
  _jd_undo_inner "$@"
  _JD_MOVE_STATUS=$?
  if [ "$_JD_MOVE_JSON" -eq 1 ] && [ "$_JD_MOVE_STATUS" -ne 0 ]; then
    _jd_move_emit_err
  fi
  return "$_JD_MOVE_STATUS"
}

# The journal entry to undo, as one JSON object, or nothing. $1 the
# journal, $2 the sys, $3 the path, or empty for the newest move in the
# system.
#
# A move is undone when a later line has 'undoes' set to its 'at' and
# 'from' set to its 'to'. Only a later line: 'at' is to the second, so a
# move, its undo, and the same move again can share one 'at'. An undo
# line is never a candidate: undo of an undo is a new move, not a thing
# this function does.
_jd_undo_find() {
  jq -cs --arg sys "$2" --arg path "$3" '
    . as $all
    | def undone($n): . as $o
        | any($all[$n + 1:][]; (.undoes // "") == $o.at and .from == $o.to);
    [range(length) as $n
      | $all[$n]
      | select((.undoes // "") == "")
      | select(if $path == "" then .sys == $sys else .to == $path end)
      | select(undone($n) | not)]
    | last // empty
  ' "$1" 2>/dev/null
}

_jd_undo_inner() {
  local noun path entry name from_dir

  _jd_move_words "$@" || return 1
  noun=$_JD_MOVE_W1
  path=$_JD_MOVE_W2
  if [ "$_JD_MOVE_HELP" -eq 1 ]; then
    _jd_undo_usage
    return 0
  fi
  if [ "$_JD_MOVE_AS_SET" -eq 1 ]; then
    _jd_move_fail unknown_option '' "'--as' is for 'jd move' only - an undo restores the old name"
    return 1
  fi
  case $noun in
    move) ;;
    '')
      _jd_undo_usage >&2
      _jd_move_fail no_noun '' "a noun is required: 'jd undo move'"
      return 1
      ;;
    *)
      _jd_move_fail unknown_noun '' "cannot undo '$noun' - 'jd undo move' is the only undo"
      return 1
      ;;
  esac
  _jd_move_gate || return 1

  if [ -n "$path" ]; then
    path=$(_jd_move_abs "$path") || {
      _jd_move_fail no_source "$_JD_MOVE_W2" "$_JD_MOVE_W2 does not exist"
      return 1
    }
  fi
  if [ ! -f "$_JD_MOVE_JOURNAL" ]; then
    _jd_move_fail nothing_to_undo "$_JD_MOVE_JOURNAL" "there is no journal yet, so there is no move to undo"
    return 1
  fi
  entry=$(_jd_undo_find "$_JD_MOVE_JOURNAL" "$_JD_MOVE_SYS" "$path")
  if [ $? -ne 0 ] && [ -z "$entry" ]; then
    _jd_move_fail journal_unreadable "$_JD_MOVE_JOURNAL" "the journal is not one JSON object per line: $_JD_MOVE_JOURNAL"
    return 1
  fi
  if [ -z "$entry" ]; then
    if [ -n "$path" ]; then
      _jd_move_fail nothing_to_undo "$path" "the journal contains no move to $path that is not undone"
    else
      _jd_move_fail nothing_to_undo "$_JD_MOVE_JOURNAL" "the journal contains no move in $_JD_MOVE_SYS that is not undone"
    fi
    return 1
  fi

  # The undo is a move the other way. Its sys and id are the original's.
  _JD_MOVE_SYS=$(printf '%s' "$entry" | jq -r '.sys')
  _JD_MOVE_ID=$(printf '%s' "$entry" | jq -r '.id')
  _JD_MOVE_KIND=$(printf '%s' "$entry" | jq -r '.kind')
  _JD_MOVE_FROM=$(printf '%s' "$entry" | jq -r '.to')
  _JD_MOVE_TO=$(printf '%s' "$entry" | jq -r '.from')
  _JD_MOVE_UNDOES=$(printf '%s' "$entry" | jq -r '.at')
  name=$(basename -- "$_JD_MOVE_FROM")

  if [ ! -e "$_JD_MOVE_FROM" ] && [ ! -L "$_JD_MOVE_FROM" ]; then
    _jd_move_fail moved_since "$_JD_MOVE_FROM" "$name is no longer at $_JD_MOVE_FROM, so jd cannot move it back"
    return 1
  fi
  if [ -e "$_JD_MOVE_TO" ] || [ -L "$_JD_MOVE_TO" ]; then
    _jd_move_fail source_exists "$_JD_MOVE_TO" "something else is now at $_JD_MOVE_TO, so jd cannot move $name back"
    return 1
  fi
  from_dir=$(dirname -- "$_JD_MOVE_TO")
  [ -d "$from_dir" ] || {
    _jd_move_fail source_exists "$from_dir" "the original folder of $name does not exist: $from_dir"
    return 1
  }

  _JD_MOVE_BY=$(_jd_move_by)
  printf 'jd: undo move %s\n' "$name" >&2
  _jd_move_say "from    $_JD_MOVE_FROM"
  _jd_move_say "to      $_JD_MOVE_TO"

  if [ "$_JD_MOVE_DRY" -eq 1 ]; then
    _jd_move_say 'nothing was moved'
    [ "$_JD_MOVE_JSON" -eq 1 ] && _jd_move_emit_ok true
    return 0
  fi

  _jd_move_do || return 1

  if [ "$_JD_MOVE_JSON" -eq 1 ]; then
    _jd_move_emit_ok false
    return 0
  fi
  printf '%s\n' "$_JD_MOVE_TO"
}
