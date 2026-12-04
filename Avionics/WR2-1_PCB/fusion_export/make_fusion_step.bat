@echo off
rem ============================================================
rem  WR2-1: split the 4-floor board with KiKit and export STEP
rem  Run from "KiCad 10 Command Prompt" (needs kikit, kicad-cli, python)
rem  Output: fusion_export\WR2-1_PCB_<floor>.kicad_pcb / .step
rem  Origin of each STEP = centre of that board (Edge.Cuts circle)
rem ============================================================
setlocal
cd /d "%~dp0"
set SRC=..\WR2-1_PCB.kicad_pcb

if not exist "%SRC%" (
  echo Source board not found: %SRC%
  exit /b 1
)
if exist "..\~WR2-1_PCB.kicad_pcb.lck" (
  echo PCB editor seems to be open. Save and close it first.
  exit /b 1
)

rem   floor  top-left x  top-left y  bottom-right x  bottom-right y   (board centres X=150/270/390/510, Y=150, +-58mm)
call :one 1F  92mm 92mm 208mm 208mm || goto :fail
call :one 2F 212mm 92mm 328mm 208mm || goto :fail
call :one 3F 332mm 92mm 448mm 208mm || goto :fail
call :one 4F 452mm 92mm 568mm 208mm || goto :fail

echo.
echo Done. STEP files are in %~dp0
exit /b 0

:one
set F=%1
set OUT=WR2-1_PCB_%F%
echo.
echo ===== %F% =====
kikit separate --source "rectangle; tlx: %2; tly: %3; brx: %4; bry: %5" "%SRC%" "%OUT%.kicad_pcb" || exit /b 1
python set_origin.py "%OUT%.kicad_pcb" || exit /b 1
kicad-cli pcb export step --drill-origin --subst-models -f -o "%OUT%.step" "%OUT%.kicad_pcb" || exit /b 1
exit /b 0

:fail
echo.
echo *** Failed. See the messages above. ***
exit /b 1
