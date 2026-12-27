# Regent catalog

Ready-made desired states for the Regent engine, usable with
[regency](https://github.com/regent-project/regency),
[reg](https://github.com/regent-project/reg) and
[regops](https://github.com/regent-project/regops).

| Pack | Folder | States |
|---|---|---|
| ANSSI-BP-028 v2.0 | `security/anssi-bp-028` | `minimal` + `minimal-debian` / `minimal-rhel`; `intermediary`; `intermediary-ipv6-off`; `enhanced` |
| Linux base | `operations/linux-base` | `sshd`, `sysctl`, `journald` (every family); `time-*`, `auditd-*`, `updates-*` (per family) |

The header of each file says what it covers, what it leaves out and why.
Every attribute is named with its pack and its control (`ops-sshd-…`,
`anssi-R12-…`).

States that install or remove packages exist per family: `-debian` for
Debian and Ubuntu, `-rhel` for RHEL, CentOS Stream, Rocky, Alma, Fedora and
Amazon Linux.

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

**reg:** one state at a time:

```bash
reg -i inventory.yaml -s security/anssi-bp-028/desired_states/minimal.yaml -m assess
```

**regops:** `desired_state_path` in its `[Git]` section names one state
file.

## Limits

- **Not yet tested** on each family (Assess, Apply, re-Assess compliant);
  the ANSSI mapping follows ComplianceAsCode's `controls/anssi.yml`.
- **ANSSI-BP-028 is covered in part**: a compliant host is compliant with
  the rules of these states, not with the whole guide. Not automated: file
  modes and owners, kernel command line, mount options, PAM, and the rules to
  check by hand.
- **`anssi-bp-028/intermediary` and `linux-base/sshd` refuse root's SSH
  login**: do not apply them where Regent logs in as `root`.
- **Applied at the next boot or restart:** sysctls (or `sysctl --system`),
  sshd and journald settings.
- **openSUSE:** there is no zypper attribute, so only the states that need
  no package apply there.
