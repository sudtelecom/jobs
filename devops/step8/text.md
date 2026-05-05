# P4.2 — Docker Compose

**Objectif :** Orchestrer plusieurs services avec Docker Compose.

---

## 📝 Questions

Toujours dans `/home/candidat/monapp`, créez les fichiers suivants :

**1.** Créez le fichier `.env` :
```bash
cat > /home/candidat/monapp/.env << 'EOF'
POSTGRES_DB=mediconnect
POSTGRES_USER=admin
POSTGRES_PASSWORD=motdepasse
EOF
```

**2.** Arrêtez le conteneur `webapp` lancé à l'étape précédente :
```bash
docker stop webapp && docker rm webapp
```

**3.** Créez le fichier `docker-compose.yml` :
```bash
nano /home/candidat/monapp/docker-compose.yml
```

```yaml
version: '3.9'

services:
  webapp:
    image: monapp:1.0
    ports:
      - "80:5000"
    environment:
      - DATABASE_URL=postgresql://admin:motdepasse@db:5432/mediconnect
    depends_on:
      - db

  db:
    image: postgres:15-alpine
    volumes:
      - pgdata:/var/lib/postgresql/data
    env_file:
      - .env

volumes:
  pgdata:
```

**4.** Lancez la stack :
```bash
cd /home/candidat/monapp
docker compose up -d
```

**5.** Vérifiez que les 2 services sont en cours d'exécution :
```bash
docker compose ps
```

**6.** Testez que l'application répond sur le port 80 :
```bash
curl http://localhost:80
```

---

## 💡 Rappel des concepts Docker Compose

| Directive | Rôle |
|-----------|------|
| `ports` | Expose un port du conteneur sur la machine hôte |
| `depends_on` | Définit l'ordre de démarrage des services |
| `env_file` | Charge des variables depuis un fichier `.env` |
| `volumes` | Persist les données entre les redémarrages |

---

> ✅ Cliquez sur **"Check"** quand vous avez terminé.
