# SPDX-License-Identifier: MIT
# separator.sh - "separator" in the config, the character between a
# number and its title: '31.01-repos'
#
# The other case files all use the default, a space. This one has its own
# system, S40, in lower case with no spaces, built once with '-' and once
# with '_'. Each has a nested JDex, and some tests use a flat one or a
# stub of Bear.

[ -n "${JD_T_REPO-}" ] || {
  printf 'test: run the suite with test/run.sh, not this file\n' >&2
  exit 2
}

. "$JD_T_REPO/test/lib/harness.sh"
. "$JD_T_REPO/test/lib/fixtures.sh"

_jd_t_s="$JD_T_TMP/separator"
_jd_t_sroot="$_jd_t_s/s40-system"
_jd_t_sjdex="$_jd_t_s/s40-jdex"
_jd_t_scfg="$_jd_t_s/config.json"

# Write the config. $1 the separator, as JSON, or empty for no field.
# $2 the jdex object, as JSON.
_jd_t_s_config() {
  mkdir -p "$_jd_t_s"
  jq -n --arg root "$_jd_t_sroot" --argjson jdex "$2" --argjson sep "${1:-null}" \
    --arg has "${1:+y}" '{version: 2, systems: [
      ({sys: "S40", title: "Test system", root: $root, jdex: $jdex, default: true}
        + (if $has == "y" then {separator: $sep} else {} end)),
      {sys: "P76", title: "Second system", root: $root}
    ]}' >"$_jd_t_scfg"
  _jd_t_load "$_jd_t_scfg"
}

# The JDex, as a folder of notes.
_jd_t_s_path() { jq -n --arg p "$_jd_t_sjdex" '{path: $p}'; }

# Build the system and its nested JDex. $1 the separator.
_jd_t_s_build() {
  rm -rf "$_jd_t_sroot" "$_jd_t_sjdex"
  _jd_t_area="$_jd_t_sroot/30-39${1}dev"
  _jd_t_cat="$_jd_t_area/31${1}code"
  _jd_t_jarea="$_jd_t_sjdex/30-39${1}dev"
  _jd_t_jcat="$_jd_t_jarea/31${1}code"
  _jd_t_w="$_jd_t_sroot/W0000-9999${1}work"
  _jd_t_jw="$_jd_t_sjdex/W0000-9999${1}work"
  mkdir -p "$_jd_t_cat/31.11${1}repos" "$_jd_t_cat/31.11+ extension" \
    "$_jd_t_cat/31.12${1}notes" "$_jd_t_area/32${1}clients/32.11${1}widgets" \
    "$_jd_t_w/W0011~31.11${1}rebuild" "$_jd_t_jcat" "$_jd_t_jw"
  _jd_fx_note "$_jd_t_jcat/31.11${1}repos.md"
  _jd_fx_note "$_jd_t_jcat/31.12${1}notes.md"
  _jd_fx_note "$_jd_t_jcat/31.13${1}from-jdex.md"
  _jd_fx_note "$_jd_t_jw/W0011~31.11${1}rebuild.md"
  _jd_fx_note "$_jd_t_jw/W0012~31.11${1}from-jdex.md"
}

# ------------------------------------------------- '-' and '_', the same

