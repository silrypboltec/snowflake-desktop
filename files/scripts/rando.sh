#!/usr/bin/env bash

letters=$(tr -dc 'A-Za-z' </dev/urandom | head -c 7)
numbers=$(tr -dc '0-9' </dev/urandom | head -c 2)
printf '%s%s\n' "$letters" "$numbers"
