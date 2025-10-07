using System;

namespace FunctionProcessPayment;

/// <summary>
/// Modelo da resposta de status de pagamento.
/// </summary>
public class PaymentStatusResponse
{
    /// <summary>
    /// ID único da transação de pagamento.
    /// </summary>
    public Guid TransactionId { get; set; }

    /// <summary>
    /// Novo status do pagamento.
    /// </summary>
    public string Status { get; set; } = string.Empty;

    /// <summary>
    /// Data e hora do processamento da resposta.
    /// </summary>
    public DateTime ProcessedAt { get; set; }

    /// <summary>
    /// Notas ou motivo da atualização de status.
    /// </summary>
    public string? Notes { get; set; }

    /// <summary>
    /// Microserviço que processou o pagamento.
    /// </summary>
    public string ProcessedBy { get; set; } = string.Empty;
}