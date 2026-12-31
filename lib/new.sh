# SPDX-License-Identifier: MIT
# new.sh - create a new ID or work package
# Part of the Johnny.Decimal command line. Sourced by bin/jd, which sets
# $_JD_CLI_VERSION, $_JD_CLI_HELP_URL and $_JD_CLI_DIR.
#
# It defines _jd_new, which nav.sh calls for 'jd new'. The word after
# 'new' is the noun. It names what to create, and it is never left out:
#
#   jd new id 21 A title       the next free ID in category 21
#   jd new id 21.34 A title    exactly ID 21.34
#   jd new id 21.34+ Name      the extension '21.34+ Name' of ID 21.34
#   jd new wp 21.34 A title    a work package for ID 21.34
#
# An ID is a JDex note and a folder. A work package is those two, a W
# number, and a project in a task app, with links from each to the
# others.
#
# Templates are in the filesystem, and are found by number. No config
# names them.
#
#   ID template.md                  21.03, then 20.03, then 00.03
#   Work package template.md        W0003
#   the folders in W0003            copied into the new folder
#   Work package template.<adapter>.json
#                                   W0003. The task app's project
#
# With no template note, the note is blank, and jd prints a message.
# With no folder in W0003, the new folder is empty. With no task app
# template, the adapter copies jd's own into W0003, from the templates
# folder of this repo. With no W0003 at all, jd creates it, and copies
# its own template note into it.
#
# In a system with no work package area, jd creates one. Refer to the
# comments above _jd_new_wp_make.
#
# The task app and the note app are adapters, in lib/adapters. The core
# never names an app. Refer to lib/adapters/README.md.
#
# --json, with --dry-run, is the machine interface, for an agent that
# runs this command. Refer to the comments above _jd_new_emit_ok for
# the shape.
#
# Requires jq. Runs in bash 3.2+ and zsh.

# The fixed names of the templates.
_JD_NEW_ID_TPL='ID template.md'
_JD_NEW_WP_TPL='Work package template'

_jd_new_usage() {
  cat <<'EOF'
usage: <system> new <noun> ...

  jd new id 21 A title          create the next free ID in category 21
  jd new id 21.34 A title       create ID 21.34
  jd new id 21.34+ Name         create the extension '21.34+ Name'
  jd new wp 21.34 A title       create a work package for ID 21.34

Run 'jd new id --help' or 'jd new wp --help' for more.
EOF
}

_jd_new_usage_id() {
  cat <<'EOF'
usage: <system> new id <category or ID> <title>

  jd new id 21 A title          the next free ID in category 21
  jd new id 21.34 A title       exactly ID 21.34, if it is not used
  jd new id 21.34+ Name         the extension '21.34+ Name' of ID 21.34

It creates:

  - the JDex note, from the ID template
  - the folder

The next free ID is one more than the highest ID in the category in
the JDex. It counts the entries directly in the category, and directly
in its archive, the .09 ID. A folder with no JDex entry is not an ID, so
it is not counted. The ID is never lower than .11. A gap is not filled.

A JDex can be flat: it has no area folders, and the notes are in its
root. Then it counts the notes in the root that start with the
category's number, and jd writes the new note to the root. In Bear, it
counts the notes with the category's tag, and jd writes the new note
with that tag.

If the filesystem already has a folder with the new ID's number, jd
exits with an error, names the folder, and creates nothing.

For an extension, the note is '21.34+ Name', and the folder is '+ Name'
in the folder for 21.34. '21.34+Name' also works. 21.34 must be in the
JDex. If 21.34 has no folder, jd creates it from the JDex. The name
cannot contain '+'. In the template, {{ID}} is '21.34+'.

The ID template is the first 'ID template.md' that jd finds in the
filesystem, in the templates ID of the category, then of the area, then
of the system. For category 21: 21.03, 20.03, 00.03. With no template,
the note is blank, and jd prints a message.

The title requires no quotes. It is every word after the category or
ID, up to the first word that starts with '--'. A '-' anywhere else is
part of the title. You can put flags before the noun, after it, or
after the title.

      --dry-run       print what it would create, and create nothing
      --no-folder     create the note, and no folder. 'jd 21.34' or
                       'jd 21.34+ name' creates the folder later
      --json          print one JSON object on stdout instead of the
                       usual lines. { "ok": true, ... } or, on error,
                       { "ok": false, "code": "...", ... }

The template can contain {{ID}}, {{TITLE}} and {{NAME}}, which is the
ID and the title together.

A template note can contain a token, such as '{{?SCOPE}}' or
'{{?DELIVERABLE What we hand over}}'. Its flag is its name in lower
case, with '-' for '_': --scope, --deliverable. Give a value after the
title:

  jd new wp 21.41 A title --scope "What we do" --deliverable=Video

A token with no value becomes its brief, 'What we hand over', or
nothing. jd prints the name of each flag you did not set: in 'toFill'
with --json, or on stderr otherwise. Anything else in double braces
that jd does not recognize is left out of the note, and jd prints a
warning. The note never contains '{{'.
EOF
}

_jd_new_usage_wp() {
  cat <<'EOF'
usage: <system> new wp <ID> <title>

  jd new wp 21.41 Video about work packages

In this order, it:

  - assigns the next free W number, from the JDex and the filesystem
  - creates the project in your task app, from the template project
  - creates the JDex note, from the template note
  - creates the folder, from the template folders

The next free W number is one more than the highest in the JDex, and
never lower than W0011. W0000 to W0010 are reserved.

The templates are in the W0003 folder in the filesystem:

  Work package template.md        the note. None: the note is blank.
                                   No W0003: jd creates W0003, and
                                   copies its own note into it
  the folders in W0003            copied into the new folder. None:
                                   the folder is empty. If W0003 has
                                   a folder 'Work package template',
                                   jd copies its contents, and no
                                   other folder
  Work package template.things.json
                                   the task app's project, for the
                                   things adapter. None: jd copies
                                   its own into W0003

If the system has no 'W0000-9999' folder, jd creates it, with a W0003
folder and a W0009 folder in it. If the JDex has no 'W0000-9999'
folder, jd creates it. In a flat JDex, jd writes the note to the root.
In Bear, the note has the tag '#W0000-9999 Work packages#', or the tag
the work package area already has.

A line of a template that contains {{NOTES_URL}} or {{TASKS_URL}} is
left out when there is no such link: no adapter is set, or --no-tasks.
A line with nothing left indented under it, such as '- Related:', is
left out too.

{{PARENT_LINK}} is the note app's link to the ID's own JDex note, for
example [[21.41 Videos]]. A line that contains it is left out when the
JDex has no app. It is also left out when the JDex has no one note for
the ID, and jd prints a warning.

The title requires no quotes. It is every word after the ID, up to the
first word that starts with '--'. A '-' anywhere else is part of the
title. You can put flags before the noun, after it, or after the title.

      --dry-run       print what it would create, and create nothing
      --no-tasks      skip the task app
      --refresh       read the template project out of the task app
                      and write it to the template file. jd also does
                      this before it creates each work package
      --json          print one JSON object on stdout instead of the
                       usual lines. { "ok": true, ... } or, on error,
                       { "ok": false, "code": "...", ... }

The note app is the system's "jdex" app, and the task app is
"workPackages.tasks.app" in the config.

A template note can contain a token, such as '{{?SCOPE}}' or
'{{?DELIVERABLE What we hand over}}'. Its flag is its name in lower
case, with '-' for '_': --scope, --deliverable. Give a value after the
title:

  jd new wp 21.41 A title --scope "What we do" --deliverable=Video

A token with no value becomes its brief, 'What we hand over', or
nothing. jd prints the name of each flag you did not set: in 'toFill'
with --json, or on stderr otherwise. Anything else in double braces
that jd does not recognize is left out of the note, and jd prints a
warning. The note never contains '{{'.
EOF
}

# ------------------------------------------------------------ small parts

# URL-encode $1.
_jd_new_uri() { jq -rn --arg s "$1" '$s | @uri'; }

# Escape $1 for the inside of a JSON string, with no quotes around it.
_jd_new_jstr() { jq -rn --arg s "$1" '$s | @json | .[1:-1]'; }

# One value out of the system's config entry. $1 jq expression.
_jd_new_cfg() {
  jq -r --arg s "$_JD_NEW_SYS" "($_JD_NEW_SEL) | ($1) // \"\"" \
    "$_JD_NEW_CFG" 2>/dev/null
}

