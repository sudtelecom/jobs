# P1.3 — Lecture des logs et sécurité SSH

**Objectif :** Analyser les journaux système et protéger le serveur contre les attaques par force brute.

---

## 📝 Questions

**1.** Affichez les **20 dernières lignes** du journal du service Nginx :
```bash
journalctl -u nginx -n 20
```

**2.** Comptez le nombre de lignes contenant le mot **`Failed`** dans `/var/log/auth.log` :
```bash
grep "Failed" /var/log/auth.log | wc -l
```
*(Des tentatives de connexion ont été simulées dans ce fichier)*

**3.** Enregistrez ce nombre dans un fichier :
```bash
grep "Failed" /var/log/auth.log | wc -l > /tmp/failed_count.txt
cat /tmp/failed_count.txt
```

**4.** Installez **fail2ban** s'il ne l'est pas déjà et démarrez-le :
```bash
apt install fail2ban -y
systemctl enable --now fail2ban
```

**5.** Vérifiez que fail2ban est actif et listez les jails (prisons) en cours :
```bash
systemctl status fail2ban
fail2ban-client status
```

---

## 💡 À savoir

`fail2ban` surveille les logs système et bannit automatiquement les IP qui échouent trop souvent à se connecter. La jail `sshd` est activée par défaut et protège le port SSH.

---

> ✅ Cliquez sur **"Check"** quand vous avez terminé.
