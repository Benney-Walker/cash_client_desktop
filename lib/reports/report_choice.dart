/// One report on the Reports page: its key name (for test keys), its title
/// and a line saying what it shows.
class ReportChoice {
  const ReportChoice({
    required this.keyName,
    required this.title,
    required this.description,
  });

  final String keyName;
  final String title;
  final String description;
}
