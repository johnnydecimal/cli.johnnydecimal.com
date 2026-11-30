# SPDX-License-Identifier: MIT
# notes/ia-writer.sh - iA Writer, on macOS
#
# This adapter returns a link that opens the work package's note in iA
# Writer. iA Writer opens a note by its Library path: the name of a
# Library location, then the note's path in that location.
#
#   ia-writer://open?path=iCloud:%20/D25%20JDex/W0000-9999%20Work%20packages/W0216~21.41%20The%20title.md
#
# This is the link that 'Copy URL Command to Open File', in iA Writer's
# Library, copies. iA Writer opens it only when URL commands are on:
# Settings > URL Commands > Enable URL Commands.
#
# The location is iCloud, which is iA Writer's own iCloud Drive folder.
#
# The link to the ID's own note is a wiki-link, [[21.41 Videos]].

_jd_ia_writer_icloud() {
  printf '%s' "$HOME/Library/Mobile Documents/27N4MQEA55~pro~writer/Documents"
}

jd_notes_check() {
  case $_JD_NEW_JDEX/ in
    "$(_jd_ia_writer_icloud)"/*) return 0 ;;
  esac
  _jd_nav_err "the ia-writer adapter requires the JDex in iA Writer's iCloud folder: $(_jd_ia_writer_icloud)"
}

jd_notes_url() {
  local rel
  rel=${_JD_NEW_NOTE_PATH#"$(_jd_ia_writer_icloud)"}
  printf 'ia-writer://open?path=iCloud:%%20%s' \
    "$(jq -rn --arg p "$rel" '$p | split("/") | map(@uri) | join("/")')"
}

jd_notes_parent_link() {
  printf '[[%s]]' "$_JD_NEW_PARENT_NOTE"
}
