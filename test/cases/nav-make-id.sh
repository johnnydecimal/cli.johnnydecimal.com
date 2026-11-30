# SPDX-License-Identifier: MIT
# nav-make-id.sh - an ID in the JDex but not in the filesystem
#
# 1.1.0 added this: run jd with an ID that has a JDex entry but no
# folder, and jd creates the folder, named from the JDex entry, then cds
# to it. 2.4.0 does the same for a work package, in the W0000-9999 area.
#
# These tests write to the fixture tree, so this case file is on its own
# and calls _jd_fx_reset when it has finished creating folders.

[ -n "${JD_T_REPO-}" ] || {
  printf 'test: run the suite with test/run.sh, not this file\n' >&2
  exit 2
}

. "$JD_T_REPO/test/lib/harness.sh"
. "$JD_T_REPO/test/lib/fixtures.sh"

_jd_fx_build
_jd_fx_config_two "$JD_T_TMP/two.json"
_jd_t_load "$JD_T_TMP/two.json"

# 19.99 is in the JDex. Category 19 has no folder, so there is no folder
# to create it in, and jd must exit with an error.
_jd_t_run jd 19.99
_jd_t_status 'create id: no category folder is an error' 1
_jd_t_contains 'create id: prints that the category is missing' \
  'the JDex has 19.99 but there is no folder for category 19' "$JD_T_ERR"
_jd_t_at 'create id: no category folder, so the directory does not change' "$JD_T_TMP"

# P76 has no jdex, so there is nothing to read a name from.
_jd_t_run p76 39.99
_jd_t_status 'create id: no jdex, so no match' 1
_jd_t_contains 'create id: falls back to the normal no-match error' \
  'no match for 39.99' "$JD_T_ERR"

# 12.99 is in the JDex, and category 12 has a folder.
_jd_t_run jd 12.99
_jd_t_status 'create id: exit status' 0
_jd_t_at 'create id: cds to the folder it created' \
  "$JD_FX_ROOT/10-19 Area one/12 Category twelve/12.99 Made by jd"
_jd_t_contains 'create id: prints what it created' \
  'jd: created 12.99 Made by jd from the JDex' "$JD_T_ERR"
if [ -d "$JD_FX_ROOT/10-19 Area one/12 Category twelve/12.99 Made by jd" ]; then
  _jd_t_ok 'create id: the folder is really there'
else
  _jd_t_bad 'create id: the folder is really there' 'a directory' 'nothing'
fi

# The second time round the folder exists, so it is a plain match and
# nothing is created or printed.
_jd_t_run jd 12.99
_jd_t_at 'create id: the second time it is just a match' \
  "$JD_FX_ROOT/10-19 Area one/12 Category twelve/12.99 Made by jd"
_jd_t_eq 'create id: the second time it prints nothing' '' "$JD_T_ERR"

_jd_fx_reset

# ------------------------------------------------------- work packages
#
# 2.4.0 added this. A work package is always in the W0000-9999 area, so
# that is where jd creates its folder. 2.4.1 finds that area by the
# start of its number, not by its whole name.

# The filesystem has no W0000-9999 folder, so there is no folder to
# create it in.
rm -rf "$JD_FX_ROOT/W0000-9999 Work packages"
_jd_t_run jd W0300
_jd_t_status 'create wp: no work package area is an error' 1
_jd_t_contains 'create wp: prints that the area is missing' \
  'the JDex has W0300 but there is no folder for the W0000-9999 work package area' \
  "$JD_T_ERR"
_jd_t_at 'create wp: no work package area, so the directory does not change' "$JD_T_TMP"
_jd_fx_reset

# P76 has no jdex, so there is nothing to read a name from.
_jd_t_run p76 W0300
_jd_t_status 'create wp: no jdex, so no match' 1
_jd_t_contains 'create wp: falls back to the normal no-match error' \
  'no match for W0300' "$JD_T_ERR"

# W0300 is in the JDex and the W0000-9999 folder is there. The name
# contains a '~', and so does the folder name.
_jd_t_run jd W0300
_jd_t_status 'create wp: exit status' 0
_jd_t_at 'create wp: cds to the folder it created' \
  "$JD_FX_ROOT/W0000-9999 Work packages/W0300~21.35 Made by jd"
_jd_t_contains 'create wp: prints what it created' \
  'jd: created W0300~21.35 Made by jd from the JDex' "$JD_T_ERR"
if [ -d "$JD_FX_ROOT/W0000-9999 Work packages/W0300~21.35 Made by jd" ]; then
  _jd_t_ok 'create wp: the folder is really there'
else
  _jd_t_bad 'create wp: the folder is really there' 'a directory' 'nothing'
fi

# The second time round the folder exists, so it is a plain match and
# nothing is created or printed.
_jd_t_run jd W0300
_jd_t_at 'create wp: the second time it is just a match' \
  "$JD_FX_ROOT/W0000-9999 Work packages/W0300~21.35 Made by jd"
