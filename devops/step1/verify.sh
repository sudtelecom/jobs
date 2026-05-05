#!/bin/bash
# Vérification P1.1 — Utilisateurs et permissions

ERRORS=0

# 1. Groupe 'support' existe
if ! getent group support > /dev/null 2>&1; then
    echo "❌ Le groupe 'support' n'existe pas. Utilisez : groupadd support"
    ERRORS=$((ERRORS+1))
else
    echo "✅ Groupe 'support' créé"
fi

# 2. Utilisateur 'alice' existe
if ! id alice > /dev/null 2>&1; then
    echo "❌ L'utilisateur 'alice' n'existe pas. Utilisez : useradd -m -g support -s /bin/bash alice"
    ERRORS=$((ERRORS+1))
else
    echo "✅ Utilisateur 'alice' existe"
fi

# 3. alice appartient au groupe 'support'
if id alice > /dev/null 2>&1; then
    if ! id -Gn alice | grep -qw support; then
        echo "❌ alice n'appartient pas au groupe 'support'"
        ERRORS=$((ERRORS+1))
    else
        echo "✅ alice appartient au groupe 'support'"
    fi
fi

# 4. alice a un répertoire home
if [ ! -d "/home/alice" ]; then
    echo "❌ Le répertoire /home/alice n'existe pas (option -m manquante dans useradd ?)"
    ERRORS=$((ERRORS+1))
else
    echo "✅ Répertoire home /home/alice existe"
fi

# 5. Le répertoire /srv/mediconnect existe
if [ ! -d "/srv/mediconnect" ]; then
    echo "❌ Le répertoire /srv/mediconnect n'existe pas. Utilisez : mkdir -p /srv/mediconnect"
    ERRORS=$((ERRORS+1))
else
    echo "✅ Répertoire /srv/mediconnect existe"
fi

# 6. Groupe du répertoire = 'support'
if [ -d "/srv/mediconnect" ]; then
    DIR_GROUP=$(stat -c '%G' /srv/mediconnect)
    if [ "$DIR_GROUP" != "support" ]; then
        echo "❌ Le groupe du répertoire est '$DIR_GROUP', attendu 'support'. Utilisez : chown :support /srv/mediconnect"
        ERRORS=$((ERRORS+1))
    else
        echo "✅ Groupe du répertoire = 'support'"
    fi
fi

# 7. Permissions du répertoire = 770
if [ -d "/srv/mediconnect" ]; then
    DIR_PERMS=$(stat -c '%a' /srv/mediconnect)
    if [ "$DIR_PERMS" != "770" ]; then
        echo "❌ Permissions actuelles : $DIR_PERMS. Attendu : 770. Utilisez : chmod 770 /srv/mediconnect"
        ERRORS=$((ERRORS+1))
    else
        echo "✅ Permissions = 770 (rwxrwx---)"
    fi
fi

echo ""
if [ $ERRORS -eq 0 ]; then
    echo "🎉 Parfait ! Toutes les vérifications sont passées. (6/6 pts)"
    exit 0
else
    echo "⚠️  $ERRORS vérification(s) échouée(s). Corrigez les erreurs ci-dessus et relancez Check."
    exit 1
fi
