# DSA Practice

My C and C++ data-structures and algorithms practice. This repo includes a tiny input/output testing setup so you never have to type test input into the terminal.

**Write code → put inputs in `input.txt` → run → read `output.txt`.**

## What it does

`run.sh` (Linux/macOS) and `run.bat` (Windows) do four things:

1. Compile the C/C++ file you pick.
2. Run it with the **whole contents of `input.txt`** as its standard input (exactly as if you had typed it).
3. Save everything the program prints to **`output.txt`**, replacing the old contents.
4. Delete the compiled program, so no `.exe` or build files are left in the repo.

Compiler errors and runtime errors still show up in the terminal. The script exits with your program's own exit status.

## One-time setup

You need a C/C++ compiler that works from the terminal. Install it once, then check it:

```
gcc --version
g++ --version
```

If both print a version, you are done. (On macOS these show Apple clang, which is fine.)

**Windows** (MSYS2 + MinGW-w64):

1. Install MSYS2 from https://www.msys2.org
2. Open the "MSYS2 UCRT64" terminal and run:
   ```
   pacman -S --needed base-devel mingw-w64-ucrt-x86_64-toolchain
   ```
3. Add `C:\msys64\ucrt64\bin` to your Windows `Path` environment variable.
4. Close and reopen VS Code, then run the version check above.

**Ubuntu / Debian Linux:**

```
sudo apt update
sudo apt install build-essential
```

**macOS:**

```
xcode-select --install
```

On Linux/macOS, make the script runnable once:

```
chmod +x run.sh
```

Prefer a different compiler? Set `CC` (for C) or `CXX` (for C++), for example `CXX=clang++ ./run.sh main.cpp`.

## Entering input

Open `input.txt` and type exactly what your program would read from the keyboard. Several test cases can sit in the same file; your program decides how to read them.

```
3
10 20
30 40
50 60
```

Here the first number is the count of test cases, followed by one pair per line. The scripts do not parse the file, so the format is whatever your program expects.

**Your program must actually read the input.** Numbers written directly in `main()` (like `checkPrime(5)`) ignore `input.txt`. Read them with `cin` / `scanf` instead:

```cpp
int t; cin >> t;          // number of test cases
while (t--) {
    int n; cin >> n;      // one test case
    cout << n << "\n";
}
```

## Running a program

Run these from the repo root, in the VS Code terminal (`` Ctrl+` ``).

| | Linux / macOS | Windows |
|---|---|---|
| C++ | `./run.sh perfect.cpp` | `.\run.bat perfect.cpp` |
| C | `./run.sh main.c` | `.\run.bat main.c` |
| File in a folder | `./run.sh "StriversA2Z_DSA_SHEET/Basic Maths/GCD.cpp"` | `.\run.bat "StriversA2Z_DSA_SHEET\Basic Maths\GCD.cpp"` |

- The language comes from the extension: `.c` is C; `.cpp`, `.cc` and `.cxx` are C++.
- To force it, add `c` or `cpp` as a second argument: `./run.sh mycode.txt cpp`.
- Put quotes around any path with spaces.

### Try it

Save this as `sum_pairs.cpp`. It works with the sample `input.txt` above:

```cpp
#include <iostream>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        int a, b;
        cin >> a >> b;
        cout << a + b << "\n";
    }
    return 0;
}
```

Then run `./run.sh sum_pairs.cpp` (or `.\run.bat sum_pairs.cpp`). `output.txt` becomes:

```
30
70
110
```

## Safety limits (infinite loops, stack overflow, memory)

A buggy program can never freeze VS Code, because the scripts stop it automatically:

| Problem | What happens | Exit status |
|---|---|---|
| Infinite loop | Stopped after 5 seconds | 124 |
| Infinite printing | Stopped when `output.txt` reaches 5 MB | 153 |
| Using too much memory | Stopped at 1024 MB | 134 (Linux/macOS) / 137 (Windows) |
| Infinite recursion (stack overflow) | The OS crashes it at once, with a clear message | 139 (Linux/macOS) |

The terminal says which one happened. If your program legitimately needs more, raise the limit for one run:

```
TIME_LIMIT=10 MEM_MB=2048 ./run.sh main.cpp          # Linux / macOS
set TIME_LIMIT=10 & set MEM_MB=2048 & run.bat main.cpp   # Windows
```

Notes: if a program is killed, `output.txt` only holds what it had already flushed. `endl` flushes; plain `"\n"` may not, so the last lines can be missing. On macOS the memory limit may not be enforced; the time and output limits always are.

## Viewing the output

In VS Code, open `input.txt`, then drag `output.txt` to the right side of the editor (or press `Ctrl+\` to split). VS Code reloads `output.txt` by itself after every run, so edit the input, run again, and the output updates.

## Troubleshooting

| Problem | Fix |
|---|---|
| `g++: command not found` / `'g++' is not recognized` | The compiler is not installed or not on your `Path`. Redo the setup, then restart VS Code so it sees the new `Path`. |
| `Permission denied` on `./run.sh` | Run `chmod +x run.sh` once, or use `bash run.sh main.c`. |
| `bad interpreter` or `\r` errors from `run.sh` | The file got Windows line endings. Run `sed -i 's/\r$//' run.sh` (on macOS: `sed -i '' 's/\r$//' run.sh`). |
| `Compilation failed` | Read the error lines above it: they give the file, line number and reason. `output.txt` is emptied on a failed build so you never read stale output. |
| `Error: source file not found` | Check the path and spelling, and quote paths that contain spaces. |
| `cannot tell if ... is C or C++` | Add `c` or `cpp` after the file name. |
| `output.txt` is empty after a successful run | Your program printed nothing. Check that it uses `cout`/`printf` and that it reads the input in the format you typed. |
| `Program exited with status N` | Your program returned a non-zero code. Status `139` on Linux/macOS usually means a segmentation fault (bad array index, null pointer). |
| `Time limit exceeded` | Infinite loop, or the code is too slow for the input. Check loop conditions, or raise `TIME_LIMIT` if the work is genuinely big. |
| `Output too large` | An infinite print loop. Check the loop that contains `cout` / `printf`. |
| Program seems stuck | It cannot hang for more than the time limit. If it ends with no output, it may be reading more numbers than `input.txt` has. |
| Your program asks for input but gets none | Make sure `input.txt` is saved (the dot on its tab means unsaved changes). |
