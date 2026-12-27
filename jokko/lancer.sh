#!/bin/bash
# Lance les testeurs IA sur une app JOKKO, sur un runner autohébergé (Ubuntu ai-lab, utilisateur jokkorunner ;
# ou le Mac, compte séparé).
# Usage : jokko/lancer.sh chauffeur|chargeur|transporteur [personas séparées par des virgules]
# L'APK testé est celui du dernier lot signé, recopié dans JOKKO_APK_DIR du runner (~jokkorunner/jokko-apk
# sur ai-lab, /Users/Shared/jokko-apk sur le Mac) par
# release-aab/publier-testeurs.sh (le même que sur le Pixel et la tablette).
set -euo pipefail
case "${1:-}" in
  chauffeur)    ID=sn.digitalfactory.jokkofreight;              P=${2:-jk-moussa,jk-awa-nuit} ;;
  chargeur)     ID=sn.digitalfactory.jokkofreight.client;       P=${2:-jk-fatou,jk-john-tablet} ;;
  transporteur) ID=sn.digitalfactory.jokkofreight.transporteur; P=${2:-jk-ibrahima,jk-aminata-200} ;;
  *) echo "usage : $0 chauffeur|chargeur|transporteur [personas]"; exit 1 ;;
esac
# Dépôt explicite (20/12) : sans -R, gh visait le modèle amont pierridotite (403, rien lancé).
REPO=${JOKKO_TESTERS_REPO:-digital221/jokko-testers}
# block_hosts=none (21/12) : une valeur vide ou un espace est ignoré par GitHub et remet la liste par défaut, que le runner
# sans sudo refuse ; les apps JOKKO n'appellent aucun de ces services d'analyse.
# Modèle : Claude par défaut (secret CLAUDE_CODE_OAUTH_TOKEN) ; JOKKO_TESTERS_MODEL=codex utilise OpenAI (secret OPENAI_API_KEY, payant à l'usage).
MODEL=${JOKKO_TESTERS_MODEL:-sonnet}
gh workflow run agent-testers.yml -R "$REPO" -f model="$MODEL" \
  -f android_personas="$P" -f ios_personas=none \
  -f app_id="$ID" \
  -f android_build='cp "${JOKKO_APK_DIR:-/Users/Shared/jokko-apk}/'"$1"'.apk" ./jokko-'"$1"'.apk' -f apk_path="jokko-$1.apk" \
  -f brief=briefs/jokko.md -f block_hosts=none
echo "Lancé : $1 ($P, modèle $MODEL). Suivi : gh run list -R $REPO --workflow agent-testers.yml ; résultats : bash scripts/collect.sh <id du run>"
