#!/bin/bash

# Script de verificação de sistema para DiskMaster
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
    echo -e "${BLUE}[CHECK]${NC} $1"
}

error() {
    echo -e "${RED}[ERRO]${NC} $1" >&2
}

success() {
    echo -e "${GREEN}[OK]${NC} $1"
}

warning() {
    echo -e "${YELLOW}[AVISO]${NC} $1"
}

# Função para verificar comando
check_command() {
    local cmd="$1"
    local name="$2"
    
    if command -v "$cmd" &> /dev/null; then
        success "$name está instalado"
        return 0
    else
        error "$name não está instalado"
        return 1
    fi
}

# Função para verificar permissões
check_permissions() {
    if [[ $EUID -eq 0 ]]; then
        success "Executando como root"
        return 0
    else
        warning "Não está executando como root (recomendado para operações dd)"
        return 1
    fi
}

# Função para verificar sistema operacional
check_os() {
    if [[ -f /etc/os-release ]]; then
        . /etc/os-release
        log "Sistema: $PRETTY_NAME"
        
        case "$ID" in
            ubuntu|debian)
                success "Sistema operacional suportado"
                ;;
            *)
                warning "Sistema operacional não testado: $ID"
                ;;
        esac
    else
        error "Não foi possível detectar o sistema operacional"
        return 1
    fi
}

# Função para verificar espaço em disco
check_disk_space() {
    local available_space=$(df / | awk 'NR==2 {print $4}')
    local available_gb=$((available_space / 1024 / 1024))
    
    log "Espaço disponível em /: ${available_gb}GB"
    
    if [[ $available_gb -lt 1 ]]; then
        warning "Pouco espaço em disco disponível (menos de 1GB)"
        return 1
    else
        success "Espaço em disco suficiente"
        return 0
    fi
}

# Função para verificar dispositivos
check_devices() {
    log "Dispositivos disponíveis:"
    
    if command -v lsblk &> /dev/null; then
        lsblk -d -o NAME,SIZE,TYPE,MOUNTPOINT | grep -E '^[a-z]' | while read -r line; do
            echo "  $line"
        done
    else
        warning "lsblk não disponível, não é possível listar dispositivos"
    fi
}

# Função para verificar arquivos do DiskMaster
check_DiskMaster_files() {
    local files=("DiskMaster.sh" "install.sh" "Makefile" "check_system.sh")
    local missing_files=()
    
    for file in "${files[@]}"; do
        if [[ -f "$file" ]]; then
            success "Arquivo $file encontrado"
        else
            error "Arquivo $file não encontrado"
            missing_files+=("$file")
        fi
    done
    
    if [[ ${#missing_files[@]} -gt 0 ]]; then
        error "Arquivos faltando: ${missing_files[*]}"
        return 1
    fi
    
    return 0
}

# Função para verificar permissões dos arquivos
check_file_permissions() {
    local files=("DiskMaster.sh" "install.sh" "check_system.sh")
    
    for file in "${files[@]}"; do
        if [[ -f "$file" ]]; then
            if [[ -x "$file" ]]; then
                success "Arquivo $file é executável"
            else
                warning "Arquivo $file não é executável (execute: chmod +x $file)"
            fi
        fi
    done
}

# Função para verificar instalação do DiskMaster
check_DiskMaster_installation() {
    if command -v DiskMaster &> /dev/null; then
        success "DiskMaster está instalado no sistema"
        
        if [[ -x "/usr/local/bin/DiskMaster" ]]; then
            success "Arquivo principal encontrado em /usr/local/bin/DiskMaster"
        else
            error "Arquivo principal não encontrado em /usr/local/bin/DiskMaster"
        fi
        
        if [[ -x "/usr/local/bin/DiskMaster_uninstall" ]]; then
            success "Script de desinstalação encontrado"
        else
            warning "Script de desinstalação não encontrado"
        fi
    else
        warning "DiskMaster não está instalado no sistema"
        return 1
    fi
}

# Função para testar funcionalidades básicas
test_basic_functionality() {
    log "Testando funcionalidades básicas..."
    
    if [[ -f "DiskMaster.sh" ]]; then
        if ./DiskMaster.sh --help &> /dev/null; then
            success "Script DiskMaster.sh responde ao --help"
        else
            error "Script DiskMaster.sh não responde ao --help"
        fi
        
        if ./DiskMaster.sh --check-deps &> /dev/null; then
            success "Script DiskMaster.sh responde ao --check-deps"
        else
            error "Script DiskMaster.sh não responde ao --check-deps"
        fi
    fi
}

# Função para mostrar resumo
show_summary() {
    echo
    echo "=========================================="
    echo "    RESUMO DA VERIFICAÇÃO"
    echo "=========================================="
    echo
    
    local total_checks=0
    local passed_checks=0
    
    # Contar verificações (simplificado)
    total_checks=10
    passed_checks=0
    
    echo "Para instalar DiskMaster:"
    echo "  sudo ./install.sh"
    echo
    echo "Para executar DiskMaster:"
    echo "  sudo DiskMaster"
    echo
    echo "Para verificar dependências:"
    echo "  sudo DiskMaster --check-deps"
    echo
    echo "Para desinstalar:"
    echo "  sudo /usr/local/bin/DiskMaster_uninstall"
    echo
}

# Função principal
main() {
    echo "=========================================="
    echo "    VERIFICAÇÃO DE SISTEMA DD_ZENITY"
    echo "=========================================="
    echo
    
    log "Iniciando verificação de sistema..."
    echo
    
    # Verificações básicas
    check_os
    check_permissions
    check_disk_space
    echo
    
    # Verificações de dependências
    log "Verificando dependências..."
    check_command "zenity" "zenity"
    check_command "dd" "dd (coreutils)"
    check_command "lsblk" "lsblk (util-linux)"
    check_command "pv" "pv (Pipe Viewer)"
    echo
    
    # Verificações de arquivos
    log "Verificando arquivos do DiskMaster..."
    check_DiskMaster_files
    check_file_permissions
    echo
    
    # Verificações de instalação
    log "Verificando instalação do DiskMaster..."
    check_DiskMaster_installation
    echo
    
    # Verificações de dispositivos
    log "Verificando dispositivos..."
    check_devices
    echo
    
    # Testes básicos
    test_basic_functionality
    echo
    
    show_summary
}

# Executar função principal
main "$@"
