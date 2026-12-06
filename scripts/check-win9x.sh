#!/bin/sh
# Fails if a Windows executable imports something Windows 98 does not have: the Universal CRT, the
# NT-only file calls, or "W" (Unicode) entry points, which exist on 9x only as empty stubs.
#   scripts/check-win9x.sh dist/windows-x86/IsoPuzzle.exe        (OBJDUMP=... to pick the tool)
set -e
objdump=${OBJDUMP:-i686-w64-mingw32-objdump}
imports=$($objdump -p "$1" | awk '
  /DLL Name:/ { d = tolower($3); print "DLL " d }
  length($1) == 8 && $1 ~ /^[0-9a-f]+$/ && NF >= 3 { print d " " $NF }')
bad=$(echo "$imports" | grep -Ei 'api-ms-win|ucrtbase|vcruntime| (SetFilePointerEx|GetFileSizeEx|GetModuleHandleEx[AW]|InitializeCriticalSectionAndSpinCount|GetTickCount64|AddVectoredExceptionHandler|GetSystemTimePreciseAsFileTime|SetThreadStackGuarantee|_lseeki64|_filelengthi64|_set_invalid_parameter_handler|CreateFileW|GetModuleFileNameW|GetEnvironmentVariableW|FindFirstFileW|GetFileAttributesW)$' || true)
# any other "...W" function from kernel32/user32/shell32/comdlg32, except the two conversion calls 98 does have
bad="$bad
$(echo "$imports" | grep -E '^(kernel32|user32|shell32|comdlg32|gdi32)\.dll [A-Za-z0-9]+W$' | grep -vE ' (MultiByteToWideChar|WideCharToMultiByte)$' || true)"
if [ -n "$(echo $bad)" ]; then
  echo "error: $1 imports what Windows 98 does not have:" >&2
  echo "$bad" | sed '/^$/d; s/^/  /' >&2
  exit 1
fi
echo "$1: imports are all available on Windows 98"
