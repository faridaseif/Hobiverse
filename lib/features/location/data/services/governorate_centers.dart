// Owner: M4.
/// The rough center (the capital city) of each governorate, by id.
/// The ids follow supabase/seed.sql. Used to find the nearest governorate
/// to the phone's position; the database has no coordinates for them.
const governorateCenters = <int, List<double>>{
  1: [30.04, 31.24], // Cairo
  2: [30.01, 31.21], // Giza
  3: [31.20, 29.92], // Alexandria
  4: [30.46, 31.18], // Qalyubia (Banha)
  5: [31.04, 31.38], // Dakahlia (Mansoura)
  6: [30.59, 31.50], // Sharqia (Zagazig)
  7: [30.79, 31.00], // Gharbia (Tanta)
  8: [30.56, 31.01], // Monufia (Shebin El Kom)
  9: [31.04, 30.47], // Beheira (Damanhur)
  10: [31.11, 30.94], // Kafr El Sheikh
  11: [31.42, 31.81], // Damietta
  12: [31.26, 32.30], // Port Said
  13: [30.60, 32.27], // Ismailia
  14: [29.97, 32.53], // Suez
  15: [31.13, 33.80], // North Sinai (Arish)
  16: [28.24, 33.62], // South Sinai (El Tor)
  17: [27.26, 33.81], // Red Sea (Hurghada)
  18: [31.35, 27.24], // Matrouh (Marsa Matruh)
  19: [25.45, 30.55], // New Valley (Kharga)
  20: [29.31, 30.84], // Faiyum
  21: [29.07, 31.10], // Beni Suef
  22: [28.11, 30.75], // Minya
  23: [27.18, 31.18], // Asyut
  24: [26.56, 31.69], // Sohag
  25: [26.16, 32.73], // Qena
  26: [25.69, 32.64], // Luxor
  27: [24.09, 32.90], // Aswan
};

/// The id of the governorate whose center is closest to a position.
/// Compares squared differences, which is fine for picking the closest.
int nearestGovernorateId(double lat, double lng) {
  var bestId = 1;
  var bestDistance = double.infinity;
  governorateCenters.forEach((id, center) {
    final dLat = lat - center[0];
    final dLng = lng - center[1];
    final distance = dLat * dLat + dLng * dLng;
    if (distance < bestDistance) {
      bestDistance = distance;
      bestId = id;
    }
  });
  return bestId;
}
