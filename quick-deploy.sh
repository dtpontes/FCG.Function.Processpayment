#!/bin/bash

# Script de Deploy Rápido - Apenas código da Function
# Use este script quando você só quer atualizar o código, sem recriar recursos

set -e

# Carregar configurações
if [ -f "deploy-config.sh" ]; then
    source deploy-config.sh
else
    echo "Arquivo deploy-config.sh não encontrado. Usando valores padrão..."
    FUNCTION_APP_NAME="FunctionProcessPayment"
    RESOURCE_GROUP="fcg-games-rg"
fi

log_info() {
    echo -e "\033[0;32m[INFO]\033[0m $1"
}

log_error() {
    echo -e "\033[0;31m[ERROR]\033[0m $1"
}

log_info "?? Deploy Rápido - $FUNCTION_APP_NAME"

# Verificar se estamos no diretório correto
if [ ! -f "FunctionProcessPayment.csproj" ]; then
    log_error "Execute o script no diretório do projeto (onde está o .csproj)"
    exit 1
fi

# Verificar Azure CLI
if ! command -v az &> /dev/null; then
    log_error "Azure CLI não encontrado"
    exit 1
fi

# Verificar login
if ! az account show &> /dev/null; then
    log_info "Fazendo login no Azure..."
    az login
fi

# Verificar Functions Core Tools
if ! command -v func &> /dev/null; then
    log_error "Azure Functions Core Tools não encontrado"
    log_error "Instale com: npm install -g azure-functions-core-tools@4 --unsafe-perm true"
    exit 1
fi

# Build
log_info "Compilando..."
dotnet clean --configuration Release
dotnet build --configuration Release

if [ $? -ne 0 ]; then
    log_error "Erro no build"
    exit 1
fi

# Deploy
log_info "Fazendo deploy do código..."
func azure functionapp publish "$FUNCTION_APP_NAME" --csharp

if [ $? -eq 0 ]; then
    log_info "? Deploy concluído com sucesso!"
    log_info "URL: https://$FUNCTION_APP_NAME.azurewebsites.net"
    log_info "Logs: az functionapp logs tail --name $FUNCTION_APP_NAME --resource-group $RESOURCE_GROUP"
else
    log_error "? Erro no deploy"
    exit 1
fi