for _jd_t_sep in - _; do
  _jd_t_l="'$_jd_t_sep'"
  _jd_t_s_build "$_jd_t_sep"
  _jd_t_s_config "\"$_jd_t_sep\"" "$(_jd_t_s_path)"

  # Navigation in the filesystem.
  _jd_t_run jd 30-39
  _jd_t_at "$_jd_t_l: area" "$_jd_t_area"
  _jd_t_run jd 31
  _jd_t_at "$_jd_t_l: category" "$_jd_t_cat"
  _jd_t_run jd 31.11
  _jd_t_status "$_jd_t_l: ID, exit status" 0
  _jd_t_at "$_jd_t_l: ID, and not its extension" "$_jd_t_cat/31.11${_jd_t_sep}repos"
  _jd_t_run jd W0011
  _jd_t_at "$_jd_t_l: work package" "$_jd_t_w/W0011~31.11${_jd_t_sep}rebuild"
  _jd_t_run jd 31 notes
  _jd_t_at "$_jd_t_l: word search in a category" "$_jd_t_cat/31.12${_jd_t_sep}notes"
  _jd_t_run jd 30-39 widgets
  _jd_t_at "$_jd_t_l: word search in an area" "$_jd_t_area/32${_jd_t_sep}clients/32.11${_jd_t_sep}widgets"

  # A work package with no '~', found by a word.
  mkdir -p "$_jd_t_w/W0020${_jd_t_sep}kettle"
  _jd_t_run jd kettle
  _jd_t_at "$_jd_t_l: word search finds a work package" "$_jd_t_w/W0020${_jd_t_sep}kettle"

  # Navigation in the JDex.
  _jd_t_run jdex 30-39
  _jd_t_at "$_jd_t_l: jdex area" "$_jd_t_jarea"
  _jd_t_run jdex 31
  _jd_t_at "$_jd_t_l: jdex category" "$_jd_t_jcat"
  _jd_t_run jdex 31.11
  _jd_t_at "$_jd_t_l: jdex ID" "$_jd_t_jcat"
  _jd_t_run jdex W0011
  _jd_t_at "$_jd_t_l: jdex work package" "$_jd_t_jw"
  _jd_t_run jdex 31 repos
  _jd_t_at "$_jd_t_l: jdex word search in a category" "$_jd_t_jcat"

  _jd_fx_note "$_jd_t_jw/W0021${_jd_t_sep}teapot.md"
  _jd_t_run jdex teapot
  _jd_t_at "$_jd_t_l: jdex word search finds a work package" "$_jd_t_jw"
  rm -f "$_jd_t_jw/W0021${_jd_t_sep}teapot.md"

  # A folder created from the JDex.
  _jd_t_run jd 31.13
  _jd_t_at "$_jd_t_l: creates an ID from the JDex" "$_jd_t_cat/31.13${_jd_t_sep}from-jdex"
  _jd_t_run jd W0012
  _jd_t_at "$_jd_t_l: creates a work package from the JDex" "$_jd_t_w/W0012~31.11${_jd_t_sep}from-jdex"

  # jd new id. The title is as typed: only the separator changes.
  _jd_t_run jd new id 31 my title
  _jd_t_status "$_jd_t_l: new id, exit status" 0
  _jd_t_at "$_jd_t_l: new id, the folder" "$_jd_t_cat/31.14${_jd_t_sep}my title"
  _jd_t_eq "$_jd_t_l: new id, the note" y \
    "$([ -f "$_jd_t_jcat/31.14${_jd_t_sep}my title.md" ] && printf y)"

  # An extension keeps its space, because the space follows the '+'.
  _jd_t_run jd new id 31.11+ ntfy
  _jd_t_at "$_jd_t_l: new extension, the folder" "$_jd_t_cat/31.11${_jd_t_sep}repos/+ ntfy"
  _jd_t_eq "$_jd_t_l: new extension, the note" y \
    "$([ -f "$_jd_t_jcat/31.11+ ntfy.md" ] && printf y)"
  _jd_t_run jd 31.11+ntfy
  _jd_t_at "$_jd_t_l: finds the extension" "$_jd_t_cat/31.11${_jd_t_sep}repos/+ ntfy"

  # jd new wp, in the area the system has.
  _jd_t_run jd new wp 31.11 kitchen
  _jd_t_status "$_jd_t_l: new wp, exit status" 0
  _jd_t_at "$_jd_t_l: new wp, the folder" "$_jd_t_w/W0013~31.11${_jd_t_sep}kitchen"

  # jd new wp, in a system with no work package area.
  _jd_t_s_build "$_jd_t_sep"
  rm -rf "$_jd_t_w" "$_jd_t_jw"
  _jd_t_run jd new wp 31.11 first
  _jd_t_at "$_jd_t_l: new wp, creates the area" \
    "$_jd_t_sroot/W0000-9999${_jd_t_sep}Work packages/W0011~31.11${_jd_t_sep}first"
  _jd_t_eq "$_jd_t_l: new wp, creates W0003" y \
    "$([ -d "$_jd_t_sroot/W0000-9999${_jd_t_sep}Work packages/W0003~00.03${_jd_t_sep}Template" ] && printf y)"
  _jd_t_run jd new wp 31.11 second
  _jd_t_at "$_jd_t_l: new wp, finds the area and W0003 again" \
    "$_jd_t_sroot/W0000-9999${_jd_t_sep}Work packages/W0012~31.11${_jd_t_sep}second"

  # The link to the ID's own note.
  _jd_t_s_config "\"$_jd_t_sep\"" "$(jq -n --arg p "$_jd_t_sjdex" '{app: "obsidian", path: $p, vault: "V"}')"
  _jd_t_run "$JD_T_BIN" new wp 31.11 linked --dry-run --json
  _jd_t_eq "$_jd_t_l: new wp, the link to the ID's note" "[[31.11${_jd_t_sep}repos]]" \
    "$(printf '%s' "$JD_T_OUT" | jq -r .parentLink)"
  _jd_t_s_config "\"$_jd_t_sep\"" "$(_jd_t_s_path)"

  # The ID template, found by the number of its folder.
  mkdir -p "$_jd_t_cat/31.03${_jd_t_sep}templates"
  printf 'Template for {{NAME}}\n' >"$_jd_t_cat/31.03${_jd_t_sep}templates/ID template.md"
  _jd_t_run jd new id 31.20 templated
  _jd_t_eq "$_jd_t_l: finds the ID template" "Template for 31.20${_jd_t_sep}templated" \
    "$(cat "$_jd_t_jcat/31.20${_jd_t_sep}templated.md" 2>/dev/null)"

  # The archive, 31.09, counts for the next free ID.
  mkdir -p "$_jd_t_jcat/31.09${_jd_t_sep}archive"
  _jd_fx_note "$_jd_t_jcat/31.09${_jd_t_sep}archive/31.40${_jd_t_sep}old.md"
  _jd_t_run jd new id 31 after archive
  _jd_t_at "$_jd_t_l: counts the archive" "$_jd_t_cat/31.41${_jd_t_sep}after archive"

  # jd move journals the ID, not the folder's whole name.
  printf 'x\n' >"$JD_T_TMP/a file.txt"
  _jd_t_run "$JD_T_BIN" move --json "$JD_T_TMP/a file.txt" 31.11
  _jd_t_status "$_jd_t_l: move, exit status" 0
  _jd_t_eq "$_jd_t_l: move, the ID" 31.11 "$(printf '%s' "$JD_T_OUT" | jq -r .id)"
  _jd_t_eq "$_jd_t_l: move, the file" y \
    "$([ -f "$_jd_t_cat/31.11${_jd_t_sep}repos/a file.txt" ] && printf y)"
  printf 'x\n' >"$JD_T_TMP/b.txt"
  _jd_t_run "$JD_T_BIN" move --json "$JD_T_TMP/b.txt" W0011
  _jd_t_eq "$_jd_t_l: move, the W number" W0011 "$(printf '%s' "$JD_T_OUT" | jq -r .id)"
