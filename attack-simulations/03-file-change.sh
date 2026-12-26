#!/bin/bash
# Safe simulation: unauthorized change to an important file
# MITRE ATT&CK T1565.001 (Stored Data Manipulation)
# The file contains made-up data and exists only inside the practice container.

file="/lab/important-files/payroll.txt"

if [ ! -f "$file" ]; then
  echo "Creating a pretend payroll file"
  echo "Employee: Sample Person, Salary: 1000" > "$file"
fi

echo "Waiting 15 seconds so Wazuh can remember the original file"
sleep 15

echo "Changing the file without permission"
echo "Employee: Fake Person, Salary: 9999" >> "$file"

echo "Simulation finished"