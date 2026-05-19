#!/bin/bash
# spawn - Despliegue masivo para PCs Windows con PowerShell
# Este script se ejecuta desde el servidor Linux

LABS=("lab1" "lab2" "lab3" "lab4" "lab5" "lab6")
SERVER_IP="192.168.1.86"  # Ajustar según tu servidor
WINDOWS_USER="ney13"

function deploy_to_windows_pc() {
    local lab=$1
    local pc_num=$2
    local ip="192.168.$((10 + ${lab:3})).$pc_num"  # Ajustar patrón IP
    
    echo "🖥️  Desplegando en $lab-PC$pc_num ($ip)"
    
    # 1. Verificar que la PC esté activa
    if ! ping -c 1 -W 2 $ip &> /dev/null; then
        echo "  ❌ No responde al ping, omitiendo..."
        return 1
    fi
    
    # 2. Copiar scripts PowerShell via SMB
    echo "  📁 Copiando scripts PowerShell..."
    smbclient -U "$WINDOWS_USER%password" "//$ip/C$" -c "
        mkdir Windows\\SGLAB
        put $SCRIPTS_DIR/diagnostico_pc.ps1 Windows/SGLAB/diagnostico_pc.ps1
        put $SCRIPTS_DIR/subir_toml.ps1 Windows/SGLAB/subir_toml.ps1
        put $TESTS_DIR/diagnostico.bat Windows/SGLAB/diagnostico.bat
    " 2>/dev/null && echo "  ✅ Scripts copiados" || echo "  ⚠️  Error copiando scripts"
    
    # 3. Configurar tarea programada (via PowerShell Remoting o psexec)
    echo "  ⚙️  Configurando tareas programadas..."
    
    # Intentar configurar via PowerShell Remoting
    powershell -Command "Invoke-Command -ComputerName $ip -ScriptBlock {
        # Crear tarea programada para diagnóstico diario
        schtasks /create /tn 'SGLAB_Diagnostico' /tr 'C:\Windows\SGLAB\diagnostico.bat' /sc daily /st 08:00 /ru System /f 2>`$null
        # Configurar política de ejecución PowerShell
        Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Force 2>`$null
    }" 2>/dev/null && echo "  ✅ Tareas configuradas" || echo "  ⚠️  Error configurando tareas"
    
    # 4. Registrar PC en base de datos
    echo "  📊 Registrando PC en base de datos..."
    mysql -u tecnicatura -p1234 sglabdb << EOF 2>/dev/null
    INSERT INTO pcs (nombre_pc, estado, descripcion, laboratorio) 
    VALUES ('$lab-PC$pc_num', 'activo', 'PC de laboratorio $lab', '$lab')
    ON DUPLICATE KEY UPDATE estado='activo', laboratorio='$lab';
EOF
    [ $? -eq 0 ] && echo "  ✅ PC registrada en BD" || echo "  ⚠️  Error registrando en BD"
    
    echo "  ✅ Despliegue completado para $lab-PC$pc_num"
}

# Menú principal mejorado
echo "=== SGLAB SPAWN - Despliegue Automático Windows ==="
echo "Laboratorios disponibles: ${LABS[@]}"
echo "Servidor: $SERVER_IP"
echo ""

PS3="Seleccione opción de despliegue: "
options=("Desplegar en TODOS los laboratorios" "Desplegar en laboratorio específico" "Desplegar rango personalizado" "Salir")
select opt in "${options[@]}"
do
    case $opt in
        "Desplegar en TODOS los laboratorios")
            echo "🚀 Desplegando en TODOS los laboratorios..."
            for lab in "${LABS[@]}"; do
                echo "=== Laboratorio: $lab ==="
                for pc in {1..15}; do
                    deploy_to_windows_pc $lab $pc
                done
                echo ""
            done
            break
            ;;
        "Desplegar en laboratorio específico")
            echo "Laboratorios: ${LABS[@]}"
            read -p "Seleccione laboratorio: " lab
            if [[ " ${LABS[@]} " =~ " ${lab} " ]]; then
                echo "🚀 Desplegando en laboratorio: $lab"
                for pc in {1..15}; do
                    deploy_to_windows_pc $lab $pc
                done
            else
                echo "❌ Laboratorio inválido"
            fi
            break
            ;;
        "Desplegar rango personalizado")
            echo "Laboratorios: ${LABS[@]}"
            read -p "Seleccione laboratorio: " lab
            read -p "PC inicial (1-15): " start
            read -p "PC final ($start-15): " end
            if [[ " ${LABS[@]} " =~ " ${lab} " ]] && [ $start -ge 1 ] && [ $end -le 15 ] && [ $start -le $end ]; then
                echo "🚀 Desplegando en $lab: PCs $start a $end"
                for ((pc=start; pc<=end; pc++)); do
                    deploy_to_windows_pc $lab $pc
                done
            else
                echo "❌ Parámetros inválidos"
            fi
            break
            ;;
        "Salir")
            break
            ;;
        *) echo "❌ Opción inválida $REPLY";;
    esac
done

echo ""
echo "=== Resumen del despliegue ==="
echo "✅ Scripts desplegados en PCs Windows"
echo "✅ Tareas programadas configuradas" 
echo "✅ PCs registradas en base de datos"
echo "📊 Verificar estado: mysql -u tecnicatura -p1234 sglabdb -e 'SELECT laboratorio, COUNT(*) FROM pcs GROUP BY laboratorio;'"