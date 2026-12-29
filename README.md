# Regent catalog

Ready-made desired states for the Regent engine, usable with
[regency](https://github.com/regent-project/regency),
[reg](https://github.com/regent-project/reg) and
[regops](https://github.com/regent-project/regops).

| Pack | Folder | Contents |
|---|---|---|
| [Linux base](#linux-base) | `operations/linux-base` | SSH, kernel, journal, time, audit, updates |
| [Admin access](#admin-access) | `operations/admin-access` | administrators' accounts, SSH keys, sudo, departures |
| [Agents](#agents) | `observability/agents` | metrics, logs and traces: node_exporter, Alloy, Fluent Bit, OpenTelemetry |
| [Container host](#container-host) | `containers/container-host` | Docker or Podman, and their settings |
| [ANSSI-BP-028 v2.0](security/anssi-bp-028/README.md) | `security/anssi-bp-028` | levels minimal, intermediary and enhanced |

A state does one thing. Pick those you need, or start from a
[use case](#use-cases).

The header of each file says what it covers, what it leaves out and why.
Every attribute is named with its pack and its control (`ops-sshd-…`,
`anssi-R12-…`).

States that install or remove packages exist per family: `-debian` for
Debian and Ubuntu, `-rhel` for RHEL, CentOS Stream, Rocky, Alma, Fedora and
Amazon Linux.

## Use cases

States to stack, in this order. `<family>` is `debian` or `rhel`.

| Use case | `linux-base` | `admin-access` | `agents` | `container-host` |
|---|---|---|---|---|
| **Any server** | `sshd-hardening`, `sysctl-network`, `sysctl-kernel`, `journald`, `time-<family>`, `updates-<family>` | | | |
| **Server on the Internet**: any server, plus | `sshd-no-root-login`, `sshd-keys-only`, `auditd-<family>` | `accounts`, `sudo-nopassword` | | |
| **Shared by a team**: any server, plus | `sshd-no-root-login`, `sshd-keys-only` | `accounts`, `departed`, `sudo-nopassword` | | |
| **Watched by Prometheus**: add | | | `node-exporter` | |
| **Watched by Grafana** (Mimir, Loki): add | | | `alloy`, `alloy-metrics`, `alloy-journal` | |
| **Runs instrumented applications**: add | | | `otel-collector`, or `alloy` and `alloy-otlp` | |
| **Logs in Elasticsearch**: add | | | `fluent-bit-elasticsearch` | |
| **Docker host**: any server, plus | | | | `docker-ce-<family>`, `docker-live-restore`, `docker-log-rotation`, `kernel-limits`, `forwarding`, `docker-exposure` |
| **CI runner**: Docker host, plus | | | | `docker-registry-mirror`, `docker-prune` |
| **Podman host**: any server, plus | | | | `podman-<family>`, `podman-auto-update`, `kernel-limits`, `forwarding` |

**Hardened server (ANSSI):** any server, plus the ANSSI-BP-028 levels you
aim at. Both packs set the same values where they overlap. On a container
host, exclude `anssi-R12-net.ipv4.ip_forward`: containers need forwarding.

With regency, a Docker host watched by Grafana, where the sources are named
after the packs:

```yaml
# assignments/docker-hosts.yaml in your own source
Selector: '{role="docker", os_family="debian"}'
DesiredStates:
  - linux-base/sshd-hardening
  - linux-base/sysctl-network
  - linux-base/sysctl-kernel
  - linux-base/journald
  - linux-base/time-debian
  - linux-base/updates-debian
  - container-host/docker-ce-debian
  - container-host/docker-live-restore
  - container-host/docker-log-rotation
  - container-host/kernel-limits
  - container-host/forwarding
  - container-host/docker-exposure
  - agents/alloy
  - agents/alloy-metrics
  - agents/alloy-journal
```

With reg, one pack after the other:

```bash
pack=operations/linux-base
for state in sshd-hardening sysctl-network sysctl-kernel journald time-debian updates-debian; do
  reg -i inventory.yaml -s $pack/desired_states/$state.yaml -r $pack/runbooks -m assess
done
```

## Packs

### Linux base

| State | What it does | Variables |
|---|---|---|
| `sshd-no-root-login` | root cannot log in with SSH | |
| `sshd-keys-only` | SSH keys only, no password | |
| `sshd-hardening` | login window, attempts, X11, dead connections; refuses nobody | |
| `sysctl-network` | redirects, source routing, spoofed addresses, SYN floods | |
| `sysctl-kernel` | memory addresses hidden, links protected | |
| `journald` | journal kept across reboots, bounded | `journal_max_size` (1G), `journal_retention` (3month) |
| `time-<family>` | chrony | |
| `auditd-<family>` | audit daemon, without rules | |
| `updates-debian` | security updates, every day | |
| `updates-rhel` | every update, every day (not only security ones) | |

### Admin access

| State | What it does | Variables |
|---|---|---|
| `accounts` | one account per person, with exactly the SSH keys listed | `admins` (required), `admin_group` (admins) |
| `sudo-nopassword` | the group gets every right, the SSH key is the only proof | `admin_group` |
| `sudo-password` | same, after typing their password (which `accounts` does not set) | `admin_group` |
| `departed` | accounts closed, keys removed, sessions ended, files kept | `departed_admins` (required), `admin_group` |

When someone leaves, move their name from `admins` to `departed_admins`:
taking it off `admins` alone closes nothing.

### Agents

| State | What it does | Variables |
|---|---|---|
| `node-exporter` | host metrics on port 9100, for Prometheus to scrape | |
| `alloy` | Grafana Alloy, base of the three next ones | |
| `alloy-metrics` | host metrics, remote write | `prometheus_remote_write_url` (required) |
| `alloy-journal` | journal to Loki | `loki_push_url` (required) |
| `alloy-otlp` | applications' traces, metrics and logs | `otlp_endpoint` (required) |
| `otel-collector` | same as `alloy-otlp`, plus host metrics | `otlp_endpoint` (required) |
| `fluent-bit-loki` | journal to Loki | `loki_host` (required), `loki_port` (3100), `loki_tls` (on) |
| `fluent-bit-elasticsearch` | journal to Elasticsearch or OpenSearch | `elasticsearch_host` (required), `elasticsearch_port` (9200), `elasticsearch_tls` (on) |

They send without credentials. If your backend asks for some, override the
attribute that holds the configuration. A `fluent-bit-*` state replaces the
other one.

### Container host

| State | What it does | Variables |
|---|---|---|
| `docker-ce-<family>` | Docker Engine, buildx and compose from Docker's repository | |
| `docker-debian`, `docker-amazon` | Docker Engine from the distribution | |
| `docker-live-restore` | containers keep running while Docker restarts; not for Swarm | |
| `docker-log-rotation` | containers' logs cannot fill the disk | `docker_log_max_size` (10m), `docker_log_max_file` (3) |
| `docker-registry-mirror` | Docker Hub through a mirror | `docker_registry_mirror` (required) |
| `docker-exposure` | checks only: who is root through Docker | `docker_group_members` (none) |
| `docker-prune` | every week, removes the images no container uses | |
| `podman-<family>` | Podman, containers restarted at boot | |
| `podman-auto-update` | newer images pulled every day, for labelled containers | |
| `kernel-limits` | file watchers and memory maps | |
| `forwarding` | IPv4 forwarding | |

Put `docker-live-restore` before the other settings: a change of theirs
restarts Docker, which otherwise stops the containers.

## Use

Every rule uses `sudo`: the account Regent logs in with needs it without a
password, for Assess too. Start with Assess, which changes nothing, and try
Apply on a test machine first.

**regency:** add a Git source on this repository, with a pack's folder as
its path, then build assignments from its states, stacked as you want (base
first, the last wins). Select the hosts of a family with a label of yours,
e.g. `{os_family="debian"}`. To change a rule's value, override its `Name` in
a state stacked after it. To leave a rule out, exclude it in the assignment
(`Exclude:` with a reason).

**Variables** are host variables: `HostVars` or `GlobalVars` in a reg
inventory or in regency's `hosts/*.yaml`, `host_vars` in regops' `[Regency]`
section. A state missing a required one stops with an error naming it.

```yaml
GlobalVars:
  loki_push_url: https://loki.example.com/loki/api/v1/push
  admins: alice ssh-ed25519 AAAAC3... alice@laptop; bob ssh-ed25519 AAAAC3... bob@desk
```

**reg:** one state at a time:

```bash
reg -i inventory.yaml -s security/anssi-bp-028/desired_states/minimal.yaml \
  -r security/anssi-bp-028/runbooks -m assess
```

`-r` gives the runbooks that fix what an attribute cannot fix alone.

**regops:** in its `[Git]` section, `desired_state_path` names one state file
and `runbooks_path` the pack's `runbooks` folder.

## Limits

- **Tested in containers only** (Debian, Ubuntu, Rocky, Fedora, Amazon
  Linux, openSUSE), not the rules about the kernel, the boot, auditd,
  AppArmor and SELinux: try them on a test machine first.
- **No firewall state.**
- **ANSSI-BP-028 is covered in part**: its
  [README](security/anssi-bp-028/README.md) says, for each recommendation,
  what is fixed, only checked, or left to a person.
- **`anssi-bp-028/intermediary` and `linux-base/sshd-no-root-login` refuse
  root's SSH login**: do not apply them where Regent logs in as `root`.
- **SSH states** need OpenSSH 8.2 or later (not RHEL 8).
- **Fedora:** `updates-rhel` and `anssi-bp-028/minimal-rhel` need another
  timer name (see the header of `updates-rhel`), and Fluent Bit has no
  package there.
- **Amazon Linux 2023** has no Podman package.
- **Alloy on Rocky 10:** 1.23.0 crashes with `alloy-journal`.
- **openSUSE:** there is no zypper attribute, so only the states that need
  no package apply there.
