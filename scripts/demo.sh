#!/usr/bin/env bash
# Démonstration : état, arrêt, démarrage et redémarrage du conteneur.
# Usage : bash scripts/demo.sh   (appuyer sur Entrée entre chaque étape)
NAME="web-nginx"
URL="http://localhost/"
pause() { echo; read -rp "--- Entrée pour continuer ---"; echo; }
code() { curl -s -o /dev/null -m 3 -w "Réponse HTTP : %{http_code}\n" "$URL" || echo "Réponse HTTP : aucune (serveur injoignable)"; }

echo "### 1. État initial";            docker ps --filter "name=$NAME"; code; pause
echo "### 2. Arrêt : docker stop";     docker stop "$NAME"; docker ps -a --filter "name=$NAME"; code; pause
echo "### 3. Démarrage : docker start"; docker start "$NAME"; sleep 2; docker ps --filter "name=$NAME"; code; pause
echo "### 4. Redémarrage : docker restart"; docker restart "$NAME"; sleep 2; docker ps --filter "name=$NAME"; code; pause
echo "### 5. Derniers journaux";       docker logs --tail 10 "$NAME"