done

# ---------------------------------------- strict lookup, no second folder

# A folder with some other separator is not a match. jd reports it, and
# does not create a second folder with its number.
_jd_t_s_build -
_jd_t_s_config '"-"' "$(_jd_t_s_path)"
mkdir -p "$_jd_t_cat/31.15 spaced" "$_jd_t_cat/31.13 other"

_jd_t_run jd 31.15
_jd_t_status 'strict: another separator is not a match' 1

_jd_t_run jd 31.13
_jd_t_status 'collision: from the JDex, exit status' 1
_jd_t_contains 'collision: from the JDex, names the folder' '31.13 other' "$JD_T_ERR"
_jd_t_eq 'collision: from the JDex, creates nothing' '' \
  "$(find "$_jd_t_cat" -name '31.13-*')"

_jd_t_run "$JD_T_BIN" new id 31.15 mine --json
_jd_t_eq 'collision: new id, the code' folder_exists "$(printf '%s' "$JD_T_OUT" | jq -r .code)"
_jd_t_eq 'collision: new id, creates no note' '' "$(find "$_jd_t_jcat" -name '31.15*')"

mkdir -p "$_jd_t_w/W0013 spaced"
_jd_t_run "$JD_T_BIN" new wp 31.11 mine --json
_jd_t_eq 'collision: new wp, the code' folder_exists "$(printf '%s' "$JD_T_OUT" | jq -r .code)"

printf 'x\n' >"$JD_T_TMP/c.txt"
_jd_t_run "$JD_T_BIN" move --json "$JD_T_TMP/c.txt" 31.13
_jd_t_eq 'collision: move, the code' folder_exists "$(printf '%s' "$JD_T_OUT" | jq -r .code)"
_jd_t_contains 'collision: move, names the folder' '31.13 other' \
  "$(printf '%s' "$JD_T_OUT" | jq -r .path)"
_jd_t_eq 'collision: move, moves nothing' y "$([ -f "$JD_T_TMP/c.txt" ] && printf y)"

# Neither is a file: jd still creates the folder. This is the same with a
# space, the default.
_jd_fx_note "$_jd_t_jcat/31.17-with-file.md"
printf 'x\n' >"$_jd_t_cat/31.17 scan.txt"
_jd_t_run jd 31.17
_jd_t_at 'collision: a file is not one' "$_jd_t_cat/31.17-with-file"

