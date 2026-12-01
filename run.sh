#!/usr/bin/env bash
# Compile a C/C++ file, run it with input.txt as stdin, write its stdout to output.txt.
#
# Usage:  ./run.sh <source-file> [c|cpp]
#   The language is picked from the file extension (.c = C, .cpp/.cc/.cxx = C++).
#   Pass c or cpp as a second argument to override it.
#
# Safety limits, so a buggy program can never freeze your editor.
# Change them for one run like this:  TIME_LIMIT=10 ./run.sh main.cpp
#   TIME_LIMIT  seconds the program may run              (default 5)
#   MEM_MB      memory the program may use, in MB        (default 1024)
#   OUT_MB      largest output.txt allowed, in MB        (default 5)
#
# Optional: set CC / CXX to use a specific compiler, e.g.  CXX=clang++ ./run.sh a.cpp

if [ $# -lt 1 ] || [ $# -gt 2 ]; then
    echo "Usage: ./run.sh <source-file> [c|cpp]" >&2
    echo "Example: ./run.sh main.c" >&2
    exit 2
fi

SRC=$1
ROOT=$(cd "$(dirname "$0")" && pwd)
IN="$ROOT/input.txt"
OUT="$ROOT/output.txt"

TIME_LIMIT=${TIME_LIMIT:-5}
MEM_MB=${MEM_MB:-1024}
OUT_MB=${OUT_MB:-5}
for v in "$TIME_LIMIT" "$MEM_MB" "$OUT_MB"; do
    case $v in
        ''|*[!0-9]*)
            echo "Error: TIME_LIMIT, MEM_MB and OUT_MB must be whole numbers." >&2
            exit 2 ;;
    esac
done

if [ ! -f "$SRC" ]; then
    echo "Error: source file not found: $SRC" >&2
    exit 2
fi
if [ ! -f "$IN" ]; then
    echo "Error: input.txt not found at $IN" >&2
    exit 2
fi

# Decide C or C++.
case "${2:-}" in
    c|C)                        LANG_SEL=c ;;
    cpp|CPP|c++|C++|cxx|cc)     LANG_SEL=cpp ;;
    "")
        case "$SRC" in
            *.c)                  LANG_SEL=c ;;
            *.cpp|*.cc|*.cxx|*.C) LANG_SEL=cpp ;;
            *)
                echo "Error: cannot tell if '$SRC' is C or C++. Add 'c' or 'cpp' as the second argument." >&2
                exit 2 ;;
        esac ;;
    *)
        echo "Error: language must be 'c' or 'cpp' (got '$2')." >&2
        exit 2 ;;
esac

# Pick a compiler from the user's environment (nothing is hardcoded).
if [ "$LANG_SEL" = c ]; then
    CANDIDATES="gcc clang cc"
    COMPILER=${CC:-}
    FLAGS="-x c -Wall"      # -x forces C, so the [c|cpp] override works with any extension
    LIBS="-lm"
else
    CANDIDATES="g++ clang++ c++"
    COMPILER=${CXX:-}
    FLAGS="-x c++ -std=c++17 -Wall"   # -x forces C++, so the [c|cpp] override works with any extension
    LIBS=""
fi
if [ -z "$COMPILER" ]; then
    for c in $CANDIDATES; do
        if command -v "$c" >/dev/null 2>&1; then
            COMPILER=$c
            break
        fi
    done
fi
if [ -z "$COMPILER" ]; then
    echo "Error: no $LANG_SEL compiler found (looked for: $CANDIDATES)." >&2
    echo "Install one (see README.md, 'One-time setup') or set CC / CXX." >&2
    exit 127
fi

# Build in a temporary folder so the repository stays clean.
TMP=$(mktemp -d 2>/dev/null || mktemp -d -t dsa)
trap 'rm -rf "$TMP"' EXIT
EXE="$TMP/prog.exe"   # .exe is just a name on Linux/macOS, and keeps Git Bash on Windows happy

# Clear the old output first so a failed build never leaves stale results behind.
: > "$OUT"

# $COMPILER, $FLAGS and $LIBS are intentionally unquoted so extra words split apart.
$COMPILER $FLAGS "$SRC" -o "$EXE" $LIBS
rc=$?
if [ $rc -ne 0 ]; then
    echo "Compilation failed (exit status $rc)." >&2
    exit $rc
fi

# Run the program with limits. The subshell sets the limits and then becomes the program.
#   ulimit -f : biggest file it may write (in 1 KB blocks), stops endless printing
#   ulimit -v : biggest memory it may use (in KB); not supported on every macOS version
(
    ulimit -f $((OUT_MB * 1024)) 2>/dev/null
    ulimit -v $((MEM_MB * 1024)) 2>/dev/null
    exec "$EXE"
) < "$IN" > "$OUT" &
pid=$!

# Watchdog: kills the program if it runs longer than TIME_LIMIT seconds.
(
    n=0
    while kill -0 "$pid" 2>/dev/null; do
        if [ "$n" -ge $((TIME_LIMIT * 5)) ]; then
            : > "$TMP/timeout"
            kill -9 "$pid" 2>/dev/null
            exit 0
        fi
        sleep 0.2
        n=$((n + 1))
    done
) &
watchdog=$!

{ wait "$pid"; } 2>/dev/null
rc=$?
# Let the watchdog notice the program is gone and exit on its own (no stray process,
# and no signal, so the terminal stays clean).
wait "$watchdog" 2>/dev/null

if [ -f "$TMP/timeout" ]; then
    echo "Time limit exceeded: stopped after ${TIME_LIMIT}s (probably an infinite loop)." >&2
    echo "Text the program already flushed is in output.txt. Allow more time with: TIME_LIMIT=10 ./run.sh $SRC" >&2
    exit 124
fi

if [ $rc -ne 0 ]; then
    echo "Program exited with status $rc." >&2
    case $rc in
        139) echo "Segmentation fault: bad array index, null pointer, out of memory, or infinite recursion (stack overflow)." >&2 ;;
        134) echo "Aborted: often out of memory (std::bad_alloc, limit ${MEM_MB} MB) or a failed assert." >&2 ;;
        136) echo "Floating point exception: usually division by zero." >&2 ;;
        153) echo "Output too large: stopped at ${OUT_MB} MB (probably an infinite print loop)." >&2 ;;
    esac
    exit $rc
fi

echo "Done. Output written to output.txt"
exit 0
