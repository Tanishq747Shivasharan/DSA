#!/usr/bin/env bash
# Compile a C/C++ file, run it with input.txt as stdin, write its stdout to output.txt.
#
# Usage:  ./run.sh <source-file> [c|cpp]
#   The language is picked from the file extension (.c = C, .cpp/.cc/.cxx = C++).
#   Pass c or cpp as a second argument to override it.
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
    FLAGS="-Wall"
    LIBS="-lm"
else
    CANDIDATES="g++ clang++ c++"
    COMPILER=${CXX:-}
    FLAGS="-std=c++17 -Wall"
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

"$EXE" < "$IN" > "$OUT"
rc=$?
if [ $rc -ne 0 ]; then
    echo "Program exited with status $rc." >&2
    if [ $rc -gt 128 ]; then
        echo "(Status above 128 usually means a crash, e.g. 139 = segmentation fault.)" >&2
    fi
    exit $rc
fi

echo "Done. Output written to output.txt"
exit 0
