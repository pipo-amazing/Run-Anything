#!/usr/bin/env bash
# Run Anything V3
# Source this file from the launcher; do not execute run "$@" here.

RUN_CONFIG_FILE="${BASH_SOURCE[0]}"
declare -gA RUN_SHORTCUTS=()

run_banner() {
    printf '%s\n' '=========================================='
    printf '%s\n' 'Run Anything'
    printf '%s\n' '=========================================='
}

run_end() {
    local status="${1:-0}"
    if (( status == 0 )); then
        printf '%s\n' 'End.'
    else
        printf 'End. Exit code: %s\n' "$status"
    fi
    printf '%s\n' '=========================================='
    return "$status"
}

run_help() {
    cat <<'EOF'
Run Anything V3

Usage:
  run <file> [program arguments...]
  run -<type> <file> [program arguments...]
  run --<compiler/runtime> [compiler options] <file> [program arguments...]
  run --execute <executable> [arguments...]
  run -w -<type> "source code"
  run -how [-<type> | --<compiler/runtime>]
  run --shortcut <name> "<command template>"
  run -mysc

Options:
  -h, -help, --help       Show this help
  -v, --version           Show version
  -mysc                   List saved shortcuts
  --shortcut              Create or update a shortcut
  --execute                Execute an existing executable
  -w, --write              Write temporary source code and run it
  -how                    Show native run/compile instructions

V3 languages:
  py js ts java cs go php cpp c rs kt swift dart rb sql sh ps1 lua m mm

Shortcut placeholders:
  $$       First argument (usually a source filename)
  $name    Next argument, in order of appearance (e.g. $port)

Execution output:
  Compiled languages print only "Compiling..." before compilation.
  The terminal is cleared after a successful build and before execution.

Examples:
  run main.cpp
  run -cpp main.cpp
  run --g++ -O3 main.cpp
  run -how -cpp
  run -how --g++
  run --shortcut cpp "run -cpp $$"
  run cpp main.cpp
EOF
}

run_version() {
    printf 'Run Anything V3.0.0\n'
}

run_type_from_file() {
    local file="$1"
    case "${file##*.}" in
        py)  printf py ;;
        js)  printf js ;;
        ts)  printf ts ;;
        java) printf java ;;
        cs)  printf cs ;;
        go)  printf go ;;
        php) printf php ;;
        cpp|cc|cxx|C) printf cpp ;;
        c)   printf c ;;
        rs)  printf rs ;;
        kt|kts) printf kt ;;
        swift) printf swift ;;
        dart) printf dart ;;
        rb)  printf rb ;;
        sql) printf sql ;;
        sh)  printf sh ;;
        ps1) printf ps1 ;;
        lua) printf lua ;;
        m)   printf m ;;
        mm)  printf mm ;;
        *)   return 1 ;;
    esac
}

run_native_how() {
    local target="${1:-}"
    case "$target" in
        "" )
            cat <<'EOF'
Native how-to topics:
  run -how -py       Python
  run -how -js       JavaScript
  run -how -ts       TypeScript
  run -how -java     Java
  run -how -cs       C#
  run -how -go       Go
  run -how -php      PHP
  run -how -cpp      C++
  run -how -c        C
  run -how -rs       Rust
  run -how -kt       Kotlin
  run -how -swift    Swift
  run -how -dart     Dart
  run -how -rb       Ruby
  run -how -sql      SQL (SQLite)
  run -how -sh       Shell
  run -how -ps1      PowerShell
  run -how -lua      Lua
  run -how -m        Objective-C
  run -how -mm       Objective-C++
  run -how --g++     g++
  run -how --clang++ clang++
  run -how --gcc     GCC
  run -how --clang   Clang
  run -how --lua     Lua runtime
