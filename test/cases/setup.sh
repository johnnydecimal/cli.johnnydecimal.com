# SPDX-License-Identifier: MIT
# setup.sh - 'jd agent-setup', the prompt for your agent
#
# It is the one command, apart from version and help, that works with no
# config. What is tested is that it works then, that the prompt names
# this install and this config, that only the prompt is written to
# stdout, and that every 'no config' error names it.

[ -n "${JD_T_REPO-}" ] || {
  printf 'test: run the suite with test/run.sh, not this file\n' >&2
  exit 2
}

. "$JD_T_REPO/test/lib/harness.sh"
. "$JD_T_REPO/test/lib/fixtures.sh"

unset JD_BETA

# --------------------------------------------------------------- no config
#
# Before any fixture config exists, so 'no config' is the truth. The
# hook is loaded so that jd, the function, is what runs.

_jd_t_none="$JD_T_TMP/nothing-here.json"
_jd_t_load "$_jd_t_none"

_jd_t_run jd agent-setup
_jd_t_status 'no config: jd agent-setup exit status' 0
_jd_t_contains 'no config: the prompt names the config file' \
  "$_jd_t_none" "$JD_T_OUT"
_jd_t_contains 'no config: the prompt states that the file does not exist' \
  'It does not exist yet.' "$JD_T_OUT"
_jd_t_contains 'no config: the prompt names this copy of the program' \
  "$JD_T_REPO/bin/jd" "$JD_T_OUT"
_jd_t_contains 'no config: the prompt names the hook to source' \
  "source $JD_T_REPO/jd.sh" "$JD_T_OUT"
_jd_t_contains 'no config: the prompt names the template' \
  "$JD_T_REPO/config.example.json" "$JD_T_OUT"
_jd_t_contains 'no config: the prompt names the configuration page' \
  'https://johnnydecimal.com/documentation/configuration' "$JD_T_OUT"
_jd_t_lacks 'no config: the prompt is the one source, it does not refer to install_cli' \
  'install_cli' "$JD_T_OUT"
_jd_t_contains 'no config: the prompt names install_system for a bought system' \
  'install_system' "$JD_T_OUT"
_jd_t_contains 'no config: the prompt instructs never to add the source line twice' \
  'Never add the line twice' "$JD_T_OUT"
_jd_t_contains 'no config: the prompt instructs to resolve a symlinked rc file' \
  'symlink' "$JD_T_OUT"
_jd_t_contains 'no config: the prompt states that the theme replaces the prompt' \
  'whatever prompt I had' "$JD_T_OUT"
_jd_t_contains 'no config: the prompt names PS1 for bash' \
  'PS1 in bash' "$JD_T_OUT"
_jd_t_contains 'no config: the prompt names config.fish for fish' \
  'config.fish' "$JD_T_OUT"
_jd_t_contains 'no config: the prompt instructs never to overwrite a file' \
  'Never overwrite' "$JD_T_OUT"
_jd_t_contains 'no config: the prompt instructs the agent to ask about work packages' \
  'Ask me whether I want jd to create work packages' "$JD_T_OUT"
_jd_t_contains 'no config: the prompt names the Things app' \
  '"tasks": { "app": "things" }' "$JD_T_OUT"
_jd_t_contains 'no config: the prompt names the Obsidian app' \
  '{ "app": "obsidian", "path": ' "$JD_T_OUT"
_jd_t_contains 'no config: the prompt names the Bear app' \
  '{ "app": "bear" }' "$JD_T_OUT"
_jd_t_contains 'no config: the prompt writes version 2' \
  '"version": 2' "$JD_T_OUT"
_jd_t_contains 'no config: the prompt instructs a dry run to check work packages' \
  "$JD_T_REPO/bin/jd new wp --dry-run" "$JD_T_OUT"
_jd_t_lacks 'no config: the prompt does not instruct the agent to turn beta on' \
  'beta on' "$JD_T_OUT"
