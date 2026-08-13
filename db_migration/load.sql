\set ON_ERROR_STOP on

\copy clinica_info FROM 'data/clinica_info.csv' WITH (FORMAT csv, HEADER true, NULL '')
\copy seguros FROM 'data/seguros.csv' WITH (FORMAT csv, HEADER true, NULL '')
\copy servicios FROM 'data/servicios.csv' WITH (FORMAT csv, HEADER true, NULL '')
\copy doctores FROM 'data/doctores.csv' WITH (FORMAT csv, HEADER true, NULL '')
\copy doctor_dias_laborables FROM 'data/doctor_dias_laborables.csv' WITH (FORMAT csv, HEADER true, NULL '')
\copy pacientes FROM 'data/pacientes.csv' WITH (FORMAT csv, HEADER true, NULL '')
\copy paciente_alergias FROM 'data/paciente_alergias.csv' WITH (FORMAT csv, HEADER true, NULL '')
\copy citas FROM 'data/citas.csv' WITH (FORMAT csv, HEADER true, NULL '')
\copy facturas FROM 'data/facturas.csv' WITH (FORMAT csv, HEADER true, NULL '')
\copy factura_lineas (factura_id, codigo_servicio, descripcion, categoria, cantidad, precio_unitario, subtotal) FROM 'data/factura_lineas.csv' WITH (FORMAT csv, HEADER true, NULL '')

-- Reiniciar secuencias de las columnas serial/id según los máximos cargados
SELECT setval(pg_get_serial_sequence('factura_lineas', 'linea_id'), COALESCE((SELECT MAX(linea_id) FROM factura_lineas), 1));
