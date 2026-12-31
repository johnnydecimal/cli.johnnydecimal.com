# SPDX-License-Identifier: MIT
# nav.sh - Johnny.Decimal navigation
# Part of the Johnny.Decimal command line. Sourced by bin/jd, which sets
# $_JD_CLI_VERSION, $_JD_CLI_HELP_URL and $_JD_CLI_DIR, and after
# lib/paths.sh, which prints where the config is.
#
# It defines _jd_nav, which bin/jd calls with the system to act on and
# the words the user typed. It reads the config to find that system's
# root folder and JDex.
#
# An empty system means the default one: the entry marked default: true,
# else the first entry.
#
# Nothing here cd's. A move ends at _jd_nav_arrive, which prints the
# folder. The reason is in the comment at the top of bin/jd.
#
# 'jd new', 'jd move', 'jd undo', 'jd upgrade', 'jd login' and 'jd
# paths' are words this file does not act on. It passes the rest of the
# line to _jd_new, in lib/new.sh, to _jd_move and _jd_undo, in
# lib/move.sh, to _jd_upgrade and _jd_login, in lib/upgrade.sh, or to
# _jd_paths, in lib/paths.sh.
#
# Requires jq. Works in bash 3.2+ and zsh.

_jd_nav_err() { printf 'jd: %s\n' "$*" >&2; return 1; }

# The one 'no config' message, so that every command that requires the
# config prints the same message, which names the fix. $1 the config
# path.
_jd_nav_no_config_msg() {
  printf "no config at %s\n    See %s for instructions.\n    To generate a prompt so your agent can do this for you: jd agent-setup" \
    "$1" "$_JD_CLI_HELP_URL"
}

# Print the folder a move ends at. $1 the absolute path. This is the one
# place a move ends, and the only thing that writes a path to stdout.
#
# On its own the program cannot change the directory of the shell that
# called it, so the program prints the folder and exits: the path, one
# line, status 0. That is the answer to 'where is 11.11', and it is what
# a script or an agent reads.
#
# jd.sh sets JD_HOOK, because jd.sh can change the directory of the
# shell. jd.sh receives the same path and status 3, which no other thing
# here returns. The hook runs the cd.
_jd_nav_arrive() {
  printf '%s\n' "$1"
  [ -n "${JD_HOOK-}" ] && return 3
  return 0
}

# Print the sys id of the default system: the entry marked default:
# true, else the first entry. An entry with no sys is named by its place
# in the array, '#0', which _jd_nav reads as well as a sys id.
#
# Returns 1 if the config contains no system to name, which is also the
# result for a config that jq cannot read.
_jd_nav_default_sys() {
  local cfg sys idx
  cfg=$(_jd_paths_config)
  sys=$(jq -r '(.systems | (map(select(.default == true))[0] // .[0])).sys // empty' \
    "$cfg" 2>/dev/null)
  if [ -z "$sys" ]; then
    idx=$(jq -r '(.systems | to_entries | (map(select(.value.default == true))[0] // .[0])).key' \
      "$cfg" 2>/dev/null)
    case $idx in
      '' | null | *[!0-9]*) return 1 ;;
    esac
    sys="#$idx"
  fi
  printf '%s' "$sys"
}

# Print the version if $1 is a version word. Returns 0 if it printed
# the version.
_jd_nav_is_version() {
  case ${1-} in
    -v|--version|version) printf 'jd %s\n' "$_JD_CLI_VERSION"; return 0 ;;
  esac
  return 1
}

