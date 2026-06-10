# Security

Do not include tokens, credentials, private repository names, customer data, or terminal logs containing secrets in public issues or pull requests.

For security-sensitive reports, use GitHub private vulnerability reporting once it is enabled for the public repository. Until then, share details only through a private channel with the maintainer and open a public tracking issue after secrets and sensitive context are removed.

When adding workflow logs as evidence, redact:

- API keys, bearer tokens, cookies, and session ids
- private repo URLs or branch names that should not be public
- user names, emails, local paths, and machine-specific identifiers unless they are needed to reproduce the issue
- raw prompt content that contains proprietary project details
