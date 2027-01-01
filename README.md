# Open Supernote Cloud — package YunoHost

[![Built with Muse](https://vibecoded.fyi/badges/flat/llms/llama.svg)](https://vibecoded.fyi/)

Package YunoHost **natif** (sans Docker) pour
[Open Private Cloud for Supernote](https://github.com/allenporter/supernote),
le serveur communautaire libre qui parle le protocole Private Cloud de
Supernote : synchronisez votre tablette Supernote (Nomad A6 X2, Manta A5 X2,
A5 X, A6 X) sur votre propre serveur YunoHost.

> **Avertissement** — Projet communautaire **non officiel**, sans lien avec
> Shanghai Ratta Smart Technology Co., Ltd., ni approuvé ou sponsorisé par
> elle. *Supernote* est une marque de son propriétaire. Ce package n'est pas
> (encore) dans le catalogue officiel YunoHost : installez-le depuis son
> dépôt Git, comme ci-dessous, et testez-le avant de lui confier votre
> seule copie de notes.

## Ce que fait le package

- Un seul processus Python + SQLite, service systemd dédié, reverse proxy
  nginx HTTPS avec WebSocket (Socket.IO) et uploads jusqu'à 1 Go.
  Environ 160 Mo de RAM au repos avec l'interface web, contre ~2 Go pour la
  stack officielle Docker/MariaDB/Redis de Ratta.
- Python 3.13 isolé dans le dossier de l'app, provisionné par
  [uv](https://github.com/astral-sh/uv) épinglé avec checksums (YunoHost 12
  / Debian Bookworm ne fournit que Python 3.11, l'amont exige ≥ 3.13).
  Dépendances verrouillées par le `uv.lock` de l'amont
  (`uv sync --frozen`). Aucun Docker, aucune base externe, rien installé
  au niveau système hormis `sqlite3`, `ca-certificates` et `curl`.
- Sources épinglées avec sha256 dans `manifest.toml` : amont
  `allenporter/supernote` **0.30.1**, uv **0.13.17** (amd64 et arm64).
- Interface web activée ; **IA désactivée** (aucun fournisseur configuré,
  rien ne sort du serveur), **serveur MCP désactivé**, métriques Prometheus
  désactivées.
- Sauvegarde YunoHost : snapshot SQLite cohérent (`.backup` en ligne,
  service en marche) + configuration + fichiers synchronisés. Le cache de
  pages et les uploads en cours sont exclus (régénérés). La restauration
  reconstruit le code et le venv depuis les sources épinglées (accès
  réseau requis, comme une installation).

## Limites et choix assumés

- **Racine d'un (sous-)domaine dédié uniquement** (chemin `/`). Les
  sous-chemins sont refusés à l'installation : l'amont génère des URL
  absolues et des chemins Socket.IO.
- **Pas de SSO/LDAP YunoHost** : les comptes sont ceux de l'application.
  La permission principale doit donc rester ouverte aux **visitors** pour
  que la tablette joigne le service. Conséquence : le **premier compte
  créé devient admin** et verrouille les inscriptions — créez-le
  immédiatement après l'installation (voir ci-dessous), avec un mot de
  passe fort et unique.
- **Instance unique** (`multi_instance = false`) : un cloud privé par
  serveur, à la racine de son domaine.
- Architectures **amd64 et arm64**. YunoHost ≥ 12.1.17 (testé en conception
  pour 12.1.46), helpers 2.1, packaging_format 2.

## Installation

Déposez le contenu de ce dossier à la racine d'un dépôt GitHub (par exemple
`open-supernote-cloud_ynh`, avec `manifest.toml` à la racine), puis, sur le
serveur, avec un sous-domaine déjà créé dans YunoHost (et son certificat
Let's Encrypt) :

```bash
sudo yunohost app install https://github.com/<votre-compte>/open-supernote-cloud_ynh
```

Ou en non-interactif, en précisant le domaine :

```bash
sudo yunohost app install https://github.com/<votre-compte>/open-supernote-cloud_ynh \
  --args "domain=notes.exemple.fr&path=/&init_main_permission=visitors"
```

L'installation télécharge Python 3.13 et les dépendances verrouillées :
quelques centaines de Mo et quelques minutes selon la connexion et la
machine.

### Créer le compte admin (tout de suite après)

```bash
PORT=$(sudo yunohost app setting open-supernote-cloud port)
sudo -u open-supernote-cloud env HOME=/var/www/open-supernote-cloud \
  /var/www/open-supernote-cloud/venv/bin/supernote admin \
  --url "http://127.0.0.1:$PORT" user add vous@exemple.fr --name "Votre nom"
```

Le mot de passe est demandé de façon interactive. Vérifiez ensuite
l'interface web sur `https://<votre-sous-domaine>`.

### Connecter la tablette

1. Sur la Supernote : balayez depuis le haut, **Settings → Sync →
   Supernote Cloud**, puis choisissez **Private Cloud**.
2. Adresse du serveur : `https://<votre-sous-domaine>`, connexion avec le
   compte admin ci-dessus.
3. Dans **Settings → Sync**, activez les dossiers à synchroniser
   (`Note`, `Document`, `EXPORT`, `INBOX`, `SCREENSHOT`).
4. Touchez l'icône **Sync** et vérifiez qu'une note de test apparaît dans
   l'interface web.

## Test prudent recommandé (première installation)

1. Sauvegarde YunoHost complète (ou snapshot VM) avant l'installation.
2. Installation, création immédiate du compte admin, connexion de la
   tablette, synchronisation d'**une note de test**.
3. `sudo yunohost backup create --apps open-supernote-cloud`, puis test de
   restauration (idéalement sur une VM de test) avant de synchroniser
   toute votre bibliothèque.
4. En cas de souci : le journal de l'application est
   `/var/log/open-supernote-cloud/open-supernote-cloud.log`
   (`journalctl -u open-supernote-cloud` ne montre que le cycle de vie
   systemd, la sortie de l'app va dans ce fichier, tourné par logrotate).
   Si le contrôle de santé échoue pendant l'installation, le package
   verse automatiquement la fin de ce journal, l'état du service et les
   ports en écoute dans le journal d'installation YunoHost : c'est ce
   journal complet qu'il faut transmettre pour diagnostic.

## Correction 0.30.1~ynh2 (échec de la première installation réelle)

La première installation réelle (YunoHost 12.1.46, amd64) a échoué au
contrôle de santé du package, puis YunoHost a tout rollbacké. Le journal
de l'app a montré la cause : l'app écoutait bien sur le bon port après
~40 s de migrations de base, mais répondait **HTTP 400** à chaque
requête locale directe (`Too many X-Forwarded-For values: [...],
expected 3`, middleware `aiohttp_remotes`). Notre `config.yaml`
utilisait `proxy_mode: strict` avec `trusted_proxies: [127.0.0.1, ::1]` ;
or l'amont traduit chaque entrée de `trusted_proxies` en un *saut* de
proxy attendu par `XForwardedStrict` : il exigeait donc une chaîne
`X-Forwarded-For` de 2 valeurs, alors que nginx n'en envoie qu'une et
que les requêtes directes (contrôle de santé, CLI admin) n'en envoient
aucune. Le trafic réel via nginx aurait été rejeté de la même façon.

Corrections en `~ynh2` :

- `proxy_mode: relaxed` (le mode recommandé par l'amont derrière
  nginx/Caddy), sans `trusted_proxies`. Les requêtes directes en
  loopback passent, le trafic nginx aussi.
- nginx **écrase** `X-Forwarded-For` avec `$remote_addr` au lieu de
  l'allonger (`$proxy_add_x_forwarded_for`) : un en-tête forgé par un
  client n'atteint jamais l'app, qui n'écoute que sur loopback.
- Réglages critiques aussi épinglés en variables `SUPERNOTE_*` dans
  l'unité systemd (priorité env > YAML chez l'amont) : host, port,
  storage, base_url, proxy_mode, web/mcp/metrics.
- Contrôle de santé : budget porté de 90 à 180 s (premier démarrage =
  migrations avant écoute), message distinguant « pas encore en
  écoute » de « répond en erreur HTTP », et diagnostic automatique
  (état du service, ports en écoute, fin du journal de l'app) versé
  dans le journal d'installation en cas d'échec.

**Réinstaller après cet échec** : l'installation ratée a été
entièrement rollbackée, il n'y a rien à désinstaller. Poussez la
version corrigée du package sur votre dépôt GitHub, puis relancez
exactement la même commande :

```bash
sudo yunohost app install https://github.com/<votre-compte>/open-supernote-cloud_ynh
```

et créez le compte admin immédiatement après (voir plus haut).

## Mise à jour

Comme les autres apps, une fois le dépôt GitHub à jour :

```bash
sudo yunohost app upgrade open-supernote-cloud
```

Les données et la configuration sont conservées, le venv est reconstruit,
les migrations de base sont appliquées par l'app au démarrage. Une
sauvegarde de sécurité est créée automatiquement par YunoHost avant la
mise à jour (elle ne couvre pas le dossier de données : pensez à votre
propre sauvegarde régulière).

### Monter la version amont (mainteneur du package)

Les stratégies d'autoupdate sont déclarées dans `manifest.toml`
(`latest_github_tag` pour l'amont, `latest_github_release` pour uv) pour
les outils du catalogue YunoHost. À la main :

1. Choisir le nouveau tag amont (ex. `0.31.0`), télécharger
   `https://github.com/allenporter/supernote/archive/refs/tags/<tag>.tar.gz`
   et calculer son `sha256sum`.
2. Dans `manifest.toml` : mettre à jour `version` (`<tag>~ynh1`), l'`url`
   et le `sha256` de `[resources.sources.main]`. Même principe pour uv
   (`amd64.url`/`arm64.url` et leurs sha256, vérifiables contre les
   fichiers `.sha256` publiés par Astral).
3. Relire les notes de version amont (migrations, changements de config),
   ajuster `conf/config.yaml` si besoin, tester install + upgrade +
   backup/restore sur une VM, puis pousser sur GitHub.

## Arborescence

```
manifest.toml          # métadonnées, questions d'installation, ressources
conf/
  config.yaml          # configuration de l'app (régénérée par le package)
  nginx.conf           # reverse proxy (WebSocket, uploads 1 Go)
  systemd.service      # service durci, écoute loopback uniquement
scripts/
  _common.sh           # fonctions partagées (sources, venv, config, santé)
  install / upgrade / remove / backup / restore / change_url
doc/
  DESCRIPTION.md / DESCRIPTION_fr.md
  PRE_INSTALL.md / POST_INSTALL.md / ADMIN.md
tests.toml             # package_check : racine uniquement, visitors
```

## Licence

Le code amont est sous licence Apache-2.0. Les scripts de ce package sont
sous licence MIT (voir `LICENSE`).
