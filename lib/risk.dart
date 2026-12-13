import 'dart:math';

// Bernoulli naive Bayes. Each column represents one equally likely
// scenario. Likelihoods are illustrative, never calibrated on users.
enum Pattern { routine, impersonation, remoteAccess, fakeBuyer }

Pattern classify(int amount, bool fresh, bool call, bool share, bool link) {
  final features = [amount > 2000, fresh, call, share, link];
  const likelihoods = [
    [.25, .80, .65, .35],
    [.25, .95, .85, .95],
    [.05, .95, .65, .45],
    [.01, .12, .98, .06],
    [.02, .08, .15, .98],
  ];
  double score(Pattern p) {
    double total = 0;
    for (var i = 0; i < features.length; i++) {
      final q = likelihoods[i][p.index];
      total += log(features[i] ? q : 1 - q);
    }
    return total;
  }

  // Prioritize the immediate risk of exposing a PIN over other warnings.
  if (share) return Pattern.remoteAccess;
  return Pattern.values.reduce((a, b) => score(a) >= score(b) ? a : b);
}