EOF
            return 0
            ;;
        --g++|--clang++|--gcc|--clang|--lua)
            local tool="${target#--}"
            printf 'Native usage for %s:\n\n' "$tool"
            case "$tool" in
                g++|clang++)
                    printf '%s\n' "$tool -std=c++17 main.cpp -o main" './main'
                    ;;
                gcc|clang)
                    printf '%s\n' "$tool main.c -o main" './main'
                    ;;
                lua)
                    printf '%s\n' 'lua main.lua'
                    ;;
            esac
            return 0
            ;;
        -*)
            target="${target#-}"
            ;;
    esac

    case "$target" in
        py)   printf '%s\n' 'python3 main.py' ;;
        js)   printf '%s\n' 'node main.js' ;;
        ts)   printf '%s\n' 'npx tsx main.ts' ;;
        java) printf '%s\n' 'javac Main.java' 'java Main' ;;
        cs)   printf '%s\n' 'dotnet new console -n MyApp' 'Replace MyApp/Program.cs with your code, then:' 'dotnet run --project MyApp' ;;
        go)   printf '%s\n' 'go run main.go' ;;
        php)  printf '%s\n' 'php main.php' 'For a local web server:' 'php -S 127.0.0.1:8000 main.php' ;;
        cpp)  printf '%s\n' 'g++ -std=c++17 main.cpp -o main' './main' ;;
        c)    printf '%s\n' 'gcc main.c -o main' './main' ;;
        rs)   printf '%s\n' 'rustc main.rs -o main' './main' ;;
        kt)   printf '%s\n' 'kotlinc main.kt -include-runtime -d main.jar' 'java -jar main.jar' ;;
        swift) printf '%s\n' 'swift main.swift' 'Or compile:' 'swiftc main.swift -o main && ./main' ;;
        dart) printf '%s\n' 'dart run main.dart' ;;
        rb)   printf '%s\n' 'ruby main.rb' ;;
        sql)  printf '%s\n' 'sqlite3 database.db < main.sql' ;;
        sh)   printf '%s\n' 'bash main.sh' ;;
        ps1)  printf '%s\n' 'pwsh -File main.ps1' ;;
        lua)  printf '%s\n' 'lua main.lua' ;;
        m)    printf '%s\n' 'clang main.m -o main' './main' 'On Linux, Objective-C runtime development packages may also be required.' ;;
        mm)   printf '%s\n' 'clang++ main.mm -o main' './main' 'On Linux, Objective-C++ runtime development packages may also be required.' ;;
        *)    printf 'No native how-to is available for: %s\n' "$target"; return 1 ;;
    esac
}

run_install_runner() {
    local type="$1"
    local package=""
    case "$type" in
        py) package="python3" ;;
        js) package="nodejs" ;;
        ts) package="nodejs npm" ;;
        java) package="default-jdk" ;;
        cs) package="dotnet-sdk-8.0" ;;
        go) package="golang-go" ;;
        php) package="php-cli" ;;
        cpp|mm) package="g++ clang" ;;
        c|m) package="gcc clang" ;;
        rs) package="rustc" ;;
        kt) package="kotlin" ;;
        rb) package="ruby" ;;
        sql) package="sqlite3" ;;
        sh) package="bash" ;;
        ps1) package="powershell" ;;
        lua) package="lua5.4" ;;
        swift|dart)
            printf 'Automatic installation is not configured for %s on Kali.\n' "$type" >&2
            return 1
            ;;
        *) return 1 ;;
    esac

    if ! command -v apt-get >/dev/null 2>&1; then
        printf 'Automatic installation requires apt-get.\n' >&2
        return 1
    fi
    local answer
    read -r -p "Runner missing. Install package(s) '$package'? [y/N] " answer
    [[ "$answer" =~ ^[Yy]$ ]] || return 1
    sudo apt-get update && sudo apt-get install -y $package || return 1
    if [[ "$type" == ts ]]; then
        sudo npm install -g tsx || return 1
    fi
}

