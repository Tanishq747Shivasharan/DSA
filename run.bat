@echo off
rem Compile a C/C++ file, run it with input.txt as stdin, write its stdout to output.txt.
rem
rem Usage:  run.bat <source-file> [c|cpp]
rem   The language is picked from the file extension (.c = C, .cpp/.cc/.cxx = C++).
rem   Pass c or cpp as a second argument to override it.
rem
rem Safety limits, so a buggy program can never freeze your editor.
rem Change them for one run like this:  set TIME_LIMIT=10 ^& run.bat main.cpp
rem   TIME_LIMIT  seconds the program may run              (default 5)
rem   MEM_MB      memory the program may use, in MB        (default 1024)
rem   OUT_MB      largest output.txt allowed, in MB        (default 5)
rem
rem Optional: set CC / CXX to use a specific compiler.

setlocal EnableExtensions

if "%~1"=="" goto usage
if not "%~3"=="" goto usage

set "SRC=%~1"
set "LANGOPT=%~2"
set "IN=%~dp0input.txt"
set "OUT=%~dp0output.txt"

if not defined TIME_LIMIT set "TIME_LIMIT=5"
if not defined MEM_MB set "MEM_MB=1024"
if not defined OUT_MB set "OUT_MB=5"

rem ---- The safety limits must be whole numbers ----
echo(%TIME_LIMIT%| findstr /R "^[0-9][0-9]*$" >nul 2>nul || goto badnum
echo(%MEM_MB%| findstr /R "^[0-9][0-9]*$" >nul 2>nul || goto badnum
echo(%OUT_MB%| findstr /R "^[0-9][0-9]*$" >nul 2>nul || goto badnum

if not exist "%SRC%" goto nosrc
if not exist "%IN%" goto noinput

rem ---- Decide C or C++ ----
set "LANGSEL="
if /i "%LANGOPT%"=="c" set "LANGSEL=c"
if /i "%LANGOPT%"=="cpp" set "LANGSEL=cpp"
if /i "%LANGOPT%"=="c++" set "LANGSEL=cpp"
if /i "%LANGOPT%"=="cxx" set "LANGSEL=cpp"
if /i "%LANGOPT%"=="cc" set "LANGSEL=cpp"
if not defined LANGSEL if not "%LANGOPT%"=="" goto badlang
if not defined LANGSEL if /i "%~x1"==".c" set "LANGSEL=c"
if not defined LANGSEL if /i "%~x1"==".cpp" set "LANGSEL=cpp"
if not defined LANGSEL if /i "%~x1"==".cc" set "LANGSEL=cpp"
if not defined LANGSEL if /i "%~x1"==".cxx" set "LANGSEL=cpp"
if not defined LANGSEL goto unknownlang

rem ---- Pick a compiler from PATH (nothing is hardcoded) ----
if "%LANGSEL%"=="c" goto pickc

:pickcpp
if defined CXX goto usecxx
where g++ >nul 2>nul && set "COMPILER=g++" && goto havecompiler
where clang++ >nul 2>nul && set "COMPILER=clang++" && goto havecompiler
goto nocompiler
:usecxx
set "COMPILER=%CXX%"
goto havecompiler

:pickc
if defined CC goto usecc
where gcc >nul 2>nul && set "COMPILER=gcc" && goto havecompiler
where clang >nul 2>nul && set "COMPILER=clang" && goto havecompiler
goto nocompiler
:usecc
set "COMPILER=%CC%"
goto havecompiler

:havecompiler
rem Build into a temporary file so the repository stays clean.
set "EXE=%TEMP%\dsa_run_%RANDOM%%RANDOM%.exe"

rem Clear the old output first so a failed build never leaves stale results behind.
type nul > "%OUT%"

if "%LANGSEL%"=="c" goto buildc

%COMPILER% -x c++ -std=c++17 -Wall "%SRC%" -o "%EXE%"
set "RC=%ERRORLEVEL%"
goto built

:buildc
%COMPILER% -x c -Wall "%SRC%" -o "%EXE%" -lm
set "RC=%ERRORLEVEL%"

:built
if not "%RC%"=="0" goto compilefail
if not exist "%EXE%" goto compilefail

rem ---- Run with limits (PowerShell is built into Windows) ----
rem It starts the program, then checks every 0.1 s and kills it if it runs too long,
rem uses too much memory, or writes too much output.
set "DSA_EXE=%EXE%"
set "DSA_IN=%IN%"
set "DSA_OUT=%OUT%"
set "DSA_TL=%TIME_LIMIT%"
set "DSA_MEM=%MEM_MB%"
set "DSA_OUTMB=%OUT_MB%"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$p=Start-Process -FilePath $env:DSA_EXE -RedirectStandardInput $env:DSA_IN -RedirectStandardOutput $env:DSA_OUT -NoNewWindow -PassThru; $null=$p.Handle; $sw=[Diagnostics.Stopwatch]::StartNew(); $why=''; while(-not $p.HasExited){ Start-Sleep -Milliseconds 100; if($sw.Elapsed.TotalSeconds -gt [double]$env:DSA_TL){$why='time'} elseif((Get-Item -LiteralPath $env:DSA_OUT).Length -gt ([long]$env:DSA_OUTMB*1MB)){$why='output'} else {$p.Refresh(); if($p.PeakWorkingSet64 -gt ([long]$env:DSA_MEM*1MB)){$why='memory'}}; if($why){ try{$p.Kill()}catch{}; break } }; $p.WaitForExit(); $e=[Console]::Error; if($why -eq 'time'){ $e.WriteLine('Time limit exceeded: stopped after '+$env:DSA_TL+'s (probably an infinite loop).'); $e.WriteLine('Allow more time with: set TIME_LIMIT=10 & run.bat <file>'); exit 124 } elseif($why -eq 'memory'){ $e.WriteLine('Memory limit exceeded: stopped at '+$env:DSA_MEM+' MB (check for runaway allocation or recursion).'); exit 137 } elseif($why -eq 'output'){ $e.WriteLine('Output too large: stopped at '+$env:DSA_OUTMB+' MB (probably an infinite print loop).'); exit 153 }; $c=$p.ExitCode; if($c -eq -1073741571){ $e.WriteLine('Stack overflow: infinite or very deep recursion.') } elseif($c -eq -1073741819){ $e.WriteLine('Access violation: bad array index or null pointer.') } elseif($c -eq -1073741676){ $e.WriteLine('Division by zero.') }; exit $c"
set "RC=%ERRORLEVEL%"
del "%EXE%" >nul 2>nul

if not "%RC%"=="0" goto runfail
echo Done. Output written to output.txt
exit /b 0

:compilefail
if "%RC%"=="0" set "RC=1"
del "%EXE%" >nul 2>nul
echo. 1>&2
echo Compilation failed (exit status %RC%). 1>&2
exit /b %RC%

:runfail
echo Program exited with status %RC%. 1>&2
exit /b %RC%

:usage
echo Usage: run.bat ^<source-file^> [c^|cpp] 1>&2
echo Example: run.bat main.c 1>&2
exit /b 2

:nosrc
echo Error: source file not found: %SRC% 1>&2
exit /b 2

:noinput
echo Error: input.txt not found at %IN% 1>&2
exit /b 2

:badlang
echo Error: language must be 'c' or 'cpp' (got '%LANGOPT%'). 1>&2
exit /b 2

:badnum
echo Error: TIME_LIMIT, MEM_MB and OUT_MB must be whole numbers. 1>&2
exit /b 2

:unknownlang
echo Error: cannot tell if '%SRC%' is C or C++. Add 'c' or 'cpp' as the second argument. 1>&2
exit /b 2

:nocompiler
echo Error: no %LANGSEL% compiler found on PATH. 1>&2
echo Install one (see README.md, 'One-time setup') or set CC / CXX. 1>&2
exit /b 127
