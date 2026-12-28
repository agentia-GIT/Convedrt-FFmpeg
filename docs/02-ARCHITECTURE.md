# Architecture technique — Convert-ToHEVC V8j

Application monolithique PowerShell (≈ 4 100 lignes, **ASCII uniquement** : Windows PowerShell 5.1 lit mal l'UTF-8 sans BOM) + lanceur `.exe` en C.

## 1. Chaîne de traitement d'une vidéo
```
ffprobe (Get-StaticAnalysis)            -> codec, résolution, fps, débit, bits/pixel normalisé par codec, entrelacement (field_order), HDR, Dolby Vision
  └ saut éventuel : source HEVC/AV1/VP9 à bas débit
Get-VideoAnalysis (3 extraits)          -> idet (entrelacé/télécine), cropdetect (bandes noires), signalstats (niveaux Y)
Find-AutoQuality (mode Automatique)     -> recherche CRF/CQ : encodage d'extraits + score VMAF/SSIM, ≤ 6 itérations
Comparaison couleurs (option)           -> correction lutyuv (Get-CorrFilter) tenant compte de la plage (tv/pc)
Build-FfmpegArgs                        -> plan : filtres, pistes, encodeur, débit/qualité, étiquettes couleur
ffmpeg                                  -> encodage (1 ou 2 passes)
Get-FinalScore                          -> VMAF/SSIM sortie vs source filtrée (3 extraits), journalisé
```

## 2. Options et réglages (`$script:v8`)
- `Profile` : rapide / equilibre / archivage ; `QMode` : auto / fixe / debit ; `Content` : auto / animation / grain.
- `Opt` (tri-état auto / on / off) : Deint, Ivtc, Crop, Deblock, Denoise, Deband, Levels, Tenbit, Matrix, Placebo (off par défaut), SkipHevc, Audio, Chapters (on), Score (on).
- Persistance : `Set-AppSetting` / `Get-AppSetting` → `%LOCALAPPDATA%\Convert-ToHEVC\settings.json` (clés `q_profile`, `q_mode`, `q_content`, `q_<Option>`, `checkUpdates`, `ffFull`…).

## 3. Capacités détectées (`$script:caps`, `Update-Capabilities`)
Sondes par **encodage réel de 10 images** (`Test-EncCap`, source `testsrc2` 640x360) : une fonction n'est utilisée que si sa sonde réussit, sinon repli.
| Clé | Sonde |
|---|---|
| `Vmaf`, `Placebo` | liste des filtres ; `PlaceboOk` : encodage libplacebo (Vulkan) |
| `NvBase`, `NvAq` | hevc_nvenc de base ; forme des options AQ : `-spatial-aq` (FFmpeg ≥ 9) puis `-spatial_aq`, sinon sans AQ |
| `NvAdv`, `NvBref` | `-bf 3 -aq-strength 8 -g 250` ; `-b_ref_mode middle` |
| `NvUhq`, `NvTf` | `-tune uhq` ; `-tf_level 4` (filtre temporel) |
| `Nv10`, `Qsv10` | profil Main10 (p010le) |
| `QsvAdv`, `QsvIcq` | `adaptive_i/b`, `b_strategy` ; ICQ (`global_quality`), repli ABR |
`NvErr` / `capErr` conservent les lignes d'erreur utiles de ffmpeg ; `Get-NvencAdvice` les traduit (API NVENC exigée vs fournie, pilote minimal).

## 4. Choix de l'encodeur (`Resolve-Mode`)
NVENC (si GPU NVIDIA détecté et sonde OK) → Quick Sync → x265. Contraintes : HDR → x265 CPU, CRF fixe ; Archivage → x265 `slower` imposé ; NVENC : `-tune uhq` + `-tf_level 4` (Équilibre/Archivage) sinon `hq`.
Paramètres x265 : `aq-mode=3:rc-lookahead=40:keyint=<fps*10>` (+ `hdr10`, `master-display`, `max-cll`, `pass`/`stats` en 2 passes) et `-tune animation|grain` selon *Contenu*.

## 5. Filtres vidéo (ordre)
recadrage (`crop`) → télécine inverse (`fieldmatch,yadif=deint=interlaced,decimate`) ou désentrelacement (`bwdif=mode=0:parity=-1:deint=0`) → `deblock` / `hqdn3d` / `deband` (niveau d'artefacts 0–3) → niveaux (`lutyuv`) → conversion de matrice (`colorspace=all=bt709:iall=bt601-6-625|525`) → échelle Lanczos (ou `libplacebo`) → `format=yuv420p10le`. Les étiquettes de couleur de la source sont réappliquées (BT.709 après conversion de matrice).

## 6. Audio / sous-titres (`Select-Tracks`, `Get-AudioCodecArgs`)
`Is-French` (tag langue ou titre si `und`), `Is-Forced`, `Is-Sdh`, liste blanche des codecs de sous-titres. Pistes sans perte → AC3 640k (5.1) / 448k ou AAC ; `-ac 6` si > 6 canaux ; `-ar 48000` ; `-map_chapters 0` ; `-fflags +genpts` pour avi/mpeg/asf/flv ; `-map_metadata -1` et titres vides.

## 7. Mises à jour (`Start-StartupCheck`, `Complete-StartupCheck`)
- Un **runspace séparé** récupère `version.json` (GitHub raw), `release-version` (gyan.dev) et `checksums.sha256` (BtbN) + le logo si son SHA diffère ; la fenêtre ne se fige jamais (time-out ≈ 40 s).
- Rapport système : connexion, application, FFmpeg (version + variante essentials/full), ffprobe, capacités, pilote NVIDIA (`Get-NvencAdvice`), logo.
- `Invoke-AppUpdate` : téléchargement de l'exe/ps1 indiqué par `version.json`, **vérification SHA-256**, remplacement, relance, puis `Remove-OldVersions` (supprime `Convert-ToHEVC_V*` plus anciens ; fichiers verrouillés → script `.cmd` temporaire qui réessaie ~80 s).
- `Install-Ffmpeg` : zip BtbN (`ffmpeg-n<X.Y>-latest-win64-gpl-<X.Y>.zip`, version stable la plus haute de `checksums.sha256`) ou gyan essentials ; sauvegarde et retour arrière en cas d'échec ; NVENC re-testé ensuite.

## 8. Lanceur `.exe` (`tools/build-exe/`)
`launcher.c` (zig cc, cible `x86_64-windows-gnu`) : ressource RCDATA 100 = le `.ps1` ; écrit dans `%TEMP%`, lance `powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -STA -File`, supprime ensuite ; `HEVC_APPDIR` = dossier de l'exe ; affiche les erreurs de chargement PowerShell.

## 9. Outils de test (hors dépôt)
Banc de test : extraction des fonctions (`Build-FfmpegArgs`, analyse…) par expression régulière, sources synthétiques ffmpeg (`testsrc2`, MPEG-2 entrelacé, télécinéma 3:2, faible débit, HDR), vérification des commandes et encodages courts sous Linux avec la build ffmpeg Linux de BtbN (NVENC non testable sans GPU : couvert par les sondes à l'exécution). Validation syntaxique : `[System.Management.Automation.Language.Parser]::ParseFile`.
