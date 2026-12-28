# Dépannage

Premier réflexe : ouvrir **Paramètres → Vérification du système** (bouton *Tout revérifier maintenant*) et lire `log.txt` (dossier de sortie).

## NVENC inutilisable / « limité »
| Message | Cause | Solution |
|---|---|---|
| `Driver does not support the required nvenc API version. Required: 13.1 Found: 13.0` | FFmpeg 9.1 exige l'API NVENC 13.1 → pilote NVIDIA **≥ 610** | Mettre à jour le pilote (menu *Pilotes graphiques…* → nvidia.com/drivers). Testé : pilote 621.14 + RTX A2000 OK. |
| `Unrecognized option 'spatial_aq'` | FFmpeg ≥ 9.0 a supprimé `-spatial_aq` / `-temporal_aq` | Corrigé depuis V8h (formes `-spatial-aq` détectées par sonde). Mettre l'application à jour. |
| `Nothing was written into output file` | échec d'ouverture de l'encodeur (pilote, GPU absent, session NVENC saturée) | Vérifier le pilote, fermer les autres encodages GPU ; sinon décocher l'accélération matérielle (x265 CPU). |
| *UHQ non* dans les capacités | `-tune uhq` non pris en charge (FFmpeg < 9.0 ou GPU/pilote ancien) | Aucun impact : repli automatique sur `-tune hq`. |

## FFmpeg
- **404 au téléchargement de la variante complète** : version < V8c (gyan.dev ne fournit la complète qu'en .7z). Mettre l'application à jour : elle utilise BtbN.
- **VMAF / libplacebo « absent »** : variante *essentials*. Paramètres → *Installer la variante complète*. Sans VMAF, la qualité auto utilise le SSIM.
- **Bloqué à l'extraction du zip (~200 Mo)** : attendre la fin (pas de fenêtre figée) ; si échec, l'ancien ffmpeg est restauré automatiquement.

## Mise à jour de l'application
- **Les anciennes versions ne sont pas supprimées** : fermer l'ancienne version ; le nettoyage (`Remove-OldVersions`) réessaie ~80 s via un script temporaire, ligne `Nettoyage` dans `log.txt`.
- **La mise à jour échoue (SHA-256)** : `version.json` et fichiers GitHub incohérents ou proxy qui modifie le téléchargement. Réessayer plus tard / télécharger manuellement depuis `release/`.
- **Pas de connexion** : le bandeau indique « hors ligne », l'application reste utilisable.

## Conversions
- **Fichier de sortie plus gros que l'original** : alerte dans le journal (source déjà très compressée). Utiliser *Ignorer les sources déjà HEVC/AV1/VP9 à bas débit* ou le mode Débit cible.
- **Couleurs incorrectes (Dolby Vision profil 5)** : source sans couche HDR10 ; trouver une version HDR10/SDR.
- **Dessins animés avec bandes/artefacts** : Contenu → *Animation* + profil Équilibre/Archivage (x265).
- **Fenêtre fermée pendant une conversion** : le fichier partiel `_X265.mkv` est supprimé.
- **Aucun fichier créé, erreur ffmpeg** : lire dans `log.txt` la commande complète juste avant l'erreur et la rejouer dans PowerShell depuis le dossier de l'application.

## Lancement
- **Rien ne s'ouvre** : lancer depuis `Convert-ToHEVC.cmd` pour voir les erreurs PowerShell ; l'exécutable affiche aussi les erreurs de chargement. Windows PowerShell 5.1 est requis (inclus dans Windows 10/11).
- **SmartScreen / antivirus** : l'exécutable n'est pas signé ; l'autoriser ou utiliser la variante `.ps1` + `.cmd`.
