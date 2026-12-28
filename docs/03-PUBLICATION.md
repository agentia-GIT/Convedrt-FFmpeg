# Procédure de publication d'une nouvelle version

Règle permanente : **chaque version est livrée en PowerShell (.ps1) ET en binaire (.exe), et synchronisée sur GitHub** (dépôt `agentia-GIT/Convedrt-FFmpeg`, branche `main`).

## 1. Préparer la source
1. Copier la version précédente en `Convert-ToHEVC_V<N>.ps1` (ex. `V8k`).
2. Mettre à jour `$script:appVersion` (ex. `'8k'`), l'en-tête (`Convert-ToHEVC V8k`) et le titre de fenêtre.
3. **ASCII uniquement** (pas d'accents ni de guillemets typographiques : Windows PowerShell 5.1 lit mal l'UTF-8 sans BOM).
4. Valider la syntaxe :
   ```
   pwsh -NoProfile -File tools/parse.ps1   # [System.Management.Automation.Language.Parser]::ParseFile -> 0 erreur
   ```

## 2. Construire le .exe
```
cd tools/build-exe
sh build.sh 8k ../../powershell/Convert-ToHEVC_V8k.ps1 ../../release/Convert-ToHEVC_V8k.exe
```
Prérequis : `zig` (`pip install ziglang`). Le script génère `app.rc` et `script.ps1` temporaires (ignorés par git) et compile `launcher.c` pour `x86_64-windows-gnu` avec le `.ps1` embarqué (ressource RCDATA 100).

## 3. Ranger et publier
1. Déplacer les fichiers de la version précédente : `git mv powershell/Convert-ToHEVC_V8j.ps1 archive/powershell/` et `git mv release/Convert-ToHEVC_V8j.exe archive/release/`. (Les anciennes versions restent sur GitHub ; elles sont supprimées uniquement chez l'utilisateur par `Remove-OldVersions`.)
2. Mettre à jour `powershell/Convert-ToHEVC.cmd` (nom du .ps1).
3. Mettre à jour `version.json` :
   ```json
   {
     "version": "8k",
     "released": "AAAA-MM-JJ",
     "ps1": "powershell/Convert-ToHEVC_V8k.ps1",
     "exe": "release/Convert-ToHEVC_V8k.exe",
     "logo": "release/logo.jpg",
     "sha256_ps1": "...", "sha256_exe": "...", "sha256_logo": "...",
     "notes": "..."
   }
   ```
   SHA-256 : `sha256sum powershell/*.ps1 release/*.exe release/logo.jpg`.
4. Mettre à jour `README.md`, `CHANGELOG.md` (nouvelle entrée en tête) et la documentation concernée.
5. Commit + push :
   ```
   git add -A && git commit -m "V8k : ..." && git push origin main
   ```
6. Vérifier : `https://raw.githubusercontent.com/agentia-GIT/Convedrt-FFmpeg/main/version.json` affiche la nouvelle version, et les URL du `.ps1` et du `.exe` répondent en 200.

## 4. Contraintes à respecter
- Conserver les dossiers `powershell/` et `release/` : les applications installées lisent ces chemins dans `version.json`, et l'URL du logo (`.../main/release/logo.jpg`) est codée en dur.
- Les applications déjà installées vérifient le SHA-256 du téléchargement : un `version.json` incohérent bloque la mise à jour.
- Ne jamais supprimer un ancien fichier du dépôt (archivage dans `archive/`).
- Copie locale : recopier l'arborescence propre dans `C:\Claude\Codage\Convert_Ffmpeg_Mich` ; ne pas toucher à `Version Final\` (installation vivante qui se met à jour seule).
