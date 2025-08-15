#!/bin/bash

######################################################################################################################
# A proposta desse arquivo é gerar um ambiente de forma padronizado para ser utilizado como base para projetos.      #
# Assim é possivel se manter num padrão de qualidade esperada e tras agilidade na hora de iniciar o setup            #
# de novos projetos. Espero que seja util para quem for utilizar como setup, acredito que com o detalhamento dos     #
# comentarios, é possivel editar caso queiram outras libs instaladas durante o processo como (Django, Pandas, Flask).#
######################################################################################################################

VERMELHO='\e[31m'
VERDE='\e[32m'
AMARELO='\e[33m'
NORMAL='\e[0m'

# --- Configurações Iniciais ---
echo -e "${AMARELO}--- Iniciando a configuração do projeto... ---"

echo """
   __        __                  __      _               
  / /  ___  / _|_ __ ___ _   _  / _\ ___| |_ _   _ _ __  
 / /  / _ \| |_| '__/ _ \ | | | \ \ / _ \ __| | | | '_ \ 
/ /__| (_) |  _| | |  __/ |_| | _\ \  __/ |_| |_| | |_) |
\____/\___/|_| |_|  \___|\__, | \__/\___|\__|\__,_| .__/ 
                         |___/                    |_|    

"""

# Escreva o nome do projeto
read -p "Digite o nome do projeto: " PROJECT_DIR

# Qual a versão do Python
read -p "Digite a versão do Python: " PYTHON_VERSION

# Verifica se os argumentos foram passados
if [ -z "$PROJECT_DIR" ] || [ -z "$PYTHON_VERSION" ]; then
    echo "Erro: O nome do projeto e a versão do Python são obrigatórios."
    echo "Reinicie o script e forneça as informações."
    exit 1
fi

echo -e "${NORMAL}Projeto: $PROJECT_DIR"
echo "Versão do Python: $PYTHON_VERSION"

# Crie o diretório do projeto se ele não existir
if [ ! -d "$PROJECT_DIR" ]; then
  mkdir "$PROJECT_DIR"
  cd "$PROJECT_DIR"
else
  echo -e "${VERMELHO}O diretório '$PROJECT_DIR' já existe. Entrando nele..."
  cd "$PROJECT_DIR"
fi

# --- Configuração do Ambiente ---
echo -e "${NORMAL}--- Configurando a versão do Python... ---"

# Define a versão do Python localmente
if pyenv versions --bare | grep -q "^$PYTHON_VERSION$"; then
  echo -e "${AMARELO}A versão $PYTHON_VERSION do Python já está instalada."
else
  # Se não estiver, instala
  echo -e "${VERDE}Instalando a versão $PYTHON_VERSION do Python..."
  pyenv install "$PYTHON_VERSION"
fi

# Instala o UV (se já não estiver instalado) para garantir que ele possa ser usado
echo -e "${NORMAL}--- Instalando o UV... ---"
pip install uv

# Cria e ativa o ambiente virtual com o UV
echo "--- Criando o ambiente virtual com uv... ---"
uv init
uv venv
source .venv/bin/activate
echo -e "${VERDE}Ambiente virtual criado e ativado.${NORMAL}"

# --- Criação da Estrutura de Arquivos e Diretórios ---
echo "--- Criando a estrutura de diretórios e arquivos... ---"

# Cria os diretórios
mkdir -p src tests docs .github/workflows

# Cria o arquivo de ci
touch .github/workflows/ci.yaml

# Cria o arquivo de dependêncis
touch requirements.txt

# Cria o Dockerfile
touch dockerfile

# Cria o .gitignore
cat << EOF > .gitignore
.env
.venv
__pycache__/
*.pyc
*.log
*.tmp
EOF

# Cria o .env
echo "teste" > .env

# Cria o README.md inicial
echo "# $PROJECT_DIR" > README.md
echo "" >> README.md

# --- Instalação de Dependências e Configuração de Ferramentas ---
echo "--- Adicionando dependências de desenvolvimento e configurando pre-commit... ---"

# Adiciona dependências comuns de projeto 
echo "pytest" >> requirements.txt
echo "mkdocs" >> requirements.txt
echo "mermaid-py" >> requirements.txt
echo "dotenv" >> requirements.txt
echo "pre-commit" >> requirements.txt

# Instala todas as dependências de desenvolvimento com o UV
uv add -r requirements.txt

# Cria o arquivo de configuração do pre-commit (flake8)
cat << EOF > .pre-commit-config.yaml
repos:
  - repo: https://github.com/pre-commit/pre-commit-hooks
    rev: v4.4.0
    hooks:
      - id: trailing-whitespace
      - id: end-of-file-fixer
      - id: check-yaml
      - id: check-added-large-files
  - repo: https://github.com/PyCQA/flake8
    rev: 6.1.0  # Verifique a versão mais recente para o seu projeto
    hooks:
      - id: flake8
EOF

# Instala os hooks do pre-commit
pre-commit install
uv sync

# Inicie o Git e Configurando o Git
echo -e "\n${AMARELO}--- Configurando o Git... ---${NORMAL}"
git config --global user.name "seu_nome"
git config --global user.email "seu_email"
git config --global init.defaultBranch main
git config --global core.editor "code --wait"
git init
git add .
git commit -m "."


echo -e "${Verde}--- Script de configuração concluído com sucesso! ---"
echo "Agora você pode iniciar seu repositório Git, criar o workflow do GitHub Actions e começar a codar."
echo "Para ativar o ambiente virtual novamente, use: source .venv/bin/activate"