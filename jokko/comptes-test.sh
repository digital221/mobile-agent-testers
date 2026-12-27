#!/bin/bash
# Enregistre les comptes de test des testeurs IA dans le secret JOKKO_TEST_LOGINS (GitHub).
# Les mots de passe sont tapés sans s'afficher et ne sont écrits dans aucun fichier.
# Uniquement des comptes de test, jamais un vrai compte. Remplace les comptes enregistrés avant.
set -euo pipefail
REPO=${JOKKO_TESTERS_REPO:-digital221/jokko-testers}
ask() { # nom affiché, e-mail proposé
  local mail pass
  read -r -p "$1, e-mail${2:+ [$2]} (« - » pour passer) : " mail; mail=${mail:-${2:--}}
  if [ "$mail" = - ]; then MAIL=; PASS=; echo "  passé"; return; fi
  read -r -s -p "  mot de passe (rien ne s'affiche) : " pass; echo
  if [ -z "$pass" ]; then echo "  mot de passe vide : passé"; mail=; fi
  MAIL=$mail; PASS=$pass
}
ask "Transporteur" "auxiteur+transp2@mail.grokbot.com"; TE=$MAIL TP=$PASS
ask "Chargeur" "";  CE=$MAIL CP=$PASS
ask "Chauffeur" ""; DE=$MAIL DP=$PASS
[ -n "$TE$CE$DE" ] || { echo "Aucun compte saisi, rien d'enregistré."; exit 1; }
TE=$TE TP=$TP CE=$CE CP=$CP DE=$DE DP=$DP python3 -c '
import json, os
e = os.environ
apps = {"T": ".transporteur", "C": ".client", "D": ""}
print(json.dumps({"sn.digitalfactory.jokkofreight" + s: {"email": e[k + "E"], "password": e[k + "P"]} for k, s in apps.items() if e[k + "E"]}))
' | gh secret set JOKKO_TEST_LOGINS -R "$REPO"
