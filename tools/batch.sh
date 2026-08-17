#!/bin/bash
# reads "CID ADDR label" lines from file arg; resolves each
while read cid addr label; do
  [ -z "$cid" ] && continue
  line=$(./resolve.sh "$cid" "$addr")
  echo "$line | $label"
  sleep 0.25
done < "$1"
