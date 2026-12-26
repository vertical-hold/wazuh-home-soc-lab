#!/bin/bash
# Safe simulation: hidden command sent to a shell
# MITRE ATT&CK T1059.004 (Unix Shell) and T1027 (Obfuscated Files or Information)
# The hidden command only prints a friendly hello message.

suspicious_command='echo ZWNobyAiSGVsbG8gZnJvbSB0aGUgSG9tZSBTT0MgTGFiIg== | base64 -d | bash'
normal_command='ls -la'

write_log() {
  timestamp=$(date "+%b %e %H:%M:%S")
  echo "$timestamp linux-endpoint lab-shell: user=student command=\"$1\"" >> /lab/logs/commands.log
}

echo "Running a normal command (should NOT raise an alert)"
write_log "$normal_command"
bash -c "$normal_command" > /dev/null

echo "Running a hidden command (SHOULD raise an alert)"
write_log "$suspicious_command"
bash -c "$suspicious_command"

echo "Simulation finished"