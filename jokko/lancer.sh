#!/bin/bash
# Lance les testeurs IA sur une app JOKKO, sur le Mac (runner autohébergé, compte macOS séparé).
# Usage : jokko/lancer.sh chauffeur|chargeur|transporteur [personas séparées par des virgules]
# L'APK testé est celui du dernier lot signé, recopié dans /Users/Shared/jokko-apk par
# release-aab/publier-testeurs.sh (le même que sur le Pixel et la tablette).
set -euo pipefail
case "${1:-}" in
  chauffeur)    ID=sn.digitalfactory.jokkofreight;              P=${2:-jk-moussa,jk-awa-nuit} ;;
  chargeur)     ID=sn.digitalfactory.jokkofreight.client;       P=${2:-jk-fatou,jk-john-tablet} ;;
  transporteur) ID=sn.digitalfactory.jokkofreight.transporteur; P=${2:-jk-ibrahima,jk-aminata-200} ;;
  *) echo "usage : $0 chauffeur|chargeur|transporteur [personas]"; exit 1 ;;
esac
gh workflow run agent-testers.yml \
  -f android_personas="$P" -f ios_personas=none \
  -f app_id="$ID" \
  -f android_build="cp /Users/Shared/jokko-apk/$1.apk ./jokko-$1.apk" -f apk_path="jokko-$1.apk" \
  -f brief=briefs/jokko.md -f block_hosts=""
echo "Lancé : $1 ($P). Suivi : gh run list --workflow agent-testers.yml ; résultats : bash scripts/collect.sh <id du run>"