# Load an adapter. $1 kind: tasks or notes. $2 name.
#
# The name is from the config, and it is part of a path that this
# function sources. A name with any character outside a-z, 0-9, '_' and
# '-' is refused, so that a value such as '../../x' cannot source a file
# outside lib/adapters.
_jd_new_adapter() {
  local f
  f="$_JD_CLI_DIR/lib/adapters/$1/$2.sh"
  case $2 in
    '' | *[!a-z0-9_-]*) f='' ;;
  esac
  [ -n "$f" ] && [ -f "$f" ] || {
    _jd_new_fail no_adapter "$f" "no $1 adapter named '$2' - see $_JD_CLI_DIR/lib/adapters"
    return 1
  }
  . "$f"
}

# Print what happened, on stderr, so that stdout is only the new path.
_jd_new_say() { printf '     %s\n' "$*" >&2; }

# Record an error's code and path for --json, then print it the normal
# way. $1 code, $2 path this error is about (may be empty), $3+ the
# message. Always returns 1, the same as _jd_nav_err, so a caller still
# requires its own 'return 1' to leave the function it is in.
_jd_new_fail() {
  _JD_NEW_CODE=$1
  _JD_NEW_PATH=$2
  shift 2
  _JD_NEW_MSG=$*
  _jd_nav_err "$@"
}

# Add a warning code for --json. jd does not exit on a warning: 'ok'
# stays true. Each code is listed once. $1 code.
_jd_new_warn() {
  _JD_NEW_WARNINGS_JSON=$(printf '%s' "$_JD_NEW_WARNINGS_JSON" |
    jq -c --arg c "$1" 'if index($c) then . else . + [$c] end')
}

# The one templates folder in a list of matches, or nothing, in
# $_JD_NEW_ONE. More than one is an error. It sets a variable and does
# not print, so that a caller need not run it in a subshell, where the
# error code would be lost. $1 matches, $2 their number, for the message.
_jd_new_one() {
  _JD_NEW_ONE=''
  if [ "$(printf '%s' "$1" | grep -c '^')" -gt 1 ]; then
    _jd_new_fail template_ambiguous "$(printf '%s' "$1" | head -1)" \
      "there is more than one $2 folder, so jd cannot determine which one contains the templates"
    return 1
  fi
  _JD_NEW_ONE=$1
}

