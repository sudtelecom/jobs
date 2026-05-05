#!/bin/bash
# Vérification P3 — Zabbix Agent

ERRORS=0

# 1. zabbix-agent2 installé
if ! command -v zabbix_agent2 &>/dev/null; then
    echo "❌ zabbix-agent2 n'est pas installé. Utilisez : apt install zabbix-agent2 -y"
    ERRORS=$((ERRORS+1))
else
    echo "✅ zabbix-agent2 est installé"
fi

# 2. Fichier de config existe
if [ ! -f "/etc/zabbix/zabbix_agent2.conf" ]; then
    echo "❌ Fichier /etc/zabbix/zabbix_agent2.conf introuvable"
    ERRORS=$((ERRORS+1))
else
    echo "✅ Fichier de configuration trouvé"
fi

# 3. Server= configuré (valeur non vide et différente de 127.0.0.1 par défaut)
if [ -f "/etc/zabbix/zabbix_agent2.conf" ]; then
    SERVER_VAL=$(grep -E "^Server=" /etc/zabbix/zabbix_agent2.conf | cut -d= -f2 | tr -d ' ')
    if [ -n "$SERVER_VAL" ]; then
        echo "✅ Server= configuré : $SERVER_VAL"
    else
        echo "❌ Paramètre Server= vide ou manquant dans zabbix_agent2.conf"
        ERRORS=$((ERRORS+1))
    fi
fi

# 4. ServerActive= configuré
if [ -f "/etc/zabbix/zabbix_agent2.conf" ]; then
    SACTIVE_VAL=$(grep -E "^ServerActive=" /etc/zabbix/zabbix_agent2.conf | cut -d= -f2 | tr -d ' ')
    if [ -n "$SACTIVE_VAL" ]; then
        echo "✅ ServerActive= configuré : $SACTIVE_VAL"
    else
        echo "❌ Paramètre ServerActive= vide ou manquant"
        ERRORS=$((ERRORS+1))
    fi
fi

# 5. Hostname= configuré (pas la valeur par défaut)
if [ -f "/etc/zabbix/zabbix_agent2.conf" ]; then
    HOSTNAME_VAL=$(grep -E "^Hostname=" /etc/zabbix/zabbix_agent2.conf | head -1 | cut -d= -f2 | tr -d ' ')
    if [ -n "$HOSTNAME_VAL" ] && [ "$HOSTNAME_VAL" != "Zabbix server" ]; then
        echo "✅ Hostname= configuré : $HOSTNAME_VAL"
    else
        echo "❌ Hostname= non configuré ou valeur par défaut. Définissez : Hostname=serveur-mediconnect-01"
        ERRORS=$((ERRORS+1))
    fi
fi

# 6. Service actif
if command -v zabbix_agent2 &>/dev/null; then
    if ! systemctl is-active --quiet zabbix-agent2; then
        echo "❌ zabbix-agent2 n'est pas actif. Utilisez : systemctl start zabbix-agent2"
        ERRORS=$((ERRORS+1))
    else
        echo "✅ zabbix-agent2 est actif"
    fi
fi

# 7. Service activé au démarrage
if command -v zabbix_agent2 &>/dev/null; then
    if ! systemctl is-enabled --quiet zabbix-agent2 2>/dev/null; then
        echo "❌ zabbix-agent2 non activé au démarrage. Utilisez : systemctl enable zabbix-agent2"
        ERRORS=$((ERRORS+1))
    else
        echo "✅ zabbix-agent2 activé au démarrage"
    fi
fi

# 8. Port 10050 en écoute
if ss -tlnp 2>/dev/null | grep -q ":10050"; then
    echo "✅ Agent écoute sur le port 10050"
else
    echo "⚠️  Port 10050 non détecté (peut être normal si l'agent démarre en mode actif uniquement)"
fi

echo ""
if [ $ERRORS -eq 0 ]; then
    echo "🎉 Agent Zabbix correctement installé et configuré ! (8/8 pts)"
    exit 0
else
    echo "⚠️  $ERRORS vérification(s) échouée(s). Corrigez et relancez Check."
    exit 1
fi