_jd_nav_usage() {
  printf 'jd %s\n\n' "$_JD_CLI_VERSION"
  cat <<'EOF'
usage: <system> [jdex] [target]
       jdex [target]

  <system>              cd to the system root
  <system> 20-29        cd to an area
  <system> 22           cd to a category
  <system> 11.11        cd to an ID
  <system> W0189        cd to a work package
  <system> 11.11+ name  cd to the folder '+ name' in 11.11, or in a
                        work package. '11.11+name' also works
  <system> tripsy       search all IDs for a word, cd if one match
  <system> 21. tripsy   search inside category 21 (bare '21' also works)
  <system> 20-29 word   search inside area 20-29
  <system> jdex ...     same targets, in the JDex instead of the filesystem
  <system> version      print the version
  <system> agent-setup  print a prompt for your agent, which writes the
                        config file for you. 'jd agent-setup --help'
                        prints more
  <system> new id 21 A title
                        create the next free ID in category 21. '21.34+
                        Name' creates an extension of ID 21.34.
                        'jd new id --help' prints more
  <system> new wp 21.41 A title
                        create a new work package. 'jd new wp --help'
                        prints more
  <system> move <path> 21.34
                        move a file or folder into the folder for
                        21.34, and journal it. 'jd move --help' prints
                        more
  <system> undo move    move it back. 'jd undo move --help' prints more
  <system> beta on|off  turn beta features on or off. 'jd beta' prints
                        which
  <system> upgrade --dry-run
                        list the changes between the installed release
                        of the LAS or the SBS, and the current release.
                        'jd upgrade --help' prints more
  <system> login        store the API key that 'jd upgrade' uses
  <system> paths        print where jd stores its config and its journal,
                        and where jd itself is. 'jd paths --help' prints
                        more
  <system> update       pull the latest version of jd. 'jd update
                        --help' prints more

jd is the default system, or the only one. jdex is its JDex, so 'jdex
11.11' and 'jd jdex 11.11' are the same command.

If two or more folders match, jd prints the list and does not cd. Word
search ignores case. If an ID or work package in the JDex has no
folder, jd creates the folder.

From a script or an agent, run the program. Nothing has to be sourced
first. This copy of the program is:

EOF
  # The path of this copy, not the one the README names, so that the
  # line is true wherever the repo was cloned.
  printf '  %s/bin/jd\n' "$_JD_CLI_DIR"
  cat <<'EOF'

  <program> 11.11             print the folder for 11.11
  <program> --system P76 22   act on another system. --system is
                              only read as the first word
  <program> paths             print where jd stores its files

A move prints the folder on stdout and exits 0. Set JD_HOOK and it
prints the same folder and exits 3, and on status 3 the shell runs cd.
EOF
}

# Print sorted matches at one depth. $1 tree, $2 depth, $3 type (d = dirs
# only, a = any), then find tests.
#
# find -L follows symlinks, so an area, a category or an ID that is a
# symlink to a folder is found, and so is everything inside it. Without
# -L, -type d does not match the symlink, and jd created a second
# folder beside it from the JDex. -maxdepth limits the descent, so a
# symlink loop cannot make find run for ever.
_jd_nav_find() {
  local tree=$1 depth=$2 type=$3
  shift 3
  if [ "$type" = d ]; then
    find -L "$tree" -mindepth "$depth" -maxdepth "$depth" -type d \( "$@" \) 2>/dev/null | sort
  else
    find -L "$tree" -mindepth "$depth" -maxdepth "$depth" \( "$@" \) 2>/dev/null | sort
  fi
}

# The character between a number and its title: '11.11 Title'. A system's
# "separator" in the config replaces it. A lookup matches this one only.
_JD_SEP=' '

# What follows the W number in the name of a work package's extension:
# 'W0011~11.14+ Title' or 'W0011~11.14) Title'. A find pattern.
_JD_WP_EXT='~[0-9][0-9].[0-9][0-9][+)]*'

# Find work package $4, and not its extensions. $1 tree, $2 depth and $3
# type, as _jd_nav_find, then more find tests.
_jd_nav_find_wp() {
  local tree=$1 depth=$2 type=$3 id=$4
  shift 4
  _jd_nav_find "$tree" "$depth" "$type" \
    \( -iname "$id" -o -iname "$id$_JD_SEP*" -o -iname "$id~*" -o -iname "$id.md" \) \
    ! -iname "$id$_JD_WP_EXT" "$@"
}

# Read the separator of system $1, the sys id or '#N', from config $2,
# into $_JD_SEP. The value becomes part of a find pattern and of a
# regular expression, so only these three are supported.
_jd_nav_sep_load() {
  local sel sep
  case $1 in
    '#'*) sel=".systems[${1#'#'}]" ;;
    *) sel='first(.systems[] | select(.sys == $s))' ;;
  esac
  sep=$(jq -r --arg s "$1" "$sel"' | .separator |
    if . == null then " "
    elif . == " " or . == "-" or . == "_" then .
    else "bad:" + tojson end' "$2" 2>/dev/null)
  case $sep in
    ' ' | - | _) _JD_SEP=$sep ;;
    *)
      _jd_nav_err "system '$1' has the separator ${sep#bad:} in $2 - it must be \" \", \"-\" or \"_\""
      return 1
      ;;
  esac
}

