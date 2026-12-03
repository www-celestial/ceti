#!/bin/sh
# A program that starts as Firefox does, then, once it gets the TERM signal, ends at once and leaves a process that
# writes to its output for 8 seconds more: what a Firefox that a loaded machine slows looks like to Ceti. Its trap is
# set before it says where it listens: Ceti may send the signal as soon as it has read that line, and a shell that
# hasn't set its trap yet ends at once, with nothing written after.
trap '(i=0; while [ $i -lt 40 ]; do echo "a line after the end"; sleep 0.2; i=$((i + 1)); done) & exit 0' TERM
echo "WebDriver BiDi listening on ws://127.0.0.1:9"
while true; do sleep 0.1; done
