# Deploy da Azure Function - FunctionProcessPayment

Este projeto contém scripts para deploy automatizado da Azure Function no Azure.

## ?? Pré-requisitos

1. **Azure CLI** - [Instalar](https://docs.microsoft.com/en-us/cli/azure/install-azure-cli)
2. **Azure Functions Core Tools** - `npm install -g azure-functions-core-tools@4 --unsafe-perm true`
3. **NET SDK 8.0** - [Instalar](https://dotnet.microsoft.com/download)

## ?? Como usar

### Deploy Completo (primeira vez)

```bash
# 1. Dar permissão de execução (Linux/Mac)
chmod +x deploy.sh

# 2. Editar configurações se necessário
nano deploy-config.sh

# 3. Executar deploy completo
./deploy.sh
```

### Deploy Rápido (apenas código)

```bash
# Para atualizações de código apenas
chmod +x quick-deploy.sh
./quick-deploy.sh
```

### Windows (PowerShell)

```powershell
# Executar com Git Bash ou WSL
# Ou usar o Azure CLI diretamente:
func azure functionapp publish FunctionProcessPayment --csharp
```

## ?? Arquivos de Deploy

- `deploy.sh` - Script completo de deploy (cria recursos + deploy código)
- `quick-deploy.sh` - Deploy rápido (apenas código)
- `deploy-config.sh` - Configurações do deploy
- `deployment-template.json` - Template ARM (opcional)

## ?? Configurações

Edite o arquivo `deploy-config.sh` para personalizar:

```bash
# Seus recursos Azure
RESOURCE_GROUP="fcg-games-rg"
FUNCTION_APP_NAME="FunctionProcessPayment"
STORAGE_ACCOUNT_NAME="stfcgpayments0310"
SERVICE_BUS_CONNECTION="sua-connection-string"
```

## ??? O que o deploy faz

### Deploy Completo (`deploy.sh`)
1. ? Verifica dependências (Azure CLI, func, dotnet)
2. ? Faz login no Azure
3. ? Cria Resource Group (se não existir)
4. ? Cria Storage Account (se não existir)
5. ? Cria filas do Service Bus (se não existirem)
6. ? Cria Function App (se não existir)
7. ? Configura Application Settings
8. ? Compila o projeto (.NET)
9. ? Faz deploy do código
10. ? Verifica se está funcionando

### Deploy Rápido (`quick-deploy.sh`)
1. ? Compila o projeto
2. ? Faz deploy do código
3. ? Mostra status

## ?? Monitoramento

```bash
# Ver logs em tempo real
az functionapp logs tail --name FunctionProcessPayment --resource-group fcg-games-rg

# Ver status da function
az functionapp show --name FunctionProcessPayment --resource-group fcg-games-rg --query "state"

# Testar enviando mensagem para a fila
# Use o Azure Portal ou Service Bus Explorer
```

## ??? Troubleshooting

### Erro: "Function App já existe"
- Normal, o script detecta e usa o existente

### Erro: "Azure CLI não encontrado"
```bash
# Ubuntu/Debian
curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash

# Windows
# Baixar de: https://aka.ms/installazurecliwindows
```

### Erro: "Functions Core Tools não encontrado"
```bash
npm install -g azure-functions-core-tools@4 --unsafe-perm true
```

### Erro: ".NET SDK não encontrado"
- Instalar .NET 8.0 SDK de: https://dotnet.microsoft.com/download

### Erro de permissão (Linux/Mac)
```bash
chmod +x deploy.sh quick-deploy.sh
```

## ?? Estrutura do Projeto

```
FunctionProcessPayment/
??? Function1.cs                  # Código principal da function
??? PaymentMessage.cs             # Modelo de entrada
??? PaymentStatusResponse.cs      # Modelo de resposta
??? PaymentProcessingResponse.cs  # Modelo de processamento
??? local.settings.json          # Configurações locais
??? FunctionProcessPayment.csproj # Projeto .NET
??? deploy.sh                    # Script de deploy completo
??? quick-deploy.sh              # Script de deploy rápido
??? deploy-config.sh             # Configurações
??? README-deploy.md             # Esta documentação
```

## ?? Links Úteis

- [Azure Functions Documentation](https://docs.microsoft.com/en-us/azure/azure-functions/)
- [Azure CLI Documentation](https://docs.microsoft.com/en-us/cli/azure/)
- [Service Bus Documentation](https://docs.microsoft.com/en-us/azure/service-bus-messaging/)

## ?? Notas

- A Function usa .NET 8.0 (isolated worker)
- Plano de Consumption (pay-per-use)
- Application Insights habilitado para monitoramento
- Service Bus queues: `payment-processing-queue` (input) e `response-payment-processing-queue` (output)
- Delay de 20 segundos antes de enviar resposta
- Status aleatório: "Approved", "Reproved", "Canceled"