#!/bin/bash

# DiskMaster - Interface gráfica profissional para operações de disco
# Autor: DiskMaster Team
# Versão: 1.0

set -e

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Função para log
log() {
    echo -e "${BLUE}[DiskMaster]${NC} $1"
}

error() {
    echo -e "${RED}[ERRO]${NC} $1" >&2
}

success() {
    echo -e "${GREEN}[SUCESSO]${NC} $1"
}

warning() {
    echo -e "${YELLOW}[AVISO]${NC} $1"
}

# Função para verificar se é root
check_root() {
    if [[ $EUID -ne 0 ]]; then
        error "Este script precisa ser executado como root (use sudo)"
        exit 1
    fi
}

# Função para verificar e instalar dependências
install_dependencies() {
    log "Verificando dependências..."
    
    # Verificar se zenity está instalado
    if ! command -v zenity &> /dev/null; then
        log "Instalando zenity..."
        apt-get update
        apt-get install -y zenity
    fi
    
    # Verificar se dd está disponível
    if ! command -v dd &> /dev/null; then
        error "Comando dd não encontrado. Instalando coreutils..."
        apt-get update
        apt-get install -y coreutils
    fi
    
    # Verificar se lsblk está disponível
    if ! command -v lsblk &> /dev/null; then
        log "Instalando util-linux..."
        apt-get update
        apt-get install -y util-linux
    fi
    
    # Verificar se pv está disponível (para progress bar)
    if ! command -v pv &> /dev/null; then
        log "Instalando pv (Pipe Viewer)..."
        apt-get update
        apt-get install -y pv
    fi
    
    success "Todas as dependências estão instaladas!"
}

# Função para listar dispositivos
list_devices() {
    lsblk -d -o NAME,SIZE,TYPE,MOUNTPOINT | grep -E '^[a-z]' | awk '{print $1 " - " $2 " - " $3}'
}

# Função para obter tamanho do dispositivo
get_device_size() {
    local device="/dev/$1"
    if [[ -b "$device" ]]; then
        lsblk -b -d -n -o SIZE "$device" 2>/dev/null || echo "0"
    else
        echo "0"
    fi
}

# Função para formatar bytes
format_bytes() {
    local bytes=$1
    if (( bytes >= 1073741824 )); then
        echo "$(( bytes / 1073741824 ))GB"
    elif (( bytes >= 1048576 )); then
        echo "$(( bytes / 1048576 ))MB"
    elif (( bytes >= 1024 )); then
        echo "$(( bytes / 1024 ))KB"
    else
        echo "${bytes}B"
    fi
}

# Função para backup de disco
backup_disk() {
    local source_device="$1"
    local output_file="$2"
    local block_size="${3:-4M}"
    
    log "Iniciando backup de $source_device para $output_file"
    
    # Verificar se o dispositivo existe
    if [[ ! -b "$source_device" ]]; then
        error "Dispositivo $source_device não encontrado!"
        return 1
    fi
    
    # Obter tamanho do dispositivo
    local device_size=$(get_device_size "$(basename "$source_device")")
    local device_size_formatted=$(format_bytes "$device_size")
    
    # Mostrar informações
    zenity --info --title="DiskMaster - Backup" \
        --text="Backup iniciado:\n\nDispositivo: $source_device\nArquivo: $output_file\nTamanho: $device_size_formatted\nBlock size: $block_size"
    
    # Executar dd com pv para mostrar progresso
    if command -v pv &> /dev/null; then
        dd if="$source_device" bs="$block_size" status=none | pv -s "$device_size" | dd of="$output_file" bs="$block_size" status=none
    else
        dd if="$source_device" of="$output_file" bs="$block_size" status=progress
    fi
    
    success "Backup concluído: $output_file"
}