run_pick_runner() {
    local type="$1"
    local candidate
    local -a available=()

    case "$type" in
        py) for candidate in python3 python; do command -v "$candidate" >/dev/null 2>&1 && available+=("$candidate"); done ;;
        js) for candidate in node bun deno; do command -v "$candidate" >/dev/null 2>&1 && available+=("$candidate"); done ;;
        ts) for candidate in tsx ts-node deno; do command -v "$candidate" >/dev/null 2>&1 && available+=("$candidate"); done ;;
        java) if command -v javac >/dev/null 2>&1 && command -v java >/dev/null 2>&1; then available+=(javac); fi ;;
        cs) command -v dotnet >/dev/null 2>&1 && available+=(dotnet) ;;
        go) command -v go >/dev/null 2>&1 && available+=(go) ;;
        php) command -v php >/dev/null 2>&1 && available+=(php) ;;
        cpp|mm) for candidate in g++ clang++; do command -v "$candidate" >/dev/null 2>&1 && available+=("$candidate"); done ;;
        c|m) for candidate in gcc clang; do command -v "$candidate" >/dev/null 2>&1 && available+=("$candidate"); done ;;
        rs) command -v rustc >/dev/null 2>&1 && available+=(rustc) ;;
        kt) command -v kotlinc >/dev/null 2>&1 && available+=(kotlinc) ;;
        swift) command -v swiftc >/dev/null 2>&1 && available+=(swiftc) ;;
        dart) command -v dart >/dev/null 2>&1 && available+=(dart) ;;
        rb) command -v ruby >/dev/null 2>&1 && available+=(ruby) ;;
        sql) command -v sqlite3 >/dev/null 2>&1 && available+=(sqlite3) ;;
        sh) command -v bash >/dev/null 2>&1 && available+=(bash) ;;
        ps1) command -v pwsh >/dev/null 2>&1 && available+=(pwsh) ;;
        lua) command -v lua >/dev/null 2>&1 && available+=(lua) ;;
    esac

    if (( ${#available[@]} == 0 )); then
        if run_install_runner "$type"; then
            run_pick_runner "$type"
            return $?
        fi
        printf 'No Runner found for type: %s\n' "$type" >&2
        return 1
    fi

    if (( ${#available[@]} == 1 )); then
        RUN_SELECTED="${available[0]}"
        return 0
    fi

    printf 'Select Runner for %s:\n' "$type"
    local i
    for i in "${!available[@]}"; do
        printf '  %d) %s\n' "$((i + 1))" "${available[$i]}"
    done
    local choice
    read -r -p 'Choice: ' choice
    if [[ ! "$choice" =~ ^[0-9]+$ ]] || (( choice < 1 || choice > ${#available[@]} )); then
        printf 'Invalid selection.\n' >&2
        return 1
    fi
    RUN_SELECTED="${available[$((choice - 1))]}"
}

run_execute_type() {
    local type="$1"
    local file="$2"
    shift 2
    local runner="${RUN_SELECTED:-}"
    local tmpdir=""
    local output=""
    local port=""
    local status=0

    if [[ ! -f "$file" ]]; then
        printf 'File not found: %s\n' "$file" >&2
        return 1
    fi
    if [[ -z "$runner" ]]; then
        run_pick_runner "$type" || return 1
        runner="$RUN_SELECTED"
    fi

    case "$type" in
        py)
            clear
            "$runner" "$file" "$@"; status=$?
            ;;
        js)
            clear
            case "$runner" in
                deno) "$runner" run "$file" "$@" ;;
                *) "$runner" "$file" "$@" ;;
            esac
            status=$?
            ;;
        ts)
            clear
            case "$runner" in
                deno) "$runner" run "$file" "$@" ;;
                *) "$runner" "$file" "$@" ;;
            esac
            status=$?
            ;;
        java)
            tmpdir="$(mktemp -d)" || return 1
            printf 'Compiling...\n'
            if ! javac -d "$tmpdir" "$file"; then status=1
            else
                clear
                local classname
                classname="$(basename "$file")"
                classname="${classname%.*}"
                java -cp "$tmpdir" "$classname" "$@"; status=$?
            fi
            rm -rf "$tmpdir"
            ;;
        cs)
            tmpdir="$(mktemp -d)" || return 1
            printf 'Compiling...\n'
            if ! dotnet new console --output "$tmpdir/project" --force >/dev/null 2>&1; then
                printf 'Could not create a temporary .NET project.\n' >&2
                status=1
            else
                cp "$file" "$tmpdir/project/Program.cs"
                if dotnet build "$tmpdir/project" --nologo --verbosity quiet >/dev/null; then
                    clear
                    dotnet "$tmpdir/project/bin/Debug/"*/"project.dll" "$@"; status=$?
                else status=1
                fi
            fi
            rm -rf "$tmpdir"
            ;;
        go)
            tmpdir="$(mktemp -d)" || return 1
            output="$tmpdir/program"
            printf 'Compiling...\n'
            if go build -o "$output" "$file"; then
                clear
                "$output" "$@"; status=$?
            else status=1
            fi
            rm -rf "$tmpdir"
            ;;
        php)
            read -r -p 'Port (default 8000): ' port
            port="${port:-8000}"
            if [[ ! "$port" =~ ^[0-9]+$ ]] || (( port < 1 || port > 65535 )); then
                printf 'Invalid port.\n' >&2
                status=1
            else
                clear
                php -S "127.0.0.1:$port" "$file"; status=$?
            fi
            ;;
        cpp|mm|c|m)
            tmpdir="$(mktemp -d)" || return 1
            output="$tmpdir/program"
            printf 'Compiling...\n'
            if [[ "$type" == mm && "$runner" != clang++ ]]; then
                printf 'Objective-C++ requires clang++ in this configuration.\n' >&2
                status=1
            elif [[ "$type" == m && "$runner" != clang && "$runner" != gcc ]]; then
                printf 'Objective-C requires clang or gcc.\n' >&2
                status=1
            elif "$runner" "$file" -o "$output"; then
                clear
                "$output" "$@"; status=$?
            else
                status=1
            fi
            rm -rf "$tmpdir"
            ;;
        rs)
            tmpdir="$(mktemp -d)" || return 1
            output="$tmpdir/program"
            printf 'Compiling...\n'
            if rustc "$file" -o "$output"; then
                clear
                "$output" "$@"; status=$?
            else status=1
            fi
            rm -rf "$tmpdir"
            ;;
        kt)
            tmpdir="$(mktemp -d)" || return 1
            output="$tmpdir/program.jar"
            printf 'Compiling...\n'
            if kotlinc "$file" -include-runtime -d "$output"; then
                clear
                java -jar "$output" "$@"; status=$?
            else status=1
            fi
            rm -rf "$tmpdir"
            ;;
        swift)
            tmpdir="$(mktemp -d)" || return 1
            output="$tmpdir/program"
            printf 'Compiling...\n'
            if swiftc "$file" -o "$output"; then
                clear
                "$output" "$@"; status=$?
            else status=1
            fi
            rm -rf "$tmpdir"
            ;;
        dart)
            clear
            dart run "$file" "$@"; status=$?
            ;;
        rb)
            clear
            ruby "$file" "$@"; status=$?
            ;;
        sql)
            clear
            sqlite3 :memory: < "$file"; status=$?
            ;;
        sh)
            clear
            bash "$file" "$@"; status=$?
            ;;
        ps1)
            clear
            pwsh -File "$file" "$@"; status=$?
            ;;
        lua)
            clear
            lua "$file" "$@"; status=$?
            ;;
        *)
            printf 'Unsupported type: %s\n' "$type" >&2
            status=1
            ;;
    esac

    return "$status"
}

