# DiskMaster

Interface gráfica profissional para operações de disco no Ubuntu, com binário executável, instalação automatizada de dependências e validações de segurança.

## 🚀 Características

- **Binário Executável**: Compilado para máxima performance e portabilidade
- **Interface Gráfica Intuitiva**: Usa `zenity` para uma experiência visual amigável
- **Instalação Automatizada**: Instala todas as dependências necessárias automaticamente
- **Operações Seguras**: Validações de dispositivos e confirmações antes de operações destrutivas
- **Barra de Progresso**: Mostra progresso em tempo real usando `pv`
- **Múltiplas Operações**: Backup, restauração, clonagem e criação de imagens
- **Verificação de Sistema**: Scripts para verificar dependências e instalação
- **Pacote de Distribuição**: Arquivo tar.gz pronto para distribuição

## 📋 Funcionalidades

### Operações Disponíveis
- **Backup de Disco Completo**: Cria imagem completa de um disco
- **Restauração de Disco**: Restaura disco a partir de arquivo de imagem
- **Clonagem de Disco**: Clona disco diretamente para outro disco
- **Imagem de Partição**: Cria imagem de uma partição específica
- **Listagem de Dispositivos**: Mostra todos os dispositivos disponíveis

### Recursos de Segurança
- Verificação de permissões de root
- Validação de existência de dispositivos
- Confirmações antes de operações destrutivas
- Verificação de espaço em disco
- Validação de arquivos de entrada

## 🛠️ Instalação

### Instalação do Binário (Recomendado)
```bash
# Gerar binário executável
./build.sh build

# Instalar binário
sudo ./build.sh package
```

### Instalação Rápida (Script)
```bash
# Tornar scripts executáveis
chmod +x *.sh

# Instalar DiskMaster
sudo ./install.sh
```

### Instalação com Makefile
```bash
# Instalar
sudo make install

# Verificar instalação
make check-install

# Verificar dependências
make check-deps
```

### Instalação Manual
```bash
# 1. Tornar executável
chmod +x dd_zenity.sh

# 2. Instalar dependências
sudo ./dd_zenity.sh --install

# 3. Copiar para sistema
sudo cp dd_zenity.sh /usr/local/bin/dd_zenity
sudo chmod +x /usr/local/bin/dd_zenity
```

## 🎯 Uso

### Executar Interface Gráfica
```bash
sudo DiskMaster
```

### Verificar Dependências
```bash
sudo DiskMaster --check-deps
```

### Mostrar Ajuda
```bash
DiskMaster --help
```

### Verificar Sistema
```bash
./check_system.sh
```

## 📁 Estrutura do Projeto

```
DiskMaster/
├── DiskMaster.sh         # Script principal com interface zenity
├── build.sh              # Script para gerar binário executável
├── install.sh            # Script de instalação automatizada
├── check_system.sh       # Script de verificação de sistema
├── Makefile              # Makefile para facilitar uso
├── build/                # Diretório com binário compilado
├── dist/                 # Diretório com pacotes de distribuição
└── README.md             # Este arquivo
```

## 🔧 Dependências

### Para Execução
O script instala automaticamente as seguintes dependências:

- **zenity**: Interface gráfica
- **coreutils**: Comando `dd`
- **util-linux**: Comando `lsblk`
- **pv**: Barra de progresso (Pipe Viewer)

### Para Build (Compilação)
Para gerar o binário executável, são necessárias:

- **shc**: Shell Script Compiler
- **gcc**: Compilador C
- **make**: Ferramenta de build

## 📦 Binário Executável

### Vantagens do Binário
- **Performance**: Execução mais rápida que script interpretado
- **Portabilidade**: Funciona em sistemas sem dependências de shell
- **Segurança**: Código compilado, mais difícil de modificar
- **Profissional**: Aparência mais profissional para distribuição

### Gerar Binário
```bash
# Instalar dependências de build
sudo apt-get install shc gcc

# Gerar binário
./build.sh build

# Criar pacote de distribuição
./build.sh package
```