# Função para restaurar disco
restore_disk() {
    local input_file="$1"
    local target_device="$2"
    local block_size="${3:-4M}"
    
    log "Iniciando restauração de $input_file para $target_device"
    
    # Verificar se o arquivo existe
    if [[ ! -f "$input_file" ]]; then
        error "Arquivo $input_file não encontrado!"
        return 1
    fi
    
    # Verificar se o dispositivo existe
    if [[ ! -b "$target_device" ]]; then
        error "Dispositivo $target_device não encontrado!"
        return 1
    fi
    
    # Obter tamanho do arquivo
    local file_size=$(stat -c%s "$input_file")
    local file_size_formatted=$(format_bytes "$file_size")
    
    # Confirmação de segurança
    if ! zenity --question --title="DiskMaster - Confirmação" \
        --text="ATENÇÃO: Esta operação irá SOBRESCREVER o dispositivo $target_device!\n\nArquivo: $input_file\nTamanho: $file_size_formatted\n\nTem certeza que deseja continuar?"; then
        log "Operação cancelada pelo usuário"
        return 0
    fi
    
    # Executar dd com pv para mostrar progresso
    if command -v pv &> /dev/null; then
        dd if="$input_file" bs="$block_size" status=none | pv -s "$file_size" | dd of="$target_device" bs="$block_size" status=none
    else
        dd if="$input_file" of="$target_device" bs="$block_size" status=progress
    fi
    
    success "Restauração concluída: $target_device"
}

# Função para clonar disco
clone_disk() {
    local source_device="$1"
    local target_device="$2"
    local block_size="${3:-4M}"
    
    log "Iniciando clonagem de $source_device para $target_device"
    
    # Verificar se os dispositivos existem
    if [[ ! -b "$source_device" ]]; then
        error "Dispositivo origem $source_device não encontrado!"
        return 1
    fi
    
    if [[ ! -b "$target_device" ]]; then
        error "Dispositivo destino $target_device não encontrado!"
        return 1
    fi
    
    # Obter tamanho do dispositivo origem
    local source_size=$(get_device_size "$(basename "$source_device")")
    local source_size_formatted=$(format_bytes "$source_size")
    
    # Confirmação de segurança
    if ! zenity --question --title="DiskMaster - Confirmação" \
        --text="ATENÇÃO: Esta operação irá SOBRESCREVER o dispositivo $target_device!\n\nOrigem: $source_device\nDestino: $target_device\nTamanho: $source_size_formatted\n\nTem certeza que deseja continuar?"; then
        log "Operação cancelada pelo usuário"
        return 0
    fi
    
    # Executar dd com pv para mostrar progresso
    if command -v pv &> /dev/null; then
        dd if="$source_device" bs="$block_size" status=none | pv -s "$source_size" | dd of="$target_device" bs="$block_size" status=none
    else
        dd if="$source_device" of="$target_device" bs="$block_size" status=progress
    fi
    
    success "Clonagem concluída: $source_device -> $target_device"
}

# Função para criar imagem de partição
create_partition_image() {
    local source_device="$1"
    local output_file="$2"
    local block_size="${3:-4M}"
    
    log "Criando imagem da partição $source_device"
    
    # Verificar se o dispositivo existe
    if [[ ! -b "$source_device" ]]; then
        error "Dispositivo $source_device não encontrado!"
        return 1
    fi
    
    # Obter tamanho do dispositivo
    local device_size=$(get_device_size "$(basename "$source_device")")
    local device_size_formatted=$(format_bytes "$device_size")
    
    # Executar dd com pv para mostrar progresso
    if command -v pv &> /dev/null; then
        dd if="$source_device" bs="$block_size" status=none | pv -s "$device_size" | dd of="$output_file" bs="$block_size" status=none
    else
        dd if="$source_device" of="$output_file" bs="$block_size" status=progress
    fi
    
    success "Imagem da partição criada: $output_file"
}

# Função principal do menu
main_menu() {
    while true; do
        choice=$(zenity --list --title="DiskMaster - Interface Gráfica para DD" \
            --text="Selecione uma operação:" \
            --column="Opção" --column="Descrição" \
            "1" "Backup de disco completo" \
            "2" "Restaurar disco de arquivo" \
            "3" "Clonar disco para disco" \
            "4" "Criar imagem de partição" \
            "5" "Listar dispositivos" \
            "6" "Sair" \
            --width=500 --height=400)
        
        case $choice in
            "1")
                backup_menu
                ;;
            "2")
                restore_menu
                ;;
            "3")
                clone_menu
                ;;
            "4")
                partition_image_menu
                ;;
            "5")
                list_devices_menu
                ;;
            "6"|"")
                log "Saindo do DiskMaster"
                exit 0
                ;;
        esac
    done
}

