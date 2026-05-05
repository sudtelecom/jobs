# P2.1 — Pare-feu avec ufw

**Objectif :** Sécuriser le serveur en n'autorisant que les services nécessaires.

---

## 📝 Questions

Configurez le pare-feu **ufw** en appliquant les règles suivantes **dans cet ordre** :

**1.** Refuser toutes les connexions entrantes par défaut :
```bash
ufw default deny incoming
```

**2.** Autoriser toutes les connexions sortantes :
```bash
ufw default allow outgoing
```

**3.** Autoriser le SSH (port 22) :
```bash
ufw allow 22/tcp
```

**4.** Autoriser le HTTP (port 80) :
```bash
ufw allow 80/tcp
```

**5.** Activer ufw :
```bash
ufw --force enable
```

**6.** Vérifiez les règles actives :
```bash
ufw status verbose
```

---

## 💡 À retenir

- `ufw status` affiche les règles uniquement si ufw est activé
- Il faut toujours autoriser SSH **avant** d'activer ufw pour ne pas se couper l'accès
- `--force` permet d'activer sans confirmation interactive

---

> ✅ Cliquez sur **"Check"** quand vous avez terminé.
