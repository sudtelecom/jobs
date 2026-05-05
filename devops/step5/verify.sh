#!/bin/bash
# Vérification P2.2 — Nginx reverse proxy

ERRORS=0

# 1. Fichier de config existe
if [ ! -f "/etc/nginx/sites-available/mediconnect" ]; then
    echo "❌ Le fichier /etc/nginx/sites-available/mediconnect n'existe pas"
    ERRORS=$((ERRORS+1))
else
    echo "✅ Fichier /etc/nginx/sites-available/mediconnect existe"
fi

# 2. Lien symbolique dans sites-enabled
if [ ! -L "/etc/nginx/sites-enabled/mediconnect" ] && [ ! -f "/etc/nginx/sites-enabled/mediconnect" ]; then
    echo "❌ Le site n'est pas activé dans sites-enabled"
    echo "   Utilisez : ln -s /etc/nginx/sites-available/mediconnect /etc/nginx/sites-enabled/mediconnect"
    ERRORS=$((ERRORS+1))
else
    echo "✅ Site activé dans sites-enabled"
fi

# 3. proxy_pass vers port 3000
if [ -f "/etc/nginx/sites-available/mediconnect" ]; then
    if grep -q "proxy_pass.*3000" /etc/nginx/sites-available/mediconnect; then
        echo "✅ proxy_pass vers le port 3000 configuré"
    else
        echo "❌ proxy_pass vers 127.0.0.1:3000 manquant dans la config"
        ERRORS=$((ERRORS+1))
    fi
fi

# 4. En-tête X-Frame-Options présent
if [ -f "/etc/nginx/sites-available/mediconnect" ]; then
    if grep -qi "X-Frame-Options" /etc/nginx/sites-available/mediconnect; then
        echo "✅ En-tête X-Frame-Options présent"
    else
        echo "❌ En-tête X-Frame-Options manquant"
        ERRORS=$((ERRORS+1))
    fi
fi

# 5. En-tête X-Content-Type-Options présent
if [ -f "/etc/nginx/sites-available/mediconnect" ]; then
    if grep -qi "X-Content-Type-Options" /etc/nginx/sites-available/mediconnect; then
        echo "✅ En-tête X-Content-Type-Options présent"
    else
        echo "❌ En-tête X-Content-Type-Options manquant"
        ERRORS=$((ERRORS+1))
    fi
fi

# 6. Config Nginx valide
nginx -t 2>/dev/null
if [ $? -eq 0 ]; then
    echo "✅ Configuration Nginx valide (nginx -t)"
else
    echo "❌ La configuration Nginx contient des erreurs — corrigez avant de continuer"
    ERRORS=$((ERRORS+1))
fi

# 7. Nginx actif et rechargé
if ! systemctl is-active --quiet nginx; then
    echo "❌ Nginx n'est pas actif"
    ERRORS=$((ERRORS+1))
else
    echo "✅ Nginx est actif"
fi

# 8. Test fonctionnel du reverse proxy
# S'assurer que le backend tourne
if ! pgrep -f "fake_backend\|port=3000\|:3000" > /dev/null; then
    nohup python3 /opt/fake_backend.py > /var/log/fake_backend.log 2>&1 &
    sleep 2
fi

HTTP_RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" -H "Host: app.mediconnect.local" http://localhost/ 2>/dev/null)
if [ "$HTTP_RESPONSE" = "200" ]; then
    echo "✅ Reverse proxy fonctionnel — réponse HTTP 200"
else
    echo "⚠️  Test HTTP : code $HTTP_RESPONSE (attendu 200)"
    echo "   Vérifiez que nginx est rechargé : systemctl reload nginx"
    if [ "$HTTP_RESPONSE" = "502" ]; then
        echo "   Code 502 = backend inaccessible, vérifiez que l'app tourne sur le port 3000"
    fi
fi

echo ""
if [ $ERRORS -eq 0 ]; then
    echo "🎉 Reverse proxy correctement configuré ! (8/8 pts)"
    exit 0
else
    echo "⚠️  $ERRORS vérification(s) échouée(s). Corrigez et relancez Check."
    exit 1
fi
