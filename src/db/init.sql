-- Base de datos de EmpleoU: Bolsa de empleo y prácticas.
-- Se ejecuta solo la primera vez que PostgreSQL arranca con el volumen vacio.

-- Ofertas
CREATE TABLE IF NOT EXISTS items (
  id        SERIAL PRIMARY KEY,
  nombre    TEXT NOT NULL,          -- Oferta
  detalle   TEXT NOT NULL,          -- Empresa y modalidad
  categoria TEXT NOT NULL,          -- Tipo
  cantidad  NUMERIC(14,2) NOT NULL   -- Postulaciones
);

-- Postulaciones
CREATE TABLE IF NOT EXISTS registros (
  id      SERIAL PRIMARY KEY,
  item_id INTEGER REFERENCES items(id),
  persona TEXT NOT NULL,            -- Estudiante
  monto   NUMERIC(14,2),
  fecha   TIMESTAMPTZ NOT NULL DEFAULT now()
);

INSERT INTO items (nombre, detalle, categoria, cantidad) VALUES
  ('Practicante de desarrollo web', 'TechCali · Híbrido', 'Práctica', 14),
  ('Analista de datos junior', 'Banco del Valle · Presencial', 'Empleo', 22),
  ('Soporte de infraestructura', 'Nube Andina · Remoto', 'Práctica', 9),
  ('Diseñador UX', 'Estudio Pacífico · Híbrido', 'Empleo', 11),
  ('Auxiliar de investigación', 'Universidad · Presencial', 'Monitoría', 5);
