/// Splits a multi-line invoice input into invoice numbers — one per line,
/// trimmed, blank lines dropped. No count or format check (D18).
///
/// **Purpose**: the 「나머지 상자 송장」 field value → request array
/// (FEATURE_2611_35 R5 — the web `parseInvoiceLines`).
/// **File**: lib/core/utils/invoice_lines.dart
///
/// **Examples**:
/// parseInvoiceLines('A1\n\n  B2 ') // ['A1', 'B2']
/// parseInvoiceLines('')           // []
///
/// ❌ Do not split invoice lines with a private copy on each screen.
List<String> parseInvoiceLines(String text) => text
    .split('\n')
    .map((line) => line.trim())
    .where((line) => line.isNotEmpty)
    .toList();
