class SupabaseConstants {
  SupabaseConstants._();

  // TODO: Replace with your actual Supabase credentials
  static const String supabaseUrl = 'https://kwzxplogacgegcnfnmus.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imt3enhwbG9nYWNnZWdjbmZubXVzIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzUwMTE1ODksImV4cCI6MjA5MDU4NzU4OX0.u4mwZ6ce215Vto5q_AJeIKyIvzk_q194FKzqztT_gGA';

  // Table names
  static const String usersTable = 'users';
  static const String categoriesTable = 'categories';
  static const String productsTable = 'products';
  static const String ingredientsTable = 'ingredients';
  static const String ordersTable = 'orders';
  static const String orderItemsTable = 'order_items';
  static const String dailyCountersTable = 'daily_counters';
}