# What has the number $4. $1 tree, $2 depth and $3 type, as
# _jd_nav_find. For the checks that keep jd from using a number twice. A
# folder counts with any of the separators, and a file only with the
# system's own: '11.11-export.csv' is not an ID in a system that has a
# space. With type a, a broken symlink counts as a folder. An extension,
# '11.11+ Name' or 'W0011~11.14+ Name', does not count.
_jd_nav_taken() {
  local wp=$4
  case $4 in [Ww]*) wp="$4~*" ;; esac
  _jd_nav_find "$1" "$2" "$3" -iname "$4" -o -iname "$4$_JD_SEP*" \
    -o -iname "$wp" ! -iname "$4$_JD_WP_EXT" \
    -o \( \( -type d -o -type l \) -iname "${4}[ _-]*" \)
}

# Draw a sorted match list as a tree. Reads paths on stdin, one per
# line, relative to the tree. Each match is shown under the folder that
# contains it, and a folder is printed once however many matches it
# contains:
#
#   ├─ 21 Products & services
#   │  ├─ 21.42 CLI tools
#   │  └─ 21.43 Another one
#   └─ W0000-9999 Work packages
#      └─ W0213~31.13 A work package
#
# The area is dropped, because the ID number already indicates which
# area the ID is in. A path with no folder above the match, like an
# area, is printed on its own.
#
# It requires awk, which is POSIX and on every machine. Without awk the
# function prints the list plain, which is what the tool did before
# 2.1.0.
_jd_nav_tree() {
  if ! command -v awk >/dev/null 2>&1; then
    while IFS= read -r _jd_p; do printf '  %s\n' "$_jd_p"; done
    return 0
  fi
  awk '
    # Store the match and the folder that contains it. Nothing above
    # that.
    {
      m = split($0, p, "/")
      from = (m > 2) ? m - 1 : 1
      s = p[from]
      for (k = from + 1; k <= m; k++) s = s "/" p[k]
      line[NR] = s
    }
    END {
      for (i = 1; i <= NR; i++) {
        m = split(line[i], p, "/")
        for (d = 1; d <= m; d++) {
          pre = ""
          for (k = 1; k < d; k++) pre = pre p[k] "/"
          # A folder is printed once, however many matches it contains.
          if (seen[pre p[d]]++) continue

          # Last of its siblings? Then the branch ends, and the level
          # below it requires no upright bar. The list is sorted, so a
          # name that has changed never occurs again.
          last = 1
          for (j = i + 1; j <= NR; j++) {
            mj = split(line[j], q, "/")
            if (mj < d) continue
            qpre = ""
            for (k = 1; k < d; k++) qpre = qpre q[k] "/"
            if (qpre == pre && q[d] != p[d]) { last = 0; break }
          }
          lastat[d] = last

          bar = ""
          for (k = 1; k < d; k++) bar = bar (lastat[k] ? "   " : "│  ")
          printf "  %s%s %s\n", bar, (last ? "└─" : "├─"), p[d]
        }
      }
    }
  '
}

# Act on a match list: print the folder if one, print the list if
# several, error if none.
# $1 tree, $2 mode fs|jdex, $3 label for messages, $4 matches
_jd_nav_go() {
  local tree=$1 mode=$2 label=$3 m=$4 n p
  n=$(printf '%s' "$m" | grep -c '^')
  if [ "$n" -eq 0 ]; then
    _jd_nav_err "no match for $label"
  elif [ "$n" -eq 1 ]; then
    # A JDex entry is usually a note file: use the folder that contains
    # it.
    if [ "$mode" = jdex ] && [ ! -d "$m" ]; then
      m=$(dirname "$m")
    fi
    _jd_nav_arrive "$m"
  else
    {
      printf 'jd: %s matches for %s:\n' "$n" "$label"
      printf '%s\n' "$m" | while IFS= read -r p; do
        printf '%s\n' "${p#"$tree"/}"
      done | _jd_nav_tree
    } >&2
    return 1
  fi
}

