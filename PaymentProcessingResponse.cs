using System;

namespace FunctionProcessPayment;

/// <summary>
/// Modelo da resposta de processamento de pagamento.
/// </summary>
public class PaymentProcessingResponse
{
    /// <summary>
    /// ID da mensagem original.
    /// </summary>
    public string OriginalMessageId { get; set; } = string.Empty;

    /// <summary>
    /// ID único da transação de pagamento.
    /// </summary>
    public Guid TransactionId { get; set; }

    /// <summary>
    /// ID do pagamento processado.
    /// </summary>
    public long PaymentId { get; set; }

    /// <summary>
    /// Data e hora do processamento.
    /// </summary>
    public DateTime ProcessedAt { get; set; }

    /// <summary>
    /// Status do processamento (Success, Error, Pending).
    /// </summary>
    public string Status { get; set; } = string.Empty;

    /// <summary>
    /// Mensagem descritiva do resultado.
    /// </summary>
    public string Message { get; set; } = string.Empty;

    /// <summary>
    /// Ação que foi processada.
    /// </summary>
    public string ProcessedAction { get; set; } = string.Empty;

    /// <summary>
    /// Valor processado.
    /// </summary>
    public decimal ProcessedAmount { get; set; }

    /// <summary>
    /// Detalhes adicionais do processamento.
    /// </summary>
    public string? ProcessingDetails { get; set; }
}