using System;
using System.Collections.Generic;
using System.Text;
using System.Text.Json;
using System.Threading.Tasks;
using Azure.Messaging.ServiceBus;
using Microsoft.Azure.Functions.Worker;
using Microsoft.Extensions.Logging;

namespace FunctionProcessPayment;

public class Function1
{
    private readonly ILogger<Function1> _logger;

    public Function1(ILogger<Function1> logger)
    {
        _logger = logger;
    }

    [Function(nameof(Function1))]
    public async Task Run(
        [ServiceBusTrigger("payment-processing-queue", Connection = "ServiceBusConnection")]
        ServiceBusReceivedMessage message,
        ServiceBusMessageActions messageActions)
    {
        _logger.LogInformation("Message ID: {id}", message.MessageId);
        _logger.LogInformation("Message Body: {body}", message.Body);
        _logger.LogInformation("Message Content-Type: {contentType}", message.ContentType);

        try
        {
            // Deserialize the payment message
            var messageBody = message.Body.ToString();
            var paymentMessage = JsonSerializer.Deserialize<PaymentMessage>(messageBody, new JsonSerializerOptions
            {
                PropertyNameCaseInsensitive = true
            });

            if (paymentMessage == null)
            {
                throw new InvalidOperationException("Failed to deserialize payment message");
            }

            _logger.LogInformation("Processing payment - TransactionId: {transactionId}, PaymentId: {paymentId}, Action: {action}, Amount: {amount}", 
                paymentMessage.TransactionId, paymentMessage.PaymentId, paymentMessage.Action, paymentMessage.Amount);

            // Process the payment based on the action
            var processingResult = await ProcessPayment(paymentMessage);

            // Create response message
            var responseMessage = new PaymentProcessingResponse
            {
                OriginalMessageId = message.MessageId,
                TransactionId = paymentMessage.TransactionId,
                PaymentId = paymentMessage.PaymentId,
                ProcessedAt = DateTime.UtcNow,
                Status = paymentMessage.Status,
                Message = processingResult.Message,
                ProcessedAction = paymentMessage.Action,
                ProcessedAmount = paymentMessage.Amount,
                ProcessingDetails = processingResult.Details
            };

            // Send response to response queue
            await SendResponseMessage(responseMessage);

            // Complete the message
            await messageActions.CompleteMessageAsync(message);
            
            _logger.LogInformation("Payment processing completed for TransactionId: {transactionId}, PaymentId: {paymentId}", 
                paymentMessage.TransactionId, paymentMessage.PaymentId);
        }
        catch (JsonException jsonEx)
        {
            _logger.LogError(jsonEx, "Error deserializing payment message {messageId}", message.MessageId);
            await HandleProcessingError(message, messageActions, "DESERIALIZATION_ERROR", jsonEx.Message);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error processing payment for message {messageId}", message.MessageId);
            await HandleProcessingError(message, messageActions, "PROCESSING_ERROR", ex.Message);
        }
    }

