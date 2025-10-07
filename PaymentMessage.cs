using System;

namespace FunctionProcessPayment;

/// <summary>
/// Modelo da mensagem de pagamento recebida do Service Bus.
/// </summary>
public class PaymentMessage
{
    /// <summary>
    /// ID único da transação de pagamento.
    /// </summary>
    public Guid TransactionId { get; set; }

    /// <summary>
    /// ID do pagamento.
    /// </summary>
    public long PaymentId { get; set; }

    /// <summary>
    /// ID da venda associada ao pagamento.
    /// </summary>
    public long SaleId { get; set; }

    /// <summary>
    /// Tipo do pagamento.
    /// </summary>
    public string PaymentType { get; set; } = string.Empty;

    /// <summary>
    /// ID do usuário que realizou o pagamento.
    /// </summary>
    public string UserId { get; set; } = string.Empty;

    /// <summary>
    /// Status atual do pagamento.
    /// </summary>
    public string Status { get; set; } = string.Empty;

    /// <summary>
    /// Valor do pagamento.
    /// </summary>
    public decimal Amount { get; set; }

    /// <summary>
    /// Data e hora de criação do pagamento.
    /// </summary>
    public DateTime CreatedAt { get; set; }

    /// <summary>
    /// Data e hora da última atualização do pagamento.
    /// </summary>
    public DateTime? UpdatedAt { get; set; }

    /// <summary>
    /// Notas ou informações adicionais do pagamento.
    /// </summary>
    public string? Notes { get; set; }

    /// <summary>
    /// Microserviço de origem da mensagem.
    /// </summary>
    public string SourceService { get; set; } = string.Empty;

    /// <summary>
    /// Ação realizada no pagamento (CREATE, UPDATE, APPROVE, REPROVE, CANCEL).
    /// </summary>
    public string Action { get; set; } = string.Empty;
}