// lib/utils/constants.dart
// Supabase credentials — sama persis dengan web (.env.local)

const String supabaseUrl = 'https://vnlahltcvpdcwdcdaxta.supabase.co';
const String supabaseAnonKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZubGFobHRjdnBkY3dkY2RheHRhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzcyNjIyMDQsImV4cCI6MjA5MjgzODIwNH0.l_987LpnjFiHolrSwlQJ0sZ0Wx-ELKrtqAe10Hmm-0A';

// Status laporan
const Map<String, String> statusLabel = {
  'pending': 'Menunggu',
  'proses': 'Diproses',
  'selesai': 'Selesai',
  'ditolak': 'Ditolak',
};

const Map<String, int> statusColor = {
  'pending': 0xFFF59E0B,  // amber
  'proses': 0xFF3B82F6,   // blue
  'selesai': 0xFF10B981,  // green
  'ditolak': 0xFFEF4444,  // red
};

// Primary color (sama dengan web: primary-600 ~= indigo)
const int primaryColor = 0xFF4F46E5;
