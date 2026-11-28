-- Date de pornire: materiale și accesorii de exemplu (prețuri de înlocuit), un produs exemplu.
-- Se rulează după schema.sql. Nu suprascrie ce există deja.
insert into public.docs(collection,id,data) values
  ('accessories','ex-banda-perm','{"example": true, "name": "Bandă adezivă permanentă", "note": "", "price": 0.12, "unit": "m"}'::jsonb),
  ('accessories','ex-banda-resig','{"example": true, "name": "Bandă adezivă resigilabilă", "note": "", "price": 0.18, "unit": "m"}'::jsonb),
  ('accessories','ex-gaura-euro','{"example": true, "name": "Gaură euro / sombrero", "note": "", "price": 0.002, "unit": "buc"}'::jsonb),
  ('accessories','ex-gauri-aerisire','{"example": true, "name": "Găuri aerisire", "note": "", "price": 0.001, "unit": "buc"}'::jsonb),
  ('accessories','ex-macroperf','{"example": true, "name": "Macroperforare", "note": "", "price": 0.03, "unit": "m2"}'::jsonb),
  ('accessories','ex-microperf','{"example": true, "name": "Microperforare", "note": "", "price": 0.05, "unit": "m2"}'::jsonb),
  ('accessories','ex-ziplock','{"example": true, "name": "Ziplock", "note": "", "price": 0.35, "unit": "m"}'::jsonb),
  ('materials','ex-adeziv','{"density": 1.1, "example": true, "name": "Adeziv laminare", "note": "", "price": 22, "priceUnit": "kg"}'::jsonb),
  ('materials','ex-alu','{"density": 2.71, "example": true, "name": "Folie aluminiu", "note": "", "price": 28, "priceUnit": "kg"}'::jsonb),
  ('materials','ex-bopp','{"density": 0.91, "example": true, "name": "BOPP", "note": "", "price": 9.5, "priceUnit": "kg"}'::jsonb),
  ('materials','ex-hdpe','{"density": 0.95, "example": true, "name": "HDPE", "note": "", "price": 7.2, "priceUnit": "kg"}'::jsonb),
  ('materials','ex-ldpe','{"density": 0.92, "example": true, "name": "LDPE", "note": "", "price": 7.5, "priceUnit": "kg"}'::jsonb),
  ('materials','ex-lldpe','{"density": 0.918, "example": true, "name": "LLDPE", "note": "", "price": 7.8, "priceUnit": "kg"}'::jsonb),
  ('materials','ex-pa','{"density": 1.14, "example": true, "name": "PA (poliamidă)", "note": "", "price": 18, "priceUnit": "kg"}'::jsonb),
  ('materials','ex-pet','{"density": 1.39, "example": true, "name": "PET", "note": "", "price": 10.5, "priceUnit": "kg"}'::jsonb),
  ('products','ex-pet-pe','{"layers": [{"id": "a1", "materialId": "ex-pet", "thickness": 12}, {"id": "a2", "materialId": "ex-adeziv", "thickness": 3}, {"id": "a3", "materialId": "ex-ldpe", "thickness": 50}], "lengthM": 2000, "markupPct": 20, "name": "Exemplu: PET 12 / PE 50 laminat", "notes": "Produs de exemplu, îl puteți șterge.", "processingPerKg": 2.5, "processingPerM2": 0, "updatedAt": "2026-11-27T10:00:00Z", "wastePct": 6, "widthMm": 1000}'::jsonb),
  ('settings','general','{"currency": "EUR"}'::jsonb)
on conflict (collection,id) do nothing;