_jd_t_eq 'create wp: the second time it prints nothing' '' "$JD_T_ERR"

# A lowercase number finds the same JDex entry, and the folder has the
# name of the JDex entry.
_jd_fx_reset
_jd_t_run jd w0300
_jd_t_at 'create wp: a lowercase number creates the same folder' \
  "$JD_FX_ROOT/W0000-9999 Work packages/W0300~21.35 Made by jd"

# Only the start of the area number is matched, so a renamed area still
# works. This one has no '-9999' and a different title.
_jd_fx_reset
mv "$JD_FX_ROOT/W0000-9999 Work packages" "$JD_FX_ROOT/W0000 My work"
_jd_t_run jd W0300
_jd_t_at 'create wp: a renamed work package area still works' \
  "$JD_FX_ROOT/W0000 My work/W0300~21.35 Made by jd"
_jd_fx_reset

# The JDex already contains the entry, so 'jdex W0300' is a plain match.
# jd creates no folder in the filesystem.
_jd_t_run jdex W0300
_jd_t_status 'create wp: jdex mode exit status' 0
_jd_t_at 'create wp: jdex mode cds to the note folder' \
  "$JD_FX_JDEX/W0000-9999 Work packages"
if [ -d "$JD_FX_ROOT/W0000-9999 Work packages/W0300~21.35 Made by jd" ]; then
  _jd_t_bad 'create wp: jdex mode creates no folder' 'nothing' 'a directory'
else
  _jd_t_ok 'create wp: jdex mode creates no folder'
fi

_jd_fx_reset

# ------------------------------------------- a '+ name' folder in an ID
#
# The JDex has the entry '12.11+ Made by jd' but 12.11 contains no
# '+ Made by jd', so jd creates that folder, named from the JDex entry.

_jd_t_cat11="$JD_FX_ROOT/10-19 Area one/11 Category eleven"
_jd_t_cat12="$JD_FX_ROOT/10-19 Area one/12 Category twelve"
_jd_t_jcat11="$JD_FX_JDEX/10-19 Area one/11 Category eleven"
_jd_t_jcat12="$JD_FX_JDEX/10-19 Area one/12 Category twelve"

# The note is beside the ID's note.
_jd_fx_note "$_jd_t_jcat12/12.11+ Made by jd.md"
_jd_t_run jd 12.11+ made by jd
_jd_t_status 'create plus: exit status' 0
_jd_t_at 'create plus: cds to the folder it created' \
  "$_jd_t_cat12/12.11 Another thing/+ Made by jd"
_jd_t_eq 'create plus: prints what it created' \
  'jd: created + Made by jd in 12.11 Another thing from the JDex' "$JD_T_ERR"

# The second time round the folder exists, so it is a plain match.
_jd_t_run jd 12.11+made by jd
_jd_t_at 'create plus: the second time it is just a match' \
  "$_jd_t_cat12/12.11 Another thing/+ Made by jd"
_jd_t_eq 'create plus: the second time it prints nothing' '' "$JD_T_ERR"

# The note is inside the ID's folder, as the Obsidian 'Folder notes'
# plugin keeps it.
mkdir -p "$_jd_t_jcat11/11.12 Second ID"
_jd_fx_note "$_jd_t_jcat11/11.12 Second ID/11.12+ Inside.md"
_jd_t_run jd 11.12+ inside
_jd_t_at 'create plus: a note inside the ID folder' \
  "$_jd_t_cat11/11.12 Second ID/+ Inside"

# 12.99 has no folder. jd creates it from the JDex, then '+ Child'.
_jd_fx_note "$_jd_t_jcat12/12.99+ Child.md"
_jd_t_run jd 12.99+ child
_jd_t_status 'create plus: no ID folder, exit status' 0
_jd_t_at 'create plus: no ID folder, creates both' \
  "$_jd_t_cat12/12.99 Made by jd/+ Child"
_jd_t_contains 'create plus: no ID folder, prints the ID it created' \
  'jd: created 12.99 Made by jd from the JDex' "$JD_T_ERR"

# A work package.
_jd_fx_note "$JD_FX_JDEX/W0000-9999 Work packages/W0189+ Notes.md"
_jd_t_run jd w0189+ notes
_jd_t_at 'create plus: in a work package' \
  "$JD_FX_ROOT/10-19 Area one/W0189 Work package one/+ Notes"

# The extend-the-end '11.11+ Extension' is a folder beside the ID, so
# the word search finds it and jd creates nothing.
_jd_fx_note "$_jd_t_jcat11/11.11+ Extension.md"
_jd_t_run jd 11.11+ extension
_jd_t_at 'create plus: a folder beside the ID is a match' \
  "$_jd_t_cat11/11.11+ Extension"
_jd_t_lacks 'create plus: a folder beside the ID, creates nothing' 'created' "$JD_T_ERR"

