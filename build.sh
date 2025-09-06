#!/bin/bash

# Script de build para DiskMaster
# Gera binário executável usando shc (Shell Script Compiler)

set -e

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log() {
    echo -e "${BLUE}[BUILD]${NC} $1"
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

# Função para verificar dependências de build
check_build_deps() {
    log "Verificando dependências de build..."
    
    local missing_deps=()
    
    if ! command -v shc &> /dev/null; then
        missing_deps+=("shc")
    fi
    
    if ! command -v gcc &> /dev/null; then
        missing_deps+=("gcc")
    fi
    
    if [[ ${#missing_deps[@]} -gt 0 ]]; then
        error "Dependências de build faltando: ${missing_deps[*]}"
        log "Instalando dependências..."
        
        if command -v apt-get &> /dev/null; then
            sudo apt-get update
            sudo apt-get install -y shc gcc
        elif command -v yum &> /dev/null; then
            sudo yum install -y shc gcc
        elif command -v dnf &> /dev/null; then
            sudo dnf install -y shc gcc
        else
            error "Gerenciador de pacotes não suportado"
            exit 1
        fi
    fi
    
    success "Dependências de build verificadas!"
}

# Função para criar binário
create_binary() {
    local source_script="DiskMaster.sh"
    local binary_name="DiskMaster"
    local build_dir="build"
    
    log "Criando diretório de build..."
    mkdir -p "$build_dir"
    
    log "Compilando $source_script para binário..."
    
    # Compilar usando shc
    shc -f "$source_script" -o "$build_dir/$binary_name"
    
    if [[ -f "$build_dir/$binary_name" ]]; then
        success "Binário criado: $build_dir/$binary_name"
        
        # Tornar executável
        chmod +x "$build_dir/$binary_name"
        
        # Mostrar informações do binário
        log "Informações do binário:"
        ls -lh "$build_dir/$binary_name"
        file "$build_dir/$binary_name"
        
        return 0
    else
        error "Falha ao criar binário"
        return 1
    fi
}

# Função para criar pacote de distribuição
create_package() {
    local package_name="DiskMaster-1.0"
    local package_dir="dist/$package_name"
    
    log "Criando pacote de distribuição..."
    
    # Criar estrutura do pacote
    mkdir -p "$package_dir/bin"
    mkdir -p "$package_dir/scripts"
    mkdir -p "$package_dir/docs"
    
    # Copiar arquivos
    cp "build/DiskMaster" "$package_dir/bin/"
    cp "install.sh" "$package_dir/scripts/"
    cp "check_system.sh" "$package_dir/scripts/"
    cp "Makefile" "$package_dir/"
    cp "README.md" "$package_dir/docs/"
    
    # Criar script de instalação do pacote
    cat > "$package_dir/install.sh" << 'EOF'
#!/bin/bash

# Instalador do pacote DiskMaster

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

log() {
    echo -e "${BLUE}[INSTALL]${NC} $1"
}

success() {
    echo -e "${GREEN}[SUCESSO]${NC} $1"
}

error() {
    echo -e "${RED}[ERRO]${NC} $1" >&2
}

if [[ $EUID -ne 0 ]]; then
    error "Execute como root: sudo ./install.sh"
    exit 1
fi

log "Instalando DiskMaster..."

# Instalar binário
cp bin/DiskMaster /usr/local/bin/
chmod +x /usr/local/bin/DiskMaster

# Criar link simbólico
ln -sf /usr/local/bin/DiskMaster /usr/bin/DiskMaster

# Instalar dependências
apt-get update
apt-get install -y zenity coreutils util-linux pv

success "DiskMaster instalado com sucesso!"
success "Execute: sudo DiskMaster"

EOF
    
    chmod +x "$package_dir/install.sh"
    
    # Criar arquivo de desinstalação
    cat > "$package_dir/uninstall.sh" << 'EOF'
#!/bin/bash

# Desinstalador do DiskMaster

set -e

if [[ $EUID -ne 0 ]]; then
    echo "Execute como root: sudo ./uninstall.sh"
    exit 1
fi

echo "Removendo DiskMaster..."
rm -f /usr/local/bin/DiskMaster
rm -f /usr/bin/DiskMaster
echo "DiskMaster removido com sucesso!"

EOF
    
    chmod +x "$package_dir/uninstall.sh"
    
    # Criar README do pacote
    cat > "$package_dir/README.txt" << 'EOF'
DiskMaster v1.0 - Interface Gráfica para Operações de Disco

INSTALAÇÃO:
    sudo ./install.sh

USO:
    sudo DiskMaster

DESINSTALAÇÃO:
    sudo ./uninstall.sh

FUNCIONALIDADES:
- Backup completo de discos
- Restauração de discos
- Clonagem de disco para disco
- Criação de imagens de partições
- Interface gráfica intuitiva
- Barra de progresso em tempo real

REQUISITOS:
- Ubuntu/Debian
- Permissões de root
- zenity, dd, lsblk, pv

Desenvolvido com ❤️ para facilitar operações de disco no Linux
EOF
    
    success "Pacote criado: $package_dir"
    
    # Criar arquivo tar.gz
    cd dist
    tar -czf "${package_name}.tar.gz" "$package_name"
    cd ..
    
    success "Pacote comprimido: dist/${package_name}.tar.gz"
}

# Função para testar binário
test_binary() {
    local binary_path="build/DiskMaster"
    
    if [[ ! -f "$binary_path" ]]; then
        error "Binário não encontrado: $binary_path"
        return 1
    fi
    
    log "Testando binário..."
    
    # Testar help
    if "$binary_path" --help &> /dev/null; then
        success "Teste --help: OK"
    else
        error "Teste --help: FALHOU"
    fi
    
    # Testar check-deps
    if "$binary_path" --check-deps &> /dev/null; then
        success "Teste --check-deps: OK"
    else
        warning "Teste --check-deps: Aviso (dependências podem não estar instaladas)"
    fi
    
    success "Testes do binário concluídos!"
}

# Função para limpar build
clean_build() {
    log "Limpando arquivos de build..."
    
    rm -rf build/
    rm -rf dist/
    
    success "Build limpo!"
}

# Função para mostrar ajuda
show_help() {
    cat << EOF
DiskMaster Build Script

USO:
    ./build.sh [OPÇÕES]

OPÇÕES:
    build           Criar binário executável
    package         Criar pacote de distribuição
    test            Testar binário
    clean           Limpar arquivos de build
    all             Executar build completo
    help            Mostrar esta ajuda

EXEMPLOS:
    ./build.sh build
    ./build.sh package
    ./build.sh all
    ./build.sh clean

EOF
}

# Função principal
main() {
    case "${1:-all}" in
        build)
            check_build_deps
            create_binary
            ;;
        package)
            create_binary
            create_package
            ;;
        test)
            test_binary
            ;;
        clean)
            clean_build
            ;;
        all)
            check_build_deps
            create_binary
            test_binary
            create_package
            ;;
        help|--help|-h)
            show_help
            ;;
        *)
            error "Opção desconhecida: $1"
            show_help
            exit 1
            ;;
    esac
}

# Executar função principal
main "$@"
