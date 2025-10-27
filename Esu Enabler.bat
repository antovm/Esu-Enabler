@echo off
:: ============================================================
:: ESU Enabler - Unico file a due fasi con RunOnce
:: Recupera automaticamente il proprio percorso
:: Verifica esecuzione come amministratore
:: ============================================================

:: Verifica se il batch è eseguito come amministratore
net session >nul 2>&1
if %errorlevel% NEQ 0 (
    echo.
    echo [ERRORE] Questo script deve essere eseguito come amministratore.
    echo Fare clic destro sul file e scegliere "Esegui come amministratore".
    pause
    exit /b
)

:: Salva il percorso completo di questo file in una variabile
set "percorso=%~f0"

:: Se il parametro è "phase2", vai direttamente alla seconda parte
if "%1"=="phase2" goto PART2

:: -------------------
:: PART1
:: -------------------
echo [Fase 1] Configurazione servizio e registro...
sc.exe config DiagTrack start= auto
sc.exe start DiagTrack
reg.exe add "HKLM\SYSTEM\CurrentControlSet\Policies\Microsoft\FeatureManagement\Overrides" ^
 /v 4011992206 /t REG_DWORD /d 2 /f

:: Imposta RunOnce per richiamare questo stesso file con parametro phase2
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\RunOnce" ^
 /v ESUPhase2 /t REG_SZ /d "\"%percorso%\" phase2" /f

echo.
echo La prima fase e' completata.
echo Premere un tasto per riavviare il sistema ed eseguire la fase 2...
pause >nul

echo Riavvio in corso...
shutdown -r -t 00
exit

:: -------------------
:: PART2
:: -------------------
:PART2
echo [Fase 2] Verifica idoneita' e apertura impostazioni ESU...
cmd /c ClipESUConsumer.exe -evaluateEligibility
start "" "ms-settings:windowsupdate-esu?OCID=WEB_EOS_CY25_ESU&source=WEB"
exit