# No JDex entry, so the error is as before.
_jd_t_run jd 12.11+ nothing
_jd_t_status 'create plus: no JDex entry is an error' 1
_jd_t_eq 'create plus: no JDex entry names the folder that is not there' \
  "jd: 12.11 contains no folder '+ nothing'" "$JD_T_ERR"

# P76 has no JDex.
_jd_t_run p76 31.11+ pear
_jd_t_status 'create plus: no jdex, so no match' 1

_jd_fx_reset

# ------------------------------------------------------------- symlinks
#
# An ID or a category folder can be a symlink to a folder elsewhere.
# jd must find it, and must not create a second folder beside it from
# the JDex.

_jd_t_cat12="$JD_FX_ROOT/10-19 Area one/12 Category twelve"
_jd_t_away="$JD_T_TMP/elsewhere"
mkdir -p "$_jd_t_away/12.99 Somewhere else" "$_jd_t_away/19 Category nineteen"

# The symlink has the JDex entry's name.
ln -s "$_jd_t_away/12.99 Somewhere else" "$_jd_t_cat12/12.99 Made by jd"
_jd_t_run jd 12.99
_jd_t_status 'symlink: an ID folder that is a symlink, exit status' 0
_jd_t_at 'symlink: cds to the symlink' "$_jd_t_cat12/12.99 Made by jd"
_jd_t_lacks 'symlink: creates nothing' 'created' "$JD_T_ERR"
rm -- "$_jd_t_cat12/12.99 Made by jd"

# The symlink has another name.
ln -s "$_jd_t_away/12.99 Somewhere else" "$_jd_t_cat12/12.99 Linked folder"
_jd_t_run jd 12.99
_jd_t_at 'symlink: another name, cds to the symlink' "$_jd_t_cat12/12.99 Linked folder"
_jd_t_lacks 'symlink: another name, creates nothing' 'created' "$JD_T_ERR"
if [ -e "$_jd_t_cat12/12.99 Made by jd" ]; then
  _jd_t_bad 'symlink: no second folder from the JDex' 'nothing' 'a folder'
else
  _jd_t_ok 'symlink: no second folder from the JDex'
fi

# jd move puts the file in the folder the symlink points to.
printf 'x\n' >"$JD_T_TMP/moved.txt"
_jd_t_run jd move "$JD_T_TMP/moved.txt" 12.99
_jd_t_status 'symlink: jd move into a symlinked ID, exit status' 0
if [ -f "$_jd_t_away/12.99 Somewhere else/moved.txt" ]; then
  _jd_t_ok 'symlink: jd move puts the file in the folder the symlink points to'
else
  _jd_t_bad 'symlink: jd move puts the file in the folder the symlink points to' \
    'moved.txt there' "$(ls "$_jd_t_away/12.99 Somewhere else")"
fi

# A category that is a symlink: jd creates the ID inside it.
ln -s "$_jd_t_away/19 Category nineteen" "$JD_FX_ROOT/10-19 Area one/19 Category nineteen"
_jd_t_run jd 19.99
_jd_t_status 'symlink: a category that is a symlink, exit status' 0
if [ -d "$_jd_t_away/19 Category nineteen/19.99 No category" ]; then
  _jd_t_ok 'symlink: creates the ID in the symlinked category'
else
  _jd_t_bad 'symlink: creates the ID in the symlinked category' 'a directory' 'nothing'
fi

rm -rf "$JD_FX_ROOT/10-19 Area one/19 Category nineteen"

# A symlink whose target does not exist, such as a folder on a volume
# that is not mounted. jd must print that, and create nothing.
rm -f -- "$_jd_t_cat12/12.99 Linked folder"
ln -s "$JD_T_TMP/not-mounted/12.99 Gone" "$_jd_t_cat12/12.99 Linked folder"
_jd_t_run jd 12.99
_jd_t_status 'broken symlink: exit status' 1
_jd_t_contains 'broken symlink: prints that the target does not exist' \
  "12.99 Linked folder is a symlink to $JD_T_TMP/not-mounted/12.99 Gone, which does not exist" \
  "$JD_T_ERR"
_jd_t_lacks 'broken symlink: creates nothing' 'created' "$JD_T_ERR"
if [ -e "$_jd_t_cat12/12.99 Made by jd" ]; then
  _jd_t_bad 'broken symlink: no second folder from the JDex' 'nothing' 'a folder'
else
  _jd_t_ok 'broken symlink: no second folder from the JDex'
fi
printf 'x\n' >"$JD_T_TMP/moved.txt"
_jd_t_run jd move "$JD_T_TMP/moved.txt" 12.99
_jd_t_status 'broken symlink: jd move exit status' 1
rm -- "$_jd_t_cat12/12.99 Linked folder"

rm -rf "$_jd_t_away" "$JD_T_TMP/moved.txt"
_jd_fx_reset

_jd_t_summary