# An extension is not a collision.
_jd_fx_note "$_jd_t_jcat/31.16-plain.md"
mkdir -p "$_jd_t_cat/31.16+ extension"
_jd_t_run jd 31.16
_jd_t_at 'collision: an extension is not one' "$_jd_t_cat/31.16-plain"

# The same with '_', and with the default.
for _jd_t_sep in _ ' '; do
  _jd_t_l="'$_jd_t_sep'"
  _jd_t_s_build "$_jd_t_sep"
  _jd_t_s_config "\"$_jd_t_sep\"" "$(_jd_t_s_path)"
  mkdir -p "$_jd_t_cat/31.15-other" "$_jd_t_cat/31.13-other"
  _jd_t_run jd 31.15
  _jd_t_status "$_jd_t_l: strict, another separator is not a match" 1
  _jd_t_run jd 31.13
  _jd_t_contains "$_jd_t_l: collision, names the folder" '31.13-other' "$JD_T_ERR"
  _jd_t_run "$JD_T_BIN" new id 31.15 mine --json
  _jd_t_eq "$_jd_t_l: collision, new id, the code" folder_exists "$(printf '%s' "$JD_T_OUT" | jq -r .code)"

  # A file with another separator is not an ID, so it uses no number.
  printf 'x\n' >"$_jd_t_cat/31.14-export.csv"
  printf 'x\n' >"$_jd_t_w/W0013-quote.pdf"
  _jd_t_run jd new id 31 mine
  _jd_t_at "$_jd_t_l: new id, a file is not a collision" "$_jd_t_cat/31.14${_jd_t_sep}mine"
  _jd_t_run jd new wp 31.11 mine
  _jd_t_at "$_jd_t_l: new wp, a file is not a collision" "$_jd_t_w/W0013~31.11${_jd_t_sep}mine"
done

# The numbers in an archive count, whatever its separator.
_jd_t_s_build -
_jd_t_s_config '"-"' "$(_jd_t_s_path)"
mkdir -p "$_jd_t_jcat/31.09 archive" "$_jd_t_jw/W0009 archive"
_jd_fx_note "$_jd_t_jcat/31.09 archive/31.40 old.md"
_jd_fx_note "$_jd_t_jw/W0009 archive/W0040 old.md"
_jd_t_run jd new id 31 mine
_jd_t_at 'archive: new id counts it' "$_jd_t_cat/31.41-mine"
_jd_t_run jd new wp 31.11 mine
_jd_t_at 'archive: new wp counts it' "$_jd_t_w/W0041~31.11-mine"

# An extension of an ID whose folder has another separator. The dry run
# gives the same error.
mv "$_jd_t_cat/31.11-repos" "$_jd_t_cat/31.11 repos"
for _jd_t_v in --dry-run --json; do
  _jd_t_run "$JD_T_BIN" new id 31.11+ ntfy --json "$_jd_t_v"
  _jd_t_eq "extension $_jd_t_v: the code" folder_exists "$(printf '%s' "$JD_T_OUT" | jq -r .code)"
  _jd_t_contains "extension $_jd_t_v: names the folder" '31.11 repos' "$(printf '%s' "$JD_T_OUT" | jq -r .path)"
done
_jd_t_eq 'extension: creates no note' '' "$(find "$_jd_t_jcat" -name '31.11+*')"

# jd does not create a second W0003. The one that 'jd new wp' made above
# has the system's separator, so it is replaced.
rm -rf "$_jd_t_w/W0003~00.03-Template"
mkdir -p "$_jd_t_w/W0003 Template"
_jd_t_run "$JD_T_BIN" new wp 31.11 mine --json
_jd_t_eq 'W0003: the code' folder_exists "$(printf '%s' "$JD_T_OUT" | jq -r .code)"
_jd_t_eq 'W0003: creates no second one' '' "$(find "$_jd_t_w" -name 'W0003~*')"

# The default, in cases where jd creates no second folder: nothing
# changes for a system with no separator.
_jd_t_s_build ' '
_jd_t_s_config '' "$(_jd_t_s_path)"
mv "$_jd_t_cat/31.11 repos" "$_jd_t_cat/31.11-repos"
_jd_t_run "$JD_T_BIN" new id 31.11+ ntfy --no-folder
_jd_t_status 'default: an extension with --no-folder requires no folder' 0
mkdir -p "$_jd_t_cat/31.13+ ntfy"
_jd_t_run "$JD_T_BIN" new id 31.13+ ntfy --json
_jd_t_eq 'default: an extension beside an ID with no folder is found' folder_exists \
  "$(printf '%s' "$JD_T_OUT" | jq -r .code)"
