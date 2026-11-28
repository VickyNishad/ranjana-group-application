/// National award, from the Ranjana Group award presentation (Nov 2026).
/// The description is the presentation's own wording, verbatim.
abstract final class AwardContent {
  static const eyebrow = 'Awards & Recognition';
  static const title = 'A National Award Winner';

  /// Certificate title (as printed on the certificate).
  static const awardName =
      'National Award for the Empowerment of Persons with Disabilities '
      '(Divyangjan) – 2022';

  static const description =
      'National Award for Sarvshrestha Divyangjan Ministry Of Social Justice '
      'and Empowerment Person With Disabilities Government Of India at the '
      'Hands of Honorable President of India Smt. Droupadi Murmu.';

  /// Recipient and date as printed on the certificate.
  static const facts = <({String label, String value})>[
    (label: 'Awarded to', value: 'Mr. Jaisingh Krushnaraoji Chavhan'),
    (label: 'Organisation', value: 'Ranjana Industries'),
    (label: 'Presented by', value: 'Smt. Droupadi Murmu, President of India'),
    (
      label: 'Issued by',
      value: 'Ministry of Social Justice and Empowerment, Government of India',
    ),
    (label: 'Date', value: '3 December 2022, New Delhi'),
  ];

  static const ceremonyImage = 'assets/images/awards/award-ceremony.webp';
  static const certificateImage = 'assets/images/awards/award-certificate.webp';

  /// Other award ceremonies (from the same presentation).
  static const galleryTitle = 'Ranjana Industries Award Gallery';
  static final gallery = [
    for (var i = 1; i <= 9; i++) 'assets/images/awards/award-gallery-$i.webp',
  ];

  /// Width / height of each gallery photo (same order as [gallery]), so
  /// every photo is shown whole, without cropping.
  static const galleryAspectRatios = <double>[
    1100 / 720,
    937 / 1033,
    1100 / 740,
    1100 / 741,
    956 / 612,
    1100 / 659,
    1067 / 786,
    996 / 713,
    1100 / 656,
  ];
}
