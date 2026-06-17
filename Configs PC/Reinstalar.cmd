@echo off
REM ============================================================
REM  Reinstalar.cmd
REM  De DUPLO-CLIQUE neste arquivo para rodar a reinstalacao.
REM  Ele chama o PowerShell ignorando a politica de execucao;
REM  o script .ps1 pede a permissao de Administrador (UAC).
REM ============================================================
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Reinstalar.ps1"
