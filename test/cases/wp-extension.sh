# SPDX-License-Identifier: MIT
# wp-extension.sh - a work package number does not match its extensions
#
# 'W0212~21.35+ Title' and 'W0212~21.35) Title' are children of
# 'W0212~21.35 Kettle rebuild'. 'jd W0212' finds only the work package,
# in the same way that 'jd 11.11' does not find '11.11+ Extension'.
# The Bear JDex has the same test in bear.sh.

[ -n "${JD_T_REPO-}" ] || {
  printf 'test: run the suite with test/run.sh, not this file\n' >&2
  exit 2
}

. "$JD_T_REPO/test/lib/harness.sh"
. "$JD_T_REPO/test/lib/fixtures.sh"

_jd_fx_build
_jd_fx_config_two "$JD_T_TMP/two.json"
_jd_t_load "$JD_T_TMP/two.json"

_jd_t_wp="$JD_FX_ROOT/20-29 Area two/W0212~21.35 Kettle rebuild"
_jd_t_fw="$JD_FX_ROOT/W0000-9999 Work packages"
_jd_t_jw="$JD_FX_JDEX/W0000-9999 Work packages"

mkdir -p "$_jd_t_wp/+ notes" \
  "$JD_FX_ROOT/20-29 Area two/W0212~21.35+ Child" \
  "$JD_FX_ROOT/20-29 Area two/W0212~21.35) Child" \
  "$JD_FX_ROOT/20-29 Area two/W0213~21.35 C++ (and C) notes"
_jd_fx_note "$JD_FX_JDEX/20-29 Area two/W0212~21.35+ Child.md"
_jd_fx_note "$JD_FX_JDEX/20-29 Area two/W0212~21.35) Child.md"

# ------------------------------------------------------- the filesystem

_jd_t_run jd W0212
_jd_t_status 'jd: exit status' 0
_jd_t_at 'jd: finds only the work package' "$_jd_t_wp"
_jd_t_run jd w0212
_jd_t_at 'jd: ignores case' "$_jd_t_wp"

# The + and the ) count only directly after the ID.
_jd_t_run jd W0213
_jd_t_at 'jd: a title can contain + and )' \
  "$JD_FX_ROOT/20-29 Area two/W0213~21.35 C++ (and C) notes"

_jd_t_run jd W0212+ notes
_jd_t_at 'jd: a + name folder in the work package' "$_jd_t_wp/+ notes"

printf 'x\n' >"$JD_T_TMP/a file.txt"
_jd_t_run "$JD_T_BIN" move "$JD_T_TMP/a file.txt" W0212
_jd_t_status 'move: exit status' 0
_jd_t_eq 'move: into the work package' y "$([ -f "$_jd_t_wp/a file.txt" ] && printf y)"

# ------------------------------------------------------------- the JDex

_jd_t_run jdex W0212
_jd_t_status 'jdex: nested, exit status' 0
_jd_t_at 'jdex: nested, finds only the note' "$JD_FX_JDEX/20-29 Area two"

_jd_t_flat="$JD_T_TMP/flat jdex"
mkdir -p "$_jd_t_flat/W0000-9999 Work packages"
# jd reads the JDex as flat because of the ID note in its root.
for _jd_t_flatnote in '21.35 Some title' 'W0212~21.35 Kettle rebuild' 'W0212~21.35+ Child' \
  'W0000-9999 Work packages/W0300~21.35 Made by jd' \
  'W0000-9999 Work packages/W0300~21.35) Child'; do
  _jd_fx_note "$_jd_t_flat/$_jd_t_flatnote.md"
done
_jd_t_nested=$JD_FX_JDEX
JD_FX_JDEX=$_jd_t_flat
_jd_fx_config_two "$JD_T_TMP/flat.json"
JD_FX_JDEX=$_jd_t_nested
_jd_t_load "$JD_T_TMP/flat.json"

_jd_t_run jdex W0212
_jd_t_at 'jdex: flat, in the root' "$_jd_t_flat"
_jd_t_run jdex W0300
_jd_t_at 'jdex: flat, in the W0000 folder' "$_jd_t_flat/W0000-9999 Work packages"

# --------------------------------------------- only the extension exists

# The extension's folder is not the work package's folder, so jd creates
# that from the JDex. A broken symlink with the extension's name does not
# prevent it.
_jd_t_load "$JD_T_TMP/two.json"
mkdir -p "$_jd_t_fw/W0300~21.35+ Child"
ln -s "$JD_T_TMP/nowhere" "$_jd_t_fw/W0300~21.35) Child"
_jd_t_run jd W0300
_jd_t_status 'create: exit status' 0
_jd_t_at 'create: beside its extension' "$_jd_t_fw/W0300~21.35 Made by jd"

# The same for a move. The file does not go into the extension.
_jd_fx_note "$_jd_t_jw/W0299~21.35 Moved.md"
mkdir -p "$_jd_t_fw/W0299~21.35+ Child"
printf 'x\n' >"$JD_T_TMP/b.txt"
_jd_t_run "$JD_T_BIN" move "$JD_T_TMP/b.txt" W0299
_jd_t_eq 'move: creates the work package beside its extension' y \
  "$([ -f "$_jd_t_fw/W0299~21.35 Moved/b.txt" ] && printf y)"

# ----------------------------------------------------------- jd new wp

# W0003 contains the templates. Its extension does not, so jd creates it,
# and finds it the second time.
mkdir -p "$_jd_t_fw/W0003~00.03+ Child"
_jd_t_run jd new wp 21.35 A title
_jd_t_status 'new wp: only an extension of W0003, exit status' 0
_jd_t_eq 'new wp: creates W0003' y "$([ -d "$_jd_t_fw/W0003~00.03 Template" ] && printf y)"
_jd_t_run jd new wp 21.35 Another
_jd_t_status 'new wp: W0003 beside its extension, exit status' 0
_jd_t_eq 'new wp: creates the work package' y \
  "$([ -d "$_jd_t_fw/W0302~21.35 Another" ] && printf y)"

# A new work package does not get the number of an extension.
mkdir -p "$_jd_t_fw/W0303~21.35+ Orphan"
_jd_t_run jd new wp 21.35 Collision
_jd_t_status 'new wp: the number has an extension, exit status' 1
_jd_t_contains 'new wp: names the extension' 'W0303~21.35+ Orphan' "$JD_T_ERR"

# An extension of the archive, W0009, is part of the archive.
mkdir -p "$_jd_t_jw/W0009~00.09+ Older"
_jd_fx_note "$_jd_t_jw/W0009~00.09+ Older/W0400~21.35 Old.md"
_jd_t_run jd new wp 21.35 After the archive
_jd_t_eq "new wp: counts the archive's extension" y \
  "$([ -d "$_jd_t_fw/W0401~21.35 After the archive" ] && printf y)"

_jd_t_summary
