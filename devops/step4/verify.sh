#!/bin/bash
# Vérification P2.1 — ufw

ERRORS=0

# 1. ufw installé
if ! command -v ufw &>/dev/null; then
    echo "❌ ufw n'est pas installé"
    ERRORS=$((ERRORS+1))
    exit 1
fi

# 2. ufw actif
UFW_STATUS=$(ufw status 2>/dev/null | head -1)
if echo "$UFW_STATUS" | grep -q "active"; then
    echo "✅ ufw est actif"
else
    echo "❌ ufw n'est pas actif. Utilisez : ufw --force enable"
    ERRORS=$((ERRORS+1))
fi

# 3. Politique par défaut : deny incoming
DEFAULT_IN=$(ufw status verbose 2>/dev/null | grep "Default:" | grep -o "deny (incoming)\|deny incoming" | head -1)
if ufw status verbose 2>/dev/null | grep -q "deny (incoming)"; then
    echo "✅ Politique par défaut : deny incoming"
else
    echo "❌ La politique incoming n'est pas 'deny'. Utilisez : ufw default deny incoming"
    ERRORS=$((ERRORS+1))
fi

# 4. Politique par défaut : allow outgoing
if ufw status verbose 2>/dev/null | grep -q "allow (outgoing)"; then
    echo "✅ Politique par défaut : allow outgoing"
else
    echo "❌ La politique outgoing n'est pas 'allow'. Utilisez : ufw default allow outgoing"
    ERRORS=$((ERRORS+1))
fi

# 5. Port 22 (SSH) autorisé
if ufw status 2>/dev/null | grep -qE "^22/tcp.*ALLOW|^22.*ALLOW"; then
    echo "✅ Port 22 (SSH) autorisé"
else
    echo "❌ Port 22 non autorisé. Utilisez : ufw allow 22/tcp"
    ERRORS=$((ERRORS+1))
fi

# 6. Port 80 (HTTP) autorisé
if ufw status 2>/dev/null | grep -qE "^80/tcp.*ALLOW|^80.*ALLOW"; then
    echo "✅ Port 80 (HTTP) autorisé"
else
    echo "❌ Port 80 non autorisé. Utilisez : ufw allow 80/tcp"
    ERRORS=$((ERRORS+1))
fi

echo ""
echo "--- Règles actives ---"
ufw status verbose 2>/dev/null | grep -E "ALLOW|DENY|LIMIT" | head -10

echo ""
if [ $ERRORS -eq 0 ]; then
    echo "🎉 Parfait ! Toutes les règles ufw sont correctes. (4/4 pts)"
    exit 0
else
    echo "⚠️  $ERRORS vérification(s) échouée(s). Corrigez et relancez Check."
    exit 1
fi
