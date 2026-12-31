**Open Private Cloud for Supernote** est un serveur communautaire non
officiel qui parle le protocole Private Cloud de Supernote. Il permet à une
tablette Supernote (Nomad A6 X2, Manta A5 X2, A5 X, A6 X) de synchroniser
ses notes, documents et tâches sur votre propre serveur plutôt que dans un
cloud tiers.

Contrairement à la stack officielle de Ratta (Docker, MariaDB, Redis,
environ 2 Go de RAM), cette implémentation tient en un seul processus
Python adossé à SQLite : environ 160 Mo de RAM au repos avec l'interface
web. Elle fournit :

- la synchronisation native de la tablette (Note, Document, EXPORT, INBOX,
  SCREENSHOT) avec mises à jour en temps réel via Socket.IO ;
- une interface web pour parcourir fichiers et tâches synchronisés et
  prévisualiser les carnets ;
- des quotas de stockage par utilisateur et une CLI d'administration ;
- des fonctions IA optionnelles en amont, **désactivées dans ce package** :
  aucune donnée n'est envoyée à un fournisseur externe, et le serveur MCP
  est éteint.

Ce projet n'est ni affilié à Shanghai Ratta Smart Technology Co., Ltd., ni
approuvé ou sponsorisé par elle. *Supernote* est une marque de son
propriétaire.

L'application doit être installée à la racine d'un (sous-)domaine dédié.
Les comptes sont gérés par l'application elle-même (pas de SSO/LDAP
YunoHost), la permission principale doit donc rester ouverte aux visiteurs
pour que la tablette joigne le service : créez le premier compte (admin)
immédiatement après l'installation.
