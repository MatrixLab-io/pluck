# Security Policy

## Supported versions

Pluck is pre-release. Only the `main` branch receives security fixes.

## Reporting a vulnerability

**Please do not open a public issue for a security problem.**

Use GitHub's private reporting: open the repository's **Security** tab and
choose **Report a vulnerability**. Include:

- What the issue is and where it is.
- Steps to reproduce, or a proof of concept.
- What an attacker could gain.

You should get an acknowledgement within 7 days. Please give maintainers a
reasonable time to release a fix before disclosing publicly.

## In scope

- Screen content captured by the picker being stored, logged or sent anywhere.
- `pluck://` links, or imported palette and format files, that run code, read
  or write unexpected files, or destroy the library.
- Apple Events or pasted values that let content run commands in another app.
- Weaknesses in the build, signing or release process.

Some of these features are still being built. Reports about their design are
welcome too.

## Out of scope

- Issues that require an already compromised Mac or user account.
- macOS showing a warning for builds that aren't notarized.
