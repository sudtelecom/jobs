# P1.2 — Script Bash et automatisation avec cron

**Objectif :** Créer un script de surveillance de Nginx et l'automatiser.

---

## 📝 Questions

**1.** Nginx est déjà installé. Vérifiez qu'il est actif et activez son démarrage automatique :
```bash
systemctl start nginx
systemctl enable nginx
```

**2.** Créez le script `/usr/local/bin/check_nginx.sh` qui :
- vérifie si Nginx est en cours d'exécution avec `systemctl is-active`
- écrit `[OK] Nginx est actif` si c'est le cas, `[ALERTE] Nginx est arrete` sinon
- préfixe chaque ligne avec la date et l'heure
- écrit le résultat dans `/var/log/check_nginx.log`

**3.** Rendez le script exécutable avec `chmod +x`

**4.** Testez le script manuellement une fois : `bash /usr/local/bin/check_nginx.sh`

**5.** Ajoutez le script à la crontab root pour qu'il s'exécute **toutes les 10 minutes** :
```bash
crontab -e
# Puis ajoutez la ligne appropriée
```

---

## 💡 Structure d'une ligne cron

```
*  *  *  *  *   commande
│  │  │  │  └── jour de la semaine (0-7)
│  │  │  └───── mois (1-12)
│  │  └──────── jour du mois (1-31)
│  └─────────── heure (0-23)
└────────────── minute (0-59)

# Toutes les 10 minutes :
*/10 * * * * /usr/local/bin/check_nginx.sh
```

---

> ✅ Cliquez sur **"Check"** quand vous avez terminé.