printf 'x\n' >"$_jd_t_cat/31.14~bak"
_jd_t_run jd new id 31 mine
_jd_t_at "default: a file with '~' is not an ID" "$_jd_t_cat/31.14 mine"

# A broken symlink with another separator, such as a folder on a volume
# that is not mounted, still uses its number.
_jd_t_s_build -
_jd_t_s_config '"-"' "$(_jd_t_s_path)"
ln -s "$JD_T_TMP/not mounted" "$_jd_t_cat/31.14 offline"
_jd_t_run "$JD_T_BIN" new id 31 mine --json
_jd_t_eq 'broken symlink: the code' folder_exists "$(printf '%s' "$JD_T_OUT" | jq -r .code)"

ln -s "$JD_T_TMP/not mounted" "$_jd_t_cat/31.13 offline"
_jd_t_run jd 31.13
_jd_t_contains 'broken symlink: jd reports it' '31.13 offline is a symlink' "$JD_T_ERR"

# jd move prints the same reason as its JSON when the category has
# another separator too.
mv "$_jd_t_cat/31.11-repos" "$_jd_t_cat/31.11 repos"
mv "$_jd_t_cat" "$_jd_t_area/31 code"
printf 'x\n' >"$JD_T_TMP/d.txt"
_jd_t_run "$JD_T_BIN" move --json "$JD_T_TMP/d.txt" 31.13
_jd_t_eq 'move, other category: the code' no_category "$(printf '%s' "$JD_T_OUT" | jq -r .code)"
_jd_t_run "$JD_T_BIN" move --json "$JD_T_TMP/d.txt" 31.11
_jd_t_eq 'move, other category and ID: the code' folder_exists "$(printf '%s' "$JD_T_OUT" | jq -r .code)"
_jd_t_eq 'move, other category and ID: stderr and JSON agree' \
  "jd: $(printf '%s' "$JD_T_OUT" | jq -r .message)" "$JD_T_ERR"

# The program always runs in bash, so call the check in this shell too.
# zsh reads "$id[" as an array.
_jd_t_s_build -
mv "$_jd_t_cat/31.12-notes" "$_jd_t_cat/31.13 other"
_jd_t_libs
_JD_SEP=-
_jd_t_eq 'in this shell: finds the folder' "$_jd_t_cat/31.13 other" \
  "$(_jd_nav_taken "$_jd_t_cat" 1 d 31.13)"
_JD_JDEX_KIND=nested
_JD_JDEX_PATH=$_jd_t_sjdex
_jd_t_run _jd_nav_make_id "$_jd_t_sroot" '' 31.13
_jd_t_contains 'in this shell: names the folder' '31.13 other' "$JD_T_ERR"

# ------------------------------------------------------ nested or flat

# A nested JDex with one note in its root is nested, not flat.
_jd_t_s_build -
_jd_fx_note "$_jd_t_sjdex/00.00-index.md"
_jd_t_run jd new id 31 nested
_jd_t_eq 'nested: a note in the root does not make it flat' y \
  "$([ -f "$_jd_t_jcat/31.14-nested.md" ] && printf y)"

# The same when its area folders have a space.
_jd_t_s_build -
mv "$_jd_t_jarea" "$_jd_t_sjdex/30-39 dev"
_jd_fx_note "$_jd_t_sjdex/00.00-index.md"
_jd_t_run jd new id 31.50 mine
_jd_t_eq 'nested: area folders with a space do not make it flat' y \
  "$([ -f "$_jd_t_sjdex/30-39 dev/31-code/31.50-mine.md" ] && printf y)"

# The same with '_' for the system and '-' for the area folders.
_jd_t_s_build _
_jd_t_s_config '"_"' "$(_jd_t_s_path)"
mv "$_jd_t_jarea" "$_jd_t_sjdex/30-39-dev"
_jd_fx_note "$_jd_t_sjdex/00.00-index.md"
_jd_t_run jd new id 31.50 mine
_jd_t_eq "nested: area folders with '-' do not make it flat" y \
  "$([ -f "$_jd_t_sjdex/30-39-dev/31_code/31.50_mine.md" ] && printf y)"
_jd_t_s_config '"-"' "$(_jd_t_s_path)"

