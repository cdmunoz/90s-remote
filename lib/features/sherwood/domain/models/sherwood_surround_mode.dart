/// Available DSP surround modes on the Sherwood RD-6105.
enum SherwoodSurroundMode {
  heavy('Heavy', 'Intense surround effect'),
  soft('Soft', 'Soft ambience'),
  vocal('Vocal', 'Optimized for vocals'),
  clear('Clear', 'Clean reference');

  const SherwoodSurroundMode(this.label, this.description);

  final String label;
  final String description;
}