### Usar Binário
```bash
# Executar binário diretamente
sudo ./build/DiskMaster

# Ou instalar no sistema
sudo cp build/DiskMaster /usr/local/bin/
sudo chmod +x /usr/local/bin/DiskMaster
```

## ⚠️ Avisos Importantes

### Segurança
- **SEMPRE execute como root**: `sudo DiskMaster`
- **Operações destrutivas**: O `dd` pode sobrescrever dados permanentemente
- **Verifique dispositivos**: Confirme sempre o dispositivo correto antes de operar
- **Backup importante**: Faça backup de dados importantes antes de usar

### Requisitos do Sistema
- Ubuntu/Debian (testado)
- Permissões de root
- Espaço em disco suficiente
- Dispositivos de armazenamento funcionais

## 🚀 Exemplos de Uso

### 1. Backup de Disco
```bash
sudo DiskMaster
# Selecione: "Backup de disco completo"
# Escolha o dispositivo origem
# Escolha o local para salvar a imagem
# Configure o tamanho do bloco (ex: 4M)
```

### 2. Restauração de Disco
```bash
sudo DiskMaster
# Selecione: "Restaurar disco de arquivo"
# Escolha o arquivo de imagem
# Escolha o dispositivo destino
# Confirme a operação
```

### 3. Clonagem de Disco
```bash
sudo DiskMaster
# Selecione: "Clonar disco para disco"
# Escolha o dispositivo origem
# Escolha o dispositivo destino
# Confirme a operação
```

## 🔍 Verificação e Manutenção

### Verificar Instalação
```bash
# Verificar se está instalado
which dd_zenity

# Verificar arquivos
ls -la /usr/local/bin/dd_zenity*

# Verificar dependências
sudo DiskMaster --check-deps
```

### Verificar Sistema
```bash
# Verificação completa do sistema
./check_system.sh
```

### Desinstalar
```bash
# Usando script de desinstalação
sudo /usr/local/bin/dd_zenity_uninstall

# Ou usando Makefile
sudo make uninstall
```

## 🐛 Solução de Problemas

### Problema: "zenity não encontrado"
```bash
sudo apt-get update
sudo apt-get install zenity
```

### Problema: "Permissão negada"
```bash
# Execute como root
sudo DiskMaster
```

### Problema: "Dispositivo não encontrado"
```bash
# Verificar dispositivos disponíveis
lsblk

# Verificar permissões
sudo ls -la /dev/sd*
```

### Problema: "Espaço insuficiente"
```bash
# Verificar espaço em disco
df -h

# Limpar espaço se necessário
sudo apt-get clean
sudo apt-get autoremove
```

## 📝 Logs e Debug

### Verificar Logs
```bash
# Executar com debug
bash -x dd_zenity.sh --help

# Verificar saída do dd
sudo DiskMaster 2>&1 | tee dd_zenity.log
```

## 🤝 Contribuição

Para contribuir com o projeto:

1. Faça um fork do repositório
2. Crie uma branch para sua feature
3. Faça suas alterações
4. Teste extensivamente
5. Envie um pull request

## 📄 Licença

Este projeto está sob a licença MIT. Veja o arquivo LICENSE para mais detalhes.

## ⚡ Performance

### Tamanhos de Bloco Recomendados
- **SSD**: 4M ou 8M
- **HDD**: 1M ou 4M
- **USB**: 512K ou 1M
- **Rede**: 64K ou 128K

### Otimizações
- Use `pv` para monitorar progresso
- Ajuste o tamanho do bloco conforme o dispositivo
- Monitore o uso de CPU e memória durante operações longas

## 🔗 Links Úteis

- [Documentação do dd](https://man7.org/linux/man-pages/man1/dd.1.html)
- [Documentação do zenity](https://help.gnome.org/users/zenity/)
- [Documentação do pv](https://manpages.ubuntu.com/manpages/pv.1.html)

---

**Desenvolvido com ❤️ para facilitar o uso do comando dd no Ubuntu**