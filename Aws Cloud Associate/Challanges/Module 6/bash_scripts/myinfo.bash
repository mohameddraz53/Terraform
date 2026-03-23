#!/bin/bash
echo "Enter logname:"
read logname
user_home=$(eval echo ~$logname)
ls -laR "$user_home"
cp -r "$user_home" /tmp 2>/dev/null
ps -u "$logname"