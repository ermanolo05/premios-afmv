-- PREMIOS AFMV · alta de participantes y clave de organización
-- Ejecuta este archivo DESPUÉS de supabase/schema.sql en Supabase SQL Editor.
-- Entrega a cada persona únicamente su código. No publiques la clave de organización.

insert into public.afmv_participants(id,display_name,voter_code_hash,active) values
('manolo','Manolo',encode(extensions.digest('AFMV26-B613AFB1','sha256'),'hex'),true),
('joserra','Joserra',encode(extensions.digest('AFMV26-5FF7D8F4','sha256'),'hex'),true),
('alejandro','Alejandro',encode(extensions.digest('AFMV26-875E94F4','sha256'),'hex'),true),
('alvaro','Álvaro',encode(extensions.digest('AFMV26-2AB67673','sha256'),'hex'),true),
('marcos-h','Marcos H',encode(extensions.digest('AFMV26-BEA59ACE','sha256'),'hex'),true),
('marcos-e','Marcos E',encode(extensions.digest('AFMV26-6557C179','sha256'),'hex'),true),
('jorge','Jorge',encode(extensions.digest('AFMV26-3DE8BAE2','sha256'),'hex'),true),
('yiyerus','Yiyerus',encode(extensions.digest('AFMV26-24221AAB','sha256'),'hex'),true),
('manu-g','Manu G',encode(extensions.digest('AFMV26-8A681B11','sha256'),'hex'),true),
('test-afmv-2026','Usuario de prueba',encode(extensions.digest('AFMV-TEST-2026','sha256'),'hex'),true)
on conflict(id) do update set display_name=excluded.display_name,voter_code_hash=excluded.voter_code_hash,active=true;

insert into public.afmv_settings(setting_key,setting_value) values
('admin_key_hash',encode(extensions.digest('AFMV-ADMIN-C12A9063C2AF9BF1','sha256'),'hex')),
('voting_open','false')
on conflict(setting_key) do update set setting_value=excluded.setting_value;
