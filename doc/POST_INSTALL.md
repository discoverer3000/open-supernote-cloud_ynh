## 1. Create the first account (admin) — do it now

The service is reachable by visitors (the tablet needs it) and the **first
account created becomes the administrator** and locks public registration.
Create yours immediately, from a shell on the server:

```bash
PORT=$(sudo yunohost app setting __ID__ port)
sudo -u __ID__ env HOME=__INSTALL_DIR__ __INSTALL_DIR__/venv/bin/supernote admin --url "http://127.0.0.1:$PORT" user add vous@exemple.fr --name "Votre nom"
```

You will be prompted for a password. Use a strong, unique one: this account
protects all your synced notes.

Then check the web UI at <https://__DOMAIN__> and sign in with that account.

## 2. Connect the Supernote tablet

1. On the tablet, swipe down from the top bar and open
   **Settings → Sync → Supernote Cloud**, then choose **Private Cloud**.
2. Enter the server address `https://__DOMAIN__` and sign in with the admin
   account created above.
3. Under **Settings → Sync**, enable the folders you want to sync
   (`Note`, `Document`, `EXPORT`, `INBOX`, `SCREENSHOT`).
4. Tap the **Sync** icon in the top pull-down bar, and check that a test
   note appears in the web UI.

## Notes

- Accounts are managed by the app, not by YunoHost (no SSO/LDAP). Add
  other users with the same `supernote admin user add` command, or from
  the web UI settings.
- AI features and the MCP server are disabled in this package: nothing
  leaves your server.
- Backups are handled by YunoHost (database snapshot + synced files);
  see the package README for details and the recommended first test
  (backup, then restore, before trusting it with your only copy).
