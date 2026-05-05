#!/bin/bash
# Ce script s'exécute en arrière-plan au démarrage du scénario
# Il prépare l'environnement avant que le candidat commence

export DEBIAN_FRONTEND=noninteractive

# --- Mise à jour et outils de base ---
apt-get update -qq
apt-get install -y -qq curl wget gnupg2 ufw fail2ban \
    nginx python3-pip git apt-transport-https ca-certificates \
    software-properties-common 2>/dev/null

# --- Docker ---
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
    -o /etc/apt/keyrings/docker.asc 2>/dev/null
chmod a+r /etc/apt/keyrings/docker.asc
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] \
    https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" \
    > /etc/apt/sources.list.d/docker.list
apt-get update -qq
apt-get install -y -qq docker-ce docker-ce-cli containerd.io \
    docker-buildx-plugin docker-compose-plugin 2>/dev/null

# --- Zabbix Agent 2 (dépôt officiel) ---
wget -q https://repo.zabbix.com/zabbix/7.0/ubuntu/pool/main/z/zabbix-release/zabbix-release_7.0-1+ubuntu22.04_all.deb \
    -O /tmp/zabbix-release.deb 2>/dev/null
dpkg -i /tmp/zabbix-release.deb 2>/dev/null
apt-get update -qq
apt-get install -y -qq zabbix-agent2 2>/dev/null

# --- Simuler un backend applicatif sur le port 3000 ---
pip3 install flask -q 2>/dev/null
cat > /opt/fake_backend.py << 'EOF'
from flask import Flask
app = Flask(__name__)
@app.route('/')
def index():
    return '<h1>Backend MediConnect</h1><p>Application interne - port 3000</p>'
if __name__ == '__main__':
    app.run(host='0.0.0.0', port=3000)
EOF
nohup python3 /opt/fake_backend.py > /var/log/fake_backend.log 2>&1 &

# --- Générer de faux logs d'auth pour la partie logs ---
for i in $(seq 1 30); do
    echo "$(date '+%b %d %H:%M:%S') server sshd[1234]: Failed password for root from 192.168.1.$((RANDOM % 50 + 1)) port $((RANDOM % 10000 + 40000)) ssh2" >> /var/log/auth.log
done
for i in $(seq 1 15); do
    echo "$(date '+%b %d %H:%M:%S') server sshd[1234]: Failed password for invalid user admin from 10.0.0.$((RANDOM % 20 + 1)) port $((RANDOM % 10000 + 40000)) ssh2" >> /var/log/auth.log
done
echo "$(date '+%b %d %H:%M:%S') server sshd[1234]: Accepted password for alice from 192.168.10.5 port 54321 ssh2" >> /var/log/auth.log

# --- Répertoire de travail pour le candidat ---
mkdir -p /home/candidat/monapp
useradd -m -s /bin/bash candidat 2>/dev/null || true

# --- Désactiver ufw au départ (le candidat le configure) ---
ufw disable 2>/dev/null || true

# --- Nginx : supprimer la config par défaut ---
rm -f /etc/nginx/sites-enabled/default
systemctl start nginx 2>/dev/null || true

# --- Marquer la fin du setup ---
touch /tmp/setup_done
echo "Setup MediConnect terminé" >> /var/log/setup.log
