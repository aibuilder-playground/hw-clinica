-- Esquema para Clínica de Juan
-- Generado a partir de clinica_de_juan.json

DROP SCHEMA IF EXISTS public CASCADE;
CREATE SCHEMA public;

-- Tipos enumerados
CREATE TYPE genero_t             AS ENUM ('F','M');
CREATE TYPE dia_semana_t         AS ENUM ('lunes','martes','miercoles','jueves','viernes','sabado','domingo');
CREATE TYPE categoria_servicio_t AS ENUM ('consulta','laboratorio','imagenes','procedimiento','terapia');
CREATE TYPE estado_cita_t        AS ENUM ('programada','completada','cancelada','no_asistio');
CREATE TYPE estado_pago_t        AS ENUM ('pendiente','pagada','anulada');
CREATE TYPE metodo_pago_t        AS ENUM ('efectivo','tarjeta','transferencia');

-- Metadata de la clínica (fila única)
CREATE TABLE clinica_info (
    id                smallint PRIMARY KEY DEFAULT 1 CHECK (id = 1),
    nombre            varchar(150) NOT NULL,
    rnc               varchar(20)  NOT NULL,
    direccion         varchar(200) NOT NULL,
    telefono          varchar(20)  NOT NULL,
    fecha_exportacion date,
    version_export    varchar(10),
    nota              text
);

-- Catálogo de seguros (ARS)
CREATE TABLE seguros (
    seguro_id             smallint PRIMARY KEY,
    nombre                varchar(50) NOT NULL UNIQUE,
    cobertura_pct         smallint NOT NULL CHECK (cobertura_pct BETWEEN 0 AND 100),
    requiere_autorizacion boolean NOT NULL
);

-- Catálogo de servicios facturables
CREATE TABLE servicios (
    codigo        varchar(10) PRIMARY KEY,
    descripcion   varchar(100) NOT NULL,
    precio_lista  numeric(10,2) NOT NULL CHECK (precio_lista >= 0),
    categoria     categoria_servicio_t NOT NULL
);

-- Doctores
CREATE TABLE doctores (
    doctor_id         smallint PRIMARY KEY,
    nombre_completo   varchar(100) NOT NULL,
    especialidad      varchar(50) NOT NULL,
    numero_licencia   varchar(20) NOT NULL UNIQUE,
    tarifa_consulta   numeric(10,2) NOT NULL CHECK (tarifa_consulta >= 0),
    anos_experiencia  smallint NOT NULL CHECK (anos_experiencia >= 0),
    activo            boolean NOT NULL DEFAULT true,
    fecha_ingreso     date NOT NULL
);

-- Días laborables por doctor (relación N:M)
CREATE TABLE doctor_dias_laborables (
    doctor_id smallint NOT NULL REFERENCES doctores(doctor_id) ON DELETE CASCADE,
    dia       dia_semana_t NOT NULL,
    PRIMARY KEY (doctor_id, dia)
);

-- Pacientes
CREATE TABLE pacientes (
    paciente_id       integer PRIMARY KEY,
    cedula            varchar(15) NOT NULL UNIQUE,
    nombre_completo   varchar(100) NOT NULL,
    genero            genero_t NOT NULL,
    fecha_nacimiento  date NOT NULL,
    telefono          varchar(20) NOT NULL,
    email             varchar(100),
    ciudad            varchar(50) NOT NULL,
    tipo_sangre       varchar(3),
    seguro_id         smallint REFERENCES seguros(seguro_id),
    numero_afiliado   varchar(20),
    fecha_registro    date NOT NULL
);

-- Alergias por paciente (relación N:M)
CREATE TABLE paciente_alergias (
    paciente_id integer NOT NULL REFERENCES pacientes(paciente_id) ON DELETE CASCADE,
    alergia     varchar(50) NOT NULL,
    PRIMARY KEY (paciente_id, alergia)
);

-- Citas
CREATE TABLE citas (
    cita_id           integer PRIMARY KEY,
    paciente_id       integer NOT NULL REFERENCES pacientes(paciente_id),
    doctor_id         smallint NOT NULL REFERENCES doctores(doctor_id),
    fecha             date NOT NULL,
    hora              time NOT NULL,
    especialidad      varchar(50) NOT NULL,
    motivo            varchar(150) NOT NULL,
    estado            estado_cita_t NOT NULL,
    duracion_minutos  smallint NOT NULL CHECK (duracion_minutos > 0),
    es_primera_vez    boolean NOT NULL,
    notas             text
);

-- Facturas (1:1 con cita completada)
CREATE TABLE facturas (
    factura_id            integer PRIMARY KEY,
    cita_id               integer NOT NULL UNIQUE REFERENCES citas(cita_id),
    numero                varchar(20) NOT NULL UNIQUE,
    fecha_emision         date NOT NULL,
    subtotal              numeric(10,2) NOT NULL,
    cubierto_por_seguro   numeric(10,2) NOT NULL,
    monto_paciente        numeric(10,2) NOT NULL,
    total                 numeric(10,2) NOT NULL,
    estado_pago           estado_pago_t NOT NULL,
    metodo_pago           metodo_pago_t,
    fecha_pago            date
);

-- Líneas de servicio de cada factura
CREATE TABLE factura_lineas (
    linea_id         serial PRIMARY KEY,
    factura_id       integer NOT NULL REFERENCES facturas(factura_id) ON DELETE CASCADE,
    codigo_servicio  varchar(10) NOT NULL REFERENCES servicios(codigo),
    descripcion      varchar(100) NOT NULL,
    categoria        categoria_servicio_t NOT NULL,
    cantidad         smallint NOT NULL CHECK (cantidad > 0),
    precio_unitario  numeric(10,2) NOT NULL,
    subtotal         numeric(10,2) NOT NULL
);

CREATE INDEX idx_citas_paciente   ON citas(paciente_id);
CREATE INDEX idx_citas_doctor     ON citas(doctor_id);
CREATE INDEX idx_citas_fecha      ON citas(fecha);
CREATE INDEX idx_pacientes_seguro ON pacientes(seguro_id);
CREATE INDEX idx_factura_lineas_factura   ON factura_lineas(factura_id);
CREATE INDEX idx_factura_lineas_servicio  ON factura_lineas(codigo_servicio);
