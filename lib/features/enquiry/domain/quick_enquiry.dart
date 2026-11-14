/// A short general enquiry from the homepage form.
class QuickEnquiry {
  const QuickEnquiry({
    required this.name,
    required this.contact,
    required this.email,
    required this.message,
  });

  final String name;

  /// Phone number in international or national format, as entered.
  final String contact;
  final String email;
  final String message;
}
