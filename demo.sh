#!/bin/bash

# Script de demonstração para DiskMaster
# Mostra as funcionalidades do binário executável

set -e

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m'

# Função para log
log() {
    echo -e "${BLUE}[DEMO]${NC} $1"
}

success() {
    echo -e "${GREEN}[SUCESSO]${NC} $1"
}

error() {
    echo -e "${RED}[ERRO]${NC} $1" >&2
}

warning() {
    echo -e "${YELLOW}[AVISO]${NC} $1"
}

info() {
    echo -e "${CYAN}[INFO]${NC} $1"
}

# Função para mostrar banner
show_banner() {
    clear
    echo -e "${PURPLE}"
    echo "╔══════════════════════════════════════════════════════════════╗"
    echo "║                                                              ║"
    echo "║                    DiskMaster v1.0                          ║"
    echo "║              Interface Gráfica para Operações de Disco      ║"
    echo "║                                                              ║"
    echo "║  🚀 Binário Executável • 🎨 Interface Gráfica • ⚡ Rápido   ║"
    echo "║                                                              ║"
    echo "╚══════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
    echo
}

# Função para verificar se o binário existe
check_binary() {
    if [[ -f "build/DiskMaster" ]]; then
        success "Binário encontrado: build/DiskMaster"
        return 0
    else
        error "Binário não encontrado. Execute: ./build.sh build"
        return 1
    fi
}

# Função para mostrar informações do binário
show_binary_info() {
    log "Informações do binário:"
    echo
    
    if [[ -f "build/DiskMaster" ]]; then
        info "Arquivo: build/DiskMaster"
        info "Tamanho: $(ls -lh build/DiskMaster | awk '{print $5}')"
        info "Permissões: $(ls -l build/DiskMaster | awk '{print $1}')"
        info "Tipo: $(file build/DiskMaster | cut -d: -f2-)"
        echo
    fi
}

# Função para testar funcionalidades
test_functionality() {
    log "Testando funcionalidades do binário..."
    echo
    
    # Teste 1: Help
    info "Teste 1: Exibindo ajuda"
    if ./build/DiskMaster --help &> /dev/null; then
        success "✓ Comando --help funciona"
    else
        error "✗ Comando --help falhou"
    fi
    echo
    
    # Teste 2: Check deps
    info "Teste 2: Verificando dependências"
    if ./build/DiskMaster --check-deps &> /dev/null; then
        success "✓ Comando --check-deps funciona"
    else
        warning "⚠ Comando --check-deps com avisos (dependências podem não estar instaladas)"
    fi
    echo
    
    # Teste 3: Verificar se é executável
    info "Teste 3: Verificando permissões"
    if [[ -x "build/DiskMaster" ]]; then
        success "✓ Binário é executável"
    else
        error "✗ Binário não é executável"
    fi
    echo
}

# Função para mostrar comparação
show_comparison() {
    log "Comparação: Script vs Binário"
    echo
    
    echo -e "${YELLOW}Script (DiskMaster.sh):${NC}"
    echo "  • Interpretado pelo bash"
    echo "  • Requer bash instalado"
    echo "  • Código fonte visível"
    echo "  • Mais lento na execução"
    echo "  • Fácil de modificar"
    echo
    
    echo -e "${GREEN}Binário (build/DiskMaster):${NC}"
    echo "  • Compilado para código nativo"
    echo "  • Não requer bash"
    echo "  • Código compilado (não legível)"
    echo "  • Mais rápido na execução"
    echo "  • Mais profissional"
    echo
}

# Função para mostrar instruções de uso
show_usage_instructions() {
    log "Como usar o DiskMaster:"
    echo
    
    echo -e "${CYAN}1. Executar interface gráfica:${NC}"
    echo "   sudo ./build/DiskMaster"
    echo
    
    echo -e "${CYAN}2. Instalar no sistema:${NC}"
    echo "   sudo cp build/DiskMaster /usr/local/bin/"
    echo "   sudo chmod +x /usr/local/bin/DiskMaster"
    echo "   sudo DiskMaster"
    echo
    
    echo -e "${CYAN}3. Criar pacote de distribuição:${NC}"
    echo "   ./build.sh package"
    echo "   # Arquivo criado: dist/DiskMaster-1.0.tar.gz"
    echo
}

# Função para mostrar funcionalidades
show_features() {
    log "Funcionalidades do DiskMaster:"
    echo
    
    echo -e "${GREEN}🔧 Operações de Disco:${NC}"
    echo "  • Backup completo de discos"
    echo "  • Restauração de discos"
    echo "  • Clonagem de disco para disco"
    echo "  • Criação de imagens de partições"
    echo
    
    echo -e "${GREEN}🎨 Interface Gráfica:${NC}"
    echo "  • Menu intuitivo com zenity"
    echo "  • Seleção de dispositivos"
    echo "  • Escolha de arquivos"
    echo "  • Configuração de parâmetros"
    echo
    
    echo -e "${GREEN}⚡ Recursos Avançados:${NC}"
    echo "  • Barra de progresso em tempo real"
    echo "  • Validação de dispositivos"
    echo "  • Confirmações de segurança"
    echo "  • Verificação de dependências"
    echo
}

# Função para mostrar requisitos
show_requirements() {
    log "Requisitos do sistema:"
    echo
    
    echo -e "${YELLOW}Para execução:${NC}"
    echo "  • Ubuntu/Debian"
    echo "  • Permissões de root"
    echo "  • zenity (interface gráfica)"
    echo "  • dd, lsblk, pv (instalados automaticamente)"
    echo
    
    echo -e "${YELLOW}Para build:${NC}"
    echo "  • shc (Shell Script Compiler)"
    echo "  • gcc (compilador C)"
    echo "  • make (ferramenta de build)"
    echo
}

# Função para mostrar próximos passos
show_next_steps() {
    log "Próximos passos:"
    echo
    
    echo "1. ${CYAN}Testar o binário:${NC}"
    echo "   sudo ./build/DiskMaster"
    echo
    
    echo "2. ${CYAN}Instalar no sistema:${NC}"
    echo "   sudo ./install.sh"
    echo
    
    echo "3. ${CYAN}Criar pacote de distribuição:${NC}"
    echo "   ./build.sh package"
    echo
    
    echo "4. ${CYAN}Verificar instalação:${NC}"
    echo "   ./check_system.sh"
    echo
}

# Função principal
main() {
    show_banner
    
    if ! check_binary; then
        exit 1
    fi
    
    show_binary_info
    test_functionality
    show_comparison
    show_features
    show_requirements
    show_usage_instructions
    show_next_steps
    
    echo -e "${GREEN}🎉 Demonstração concluída!${NC}"
    echo -e "${BLUE}DiskMaster está pronto para uso!${NC}"
    echo
}

# Executar função principal
main "$@"
