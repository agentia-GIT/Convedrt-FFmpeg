# Guide utilisateur — Convert-ToHEVC V8j

## 1. Installation
1. Copier `Convert-ToHEVC_V8j.exe` dans un dossier de travail (ex. `C:\AppsMich\Convert_Ffmpeg_Mich\`). Le `.exe` est autonome : il embarque le script PowerShell, l'écrit dans `%TEMP%`, le lance sans console puis le supprime. La variable `HEVC_APPDIR` désigne le dossier du `.exe`.
2. Au premier lancement, si `ffmpeg.exe` / `ffprobe.exe` sont absents, l'application propose de les télécharger dans son dossier (build complète BtbN, ~200 Mo, SHA-256 vérifié).
3. Fichiers créés : `logo.jpg` à côté du `.exe` (téléchargé s'il manque), `settings.json` dans `%LOCALAPPDATA%\Convert-ToHEVC\` (réglages), `log.txt` dans le **dossier de sortie** (journal, ajout en fin de fichier).

Variante script : `powershell\Convert-ToHEVC_V8j.ps1` via `Convert-ToHEVC.cmd` (Windows PowerShell 5.1, mode STA).

## 2. Utilisation
1. Ajouter des vidéos (glisser-déposer ou bouton). Tout format lisible par FFmpeg (MKV, MP4, AVI, MPEG, TS, VOB…).
2. Choisir le **dossier de sortie**, le **profil** (Rapide / Équilibre / Archivage) et le **mode** de qualité.
3. **Optimisation grand écran** (cochée d'office) : qualité maximale pour un écran de 75 pouces, sans changer la résolution (voir §3 bis). Cocher au besoin : *Upscaling 1080p HD*, *Encodage 2 passes*, *Accélération NVIDIA / Intel*, *Comparaison des couleurs avant compression*.
4. *Convertir*. Chaque fichier devient `<nom>_X265.mkv`. Les originaux ne sont pas modifiés.
5. Le journal (`log.txt`, dans le dossier de sortie) détaille pour chaque vidéo : analyse, filtres, pistes, commande ffmpeg, progression, score VMAF final, taille avant/après.

## 3. Profils et modes de qualité
| Profil | x265 (CPU) | NVENC | Cible VMAF / SSIM | Usage |
|---|---|---|---|---|
| Rapide | preset medium | p5, tune hq | 93 / 0,980 | gros volumes |
| Équilibre (défaut) | preset slow | p7, tune uhq si disponible | 95 / 0,987 | recommandé |
| Archivage | preset slower, CPU imposé | — | 96,5 / 0,992 | qualité maximale, très long |

| Mode | Fonctionnement |
|---|---|
| Automatique | recherche (≤ 6 essais, interpolation) du CRF/CQ qui atteint le score cible sur 3 extraits ; SSIM si `libvmaf` est absent |
| Fixe | CRF/CQ du profil (CRF 22/20/18, CQ 24/22/19) |
| Débit cible | débit de la source divisé par un rapport propre au codec (MPEG-2 /3,2 ; MPEG-4 /2,6 ; H.264 /1,8…) |

Le poids est plafonné au débit de la source (jusqu'à ×1,25 avec l'Optimisation grand écran) sauf en upscaling. Le **10 bits** (HEVC Main10) est utilisé dès que l'encodeur le permet. **HDR10 → x265 CPU, CRF fixe**, métadonnées conservées.

## 3 bis. Optimisation grand écran (75 pouces)
Case cochée par défaut, au-dessus de *Upscaling*. Elle n'agrandit pas l'image : elle ajuste les réglages pour conserver détails, textures et dégradés visibles sur grand écran.
| Profil | Cible VMAF (SSIM) | CRF x265 / CQ NVENC (mode Fixe) | x265 |
|---|---|---|---|
| Rapide | 94,5 (0,985) | 20 / 22 | slow |
| Équilibre | 96 (0,990) | 18 / 20 | slow |
| Archivage | 97,5 (0,994) | 16 / 17 | slower |
Autres réglages : x265 `psy-rd 2.0`, `psy-rdoq 1.5`, `deblock -1,-1`, `limit-sao`, `rc-lookahead 60` ; NVENC `-tune uhq` + `aq-strength 10` ; deblock fort et débruitage plus doux ; mode Débit cible ×1,18.
Compromis : le fichier est un peu plus gros qu'avant (au plus 25 % au-dessus du débit de la source). Décocher la case pour retrouver les réglages de la V8j.

## 4. Traitements automatiques (fenêtre « Options qualité / analyse… »)
Chaque option est **Auto / Oui / Non**. En Auto, la décision vient de l'analyse de la vidéo.
- Désentrelacement (bwdif), télécine inverse 3:2 (fieldmatch + decimate), recadrage des bandes noires (≥ 16 px et 3 %).
- Anti-pixelisation (deblock), réduction du bruit (hqdn3d), anti-banding (deband) : intensité selon le débit par pixel normalisé par codec.
- Niveaux délavés (étirement 16–235 uniquement si noirs relevés ET blancs ternes mesurés).
- Encodage 10 bits ; matrice BT.601 → BT.709 en SD → HD ; libplacebo (option, GPU Vulkan requis, désactivé par défaut).
- Ignorer les sources déjà HEVC/AV1/VP9 à bas débit (< 0,10 bit/pixel) ; audio sans perte → AC3/AAC ; chapitres conservés ; score final.
- **Contenu** : Auto / Animation / Grain → `-tune` x265 (processeur uniquement). À régler sur *Animation* pour les dessins animés.
- Le bouton *Analyser la file* affiche le rapport par vidéo (codec, débit, bits/pixel, entrelacement, bandes noires, niveaux, HDR, Dolby Vision).

## 5. Audio et sous-titres
- **Piste française présente** : on garde les pistes FR ; sous-titres : FR **forcés** uniquement.
- **Pas de piste FR** : on garde la piste par défaut ; sous-titres FR **complets** (de préférence) ou forcés.
- Pistes sans perte (PCM, TrueHD/MLP, FLAC, ALAC, WavPack, TTA, DTS-HD MA) converties en **AC3 640 kb/s 5.1** (ou 448k), ou AAC 256k/128k ; > 6 canaux → 5.1 ; 48 kHz. Les autres pistes sont copiées sans ré-encodage.
- Première piste audio = défaut ; sous-titre défaut (ou défaut + forcé) ; métadonnées supprimées, chapitres conservés.

## 6. Dolby Vision
Le profil Dolby Vision est détecté. Profils 7/8 : la base HDR10 est conservée, la couche Dolby Vision est perdue. Profil 5 (sans couche HDR10) : avertissement, les couleurs risquent d'être incorrectes ; préférer une source HDR10.

## 7. Paramètres (engrenage)
- **Application** : vérifier / installer la dernière version (SHA-256 vérifié), suppression des versions antérieures dans le dossier.
- **FFmpeg** : version installée, variante complète BtbN (recommandée : VMAF, libplacebo), vérifier / mettre à jour, page de téléchargement ; après une mise à jour, NVENC est re-testé.
- **Vérification du système** : rapport complet (connexion, application, FFmpeg, ffprobe, capacités, pilote NVIDIA, logo) au démarrage (case à cocher) ou à la demande ; bouton **Pilotes graphiques…** (NVIDIA, Intel, AMD).

## 8. Fichiers et dossiers
| Fichier | Rôle |
|---|---|
| `Convert-ToHEVC_V8j.exe` | application |
| `ffmpeg.exe`, `ffprobe.exe`, `ffplay.exe` | outils FFmpeg (téléchargés) |
| `logo.jpg` | logo (cf. `release/logo.jpg` du dépôt) |
| `%LOCALAPPDATA%\Convert-ToHEVC\settings.json` | réglages utilisateur (profil, mode, options, mises à jour) |
| `log.txt` (dossier de sortie) | journal détaillé |


## Sources .ts (MPEG-TS)
Un fichier .ts dont l'audio AAC est endommagé faisait échouer la conversion en fin d'encodage (erreur `aac_adtstoasc`). Depuis la V8l, l'audio de ces fichiers est contrôlé avant l'encodage ; s'il est endommagé, il est ré-encodé automatiquement (AC-3 / AAC) et un nouvel essai automatique a lieu si l'erreur survient en cours de route. Les paquets corrompus du flux sont ignorés (`discardcorrupt`). Le journal indique « Flux audio endommage ».