# The same when the title of the only area starts with a digit.
for _jd_t_sep in - _; do
  _jd_t_s_build "$_jd_t_sep"
  _jd_t_s_config "\"$_jd_t_sep\"" "$(_jd_t_s_path)"
  mv "$_jd_t_jarea" "$_jd_t_sjdex/30-39${_jd_t_sep}3d-printing"
  _jd_fx_note "$_jd_t_sjdex/00.00${_jd_t_sep}index.md"
  _jd_t_run jdex 31.11
  _jd_t_at "nested '$_jd_t_sep': an area title can start with a digit" \
    "$_jd_t_sjdex/30-39${_jd_t_sep}3d-printing/31${_jd_t_sep}code"
done
_jd_t_s_config '"-"' "$(_jd_t_s_path)"

# A flat JDex whose IDs are folders that contain their own note.
_jd_t_s_build -
rm -rf "$_jd_t_sjdex"
mkdir -p "$_jd_t_sjdex/31.11-repos"
mv "$_jd_t_cat/31.12-notes" "$_jd_t_cat/31.10-notes"
_jd_fx_note "$_jd_t_sjdex/31.11-repos/31.11-repos.md"
_jd_t_run jd new id 31 flat
_jd_t_eq 'flat: the note is in the root' y "$([ -f "$_jd_t_sjdex/31.12-flat.md" ] && printf y)"
_jd_t_run jdex 31.12
_jd_t_at 'flat: finds the ID' "$_jd_t_sjdex"

# A folder that is named with a date is not an area folder, so the JDex is
# still flat.
for _jd_t_sep in - _ ' '; do
  _jd_t_s_config "\"$_jd_t_sep\"" "$(_jd_t_s_path)"
  mkdir -p "$_jd_t_sjdex/10-11-2024-trip" "$_jd_t_sjdex/10-11-24-trip" "$_jd_t_sjdex/20-24-plan"
  [ "$_jd_t_sep" = ' ' ] || rmdir "$_jd_t_sjdex/20-24-plan"
  _jd_fx_note "$_jd_t_sjdex/32.11${_jd_t_sep}flat.md"
  _jd_t_run jdex 32.11
  _jd_t_at "flat '$_jd_t_sep': a date is not an area" "$_jd_t_sjdex"
done

# ---------------------------------------------------------------- Bear

_jd_t_bear="$_jd_t_s/bear"
mkdir -p "$_jd_t_bear"
cat >"$_jd_t_bear/bearcli" <<EOF
#!/bin/sh
d='$_jd_t_bear'
case \$1 in
  tags) cat "\$d/tags.json" ;;
  list) cat "\$d/notes.json" ;;
  app) printf '%s\n' "\$3" >>"\$d/opened" ;;
  create) cat >"\$d/created"; printf '{"id":"NEW"}\n' ;;
esac
EOF
chmod +x "$_jd_t_bear/bearcli"
JD_BEARCLI="$_jd_t_bear/bearcli"
export JD_BEARCLI

for _jd_t_sep in - _; do
  _jd_t_l="Bear '$_jd_t_sep'"
  rm -f "$_jd_t_bear/opened" "$_jd_t_bear/created"
  jq -n --arg s "$_jd_t_sep" '[
    {tag: "#30-39\($s)dev#"}, {tag: "#30-39\($s)dev/31\($s)code#"},
    {tag: "#W0000-9999\($s)work#"}]' >"$_jd_t_bear/tags.json"
  jq -n --arg s "$_jd_t_sep" '[
    {id: "N1", title: "31.11\($s)repos", location: "notes", tags: ["#30-39\($s)dev/31\($s)code#"]},
    {id: "N2", title: "W0030\($s)kettle", location: "notes", tags: ["#W0000-9999\($s)work#"]}]' \
    >"$_jd_t_bear/notes.json"
  _jd_t_s_build "$_jd_t_sep"
  _jd_t_s_config "\"$_jd_t_sep\"" '{"app": "bear"}'

  _jd_t_run jdex 31.11
  _jd_t_eq "$_jd_t_l: opens the ID" N1 "$(tail -n 1 "$_jd_t_bear/opened" 2>/dev/null)"
  _jd_t_run jdex W0030
  _jd_t_eq "$_jd_t_l: opens the work package" N2 "$(tail -n 1 "$_jd_t_bear/opened" 2>/dev/null)"
  rm -f "$_jd_t_bear/opened"
  _jd_t_run jdex kettle
  _jd_t_eq "$_jd_t_l: word search finds the work package" N2 "$(tail -n 1 "$_jd_t_bear/opened" 2>/dev/null)"
  rm -f "$_jd_t_bear/opened"
  _jd_t_run jdex 31 repos
  _jd_t_eq "$_jd_t_l: word search in a category" N1 "$(tail -n 1 "$_jd_t_bear/opened" 2>/dev/null)"
  _jd_t_run jd new id 31.30 title
  _jd_t_eq "$_jd_t_l: new id, the title" "# 31.30${_jd_t_sep}title" "$(head -n 1 "$_jd_t_bear/created" 2>/dev/null)"
  _jd_t_eq "$_jd_t_l: new id, the tag" "#30-39${_jd_t_sep}dev/31${_jd_t_sep}code#" \
    "$(sed -n 2p "$_jd_t_bear/created" 2>/dev/null)"
