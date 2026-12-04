# Déploiement d'un serveur web conteneurisé

**Proxmox VE · Ubuntu Server 24.04 · Docker · Nginx**

Mini-projet — 3e année Licence Ingénierie Réseaux et Systèmes (IRS), Institut Supérieur d'Informatique de Mahdia (ISIMa), 2026-2027.
Réalisé par : **Emna El-Abed**

---

## 1. Objectif

Déployer un serveur web **Nginx** dans un **conteneur Docker**, hébergé sur une **machine virtuelle Ubuntu** créée et administrée dans **Proxmox VE**, et accessible depuis le réseau local avec une page web personnalisée.

## 2. Architecture

```
 PC Windows (navigateur)                     Serveur Proxmox VE
 ┌──────────────────────┐        ┌───────────────────────────────────────────┐
 │http://192.168.190.131│──LAN──▶  vmbr0 (pont réseau)                      │
 └──────────────────────┘        │   └─ VM 200 "web-docker" (Ubuntu 24.04)   │
                                 │        192.168.190.131:80                           │
                                 │          └─ Docker Engine                 │
                                 │               -p 80:80                    │
                                 │               └─ conteneur "web-nginx"    │
                                 │                    Nginx :80              │
                                 │                    /usr/share/nginx/html  │
                                 └───────────────────────────────────────────┘
```

| Élément | Valeur |
|---|---|
| Hyperviseur | Proxmox VE 9.3 (dans VMware Workstation Pro, réseau NAT) — `https://192.168.190.129:8006` |
| VM | ID `200`, nom `web-docker`, 2 vCPU, 2 Go RAM, 20 Go disque, pont `vmbr0` |
| Système invité | Ubuntu Server 24.04 LTS, utilisateur `ammouna` |
| IP de la VM | `192.168.190.131` (à compléter) — 192.168.190.2 `…` — masque `/24` |
| Image Docker | `ammouna/nginx-perso:1.0` (basée sur `nginx:stable-alpine`) |
| Conteneur | `web-nginx` |
| Ports | hôte `80/tcp` → conteneur `80/tcp` |
| Accès | `http://192.168.190.131` — santé : `http://192.168.190.131/health` |

## 3. Structure du dépôt

```
nginx-docker-proxmox/
├── Dockerfile            # image personnalisée basée sur l'image officielle Nginx
├── .dockerignore
├── nginx/default.conf    # configuration du site (racine, /health, en-têtes, 404)
├── site/                 # page web personnalisée (index.html, style.css, 404.html)
├── scripts/deploy.sh     # build + (re)lancement du conteneur
├── scripts/demo.sh       # démonstration stop / start / restart
├── rapport/rapport.tex   # rapport LaTeX
└── rapport/captures/     # captures d'écran de chaque étape
```

## 4. Installation

### 4.0 Proxmox VE
Proxmox VE 9.3 est installé dans une VM VMware Workstation Pro (4 vCPU avec *Virtualize Intel VT-x/EPT*, 4 Go RAM, 64 Go, réseau NAT). Interface : `https://192.168.190.129:8006`.

### 4.1 VM dans Proxmox
1. Télécharger l'ISO Ubuntu Server 24.04 dans `local (pve) → ISO Images → Download from URL`.
2. `Create VM` : ID 200, nom `web-docker`, ISO Ubuntu, disque 20 Go, 2 cœurs, 2048 Mo, pont `vmbr0`, VirtIO.
3. Installer Ubuntu Server en cochant **Install OpenSSH server** (sans le snap Docker).
4. Relever l'IP : `ip -4 a`, puis se connecter depuis Windows : `ssh emna@192.168.190.131`.

### 4.2 Docker
```bash
sudo apt update && sudo apt upgrade -y
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER      # puis se déconnecter / reconnecter
docker run --rm hello-world
```

### 4.3 Déploiement du serveur web
```bash
git clone https://github.com/emnaelabed/nginx-docker-proxmox.git
cd nginx-docker-proxmox
docker build -t ammouna/nginx-perso:1.0 .
docker run -d --name web-nginx -p 80:80 --restart unless-stopped ammouna/nginx-perso:1.0
```
ou, en une commande : `bash scripts/deploy.sh`

## 5. Utilisation

- Depuis n'importe quelle machine du réseau local : ouvrir **`http://192.168.190.131`**.
- Test en ligne de commande : `curl -I http://192.168.190.131` → `HTTP/1.1 200 OK` et `X-Served-By: nginx-docker-<id>`.
- La page affiche le nom (ID) et l'IP du conteneur ainsi que l'heure de la requête (injectés par Nginx via `sub_filter`).

## 6. Commandes de gestion du conteneur

| Commande | Rôle |
|---|---|
| `docker ps` / `docker ps -a` | conteneurs actifs / tous |
| `docker stop web-nginx` | arrêter le serveur |
| `docker start web-nginx` | démarrer le serveur |
| `docker restart web-nginx` | redémarrer le serveur |
| `docker logs -f web-nginx` | journaux d'accès en direct |
| `docker exec -it web-nginx sh` | shell dans le conteneur |
| `docker inspect web-nginx` | IP interne, ports, état de santé |
| `docker stats --no-stream` | consommation CPU / mémoire |
| `docker rm -f web-nginx` | supprimer le conteneur |
| `docker rmi ammouna/nginx-perso:1.0` | supprimer l'image |

Démonstration guidée : `bash scripts/demo.sh`

## 7. Captures

Les captures de chaque étape sont dans [`rapport/captures/`](rapport/captures/), par exemple :

![Page web](rapport/captures/11-navigateur.png)
![docker ps](rapport/captures/09-docker-run-ps.png)

## 8. Rapport

Le rapport (choix techniques, étapes, difficultés) est dans [`rapport/rapport.tex`](rapport/rapport.tex) — PDF : `rapport/rapport.pdf`.
