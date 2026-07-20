enum MembershipType { developer, producer }

class MembershipInfo {
  final MembershipType type;
  final String title;
  final String description;
  final String benefitsTitle;
  final List<String> benefits;
  final String buttonText;
  final String imageAsset;

  MembershipInfo({
    required this.type,
    required this.title,
    required this.description,
    required this.benefitsTitle,
    required this.benefits,
    required this.buttonText,
    required this.imageAsset,
  });
}