done

# ---------------------------------------------------------- the value

_jd_t_s_build -

# No field, null and a space are the default.
for _jd_t_v in '' null '" "'; do
  _jd_t_s_config "$_jd_t_v" "$(_jd_t_s_path)"
  _jd_t_run jd
  _jd_t_status "default: separator ${_jd_t_v:-not set}, exit status" 0
  _jd_t_run jd 32
  _jd_t_status "default: separator ${_jd_t_v:-not set}, '-' is not a match" 1
done

for _jd_t_v in '""' '"--"' '" - "' '"*"' '"."' '"/"' '"+"' '"~"' '"1"' 'false' '1' '["-"]'; do
  _jd_t_s_config "$_jd_t_v" "$(_jd_t_s_path)"
  _jd_t_run jd 31
  _jd_t_status "bad value $_jd_t_v: exit status" 1
  _jd_t_contains "bad value $_jd_t_v: prints it" "separator $_jd_t_v" "$JD_T_ERR"
done
_jd_t_contains 'bad value: names the system' S40 "$JD_T_ERR"
_jd_t_run jd new id 31 nothing
_jd_t_status 'bad value: jd new exits' 1
_jd_t_eq 'bad value: jd new creates nothing' '' "$(find "$_jd_t_s" -name '*nothing*')"

# The other system in the same config still works.
_jd_t_run p76
_jd_t_status 'bad value: another system still works' 0
_jd_t_run jd paths
_jd_t_status 'bad value: jd paths still works' 0

# The one system has no sys, so jd names it by its place in the config.
jq 'del(.systems[1], .systems[0].sys) | .systems[0].separator = "-"' "$_jd_t_scfg" >"$_jd_t_s/nosys.json"
_jd_t_load "$_jd_t_s/nosys.json"
_jd_t_run jd 31
_jd_t_at 'no sys: reads the separator' "$_jd_t_cat"

# ---------------------------------------------------------- jd upgrade

# No release has '-' in its names, so jd cannot compare them.
_jd_t_s_config '"-"' "$(_jd_t_s_path)"
_jd_t_run "$JD_T_BIN" upgrade --dry-run --json
_jd_t_status "upgrade '-': exit status" 1
_jd_t_eq "upgrade '-': the code" separator_unsupported "$(printf '%s' "$JD_T_OUT" | jq -r .code)"

_jd_t_run "$JD_T_BIN" upgrade --json
_jd_t_eq "upgrade '-', no --dry-run: the same code" separator_unsupported "$(printf '%s' "$JD_T_OUT" | jq -r .code)"

