/// Unified "Enquiry / Get a Quote" request.
library;

/// What the visitor wants.
enum RequestType {
  general('General Enquiry'),
  quote('Request a Quote');

  const RequestType(this.label);
  final String label;
}

/// "Product of Interest" options. [slug] links to the product catalogue
/// (used to preselect from product pages and links).
enum ProductInterest {
  rrbo('Recycled Re-Refined Base Oil (RRBO)', 'base-oil'),
  lubricants('Lubricants', 'lubricants'),
  grease('Grease', 'grease'),
  other('Other', null);

  const ProductInterest(this.label, this.slug);
  final String label;
  final String? slug;

  /// The option for a catalogue product slug (null if unknown).
  static ProductInterest? fromSlug(String? slug) {
    if (slug == null) return null;
    for (final p in values) {
      if (p.slug == slug) return p;
    }
    return null;
  }
}

/// Units for "Required Quantity".
enum QuantityUnit {
  mt('MT'),
  kg('KG'),
  litres('Litres');

  const QuantityUnit(this.label);
  final String label;
}

/// A submitted enquiry or quotation request.
class EnquiryRequest {
  const EnquiryRequest({
    required this.type,
    required this.fullName,
    required this.email,
    required this.mobile,
    required this.product,
    this.companyName,
    this.message,
    this.quantity,
    this.unit,
    this.deliveryLocation,
  });

  final RequestType type;
  final String fullName;
  final String? companyName;
  final String email;
  final String mobile;
  final ProductInterest product;
  final String? message;

  /// Quote only.
  final String? quantity;
  final QuantityUnit? unit;
  final String? deliveryLocation;

  /// Email subject, e.g. "Request a Quote – Grease – Asha Patil".
  String get subject => '${type.label} – ${product.label} – $fullName';

  /// Plain-text email body with every supplied detail, one per line.
  String get emailBody {
    final rows = <(String, String?)>[
      ('Request type', type.label),
      ('Full name', fullName),
      ('Company', companyName),
      ('Email', email),
      ('Mobile', mobile),
      ('Product of interest', product.label),
      if (type == RequestType.quote) ...[
        ('Required quantity', '$quantity ${unit?.label ?? ''}'.trim()),
        ('Delivery location', deliveryLocation),
      ],
    ];
    final lines = [
      for (final (label, value) in rows)
        if (value != null && value.trim().isNotEmpty) '$label: ${value.trim()}',
    ];
    final note = message?.trim();
    return [
      'Hello Ranjana Group,',
      '',
      ...lines,
      if (note != null && note.isNotEmpty) ...[
        '',
        'Message / requirements:',
        note,
      ],
      '',
      'Sent from the Ranjana Group website enquiry form.',
    ].join('\n');
  }
}