    private async Task<(bool Success, string Message, string? Details)> ProcessPayment(PaymentMessage paymentMessage)
    {
        _logger.LogInformation("Processing payment action: {action} for TransactionId: {transactionId}", 
            paymentMessage.Action, paymentMessage.TransactionId);

        try
        {
            // Process different payment actions
            return paymentMessage.Action.ToUpper() switch
            {
                "CREATE" => await ProcessCreatePayment(paymentMessage),
                "UPDATE" => await ProcessUpdatePayment(paymentMessage),
                "APPROVE" => await ProcessApprovePayment(paymentMessage),
                "REPROVE" => await ProcessReprovePayment(paymentMessage),
                "CANCEL" => await ProcessCancelPayment(paymentMessage),
                _ => (false, $"Unknown payment action: {paymentMessage.Action}", null)
            };
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error in ProcessPayment for action {action}, TransactionId: {transactionId}", 
                paymentMessage.Action, paymentMessage.TransactionId);
            return (false, $"Processing failed: {ex.Message}", ex.StackTrace);
        }
    }

    private async Task<(bool Success, string Message, string? Details)> ProcessCreatePayment(PaymentMessage paymentMessage)
    {
        _logger.LogInformation("Creating payment for TransactionId: {transactionId}, Amount: {amount}", 
            paymentMessage.TransactionId, paymentMessage.Amount);

        // Add your payment creation logic here
        await Task.Delay(100); // Simulate processing time

        return (true, "Payment created successfully", $"Created payment for amount {paymentMessage.Amount:C}");
    }

    private async Task<(bool Success, string Message, string? Details)> ProcessUpdatePayment(PaymentMessage paymentMessage)
    {
        _logger.LogInformation("Updating payment for TransactionId: {transactionId}", paymentMessage.TransactionId);

        // Add your payment update logic here
        await Task.Delay(100); // Simulate processing time

        return (true, "Payment updated successfully", $"Updated payment {paymentMessage.PaymentId}");
    }

    private async Task<(bool Success, string Message, string? Details)> ProcessApprovePayment(PaymentMessage paymentMessage)
    {
        _logger.LogInformation("Approving payment for TransactionId: {transactionId}", paymentMessage.TransactionId);

        // Add your payment approval logic here
        await Task.Delay(100); // Simulate processing time

        return (true, "Payment approved successfully", $"Approved payment {paymentMessage.PaymentId} for amount {paymentMessage.Amount:C}");
    }

    private async Task<(bool Success, string Message, string? Details)> ProcessReprovePayment(PaymentMessage paymentMessage)
    {
        _logger.LogInformation("Reproving payment for TransactionId: {transactionId}", paymentMessage.TransactionId);

        // Add your payment reproval logic here
        await Task.Delay(100); // Simulate processing time

        return (true, "Payment reproved successfully", $"Reproved payment {paymentMessage.PaymentId}");
    }

    private async Task<(bool Success, string Message, string? Details)> ProcessCancelPayment(PaymentMessage paymentMessage)
    {
        _logger.LogInformation("Cancelling payment for TransactionId: {transactionId}", paymentMessage.TransactionId);

        // Add your payment cancellation logic here
        await Task.Delay(100); // Simulate processing time

        return (true, "Payment cancelled successfully", $"Cancelled payment {paymentMessage.PaymentId}");
    }

    private async Task HandleProcessingError(ServiceBusReceivedMessage message, ServiceBusMessageActions messageActions, string errorType, string errorMessage)
    {
        // Create error response
        var errorResponse = new PaymentProcessingResponse
        {
            OriginalMessageId = message.MessageId,
            ProcessedAt = DateTime.UtcNow,
            Status = "Error",
            Message = $"Payment processing failed: {errorMessage}",
            ProcessingDetails = $"Error Type: {errorType}"
        };

        await SendResponseMessage(errorResponse);

        // Dead letter the message with error details
        var deadLetterProperties = new Dictionary<string, object>
        {
            ["ErrorReason"] = errorType,
            ["ErrorDescription"] = errorMessage,
            ["ErrorTimestamp"] = DateTime.UtcNow.ToString("O")
        };

        await messageActions.DeadLetterMessageAsync(message, deadLetterProperties);
    }

    private async Task SendResponseMessage(PaymentProcessingResponse responseData)
    {
        var connectionString = Environment.GetEnvironmentVariable("ServiceBusConnection");
        
        if (string.IsNullOrEmpty(connectionString))
        {
            _logger.LogError("ServiceBusConnection not found in environment variables");
            return;
        }

        await using var client = new ServiceBusClient(connectionString);
        await using var sender = client.CreateSender("response-payment-processing-queue");

        // Generate random status
        var availableStatuses = new[] { "Approved", "Reproved", "Canceled" };
        var random = new Random();
        var randomStatus = availableStatuses[random.Next(availableStatuses.Length)];

        // Create the new response structure
        var paymentStatusResponse = new PaymentStatusResponse
        {
            TransactionId = responseData.TransactionId,
            Status = randomStatus,
            ProcessedAt = DateTime.UtcNow,
            Notes = GetStatusNotes(randomStatus, responseData),
            ProcessedBy = "FunctionProcessPayment"
        };

        var messageBody = JsonSerializer.Serialize(paymentStatusResponse, new JsonSerializerOptions
        {
            WriteIndented = true,
            PropertyNamingPolicy = JsonNamingPolicy.CamelCase
        });

        var serviceBusMessage = new ServiceBusMessage(Encoding.UTF8.GetBytes(messageBody))
        {
            ContentType = "application/json",
            CorrelationId = responseData.TransactionId.ToString(),
            MessageId = Guid.NewGuid().ToString()
        };

        _logger.LogInformation("Waiting 20 seconds before sending response for TransactionId: {transactionId}", 
            responseData.TransactionId);

        // Wait for 20 seconds before sending the message
        await Task.Delay(TimeSpan.FromSeconds(20));

        await sender.SendMessageAsync(serviceBusMessage);
        _logger.LogInformation("Payment status response sent to response-payment-processing-queue for TransactionId: {transactionId}, Status: {status}", 
            responseData.TransactionId, randomStatus);
    }

    private string GetStatusNotes(string status, PaymentProcessingResponse originalResponse)
    {
        return status switch
        {
            "Approved" => $"Payment approved successfully. Original action: {originalResponse.ProcessedAction}. Amount: {originalResponse.ProcessedAmount:C}",
            "Reproved" => $"Payment reproved due to validation failure. Original action: {originalResponse.ProcessedAction}",
            "Canceled" => $"Payment canceled as requested. Original action: {originalResponse.ProcessedAction}",
            _ => $"Payment processed with status: {status}"
        };
    }
}