# Testeurs IA des apps JOKKO FREIGHT (dépôt privé digital221/jokko-testers)

Un agent Claude Code par téléphone virtuel utilise l'app comme un vrai utilisateur et rend un rapport chiffré
avec captures. Décision de Daouda du 18/12/2026 : à faire tourner pour toutes les apps mobiles, et exigé à
chaque développement mobile (voir FLEET/CLAUDE.md).

## Où ça tourne
Sur le Mac de Daouda, comme « runner » GitHub autohébergé (gratuit : le VPS n'a pas KVM, la facturation GitHub
bloque les machines de GitHub). Android seulement pour l'instant (émulateurs arm64, API 33 et 36). iOS plus tard :
ses étapes modifient le système (sudo xcode-select, /etc/hosts, pfctl, brew) et doivent d'abord être isolées.

Adaptations faites dans ce dépôt (18/12/2026) :
- étapes Linux seulement sur Linux (apt, dnsmasq, iptables, KVM) ; émulateur arm64 sur Mac ;
- outils de l'agent (Claude Code, Pillow) installés dans le dossier temporaire de la tâche, jamais en global ;
- `ANDROID_SERIAL=emulator-5554` et relais adb verrouillé (`scripts/android/shim/adb`) : l'agent ne vise que
  l'émulateur ; refusés : -s/-t/-d/-e, -H/-P/-L, connect, push, pull, sync, install, backup, forward, root… ;
- comptes de test : `run_agent.sh` ne garde que le compte de l'app dans un fichier 0600 hors de l'espace de travail
  et retire le secret de l'environnement de l'agent ; `scripts/android/type_secret.py` le tape sans l'écrire dans
  aucun journal. Risque restant : un agent détourné peut taper ce compte dans un champ visible ; d'où la règle :
  uniquement des comptes `jokko-test-…` du serveur de test, jamais un vrai compte.

## Sécurité (à lire)
L'agent lit l'écran de l'app (texte non fiable) et a droit à `adb`. Sur une machine personnelle, il ne doit RIEN
pouvoir atteindre d'important : le runner tourne sous un **compte macOS séparé** (« testeurs »), sans accès à
~/.ssh, ~/Projets/FLEET/keys ni aux autres dossiers de Daouda. Débrancher les téléphones pendant les essais
quand c'est possible. Le secret JOKKO_TEST_LOGINS ne contient que des comptes `jokko-test-…` du serveur de test.

## Mise en service (à faire par Daouda, dans son terminal ; je ne lis aucune clé)
1. Créer le compte macOS standard « testeurs » (Réglages Système > Utilisateurs), s'y connecter une fois.
2. Sous ce compte : installer le runner GitHub (Settings > Actions > Runners > New self-hosted runner > macOS ARM64
   du dépôt digital221/jokko-testers), avec le libellé `jokko-mac`, puis `./svc.sh install && ./svc.sh start`.
   Le kit Android du compte : `ANDROID_HOME=/Users/Shared/android-sdk` (copie du SDK, ou Android Studio du compte).
3. Dans le clone du dépôt (compte de Daouda) : `./setup.sh` (paire de clés des résultats + connexion Claude).
4. Machines : `gh variable set LINUX_RUNNER --body jokko-mac` (les tâches Android tournent sur le Mac).
5. Comptes de test (JSON par identifiant d'app), tapé dans le terminal, jamais dans le chat :
   `gh secret set JOKKO_TEST_LOGINS` puis coller
   `{"sn.digitalfactory.jokkofreight": {"email": "...", "password": "..."}, "sn.digitalfactory.jokkofreight.client": {...}, "sn.digitalfactory.jokkofreight.transporteur": {...}}`
6. APK : après chaque lot Android, `release-aab/publier-testeurs.sh android-lot-AAAAMMJJ`.

## Lancer, lire
- `jokko/lancer.sh chauffeur|chargeur|transporteur [personas]` (2 personas par défaut ; lots de 2 à 4).
- `gh run list --workflow agent-testers.yml`, puis `bash scripts/collect.sh <id>` (déchiffre dans runs/<id>/).
- Lire runs/<id>/SUMMARY.md, ouvrir les captures de chaque anomalie avant d'y croire.
Personas JOKKO : jk-moussa, jk-awa-nuit (Chauffeur) ; jk-fatou, jk-john-tablet (Chargeur) ; jk-ibrahima,
jk-aminata-200 (Transporteur). Brief : briefs/jokko.md.
