# Makefile para DiskMaster
# Autor: DiskMaster Team
# Versão: 1.0

.PHONY: all install uninstall check-deps clean help test build package demo

# Variáveis
SCRIPT_NAME = DiskMaster
INSTALL_DIR = /usr/local/bin
BIN_DIR = /usr/bin

all: help

# Instalar DiskMaster
install:
	@echo "Instalando DiskMaster..."
	@sudo ./install.sh

# Desinstalar DiskMaster
uninstall:
	@echo "Desinstalando DiskMaster..."
	@sudo /usr/local/bin/DiskMaster_uninstall

# Verificar dependências
check-deps:
	@echo "Verificando dependências..."
	@sudo ./DiskMaster.sh --check-deps

# Verificar instalação
check-install:
	@echo "Verificando instalação..."
	@which DiskMaster || echo "DiskMaster não encontrado no PATH"
	@ls -la /usr/local/bin/DiskMaster || echo "Arquivo não encontrado"
	@ls -la /usr/local/bin/DiskMaster_uninstall || echo "Script de desinstalação não encontrado"

# Tornar script executável
make-executable:
	@echo "Tornando scripts executáveis..."
	@chmod +x DiskMaster.sh
	@chmod +x install.sh

# Testar script (sem executar operações reais)
test:
	@echo "Testando script..."
	@./DiskMaster.sh --help
	@./DiskMaster.sh --check-deps

# Gerar binário executável
build:
	@echo "Gerando binário executável..."
	@./build.sh build

# Criar pacote de distribuição
package:
	@echo "Criando pacote de distribuição..."
	@./build.sh package

# Executar demonstração
demo:
	@echo "Executando demonstração..."
	@./demo.sh

# Limpar arquivos temporários
clean:
	@echo "Limpando arquivos temporários..."
	@find . -name "*.tmp" -delete
	@find . -name "*.log" -delete

# Mostrar ajuda
help:
	@echo "DiskMaster - Makefile"
	@echo ""
	@echo "Comandos disponíveis:"
	@echo "  make install        - Instalar DiskMaster no sistema"
	@echo "  make uninstall      - Remover DiskMaster do sistema"
	@echo "  make check-deps     - Verificar dependências"
	@echo "  make check-install  - Verificar instalação"
	@echo "  make make-executable- Tornar scripts executáveis"
	@echo "  make test           - Testar script"
	@echo "  make build          - Gerar binário executável"
	@echo "  make package        - Criar pacote de distribuição"
	@echo "  make demo           - Executar demonstração"
	@echo "  make clean          - Limpar arquivos temporários"
	@echo "  make help           - Mostrar esta ajuda"
	@echo ""
	@echo "Uso rápido:"
	@echo "  make build          # Gerar binário"
	@echo "  sudo make install   # Instalar"
	@echo "  sudo DiskMaster     # Executar"
	@echo "  make demo           # Demonstração"
	@echo "  sudo make uninstall # Desinstalar"
