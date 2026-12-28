@echo off
rem Lanceur de la version PowerShell courante (V8j) - le .exe est autonome et nen a pas besoin
powershell -NoProfile -ExecutionPolicy Bypass -STA -File "%~dp0Convert-ToHEVC_V8j.ps1"
