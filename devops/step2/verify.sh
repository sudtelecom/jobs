#!/bin/bash
# Vérification P1.2 — Script et cron

ERRORS=0

# 1. Nginx est actif
if ! systemctl is-active --quiet nginx; then
    echo "❌ Nginx n'est pas actif. Utilisez : systemctl start nginx"
    ERRORS=$((ERRORS+1))
else
    echo "✅ Nginx est actif"
fi

# 2. Nginx activé au démarrage
if ! systemctl is-enabled --quiet nginx; then
    echo "❌ Nginx n'est pas activé au démarrage. Utilisez : systemctl enable nginx"
    ERRORS=$((ERRORS+1))
else
    echo "✅ Nginx activé au démarrage"
fi

# 3. Le script existe
if [ ! -f "/usr/local/bin/check_nginx.sh" ]; then
    echo "❌ Le script /usr/local/bin/check_nginx.sh n'existe pas"
    ERRORS=$((ERRORS+1))
else
    echo "✅ Script /usr/local/bin/check_nginx.sh existe"
fi

# 4. Le script est exécutable
if [ -f "/usr/local/bin/check_nginx.sh" ]; then
    if [ ! -x "/usr/local/bin/check_nginx.sh" ]; then
        echo "❌ Le script n'est pas exécutable. Utilisez : chmod +x /usr/local/bin/check_nginx.sh"
        ERRORS=$((ERRORS+1))
    else
        echo "✅ Script est exécutable"
    fi
fi

# 5. Le script contient les éléments clés
if [ -f "/usr/local/bin/check_nginx.sh" ]; then
    if ! grep -q "is-active\|status nginx\|pgrep nginx" /usr/local/bin/check_nginx.sh; then
        echo "❌ Le script ne vérifie pas l'état de Nginx (is-active, status ou pgrep)"
        ERRORS=$((ERRORS+1))
    else
        echo "✅ Script vérifie l'état de Nginx"
    fi

    if ! grep -q "check_nginx.log" /usr/local/bin/check_nginx.sh; then
        echo "❌ Le script n'écrit pas dans /var/log/check_nginx.log"
        ERRORS=$((ERRORS+1))
    else
        echo "✅ Script écrit dans check_nginx.log"
    fi
fi

# 6. Exécuter le script et vérifier la création du log
if [ -f "/usr/local/bin/check_nginx.sh" ] && [ -x "/usr/local/bin/check_nginx.sh" ]; then
    bash /usr/local/bin/check_nginx.sh 2>/dev/null
    if [ ! -f "/var/log/check_nginx.log" ]; then
        echo "❌ Le fichier /var/log/check_nginx.log n'a pas été créé après exécution du script"
        ERRORS=$((ERRORS+1))
    else
        echo "✅ Fichier /var/log/check_nginx.log créé"
        echo "   → Contenu : $(tail -1 /var/log/check_nginx.log)"
    fi
fi

# 7. Ligne cron présente (vérifier crontab root)
CRON_CONTENT=$(crontab -l 2>/dev/null || true)
if echo "$CRON_CONTENT" | grep -q "check_nginx"; then
    echo "✅ Ligne cron trouvée pour check_nginx"
    # Vérifier la fréquence */10
    if echo "$CRON_CONTENT" | grep "check_nginx" | grep -qE "^\*/10|^0,10,20,30,40,50"; then
        echo "✅ Fréquence cron : toutes les 10 minutes"
    else
        echo "⚠️  Vérifiez que la fréquence est bien */10 * * * *"
    fi
else
    echo "❌ Aucune ligne cron trouvée pour check_nginx. Ajoutez : */10 * * * * /usr/local/bin/check_nginx.sh"
    ERRORS=$((ERRORS+1))
fi

echo ""
if [ $ERRORS -eq 0 ]; then
    echo "🎉 Parfait ! Toutes les vérifications sont passées. (6/6 pts)"
    exit 0
else
    echo "⚠️  $ERRORS vérification(s) échouée(s). Corrigez et relancez Check."
    exit 1
fi
