# =============================================================================
# CONFIGURAÇÕES DE DEPLOY - FunctionProcessPayment
# =============================================================================
# Este arquivo contém todas as configurações necessárias para o deploy
# Edite os valores conforme seu ambiente Azure

# Configurações do Azure
export RESOURCE_GROUP="fcg-games-rg"
export LOCATION="eastus"
export SUBSCRIPTION_ID=""  # Deixe vazio para usar a subscription padrão

# Configurações da Function App
export FUNCTION_APP_NAME="FunctionProcessPayment"
export STORAGE_ACCOUNT_NAME="stfcgpayments0310"

# Configurações do Service Bus
export SERVICE_BUS_NAMESPACE="fcg-games-servicebus"
export SERVICE_BUS_CONNECTION="Endpoint=sb://fcg-games-servicebus.servicebus.windows.net/;SharedAccessKeyName=RootManageSharedAccessKey;SharedAccessKey=83uilbws19wJIBUXcNOqNaDylJ9oFiDEv+ASbHpvwmc="

# Nomes das filas
export INPUT_QUEUE_NAME="payment-processing-queue"
export OUTPUT_QUEUE_NAME="response-payment-processing-queue"

# Configurações de Build
export BUILD_CONFIGURATION="Release"
export DOTNET_TARGET_FRAMEWORK="net8.0"

# Configurações de Deploy
export FUNCTIONS_VERSION="4"
export RUNTIME_VERSION="8.0"
export RUNTIME="dotnet-isolated"

# =============================================================================
# INSTRUÇÕES DE USO
# =============================================================================
# 1. Edite as configurações acima conforme seu ambiente
# 2. Execute: source deploy-config.sh
# 3. Execute: ./deploy.sh
# 
# OU
# 
# Execute diretamente: ./deploy.sh (o script carregará este arquivo automaticamente)