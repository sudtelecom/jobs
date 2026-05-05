# P1.1 — Gestion des utilisateurs et permissions

**Objectif :** Créer un environnement multi-utilisateurs sécurisé pour l'équipe support de MediConnect.

---

## 📝 Questions

**1.** Créez un groupe nommé **`support`**

**2.** Créez un utilisateur **`alice`** avec :
- un répertoire home (`/home/alice`)
- le shell `/bin/bash`
- appartenant au groupe `support`

**3.** Définissez le mot de passe `Alice2024!` pour alice

**4.** Créez le répertoire **`/srv/mediconnect`** et configurez-le ainsi :
- Propriétaire : `root`, Groupe : `support`
- Permissions : lecture + écriture + exécution pour le propriétaire ET le groupe
- Aucun droit pour les autres utilisateurs

**5.** Vérifiez le résultat avec `ls -ld /srv/mediconnect`

---

## 💡 Aide-mémoire

```bash
# Créer un groupe
groupadd <nom_groupe>

# Créer un utilisateur avec home + groupe + shell
useradd -m -g <groupe> -s /bin/bash <nom_user>

# Définir un mot de passe
echo "<user>:<password>" | chpasswd

# Modifier le groupe d'un répertoire
chown :<groupe> <repertoire>

# Modifier les permissions (rwxrwx--- = 770)
chmod 770 <repertoire>
```

---

> ✅ Cliquez sur **"Check"** quand vous avez terminé.