_jd_t_contains 'no config: the prompt states what to do with no system' \
  'If you find no system, stop.' "$JD_T_OUT"
_jd_t_lacks 'no config: the prompt is not an error' 'no config' "$JD_T_ERR"
_jd_t_lacks 'no config: nothing for the person is on stdout' 'jd:' "$JD_T_OUT"
_jd_t_eq 'no config: nothing on stderr, only the prompt on stdout' \
  '' "$JD_T_ERR"
_jd_t_at 'no config: does not change the directory' "$JD_T_TMP"

# The unquoted heredoc means a backtick or a dollar in the prompt would
# be run by the shell, not printed. None must ever be in the prompt.
_jd_t_lacks 'the prompt text has no backtick' '`' \
  "$(sed -n '/<<EOF$/,/^EOF$/p' "$JD_T_REPO/lib/setup.sh")"
_jd_t_lacks 'the prompt text has no dollar but its own variables' \
  '$' \
  "$(sed -n '/<<EOF$/,/^EOF$/p' "$JD_T_REPO/lib/setup.sh" |
    sed 's/\$_JD_CLI_DIR//g; s/\$_JD_SETUP_MOVE//g; s/\$cfg//g; s/\$state//g')"

_jd_t_run jd jdex agent-setup
_jd_t_status 'no config: jd jdex agent-setup works too' 0

_jd_t_run "$JD_T_BIN" agent-setup
_jd_t_status 'no config: the program prints it without the hook' 0
_jd_t_contains 'no config: the program names the config file' \
  "$_jd_t_none" "$JD_T_OUT"

_jd_t_run jd agent-setup --help
_jd_t_status 'help: exit status' 0
_jd_t_contains 'help: prints the usage line' 'usage: <system> agent-setup' "$JD_T_OUT"
_jd_t_contains 'help: names pbcopy' 'pbcopy' "$JD_T_OUT"

_jd_t_run jd agent-setup now
_jd_t_status 'extra word: is an error' 1
_jd_t_contains 'extra word: prints that agent-setup accepts no arguments' \
  "'jd agent-setup' accepts no arguments" "$JD_T_ERR"
_jd_t_eq 'extra word: nothing on stdout' '' "$JD_T_OUT"

_jd_t_run jd help
_jd_t_contains 'jd help: names agent-setup' '<system> agent-setup' "$JD_T_OUT"

# Every command that requires the config prints the same message, which
# names the fix.

_jd_t_run jd 11.11
_jd_t_contains 'no config: a move names jd agent-setup' 'jd agent-setup' "$JD_T_ERR"

_jd_t_run jd beta
_jd_t_contains 'no config: jd beta names jd agent-setup' 'jd agent-setup' "$JD_T_ERR"

_jd_t_run jd new id 21 A title
_jd_t_status 'no config: jd new is an error' 1
_jd_t_contains 'no config: jd new names jd agent-setup' 'jd agent-setup' "$JD_T_ERR"

# ------------------------------------------------------- a config exists

_jd_fx_build
_jd_fx_config_two "$JD_T_TMP/two.json"
_jd_t_load "$JD_T_TMP/two.json"

_jd_t_run jd agent-setup
_jd_t_status 'config exists: jd agent-setup still works' 0
_jd_t_contains 'config exists: the prompt names the config file' \
  "$JD_T_TMP/two.json" "$JD_T_OUT"
_jd_t_contains 'config exists: the prompt instructs the agent to keep it' \
  'It exists already.' "$JD_T_OUT"
_jd_t_lacks 'config exists: the prompt does not state that it is missing' \
  'does not exist' "$JD_T_OUT"
_jd_t_contains 'config exists: jd prints that it exists' \
  'you have a config at' "$JD_T_ERR"

_jd_t_run d25 agent-setup
_jd_t_status 'config exists: a per-system command prints it too' 0
_jd_t_contains 'config exists: a per-system command names the config' \
  "$JD_T_TMP/two.json" "$JD_T_OUT"

_jd_t_summary
