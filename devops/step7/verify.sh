#!/bin/bash
# Vérification P4.1 — Docker et Dockerfile

ERRORS=0

# 1. Docker installé et daemon actif
if ! command -v docker &>/dev/null; then
    echo "❌ Docker n'est pas installé"
    ERRORS=$((ERRORS+1))
    exit 1
fi
if ! docker info &>/dev/null; then
    echo "❌ Le daemon Docker n'est pas actif. Utilisez : systemctl start docker"
    ERRORS=$((ERRORS+1))
    exit 1
fi
echo "✅ Docker est disponible"

# 2. Répertoire /home/candidat/monapp existe
if [ ! -d "/home/candidat/monapp" ]; then
    echo "❌ Répertoire /home/candidat/monapp n'existe pas"
    ERRORS=$((ERRORS+1))
else
    echo "✅ Répertoire /home/candidat/monapp existe"
fi

# 3. Dockerfile présent
if [ ! -f "/home/candidat/monapp/Dockerfile" ]; then
    echo "❌ Dockerfile absent dans /home/candidat/monapp/"
    ERRORS=$((ERRORS+1))
else
    echo "✅ Dockerfile présent"
fi

# 4. Dockerfile contient les éléments clés
if [ -f "/home/candidat/monapp/Dockerfile" ]; then
    DF="/home/candidat/monapp/Dockerfile"
    grep -qi "FROM python" "$DF"     && echo "✅ FROM python présent"     || { echo "❌ FROM python manquant"; ERRORS=$((ERRORS+1)); }
    grep -qi "WORKDIR"     "$DF"     && echo "✅ WORKDIR présent"         || { echo "❌ WORKDIR manquant"; ERRORS=$((ERRORS+1)); }
    grep -qi "EXPOSE 5000\|EXPOSE 8" "$DF" && echo "✅ EXPOSE présent"   || { echo "❌ EXPOSE manquant"; ERRORS=$((ERRORS+1)); }
    grep -qi "CMD"         "$DF"     && echo "✅ CMD présent"             || { echo "❌ CMD manquant"; ERRORS=$((ERRORS+1)); }
fi

# 5. Image monapp:1.0 construite
if docker image inspect monapp:1.0 &>/dev/null; then
    echo "✅ Image monapp:1.0 existe"
else
    echo "❌ Image monapp:1.0 introuvable. Utilisez : cd /home/candidat/monapp && docker build -t monapp:1.0 ."
    ERRORS=$((ERRORS+1))
fi

# 6. Conteneur webapp en cours d'exécution
if docker ps --format '{{.Names}}' | grep -q "^webapp$"; then
    echo "✅ Conteneur 'webapp' en cours d'exécution"
else
    echo "❌ Conteneur 'webapp' non trouvé ou arrêté"
    echo "   Utilisez : docker run -d -p 8888:5000 --name webapp monapp:1.0"
    # Essayer de le démarrer si il existe mais est stoppé
    docker start webapp 2>/dev/null || true
    ERRORS=$((ERRORS+1))
fi

# 7. Port 8888 répond
sleep 2
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8888 2>/dev/null)
if [ "$HTTP_CODE" = "200" ]; then
    RESPONSE=$(curl -s http://localhost:8888 2>/dev/null)
    echo "✅ Application répond sur http://localhost:8888"
    echo "   → Réponse : $RESPONSE"
else
    echo "❌ http://localhost:8888 ne répond pas (code: $HTTP_CODE)"
    echo "   Vérifiez : docker ps et docker logs webapp"
    ERRORS=$((ERRORS+1))
fi

echo ""
if [ $ERRORS -eq 0 ]; then
    echo "🎉 Image Docker construite et conteneur fonctionnel ! (6/6 pts)"
    exit 0
else
    echo "⚠️  $ERRORS vérification(s) échouée(s). Corrigez et relancez Check."
    exit 1
fi