# The jq that reads a template note. One regular expression finds every
# '{{...}}' in it, and sorts each into one of three kinds:
#
#   {{ID}}                  a placeholder that jd supports. $fixed
#                           stores its value
#   {{?SCOPE}}              a token. Its value comes from a flag, --scope,
#   {{?SCOPE What we do}}   or else it is the brief, or else ''
#   {{anything else}}       unknown. It is left out of the note
#
# A token name is [A-Z][A-Z0-9_]*. Its flag is the name in lower case,
# with '-' for '_': {{?DELIVERABLE_DATE}} is --deliverable-date.
#
# The note is filled in one pass, so a value is written exactly as it
# was given, even one that contains '{{'.
#
# 'links' runs before 'fill'. It leaves out each line that contains
# {{NOTES_URL}}, {{TASKS_URL}} or {{PARENT_LINK}} when that link is
# empty, so that no note contains '[Things]()', a link to nothing. Then
# it leaves out each line that had lines indented under it, all of them
# left out, so that no note contains '- Related:' with nothing under it.
# It reads from the last line up, so a heading over a heading that is
# left out is left out too. The indented lines under a line end at the
# first line that is indented no further than it. A blank line is not
# indented, so it ends them.
_JD_NEW_JQ='
def re: "\\{\\{(?<q>\\?)?(?<n>[^} \\n]*)(?: (?<b>[^}\\n]*))?\\}\\}";
def caps: .captures | map({(.name): .string}) | add;
def tok: .q == "?" and ((.n // "") | test("^[A-Z][A-Z0-9_]*$"));
def fix: .q == null and ((.n // "") as $n | $fixed | has($n));
def flag: "--" + (ascii_downcase | gsub("_"; "-"));
def tokens: reduce (match(re; "g") | caps | select(tok)) as $c ([];
  if any(.[]; .token == $c.n) then .
  else . + [{token: $c.n, brief: ($c.b // ""), flag: ($c.n | flag)}] end);
def unknown: [match(re; "g") | .string as $s | caps | select((tok or fix) | not) | $s] | unique;
def nolink: (contains("{{NOTES_URL}}") and $fixed.NOTES_URL == "")
  or (contains("{{TASKS_URL}}") and $fixed.TASKS_URL == "")
  or (contains("{{PARENT_LINK}}") and $fixed.PARENT_LINK == "");
def indent: match("^[ \t]*").length;
def links: split("\n") as $l | ($l | length) as $n
  | reduce range($n - 1; -1; -1) as $i ($l | map(nolink);
      if .[$i] then .
      else ($l[$i] | indent) as $d
        | (first(range($i + 1; $n) | select(($l[.] | indent) <= $d)) // $n) as $e
        | if $e > $i + 1 and all(.[$i + 1:$e][]; .) then .[$i] = true else . end
      end)
  | [range($n) as $i | select(.[$i] | not) | $l[$i]] | join("\n");
def fill: gsub(re; if tok then (.n as $n | $vals[$n]) // .b // ""
                   elif fix then (.n as $n | $fixed[$n]) else "" end);
'

# The placeholders that jd supports, with no values, for when only the
# names matter.
_JD_NEW_FIXED_NAMES='{"W":"","w":"","ID":"","TITLE":"","NAME":"","NOTES_URL":"","TASKS_URL":"","PARENT_LINK":""}'

# Fill the task app's template with the values. $1 the text. $2 'json'
# to escape them for the inside of a JSON file. With anything else, they
# are not escaped. A note is filled by _jd_new_render, not this.
#
#   {{W}}          W0216            {{ID}}         21.41
#   {{w}}          w0216            {{TITLE}}      Video about ...
#   {{NAME}}       W0216~21.41 Video about ..., or 21.41 Video about ...
#   {{NOTES_URL}}  the note app's link to this work package
#   {{TASKS_URL}}  the task app's link to it, empty until it exists
#   {{PARENT_LINK}}  the note app's link to the ID's JDex note
#
# An ID has no W number and no links, so those are empty for an ID.
_jd_new_fill() {
  local t=$1 mode=${2-plain} up lo id ti nm nu tu pl
  up=$_JD_NEW_NUM
  lo=$(printf '%s' "$up" | tr 'A-Z' 'a-z')
  id=$_JD_NEW_ID
  ti=$_JD_NEW_TITLE
  nm=$_JD_NEW_NAME
  nu=$_JD_NEW_NOTES_URL
  tu=$_JD_NEW_TASKS_URL
  pl=$_JD_NEW_PARENT_LINK
  if [ "$mode" = json ]; then
    up=$(_jd_new_jstr "$up")
    lo=$(_jd_new_jstr "$lo")
    id=$(_jd_new_jstr "$id")
    ti=$(_jd_new_jstr "$ti")
    nm=$(_jd_new_jstr "$nm")
    nu=$(_jd_new_jstr "$nu")
    tu=$(_jd_new_jstr "$tu")
    pl=$(_jd_new_jstr "$pl")
  fi
  # Each replacement is in double quotes. In bash 5.2 and later, an
  # unquoted & in the replacement is replaced with the matched text, and
  # an unquoted \ escapes the next character, so \\ becomes \. A link
  # contains &, and a JSON string can contain \\. Quoted, every bash and
  # zsh insert the value as it is.
  t=${t//"{{NAME}}"/"$nm"}
  t=${t//"{{TITLE}}"/"$ti"}
  t=${t//"{{NOTES_URL}}"/"$nu"}
  t=${t//"{{TASKS_URL}}"/"$tu"}
  t=${t//"{{PARENT_LINK}}"/"$pl"}
  t=${t//"{{ID}}"/"$id"}
  t=${t//"{{W}}"/"$up"}
  t=${t//"{{w}}"/"$lo"}
  printf '%s' "$t"
}

# A flag that every 'jd new' command supports. Returns 1 if $1 is not
# one.
_jd_new_flag() {
  case $1 in
    --help) _JD_NEW_HELP=1 ;;
    --dry-run) _JD_NEW_DRY=1 ;;
    --no-tasks) _JD_NEW_USE_TASKS=0 ;;
    --no-folder) _JD_NEW_USE_FOLDER=0 ;;
    --refresh) _JD_NEW_REFRESH=1 ;;
    --json) _JD_NEW_JSON=1 ;;
    *) return 1 ;;
  esac
}

# The words after the ID. The title is every word up to the first flag,
# a word that starts with '--' and a letter. Any other word stays in the
# title, so 'SBS video - 14.20' and 'Cut costs -20%' are titles. After a
# flag there is no more title. $@ the words.
#
# A flag that jd does not recognize is a token flag, '--scope value' or
# '--scope=value'. It is stored in $_JD_NEW_VALUES_JSON, by token name,
# and checked against the template once the template is read.
_jd_new_rest() {
  local words='' name val
  while [ $# -gt 0 ]; do
    case $1 in
      --[a-z]*) break ;;
    esac
    words="$words${words:+ }$1"
    shift
  done
  _JD_NEW_TITLE=$words
  while [ $# -gt 0 ]; do
    _jd_new_flag "$1" && { shift; continue; }
    case $1 in
      --[a-z]*=*) name=${1%%=*}; val=${1#*=} ;;
      --[a-z]*)
        name=$1
        [ $# -gt 1 ] || {
          _jd_new_fail no_value '' "'$name' requires a value: $name \"...\""
          return 1
        }
        val=$2
        shift
        ;;
      -*) _jd_new_fail unknown_option '' "unknown option '$1'"; return 1 ;;
      *)
        _jd_new_fail unexpected_word '' "'$1' is after a flag - the title must be before the flags"
        return 1
        ;;
    esac
    case ${name#--} in
      *[!a-z0-9-]*) _jd_new_fail unknown_option '' "unknown option '$name'"; return 1 ;;
    esac
    _JD_NEW_VALUES_JSON=$(printf '%s' "$_JD_NEW_VALUES_JSON" | jq -c \
      --arg k "$(printf '%s' "${name#--}" | tr 'a-z-' 'A-Z_')" --arg v "$val" \
      '. + {($k): $v}')
    shift
  done
}

# Check the title. $_JD_NEW_TITLE, set by _jd_new_rest.
_jd_new_title() {
  case $_JD_NEW_TITLE in
    '') _jd_new_fail no_title '' "the new $_JD_NEW_NOUN_NAME requires a title"; return 1 ;;
    */*) _jd_new_fail title_has_slash '' "a title cannot contain '/'"; return 1 ;;
  esac
}

# Read the template note, or none. Sets $_JD_NEW_TEXT and the toFill
# list, checks the token flags, and prints a warning about unknown
# placeholders.
# $1 the template file, or empty.
_jd_new_read_template() {
  local tokens given bad unknown
  _JD_NEW_TEXT=''
  [ -n "$1" ] && _JD_NEW_TEXT=$(cat "$1")
  tokens=$(jq -cn --arg t "$_JD_NEW_TEXT" --argjson fixed "$_JD_NEW_FIXED_NAMES" --argjson vals '{}' \
    "$_JD_NEW_JQ"' $t | tokens')

  # A token flag the template has no token for is an error. Print the
  # flags that the template does have.
  bad=$(jq -rn --argjson tokens "$tokens" --argjson vals "$_JD_NEW_VALUES_JSON" \
    '$vals | keys - ($tokens | map(.token)) | first // empty')
  if [ -n "$bad" ]; then
    given="--$(printf '%s' "$bad" | tr 'A-Z_' 'a-z-')"
    if [ "$tokens" = '[]' ]; then
      _jd_new_fail unknown_option '' "unknown option '$given' - the template has no tokens"
    else
      _jd_new_fail unknown_option '' "unknown option '$given' - the template's tokens are $(
        printf '%s' "$tokens" | jq -r 'map(.flag) | join(", ")')"
    fi
    return 1
  fi

  # toFill is every token that received no value. The note has its
  # brief.
  _JD_NEW_TOFILL_JSON=$(jq -cn --argjson tokens "$tokens" --argjson vals "$_JD_NEW_VALUES_JSON" \
    '$tokens | map(select(.token as $t | $vals | has($t) | not))')
  _JD_NEW_TOFILL_NAMES=$(printf '%s' "$_JD_NEW_TOFILL_JSON" | jq -r 'map(.flag) | join(", ")')

  unknown=$(jq -rn --arg t "$_JD_NEW_TEXT" --argjson fixed "$_JD_NEW_FIXED_NAMES" --argjson vals '{}' \
    "$_JD_NEW_JQ"' $t | unknown | join(", ")')
  if [ -n "$unknown" ]; then
    _jd_nav_err "the template has $unknown, which jd does not recognize, so the note does not contain it"
    _jd_new_warn unknown_placeholder
  fi
  return 0
}

# The note, filled in: the placeholders, the tokens, and nothing left in
# double braces. Reads $_JD_NEW_TEXT and the values in $_JD_NEW_*.
_jd_new_render() {
  local lo
  lo=$(printf '%s' "$_JD_NEW_NUM" | tr 'A-Z' 'a-z')
  jq -jn --arg t "$_JD_NEW_TEXT" --argjson vals "$_JD_NEW_VALUES_JSON" \
    --argjson fixed "$(jq -cn \
      --arg W "$_JD_NEW_NUM" --arg w "$lo" --arg ID "$_JD_NEW_ID" \
      --arg TITLE "$_JD_NEW_TITLE" --arg NAME "$_JD_NEW_NAME" \
      --arg NOTES_URL "$_JD_NEW_NOTES_URL" --arg TASKS_URL "$_JD_NEW_TASKS_URL" \
      --arg PARENT_LINK "$_JD_NEW_PARENT_LINK" '$ARGS.named')" \
    "$_JD_NEW_JQ"' $t | links | fill'
}

# The task app's template, with each line that contains an empty link
# left out of every string in it, the same as 'links' does for a note.
# $1 the template, which is JSON. Prints JSON, with the placeholders
# still in it. An adapter calls this before _jd_new_fill.
_jd_new_links_json() {
  printf '%s' "$1" | jq \
    --argjson fixed "$(jq -cn --arg NOTES_URL "$_JD_NEW_NOTES_URL" \
      --arg TASKS_URL "$_JD_NEW_TASKS_URL" \
      --arg PARENT_LINK "$_JD_NEW_PARENT_LINK" '$ARGS.named')" \
    --argjson vals '{}' \
    "$_JD_NEW_JQ"' walk(if type == "string" then links else . end)'
}

# Print that no template was found, and that the note will be blank.
# $1 what was searched for, for the message.
_jd_new_no_template() {
  _jd_nav_err "no $1 template, so the JDex note is blank"
  _jd_new_warn no_template
}

# Write the note, from $_JD_NEW_TEXT. $1 the note path. With a blank
# template, the file is empty.
_jd_new_write_note() {
  _jd_new_render >"$1" || {
    _jd_new_fail write_failed "$1" "could not write $1"
    return 1
  }
  [ -n "$_JD_NEW_TEXT" ] && printf '\n' >>"$1"
  _jd_new_say "note    $1"
  [ -n "$_JD_NEW_TOFILL_NAMES" ] && _jd_new_say "not set $_JD_NEW_TOFILL_NAMES, so the note has the brief"
  return 0
}

# --------------------------------------------------------------- --json

# The success object. $1 'true' or 'false' for dryRun, $2 note path,
# $3 folder path. Reads the rest from $_JD_NEW_*, set by the caller.
#
#   noun      "id" or "wp"
#   num       the W number. Empty for an ID
#   id        the ID
#   name      the name of the note and the folder
#   folder    the folder. Empty with --no-folder
#   template  the template note used. Empty when there was none
#   parentLink  the note app's link to the ID's JDex note. Empty for an
#             ID, with no notes adapter, or when the JDex has no one
#             note for the ID
#   toFill    the {{?TOKEN}} tokens that received no value, each with
#             its brief and its flag. The note has the brief in its
#             place
#   warnings  codes for problems after which the command continued
_jd_new_emit_ok() {
  jq -n \
    --arg noun "$_JD_NEW_NOUN" \
    --arg sys "$_JD_NEW_SYS" \
    --arg num "$_JD_NEW_NUM" \
    --arg id "$_JD_NEW_ID" \
    --arg title "$_JD_NEW_TITLE" \
    --arg name "$_JD_NEW_NAME" \
    --arg note "$2" \
    --arg folder "$3" \
    --arg template "$_JD_NEW_TEMPLATE" \
    --arg notesUrl "$_JD_NEW_NOTES_URL" \
    --arg tasksUrl "$_JD_NEW_TASKS_URL" \
    --arg parentLink "$_JD_NEW_PARENT_LINK" \
    --argjson toFill "$_JD_NEW_TOFILL_JSON" \
    --argjson warnings "$_JD_NEW_WARNINGS_JSON" \
    --argjson dryRun "$1" \
    '{ok: true, noun: $noun, sys: $sys, num: $num, id: $id, title: $title,
      name: $name, note: $note, folder: $folder, template: $template,
      notesUrl: $notesUrl, tasksUrl: $tasksUrl, parentLink: $parentLink,
      toFill: $toFill,
      warnings: $warnings, dryRun: $dryRun}'
}

# The error object. Reads $_JD_NEW_CODE, $_JD_NEW_PATH, $_JD_NEW_MSG,
# which _jd_new_fail sets as it prints the human error.
#
# Some failures come from an adapter, which prints its own message and
# has no code. The call site sets the code for those, and the message
# stays empty. Both have a default here, so that 'code' is never
# empty: an agent branches on 'code', and an empty string indicates
# nothing.
_jd_new_emit_err() {
  local code=$_JD_NEW_CODE message=$_JD_NEW_MSG
  [ -n "$code" ] || code=unknown
  [ -n "$message" ] || message='see the message on stderr'
  jq -n \
    --arg code "$code" \
    --arg message "$message" \
    --arg path "$_JD_NEW_PATH" \
    '{ok: false, code: $code, message: $message, path: $path}'
}

# ---------------------------------------------------------- the command

# _jd_new is the entry point nav.sh calls. It resets the state, runs
# _jd_new_inner, and, only in --json mode, converts a failure into the
# error object on stdout. On success, _jd_new_inner prints the object,
# because what the object contains depends on the noun and --dry-run.
#
# $1 the sys id, or '#N' for the system at index N. Then the user's words.
_jd_new() {
  _JD_NEW_JSON=0
  _JD_NEW_HELP=0
  _JD_NEW_VALUES_JSON='{}'
  _JD_NEW_DRY=0
  _JD_NEW_USE_TASKS=1
  _JD_NEW_USE_FOLDER=1
  _JD_NEW_REFRESH=0
  _JD_NEW_CODE=''
  _JD_NEW_PATH=''
  _JD_NEW_MSG=''
  _JD_NEW_WARNINGS_JSON='[]'
  _JD_NEW_TOFILL_JSON='[]'
  _JD_NEW_TOFILL_NAMES=''
  _JD_NEW_TEXT=''
  _JD_NEW_TEMPLATE=''
  _JD_NEW_NOUN=''
  _JD_NEW_NUM=''
  _JD_NEW_ID=''
  _JD_NEW_TITLE=''
  _JD_NEW_NAME=''
  _JD_NEW_NOTE_PATH=''
  _JD_NEW_NOTES_URL=''
  _JD_NEW_TASKS_URL=''
  _JD_NEW_PARENT_NOTE=''
  _JD_NEW_PARENT_LINK=''
  _jd_new_inner "$@"
  _JD_NEW_STATUS=$?
  if [ "$_JD_NEW_JSON" -eq 1 ] && [ "$_JD_NEW_STATUS" -ne 0 ]; then
    _jd_new_emit_err
  fi
  return "$_JD_NEW_STATUS"
}

_jd_new_inner() {

  _JD_NEW_SYS=$1
  shift
  case $_JD_NEW_SYS in
    '#'*) _JD_NEW_SEL=".systems[${_JD_NEW_SYS#'#'}]" ;;
    *) _JD_NEW_SEL='.systems[] | select(.sys == $s)' ;;
  esac
  _JD_NEW_CFG=$(_jd_paths_config)

  # A flag can be before the noun, after it, or after the title. The
  # first word that is not a flag is the noun. The next one is the ID.
  # _jd_new_rest reads the title and the flags after it.
  while [ $# -gt 0 ]; do
    case $1 in
      help) _JD_NEW_HELP=1 ;;
      --) shift; break ;;
      -*)
        _jd_new_flag "$1" || { _jd_new_fail unknown_option '' "unknown option '$1'"; return 1; }
        ;;
      *)
        [ -z "$_JD_NEW_NOUN" ] || break
        _JD_NEW_NOUN=$1
        ;;
    esac
    shift
  done

  if [ "$_JD_NEW_HELP" -eq 1 ]; then
    case $_JD_NEW_NOUN in
      id) _jd_new_usage_id ;;
      wp) _jd_new_usage_wp ;;
      *) _jd_new_usage ;;
    esac
    return 0
  fi

  command -v jq >/dev/null 2>&1 || { _jd_new_fail no_jq '' "jq is not installed"; return 1; }
  [ -f "$_JD_NEW_CFG" ] || {
    _jd_new_fail no_config "$_JD_NEW_CFG" "$(_jd_nav_no_config_msg "$_JD_NEW_CFG")"
    return 1
  }

  case $_JD_NEW_NOUN in
    id) _JD_NEW_NOUN_NAME=ID ;;
    wp) _JD_NEW_NOUN_NAME='work package' ;;
    '')
      _jd_new_usage >&2
      _jd_new_fail no_noun '' "a noun is required: 'jd new id' or 'jd new wp'"
      return 1
      ;;
    *)
      _jd_new_fail unknown_noun '' "cannot create '$_JD_NEW_NOUN' - a noun is required: 'jd new id' or 'jd new wp'"
      return 1
      ;;
  esac

  _JD_NEW_ROOT=$(_jd_new_cfg '.root')
  [ -n "$_JD_NEW_ROOT" ] || { _jd_new_fail unknown_system '' "system '$_JD_NEW_SYS' is not in $_JD_NEW_CFG"; return 1; }
  [ -d "$_JD_NEW_ROOT" ] || { _jd_new_fail no_root "$_JD_NEW_ROOT" "folder does not exist: $_JD_NEW_ROOT"; return 1; }
  _jd_jdex_load "$_JD_NEW_SYS"
  _JD_NEW_JDEX=$_JD_JDEX_PATH
  case $_JD_JDEX_KIND in
    none)
      _jd_new_fail no_jdex_path '' "'jd new' requires a jdex for $_JD_NEW_SYS in $_JD_NEW_CFG"
      return 1
      ;;
    unsupported)
      _jd_new_fail jdex_app_unsupported '' "jd cannot write to a JDex in the app '$_JD_JDEX_APP'"
      return 1
      ;;
    bear)
      _jd_bear_load || { _JD_NEW_CODE=bear_failed; return 1; }
      ;;
    *)
      [ -d "$_JD_NEW_JDEX" ] || { _jd_new_fail no_jdex "$_JD_NEW_JDEX" "folder does not exist: $_JD_NEW_JDEX"; return 1; }
      ;;
  esac

  case $_JD_NEW_NOUN in
    id) _jd_new_id "$@" ;;
    wp) _jd_new_wp "$@" ;;
  esac
}

# -------------------------------------------------------------------- id

# The two-digit IDs used in category $1, one per line. $2 the JDex
# category: a folder, or a tag in Bear.
#
# Only the JDex counts. The JDex defines the IDs, so a folder in the
# filesystem with no JDex entry is not an ID.
#
# In a folder, it reads the entries directly in the category, and the
# entries directly in its archive, the .09 ID. Nothing deeper counts: a
# folder deep inside an ID can contain names from some other system. In
# Bear, it reads the title of every note in the category's tag, and in
# the tags nested below it.
_jd_new_used_ids() {
  local a
  {
    if [ "$_JD_JDEX_KIND" = bear ]; then
      _jd_bear_titles "$2"
    else
      _jd_nav_find "$2" 1 a -name "$1.[0-9][0-9]*"
      _jd_nav_taken "$2" 1 d "$1.09" |
      while IFS= read -r a; do
        _jd_nav_find "$a" 1 a -name "$1.[0-9][0-9]*"
      done
    fi
  } | sed 's|.*/||' | sed -n "s/^$1\.\([0-9][0-9]\)\([^0-9].*\)\{0,1\}\$/\1/p" \
    | sort -u
}

# Write the note to Bear. $1 the title, $2 the tag. Sets
# $_JD_NEW_NOTE_URL to the note's link.
_jd_new_write_bear() {
  local id
  id=$(
    if [ -n "$_JD_NEW_TEXT" ]; then
      printf '\n'
      _jd_new_render
      printf '\n'
    fi | _jd_bear_create "$1" "$2"
  )
  if [ -z "$id" ]; then
    _jd_new_fail write_failed '' "bearcli could not create the note $1 in Bear"
    return 1
  fi
  _JD_NEW_NOTE_URL="bear://x-callback-url/open-note?id=$id"
  _jd_new_say "note    Bear: $1, #$2#"
  [ -n "$_JD_NEW_TOFILL_NAMES" ] && _jd_new_say "not set $_JD_NEW_TOFILL_NAMES, so the note has the brief"
  return 0
}

# The ID template for category $1: the first 'ID template.md' in the
# category's .03, the area's .03, then the system's 00.03. Each is found
# at ID depth, by the start of its name, the same way nav.sh finds an
# ID. Sets $_JD_NEW_TEMPLATE to the path, or leaves it empty.
_jd_new_id_template() {
  local c=$1 m
  for m in "$c.03" "${c%?}0.03" 00.03; do
    _jd_new_one "$(_jd_nav_find "$_JD_NEW_ROOT" 3 d -name "$m" -o -name "$m$_JD_SEP*")" "$m" || return 1
    if [ -n "$_JD_NEW_ONE" ] && [ -f "$_JD_NEW_ONE/$_JD_NEW_ID_TPL" ]; then
      _JD_NEW_TEMPLATE="$_JD_NEW_ONE/$_JD_NEW_ID_TPL"
      return 0
    fi
  done
  return 0
}

# The extension of ID $1, such as '21.34+ Name'. $2 the category folder
# in the filesystem. Reads $_JD_NEW_TITLE. Sets $_JD_NEW_ID, to '21.34+',
# $_JD_NEW_NAME, and $_JD_NEW_DIR, the folder '+ Name' in the ID's
# folder, which is the one that 'jd 21.34+ name' finds or creates.
# $_JD_NEW_MAKE_ID is 1 if the ID has no folder yet. Creates nothing.
_jd_new_id_plus() {
  local id=$1 fcat=$2 jm m other
  _JD_NEW_MAKE_ID=0
  _JD_NEW_ID="$id+"
  _jd_new_title || return 1
  case $_JD_NEW_TITLE in
    *+*) _jd_new_fail title_has_plus '' "the name of an extension cannot contain '+'"; return 1 ;;
  esac
  _JD_NEW_NAME="$_JD_NEW_ID $_JD_NEW_TITLE"

  jm=$(_jd_jdex_find id "$id")
  if [ -z "$jm" ]; then
    _jd_new_fail no_id_jdex '' "$id is not in the JDex"
    return 1
  fi
  if [ -n "$(_jd_jdex_find plus "$_JD_NEW_NAME")" ]; then
    _jd_new_fail exists '' "$_JD_NEW_NAME already exists"
    return 1
  fi

  # An extension's folder can also be beside the ID: '21.34+ Name'.
  m=$(_jd_nav_find "$fcat" 1 d -iname "$_JD_NEW_NAME")
  _JD_NEW_DIR=$(_jd_nav_plus_id "$_JD_NEW_ROOT" "$id")
  case $(printf '%s' "$_JD_NEW_DIR" | grep -c '^') in
    0)
      if [ "$(printf '%s' "$jm" | grep -c '^')" -ne 1 ]; then
        _jd_new_fail no_id_root "$fcat" "$id has no folder, and more than one entry in the JDex"
        return 1
      fi
      other=$(_jd_nav_taken "$fcat" 1 d "$id" | head -n 1)
      if [ -n "$other" ] && [ "$_JD_NEW_USE_FOLDER" -eq 1 ]; then
        _jd_new_fail folder_exists "$other" "$id already has a folder, but its name does not have the separator '$_JD_SEP': $other"
        return 1
      fi
      _JD_NEW_MAKE_ID=1
      jm=${jm##*"$(printf '\t')"}
      case $jm in
        *.md) jm=${jm%.md} ;;
        *.txt) jm=${jm%.txt} ;;
      esac
      _JD_NEW_DIR="$fcat/$jm"
      ;;
    1) [ -n "$m" ] || m=$(_jd_nav_find "$_JD_NEW_DIR" 1 a -iname "+ $_JD_NEW_TITLE") ;;
    *)
      _jd_new_fail no_id_root "$fcat" "there is more than one folder for $id"
      return 1
      ;;
  esac
  if [ -n "$m" ]; then
    m=$(printf '%s' "$m" | head -1)
    _jd_new_fail folder_exists "$m" "$_JD_NEW_NAME is not in the JDex, but its folder already exists: $m"
    return 1
  fi
  _JD_NEW_DIR="$_JD_NEW_DIR/+ $_JD_NEW_TITLE"
}

# The next free ID in category $1, or ID $1.$2 if $2 is not empty. $3 the
# category in the JDex, $4 in the filesystem. Reads $_JD_NEW_TITLE. Sets
# $_JD_NEW_ID, $_JD_NEW_NAME and $_JD_NEW_DIR. Creates nothing.
_jd_new_id_number() {
  local c=$1 nn=$2 jcat=$3 fcat=$4 used max dir

  used=$(_jd_new_used_ids "$c" "$jcat")
  if [ -n "$nn" ]; then
    if printf '%s\n' "$used" | grep -qx "$nn"; then
      _jd_new_fail exists '' "$c.$nn is already used"
      return 1
    fi
  else
    # One more than the highest, and never lower than .11. The leading
    # zero is removed first, because '08' is not a number to the shell.
    max=$(printf '%s\n' "$used" | tail -1)
    max=${max#0}
    [ -n "$max" ] || max=0
    max=$((max + 1))
    [ "$max" -ge 11 ] || max=11
    if [ "$max" -gt 99 ]; then
      _jd_new_fail ids_exhausted "$jcat" "category $c has no free ID: $c.99 is in the JDex"
      return 1
    fi
    nn=$(printf '%02d' "$max")
  fi
  _JD_NEW_ID="$c.$nn"

  # The ID is not in the JDex, but the filesystem may still have a folder
  # with its number. jd does not create a second one. The name must be
  # the ID alone or the ID and a separator: '21.53+ Extension' is not
  # 21.53.
  dir=$(_jd_nav_taken "$fcat" 1 a "$_JD_NEW_ID")
  if [ -n "$dir" ]; then
    dir=$(printf '%s' "$dir" | head -1)
    _jd_new_fail folder_exists "$dir" "$_JD_NEW_ID is not in the JDex, but its folder already exists: $dir"
    return 1
  fi

  _jd_new_title || return 1
  _JD_NEW_NAME="$_JD_NEW_ID$_JD_SEP$_JD_NEW_TITLE"
  _JD_NEW_DIR="$fcat/$_JD_NEW_NAME"
}

_jd_new_id() {
  local scope c nn jcat fcat note_path dir

  [ $# -gt 0 ] || { _jd_new_usage_id >&2; _JD_NEW_CODE=no_id; return 1; }
  scope=$1
  shift
  # '21.34+Name' is '21.34+' and 'Name'.
  case $scope in
    [0-9][0-9].[0-9][0-9]+?*)
      set -- "${scope#*+}" "$@"
      scope="${scope%%+*}+"
      ;;
  esac
  _jd_new_rest "$@" || return 1
  [ "$_JD_NEW_HELP" -eq 1 ] && { _jd_new_usage_id; return 0; }

  if [ "$_JD_NEW_REFRESH" -eq 1 ] || [ "$_JD_NEW_USE_TASKS" -eq 0 ]; then
    _jd_new_fail unknown_option '' "--refresh and --no-tasks are for 'jd new wp' only"
    return 1
  fi
  case $scope in
    [0-9][0-9]|[0-9][0-9].) c=${scope%.}; nn='' ;;
    [0-9][0-9].[0-9][0-9]) c=${scope%.*}; nn=${scope#*.} ;;
    [0-9][0-9].[0-9][0-9]+) c=${scope%.*}; nn='' ;;
    *)
      _jd_new_fail not_an_id '' "'$scope' is not a category or an ID - the first word must be one, like 21 or 21.41"
      return 1
      ;;
  esac

  # The category, in both trees, found by the start of its name.
  fcat=$(_jd_nav_find "$_JD_NEW_ROOT" 2 d -name "$c" -o -name "$c$_JD_SEP*")
  if [ "$_JD_JDEX_KIND" = bear ]; then
    # Bear: the category is a tag.
    jcat=$(_jd_jdex_find category "$c" | cut -f1)
    if [ "$(printf '%s' "$jcat" | grep -c '^')" -ne 1 ]; then
      _jd_new_fail no_category_jdex '' "the JDex in Bear has no one tag for category $c"
      return 1
    fi
    jcat=${jcat#bear:tag:}
  elif [ "$_JD_JDEX_KIND" = flat ]; then
    # A flat JDex: no area folders, the notes are in the root. The root
    # is the category. Only the notes named c.NN count, so the other
    # categories in the root do not. No folder below the root is read
    # as a category, whatever its name.
    jcat=$_JD_NEW_JDEX
  else
    # A nested JDex. It can also have a note in its root.
    jcat=$(_jd_nav_find "$_JD_NEW_JDEX" 2 d -name "$c" -o -name "$c$_JD_SEP*")
  fi
  if [ "$(printf '%s' "$jcat" | grep -c '^')" -ne 1 ]; then
    _jd_new_fail no_category_jdex "$_JD_NEW_JDEX" "the JDex has no one folder for category $c: $_JD_NEW_JDEX"
    return 1
  fi
  if [ "$(printf '%s' "$fcat" | grep -c '^')" -ne 1 ]; then
    _jd_new_fail no_category_root "$_JD_NEW_ROOT" "the system has no one folder for category $c: $_JD_NEW_ROOT"
    return 1
  fi

  case $scope in
    *+) _jd_new_id_plus "${scope%+}" "$fcat" || return 1 ;;
    *) _jd_new_id_number "$c" "$nn" "$jcat" "$fcat" || return 1 ;;
  esac

  note_path="$jcat/$_JD_NEW_NAME.md"
  [ "$_JD_JDEX_KIND" = bear ] && note_path=''
  dir=$_JD_NEW_DIR
  if { [ -n "$note_path" ] && [ -e "$note_path" ]; } || [ -e "$dir" ]; then
    _jd_new_fail exists "$dir" "$_JD_NEW_NAME already exists"
    return 1
  fi

  [ "$_JD_NEW_USE_FOLDER" -eq 1 ] || dir=''

  _jd_new_id_template "$c" || return 1
  _jd_new_read_template "$_JD_NEW_TEMPLATE" || return 1

  printf 'jd: %s\n' "$_JD_NEW_NAME" >&2
  [ -n "$_JD_NEW_TEMPLATE" ] || _jd_new_no_template ID

  if [ "$_JD_NEW_DRY" -eq 1 ]; then
    if [ "$_JD_JDEX_KIND" = bear ]; then
      _jd_new_say "note    Bear: $_JD_NEW_NAME, #$jcat#"
    else
      _jd_new_say "note    $note_path"
    fi
    [ -n "$_JD_NEW_TEMPLATE" ] && _jd_new_say "from    $_JD_NEW_TEMPLATE"
    [ -n "$_JD_NEW_TOFILL_NAMES" ] && _jd_new_say "not set $_JD_NEW_TOFILL_NAMES, so the note has the brief"
    [ -n "$dir" ] && _jd_new_say "folder  $dir"
    _jd_new_say 'nothing was created'
    [ "$_JD_NEW_JSON" -eq 1 ] && _jd_new_emit_ok true "$note_path" "$dir"
    return 0
  fi

  # The ID of an extension has no folder: create it from the JDex first.
  case $scope in
    *+)
      if [ -n "$dir" ] && [ "$_JD_NEW_MAKE_ID" -eq 1 ]; then
        _jd_nav_make_id "$_JD_NEW_ROOT" '' "${scope%+}" >/dev/null || {
          [ -n "$_JD_NEW_CODE" ] || _JD_NEW_CODE=mkdir_failed
          return 1
        }
      fi
      ;;
  esac

  if [ "$_JD_JDEX_KIND" = bear ]; then
    _jd_new_write_bear "$_JD_NEW_NAME" "$jcat" || return 1
    note_path=$_JD_NEW_NOTE_URL
  else
    _jd_new_write_note "$note_path" || return 1
  fi
  if [ -n "$dir" ]; then
    mkdir -- "$dir" || { _jd_new_fail mkdir_failed "$dir" "could not create $dir"; return 1; }
    _jd_new_say "folder  $dir"
  fi

  # --json is the machine interface, and the object is the whole output,
  # so jd does not change folder. Without it, the new folder is where
  # you want to be, so jd changes to it, the same as after any other
  # move. With --no-folder there is no folder to change to.
  if [ "$_JD_NEW_JSON" -eq 1 ]; then
    _jd_new_emit_ok false "$note_path" "$dir"
    return 0
  fi
  [ -n "$dir" ] || return 0
  _jd_nav_arrive "$dir"
}

