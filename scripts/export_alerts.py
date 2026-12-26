"""Save one sanitized sample of each custom Home SOC Lab alert."""
import glob
import gzip
import json
import os
import re

LOG_FOLDER = "/var/ossec/logs/alerts"
OUTPUT_FOLDER = "/tmp/sample-alerts"

RULES = {
    "100100": "01-password-guessing-alert.json",
    "100110": "02-hidden-command-alert.json",
    "100120": "03-file-change-alert.json",
}

# Private network addresses, such as 192.168.x.x, 10.x.x.x and 172.16-31.x.x
PRIVATE_IP = re.compile(
    r"\b(?:10(?:\.\d{1,3}){3}|192\.168(?:\.\d{1,3}){2}|172\.(?:1[6-9]|2\d|3[01])(?:\.\d{1,3}){2})\b"
)


def read_lines(path):
    opener = gzip.open if path.endswith(".gz") else open
    with opener(path, "rt", encoding="utf-8", errors="replace") as log:
        yield from log


# Look in today's log and in the logs Wazuh stored on earlier days
paths = glob.glob(LOG_FOLDER + "/alerts.json")
paths += glob.glob(LOG_FOLDER + "/*/*/ossec-alerts-*.json*")

newest = {}
for path in paths:
    if path.endswith(".sum"):
        continue
    for line in read_lines(path):
        try:
            alert = json.loads(line)
        except json.JSONDecodeError:
            continue
        rule_id = alert.get("rule", {}).get("id")
        if rule_id in RULES:
            saved = newest.get(rule_id)
            if saved is None or alert["timestamp"] > saved["timestamp"]:
                newest[rule_id] = alert

os.makedirs(OUTPUT_FOLDER, exist_ok=True)
for rule_id, filename in RULES.items():
    if rule_id not in newest:
        print(f"MISSING: no alert found for rule {rule_id}")
        continue
    text = json.dumps(newest[rule_id], indent=2)
    text = PRIVATE_IP.sub("REDACTED_PRIVATE_IP", text)
    with open(os.path.join(OUTPUT_FOLDER, filename), "w", encoding="utf-8") as output:
        output.write(text + "\n")
    print(f"SAVED: {filename}")