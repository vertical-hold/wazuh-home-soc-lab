#!/bin/bash
# Safe simulation: SSH password guessing (MITRE ATT&CK T1110.001)
# This writes 6 fake failed-login lines to a practice log.
# It does not connect to or attack any real computer.
# 203.0.113.10 is an address reserved for documentation and examples.

for attempt in 1 2 3 4 5 6; do
  timestamp=$(date "+%b %e %H:%M:%S")
  echo "$timestamp linux-endpoint sshd[$((1000 + attempt))]: Failed password for student from 203.0.113.10 port $((50000 + attempt)) ssh2" >> /lab/logs/auth.log
  echo "Fake failed login $attempt of 6 written"
  sleep 1
done

echo "Simulation finished"