# -------------------------------------------------------------------- wp

# What has the W number $3 directly in folder $1, and also its
# extensions, such as 'W0301~21.35+ Name'. $2 is the type, as
# _jd_nav_find. A new work package must not get the number of either.
_jd_new_wp_taken() {
  _jd_nav_taken "$1" 1 "$2" "$3"
  _jd_nav_find "$1" 1 "$2" -iname "$3$_JD_WP_EXT"
}

# The highest W number in the JDex, plus one, and never lower than
# W0011: W0000 to W0010 are reserved. $1 the JDex work package area: a
# folder, or a tag in Bear.
#
# Only the JDex counts, the same as for an ID. It reads the entries
# directly in the area, and the entries directly in its archive, W0009.
# Nothing deeper counts: a folder deep inside a work package can contain
# names from some other system.
_jd_new_next_number() {
  local max n a
  max=$(
    {
      if [ "$_JD_JDEX_KIND" = bear ]; then
        _jd_bear_titles "$1" wp
      else
        _jd_nav_find "$1" 1 a -iname 'w[0-9][0-9][0-9][0-9]*'
        _jd_new_wp_taken "$1" d W0009 |
        while IFS= read -r a; do
          _jd_nav_find "$a" 1 a -iname 'w[0-9][0-9][0-9][0-9]*'
        done
      fi
    } | sed 's|.*/||' | sed -n 's/^[Ww]\([0-9][0-9][0-9][0-9]\)\([^0-9].*\)\{0,1\}$/\1/p' \
      | sort -n | tail -1
  )
  n=$(printf '%s' "$max" | sed 's/^0*//')
  [ -n "$n" ] || n=0
  n=$((n + 1))
  [ "$n" -ge 11 ] || n=11
  if [ "$n" -gt 9999 ]; then
    _jd_new_fail numbers_exhausted '' "the last work package number is W9999"
    return 1
  fi
  printf 'W%04d' "$n"
}

