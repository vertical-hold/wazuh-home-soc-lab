# Wazuh Home SOC Lab

A small security monitoring lab that runs on one computer with Docker. It collects logs from a Linux test endpoint, detects three simulated attacks with custom Wazuh rules, and includes matching Sigma rules.

I built this as a guided beginner project to learn how an attack becomes a log, how a rule turns that log into an alert, and how an analyst checks it.

![Wazuh dashboard](screenshots/01-wazuh-dashboard-first-login.png)

## How it works

```text
Simulated attack
      |
      v
Linux endpoint (Wazuh agent)
      |
      v
Wazuh manager (compares events with rules)
      |
      v
Wazuh indexer (stores alerts)
      |
      v
Wazuh dashboard (alert review)
```

![Connected agent](screenshots/02-wazuh-agent-connected.png)

## Tools

| Tool | Use |
|---|---|
| Wazuh 4.14.12 | Log collection, detection, and alert review |
| Docker Desktop with WSL 2 | Running the lab in containers |
| Sigma | Portable detection rules |
| MITRE ATT&CK | Mapping detections to known attacker techniques |

## Detections

| Simulated attack | MITRE ATT&CK | Wazuh rule | Level | Sigma rule |
|---|---|---|---|---|
| Password guessing | T1110.001 | `100100` | 10 | [01_password_guessing.yml](detection-rules/sigma/01_password_guessing.yml) |
| Base64 command sent to a shell | T1059.004, T1027 | `100110` | 12 | [02_hidden_command.yml](detection-rules/sigma/02_hidden_command.yml) |
| Important file changed | T1565.001 | `100120` | 10 | [03_file_change.yml](detection-rules/sigma/03_file_change.yml) |

All three Wazuh rules are in [local_rules.xml](detection-rules/wazuh/local_rules.xml).

![Custom rules loaded in Wazuh](screenshots/03-custom-rules-loaded.png)

### 1. Password guessing

The rule correlates repeated failed SSH logins from the same address within 60 seconds.

![Password guessing alert](screenshots/04-alert-password-guessing.png)

[Simulation](attack-simulations/01-password-guessing.sh) | [Sample alert](sample-alerts/01-password-guessing-alert.json)

### 2. Hidden command

The rule finds a Base64-encoded command that is decoded and sent straight to a shell. The simulation also runs a normal `ls -la` command, which should not trigger the rule.

![Hidden command alert](screenshots/05-alert-hidden-command.png)

[Simulation](attack-simulations/02-hidden-command.sh) | [Sample alert](sample-alerts/02-hidden-command-alert.json)

### 3. File change

Wazuh File Integrity Monitoring notices a change to a pretend payroll file and records the line that was added.

![File change alert](screenshots/06-alert-file-change.png)

[Simulation](attack-simulations/03-file-change.sh) | [Sample alert](sample-alerts/03-file-change-alert.json)

## Run the lab

You need Docker Desktop with Linux containers, about 8 GB of memory for Docker, and about 50 GB of free disk space. Run these commands in PowerShell from the main project folder.

**1. Create new certificates and start Wazuh:**

```powershell
cd wazuh-docker
docker compose -f generate-indexer-certs.yml run --rm generator
docker compose up -d
cd ..
```

**2. Wait about 2 minutes, then start the test endpoint:**

```powershell
cd test-endpoint
docker compose up -d
cd ..
```

**3. Load and test the custom rules:**

```powershell
docker cp .\detection-rules\wazuh\local_rules.xml wazuh-docker-wazuh.manager-1:/var/ossec/etc/rules/local_rules.xml
docker exec wazuh-docker-wazuh.manager-1 chown wazuh:wazuh /var/ossec/etc/rules/local_rules.xml
docker exec wazuh-docker-wazuh.manager-1 chmod 660 /var/ossec/etc/rules/local_rules.xml
docker exec wazuh-docker-wazuh.manager-1 /var/ossec/bin/wazuh-analysisd -t
```

**4. If the test shows no errors, restart Wazuh to use the rules:**

```powershell
docker exec wazuh-docker-wazuh.manager-1 /var/ossec/bin/wazuh-control restart
```

**5. Wait 1 minute, then run a simulation:**

```powershell
docker cp .\attack-simulations\01-password-guessing.sh test-endpoint-linux-endpoint-1:/tmp/simulation.sh
docker exec test-endpoint-linux-endpoint-1 bash -c "tr -d '\r' < /tmp/simulation.sh | bash"
```

Open `https://localhost`, go to **Threat Hunting** > **Events**, and search for `rule.id:100100`.

## Security choices

- Every published port is limited to `127.0.0.1`, so other devices on the network cannot reach the lab.
- Certificates and private keys are excluded from Git.
- Private IP addresses are removed from the sample alerts by [export_alerts.py](scripts/export_alerts.py).
- The simulations run only inside the test container.

## Problems I solved

| Problem | Fix |
|---|---|
| Large Docker downloads timed out on slow Wi-Fi | Downloaded one image at a time with automatic retries |
| A download stopped early with `unexpected EOF` | The retry completed the download |

## Limitations

- The failed logins are simulated log lines, not a real SSH attack.
- The hidden command really runs, but the script writes its own log entry. A real environment would use a tool such as auditd.
- The lab uses Wazuh's default passwords and must not be exposed to a network.
- Wazuh does not run the Sigma files directly. They are portable versions of the same detection ideas.

## What I learned

- How Wazuh agents, the manager, the indexer, and the dashboard work together
- How to write, test, and load custom detection rules
- How to connect small events into one more serious alert
- How to map detections to MITRE ATT&CK
- Why logs and keys must be protected before sharing a project

## Next improvements

- Record real command activity with auditd
- Replace the default passwords
- Add a Windows endpoint

## Credits

The `wazuh-docker` folder is based on the official [wazuh-docker](https://github.com/wazuh/wazuh-docker) project by Wazuh, Inc., licensed under GPLv2. I limited its published ports to the local computer.