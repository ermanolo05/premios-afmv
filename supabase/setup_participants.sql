-- Ejecutar después de schema.sql. Solo contiene hashes; los códigos se entregan por privado.
insert into public.afmv_participants(id,display_name,voter_code_hash,active) values
('manolo','Manolo','1090d2cf83704be0d1fda34b0f2a77cbc73252c34521763b03ff7d78c4497ef0',true),
('joserra','Joserra','3b4bf2416ab57f580e4b52560e28283752681501f6b74cbc7f8dba06cf343a34',true),
('alejandro','Alejandro','2a1e63b8e0333a20cf72507455a7a11f0a124a226daf902bbafae7a2bdf0ec93',true),
('alvaro','Álvaro','4cbb246437bd757f7629234a28dda7741c622d53a9cb1a5e155b94a8653b8e32',true),
('marcos-h','Marcos H','f000db322134a05c8f386edc8d9f1427adb6eaa4ac971bd053197ff1fed71aa9',true),
('marcos-e','Marcos E','5307b919dadff9b2f99325400f883ec7fbc8b78406fba5795bdd55b05d15061d',true),
('jorge','Jorge','cdf182d0e592f506bbe0c48ea2968489eb3c69fc8ca4eab808f6d9a06dbdfff1',true),
('yiyerus','Yiyerus','08177c39338511378ee5ad76a63d1b3d450e885743cbd588d9053bd50a47d6d0',true),
('manu-g','Manu G','2f1cfe387c05cd5b70ef7c4ba9cda62e7abcbc8eb9254001b7f9deb4949d4f14',true),
('test-afmv-2026','Usuario de prueba','a9031640e928ae95bef59a4a16fdde75a61681e3edf4b9336db5f8d6cb284175',true)
on conflict(id) do update set display_name=excluded.display_name,voter_code_hash=excluded.voter_code_hash,active=true;
insert into public.afmv_settings(setting_key,setting_value) values
('admin_key_hash','2d1ea5fc3ca4ac69fc31c1681e9e7d4ef4910edb9789e2f89637cf994e038803'),('voting_open','false')
on conflict(setting_key) do update set setting_value=excluded.setting_value;
