#!/bin/bash
if [ $# -lt 2 ]; then
    echo "Usage: ./mycp.sh source destination"
else
    cp -r "$@"
fi