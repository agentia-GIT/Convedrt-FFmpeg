# Veille FFmpeg et choix de qualité (état au 2026-12-28)

## Versions
- FFmpeg **9.1** publiée le 2026-11-20 (ffmpeg.org) ; branches maintenues 9.0.3, 8.1.4, 8.0.4, 7.1.6.
- Builds Windows suivies par l'application : **BtbN/FFmpeg-Builds** (zip GPL complet : x265, NVENC, QSV, libvmaf, libplacebo) pour n9.1 et n8.1 ; SHA-256 dans `checksums.sha256`. Sandbox de test : build Linux n9.1-63.
- Les 18 filtres utilisés (bwdif, fieldmatch, yadif, decimate, cropdetect, deblock, hqdn3d, deband, colorspace, lutyuv, libplacebo, idet, signalstats, libvmaf, ssim, zscale, scale, format) et les encodeurs libx265 / hevc_nvenc / hevc_qsv / ac3 / eac3 / aac sont présents en 9.1.

## Nouveautés retenues pour la qualité
| Nouveauté FFmpeg 9.x | Décision dans l'application |
|---|---|
| `hevc_nvenc -tune uhq` (ultra high quality, SDK NVENC récent) | **V8j** : utilisé en profils Équilibre/Archivage si la sonde réussit ; Rapide reste `hq` |
| `hevc_nvenc -tf_level` (filtre temporel, réduction du bruit avant encodage) | **V8j** : `-tf_level 4` avec UHQ si la sonde réussit (nécessite B-frames) |
| Options AQ renommées (`-spatial-aq`, `-temporal-aq`) ; anciennes formes supprimées | **V8h** : détection par sonde, repli |
| API NVENC 13.1 → pilote ≥ 610 | **V8d/V8g** : alerte lisible + lien pilotes |
| Encodeur AAC natif nettement amélioré (`aac_coder nmr`, `aac_rc`, `aac_nmr_speed`) | Le défaut 9.1 est déjà le meilleur : aucune option ajoutée. AC3 640k reste le choix principal pour l'audio sans perte (compatibilité) |
| `libx265 -dolbyvision` (profil DV) | Non utilisé : la couche Dolby Vision n'est pas conservée par ré-encodage ; **V8j** détecte le profil DV et avertit (profil 5) |
| `-tune animation` / `grain` x265 | **V8j** : option *Contenu* |
| Options NVENC `-lookahead_level`, `-unidir_b`, `-split_encode_mode` | Étudiées, non retenues : gain faible ou dépendant du GPU (RTX A2000 n'a qu'un moteur NVENC) |

## Choix volontairement conservés
- **HDR10 → x265 CPU** en CRF fixe : NVENC ne reproduit pas fidèlement les métadonnées de masteringdisplay/MaxCLL dans cette application.
- **Archivage → x265 `slower`** : meilleur rapport qualité/poids que NVENC à même score VMAF.
- **VMAF** : cibles 93 / 95 / 96,5 (rapide / équilibre / archivage) ; SSIM 0,980 / 0,987 / 0,992 en repli.
- **10 bits** : HEVC Main10 chaque fois que possible (réduit le banding même depuis une source 8 bits).
- **libplacebo** : désactivé par défaut (dépend de Vulkan) ; activable dans les options.

## Mesures (RTX A2000, pilote 621.14, FFmpeg 9.1)
Conversion d'essai : 326 → 118 Mo, hevc_nvenc Main10, VMAF 95,06 (cible 95). Les profils UHQ / filtre temporel n'ont pas encore été mesurés sur GPU réel (V8j) : comparer le score VMAF et le poids dans `log.txt` avec une conversion V8i.

## Sources
- https://ffmpeg.org/download.html (9.1 du 2026-11-20)
- https://github.com/BtbN/FFmpeg-Builds/releases (builds et checksums)
- Changelog FFmpeg 9.x (GitHub FFmpeg/FFmpeg, `Changelog`)
