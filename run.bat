@echo off
rem Compile a C/C++ file, run it with input.txt as stdin, write its stdout to output.txt.
rem
rem Usage:  run.bat <source-file> [c|cpp]
rem   The language is picked from the file extension (.c = C, .cpp/.cc/.cxx = C++).
rem   Pass c or cpp as a second argument to override it.
rem
rem Optional: set CC / CXX to use a specific compiler.

setlocal EnableExtensions

if "%~1"=="" goto usage
if not "%~3"=="" goto usage

set "SRC=%~1"
set "LANGOPT=%~2"
set "IN=%~dp0input.txt"
set "OUT=%~dp0output.txt"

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

%COMPILER% -std=c++17 -Wall "%SRC%" -o "%EXE%"
set "RC=%ERRORLEVEL%"
goto built

:buildc
%COMPILER% -Wall "%SRC%" -o "%EXE%" -lm
set "RC=%ERRORLEVEL%"

:built
if not "%RC%"=="0" goto compilefail
if not exist "%EXE%" goto compilefail

"%EXE%" < "%IN%" > "%OUT%"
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

:unknownlang
echo Error: cannot tell if '%SRC%' is C or C++. Add 'c' or 'cpp' as the second argument. 1>&2
exit /b 2

:nocompiler
echo Error: no %LANGSEL% compiler found on PATH. 1>&2
echo Install one (see README.md, 'One-time setup') or set CC / CXX. 1>&2
exit /b 127
