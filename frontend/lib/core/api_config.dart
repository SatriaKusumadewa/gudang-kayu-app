class ApiConfig {
  static const String baseUrl = "https://gudang-app-seven.vercel.app";
  // static const String baseUrl = "http://192.168.2.121:4000";

  // AUTH
  static const String login = "$baseUrl/user/login";
  static const String register = "$baseUrl/user/register";
  static const String profile = "$baseUrl/user/profile";
  static const String changePass = "$baseUrl/user/changepass"; 
  static const String users = "$baseUrl/user/users";

  // WOOD MASTER
  static const String wood = "$baseUrl/kayu/wood";

  // TRANSAKSI
  static const String woodIn = "$baseUrl/kayu/wood-in";
  static const String woodOut = "$baseUrl/kayu/wood-out";
  static const String woodDamage = "$baseUrl/kayu/wood-damage";

  static const String woodSummary = "$baseUrl/kayu/wood-summary";
  static const String woodTransactions = "$baseUrl/kayu/wood-transactions";
}