# P2.2 — Nginx en reverse proxy

**Objectif :** Configurer Nginx pour rediriger le trafic vers l'application interne de MediConnect.

> 💡 Une application interne tourne déjà sur le port **3000** de ce serveur. Vous pouvez le vérifier : `curl http://localhost:3000`

---

## 📝 Questions

**1.** Créez le fichier `/etc/nginx/sites-available/mediconnect` avec le contenu suivant (à compléter) :

```nginx
server {
    listen 80;
    server_name app.mediconnect.local;

    # En-tête de sécurité contre le clickjacking
    add_header X-Frame-Options "SAMEORIGIN";

    # En-tête contre le MIME sniffing
    add_header X-Content-Type-Options "nosniff";

    location / {
        proxy_pass       http://127.0.0.1:3000;
        proxy_set_header Host       $host;
        proxy_set_header X-Real-IP  $remote_addr;
    }
}
```

Vous pouvez utiliser `nano` ou `cat` pour créer ce fichier :
```bash
nano /etc/nginx/sites-available/mediconnect
```

**2.** Activez ce site (créez le lien symbolique) :
```bash
ln -s /etc/nginx/sites-available/mediconnect /etc/nginx/sites-enabled/mediconnect
```

**3.** Testez la configuration :
```bash
nginx -t
```

**4.** Si le test est valide, rechargez Nginx :
```bash
systemctl reload nginx
```

**5.** Testez que le reverse proxy fonctionne :
```bash
curl -H "Host: app.mediconnect.local" http://localhost/
```

---

> ✅ Cliquez sur **"Check"** quand vous avez terminé.