# jd 2.5 read the template paths from the config. jd finds them in
# W0003 now, so a config that still sets one is out of date. Print a
# warning, once for each key, and continue.
_jd_new_old_keys() {
  local k
  for k in noteTemplate folderTemplate tasks.template; do
    [ -n "$(_jd_new_cfg ".workPackages.$k")" ] || continue
    _jd_nav_err "the config sets workPackages.$k, which jd no longer reads - delete it. The templates are in W0003"
    _jd_new_warn config_key_ignored
  done
}

# What jd copies into a new work package from W0003, $1. Sets
# $_JD_NEW_FOLDER_TPL, one full path per line, and $_JD_NEW_FOLDER_FROM,
# the folder that a dry run names.
#
#   W0003 has 'Work package template/'   everything in that folder.
#                                        This is the layout before 5.1
#   it does not                          every folder directly in
#                                        W0003. A file there is a
#                                        template, and a folder whose
#                                        name starts with '.' is hidden,
#                                        so neither is copied
_jd_new_folder_tpl() {
  _JD_NEW_FOLDER_TPL=''
  _JD_NEW_FOLDER_FROM=$1
  [ -d "$1" ] || return 0
  if [ -d "$1/$_JD_NEW_WP_TPL" ]; then
    _JD_NEW_FOLDER_FROM="$1/$_JD_NEW_WP_TPL"
    _JD_NEW_FOLDER_TPL=$(_jd_nav_find "$_JD_NEW_FOLDER_FROM" 1 a -name '*')
  else
    _JD_NEW_FOLDER_TPL=$(_jd_nav_find "$1" 1 d ! -name '.*')
  fi
}

