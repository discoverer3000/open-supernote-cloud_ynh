## Before installing / Avant d'installer

- **Unofficial community project**, not affiliated with Ratta. It replaces
  the official Docker-based Private Cloud with a lightweight Python/SQLite
  server. / **Projet communautaire non officiel**, sans lien avec Ratta. Il
  remplace le Private Cloud officiel (Docker) par un serveur Python/SQLite
  léger.
- Install it at the **root of a dedicated (sub)domain** (path `/`).
  Sub-paths are refused by the install script. / Installez-le à la
  **racine d'un (sous-)domaine dédié** (chemin `/`). Les sous-chemins sont
  refusés par le script d'installation.
- Keep the main permission on **visitors**: the tablet cannot do YunoHost
  SSO, authentication is handled by the app itself. As a consequence,
  **create the first (admin) account immediately after installation** —
  until then, the first person to register becomes admin. / Gardez la
  permission principale sur **visitors** : la tablette ne sait pas faire le
  SSO YunoHost, l'authentification est assurée par l'application. En
  conséquence, **créez le premier compte (admin) immédiatement après
  l'installation** — avant cela, la première personne inscrite devient
  admin.
- No AI provider and no MCP server are enabled: your notes stay on this
  server. / Aucun fournisseur IA ni serveur MCP n'est activé : vos notes
  restent sur ce serveur.
- Installation downloads Python 3.13 and the locked dependencies (a few
  hundred MB, a few minutes depending on your connection). / L'installation
  télécharge Python 3.13 et les dépendances verrouillées (quelques
  centaines de Mo, quelques minutes selon votre connexion).
