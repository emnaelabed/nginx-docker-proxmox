# ------------------------------------------------------------
# Image Nginx personnalisée - Mini-projet "Serveur web conteneurisé"
# Base : image officielle Nginx (variante Alpine, légère ~50 Mo)
# ------------------------------------------------------------
FROM nginx:stable-alpine

# Métadonnées de l'image (visibles avec : docker inspect)
LABEL org.opencontainers.image.title="nginx-perso" \
      org.opencontainers.image.description="Serveur web Nginx avec page personnalisée (Proxmox + Docker)" \
      org.opencontainers.image.authors="Ammouna - ISIMa, 3e année IRS"

# 1. Supprimer la page d'accueil par défaut de Nginx
RUN rm -rf /usr/share/nginx/html/*

# 2. Copier notre configuration du site
COPY nginx/default.conf /etc/nginx/conf.d/default.conf

# 3. Copier notre page web personnalisée
COPY site/ /usr/share/nginx/html/

# 4. Documenter le port écouté par Nginx dans le conteneur
EXPOSE 80

# 5. Vérification de santé : Docker teste /health toutes les 30 s
HEALTHCHECK --interval=30s --timeout=3s --retries=3 \
  CMD wget -q --spider http://127.0.0.1/health || exit 1

# Pas de CMD : on garde celle de l'image officielle -> nginx -g 'daemon off;'
