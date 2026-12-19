# Changelog

> AI generated.

This repo uses [semantic versioning](https://semver.org). One version covers
every tool in it, because you update by pulling the whole repo.

Run `jd version` to see which version you have.

## 5.6.0 – 2026-12-19

> AI generated. Reviewed by Johnny.

This release adds two things to `jd new id`: extensions, such as `14.22+ Baserow`, and the option `--no-folder`.

### Features

- `jd new id 14.22+ Baserow` creates the JDex note `14.22+ Baserow`, and the folder `+ Baserow` in the folder for 14.22. `jd new id 14.22+Baserow` is the same command. 14.22 must be in the JDex. The name cannot contain `+`.
- The note is created from `ID template.md`. `{{ID}}` is `14.22+`, `{{TITLE}}` is `Baserow`, and `{{NAME}}` is `14.22+ Baserow`.
- `jd new id --no-folder` creates the note and no folder. `jd 14.22` or `jd 14.22+ baserow` creates the folder later, from the JDex.

### Changes

- The wording of some errors and help text is more exact.

## 5.5.0 – 2026-11-30

> AI generated. Reviewed by Johnny.

This release adds iA Writer as a JDex app.

### Features

- With `"jdex": { "app": "ia-writer", "path": "…" }`, `jd new wp` writes a link that opens the work package's note in iA Writer. The JDex must be in iA Writer's iCloud folder, `~/Library/Mobile Documents/27N4MQEA55~pro~writer/Documents`. To open the link, turn on URL commands in iA Writer's settings. Stepan Kuzmin contributed it in #24.

## 5.4.0 – 2026-11-30

> AI generated. Reviewed by Johnny.

This release lets jd create a `+ name` folder from the JDex.

### Features

- If the JDex has the note `14.32+ ntfy`, and 14.32 contains no `+ ntfy`, `jd 14.32+ ntfy` creates the folder `+ ntfy` in 14.32 and changes to it. The folder has the name of the note. If 14.32 has no folder, jd creates that from the JDex first, as `jd 14.32` does.
- jd creates the folder only if the word search finds no folder such as `14.32+ ntfy` beside 14.32.

## 5.3.0 – 2026-11-20

> AI generated. Reviewed by Johnny.

This release adds `jd upgrade --dry-run`, a read-only command. It lists the changes that an install of the Life Admin System or the Small Business System needs to reach the current release.

### Features

- To use it, generate an API key at https://accounts.johnnydecimal.com/user/api-keys, and run `jd login`. The API key needs Pro and the system.
- `jd upgrade --dry-run` reads the release of the installed system, and lists each change since that release. Each change is `todo`, `ask` or `done`. `ask` means that you decide: for example, the folder contains files, or you renamed it. `--json` prints one JSON object.
- `jd login` writes the key to the file `api-key`, beside the configuration file, with mode 600. `jd paths key` prints the path.

## 5.2.0 – 2026-11-18

> AI generated. Reviewed by Johnny.

This release lets jd change to a `+ name` folder in an ID or a work package.

### Features

- `jd 14.32+ discord` changes to the folder `+ Discord` in 14.32. `jd 14.32+discord` is the same command. The name must match exactly, except for case. A work package works too: `jd W0189+ notes`.
- If 14.32 does not contain `+ discord`, jd runs a word search, as before. The search finds an extend-the-end folder such as `14.32+ Discord` beside 14.32. If the search finds nothing, jd prints `jd: 14.32 contains no folder '+ discord'`.

## 5.1.0 – 2026-11-14

> AI generated. Reviewed by Johnny.

This release makes `jd new wp` work with the work package area of the Small Business System.

### Changes

- `jd new wp` copies each folder in `W0003` into the new work package. This is the layout of the Small Business System. If `W0003` has a folder `Work package template/`, jd copies its contents, and no other folder, as before.
- The next free W number is never lower than `W0011`. `W0000` to `W0010` are reserved. If your highest W number is lower than `W0011`, your next work package is `W0011`.
- In a new work package area, jd creates `W0003~00.03 Template` and `W0009~00.09 Archive`. Before, it created `W0003 Templates for area W0000-9999` and `W0009 Archive`.

### Fixes

- jd finds `W0003` and `W0009` in the form that the Small Business System uses: `W0003~00.03 Template` and `W0009~00.09 Archive`. Before, jd created a second `W0003` folder, and did not count the work packages in the archive.

## 5.0.2 – 2026-11-11

> AI generated. Reviewed by Johnny.

This release fixes one bug.

### Fixes

- jd reports an ID folder that is a symlink to a folder that does not exist, such as a folder on a disk that is not mounted. Before, `jd 11.12` tried to create the folder from the JDex, and printed `mkdir: … File exists`.

## 5.0.1 – 2026-11-07

> AI generated. Reviewed by Johnny.

This release fixes four bugs.

### Fixes

- jd finds an area, a category or an ID folder that is a symlink. Before, `jd 11.12` did not find a symlinked ID folder. It created a second folder beside the symlink from the JDex, and `jd move` put files in that second folder.
- `jd new` refuses an adapter name in the configuration file that contains a character other than `a-z`, `0-9`, `_` and `-`. Before, a name such as `../../x` could run a file outside jd's adapters folder.
- The shell functions work when the path to jd contains a single quote. Before, the shell printed an error when it started, and `jd` did not change directory.
- jd defines no command for a system whose `sys` is already a command name, such as `cd`, and prints an error when the shell starts. Before, the command for that system replaced `cd`. If you see this error, change the system's `sys`.

## 5.0.0 – 2026-11-07

> AI generated. Reviewed by Johnny.

This release changes the configuration file to version 2, reads a JDex in Bear or in a flat folder, and tells you when a newer version of jd is available. After you update, run `jd` one time: it changes your configuration file to version 2. If you use the agent skills, update them too: `npx skills update jdex`.

### Features

- jd reads a JDex in Bear. Set `"jdex": { "app": "bear" }` for the system. `jdex 11.11` opens the note in Bear, and `jdex 11` opens the category's tag. `jd new id` and `jd new wp` write their note to Bear. The README section "The JDex" describes the tags that jd reads.
- `jdex` and `jd 11.11` read a flat JDex: a folder with no area folders, with every note in its root. Before, only `jd new id` read one.
- Once a day, jd checks GitHub for a newer version. If there is one, jd prints one line after each command. The check reads the list of tags from GitHub. No telemetry is sent. To turn the check off, set `"updateCheck": false` in the configuration file, `JD_NO_UPDATE_CHECK=1`, or `DO_NOT_TRACK=1`.
- `jd update` pulls the latest version, and prints the changelog entries since the version you had.

### Changes

- The configuration file is version 2. A system's `jdex` is an object: `app` is the app that contains the JDex, `path` is its folder, and `vault` is the Obsidian vault's name. `workPackages.notes` is gone, because the note app is `jdex.app`. `workPackages.tasks.adapter` is `workPackages.tasks.app`.
- The first command that reads a version 1 configuration file changes it to version 2, and keeps the old file as `config.json.v1`. If the JDex folder contains `.obsidian`, the new `jdex` has `"app": "obsidian"`, and `jd new wp` then writes the Obsidian link into the note.
- If the configuration file has a version greater than 2, jd exits with an error that tells you to run `jd update`.
- `jd agent-setup` writes version 2, and asks which app contains your JDex.
- jd's own work package template labels the note link `[JDex]`. Before, it was `[Obsidian]`.

## 4.4.0 – 2026-11-02

> AI generated. Reviewed by Johnny.

The Johnny.Decimal prompt path and Johnny's prompt theme now work in bash. To use them, add a line to `.bashrc`.

### Features

- In bash, `jd.sh` now defines `_jd_pwd`, the Johnny.Decimal path for your prompt. Before, only zsh had it. Put it in `PS1` in single quotes:

      PS1='\[\e[1m\]$(_jd_pwd)\[\e[0m\] \$ '

- `lib/theme.bash` is Johnny's two-line prompt for bash. Add this line to `.bashrc`, after all other lines that set `PS1`:

      source ~/.local/share/johnnydecimal/cli/lib/theme.bash

  It sets `PS1`. It adds `_jd_theme_rc=$?` to the start of `PROMPT_COMMAND`, so that the prompt can show the exit status of the last command. `JD_CHEVRON1` and `JD_CHEVRON2` set the chevron colours, as in zsh. For git status, load git's own `git-prompt.sh`: the theme calls its `__git_ps1`.
- The prompt from `jd agent-setup` now offers the prompt to bash users too.

### Fixes

- In bash 5.2 and later, `jd new wp` with the `things` adapter fills in the Things template correctly. Before, a note link that contains `&`, or a title that contains `\`, made a template that was wrong or was not JSON. This affected macOS when Homebrew's bash 5.2 or later is first in `PATH`. The bash 3.2 that macOS includes was not affected.

## 4.3.1 – 2026-10-29

> AI generated. Reviewed by Johnny.

The help text, the messages, and the README use the standard technical terms for what software does. You do not have to do anything.

### Changes

- The help text, the messages on stderr, and the README use the standard technical verb for each operation. For example, jd creates a folder, a note contains a placeholder, and jd prints a warning. Before, the text said that jd makes a folder, a note holds a placeholder, and jd warns.
- The error and warning codes in `--json` output did not change. Only the text of `message` changed. A script that matches on `code` does not need a change. A script that matches on the text of a message must match the new text.
- The README section "Where jd keeps its files" is now "Where jd stores its files". A link to `#where-jd-keeps-its-files` now opens the README at the top.

## 4.3.0 – 2026-10-29

> AI generated. Reviewed by Johnny.

A new work package note links to the note of its ID. To get the link in your own work package notes, add two lines to your work package template.

### Features

- A work package template can contain `{{PARENT_LINK}}`. With the obsidian adapter, jd replaces it with a wiki-link to the ID's JDex note, for example `[[21.41 Videos]]`. Obsidian then lists the work package in the backlinks of the ID's note. jd does not write to the ID's note.
- jd's own template contains the link at the top, above `Permalink:`. jd copies its own template only into a `W0003` that it creates. If you already have a `W0003`, add these two lines at the top of its `Work package template.md`:

      - Parent:
      	- {{PARENT_LINK}}

- If the JDex contains no note for the ID, or more than one, jd omits the link and warns with the code `no_parent_note`.
- `jd new wp --json` returns the link in `parentLink`. `jd new wp --dry-run` prints it on a `parent` line.

### Changes

- jd omits a template line that has lines nested under it when it omits all of those lines. For example, jd omits `- Related:` when no link remains under it.

### Fixes

- jd reads an ID in the JDex that is a folder that contains its own note, with exactly the folder's name: `21.41 Videos/21.41 Videos.md`. This matches how the Obsidian 'Folder notes' plugin works. A flat JDex in which the IDs are folders like this is now flat to jd, and `jd new id` and `jd new wp` write the new note to its root. Before, `jd new id` exited with an error for a JDex like this.

## 4.2.1 – 2026-10-24

> AI generated. Reviewed by Johnny.

jd links to its documentation at the new address. You do not
have to do anything.

### Changes

- When jd finds no configuration file, its message links to
  `jdcm.al/documentation/jd-cli`. Before, it linked to
  `jdcm.al/jdhq/jd-cli`. The old link still works.
- The prompt from `jd agent-setup` links to
  `johnnydecimal.com/documentation/configuration`.

## 4.2.0 – 2026-10-24

> AI generated. Reviewed by Johnny.

`jd move` and `jd undo move` are no longer beta features. They
operate with beta off.

### Changes

- `jd move` and `jd undo move` no longer give the error code
  `beta_off`.
- The help for `jd move`, `jd undo move`, and `jd help` no longer
  says that move is beta.

### Fixes

- If you moved a file, undid the move, and moved the file
  again in the same second, `jd undo move` said there was
  nothing to undo.

## 4.1.1 – 2026-10-23

> AI generated. Reviewed by Johnny.

`jd move` refuses two kinds of path that can name a folder you did
not mean to move. If you move a folder with a path that ends in `/`,
leave the `/` off.

### Changes

- `jd move` refuses a path that ends in `/`. `Photos/` means
  something in Photos, not Photos itself. To move the folder, leave
  the `/` off. With `--json`, the code is `ends_in_slash`.
- `jd move` refuses the folder you are in, or a folder that holds
  it. `cd` out of it first. With `--json`, the code is `holds_cwd`.

### Fixes

- A path made from a folder and an empty name, like `"$PWD/$f"` when
  `$f` is empty, named the folder. `jd move` then moved the whole
  folder. Both changes above stop this.

## 4.1.0 – 2026-10-13

> AI generated. Reviewed by Johnny.

`jd new` is no longer a beta feature. `jd new wp` now makes the
folders and the templates that your system does not have. You do
not have to do anything.

### Features

- `jd new id` and `jd new wp` operate with beta off.
- `jd agent-setup` has a new step. Your agent asks if you want work
  packages, if you use Things 3, and if your JDex is an Obsidian
  vault. Then it writes the `workPackages` block in the
  configuration file.
- jd has its own templates, in the `templates` folder:
  `Work package template.md` and
  `Work package template.things.json`.
- If your system has no `W0000-9999` folder, `jd new wp` makes
  `W0000-9999 Work packages`. In that folder it makes
  `W0003 Templates for area W0000-9999` and `W0009 Archive`.
- If your JDex has no `W0000-9999` folder, `jd new wp` makes it. In
  a flat JDex, jd makes no folder, and writes the note to the root.
- If the work package area has no `W0003` folder, `jd new wp` makes
  it, and copies its template note into it.
- The Things adapter no longer needs `workPackages.tasks.source`.
  If the configuration has no `source` and `W0003` has no Things
  template, jd copies its own template into `W0003`. After that, the
  file is yours to edit.
- `jd new wp --dry-run` names each folder that jd would make.

### Changes

- A template line that contains `{{NOTES_URL}}` or `{{TASKS_URL}}`
  is left out when that link is empty. A note no longer contains
  `[Things]()`. This applies to the note and to the Things project.
- `jd new` no longer gives the error code `beta_off`.
- If the system or the JDex has more than one `W0000` folder, the
  message says so. The codes `no_wp_area_root` and
  `no_wp_area_jdex` now have only this meaning.
- If Things does not make the project, the message tells you to
  examine "Enable Things URLs" in Things > Settings > General.
- If your JDex is an Obsidian vault without the Advanced URI
  plugin, `jd new wp` gives a warning, and `--json` has the code
  `notes_plugin_missing` in `warnings`. jd still makes the work
  package.

## 4.0.1 – 2026-10-12

> AI generated. Reviewed by Johnny.

`jd new id` now operates with a flat JDex. A flat JDex has no area
folders, and its notes are in its root. You do not have to do
anything.

### Fixes

- With a flat JDex, `jd new id` stopped with the error
  `no_category_jdex`. Now it counts the notes in the root of the JDex
  that start with the category's number, and it writes the new note
  to the root. David Velasco contributed it in #19.

## 4.0.0 – 2026-10-06

> AI generated. Reviewed by Johnny.

jd no longer keeps its files in `~/.jd`. After you update, jd
continues to operate, and you do not have to do anything immediately.
A later version of jd will not read `~/.jd`, so move your files soon.
Run `jd agent-setup` and give the prompt to your agent, or run
`jd paths` and use the commands that it prints. If you use the
Johnny.Decimal agent skills, update the skills first. The README has
all the steps, in "Move from `~/.jd`".

### Features

- `jd paths` prints the paths that jd uses on your machine: the
  configuration file, the journal, and the folder that contains jd.
  `jd paths config` prints only one path. `jd paths --json` prints a
  JSON object.
- The prompt from `jd agent-setup` now tells your agent to move your
  files out of `~/.jd`. Your agent asks you before each move.

### Changes

- The configuration file is now
  `~/.config/johnnydecimal/config.json`.
- The journal of `jd move` is now
  `~/.local/state/johnnydecimal/journal.jsonl`.
- The README now tells you to clone jd to
  `~/.local/share/johnnydecimal/cli`. jd operates from any folder, so
  you can also keep your clone in `~/.jd/cli`.
- jd follows the XDG Base Directory Specification. If you set
  `$XDG_CONFIG_HOME`, `$XDG_STATE_HOME` or `$XDG_DATA_HOME`, jd uses
  that directory. If you set `$JD_CONFIG`, jd continues to read only
  that file.
- If your configuration file or your journal is still in `~/.jd`, jd
  continues to use it. Each command prints one line to tell you.
- If you have a configuration file in `~/.jd` and also in
  `~/.config/johnnydecimal`, jd reads the file in
  `~/.config/johnnydecimal` and prints a warning.
- `jd paths` no longer searches for a folder with "paths" in its
  name, because `paths` is now a command. A search in one category,
  such as `jd 21 paths`, continues to operate.
- A new shell takes approximately 15 ms longer to start.

### Fixes

- When a fish shell starts, `jd.fish` no longer moves the shell to
  the jd folder. `jd.fish` now needs fish 3.5 or later. Sean Lunsford
  contributed the fix in #14.


## 3.5.0 – 2026-09-15

> AI generated. Reviewed by Johnny.

This release makes `jd agent-setup` the one home for setup. The
johnnydecimal.com MCP server's `install_cli` tool clones this repo and
then sends the agent to this prompt. The prompt no longer sends the
agent back to the server.

### Changes

- The prompt carries the safety rules that lived in the server's text
  before: name the package manager before jq is installed, add to an
  existing config and never overwrite it, `JD_CONFIG` overrides the
  file's location, the rc file for each shell with `config.fish` for
  fish, show the line and the file before writing, never add the source
  line twice, append and never reorder, resolve a symlinked rc file
  and say where the real file lives, and touch no other file.
- Step 3 sends a bought system that is not on disk to the server's
  `install_system` tool, which builds it and writes the config.
- Step 8 offers the zsh prompt both ways, `_jd_pwd` in the user's own
  prompt or Johnny's theme, and warns that the theme sets `PROMPT`
  whatever was there. Nothing is added without a yes.
- The line "If you have the Johnny.Decimal MCP server, call its
  install_cli tool" is gone.
- `test/cases/setup.sh` checks the new lines and that `install_cli` is
  no longer named.


## 3.4.0 – 2026-09-15

> AI generated. Reviewed by Johnny.

This release adds a shell hook for fish. Sean Lunsford contributed it
in #12.

### Features

- `jd.fish` is the shell hook for fish. Source it from `config.fish`.
  It defines `jd`, `jdex`, and one command per system, the same as
  `jd.sh` does. Each one runs `bin/jd` and moves your shell to the
  folder the program prints. It also puts `bin` on `$PATH`. There is
  no fish port of the zsh prompt.

### Changes

- `test/cases/fish.sh` covers the fish hook. It runs fish as a
  subprocess, and skips with one line when fish is not installed. CI
  installs fish, so the tests run there.
- The README lists fish next to bash and zsh, with its own install
  step.


## 3.3.0 – 2026-09-14

> AI generated. Reviewed by Johnny.

This release adds a rename and a subfolder target to `jd move`.

### Features

- `jd move <path> <id> --as <name>` moves and renames in one step.
  `--as=<name>` works too. The journal keeps the old name in `from` and
  the new name in `to`, so `jd undo move` gives the old name back. The
  clash check is on the new name.
- `jd move <path> <id>/<subfolder>` puts the file or folder in a
  subfolder of the ID's folder, one level down. jd makes the subfolder
  when it does not exist. An undo leaves the subfolder in place. A
  second `/` is refused.
- The `--json` result has two more fields: `name`, the name at `to`,
  and `folder`, the folder at `to`.


## 3.2.0 – 2026-09-12

> AI generated. Reviewed by Johnny.

This release adds `jd move`, which moves a file or a folder into an ID
and journals it, and `jd undo move`, which moves it back. Both are beta.

### Features

- `jd move <path> <id>` moves the file or folder at `<path>` into the
  folder for an ID or a W number, and prints the new path. An ID that
  is in the JDex but has no folder gets its folder made first. It
  refuses a name the target already holds, an iCloud stub that is not
  downloaded, and a target inside the thing you are moving. It never
  renames.
- Every move is one line in `~/.jd/journal.jsonl`: when, which system,
  the ID, from, to, and whether a person or a program asked. The file
  is append only. The journal has to be writable before anything
  moves. jd writes nothing into the JDex.
- `jd undo move` moves the newest move in the system back, or, with a
  path, the move that put that path where it is. It refuses if the
  moved thing is no longer where jd put it, or if something else is
  now where it came from. An undo is one more journal line.
- Both take `--dry-run` and `--json`, in the shape `jd new` uses.

### Changes

- The README opens with an attribution line that points at the AI
  attribution section.

Closes #8.

## 3.1.0 – 2026-09-12

> AI generated. Reviewed by Johnny.

This release adds `jd agent-setup`, which has your agent write the config
for you.

### Features

- `jd agent-setup` prints a prompt for your agent. Paste it in, and the
  agent finds your systems on disk, confirms each root with you, and
  writes `~/.jd/config.json` and the `source` line in your shell config.
  It works before any config exists. Only the prompt goes to stdout, so
  `jd agent-setup | pbcopy` puts it on the clipboard.

### Changes

- The "no config" error is now three lines: the file it looked for, the
  help page for a person to read, and `jd agent-setup` for an agent.
  Every command that needs the config says the same thing.

Closes #7.

## 3.0.0 – 2026-09-12

> AI generated. Reviewed by Johnny.

This release makes `jd` a standalone program, and removes the 1.x shims.

### Breaking changes

- The `jd-nav/` and `jd-prompt/` directories are gone. A `.zshrc` that
  sources either one now fails at shell start with "no such file".
  Replace that line with `source ~/.jd/cli/jd.sh`.
- `jd new --json` no longer changes directory. It prints the object and
  exits. Without `--json`, `jd new` moves into the new folder as before.

### Features

- `bin/jd` is the program. It can be run without sourcing anything,
  from a script, cron, an agent, or another program.
- A move run from the program prints the folder on stdout and exits 0,
  so `cd "$(~/.jd/cli/bin/jd 11.11)"` works.
- The shell hook sets `JD_HOOK` when it runs the program. A move then
  exits 3 instead of 0, and the hook does the `cd`.
- `--system` is now read only as the first word, so it cannot be taken
  for a title or for a flag of `jd new`.
- `jd help` now works without a config.
- `source ~/.jd/cli/jd.sh` now adds `~/.jd/cli/bin` to `$PATH`.

### Changes

- `jd.sh` is now a hook. It defines `jd`, `jdex` and one command per
  system, adds `bin` to `$PATH`, and loads nothing from `lib` but the
  zsh prompt. Each function it defines is self-contained, so a shell
  that copies `jd` without its helpers still gets a working command.
- The version number now lives only in `bin/jd`. `jd version` reads it
  from there.
- `jd` and `jdex` no longer hard-code a system. The program resolves
  the default on every run, so a config edit takes effect immediately.

## 2.6.0 – 2026-09-11

> AI generated. Reviewed by Johnny.

### Added

- `jd new id` makes an ID: the JDex note and the folder. It is a beta
  feature.
  - `jd new id 21 A title` makes the next free ID in category 21.
  - `jd new id 21.34 A title` makes ID 21.34.
  - The next free ID is one more than the highest ID in the JDex. It
    counts the entries in the category and in its archive, the .09 ID.
    It is never lower than .11.
- A template token gets its value from a flag after the title, for
  example `--scope "What we do"`. A token with no value becomes its
  brief.
- `jd help` prints the version at the top.

### Changed

- `jd new` needs a noun. `jd new wp 21.41 A title` makes a work
  package. `jd new 21.41 A title` is refused.
- Templates are in the filesystem, and jd finds them by number.
  - `ID template.md` is in the category's .03, the area's .03, or 00.03.
    jd uses the first one it finds.
  - `Work package template.md`, `Work package template/` and
    `Work package template.things.json` are in W0003.
  - jd no longer reads `noteTemplate`, `folderTemplate` or
    `tasks.template` in the config. If the config holds one, jd warns.
- With no template, the note is blank, and jd says so.
- The next W number counts only the JDex: the entries in the work
  package area and in its archive, W0009.
- If the filesystem already has a folder with the new number, jd stops.
- The note never holds `{{`. jd leaves out a placeholder it does not
  know, and warns.
- `jd new wp` refreshes the Things template from Things before it makes
  each work package.
- The title ends at the first word that starts with `--`.

### Removed

- `jd new --peek`. Use `--dry-run --json`.
- `-n` and `-h` in `jd new`. Use `--dry-run` and `--help`.

## 2.5.1 – 2026-09-10

> AI generated. Reviewed by Johnny.

### Changed

- `jd beta on` warns you that beta features are unstable and modify
  your data. You also see the warning in `jd beta --help`, and when you
  run a beta feature with beta off.

## 2.5.0 – 2026-09-10

> AI generated. Reviewed by Johnny.

### Added

- Beta features, and one flag that turns them all on.
  - `jd beta` says whether beta is on. `jd beta on` and `jd beta off`
    turn it on and off.
  - The flag is `"beta": true` at the top level of `~/.jd/config.json`.
    `JD_BETA=1` turns beta on for one shell, and writes nothing.
  - Beta features may change, or go, without notice.
- `jd new 21.41 A title` makes a whole work package with one command.
  It is a beta feature.
  - It takes the next free W number from the JDex and the filesystem.
  - It writes the JDex note from your template note.
  - It makes the folder, and copies your template folder into it.
  - It makes the project in your task app, and writes the links both
    ways. Things is the first task app. Obsidian is the first note app.
  - The `workPackages` block in `~/.jd/config.json` names the templates
    and the apps. `config.example.json` shows the block.
- `jd new -n` says what it would make, and makes nothing.
- `jd new --no-tasks` makes the work package without the task app.
- `jd new --refresh` reads the template project out of Things and writes
  it to the template file.
- `jd new --json` prints one JSON object on stdout, for an agent. Every
  failure has a `code` that does not change.
- `jd new --peek` prints the next free W number, and makes nothing.
- A template note can hold a blank, such as `{{?SCOPE}}` or
  `{{?DELIVERABLE What we hand over}}`. `jd new` leaves the blank in the
  note and names it, so that you or your agent can fill it in.

### Changed

- `new` and `beta` are command words in first position. `jd new` and
  `jd beta` no longer search for a folder with that word in its name. A
  scoped search, such as `jd 21 new`, still does.

## 2.4.1 – 2026-09-10

> AI generated. Reviewed by Johnny.

### Changed

- `jd` finds the work package area by the start of its number. It looks
  for a folder named `W0000...` at the top of the system. It used to
  read the area from the JDex entry's parent folder, and match the whole
  number, so a renamed area stopped it.

  A work package always lives in `W0000-9999`, so there is nothing to
  work out. The linked ID in a name like `W0214~00.00` is not read.

## 2.4.0 – 2026-09-10

> AI generated.

### Added

- A work package that is in the JDex but has no folder gets its folder
  made for it, the same as an ID does. `jd W0189` makes
  `W0189~21.41 Some title` from the JDex entry of that name, then goes
  to it.

  A work package number does not say which area it belongs to, so the
  area comes from the JDex entry's parent folder. If the filesystem has
  no folder for that area, `jd` says so and makes nothing.

## 2.3.0 – 2026-09-10

> AI generated.

### Added

- `jdex` is a command of its own, next to `jd`. It goes to the JDex of
  the system `jd` acts on, which is the default system, or the only one.
  `jdex 11.11` and `jd jdex 11.11` are the same command.

  `jdex` takes every target `jd` takes: an area, a category, an ID, a
  work package, a word search, and a search inside an area or category.
  A system with no `jdex` path in the config gives an error that names
  the system.

  For a system that is not the default, the older form still applies:
  `p76 jdex 11.11`.

### Fixed

- `jd jdex version`, `jd jdex -v` and `jd jdex --version` print the
  version. They used to search the JDex for the word.

## 2.2.2 – 2026-09-09

> AI generated.

### Changed

- The README is written as instructions. No contractions, one name for
  one thing, and a sentence for each fact. The prompt theme section now
  shows the line that loads it, which it referred to but did not print.
  Nothing in the tools changed.

## 2.2.1 – 2026-09-09

> AI generated.

### Changed

- The README's prompt theme section is shorter. Nothing in the tools
  changed. The version moves because a `git pull` is how you get the
  repo, so every push is a release.

## 2.2.0 – 2026-09-09

> AI generated.

### Changed

- `lib/theme.zsh` now sets `PROMPT` whenever you source it. Sourcing the
  file is the request, so it does what you asked and says nothing.

  2.1.0 tried to leave a prompt of your own alone, by comparing `PROMPT`
  against the prompts zsh and its usual hosts set. That cannot work. A
  prompt library sets a `PROMPT` of its own, and the theme read that as
  yours and stood down. `git-prompt.zsh` does it, and so do starship and
  powerlevel10k. The check failed for the people most likely to source
  the file.

  Source the line last, after anything else that touches the prompt. To
  keep a prompt of your own, do not source the file: put `$(_jd_pwd)` in
  your own `PROMPT` and you have the Johnny.Decimal path without the
  rest of it.

  Gone with the check: the one-line message it printed, and the
  `_JD_THEME_PROMPT` variable it left in your shell.

## 2.1.0 – 2026-09-09

> AI generated.

### Added

- `lib/theme.zsh`, the whole prompt Johnny uses, for anyone who does not
  want to write their own. It is zsh only, and `jd.sh` does not load it.
  You get it with one more source line in `.zshrc`, after the `jd.sh` one:

  ```zsh
  source ~/.jd/cli/lib/theme.zsh
  ```

  It sets `PROMPT` only when you have not set one yourself. Any `PROMPT`
  that is not a stock zsh one is yours, so the theme says one line and
  leaves it alone. Git status is not part of it: the prompt calls
  `gitprompt`, and the theme defines a do-nothing one, so
  [git-prompt.zsh](https://github.com/woefe/git-prompt.zsh) is yours to
  add or leave out.

### Changed

- A search that finds more than one thing draws its list as a tree.
  Each match sits under the folder that holds it, and that folder is
  named once however many matches are in it. The area is not shown,
  because the ID number already says which area it is in.

  ```
  jd: 3 matches for 'cli':
    ├─ 21 Products & services
    │  └─ 21.42 CLI tools
    ├─ 33 Customers & clients
    │  └─ 33.11 List of all customers & clients
    └─ W0000-9999 Work packages
       └─ W0213~31.13 Video showing JD CLI changes and setup
  ```

  It was one full path per line, which wrapped. The tree is drawn by
  `awk`, which is POSIX and on every machine the tools run on. Without
  `awk` the list prints the old way.

## 2.0.5 – 2026-09-08

> AI generated.

### Fixed

- `jd` no longer leaves an `idx` variable behind in your shell. The setup
  function assigned it without declaring it local, so it escaped and stayed
  there. It happened on the path a single system with no `sys` takes, which
  is the config shape most people have.
- A bare `jd` no longer dies under `set -u` (bash) or `setopt nounset`
  (zsh). It read `$1` before it had checked there was one, so it failed
  with `1: parameter not set` instead of going to the system root. Any
  `jd` with an argument was unaffected, which is how the fault was found.
  All six unguarded reads are now `${1-}`, including the three error paths
  that run when there is no config.

## 2.0.4 – 2026-09-08

> AI generated.

### Fixed

- Work packages whose name carries a `~` are now found. That is the
  normal form – `W0212~21.35 Some title` – but the direct lookup
  matched only `W0212` or `W0212 *`, and the word search required a
  space after the number. In a real system this meant `jd` could see
  1 of 40 work packages, and `jd W0212` reported no match. The direct
  lookup now also accepts `$id~*` and `$id.md`. Extend-the-ends are
  still excluded: `+` and `)` do not match.

## 2.0.3 – 2026-09-08

> AI generated.

### Fixed

- The zsh prompt (`_jd_pwd`) now shortens the path for a single system
  with no `sys` too. It read config rows with `IFS=$'\t' read`, which
  treats a tab as ordinary IFS whitespace and silently drops a leading
  empty field — so a missing `sys` lost the system's root along with it,
  and `_jd_pwd` fell back to printing the full, unshortened path with no
  error. It now reads each row whole and slices it by hand.

## 2.0.2 – 2026-09-08

> AI generated.

### Fixed

- A single system with no `sys` in its config entry now gets a working `jd`
  command. The docs always said `sys` is only needed for more than one
  system, but the code silently skipped defining `jd` at all when it was
  missing, with no error. `jd` now falls back to the entry's position in
  the config.
- More than one system with an entry missing `sys` now prints an error at
  shell start, instead of silently leaving that system with no command.

## 2.0.1 – 2026-09-08

> AI generated.

### Added

- `jd-nav/jd-nav.sh` and `jd-prompt/jd-prompt.zsh` are back, as shims. Each
  one loads `jd.sh` and prints a line telling you to update your shell
  config. 2.0.0 deleted these paths, so a 1.x user who pulled lost the `jd`
  command, and lost the path from their zsh prompt. Nothing breaks now.
  The shims go at 3.0.0.

## 2.0.0 – 2026-09-07

> AI generated.

### Added

- `LICENSE`, the MIT text the code has always been under.

### Changed

- One source line replaces two. In `.zshrc` or `.bashrc`, replace:

  ```sh
  source ~/.jd/cli/jd-nav/jd-nav.sh
  source ~/.jd/cli/jd-prompt/jd-prompt.zsh
  ```

  with:

  ```sh
  source ~/.jd/cli/jd.sh
  ```

  `jd.sh` loads the navigation in any shell, and the prompt under zsh only.

- The scripts moved to `lib/nav.sh` and `lib/prompt.zsh`. Source `jd.sh`, not
  these.
- Messages and `jd version` say `jd`, not `jd-nav`.
- `jd-nav/README.md` and `jd-prompt/README.md` are gone. This repo documents
  installation. Usage is documented at
  [johnnydecimal.com/jdhq/jd-cli](https://johnnydecimal.com/jdhq/jd-cli).

## 1.1.0 – 2026-09-04

> AI generated.

### Added

- `jd-nav`: an ID that has a JDex entry but no folder now gets its folder
  made for you. `jd-nav` takes the name from the JDex entry, prints a line to
  say what it made, then goes to the new folder. The system needs a `jdex`
  path in the config, and the category folder must exist. Areas and
  categories are never made.
- `jd-nav`: `version`, `--version` and `-v` print the version. They work even
  when the config or `jq` is missing.

### Changed

- Version numbers now follow semver, and both tools share one repo version in
  `_JD_CLI_VERSION`. This replaces `_JD_NAV_VERSION`, which nothing read.

## 1.0.0 – 2026-08-23

> AI generated.

### Added

- `jd-nav`: `cd` around a Johnny.Decimal system by number or word.
- `jd-prompt`: a Johnny.Decimal prompt path for zsh.
