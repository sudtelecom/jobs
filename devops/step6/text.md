# P3 — Zabbix Agent

**Objectif :** Installer et configurer l'agent Zabbix sur ce serveur pour qu'il puisse être supervisé.

> 💡 Le paquet `zabbix-agent2` est déjà disponible sur ce système. Vous n'avez pas besoin de télécharger le dépôt.

---

## 📝 Questions

**1.** Installez Zabbix Agent 2 :
```bash
apt install zabbix-agent2 -y
```

**2.** Éditez le fichier de configuration `/etc/zabbix/zabbix_agent2.conf` et modifiez les paramètres suivants :

```bash
nano /etc/zabbix/zabbix_agent2.conf
```

Trouvez et modifiez ces 3 lignes (elles existent déjà dans le fichier, cherchez-les) :

```ini
# Adresse du serveur Zabbix (utilisez l'IP fictive ci-dessous)
Server=192.168.20.10

# Adresse pour le mode actif
ServerActive=192.168.20.10

# Nom de cet hôte dans Zabbix
Hostname=serveur-mediconnect-01
```

**3.** Démarrez et activez zabbix-agent2 :
```bash
systemctl enable --now zabbix-agent2
```

**4.** Vérifiez que l'agent est actif et qu'il écoute sur le port **10050** :
```bash
systemctl status zabbix-agent2
ss -tlnp | grep 10050
```

**5.** Testez que l'agent répond localement :
```bash
zabbix_agent2 -t system.hostname
```

---

## 💡 Rappel des concepts

| Concept | Rôle |
|---------|------|
| **Server=** | IP du Zabbix Server qui interroge l'agent (mode passif) |
| **ServerActive=** | IP du Zabbix Server auquel l'agent envoie des données (mode actif) |
| **Hostname=** | Nom de cet hôte tel qu'il apparaîtra dans l'interface Zabbix |

---

> ✅ Cliquez sur **"Check"** quand vous avez terminé.
