# Run Anything

Run Anything is a small Bash command for detecting, compiling, and running common source files from the terminal.

## Installation

Choose your operating system and run the matching installation block. Each block clones the repository, configures Bash to load Run Anything automatically, and makes the `run` command available.

### Kali Linux

Run in Bash:

```bash
mkdir -p "$HOME/s"
if [ -d "$HOME/s/run_anything/.git" ]; then
    git -C "$HOME/s/run_anything" pull --ff-only
else
    git clone https://github.com/pipo-amazing/Run-Anything.git "$HOME/s/run_anything"
fi

grep -qxF 'source "$HOME/s/run_anything/run.bashrc"' "$HOME/.bashrc" || \
    echo 'source "$HOME/s/run_anything/run.bashrc"' >> "$HOME/.bashrc"

source "$HOME/.bashrc"
```

### macOS

Run in Terminal (the commands work from the default zsh shell). Run Anything requires a newer Bash than the Bash 3.2 included with macOS.

```bash
# Install Homebrew if it is not already installed
if ! command -v brew >/dev/null 2>&1; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    if [ -x /opt/homebrew/bin/brew ]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [ -x /usr/local/bin/brew ]; then
        eval "$(/usr/local/bin/brew shellenv)"
    fi
fi

brew install bash

BASH_PATH="$(brew --prefix)/bin/bash"
grep -qxF "$BASH_PATH" /etc/shells || echo "$BASH_PATH" | sudo tee -a /etc/shells >/dev/null
chsh -s "$BASH_PATH"

mkdir -p "$HOME/s"
if [ -d "$HOME/s/run_anything/.git" ]; then
    git -C "$HOME/s/run_anything" pull --ff-only
else
    git clone https://github.com/pipo-amazing/Run-Anything.git "$HOME/s/run_anything"
fi

grep -qxF 'source "$HOME/s/run_anything/run.bashrc"' "$HOME/.bashrc" || \
    echo 'source "$HOME/s/run_anything/run.bashrc"' >> "$HOME/.bashrc"

BREW_BIN="$(command -v brew)"
BREW_ENV_LINE="eval \"\$($BREW_BIN shellenv)\""
grep -qxF "$BREW_ENV_LINE" "$HOME/.bash_profile" 2>/dev/null || \
    printf '%s\\n' "$BREW_ENV_LINE" >> "$HOME/.bash_profile"

grep -qxF '[[ -f "$HOME/.bashrc" ]] && source "$HOME/.bashrc"' "$HOME/.bash_profile" 2>/dev/null || \
    echo '[[ -f "$HOME/.bashrc" ]] && source "$HOME/.bashrc"' >> "$HOME/.bash_profile"

exec "$BASH_PATH" -l
```

The last command starts the new Bash login shell in the current Terminal. Future Terminal sessions will also use the selected Bash shell. After installation, use `run` directly.

### Windows

Windows is not supported yet.

## Basic usage

```bash
run main.cpp
run main.py
run main.lua
run main.mm
run main.m
```

Force a file type:

```bash
run -cpp main.cpp
run -lua main.lua
```

Pass program arguments after the filename:

```bash
run main.py hello 123
```

## Choose a compiler/runtime

Use `--` followed by the executable name. For compiled C-family languages, compiler options can be placed before the source file:

```bash
run --g++ -O3 -std=c++20 main.cpp
run --clang++ -O2 main.mm
run --gcc main.c
run --clang main.m
run --lua main.lua
```

Compiler/runtime overrides do not silently fall back to another tool.

## Native how-to

`--help` explains Run Anything. `-how` shows how to compile or run a language natively:

```bash
run -how
run -how -cpp
run -how -lua
run -how --g++
run -how --clang++
```

## Shortcuts

Create or update a shortcut:

```bash
run --shortcut cpp 'run -cpp $$'
run cpp main.cpp
```

`$$` is replaced by the first argument. Named placeholders such as `$port` consume the next argument in order of appearance:

```bash
run --shortcut web 'php -S 127.0.0.1:$port'
run web 8080
```

Shortcuts are appended to `~/s/run_anything/run.bashrc` and persist between terminal sessions.

List shortcuts:

```bash
run -mysc
```

Shortcut templates are shell commands created by the user. Only save commands you trust.

## Write and execute temporary code

```bash
run -w -cpp 'int main(){return 0;}'
run -w -py 'print("hello")'
```

## Other commands

```bash
run --execute ./program
run --version
run --help
```

## Supported types

`.py` `.js` `.ts` `.java` `.cs` `.go` `.php` `.cpp` `.c` `.rs` `.kt` `.swift` `.dart` `.rb` `.sql` `.sh` `.ps1` `.lua` `.m` `.mm`

Run Anything uses tools already installed on the system. It can ask to install some missing tools through the operating system's package manager when supported. Otherwise, install the missing compiler or runtime with your system's package manager. Availability depends on the OS and package repositories.

## Terminal output behavior

- Compiled programs show only `Compiling...` before the compiler runs (compiler diagnostics may still appear).
- After a successful build, the terminal is cleared immediately before the program starts.
- Interpreted programs start after the terminal is cleared, without extra status messages.

### Notes

- PHP files are started as a local development server; Run Anything asks for a port.
- SQL files are executed against a temporary in-memory SQLite database.
- C# support is intended for simple single-file console programs.
- Java source-file mode assumes the main class name matches the filename and does not handle custom package layouts.
- Objective-C and Objective-C++ support depends on the compiler and runtime libraries available on the operating system.
- `run -w` creates a temporary source file and removes it after execution.

## License

Licensed under the GNU General Public License v2.0 only. See [LICENSE](LICENSE).

SPDX-License-Identifier: GPL-2.0-only
