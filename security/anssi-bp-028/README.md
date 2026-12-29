# ANSSI-BP-028 v2.0

Desired states for ANSSI's configuration recommendations of a GNU/Linux
system, levels minimal, intermediary and enhanced. The mapping follows
ComplianceAsCode's
[`controls/anssi.yml`](https://github.com/ComplianceAsCode/content/blob/master/controls/anssi.yml).

**Not yet tried on real distributions.** Written for Debian 12+, Ubuntu
22.04+, RHEL / Rocky / Alma 9+, CentOS Stream, Fedora and Amazon Linux 2023.
Start with Assess, then Apply on a test machine with a root session open.

## States

Stack them in this order; each level includes the ones before it.

| Level | States | Only where they fit (read their header) |
|---|---|---|
| Minimal | `minimal-debian` or `minimal-rhel`, `minimal` | |
| Intermediary | `intermediary-debian` or `intermediary-rhel`, `intermediary` | `intermediary-boot`, `intermediary-ipv6-off`, `intermediary-installation` |
| Enhanced | `enhanced-debian` or `enhanced-rhel`, `enhanced` | `enhanced-boot`, `enhanced-modules-locked` |

The last column holds what costs performance, needs a reboot, or is decided
when the host is installed. A level is complete only with them.

The states name runbooks of this pack (`runbooks/`): regency finds them by
itself, reg needs `-r`, regops `runbooks_path`. With reg:

```bash
cd security/anssi-bp-028
reg -i inventory.yaml -s desired_states/minimal-debian.yaml -r runbooks -m assess
```

## Before an Apply

- **Root cannot log in over SSH any more** (`intermediary`): Regent must log
  in with another account, with `sudo`.
- **PAM changes** (`minimal-debian`, `minimal-rhel`): password strength,
  lockout after 3 failures for 15 minutes (root too), history. The former
  `/etc/pam.d` is kept in `/var/backups/regent-anssi-pam.d`. `minimal-rhel`
  needs `authselect` with a profile chosen: minimal images (Rocky 9, Amazon
  Linux 2023) come without it.
- **Leave out what the host is for** (`Exclude:` in a regency assignment):
  `anssi-R12-net.ipv4.ip_forward` on routers and container or VM hosts,
  `anssi-R74-local-mail` on mail servers, `anssi-R62-remove-…` for a service
  in use.
- **`enhanced` sets the umask to 077**: files created through `sudo`
  afterwards are private to root.
- **An Apply stops at the first fix that fails**; a check without a fix does
  not stop it.

## Coverage

- **Fix**: checked, and set by Apply.
- **Check**: checked only; what to do is a person's decision, or a wrong move
  would cut access to the host.
- **Review**: no check can settle it. The runbook `anssi-review` lists what a
  person needs (it changes nothing):
  `reg -i inventory.yaml -r runbooks --runbook anssi-review -m apply`.

A compliant host is compliant with the rules marked Fix and Check, not with
the whole guide.

### Minimal

| | Recommendation | Coverage | |
|---|---|---|---|
| R30 | Unused user accounts | Review | |
| R31 | Password strength | Fix | without root's yearly password expiry |
| R53 | Files without a known owner | Check | |
| R54 | Sticky bit, world-writable files | Fix, Check | the sticky bit is fixed, the rest checked |
| R56 | Setuid and setgid executables | Check | they must come from a package |
| R58 | Bare minimum of packages | Review | |
| R59 | Official repositories | Fix, Check | signatures required; which repositories are official is yours to judge |
| R61 | Regular updates | Fix, Check | automatic updates; pending security updates are checked |
| R62 | Minimal services | Fix, Review | legacy network services removed |
| R68 | Protection of stored passwords | Fix, Check | method for new passwords; weak ones in use are checked |
| R80 | Minimal network services | Review | |

### Intermediary

| | Recommendation | Coverage | |
|---|---|---|---|
| R2 | Firmware configuration | Review | |
| R3 | UEFI Secure Boot | Check | `intermediary-installation` |
| R5 | Boot loader password | Check | `intermediary-installation` |
| R8 | Memory options | Fix | kernel arguments in `intermediary-boot` |
| R9 | Kernel options | Fix | |
| R11 | Yama | Fix | |
| R12 | IPv4 | Fix | |
| R13 | IPv6 off | Fix | `intermediary-ipv6-off` |
| R14 | File system options | Fix | |
| R28 | Partitions and mount options | Check | `intermediary-installation`; without `noexec` on `/var`, which breaks dpkg |
| R32 | Session timeout | Fix | shells only |
| R33 | Dedicated administration accounts | Fix | no root login over SSH |
| R34 | Service accounts disabled | Check | they have no password |
| R35 | One account per service | Check, Review | unique uids are checked |
| R39 | sudo options | Fix | without `noexec`, `requiretty` and `umask=0077`, which break Regent or the files it creates |
| R40 | Target users of sudo rules | Review | |
| R42 | No negation in sudo rules | Check | |
| R43 | Explicit arguments in sudo rules | Review | |
| R44 | Editing with sudoedit | Review | |
| R50 | Permissions of sensitive files | Fix, Check | home directories and commands are checked only |
| R52 | Sockets and named pipes | Review | |
| R55 | Private temporary directories | Check | `intermediary-installation` |
| R63 | Minimal service configuration | Review | |
| R67 | Secure remote authentication | Check | sssd with LDAP |
| R69 | Remote user databases | Check | no NIS |
| R70 | Directory administrator | Review | |
| R74 | Local mail service | Fix | postfix, exim4 |
| R75 | Mail alias of service accounts | Check | root's |
| R79 | Hardening of exposed services | Fix | in part: AIDE and its database; its periodic run, and each service, are yours |

### Enhanced

| | Recommendation | Coverage | |
|---|---|---|---|
| R1 | Hardware support | Check | 64-bit, NX, SMEP and SMAP not turned off |
| R7 | IOMMU | Fix | `enhanced-boot` |
| R10 | No module loading | Fix | `enhanced-modules-locked` |
| R29 | Access to `/boot` | Fix | |
| R36 | umask | Fix | users; services are listed under R64 |
| R37 | Mandatory access control | Fix, Check | SELinux is made enforcing, AppArmor checked |
| R38 | Group for sudo | Check | |
| R41 | EXEC in sudo rules | Review | |
| R45 | AppArmor profiles | Fix, Check | Debian family; profiles in complain mode are checked only |
| R51 | Secrets set at installation | Review | |
| R57 | Setuid root executables | Review | |
| R60 | Hardened repositories | None | does not apply to these distributions |
| R64 | Least privilege of services | Check, Review | SELinux policy (RHEL family); the rest is a review |
| R65 | Isolation of services | Review | listed under R64 |
| R71 | Logging system | Check | logs kept, clock, sent to another host |
| R72 | Logs of services | Review | |
| R73 | auditd | Fix | |
| R78 | Isolation of network services | Review | listed under R80 |

### High

Not covered: R4, R6, R15 to R27 (options of a kernel you build), R46 to R49
(further SELinux rules), R66, R76, R77.
