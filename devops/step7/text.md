# P4.1 — Docker et Dockerfile

**Objectif :** Créer et lancer votre première image Docker pour l'application MediConnect.

---

## 📝 Questions

**1.** Créez le répertoire de travail et le fichier d'application :

```bash
mkdir -p /home/candidat/monapp
cd /home/candidat/monapp
```

Créez le fichier `app.py` :
```bash
cat > app.py << 'EOF'
from flask import Flask
app = Flask(__name__)

@app.route('/')
def hello():
    return 'Bonjour MediConnect !'

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000)
EOF
```

**2.** Créez le fichier `requirements.txt` :
```bash
echo "flask" > requirements.txt
```

**3.** Créez le `Dockerfile` (complétez les `____`) :

```dockerfile
FROM python:3.11-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
EXPOSE 5000
CMD ["python", "app.py"]
```

```bash
nano Dockerfile
# Saisissez le contenu ci-dessus
```

**4.** Construisez l'image avec le tag `monapp:1.0` :
```bash
docker build -t monapp:1.0 .
```

**5.** Lancez un conteneur nommé `webapp` en arrière-plan, en exposant le port 5000 sur le port **8888** :
```bash
docker run -d -p 8888:5000 --name webapp monapp:1.0
```

**6.** Vérifiez que le conteneur tourne et qu'il répond :
```bash
docker ps
curl http://localhost:8888
```

---

> ✅ Cliquez sur **"Check"** quand vous avez terminé.
