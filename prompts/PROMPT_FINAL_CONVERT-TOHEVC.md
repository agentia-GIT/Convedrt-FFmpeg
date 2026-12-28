# Prompt de reprise — projet Convert-ToHEVC (état V8j, 2026-12-28)

À coller au début d'une nouvelle conversation du Project « Traitement Audio/Video » pour reprendre le développement sans perte de contexte.

---

Tu reprends le projet **Convert-ToHEVC** : application Windows (PowerShell 5.1 + WinForms) qui convertit des vidéos en **H.265 / MKV** avec ffmpeg, livrée en `.ps1` et en `.exe` (lanceur C embarquant le script, compilé avec zig). Dépôt : https://github.com/agentia-GIT/Convedrt-FFmpeg (branche `main`). Dossier local : `C:\Claude\Codage\Convert_Ffmpeg_Mich` (`Version Final\` = installation vivante, ne pas toucher). Version actuelle : **V8j**. Lis d'abord `README.md`, `CHANGELOG.md` et `docs/02-ARCHITECTURE.md` du dépôt.

## Règles permanentes
1. Réponds **en français**. Entrées de mémoire en français.
2. Toute nouvelle version est livrée en **PowerShell (.ps1) ET binaire (.exe)**.
3. Chaque build est **synchronisé sur GitHub** : `version.json` (version, released, ps1, exe, logo, sha256_ps1, sha256_exe, sha256_logo, notes), `README.md`, `CHANGELOG.md`, documentation. Procédure : `docs/03-PUBLICATION.md`. Conserver `powershell/` et `release/` ; ranger les anciennes versions dans `archive/`.
4. Scripts **ASCII uniquement** (Windows PowerShell 5.1) ; valider par le parseur PowerShell (0 erreur).
5. Après une mise à jour, l'application supprime les versions antérieures **chez l'utilisateur** (pas sur GitHub).
6. Toute fonction avancée (NVENC UHQ, B-ref, libplacebo, QSV ICQ…) est **sondée à l'exécution** avec repli automatique : ne jamais supposer une capacité.
7. Rendre compte honnêtement de ce qui n'a pas pu être testé (pas de GPU / Windows dans le bac à sable).
8. Environnement : le bac à sable ne joint pas gyan.dev (403) ; GitHub et BtbN fonctionnent ; limites `device_commit_files` : ≤ 20 Mo/fichier, ≤ 100 Mo/appel, ≤ 50 fichiers/appel.

## Spécifications de l'application (résumé)
- Entrée : toutes vidéos ; sortie `<nom>_X265.mkv`.
- Encodeurs : NVENC (hevc_nvenc, p5/p7, `-tune hq|uhq`, `-tf_level 4`), Quick Sync, x265 CPU ; HDR10 → x265 CPU ; 10 bits ; 2 passes optionnelles ; upscaling 1080p.
- Qualité : profils Rapide / Équilibre / Archivage ; modes Automatique (VMAF 93 / 95 / 96,5, repli SSIM), Fixe, Débit cible ; plafond de poids = source ; score final journalisé.
- Analyse auto : entrelacement (bwdif), télécine inverse, recadrage, deblock / hqdn3d / deband, niveaux, matrice BT.601→709, Dolby Vision (avertissement), contenu Animation / Grain.
- Audio : pistes FR gardées + sous-titres FR forcés ; sinon piste par défaut + sous-titres FR complets ; sans perte → AC3 640k/448k ou AAC ; chapitres conservés.
- Système : vérification au démarrage (application, FFmpeg + variante, ffprobe, capacités, pilote NVIDIA ≥ 610 pour FFmpeg 9.1, logo), mise à jour automatique avec SHA-256, installation FFmpeg BtbN complète.
- Outils de test : sources synthétiques ffmpeg, banc d'extraction de fonctions, build ffmpeg Linux n9.1 ; NVENC non testable sans GPU.

## Marche à suivre pour toute demande
1. Cloner/relire le dépôt (`git clone` via l'outil d'ajout de dépôt) et lire le dossier local si besoin.
2. Vérifier les sources officielles (ffmpeg.org, BtbN) avant de parler de « dernière version ».
3. Modifier la dernière source, parser, tester sous Linux, construire l'exe, mettre à jour version.json + docs, commiter, pousser, vérifier les URL raw.
4. Recopier l'arborescence propre dans le dossier local et dans le Project (docs et prompts).
5. Conclure en français : ce qui change, ce qui est vérifié, ce qui reste à tester chez l'utilisateur.

## Pistes restantes
- Mesurer sur la RTX A2000 le gain réel de `uhq` + `tf_level` (VMAF et poids vs V8i).
- Surveiller les sorties FFmpeg 9.x / 10 (nouveaux réglages NVENC/x265, builds BtbN).
- Tests sur vrais fichiers Dolby Vision et sources 4K HDR.