# Add $1 to the folders that _jd_new_wp_make creates.
_jd_new_wp_missing() {
  _JD_NEW_WP_MAKE="$_JD_NEW_WP_MAKE${_JD_NEW_WP_MAKE:+
}$1"
}

# Create the folders that 'jd new wp' requires and the system does not
# have, and print each one. They are in $_JD_NEW_WP_MAKE, one per line.
# $1 'dry' to print them and create nothing.
#
#   no W0000... folder in the system   the area, and W0003 and W0009
#                                      in it
#   no W0000... folder in the JDex     the area, but not in a flat JDex:
#                                      the note is in its root
#   no W0003 in the area               W0003, with jd's own template
#                                      note in it
#
# The names have no emoji, and are set in _jd_new_wp.
# $_JD_NEW_WP_NOTE_TO is the path the template note is copied to, or
# empty.
_jd_new_wp_make() {
  local d
  [ -n "$_JD_NEW_WP_MAKE" ] || return 0
  while IFS= read -r d; do
    if [ "${1-}" != dry ]; then
      mkdir -p -- "$d" || { _jd_new_fail mkdir_failed "$d" "could not create $d"; return 1; }
    fi
    _jd_new_say "folder  $d"
  done <<EOF
$_JD_NEW_WP_MAKE
EOF
  [ -n "$_JD_NEW_WP_NOTE_TO" ] || return 0
  if [ "${1-}" != dry ]; then
    cp -- "$_JD_NEW_WP_NOTE_FROM" "$_JD_NEW_WP_NOTE_TO" || {
      _jd_new_fail copy_failed "$_JD_NEW_WP_NOTE_FROM" "could not write $_JD_NEW_WP_NOTE_TO"
      return 1
    }
  fi
  _jd_new_say "copied  $_JD_NEW_WP_NOTE_TO"
}

