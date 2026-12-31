**Open Private Cloud for Supernote** is an unofficial, community-developed
server that speaks the Supernote Private Cloud protocol. It lets a Supernote
tablet (Nomad A6 X2, Manta A5 X2, A5 X, A6 X) sync its notes, documents and
tasks to your own server instead of a third-party cloud.

Unlike the official Ratta stack (Docker, MariaDB, Redis, ~2 GB of RAM), this
implementation is a single Python process backed by SQLite: about 160 MB of
RAM at idle with the web UI enabled. It provides:

- native tablet sync (Note, Document, EXPORT, INBOX, SCREENSHOT) with
  real-time updates over Socket.IO;
- a web UI to browse synced files and tasks and preview notebooks;
- per-user storage quotas and an admin CLI;
- optional AI features upstream, **disabled in this package**: no data is
  sent to any external provider, and the MCP server is turned off.

This project is not affiliated with, endorsed by, or sponsored by Shanghai
Ratta Smart Technology Co., Ltd. *Supernote* is a trademark of its owner.

The app must be installed at the root of a dedicated (sub)domain. Accounts
are managed by the app itself (no YunoHost SSO/LDAP), so the main permission
must stay open to visitors for the tablet to reach the service: create the
first (admin) account immediately after installation.
