/// Available audio inputs on the Sherwood RD-6105.
enum SherwoodInput {
  cd('CD', 'Compact Disc'),
  tuner('Tuner', 'FM/AM Radio'),
  tvAux('TV / Aux', 'Auxiliary / TV input');

  const SherwoodInput(this.label, this.description);

  final String label;
  final String description;
}