# The ID's JDex note, by its name with no '.md', in
# $_JD_NEW_PARENT_NOTE: '21.41 Videos'. A nested JDex has the note at
# area/category/ID, and a flat one in its root. It is empty when the
# JDex has no note for the ID, or more than one. jd reads the note's
# name, and never writes to the note.
#
# The ID can be a folder that contains its own note. Refer to
# _jd_jdex_folder_note. A folder with no such note has no note for the
# ID.
_jd_new_parent_note() {
  local depth=3 m n
  _JD_NEW_PARENT_NOTE=''
  if [ "$_JD_JDEX_KIND" = bear ]; then
    m=$(_jd_jdex_find id "$_JD_NEW_ID")
    [ "$(printf '%s' "$m" | grep -c '^')" -eq 1 ] || return 0
    _JD_NEW_PARENT_NOTE=${m##*"$(printf '\t')"}
    return 0
  fi
  [ "$_JD_JDEX_KIND" = flat ] && depth=1
  m=$(_jd_nav_find "$_JD_NEW_JDEX" "$depth" a -name "$_JD_NEW_ID.md" -o -name "$_JD_NEW_ID$_JD_SEP*.md" \
    -o \( -type d \( -name "$_JD_NEW_ID" -o -name "$_JD_NEW_ID$_JD_SEP*" \) \))
  [ "$(printf '%s' "$m" | grep -c '^')" -eq 1 ] || return 0
  n=$(basename -- "$m")
  if [ -d "$m" ]; then
    _jd_jdex_folder_note "$m" || return 0
  else
    n=${n%.md}
  fi
  _JD_NEW_PARENT_NOTE=$n
}

_jd_new_wp() {
  local jw fw w3 new_w3 notes_ad tasks_ad note_path dir ep d

  # The names of the folders that jd creates when they are missing.
  _JD_NEW_WP_AREA="W0000-9999${_JD_SEP}Work packages"
  _JD_NEW_WP_W3="W0003~00.03${_JD_SEP}Template"
  _JD_NEW_WP_W9="W0009~00.09${_JD_SEP}Archive"

  # Both work package areas, found by the start of the number, the same
  # way nav.sh finds them. A missing one is created later, with the
  # rest.
  _JD_NEW_WP_MAKE=''
  _JD_NEW_WP_NOTE_TO=''
  _JD_NEW_WP_NOTE_FROM="$_JD_CLI_DIR/templates/$_JD_NEW_WP_TPL.md"
  if [ "$_JD_JDEX_KIND" = bear ]; then
    jw=$(_jd_bear_wp_areas)
    if [ "$(printf '%s' "$jw" | grep -c '^')" -gt 1 ]; then
      _jd_new_fail no_wp_area_jdex '' "the JDex in Bear has more than one tag named W0000..."
      return 1
    fi
    # No tag yet: the note's tag creates it.
    [ -n "$jw" ] || jw="$_JD_BEAR_BASE$_JD_NEW_WP_AREA"
  else
    jw=$(_jd_nav_find "$_JD_NEW_JDEX" 1 d -iname 'W0000*')
  fi
  fw=$(_jd_nav_find "$_JD_NEW_ROOT" 1 d -iname 'W0000*')
  if [ "$(printf '%s' "$jw" | grep -c '^')" -gt 1 ]; then
    _jd_new_fail no_wp_area_jdex "$_JD_NEW_JDEX" "the JDex has more than one folder named W0000... at the top: $_JD_NEW_JDEX"
    return 1
  fi
  if [ "$(printf '%s' "$fw" | grep -c '^')" -gt 1 ]; then
    _jd_new_fail no_wp_area_root "$_JD_NEW_ROOT" "the system has more than one folder named W0000... at the top: $_JD_NEW_ROOT"
    return 1
  fi
  if [ -z "$jw" ]; then
    if [ "$_JD_JDEX_KIND" = flat ]; then
      jw=$_JD_NEW_JDEX
    else
      jw="$_JD_NEW_JDEX/$_JD_NEW_WP_AREA"
      _jd_new_wp_missing "$jw"
    fi
  fi

  # The ID, then the title and any flags after it.
  if [ $# -gt 0 ]; then
    _JD_NEW_ID=$1
    shift
    _jd_new_rest "$@" || return 1
  fi
  [ "$_JD_NEW_HELP" -eq 1 ] && { _jd_new_usage_wp; return 0; }

  if [ "$_JD_NEW_USE_FOLDER" -eq 0 ]; then
    _jd_new_fail unknown_option '' "--no-folder is for 'jd new id' only"
    return 1
  fi

  _jd_new_old_keys

  # The note app is the JDex's app. A folder of notes has none.
  notes_ad=$_JD_JDEX_APP
  tasks_ad=$(_jd_new_cfg '.workPackages.tasks.app')
  [ -n "$notes_ad" ] || notes_ad=none
  [ -n "$tasks_ad" ] || tasks_ad=none
  [ "$_JD_NEW_USE_TASKS" -eq 1 ] || tasks_ad=none

  # The templates folder, W0003, in the filesystem work package area.
  # If there is none, jd creates it, and copies its own template note
  # into it. In a new area, jd also creates W0009, the archive.
  new_w3=0
  if [ -z "$fw" ]; then
    fw="$_JD_NEW_ROOT/$_JD_NEW_WP_AREA"
    w3="$fw/$_JD_NEW_WP_W3"
    new_w3=1
    _jd_new_wp_missing "$fw"
    _jd_new_wp_missing "$w3"
    _jd_new_wp_missing "$fw/$_JD_NEW_WP_W9"
  else
    _jd_new_one "$(_jd_nav_find_wp "$fw" 1 d W0003)" W0003 || return 1
    w3=$_JD_NEW_ONE
    if [ -z "$w3" ]; then
      d=$(_jd_nav_taken "$fw" 1 d W0003 | head -n 1)
      if [ -n "$d" ]; then
        _jd_new_fail folder_exists "$d" "W0003 already has a folder, but its name does not have the separator '$_JD_SEP': $d"
        return 1
      fi
      w3="$fw/$_JD_NEW_WP_W3"
      new_w3=1
      _jd_new_wp_missing "$w3"
    fi
  fi
  if [ "$new_w3" -eq 1 ] && [ -f "$_JD_NEW_WP_NOTE_FROM" ]; then
    _JD_NEW_WP_NOTE_TO="$w3/$_JD_NEW_WP_TPL.md"
  fi

  _JD_NEW_TASKS_TPL=''
  _JD_NEW_TASKS_DEFAULT=''
  if [ "$tasks_ad" != none ]; then
    _JD_NEW_TASKS_TPL="$w3/$_JD_NEW_WP_TPL.$tasks_ad.json"
    _JD_NEW_TASKS_DEFAULT="$_JD_CLI_DIR/templates/$_JD_NEW_WP_TPL.$tasks_ad.json"
  fi
  _JD_NEW_TASKS_SOURCE=$(_jd_new_cfg '.workPackages.tasks.source')
  _JD_NEW_NOTES_VAULT=$_JD_JDEX_VAULT

  # --refresh reads the template project out of the task app. It
  # creates no work package, so it runs before the ID and title are
  # read.
  if [ "$_JD_NEW_REFRESH" -eq 1 ]; then
    [ -z "$_JD_NEW_ID" ] || {
      _jd_new_fail unknown_option '' "--refresh creates no work package, so it accepts no ID"
      return 1
    }
    _jd_new_adapter tasks "$tasks_ad" || return 1
    jd_tasks_check || { _JD_NEW_CODE=tasks_check_failed; return 1; }
    [ "$tasks_ad" = none ] || _jd_new_wp_make || return 1
    jd_tasks_refresh || { _JD_NEW_CODE=refresh_failed; return 1; }
    return 0
  fi

  [ -n "$_JD_NEW_ID" ] || { _jd_new_usage_wp >&2; _JD_NEW_CODE=no_id; return 1; }
  case $_JD_NEW_ID in
    [0-9][0-9].[0-9][0-9]) ;;
    *) _jd_new_fail not_an_id '' "'$_JD_NEW_ID' is not an ID - the first word must be one, like 21.41"; return 1 ;;
  esac
  _jd_new_title || return 1

  _JD_NEW_NUM=$(_jd_new_next_number "$jw") || return 1

  # The number is not in the JDex, but the filesystem may still have a
  # folder with it. jd does not create a second one. 'W0301~21.35+
  # Extension' also has the number, but 'W0301+ Extension' does not.
  dir=$(_jd_new_wp_taken "$fw" a "$_JD_NEW_NUM")
  if [ -n "$dir" ]; then
    dir=$(printf '%s' "$dir" | head -1)
    _jd_new_fail folder_exists "$dir" "$_JD_NEW_NUM is not in the JDex, but its folder already exists: $dir"
    return 1
  fi

  _JD_NEW_NAME="$_JD_NEW_NUM~$_JD_NEW_ID$_JD_SEP$_JD_NEW_TITLE"
  note_path="$jw/$_JD_NEW_NAME.md"
  [ "$_JD_JDEX_KIND" = bear ] && note_path=''
  _JD_NEW_NOTE_PATH=$note_path
  dir="$fw/$_JD_NEW_NAME"
  if { [ -n "$note_path" ] && [ -e "$note_path" ]; } || [ -e "$dir" ]; then
    ep=$dir
    [ -e "$dir" ] || ep=$note_path
    _jd_new_fail exists "$ep" "$_JD_NEW_NAME already exists"
    return 1
  fi

  # The templates, read now, so that jd exits on a problem before it
  # creates anything.
  # A W0003 that jd is about to create contains nothing yet, so the note
  # is read from jd's own template, which is what jd copies into it.
  [ -f "$w3/$_JD_NEW_WP_TPL.md" ] && _JD_NEW_TEMPLATE="$w3/$_JD_NEW_WP_TPL.md"
  _jd_new_folder_tpl "$w3"
  [ -n "$_JD_NEW_WP_NOTE_TO" ] && _JD_NEW_TEMPLATE=$_JD_NEW_WP_NOTE_FROM
  _jd_new_read_template "$_JD_NEW_TEMPLATE" || return 1

  _jd_new_adapter notes "$notes_ad" || return 1
  _jd_new_adapter tasks "$tasks_ad" || return 1
  jd_notes_check || { _JD_NEW_CODE=notes_check_failed; return 1; }
  jd_tasks_check || { _JD_NEW_CODE=tasks_check_failed; return 1; }

  _JD_NEW_NOTES_URL=$(jd_notes_url) || { _JD_NEW_CODE=notes_url_failed; return 1; }
  _JD_NEW_TASKS_URL=''

  # The link to the ID's own note. jd writes it into the new note, and
  # does not write to the ID's note: the note app shows the work package
  # there as a backlink.
  _jd_new_parent_note
  if [ -n "$_JD_NEW_PARENT_NOTE" ]; then
    _JD_NEW_PARENT_LINK=$(jd_notes_parent_link) || { _JD_NEW_CODE=notes_parent_failed; return 1; }
  fi

  printf 'jd: %s\n' "$_JD_NEW_NAME" >&2
  [ -n "$_JD_NEW_TEMPLATE" ] || _jd_new_no_template 'work package'

  # The warning is only for a note whose template contains
  # {{PARENT_LINK}}. With no notes adapter, the line is left out and
  # nothing is wrong.
  if [ -z "$_JD_NEW_PARENT_NOTE" ] && [ "$notes_ad" != none ]; then
    case $_JD_NEW_TEXT in
      *'{{PARENT_LINK}}'*)
        _jd_nav_err "the JDex has no one note for $_JD_NEW_ID, so the note has no link to it"
        _jd_new_warn no_parent_note
        ;;
    esac
  fi

  if [ "$_JD_NEW_DRY" -eq 1 ]; then
    _jd_new_wp_make dry
    if [ "$_JD_JDEX_KIND" = bear ]; then
      _jd_new_say "note    Bear: $_JD_NEW_NAME, #$jw#"
    else
      _jd_new_say "note    $note_path"
    fi
    [ -n "$_JD_NEW_TEMPLATE" ] && _jd_new_say "from    $_JD_NEW_TEMPLATE"
    [ -n "$_JD_NEW_TOFILL_NAMES" ] && _jd_new_say "not set $_JD_NEW_TOFILL_NAMES, so the note has the brief"
    _jd_new_say "folder  $dir"
    [ -n "$_JD_NEW_FOLDER_TPL" ] && _jd_new_say "from    $_JD_NEW_FOLDER_FROM"
    _jd_new_say "notes   $notes_ad, $_JD_NEW_NOTES_URL"
    [ -n "$_JD_NEW_PARENT_LINK" ] && _jd_new_say "parent  $_JD_NEW_PARENT_LINK"
    _jd_new_say "tasks   $tasks_ad"
    _jd_new_say 'nothing was created'
    [ "$_JD_NEW_JSON" -eq 1 ] && _jd_new_emit_ok true "$note_path" "$dir"
    return 0
  fi

  # The folders the system does not have yet. jd creates them first,
  # because the task app's template is a file in one of them.
  _jd_new_wp_make || return 1

  # Then the task app. It is the only step that calls another program,
  # so it is the only step that can fail after every check has passed.
  # No note and no work package folder is written until the step is
  # done. jd_tasks_prepare may write the task app's own template file.
  # The adapter prints its own message on failure, so this function only
  # stores the code.
  if [ "$tasks_ad" != none ]; then
    jd_tasks_prepare || { _JD_NEW_CODE=tasks_prepare_failed; return 1; }
    _JD_NEW_TASKS_URL=$(jd_tasks_create "$_JD_NEW_NAME") || {
      _JD_NEW_CODE=tasks_failed
      _JD_NEW_PATH=''
      _JD_NEW_MSG='the task app failed to create the work package'
      return 1
    }
    _jd_new_say "tasks   $_JD_NEW_TASKS_URL"
  fi

  # The JDex note, with both links in it.
  if [ "$_JD_JDEX_KIND" = bear ]; then
    _jd_new_write_bear "$_JD_NEW_NAME" "$jw" || return 1
    note_path=$_JD_NEW_NOTE_URL
  else
    _jd_new_write_note "$note_path" || return 1
  fi

  # The folder, and the template folders in it. -H copies the folder
  # that a symbolic link points to, not the link.
  mkdir -- "$dir" || { _jd_new_fail mkdir_failed "$dir" "could not create $dir"; return 1; }
  if [ -n "$_JD_NEW_FOLDER_TPL" ]; then
    while IFS= read -r d; do
      cp -R -H -- "$d" "$dir/" || {
        _jd_new_fail copy_failed "$d" "could not copy $d"
        return 1
      }
    done <<EOF
$_JD_NEW_FOLDER_TPL
EOF
    find "$dir" -name '.DS_Store' -exec rm -f -- {} + 2>/dev/null
  fi
  _jd_new_say "folder  $dir"

  # The task app's own note, now that both links exist. The task app
  # contains the same '- Related:' block as the JDex note. This is a
  # warning, not an error: the work package exists, so 'ok' stays true.
  if [ "$tasks_ad" != none ]; then
    jd_tasks_link "$_JD_NEW_TASKS_URL" || {
      _jd_new_warn tasks_link_failed
      _jd_nav_err "the work package was created, but jd could not add the links to the task app"
    }
  fi

  # As for an ID: with --json, jd prints the object and does not change
  # folder. Without it, jd changes to the new folder.
  if [ "$_JD_NEW_JSON" -eq 1 ]; then
    _jd_new_emit_ok false "$note_path" "$dir"
    return 0
  fi
  _jd_nav_arrive "$dir"
}