# Menu de backup
backup_menu() {
    local devices=$(list_devices)
    local device_list=""
    
    while IFS= read -r line; do
        device_name=$(echo "$line" | awk '{print $1}')
        device_info=$(echo "$line" | awk '{print $0}')
        device_list="$device_list $device_name '$device_info'"
    done <<< "$devices"
    
    local selected_device=$(eval zenity --list --title="Selecionar Dispositivo" \
        --text="Escolha o dispositivo para backup:" \
        --column="Dispositivo" --column="Informações" \
        $device_list --width=600 --height=400)
    
    if [[ -z "$selected_device" ]]; then
        return
    fi
    
    local output_file=$(zenity --file-selection --title="Salvar Backup" \
        --save --confirm-overwrite \
        --filename="backup_$(date +%Y%m%d_%H%M%S).img")
    
    if [[ -z "$output_file" ]]; then
        return
    fi
    
    local block_size=$(zenity --entry --title="Tamanho do Bloco" \
        --text="Digite o tamanho do bloco (ex: 4M, 1M, 512K):" \
        --entry-text="4M")
    
    if [[ -z "$block_size" ]]; then
        block_size="4M"
    fi
    
    backup_disk "/dev/$selected_device" "$output_file" "$block_size"
}

# Menu de restauração
restore_menu() {
    local input_file=$(zenity --file-selection --title="Selecionar Arquivo de Imagem" \
        --file-filter="Imagens (*.img *.iso *.bin) | *.img *.iso *.bin" \
        --file-filter="Todos os arquivos | *")
    
    if [[ -z "$input_file" ]]; then
        return
    fi
    
    local devices=$(list_devices)
    local device_list=""
    
    while IFS= read -r line; do
        device_name=$(echo "$line" | awk '{print $1}')
        device_info=$(echo "$line" | awk '{print $0}')
        device_list="$device_list $device_name '$device_info'"
    done <<< "$devices"
    
    local selected_device=$(eval zenity --list --title="Selecionar Dispositivo Destino" \
        --text="Escolha o dispositivo destino para restauração:" \
        --column="Dispositivo" --column="Informações" \
        $device_list --width=600 --height=400)
    
    if [[ -z "$selected_device" ]]; then
        return
    fi
    
    local block_size=$(zenity --entry --title="Tamanho do Bloco" \
        --text="Digite o tamanho do bloco (ex: 4M, 1M, 512K):" \
        --entry-text="4M")
    
    if [[ -z "$block_size" ]]; then
        block_size="4M"
    fi
    
    restore_disk "$input_file" "/dev/$selected_device" "$block_size"
}

# Menu de clonagem
clone_menu() {
    local devices=$(list_devices)
    local device_list=""
    
    while IFS= read -r line; do
        device_name=$(echo "$line" | awk '{print $1}')
        device_info=$(echo "$line" | awk '{print $0}')
        device_list="$device_list $device_name '$device_info'"
    done <<< "$devices"
    
    local source_device=$(eval zenity --list --title="Selecionar Dispositivo Origem" \
        --text="Escolha o dispositivo origem:" \
        --column="Dispositivo" --column="Informações" \
        $device_list --width=600 --height=400)
    
    if [[ -z "$source_device" ]]; then
        return
    fi
    
    local target_device=$(eval zenity --list --title="Selecionar Dispositivo Destino" \
        --text="Escolha o dispositivo destino:" \
        --column="Dispositivo" --column="Informações" \
        $device_list --width=600 --height=400)
    
    if [[ -z "$target_device" ]]; then
        return
    fi
    
    if [[ "$source_device" == "$target_device" ]]; then
        zenity --error --title="Erro" --text="Dispositivo origem e destino não podem ser o mesmo!"
        return
    fi
    
    local block_size=$(zenity --entry --title="Tamanho do Bloco" \
        --text="Digite o tamanho do bloco (ex: 4M, 1M, 512K):" \
        --entry-text="4M")
    
    if [[ -z "$block_size" ]]; then
        block_size="4M"
    fi
    
    clone_disk "/dev/$source_device" "/dev/$target_device" "$block_size"
}

