#!/bin/bash

# Script de instalação para DiskMaster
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
    echo -e "${BLUE}[INSTALL]${NC} $1"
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

# Função para verificar sistema operacional
check_os() {
    if [[ ! -f /etc/os-release ]]; then
        error "Sistema operacional não suportado"
        exit 1
    fi
    
    . /etc/os-release
    
    if [[ "$ID" != "ubuntu" && "$ID" != "debian" ]]; then
        warning "Este script foi testado apenas no Ubuntu/Debian"
        warning "Sistema detectado: $PRETTY_NAME"
        read -p "Deseja continuar mesmo assim? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    else
        log "Sistema detectado: $PRETTY_NAME"
    fi
}

# Função para instalar dependências
install_dependencies() {
    log "Atualizando lista de pacotes..."
    apt-get update
    
    log "Instalando dependências..."
    apt-get install -y \
        zenity \
        coreutils \
        util-linux \
        pv \
        lsb-release
    
    success "Dependências instaladas com sucesso!"
}

# Função para instalar DiskMaster
install_DiskMaster() {
    local install_dir="/usr/local/bin"
    local script_name="DiskMaster"
    
    log "Instalando DiskMaster em $install_dir..."
    
    # Copiar script
    cp DiskMaster.sh "$install_dir/$script_name"
    
    # Tornar executável
    chmod +x "$install_dir/$script_name"
    
    # Criar link simbólico se não existir
    if [[ ! -L "/usr/bin/$script_name" ]]; then
        ln -sf "$install_dir/$script_name" "/usr/bin/$script_name"
    fi
    
    success "DiskMaster instalado com sucesso!"
}

# Função para criar arquivo de desinstalação
create_uninstaller() {
    local uninstaller="/usr/local/bin/DiskMaster_uninstall"
    
    log "Criando script de desinstalação..."
    
    cat > "$uninstaller" << 'EOF'
#!/bin/bash

# Script de desinstalação para DiskMaster

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

log() {
    echo -e "${BLUE}[UNINSTALL]${NC} $1"
}

success() {
    echo -e "${GREEN}[SUCESSO]${NC} $1"
}

error() {
    echo -e "${RED}[ERRO]${NC} $1" >&2
}

if [[ $EUID -ne 0 ]]; then
    error "Este script precisa ser executado como root (use sudo)"
    exit 1
fi

log "Removendo DiskMaster..."

# Remover arquivos
rm -f /usr/local/bin/DiskMaster
rm -f /usr/bin/DiskMaster
rm -f /usr/local/bin/DiskMaster_uninstall

success "DiskMaster removido com sucesso!"
success "As dependências (zenity, pv, etc.) foram mantidas no sistema"
success "Para removê-las, execute: apt-get remove zenity pv"

EOF
    
    chmod +x "$uninstaller"
    success "Script de desinstalação criado: $uninstaller"
}

# Função para verificar instalação
verify_installation() {
    log "Verificando instalação..."
    
    if command -v DiskMaster &> /dev/null; then
        success "DiskMaster está disponível no PATH"
    else
        error "DiskMaster não foi encontrado no PATH"
        return 1
    fi
    
    if [[ -x "/usr/local/bin/DiskMaster" ]]; then
        success "Arquivo executável encontrado em /usr/local/bin/DiskMaster"
    else
        error "Arquivo executável não encontrado"
        return 1
    fi
    
    if [[ -x "/usr/local/bin/DiskMaster_uninstall" ]]; then
        success "Script de desinstalação encontrado"
    else
        warning "Script de desinstalação não encontrado"
    fi
}

# Função para mostrar informações pós-instalação
show_post_install_info() {
    echo
    success "Instalação concluída com sucesso!"
    echo
    echo "USO:"
    echo "  sudo DiskMaster                    # Executar interface gráfica"
    echo "  sudo DiskMaster --help             # Mostrar ajuda"
    echo "  sudo DiskMaster --check-deps       # Verificar dependências"
    echo
    echo "DESINSTALAÇÃO:"
    echo "  sudo /usr/local/bin/DiskMaster_uninstall"
    echo
    echo "FUNCIONALIDADES:"
    echo "  - Backup completo de discos"
    echo "  - Restauração de discos"
    echo "  - Clonagem de disco para disco"
    echo "  - Criação de imagens de partições"
    echo "  - Interface gráfica intuitiva"
    echo "  - Barra de progresso"
    echo
    warning "IMPORTANTE: Sempre execute DiskMaster como root (sudo)"
    warning "CUIDADO: Operações com dd podem sobrescrever dados permanentemente"
    echo
}

# Função principal
main() {
    echo "=========================================="
    echo "    INSTALADOR DD_ZENITY v1.0"
    echo "=========================================="
    echo
    
    check_root
    check_os
    
    log "Iniciando instalação do DiskMaster..."
    
    install_dependencies
    install_DiskMaster
    create_uninstaller
    
    if verify_installation; then
        show_post_install_info
    else
        error "Falha na verificação da instalação"
        exit 1
    fi
}

# Executar função principal
main "$@"
