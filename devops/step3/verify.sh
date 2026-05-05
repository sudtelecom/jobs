#!/bin/bash
# Vérification P1.3 — Logs et fail2ban

ERRORS=0

# 1. auth.log contient des lignes Failed
FAILED_COUNT=$(grep -c "Failed" /var/log/auth.log 2>/dev/null || echo 0)
if [ "$FAILED_COUNT" -gt 0 ]; then
    echo "✅ /var/log/auth.log contient $FAILED_COUNT tentatives échouées"
else
    echo "❌ Aucune ligne 'Failed' trouvée dans /var/log/auth.log"
    ERRORS=$((ERRORS+1))
fi

# 2. Fichier /tmp/failed_count.txt créé avec une valeur cohérente
if [ ! -f "/tmp/failed_count.txt" ]; then
    echo "❌ Le fichier /tmp/failed_count.txt n'existe pas"
    echo "   Utilisez : grep 'Failed' /var/log/auth.log | wc -l > /tmp/failed_count.txt"
    ERRORS=$((ERRORS+1))
else
    SAVED_COUNT=$(cat /tmp/failed_count.txt | tr -d '[:space:]')
    REAL_COUNT=$(grep -c "Failed" /var/log/auth.log 2>/dev/null || echo 0)
    if [ "$SAVED_COUNT" -eq "$REAL_COUNT" ] 2>/dev/null; then
        echo "✅ /tmp/failed_count.txt correct ($SAVED_COUNT tentatives)"
    else
        echo "⚠️  /tmp/failed_count.txt contient '$SAVED_COUNT' mais auth.log en a $REAL_COUNT"
        echo "   Relancez : grep 'Failed' /var/log/auth.log | wc -l > /tmp/failed_count.txt"
    fi
fi

# 3. fail2ban installé
if ! command -v fail2ban-client &>/dev/null; then
    echo "❌ fail2ban n'est pas installé. Utilisez : apt install fail2ban -y"
    ERRORS=$((ERRORS+1))
else
    echo "✅ fail2ban est installé"
fi

# 4. fail2ban actif
if command -v fail2ban-client &>/dev/null; then
    if ! systemctl is-active --quiet fail2ban; then
        echo "❌ fail2ban n'est pas actif. Utilisez : systemctl start fail2ban"
        ERRORS=$((ERRORS+1))
    else
        echo "✅ fail2ban est actif"
    fi
fi

# 5. fail2ban activé au démarrage
if command -v fail2ban-client &>/dev/null; then
    if ! systemctl is-enabled --quiet fail2ban 2>/dev/null; then
        echo "❌ fail2ban n'est pas activé au démarrage. Utilisez : systemctl enable fail2ban"
        ERRORS=$((ERRORS+1))
    else
        echo "✅ fail2ban activé au démarrage"
    fi
fi

# 6. Au moins une jail active
if systemctl is-active --quiet fail2ban 2>/dev/null; then
    JAILS=$(fail2ban-client status 2>/dev/null | grep "Jail list" | cut -d: -f2 | tr -d ' ')
    if [ -n "$JAILS" ]; then
        echo "✅ Jails actives : $JAILS"
    else
        echo "⚠️  Aucune jail active (normal si fail2ban vient d'être installé)"
    fi
fi

echo ""
if [ $ERRORS -eq 0 ]; then
    echo "🎉 Parfait ! Toutes les vérifications sont passées. (6/6 pts)"
    exit 0
else
    echo "⚠️  $ERRORS vérification(s) échouée(s). Corrigez et relancez Check."
    exit 1
fi
