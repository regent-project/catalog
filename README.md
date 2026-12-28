# Regent catalog

Ready-made desired states for the Regent engine, usable with
[regency](https://github.com/regent-project/regency),
[reg](https://github.com/regent-project/reg) and
[regops](https://github.com/regent-project/regops).

| Pack | Folder | States |
|---|---|---|
| [ANSSI-BP-028 v2.0](security/anssi-bp-028/README.md) | `security/anssi-bp-028` | levels minimal, intermediary and enhanced, several states each |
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
reg -i inventory.yaml -s security/anssi-bp-028/desired_states/minimal.yaml \
  -r security/anssi-bp-028/runbooks -m assess
```

`-r` gives the runbooks that fix what an attribute cannot fix alone.

**regops:** in its `[Git]` section, `desired_state_path` names one state file
and `runbooks_path` the pack's `runbooks` folder.

## Limits

- **Not yet tested** on each family (Assess, Apply, re-Assess compliant).
- **ANSSI-BP-028 is covered in part**: its
  [README](security/anssi-bp-028/README.md) says, for each recommendation,
  what is fixed, only checked, or left to a person.
- **`anssi-bp-028/intermediary` and `linux-base/sshd` refuse root's SSH
  login**: do not apply them where Regent logs in as `root`.
- **Applied at the next boot or restart** in `linux-base`: sysctls (or
  `sysctl --system`), sshd and journald settings.
- **openSUSE:** there is no zypper attribute, so only the states that need
  no package apply there.
