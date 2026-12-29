# [![todo.txt-cli](http://todotxt.org/images/todotxt_logo_2012.png)][website]

> A simple and extensible shell script for managing your todo.txt file.

![CI](https://github.com/todotxt/todo.txt-cli/workflows/CI/badge.svg)
[![GitHub issues](https://img.shields.io/github/issues/todotxt/todo.txt-cli.svg)](https://github.com/todotxt/todo.txt-cli/issues)
[![GitHub forks](https://img.shields.io/github/forks/todotxt/todo.txt-cli.svg)](https://github.com/todotxt/todo.txt-cli/network)
[![GitHub stars](https://img.shields.io/github/stars/todotxt/todo.txt-cli.svg)](https://github.com/todotxt/todo.txt-cli/stargazers)
[![GitHub license](https://img.shields.io/github/license/todotxt/todo.txt-cli.svg)](https://raw.githubusercontent.com/todotxt/todo.txt-cli/master/LICENSE)
[![AI policy: disclose](https://img.shields.io/badge/AI_policy-disclose-b26a00)](.github/CONTRIBUTING.md#ai-policy)
[![Gitter](https://badges.gitter.im/join_chat.svg)](https://gitter.im/todotxt/todo.txt-cli)

![gif](./.github/example.gif)

*Read our [contributing guide][CONTRIBUTING] if you're looking to contribute (issues/PRs/etc).*

## Installation

### OS X / macOS

```shell
$ brew install todo-txt

$ cp -n $(brew --prefix)/opt/todo-txt/todo.cfg ~/.todo.cfg
```

**Note**: The `-n` flag for `cp` makes sure you do not overwrite an existing file.

### Windows

[Download and install Cygwin](https://cygwin.com/install.html); it provides a
Unix-environment for Windows; Todo.txt needs just the Bash shell and some
common Unix tools, so a minimal installation will do just fine.

Alternatively, you can [install the Windows Subsystem for Linux (WSL)](https://learn.microsoft.com/en-us/windows/wsl/install),
which provides a complete Linux distribution inside Windows.

Either way, continue with the instructions for Linux below.

### Linux

#### Arch Linux

[Package todotxt in AUR](https://aur.archlinux.org/packages/todotxt/)

#### From release archive

[Download the latest stable release of Todo.txt CLI][release] (available as a
ZIP or TAR archive) and extract it (somewhere in your home directory; ideally a
location that's already in your `PATH` (unless you want to install it
system-wide)).

Open a command window. On Windows, this is *Cygwin Bash Shell* (**not** *Command
Prompt*); elsewhere, this is often called *Terminal*. It usually presents you
with a `$` prompt. `cd` into the directory where you extracted `todo.sh`.

For a system-wide installation, install via:

```shell
$ sudo install todo.sh /usr/local/bin
```

Else, just ensure that the `todo.sh` script is executable:

```shell
$ chmod +x todo.sh
```

Type `todo.sh` to see the usage message. If the directory you installed to
isn't in `PATH`, you need to either add it there or use the full
`~/path/to/todo.sh` every time.
To start adding tasks, type `todo.sh add "My new task"`

Install the (optional) Bash completion, either system-wide, for all users:

```shell
$ sudo cp todo_completion /etc/bash_completion.d/todo
```

*or* keep it where you extracted it in your home directory and source it from
your `.bashrc`:

```shell
$ source ~/path/to/todo_completion
```

Now you can type `$ todo.sh ad<Tab>` and Bash will autocomplete the action to
`$ todo.sh add`. Any words that begin with + or @ will be completed using
projects or contexts, respectively. Task numbers will append the task text as a
shell comment.

Note: If you define an alias (e.g. `t`) to `todo.sh`, you need to explicitly
enable completion for it, too (also put this into your `.bashrc`):

```shell
$ complete -F _todo t
```

#### From sources

```shell
$ make
$ make test
$ sudo make install
```

*NOTE:* Makefile defaults to several default paths for installed files.
Adjust to your system:

- `INSTALL_DIR`: PATH for executables (default `/usr/local/bin`)
- `CONFIG_DIR`: PATH for the `todo/config` configuration template (default `/usr/local/etc`)
- `BASH_COMPLETION`: PATH for autocompletion scripts (default to `/usr/local/share/bash-completion/completions`)

```shell
# Note: Showcasing config overrides for legacy locations; NOT recommended!
make install CONFIG_DIR=/etc INSTALL_DIR=/usr/bin BASH_COMPLETION=/etc/bash_completion.d
```

## Configuration

No configuration is required; however, most users tweak the default settings
(e.g. relocating the todo.txt directory to a subdirectory of the user's home
directory, or onto a cloud drive (via the `TODO_DIR` variable)), modify the
colors, add additional highlighting of projects, contexts, dates, and so on. A
configuration template with a commented-out list of all available options is
included.
It is recommended to *copy* that template into one of the locations listed by
`todo.sh help` on `-d CONFIG_FILE`, even if it is installed in the global
configuration location (`/etc/todo/config`).

## Usage

```shell
todo.sh [-+@aAcDfhMnNpPtTvVx] [-d todo_config] action [task_number] [task_description]
```

For example, to add a todo item, you can do:

```shell
todo.sh add "THING I NEED TO DO +project @context"
```

Read about all the possible commands in the [USAGE][USAGE].

## Release History

See [CHANGELOG.md][CHANGELOG]

## Support

- [GitHub Discussions](https://github.com/todotxt/todo.txt-cli/discussions):
  questions, troubleshooting, ideas and suggestions
- [GitHub Issues](https://github.com/todotxt/todo.txt-cli/issues):
  report bugs and request features here (after positive feedback in the chat or
  discussions)

## Community

- [todo.txt-cli at Gitter.im](https://gitter.im/todotxt/todo.txt-cli):
  chat with the core team and interested users about this CLI in particular
- [todotxt lobby at Gitter.im](https://gitter.im/todotxt/Lobby):
  chat with interested users about todo.txt in general
- [Reddit](https://www.reddit.com/r/todotxt/):
  posts and discussions around the todo.txt philosophy and tools
- ~~[Twitter](https://twitter.com/todotxt):
  official announcements and news~~ (retired in 2017)

## Contributing

We welcome all contributions. First read our
[Contributor Code of Conduct][CODE_OF_CONDUCT] and then get started
[contributing][CONTRIBUTING]. By participating in this project you agree to
abide by its terms.

## License

GNU General Public License v3.0 © [todo.txt org][github]

[release]: https://github.com/todotxt/todo.txt-cli/releases
[website]: http://todotxt.org/
[github]: https://github.com/todotxt
[USAGE]: ./USAGE.md
[CHANGELOG]: ./CHANGELOG.md
[CODE_OF_CONDUCT]: https://github.com/todotxt/.github/blob/HEAD/CODE_OF_CONDUCT.md
[CONTRIBUTING]: .github/CONTRIBUTING.md
<!-- markdownlint-disable-file MD014 -->
