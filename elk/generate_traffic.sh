#!/bin/bash
# Generates a mix of 200 / 404 / 500-ish traffic against the demo nginx
for i in $(seq 1 300); do
  curl -s -o /dev/null http://localhost:8080/
  [ $((i % 5)) -eq 0 ] && curl -s -o /dev/null http://localhost:8080/missing-$i
  [ $((i % 7)) -eq 0 ] && curl -s -o /dev/null http://localhost:8080/admin
  sleep 0.1
done
echo "done"
