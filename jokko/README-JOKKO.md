# Testeurs IA des apps JOKKO FREIGHT (dépôt privé digital221/jokko-testers)

Un agent Claude Code par téléphone virtuel utilise l'app comme un vrai utilisateur et rend un rapport chiffré
avec captures. Décision de Daouda du 18/12/2026 : à faire tourner pour toutes les apps mobiles, et exigé à
chaque développement mobile (voir FLEET/CLAUDE.md).

## Où ça tourne
Runner principal (18/12/2026) : la machine Ubuntu **ai-lab** du réseau local (192.168.1.165 ; x86_64, 12 cœurs,
15 Go, KVM), utilisateur dédié **jokkorunner** (groupes : jokkorunner, kvm ; ni sudo ni docker), libellé
`jokko-ubuntu`, service systemd utilisateur (linger actif). Outils dans son dossier : Java 17 (~/opt/jdk17), SDK
Android (~/android-sdk), runner (~/actions-runner, variables dans ~/actions-runner/.env), APK testés dans
~/jokko-apk. Accès : `ssh jokko-runner` (clé ~/.ssh/jokko_testers_ed25519 du Mac). Émulateurs x86_64 (KVM).
Le Mac reste possible en secours (compte macOS séparé, émulateurs arm64). iOS plus tard.

Sans sudo sur le runner : pas de blocage d'hôtes (lancer avec `-f block_hosts=`, ce que fait jokko/lancer.sh) ni
de rejeu `replay_traces` ; le workflow s'arrête avec une erreur claire plutôt que d'ignorer une protection.

Adaptations faites dans ce dépôt (18/12/2026) :
- étapes sudo (apt, dnsmasq, iptables, KVM, groupe sans internet) seulement sur les machines de GitHub ; contrôle
  « Self-hosted runner checks » sur les runners autohébergés ; émulateur arm64 sur Mac, x86_64 sur ai-lab ;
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
**Décision du 19/12/2026 : tout se fait sur ai-lab, pas sur le Mac (réservé au développement).** Sur ai-lab, compte
`falldaouda` : `gh` 2.108.0, Node 22.24.0 et Claude Code installés dans `~/.local/bin` (empreintes vérifiées). Daouda
lance `bash ~/jokko-testers-init.sh` : connexion GitHub, copie du dépôt dans `~/jokko-testers`, jeton Claude, `./setup.sh`
(la clé privée des résultats reste sur ai-lab, dans `~/.mobile-agent-testers/`), secret JOKKO_TEST_LOGINS. Les
résultats se déchiffrent aussi sur ai-lab : `cd ~/jokko-testers && bash scripts/collect.sh <id>`. Les étapes 1 à 6
ci-dessous (version Mac) ne servent plus.

1. Créer le compte macOS standard « testeurs » (Réglages Système > Utilisateurs), s'y connecter une fois.
2. Sous ce compte : installer le runner GitHub (Settings > Actions > Runners > New self-hosted runner > macOS ARM64
   du dépôt digital221/jokko-testers), avec le libellé `jokko-mac`, puis `./svc.sh install && ./svc.sh start`.
   Le kit Android du compte : `ANDROID_HOME=/Users/Shared/android-sdk` (copie du SDK, ou Android Studio du compte).
3. Dans le clone du dépôt (compte de Daouda) : `./setup.sh` (paire de clés des résultats + connexion Claude).
4. Machines : `gh variable set LINUX_RUNNER --body jokko-ubuntu` (les tâches Android tournent sur ai-lab).
5. Comptes de test (JSON par identifiant d'app), tapé dans le terminal, jamais dans le chat :
   `gh secret set JOKKO_TEST_LOGINS` puis coller
   `{"sn.digitalfactory.jokkofreight": {"email": "...", "password": "..."}, "sn.digitalfactory.jokkofreight.client": {...}, "sn.digitalfactory.jokkofreight.transporteur": {...}}`
6. APK : après chaque lot Android, `release-aab/publier-testeurs.sh android-lot-AAAAMMJJ` (copie aussi sur ai-lab).

## Lancer, lire
- `jokko/lancer.sh chauffeur|chargeur|transporteur [personas]` (2 personas par défaut ; lots de 2 à 4).
- `gh run list --workflow agent-testers.yml`, puis `bash scripts/collect.sh <id>` (déchiffre dans runs/<id>/).
- Lire runs/<id>/SUMMARY.md, ouvrir les captures de chaque anomalie avant d'y croire.
Personas JOKKO : jk-moussa, jk-awa-nuit (Chauffeur) ; jk-fatou, jk-john-tablet (Chargeur) ; jk-ibrahima,
jk-aminata-200 (Transporteur). Brief : briefs/jokko.md.