# An ID is in the JDex but has no folder: create the folder from the JDex
# entry's name. $1 root, $2 unused, $3 ID. $_JD_JDEX_* are set. Prints
# the new path on stdout. Returns 1 if it does not apply, 2 if it
# applies but failed.
#
# A normal ID is created in its category, which the ID's own number
# names. A work package is always created in the W0000-9999 area. The
# work package's number does not indicate that area, so the area is
# found by the area's number, and only the start of that number is
# matched: a system that has renamed the rest of the folder still works.
_jd_nav_make_id() {
  local root=$1 id=$3 jm name num what cm dl
  case $_JD_JDEX_KIND in
    nested | flat) [ -d "$_JD_JDEX_PATH" ] || return 1 ;;
    bear) ;;
    *) return 1 ;;
  esac
  case $id in
    [Ww][0-9][0-9][0-9][0-9]) jm=$(_jd_jdex_find wp "$id" 2>/dev/null) ;;
    *) jm=$(_jd_jdex_find id "$id" 2>/dev/null) ;;
  esac
  [ "$(printf '%s' "$jm" | grep -c '^')" -eq 1 ] || return 1
  name=${jm##*"$(printf '\t')"}
  case $name in
    *.md) name=${name%.md} ;;
    *.txt) name=${name%.txt} ;;
  esac
  case $id in
    [Ww][0-9][0-9][0-9][0-9])
      cm=$(_jd_nav_find "$root" 1 d -iname 'W0000*')
      what='the W0000-9999 work package area'
      ;;
    *)
      num=${id%%.*}
      cm=$(_jd_nav_find "$root" 2 d -name "$num" -o -name "$num$_JD_SEP*")
      what="category $num"
      ;;
  esac
  if [ "$(printf '%s' "$cm" | grep -c '^')" -ne 1 ]; then
    _jd_nav_err "the JDex has $id but there is no folder for $what"
    return 2
  fi
  # A symlink whose target does not exist, such as a folder on a volume
  # that is not mounted, is not a directory, so the search did not find
  # it. Report it, and do not create a second folder beside it. With
  # -L, -type l matches only a broken symlink.
  dl=$(find -L "$cm" -mindepth 1 -maxdepth 1 -type l \
    \( -iname "$id" -o -iname "${id}[ _~-]*" \) ! -iname "$id$_JD_WP_EXT" 2>/dev/null | sort | head -n 1)
  if [ -n "$dl" ]; then
    _jd_nav_err "${dl##*/} is a symlink to $(readlink "$dl"), which does not exist"
    return 2
  fi
  # A folder with the number and some other separator is not a match for
  # the ID, but jd does not create a second folder beside it.
  dl=$(_jd_nav_taken "$cm" 1 d "$id" | head -n 1)
  if [ -n "$dl" ]; then
    _jd_nav_err "$id already has a folder, but its name does not have the separator '$_JD_SEP': $dl"
    return 2
  fi
  mkdir -- "$cm/$name" || return 2
  printf 'jd: created %s from the JDex\n' "$name" >&2
  printf '%s' "$cm/$name"
}

# The name in '14.32+ amazon ses' or '14.32+amazon ses': 'amazon ses'.
# $1 the first word, $2+ the rest.
_jd_nav_plus_name() {
  local name=${1#*+}
  shift
  if [ $# -gt 0 ]; then
    if [ -n "$name" ]; then name="$name $*"; else name="$*"; fi
  fi
  printf '%s' "$name"
}

# The folders for ID or work package $2 in tree $1.
_jd_nav_plus_id() {
  case $2 in
    [Ww]*) _jd_nav_find_wp "$1" 2 d "$2" ;;
    *) _jd_nav_find "$1" 3 d -name "$2" -o -name "$2$_JD_SEP*" ;;
  esac
}

# Print the folder '+ name' inside the folder for an ID or a work
# package. $1 tree, $2 the first word, '14.32+' or '14.32+discord', $3+
# the rest of the name. 'jd 14.32+ amazon ses' is '+ amazon ses'.
#
# The name must be exact, except for case. Returns 1, and prints
# nothing, if there is no name or if the ID or work package does not
# have exactly one folder. Returns 2 if that folder does not contain
# exactly one '+ name', and prints the error message that _jd_nav prints
# if the word search finds nothing too.
_jd_nav_plus() {
  local tree=$1 id name m
  id=${2%%+*}
  shift
  name=$(_jd_nav_plus_name "$@")
  [ -n "$name" ] || return 1
  m=$(_jd_nav_plus_id "$tree" "$id")
  [ -n "$m" ] && [ "$(printf '%s' "$m" | grep -c '^')" -eq 1 ] || return 1
  m=$(_jd_nav_find "$m" 1 d -iname "+ $name")
  if [ -z "$m" ] || [ "$(printf '%s' "$m" | grep -c '^')" -ne 1 ]; then
    printf "%s contains no folder '+ %s'" "$id" "$name"
    return 2
  fi
  printf '%s' "$m"
}

