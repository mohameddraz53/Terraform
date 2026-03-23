#!/bin/bash
target=$1
if [ -e "$target" ]; then
    [ -f "$target" ] && echo "Type: File"
    [ -d "$target" ] && echo "Type: Directory"
    [ -r "$target" ] && echo "Read: Yes"
    [ -w "$target" ] && echo "Write: Yes"
    [ -x "$target" ] && echo "Execute: Yes"
else
    echo "Path does not exist."
fi