/* Ratewarma — conexión a Supabase. Es el mismo proyecto que Directo al grano (cuentas y clave de Google compartidas).
   Copiá los dos valores de Dashboard → Project Settings → API (o "Connect").
   La anon key es pública por diseño: lo que protege los datos es Row Level Security (supabase/schema.sql).
   Nunca pongas acá la service_role key. */
window.RW_CONFIG = {
  supabaseUrl: 'https://lazqsbgzoomyzqacnica.supabase.co',
  supabaseAnonKey: 'sb_publishable_neIPeePcjbtrCl3709nI7A_7hlOWDTY'
};
