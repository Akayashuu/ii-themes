# Security

## Report a problem

Use the [private report form](https://github.com/Akayashuu/ii-themes/security/advisories/new) of GitHub. Do not open a public issue.

Say what an attacker can do, how to reproduce it, and which version you run. Only the maintainer reads the report until a fix is published, and you are credited in the release unless you prefer otherwise.

## Versions

Only the latest [release](https://github.com/Akayashuu/ii-themes/releases) receives fixes.

## What counts

ii-themes shows content written by others: notifications, titles, the clipboard, web pages. The [rules for foreign content](docs/architecture.md#foreign-content) say what it accepts from them. Anything that gets around these rules is a security problem, and so is:

- a way to unlock the session, or to read private content on the lock screen
- a command run without the user asking for it
- a file written outside the folders of the kit, of the shell and of the applications it dresses

Themes and extensions brought from elsewhere are programs that run with your rights. A harmful one is not a flaw of the kit: only add those you trust.
