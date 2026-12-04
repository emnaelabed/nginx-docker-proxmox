#!/usr/bin/env bash
# Construit l'image et (re)déploie le conteneur Nginx.
# Usage : bash scripts/deploy.sh   (depuis la racine du dépôt)
set -e
IMAGE="ammouna/nginx-perso:1.0"
NAME="web-nginx"
PORT="80"

echo "==> Construction de l'image $IMAGE"
docker build -t "$IMAGE" .

echo "==> Suppression de l'ancien conteneur (s'il existe)"
docker rm -f "$NAME" 2>/dev/null || true

echo "==> Lancement du conteneur $NAME (port hôte $PORT -> 80)"
docker run -d --name "$NAME" -p "$PORT":80 --restart unless-stopped "$IMAGE"

sleep 2
docker ps --filter "name=$NAME"
echo "==> Test local :"
curl -s -o /dev/null -w "HTTP %{http_code}\n" http://localhost:"$PORT"/
echo "==> Accès depuis le réseau local : http://$(hostname -I | awk '{print $1}'):$PORT"
