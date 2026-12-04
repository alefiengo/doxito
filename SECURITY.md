# Security policy

Only the latest release is supported.

Report security vulnerabilities privately through GitHub's private vulnerability
reporting: use [Report a vulnerability](https://github.com/alefiengo/doxito/security/advisories/new)
in the public distribution repository. Never report vulnerabilities in public issues.

In scope:

- Approval bypass, or any way to execute a container action without the user confirming it in the approval dialog.
- Sanitization escapes, including terminal control sequences.
- Secret or log leakage to remote models.
- Creation policy bypass involving binds, ports or privileged containers.
- Installer or updater integrity.

Incorrect model text alone is out of scope; see
[verification status and limitations](README.md#verification-status).
