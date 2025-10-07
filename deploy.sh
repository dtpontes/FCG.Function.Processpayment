#!/bin/bash

# Script de Deploy para Azure Function - FunctionProcessPayment
# Autor: Sistema de Deploy Automatizado
# Data: $(date +%Y-%m-%d)

set -e  # Exit on any error

# =============================================================================
# CONFIGURAÇÕES - Edite conforme necessário
# =============================================================================

RESOURCE_GROUP="fcg-games-rg"
FUNCTION_APP_NAME="FunctionProcessPayment"
STORAGE_ACCOUNT_NAME="stfcgpayments0310"
SERVICE_BUS_CONNECTION="Endpoint=sb://fcg-games-servicebus.servicebus.windows.net/;SharedAccessKeyName=RootManageSharedAccessKey;SharedAccessKey=83uilbws19wJIBUXcNOqNaDylJ9oFiDEv+ASbHpvwmc="
LOCATION="eastus"
SUBSCRIPTION_ID=""  # Opcional: especifique se tiver múltiplas subscriptions

# Service Bus Queues
INPUT_QUEUE_NAME="payment-processing-queue"
OUTPUT_QUEUE_NAME="response-payment-processing-queue"
SERVICE_BUS_NAMESPACE="fcg-games-servicebus"

# =============================================================================
# FUNÇÕES AUXILIARES
# =============================================================================

log_info() {
    echo -e "\033[0;32m[INFO]\033[0m $1"
}

log_warn() {
    echo -e "\033[0;33m[WARN]\033[0m $1"
}

log_error() {
    echo -e "\033[0;31m[ERROR]\033[0m $1"
}

check_dependencies() {
    log_info "Verificando dependências..."
    
    # Verificar Azure CLI
    if ! command -v az &> /dev/null; then
        log_error "Azure CLI não encontrado. Instale: https://docs.microsoft.com/en-us/cli/azure/install-azure-cli"
        exit 1
    fi
    
    # Verificar Azure Functions Core Tools
    if ! command -v func &> /dev/null; then
        log_error "Azure Functions Core Tools não encontrado. Instale: npm install -g azure-functions-core-tools@4 --unsafe-perm true"
        exit 1
    fi
    
    # Verificar .NET SDK
    if ! command -v dotnet &> /dev/null; then
        log_error ".NET SDK não encontrado. Instale: https://dotnet.microsoft.com/download"
        exit 1
    fi
    
    log_info "Todas as dependências encontradas ?"
}

login_azure() {
    log_info "Verificando login no Azure..."
    
    # Verificar se já está logado
    if ! az account show &> /dev/null; then
        log_info "Fazendo login no Azure..."
        az login
    else
        log_info "Já logado no Azure ?"
    fi
    
    # Definir subscription se especificada
    if [ ! -z "$SUBSCRIPTION_ID" ]; then
        log_info "Definindo subscription: $SUBSCRIPTION_ID"
        az account set --subscription "$SUBSCRIPTION_ID"
    fi
    
    # Mostrar conta atual
    CURRENT_ACCOUNT=$(az account show --query "name" -o tsv)
    log_info "Conta atual: $CURRENT_ACCOUNT"
}

create_resource_group() {
    log_info "Verificando Resource Group: $RESOURCE_GROUP"
    
    if ! az group show --name "$RESOURCE_GROUP" &> /dev/null; then
        log_info "Criando Resource Group: $RESOURCE_GROUP"
        az group create --name "$RESOURCE_GROUP" --location "$LOCATION"
        log_info "Resource Group criado ?"
    else
        log_info "Resource Group já existe ?"
    fi
}

create_storage_account() {
    log_info "Verificando Storage Account: $STORAGE_ACCOUNT_NAME"
    
    if ! az storage account show --name "$STORAGE_ACCOUNT_NAME" --resource-group "$RESOURCE_GROUP" &> /dev/null; then
        log_info "Criando Storage Account: $STORAGE_ACCOUNT_NAME"
        az storage account create \
            --name "$STORAGE_ACCOUNT_NAME" \
            --location "$LOCATION" \
            --resource-group "$RESOURCE_GROUP" \
            --sku Standard_LRS \
            --kind Storage
        log_info "Storage Account criada ?"
    else
        log_info "Storage Account já existe ?"
    fi
}

create_function_app() {
    log_info "Verificando Function App: $FUNCTION_APP_NAME"
    
    if ! az functionapp show --name "$FUNCTION_APP_NAME" --resource-group "$RESOURCE_GROUP" &> /dev/null; then
        log_info "Criando Function App: $FUNCTION_APP_NAME"
        az functionapp create \
            --resource-group "$RESOURCE_GROUP" \
            --consumption-plan-location "$LOCATION" \
            --runtime dotnet-isolated \
            --runtime-version 8.0 \
            --functions-version 4 \
            --name "$FUNCTION_APP_NAME" \
            --storage-account "$STORAGE_ACCOUNT_NAME" \
            --disable-app-insights false
        log_info "Function App criada ?"
    else
        log_info "Function App já existe ?"
    fi
}

