/// Top-level page sections (single-page scroll navigation).
enum Section {
  home('Home'),
  featured('Live App'),
  projects('Projects'),
  about('About'),
  contact('Contact');

  const Section(this.label);
  final String label;
}
