# Security

- Collection uses read-only CIM/WMI queries.
- No credentials, tokens, or secrets are required.
- HTML report data is HTML-encoded before insertion into the document.
- Reports can contain hostnames, hardware inventory, OS details, and storage metadata. Treat generated reports as potentially sensitive; review and sanitize them before public sharing.
- Do not commit real reports, logs, serial numbers, usernames, or organization-specific data.
- Run with least privilege. Elevated rights are not required by design; provider permissions may limit returned fields.