# Menu de imagem de partição
partition_image_menu() {
    local devices=$(list_devices)
    local device_list=""
    
    while IFS= read -r line; do
        device_name=$(echo "$line" | awk '{print $1}')
        device_info=$(echo "$line" | awk '{print $0}')
        device_list="$device_list $device_name '$device_info'"
    done <<< "$devices"
    
    local selected_device=$(eval zenity --list --title="Selecionar Partição" \
        --text="Escolha a partição para criar imagem:" \
        --column="Dispositivo" --column="Informações" \
        $device_list --width=600 --height=400)
    
    if [[ -z "$selected_device" ]]; then
        return
    fi
    
    local output_file=$(zenity --file-selection --title="Salvar Imagem da Partição" \
        --save --confirm-overwrite \
        --filename="partition_$(date +%Y%m%d_%H%M%S).img")
    
    if [[ -z "$output_file" ]]; then
        return
    fi
    
    local block_size=$(zenity --entry --title="Tamanho do Bloco" \
        --text="Digite o tamanho do bloco (ex: 4M, 1M, 512K):" \
        --entry-text="4M")
    
    if [[ -z "$block_size" ]]; then
        block_size="4M"
    fi
    
    create_partition_image "/dev/$selected_device" "$output_file" "$block_size"
}

# Menu para listar dispositivos
list_devices_menu() {
    local devices=$(list_devices)
    local device_info=""
    
    while IFS= read -r line; do
        device_info="$device_info\n$line"
    done <<< "$devices"
    
    zenity --info --title="Dispositivos Disponíveis" \
        --text="Dispositivos encontrados:$device_info" \
        --width=600 --height=400
}

# Função para mostrar ajuda
show_help() {
    cat << EOF
DiskMaster - Interface Gráfica para o Comando DD

USO:
    sudo ./DiskMaster.sh [OPÇÕES]

OPÇÕES:
    -h, --help          Mostra esta ajuda
    -i, --install       Instala dependências automaticamente
    --check-deps        Verifica se as dependências estão instaladas

FUNCIONALIDADES:
    - Backup completo de discos
    - Restauração de discos a partir de arquivos de imagem
    - Clonagem de disco para disco
    - Criação de imagens de partições
    - Listagem de dispositivos disponíveis
    - Interface gráfica intuitiva com zenity
    - Barra de progresso com pv
    - Validação de dispositivos e permissões

REQUISITOS:
    - Ubuntu/Debian
    - zenity (instalado automaticamente)
    - dd (coreutils)
    - lsblk (util-linux)
    - pv (Pipe Viewer)
    - Permissões de root

EXEMPLOS:
    sudo ./DiskMaster.sh --install
    sudo ./DiskMaster.sh --check-deps
    sudo ./DiskMaster.sh

EOF
}

# Função para verificar dependências
check_dependencies() {
    log "Verificando dependências..."
    
    local missing_deps=()
    
    if ! command -v zenity &> /dev/null; then
        missing_deps+=("zenity")
    fi
    
    if ! command -v dd &> /dev/null; then
        missing_deps+=("coreutils")
    fi
    
    if ! command -v lsblk &> /dev/null; then
        missing_deps+=("util-linux")
    fi
    
    if ! command -v pv &> /dev/null; then
        missing_deps+=("pv")
    fi
    
    if [[ ${#missing_deps[@]} -eq 0 ]]; then
        success "Todas as dependências estão instaladas!"
        return 0
    else
        error "Dependências faltando: ${missing_deps[*]}"
        return 1
    fi
}

# Processamento de argumentos da linha de comando
case "${1:-}" in
    -h|--help)
        show_help
        exit 0
        ;;
    -i|--install)
        check_root
        install_dependencies
        exit 0
        ;;
    --check-deps)
        check_dependencies
        exit $?
        ;;
    "")
        # Executar interface principal
        check_root
        install_dependencies
        main_menu
        ;;
    *)
        error "Opção desconhecida: $1"
        show_help
        exit 1
        ;;
esac
