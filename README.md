# Run Anything

Run Anything is a small Bash command for detecting, compiling, and running common source files from the terminal.

## Installation (Kali Linux / Bash)

Place the repository at `~/s/run_anything/`, so the main file is:

```text
~/s/run_anything/run.bashrc
```

Run these commands once:

```bash
mkdir -p ~/s/run_cmd
grep -qxF 'source "$HOME/s/run_anything/run.bashrc"' ~/.bashrc || echo 'source "$HOME/s/run_anything/run.bashrc"' >> ~/.bashrc
source ~/s/run_anything/run.bashrc
```

The `source` line in `~/.bashrc` loads Run Anything automatically whenever a new Bash terminal starts. The final `source` loads it immediately in the current terminal.

After installation, use `run` directly. No separate launcher or PATH setup is needed.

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

`$$` is replaced by the first argument. Named placeholders such as `$port` consume the next argument in order:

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

Run Anything uses tools already installed on the system. It can ask to install some missing tools through `apt-get`; availability depends on your Kali repositories.

## Terminal output behavior

- Compiled programs show only `Compiling...` before the compiler runs (compiler diagnostics may still appear).
- After a successful build, the terminal is cleared immediately before the program starts.
- Interpreted programs start after the terminal is cleared, without extra status messages.

### Notes

- PHP files are started as a local development server; Run Anything asks for a port.
- SQL files are executed against a temporary in-memory SQLite database.
- C# support is intended for simple single-file console programs.
- Java source-file mode assumes the main class name matches the filename and does not handle custom package layouts.
- Objective-C and Objective-C++ support depends on the compiler and runtime libraries available on the operating system. On Linux, Foundation-based programs may require GNUstep.
- `run -w` creates a temporary source file and removes it after execution.

## License

Licensed under the GNU General Public License v2.0 only. See [LICENSE](LICENSE).

SPDX-License-Identifier: GPL-2.0-only