# The same install of the test history, with ' ' and with '_'. The two
# lists must be the same, but for the separator.
JD_UPGRADE_HISTORY="$JD_T_REPO/test/fixtures/upgrade-history.json"
export JD_UPGRADE_HISTORY
_jd_t_s_upgrade() {
  rm -rf "$_jd_t_sroot" "$_jd_t_sjdex"
  _jd_t_c="$_jd_t_sroot/10-19${1}Life admin/11${1}Alpha"
  mkdir -p "$_jd_t_sroot/00-09${1}System area/00${1}System category/00.00${1}Index" \
    "$_jd_t_c/11.00${1}Index for 11" "$_jd_t_c/11.11${1}Apples" "$_jd_t_c/11.12${1}Bananas" \
    "$_jd_t_c/11.13${1}cherry trees" "$_jd_t_c/11.21${1}One" "$_jd_t_c/11.22${1}Two" \
    "$_jd_t_c/11.41${1}Old thing" "$_jd_t_sroot/10-19${1}Life admin/12${1}Beta/12.11${1}Moves away" \
    "$_jd_t_sroot/10-19${1}Life admin/13${1}Gamma/13.12${1}Stays" "$_jd_t_sjdex/10-19${1}Life admin/11${1}Alpha"
  _jd_fx_note "$_jd_t_sjdex/10-19${1}Life admin/11${1}Alpha/11.13${1}Cherries.md"
  _jd_fx_note "$_jd_t_sjdex/10-19${1}Life admin/11${1}Alpha/11.11+OPS1 Ops for apples.md"
  printf '%s\n' '{"schema":1,"system":"las","release":"2024-01-01","created":"2024-01-02","settings":{"useEmoji":false,"useHeaderSquare":false,"casing":"preserve","spaceHandling":"preserve"}}' \
    >"$_jd_t_sroot/00-09${1}System area/00${1}System category/00.00${1}Index/VERSION.json"
  _jd_t_s_config "\"$1\"" "$(_jd_t_s_path)"
  _jd_t_run "$JD_T_BIN" upgrade --dry-run --json
}
_jd_t_s_items() { printf '%s' "$JD_T_OUT" | jq -c '.items[] | [.op, .id, .state, .reason, .folderState, .noteState]'; }
_jd_t_s_upgrade ' '
_jd_t_uspace=$(_jd_t_s_items)
_jd_t_s_upgrade _
_jd_t_status "upgrade '_': exit status" 0
_jd_t_contains "upgrade '_': finds VERSION.json" VERSION.json "$(printf '%s' "$JD_T_OUT" | jq -r .release.source)"
_jd_t_eq "upgrade '_': the same list as with a space" "$_jd_t_uspace" "$(_jd_t_s_items)"
_jd_t_eq "upgrade '_': the list is not empty" y "$([ -n "$_jd_t_uspace" ] && printf y)"
_jd_t_eq "upgrade '_': a new name has the separator" '' \
  "$(printf '%s' "$JD_T_OUT" | jq -r '.items[].name // empty' | grep -E '^[0-9.-]+ ')"

# A JDex note with no folder can be an extension, which has a space. It
# is still found with '_'.
_jd_t_eq "upgrade '_': finds a note that is an extension" ask \
  "$(printf '%s' "$JD_T_OUT" | jq -r '.items[] | select(.op == "removeNote") | .state')"

# So is one that has the separator.
_jd_t_d="$_jd_t_sjdex/10-19_Life admin/11_Alpha"
mv "$_jd_t_d/11.11+OPS1 Ops for apples.md" "$_jd_t_d/11.11+OPS1_Ops for apples.md"
_jd_t_run "$JD_T_BIN" upgrade --dry-run --json
_jd_t_eq "upgrade '_': finds that note with the separator" ask \
  "$(printf '%s' "$JD_T_OUT" | jq -r '.items[] | select(.op == "removeNote") | .state')"

# The version file of an older install is in 11.02.
mv "$_jd_t_sroot/00-09_System area/00_System category/00.00_Index/VERSION.json" "$JD_T_TMP/VERSION.json"
mkdir -p "$_jd_t_c/11.02_Version"
printf 'Downloaded: 2024-01-01\n' >"$_jd_t_c/11.02_Version/version.txt"
_jd_t_run "$JD_T_BIN" upgrade --dry-run --json
_jd_t_contains "upgrade '_': finds the version file in 11.02" 11.02/version.txt \
  "$(printf '%s' "$JD_T_OUT" | jq -r .release.source)"

# With no VERSION.json, jd reads the style from the names. The separator
# is not part of the style: these names are camelCase.
_jd_t_c="$_jd_t_s/camel/10-19_LifeAdmin"
mkdir -p "$_jd_t_c/11_Alpha/11.13_Cherries" "$_jd_t_c/11_Alpha/11.41_OldThing" \
  "$_jd_t_c/11_Alpha/11.11_Apples" "$_jd_t_c/12_Beta/12.11_MovesAway" "$_jd_t_c/13_Gamma/13.12_Stays"
jq -n --arg root "$_jd_t_s/camel" '{version: 2, systems: [{sys: "S40", title: "T", root: $root, separator: "_"}]}' \
  >"$_jd_t_s/camel.json"
_jd_t_load "$_jd_t_s/camel.json"
_jd_t_run "$JD_T_BIN" upgrade --dry-run --json --from 2024-01-01
_jd_t_camel=$(printf '%s' "$JD_T_OUT" | jq -r '.items[].name // empty')
_jd_t_contains "upgrade '_', camelCase: a new name" '11.13_CherryTrees' "$_jd_t_camel"

_jd_t_summary