run_shell_quote() {
    printf '%q' "$1"
}

run_shortcut_list() {
    run_banner
    printf '%s\n\n' 'Saved shortcuts:'
    if (( ${#RUN_SHORTCUTS[@]} == 0 )); then
        printf '%s\n' '(none)'
    else
        local name
        for name in "${!RUN_SHORTCUTS[@]}"; do
            printf '%-16s -> %s\n' "$name" "${RUN_SHORTCUTS[$name]}"
        done | sort
    fi
    printf '%s\n' '=========================================='
}

run_shortcut_save() {
    local name="${1:-}"
    local command_text="${2:-}"
    if [[ ! "$name" =~ ^[A-Za-z0-9_-]+$ ]] || [[ -z "$command_text" ]]; then
        printf 'Usage: run --shortcut <name> "<command template>"\n' >&2
        return 2
    fi
    local quoted
    printf -v quoted '%q' "$command_text"
    printf '\n# Shortcut: %s\nRUN_SHORTCUTS[%s]=%s\n' "$name" "$name" "$quoted" >> "$RUN_CONFIG_FILE"
    RUN_SHORTCUTS["$name"]="$command_text"
    printf 'Shortcut "%s" saved.\n' "$name"
}

run_shortcut_execute() {
    local name="$1"
    shift
    local command_text="${RUN_SHORTCUTS[$name]}"
    local file_arg="${1:-}"
    if [[ -z "$command_text" ]]; then
        printf 'Unknown shortcut: %s\n' "$name" >&2
        return 1
    fi
    if [[ "$command_text" == *'$$'* ]]; then
        if (( $# < 1 )); then
            printf 'Shortcut "%s" needs a file argument.\n' "$name" >&2
            return 2
        fi
        local quoted_file
        quoted_file="$(run_shell_quote "$file_arg")"
        command_text="${command_text//\$\$/$quoted_file}"
        shift
    fi

    while [[ "$command_text" =~ \$([A-Za-z_][A-Za-z0-9_]*) ]]; do
        local variable="${BASH_REMATCH[1]}"
        if (( $# < 1 )); then
            printf 'Shortcut "%s" needs a value for $%s.\n' "$name" "$variable" >&2
            return 2
        fi
        local quoted_value
        quoted_value="$(run_shell_quote "$1")"
        local token="\$$variable"
        command_text="${command_text//"$token"/$quoted_value}"
        shift
    done

    if (( $# > 0 )); then
        local extra
        for extra in "$@"; do
            command_text+=" $(run_shell_quote "$extra")"
        done
    fi

    bash -c "$command_text"
}

run_execute_override() {
    local compiler="$1"
    shift
    local -a compiler_options=()
    local file=""
    local -a program_args=()
    local arg type

    while (( $# > 0 )); do
        arg="$1"
        if [[ "$arg" == *.* ]] && run_type_from_file "$arg" >/dev/null 2>&1; then
            file="$arg"
            shift
            break
        fi
        compiler_options+=("$arg")
        shift
    done
    if [[ -z "$file" ]]; then
        printf 'Usage: run --%s [compiler options] <source-file> [program arguments...]\n' "$compiler" >&2
        return 2
    fi
    program_args=("$@")
    if ! command -v "$compiler" >/dev/null 2>&1; then
        printf 'Compiler/Runtime not found: %s\n' "$compiler" >&2
        return 127
    fi
    type="$(run_type_from_file "$file")" || {
        printf 'Unsupported source file: %s\n' "$file" >&2
        return 1
    }

    case "$compiler:$type" in
        g++:cpp|clang++:cpp|gcc:c|clang:c|clang++:mm|clang:m|gcc:m|lua:lua|node:js|bun:js|deno:js|tsx:ts|ts-node:ts|deno:ts|python3:py|python:py|ruby:rb|go:go|swift:swift|swiftc:swift|dart:dart|php:php|bash:sh|pwsh:ps1|rustc:rs|kotlinc:kt|sqlite3:sql)
            ;;
        *)
            printf '%s does not have a configured runner for .%s files.\n' "$compiler" "${file##*.}" >&2
            return 2
            ;;
    esac

    RUN_SELECTED="$compiler"
    if [[ "$type" == cpp || "$type" == c || "$type" == mm || "$type" == m ]]; then
        local tmpdir output status
        tmpdir="$(mktemp -d)" || return 1
        output="$tmpdir/program"
        printf 'Compiling...\n'
        if "$compiler" "${compiler_options[@]}" "$file" -o "$output"; then
            clear
            "$output" "${program_args[@]}"
            status=$?
        else
            status=1
        fi
        rm -rf "$tmpdir"
        return "$status"
    else
        if (( ${#compiler_options[@]} > 0 )); then
            printf 'Compiler options are only supported for compiled C/C++/Objective-C/Objective-C++ files.\n' >&2
            return 2
        fi
        run_execute_type "$type" "$file" "${program_args[@]}"
    fi
}

run() {
    if (( $# == 0 )); then
        run_help
        return 0
    fi

    case "$1" in
        --help|-h|-help) run_help; return 0 ;;
        --version|-v) run_version; return 0 ;;
        -mysc) run_shortcut_list; return 0 ;;
        --shortcut)
            if (( $# < 3 )); then
                printf 'Usage: run --shortcut <name> "<command template>"\n' >&2
                return 2
            fi
            run_shortcut_save "$2" "$3"
            return $?
            ;;
        --execute)
            shift
            if (( $# == 0 )); then printf 'Usage: run --execute <executable> [arguments...]\n' >&2; return 2; fi
            clear
            "$@"
            return $?
            ;;
        -how)
            shift
            run_native_how "${1:-}"
            return $?
            ;;
        -w|--write)
            shift
            local write_type="${1#-}"
            if [[ "$1" != -* ]] || (( $# < 2 )); then
                printf 'Usage: run -w -<type> "source code"\n' >&2
                return 2
            fi
            shift
            local source_code="$1"
            shift
            local extension="$write_type"
            [[ "$extension" == cpp ]] && extension=cpp
            local temp_source
            temp_source="$(mktemp --suffix=".$extension")" || return 1
            printf '%s\n' "$source_code" > "$temp_source"
            run_execute_type "$write_type" "$temp_source" "$@"
            local write_status=$?
            rm -f "$temp_source"
            return "$write_status"
            ;;
    esac

    # A shortcut name is a positional command: run cpp main.cpp
    if [[ -n "${RUN_SHORTCUTS[$1]+x}" ]]; then
        local shortcut_name="$1"
        shift
        run_shortcut_execute "$shortcut_name" "$@"
        return $?
    fi

    # Compiler/runtime override: run --g++ [options] file [program args]
    if [[ "$1" == --* ]]; then
        local override="${1#--}"
        shift
        run_execute_override "$override" "$@"
        return $?
    fi

    local type file
    if [[ "$1" == -* ]]; then
        type="${1#-}"
        shift
        if (( $# == 0 )); then
            printf 'Missing source file.\n' >&2
            return 2
        fi
        file="$1"
        shift
    else
        file="$1"
        shift
        type="$(run_type_from_file "$file")" || {
            printf 'Unknown file type: %s\n' "${file##*.}" >&2
            return 1
        }
    fi

    run_execute_type "$type" "$file" "$@"
}