# The JDex has the entry '14.32+ ntfy' but the ID's folder contains no
# '+ ntfy': create that folder, named from the JDex entry. If the ID has
# no folder, create it from the JDex first, as 'jd 14.32' does. $1 root,
# $2 the first word, $3+ the rest of the name, as _jd_nav_plus.
# $_JD_JDEX_* are set. Prints the new path on stdout. Returns 1 if it
# does not apply, 2 if it applies but failed.
_jd_nav_make_plus() {
  local root=$1 id name jm m
  id=${2%%+*}
  shift
  name=$(_jd_nav_plus_name "$@")
  [ -n "$name" ] || return 1
  case $_JD_JDEX_KIND in
    nested | flat) [ -d "$_JD_JDEX_PATH" ] || return 1 ;;
    bear) ;;
    *) return 1 ;;
  esac
  jm=$(_jd_jdex_find plus "$id+ $name" 2>/dev/null)
  [ "$(printf '%s' "$jm" | grep -c '^')" -eq 1 ] || return 1
  name=${jm##*"$(printf '\t')"}
  name="+ ${name#*+ }"
  name=${name%.md}
  m=$(_jd_nav_plus_id "$root" "$id")
  if [ -z "$m" ]; then
    m=$(_jd_nav_make_id "$root" "" "$id")
    case $? in
      1) return 1 ;;
      2) return 2 ;;
    esac
  fi
  [ "$(printf '%s' "$m" | grep -c '^')" -eq 1 ] || return 1
  mkdir -- "$m/$name" || return 2
  printf 'jd: created %s in %s from the JDex\n' "$name" "${m##*/}" >&2
  printf '%s' "$m/$name"
}

# Word search for IDs inside one area or category. $1 tree, $2 mode,
# $3 type, $4 container matches, $5 ID depth in container, $6 label, $7+ words
_jd_nav_search_in() {
  local tree=$1 mode=$2 type=$3 container=$4 depth=$5 label=$6 t m
  shift 6
  if [ "$(printf '%s' "$container" | grep -c '^')" -ne 1 ]; then
    _jd_nav_go "$tree" "$mode" "$label" "$container"
    return
  fi
  local -a tests
  tests=(-name '[0-9][0-9].[0-9][0-9]*')
  for t in "$@"; do tests=("${tests[@]}" -iname "*$t*"); done
  m=$(_jd_nav_find "$container" "$depth" "$type" "${tests[@]}")
  _jd_nav_go "$tree" "$mode" "'$*' in $label" "$m"
}

