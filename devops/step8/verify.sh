#!/bin/bash
# Vérification P4.2 — Docker Compose

ERRORS=0
COMPOSE_DIR="/home/candidat/monapp"

# 1. docker-compose.yml existe
if [ ! -f "$COMPOSE_DIR/docker-compose.yml" ]; then
    echo "❌ Fichier $COMPOSE_DIR/docker-compose.yml introuvable"
    ERRORS=$((ERRORS+1))
else
    echo "✅ docker-compose.yml présent"
fi

# 2. .env existe avec les bonnes variables
if [ ! -f "$COMPOSE_DIR/.env" ]; then
    echo "❌ Fichier .env manquant dans $COMPOSE_DIR/"
    ERRORS=$((ERRORS+1))
else
    echo "✅ Fichier .env présent"
    grep -q "POSTGRES_DB"       "$COMPOSE_DIR/.env" && echo "✅ POSTGRES_DB défini"       || { echo "❌ POSTGRES_DB manquant dans .env"; ERRORS=$((ERRORS+1)); }
    grep -q "POSTGRES_USER"     "$COMPOSE_DIR/.env" && echo "✅ POSTGRES_USER défini"     || { echo "❌ POSTGRES_USER manquant dans .env"; ERRORS=$((ERRORS+1)); }
    grep -q "POSTGRES_PASSWORD" "$COMPOSE_DIR/.env" && echo "✅ POSTGRES_PASSWORD défini" || { echo "❌ POSTGRES_PASSWORD manquant dans .env"; ERRORS=$((ERRORS+1)); }
fi

# 3. docker-compose.yml contient les éléments clés
if [ -f "$COMPOSE_DIR/docker-compose.yml" ]; then
    DC="$COMPOSE_DIR/docker-compose.yml"
    grep -q "webapp"    "$DC" && echo "✅ Service 'webapp' défini"  || { echo "❌ Service 'webapp' manquant"; ERRORS=$((ERRORS+1)); }
    grep -q "db"        "$DC" && echo "✅ Service 'db' défini"      || { echo "❌ Service 'db' manquant"; ERRORS=$((ERRORS+1)); }
    grep -q "postgres"  "$DC" && echo "✅ Image PostgreSQL référencée" || { echo "❌ Image postgres manquante"; ERRORS=$((ERRORS+1)); }
    grep -q "depends_on" "$DC" && echo "✅ depends_on présent"       || { echo "⚠️  depends_on absent (recommandé)"; }
    grep -q "pgdata"    "$DC" && echo "✅ Volume nommé 'pgdata' défini" || { echo "❌ Volume pgdata manquant"; ERRORS=$((ERRORS+1)); }
    grep -q "env_file"  "$DC" && echo "✅ env_file référencé"        || { echo "⚠️  env_file absent (recommandé pour db)"; }
fi

# 4. Services en cours d'exécution
cd "$COMPOSE_DIR" 2>/dev/null
RUNNING=$(docker compose ps --status running --format '{{.Name}}' 2>/dev/null | wc -l)
if [ "$RUNNING" -ge 2 ]; then
    echo "✅ $RUNNING services en cours d'exécution"
    docker compose ps 2>/dev/null | grep -v "^NAME"
else
    echo "❌ Moins de 2 services en cours. Utilisez : cd $COMPOSE_DIR && docker compose up -d"
    echo "   Services actifs : $RUNNING"
    docker compose ps 2>/dev/null
    ERRORS=$((ERRORS+1))
fi

# 5. webapp répond sur le port 80
sleep 3
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:80 2>/dev/null)
if [ "$HTTP_CODE" = "200" ]; then
    echo "✅ Application répond sur http://localhost:80"
    echo "   → $(curl -s http://localhost:80 2>/dev/null)"
else
    echo "❌ http://localhost:80 ne répond pas (code: $HTTP_CODE)"
    echo "   Vérifiez : docker compose logs webapp"
    ERRORS=$((ERRORS+1))
fi

echo ""
if [ $ERRORS -eq 0 ]; then
    echo "🎉 Stack Docker Compose fonctionnelle ! (6/6 pts)"
    exit 0
else
    echo "⚠️  $ERRORS vérification(s) échouée(s). Corrigez et relancez Check."
    exit 1
fi
