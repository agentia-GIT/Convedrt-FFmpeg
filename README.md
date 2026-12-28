# Convert-ToHEVC (V8j)

Convertisseur video vers **H.265 (HEVC) / MKV** avec interface Windows (PowerShell / WinForms), base sur **FFmpeg**.
Qualite visee : **exceptionnelle et automatique** (analyse de chaque video, recherche du reglage qui atteint un score VMAF cible), poids minimal, audio et sous-titres tries selon des regles francaises.

- Application : `release/Convert-ToHEVC_V8j.exe` (autonome) ou `powershell/Convert-ToHEVC_V8j.ps1` (meme code, lanceur `Convert-ToHEVC.cmd`)
- Depot : https://github.com/agentia-GIT/Convedrt-FFmpeg (branche `main`)
- Documentation complete : dossier [`docs/`](docs/) ; historique : [`CHANGELOG.md`](CHANGELOG.md)

## Demarrage rapide
1. Placer `Convert-ToHEVC_V8j.exe` dans un dossier (ex. `C:\AppsMich\Convert_Ffmpeg_Mich\`).
2. Le lancer : si `ffmpeg.exe` / `ffprobe.exe` sont absents, l'application propose de les telecharger (variante **complete BtbN**, ~200 Mo, avec VMAF et libplacebo).
3. Glisser les videos, choisir le dossier de sortie, cliquer sur *Convertir*. Les fichiers produits se terminent par `_X265.mkv`.
4. Engrenage (en-tete) -> Parametres : mises a jour de l'application et de FFmpeg, rapport de verification du systeme, liens des pilotes graphiques.

## Fonctions principales (V8j)
- **Encodeurs** : NVIDIA NVENC (UHQ + filtre temporel si disponibles), Intel Quick Sync, x265 CPU ; detection automatique avec repli.
- **Qualite automatique** : profils *Rapide / Equilibre / Archivage*, modes *Automatique* (CRF/CQ cherche pour atteindre VMAF 93 / 95 / 96,5, ou SSIM sans libvmaf), *Fixe*, *Debit cible par codec*. Plafond de poids = debit de la source (hors upscaling).
- **Traitements automatiques** (chacun Auto / Oui / Non) : desentrelacement bwdif, telecine inverse, recadrage des bandes noires, deblock / hqdn3d / deband selon le debit par pixel, niveaux delaves, 10 bits (Main10), matrice BT.601 -> BT.709, libplacebo (option).
- **Options de contenu** : Auto / Animation / Grain (reglage x265 `-tune`).
- **Detection Dolby Vision** : profil lu dans le fichier, avertissement si la source n'a pas de couche HDR10 (profil 5).
- **Audio / sous-titres** : voir [docs/01-GUIDE-UTILISATEUR.md](docs/01-GUIDE-UTILISATEUR.md) (regles FR, conversion AC3/AAC des pistes sans perte, chapitres conserves).
- **Upscaling 1080p** optionnel (comportement V7 conserve : qualite constante, sans plafond), **2 passes** optionnelles, **HDR10** conserve.
- **Mises a jour** : application (version.json + SHA-256, suppression des anciennes versions chez l'utilisateur), FFmpeg (stable ou build complete BtbN), logo ; verification complete du systeme au demarrage en tache de fond.

## Arborescence du depot
| Chemin | Contenu |
|---|---|
| `release/` | version courante compilee (`.exe`) + `logo.jpg` (lu par l'application, ne pas renommer) |
| `powershell/` | source courante (`.ps1`) + lanceur `.cmd` |
| `version.json` | derniere version publiee (lue par la fenetre Parametres) : version, chemins, SHA-256, notes |
| `docs/` | guide utilisateur, architecture, publication, depannage, veille FFmpeg |
| `prompts/` | instructions du Project et prompt de reprise du projet |
| `tools/build-exe/` | sources du lanceur `.exe` (C) et script de build |
| `archive/` | versions precedentes V7 a V8i (`.ps1` et `.exe`) |
| `CHANGELOG.md` | historique des versions |

> `release/` et `powershell/` gardent ces noms : les versions installees chez les utilisateurs y telechargent la mise a jour et le logo.

## Prerequis
- Windows 10/11, Windows PowerShell 5.1 (inclus). `ffmpeg.exe` et `ffprobe.exe` dans le dossier de l'application ou le PATH (non inclus dans le depot : trop volumineux, telecharges par l'application).
- Acceleration NVIDIA : pilote recent (la serie FFmpeg 9.1 exige l'API NVENC 13.1, pilote 610 ou plus). Voir [docs/04-DEPANNAGE.md](docs/04-DEPANNAGE.md).

## Contribuer / publier une version
Voir [docs/03-PUBLICATION.md](docs/03-PUBLICATION.md) : regle de publication (ps1 + exe, version.json avec SHA-256, GitHub, copie locale).
