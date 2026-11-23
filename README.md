# LoraEncoders
  
Online tool to encode and decode frames for Watteco sensors.  
  
Available online [here](https://lora.watteco.fr/Lora/).  
  
[→ Learn more about Watteco](https://www.watteco.fr)  
  
To quickly start devellopping, see [the dev readme](./dev-setup/DEV-README.md).

## Déploiement en production

Créer un fichier local `deploy.config.ps1` à côté du script. Ce fichier est ignoré par Git.

```powershell
$DeployPath = '\\srv-appw\SupportHttps\Lora'
```

Depuis le dépôt local, lancer `powershell -NoProfile -ExecutionPolicy Bypass -File .\deployToProd.ps1`. Le script vérifie que le dépôt de production est propre et demande confirmation avant d'exécuter `git pull --ff-only` sur sa branche actuelle. Seul le dépôt Lora est déployé.
