@echo off

echo Iniciando diagnostico SGLAB...

powershell.exe -ExecutionPolicy Bypass -WindowStyle Hidden -File "..\scripts\diagnostico_pc.ps1"

if %errorlevel% equ 0 (
    echo Diagnostico creado exitosamente.
    powershell.exe -ExecutionPolicy Bypass -WindowStyle Hidden -File "..\scripts\subir_toml.ps1"
    if %errorlevel% equ 0 (
        echo Archivo de diagnostico subido correctamente.
    ) else (
        echo Error al subir el archivo de diagnostico.
    )
) else (
    echo Error al crear el diagnostico.
)

echo Diagnostico completado: %date% %time%
echo.
echo Presione Enter para cerrar...
pause >nul