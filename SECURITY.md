# Security and privacy

This source preview has no supported binary release or automatic updater. Review the revision and its build scripts before running them. A local ad-hoc signature does not identify a developer.

## Reporting a vulnerability

Use the repository's Security → Report a vulnerability option if available. If private reporting is unavailable, open a minimal issue asking for a private contact channel. Keep exploit details, affected files and sensitive logs private until a channel is available.

Include the revision, macOS version, affected feature, required permissions, impact and a minimal example using synthetic data. Never submit live credentials, clipboard databases, captures of private windows, full crash reports or a complete home directory path. If a credential was exposed, revoke or rotate it promptly.

## Reviewing a contribution

- Check the staged file list and diff, including binary assets. Inspect previews and metadata.
- Exclude build products, signing material, user preferences, shell history, machine identifiers, local logs and personal configuration.
- Run a secret scanner before committing. Check any history intended for publication as well.
- Exercise permissions with least access. Test denied grants and disabled network features.
- Keep both temporary link creators disabled. Test with imported preferences and confirm only explicit deletion of existing links can contact the old service.