configure_app_settings() {
    log_info "Configurando Application Settings..."
    
    az functionapp config appsettings set \
        --name "$FUNCTION_APP_NAME" \
        --resource-group "$RESOURCE_GROUP" \
        --settings "ServiceBusConnection=$SERVICE_BUS_CONNECTION" \
        --output none
    
    log_info "Application Settings configuradas ?"
}

create_service_bus_queues() {
    log_info "Verificando filas do Service Bus..."
    
    # Verificar se as filas existem
    if ! az servicebus queue show --resource-group "$RESOURCE_GROUP" --namespace-name "$SERVICE_BUS_NAMESPACE" --name "$INPUT_QUEUE_NAME" &> /dev/null; then
        log_info "Criando fila: $INPUT_QUEUE_NAME"
        az servicebus queue create \
            --resource-group "$RESOURCE_GROUP" \
            --namespace-name "$SERVICE_BUS_NAMESPACE" \
            --name "$INPUT_QUEUE_NAME"
    else
        log_info "Fila $INPUT_QUEUE_NAME já existe ?"
    fi
    
    if ! az servicebus queue show --resource-group "$RESOURCE_GROUP" --namespace-name "$SERVICE_BUS_NAMESPACE" --name "$OUTPUT_QUEUE_NAME" &> /dev/null; then
        log_info "Criando fila: $OUTPUT_QUEUE_NAME"
        az servicebus queue create \
            --resource-group "$RESOURCE_GROUP" \
            --namespace-name "$SERVICE_BUS_NAMESPACE" \
            --name "$OUTPUT_QUEUE_NAME"
    else
        log_info "Fila $OUTPUT_QUEUE_NAME já existe ?"
    fi
    
    log_info "Filas do Service Bus verificadas ?"
}

build_function() {
    log_info "Compilando a Function..."
    
    # Verificar se estamos no diretório correto
    if [ ! -f "FunctionProcessPayment.csproj" ]; then
        log_error "Arquivo FunctionProcessPayment.csproj não encontrado. Execute o script no diretório do projeto."
        exit 1
    fi
    
    # Limpar build anterior
    dotnet clean --configuration Release
    
    # Build do projeto
    dotnet build --configuration Release --no-restore
    
    if [ $? -eq 0 ]; then
        log_info "Build concluído com sucesso ?"
    else
        log_error "Erro no build do projeto"
        exit 1
    fi
}

deploy_function() {
    log_info "Fazendo deploy da Function para Azure..."
    
    # Deploy usando Azure Functions Core Tools
    func azure functionapp publish "$FUNCTION_APP_NAME" --csharp
    
    if [ $? -eq 0 ]; then
        log_info "Deploy concluído com sucesso ?"
    else
        log_error "Erro no deploy da Function"
        exit 1
    fi
}

verify_deployment() {
    log_info "Verificando deployment..."
    
    # Aguardar um pouco para o deployment se estabilizar
    sleep 10
    
    # Verificar se a function está rodando
    FUNCTION_STATUS=$(az functionapp show --name "$FUNCTION_APP_NAME" --resource-group "$RESOURCE_GROUP" --query "state" -o tsv)
    
    if [ "$FUNCTION_STATUS" = "Running" ]; then
        log_info "Function App está rodando ?"
    else
        log_warn "Function App não está rodando. Status: $FUNCTION_STATUS"
    fi
    
    # Mostrar URL da function
    FUNCTION_URL="https://$FUNCTION_APP_NAME.azurewebsites.net"
    log_info "URL da Function: $FUNCTION_URL"
    
    # Mostrar logs recentes
    log_info "Logs recentes da Function:"
    az functionapp logs tail --name "$FUNCTION_APP_NAME" --resource-group "$RESOURCE_GROUP" --timeout 30 &
    LOGS_PID=$!
    sleep 5
    kill $LOGS_PID 2>/dev/null || true
}

show_summary() {
    log_info "============================================================================="
    log_info "DEPLOY CONCLUÍDO COM SUCESSO!"
    log_info "============================================================================="
    echo "Function App: $FUNCTION_APP_NAME"
    echo "Resource Group: $RESOURCE_GROUP"
    echo "URL: https://$FUNCTION_APP_NAME.azurewebsites.net"
    echo "Storage Account: $STORAGE_ACCOUNT_NAME"
    echo "Service Bus Namespace: $SERVICE_BUS_NAMESPACE"
    echo "Input Queue: $INPUT_QUEUE_NAME"
    echo "Output Queue: $OUTPUT_QUEUE_NAME"
    log_info "============================================================================="
    log_info "Para monitorar logs: az functionapp logs tail --name $FUNCTION_APP_NAME --resource-group $RESOURCE_GROUP"
    log_info "Para testar, envie uma mensagem para a fila: $INPUT_QUEUE_NAME"
}

# =============================================================================
# EXECUÇÃO PRINCIPAL
# =============================================================================

main() {
    log_info "Iniciando deploy da Azure Function: $FUNCTION_APP_NAME"
    log_info "Target: $RESOURCE_GROUP @ $LOCATION"
    
    check_dependencies
    login_azure
    create_resource_group
    create_storage_account
    create_service_bus_queues
    create_function_app
    configure_app_settings
    build_function
    deploy_function
    verify_deployment
    show_summary
    
    log_info "Deploy finalizado! ??"
}

# Verificar se script está sendo executado diretamente
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi