# Historique des versions — Convert-ToHEVC

Les versions V7 à V8i sont conservées dans `archive/` (`archive/powershell/`, `archive/release/`).

## V8j — 2026-12-28
- **NVENC ultra qualité** : `-tune uhq` (+ filtre temporel `-tf_level 4`) pour les profils Équilibre et Archivage quand l'encodeur le permet (FFmpeg 9.x, pilote récent), détecté par sonde au démarrage avec repli automatique sur `-tune hq`. Le profil Rapide reste en `hq`.
- **Dolby Vision** : le profil est lu dans le fichier. Avertissement dans l'analyse si la source n'a pas de couche HDR10 (profil 5 : couleurs probablement incorrectes après conversion) ; information pour les profils 7/8 (base HDR10 conservée, couche Dolby Vision non conservée).
- **Option Contenu** (fenêtre « Options de qualité ») : Auto / Animation / Grain → réglage x265 `-tune animation` / `-tune grain` (encodage processeur).
- Capacités affichées : « UHQ » et « filtre temporel » dans les Paramètres et le journal.
- Validé avec FFmpeg 9.1 (n9.1-63) : 18 filtres, encodeurs x265/NVENC/QSV et options vérifiés ; tests d'encodage sur sources synthétiques (faible débit, télécinéma, DVD entrelacé, upscaling).
- Documentation et dépôt réorganisés (`docs/`, `prompts/`, `archive/`).

## V8i — 2026-12-13
- Validé avec FFmpeg 9.1 (sortie le 2026-11-20).
- Après une mise à jour FFmpeg : NVENC re-testé (pilote exigé affiché en cas de régression), rapport système relancé ; texte de vérification FFmpeg corrigé (BtbN).

## V8h — 2026-11-17
- Compatibilité NVENC avec FFmpeg 9 : les options `-spatial_aq` / `-temporal_aq` ont été supprimées ; la forme `-spatial-aq` / `-temporal-aq` est détectée par sonde (repli sans AQ) et utilisée à l'encodage.

## V8g — 2026-11-17
- Alerte pilote NVIDIA lisible (ex. « ffmpeg demande l'API NVENC 13.1, pilote 610 ou plus ; votre pilote fournit 13.0 »), bandeau au démarrage, menu « Pilotes graphiques » (NVIDIA, Intel, AMD).

## V8f — 2026-11-17
- Messages d'erreur des sondes ffmpeg complets (toutes les lignes utiles, pas seulement la dernière).

## V8e — 2026-11-17
- Détection NVENC / Quick Sync refaite avec la même méthode que les sondes avancées (le test de base pouvait échouer à tort) ; erreur ffmpeg affichée dans le rapport système.

## V8d — 2026-11-17
- **Vérification de tout le système au démarrage** (tâche de fond, fenêtre jamais figée) : application, FFmpeg (version + variante) et cohérence ffprobe, logo (mis à jour automatiquement), capacités (VMAF, libplacebo), pilote NVIDIA / NVENC. Bandeau cliquable, rapport dans Paramètres (bouton « Tout revérifier maintenant ») et dans `log.txt`.

## V8c — 2026-11-17
- Variante FFmpeg complète téléchargée depuis **BtbN/FFmpeg-Builds** (zip GPL, ~200 Mo) : gyan.dev ne publie la variante complète qu'en `.7z` (erreur 404 corrigée).
- Nettoyage des anciennes versions `Convert-ToHEVC_V*` journalisé (`log.txt`) et réessayé jusqu'à la fermeture de l'ancienne version.

## V8b — 2026-11-17
- Changement de variante FFmpeg (essentials → complète) détecté et proposé (Paramètres + démarrage). Sondes NVENC détaillées (B-frames, B-ref) avec message d'erreur.

## V8a — 2026-11-17
- Après une mise à jour (et au démarrage), les versions antérieures `Convert-ToHEVC_V*.exe/.ps1` sont supprimées du dossier de l'application chez l'utilisateur (le dépôt GitHub les conserve).

## V8 (version majeure) — 2026-11-17
- **Analyse automatique** de chaque vidéo (ffprobe + `idet`, `cropdetect`, `signalstats` sur 3 extraits).
- **Profils** Rapide / Équilibre / Archivage (x265 medium / slow / slower ; NVENC p5 / p7) et **modes** Automatique (VMAF 93 / 95 / 96,5 ou SSIM), Fixe, Débit cible par codec ; plafond = débit de la source hors upscaling.
- **Traitements automatiques** (Auto / Oui / Non) : désentrelacement bwdif, télécine inverse, recadrage, deblock / hqdn3d / deband, niveaux délavés, 10 bits, matrice BT.601 → BT.709, libplacebo (option).
- Options avancées NVENC (B-frames, b_ref_mode, GOP) et Quick Sync (adaptive_i/b, ICQ) détectées avec repli.
- **Audio / sous-titres** : piste FR → pistes FR + sous-titres FR forcés ; sinon piste par défaut + sous-titres FR complets (ou forcés) ; PCM / TrueHD / FLAC / DTS-HD MA convertis en AC3 640k/448k ou AAC (option) ; chapitres conservés ; sources déjà HEVC/AV1/VP9 à bas débit ignorées (option).
- Score qualité final (VMAF/SSIM) dans le journal ; aperçu avec traitement automatique, curseur avant/après et test de qualité sur 3 s.
- L'upscaling 1080p garde le comportement V7 (CQ 19 / CRF 18, sans plafond de poids).

## V7d
- `logo.jpg` téléchargé depuis GitHub s'il manque ; fenêtre Paramètres simplifiée.

## V7c
- Vérification des mises à jour au démarrage (application + FFmpeg, bandeau cliquable, option dans Paramètres) ; FFmpeg absent → téléchargement proposé.
- Corrections : chronomètre écrasé après ouverture des Paramètres (la conversion suivante échouait) ; fermer la fenêtre pendant une conversion supprime le fichier partiel `_X265.mkv` ; alerte si le fichier converti est plus gros que l'original ; le lanceur `.exe` affiche les erreurs de chargement PowerShell.

## V7b
- Paramètres → « Faire la mise à jour » (téléchargement depuis GitHub, vérification SHA-256, redémarrage) et mise à jour directe de FFmpeg (retour arrière si échec).

## V7a
- Engrenage → fenêtre Paramètres (lien du dépôt, vérification de version via `version.json`, vérification FFmpeg).

## V7
- Version initiale synchronisée : source PowerShell, `.exe`, lanceur, README. NVENC / Quick Sync / x265, qualité automatique ou fixe, upscaling 1080p, 2 passes, HDR10, règles audio / sous-titres, journal `log.txt`.
