#!/bin/bash
cd ~/career-ops
echo "=== Career-Ops Morning Scan $(date) ===" >> data/scan-log.txt
/opt/homebrew/bin/claude -p "/career-ops scan" >> data/scan-log.txt 2>&1