_jd_nav() {
  local sys=$1 cfg root jdex tree mode type a c id m wm t plus isplus
  shift
  # 'jdex' as the first word is the JDex, whether the user typed it or
  # the jdex command passed it. It is read here so that 'jdex version'
  # and 'jdex --help' print the same as the jd forms.
  mode=fs
  if [ "${1-}" = jdex ]; then
    mode=jdex
    shift
  fi
  _jd_nav_is_version "${1-}" && return 0
  # Help requires no config and no system. Someone with neither is
  # exactly the person reading it.
  case ${1-} in
    -h|--help|help) _jd_nav_usage; return 0 ;;
  esac
  # 'agent-setup' reads no config either. It is how you get one, so it
  # must work for the person who has none.
  if [ "${1-}" = agent-setup ]; then
    shift
    if command -v _jd_setup >/dev/null 2>&1; then
      _jd_setup "$@"
      return
    fi
    _jd_nav_err "lib/setup.sh is not loaded - run bin/jd, not lib/nav.sh"
    return 1
  fi
  # 'paths' reads no config either. It prints where the config is, so it
  # must work for the person who has none.
  if [ "${1-}" = paths ]; then
    shift
    _jd_paths "$@"
    return
  fi
  # 'login' reads no config either. It writes the API key beside the
  # config, whether or not the config exists.
  if [ "${1-}" = login ]; then
    shift
    if command -v _jd_login >/dev/null 2>&1; then
      _jd_login "$@"
      return
    fi
    _jd_nav_err "lib/upgrade.sh is not loaded - run bin/jd, not lib/nav.sh"
    return 1
  fi
  # 'update' reads no config either. It updates jd, which a person with
  # a broken config may need.
  if [ "${1-}" = update ]; then
    shift
    if command -v _jd_update >/dev/null 2>&1; then
      _jd_update "$@"
      return
    fi
    _jd_nav_err "lib/update.sh is not loaded - run bin/jd, not lib/nav.sh"
    return 1
  fi
  # Everything from here reads the config. If the config is still in
  # ~/.jd, the old place, this prints a message, once, in one line. A
  # version 1 config is changed to version 2.
  _jd_paths_note config
  _jd_config_ready || return 1
  # 'beta' reads and writes one flag in the config, and no system, so it
  # is handled before the system is looked up. 'jd beta off' works when
  # the root folder is not mounted.
  if [ "${1-}" = beta ]; then
    shift
    if command -v _jd_beta >/dev/null 2>&1; then
      _jd_beta "$@"
      return
    fi
    _jd_nav_err "lib/beta.sh is not loaded - run bin/jd, not lib/nav.sh"
    return 1
  fi
  cfg=$(_jd_paths_config)
  command -v jq >/dev/null 2>&1 || { _jd_nav_err "jq is not installed"; return 1; }
  [ -f "$cfg" ] || { _jd_nav_err "$(_jd_nav_no_config_msg "$cfg")"; return 1; }
  # No system named means the default one. It is resolved here, at call
  # time, so that jd reads the current $JD_CONFIG, and the current
  # contents of the config, not those from when the shell started.
  if [ -z "$sys" ]; then
    sys=$(_jd_nav_default_sys) || { _jd_nav_err "no systems in $cfg"; return 1; }
  fi
  case $sys in
    '#'*)
      root=$(jq -r --argjson i "${sys#'#'}" '.systems[$i].root // empty' "$cfg" 2>/dev/null)
      ;;
    *)
      root=$(jq -r --arg s "$sys" 'first(.systems[] | select(.sys == $s)) | .root // empty' "$cfg" 2>/dev/null)
      ;;
  esac
  [ -n "$root" ] || { _jd_nav_err "system '$sys' is not in $cfg"; return 1; }
  _jd_nav_sep_load "$sys" "$cfg" || return 1
  _jd_jdex_load "$sys"
  jdex=$_JD_JDEX_PATH

  tree=$root
  if [ "$mode" = jdex ]; then
    case $_JD_JDEX_KIND in
      none) _jd_nav_err "no jdex for $sys in $cfg"; return 1 ;;
      unsupported) _jd_nav_err "jd cannot read a JDex in the app '$_JD_JDEX_APP'"; return 1 ;;
      bear) tree='' ;;
      *) tree=$jdex ;;
    esac
  fi
  if [ -n "$tree" ] && [ ! -d "$tree" ]; then
    _jd_nav_err "folder does not exist: $tree"
    return 1
  fi

  if [ $# -eq 0 ]; then
    if [ "$mode" = jdex ] && [ "$_JD_JDEX_KIND" = bear ]; then
      _jd_bear_load || return 1
      _jd_bear_open_app
      return
    fi
    _jd_nav_arrive "$tree"
    return
  fi
  case $1 in
    new)
      shift
      if command -v _jd_new >/dev/null 2>&1; then
        _jd_new "$sys" "$@"
        return
      fi
      _jd_nav_err "lib/new.sh is not loaded - run bin/jd, not lib/nav.sh"
      return 1
      ;;
    upgrade)
      if [ "$mode" = jdex ]; then
        _jd_nav_err "'jd upgrade' reads the system and its JDex: run it without 'jdex'"
        return 1
      fi
      if ! command -v _jd_upgrade >/dev/null 2>&1; then
        _jd_nav_err "lib/upgrade.sh is not loaded - run bin/jd, not lib/nav.sh"
        return 1
      fi
      shift
      _jd_upgrade "$sys" "$root" "$jdex" "$@"
      return
      ;;
    move | undo)
      # Both act on the filesystem. The JDex is an index, and a note is
      # not moved by this.
      if [ "$mode" = jdex ]; then
        _jd_nav_err "'jd $1' works in the filesystem, not the JDex"
        return 1
      fi
      if ! command -v "_jd_$1" >/dev/null 2>&1; then
        _jd_nav_err "lib/move.sh is not loaded - run bin/jd, not lib/nav.sh"
        return 1
      fi
      t=$1
      shift
      "_jd_$t" "$sys" "$root" "$jdex" "$@"
      return
      ;;
  esac

  if [ "$mode" = jdex ]; then
    _jd_nav_jdex "$@"
    return
  fi
  type=d

  # '14.32+ discord' or '14.32+discord': the folder '+ discord' inside
  # the folder for 14.32, if there is one. If there is not, the words
  # are a word search, which finds an extend-the-end such as
  # '14.32+ Discord' beside the ID. If the word search finds nothing
  # too, and the JDex has the entry '14.32+ Discord', jd creates the
  # folder '+ Discord'. Otherwise the error names the folder that 14.32
  # does not contain.
  plus=''
  isplus=''
  case $1 in
    [0-9][0-9].[0-9][0-9]+* | [Ww][0-9][0-9][0-9][0-9]+*)
      isplus=y
      m=$(_jd_nav_plus "$tree" "$@")
      case $? in
        0) _jd_nav_arrive "$m"; return ;;
        2) plus=$m ;;
      esac
      ;;
  esac

  # 'NN.NN', or 'NN.NN' and the separator, only: '11.11+ Extension' must
  # not match '11.11'.
  case $1 in
    [0-9][0-9]-[0-9][0-9])
      a=$1
      shift
      m=$(_jd_nav_find "$tree" 1 d -name "$a" -o -name "$a$_JD_SEP*")
      if [ $# -eq 0 ]; then
        _jd_nav_go "$tree" "$mode" "area $a" "$m"
      else
        _jd_nav_search_in "$tree" "$mode" "$type" "$m" 2 "area $a" "$@"
      fi
      ;;
    [0-9][0-9]|[0-9][0-9].)
      c=${1%.}
      shift
      m=$(_jd_nav_find "$tree" 2 d -name "$c" -o -name "$c$_JD_SEP*")
      if [ $# -eq 0 ]; then
        _jd_nav_go "$tree" "$mode" "category $c" "$m"
      else
        _jd_nav_search_in "$tree" "$mode" "$type" "$m" 1 "category $c" "$@"
      fi
      ;;
    [0-9][0-9].[0-9][0-9])
      id=$1
      shift
      [ $# -eq 0 ] || { _jd_nav_err "unexpected words after '$id'"; return 1; }
      # Depth 3 = area/category/ID. Deeper folders named '11.11' cannot match.
      m=$(_jd_nav_find "$tree" 3 "$type" -name "$id" -o -name "$id$_JD_SEP*" -o -name "$id.md")
      if [ -z "$m" ]; then
        m=$(_jd_nav_make_id "$root" "$jdex" "$id")
        case $? in 2) return 1 ;; esac
      fi
      _jd_nav_go "$tree" "$mode" "$id" "$m"
      ;;
    [Ww][0-9][0-9][0-9][0-9])
      id=$1
      shift
      [ $# -eq 0 ] || { _jd_nav_err "unexpected words after '$id'"; return 1; }
      m=$(_jd_nav_find_wp "$tree" 2 "$type" "$id")
      if [ -z "$m" ]; then
        m=$(_jd_nav_make_id "$root" "$jdex" "$id")
        case $? in 2) return 1 ;; esac
      fi
      _jd_nav_go "$tree" "$mode" "$id" "$m"
      ;;
    *)
      # Word search across the whole system: IDs, then work packages.
      local -a tests
      tests=(-name '[0-9][0-9].[0-9][0-9]*')
      for t in "$@"; do tests=("${tests[@]}" -iname "*$t*"); done
      m=$(_jd_nav_find "$tree" 3 "$type" "${tests[@]}")
      tests=(-iname "w[0-9][0-9][0-9][0-9][$_JD_SEP~]*")
      for t in "$@"; do tests=("${tests[@]}" -iname "*$t*"); done
      wm=$(_jd_nav_find "$tree" 2 "$type" "${tests[@]}")
      if [ -n "$wm" ]; then
        if [ -n "$m" ]; then
          m="$m
$wm"
        else
          m=$wm
        fi
      fi
      if [ -z "$m" ] && [ -n "$isplus" ]; then
        m=$(_jd_nav_make_plus "$root" "$@")
        case $? in
          0) _jd_nav_arrive "$m"; return ;;
          2) return 1 ;;
        esac
        if [ -n "$plus" ]; then
          _jd_nav_err "$plus"
          return 1
        fi
      fi
      _jd_nav_go "$tree" "$mode" "'$*'" "$m"
      ;;
  esac
}
