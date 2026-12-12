-- Esquema inicial de BarberFlow para MySQL 8.0.16 o posterior.
-- Ejecucion: mysql -u <usuario> -p < database/schema.sql

CREATE DATABASE IF NOT EXISTS barberflow
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;

USE barberflow;

CREATE TABLE rol (
  id_rol BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre VARCHAR(50) NOT NULL,
  descripcion VARCHAR(255) NULL,
  PRIMARY KEY (id_rol),
  UNIQUE KEY uq_rol_nombre (nombre)
) ENGINE=InnoDB;

CREATE TABLE usuario (
  id_usuario BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_rol BIGINT UNSIGNED NOT NULL,
  nombre VARCHAR(120) NOT NULL,
  email VARCHAR(254) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  activo BOOLEAN NOT NULL DEFAULT TRUE,
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  actualizado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_usuario),
  UNIQUE KEY uq_usuario_email (email),
  KEY ix_usuario_id_rol (id_rol),
  CONSTRAINT fk_usuario_rol FOREIGN KEY (id_rol)
    REFERENCES rol (id_rol) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE barbero (
  id_barbero BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_usuario BIGINT UNSIGNED NULL,
  nombre VARCHAR(120) NOT NULL,
  telefono VARCHAR(30) NULL,
  email VARCHAR(254) NULL,
  activo BOOLEAN NOT NULL DEFAULT TRUE,
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_barbero),
  UNIQUE KEY uq_barbero_id_usuario (id_usuario),
  KEY ix_barbero_nombre (nombre),
  CONSTRAINT fk_barbero_usuario FOREIGN KEY (id_usuario)
    REFERENCES usuario (id_usuario) ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE cliente (
  id_cliente BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre VARCHAR(120) NOT NULL,
  telefono VARCHAR(30) NOT NULL,
  email VARCHAR(254) NULL,
  notas TEXT NULL,
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  actualizado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_cliente),
  KEY ix_cliente_telefono (telefono),
  KEY ix_cliente_nombre (nombre)
) ENGINE=InnoDB;

CREATE TABLE servicio (
  id_servicio BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nombre VARCHAR(100) NOT NULL,
  descripcion VARCHAR(255) NULL,
  precio DECIMAL(10,2) NOT NULL,
  activo BOOLEAN NOT NULL DEFAULT TRUE,
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  actualizado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_servicio),
  UNIQUE KEY uq_servicio_nombre (nombre),
  CONSTRAINT chk_servicio_precio CHECK (precio >= 0)
) ENGINE=InnoDB;

-- Guarda valores configurables por el administrador, por ejemplo:
-- MULTA_CANCELACION y MULTA_INASISTENCIA.
CREATE TABLE parametro (
  id_parametro BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  clave VARCHAR(80) NOT NULL,
  valor_decimal DECIMAL(10,2) NOT NULL,
  descripcion VARCHAR(255) NULL,
  id_usuario BIGINT UNSIGNED NULL,
  actualizado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_parametro),
  UNIQUE KEY uq_parametro_clave (clave),
  KEY ix_parametro_id_usuario (id_usuario),
  CONSTRAINT chk_parametro_valor CHECK (valor_decimal >= 0),
  CONSTRAINT fk_parametro_usuario FOREIGN KEY (id_usuario)
    REFERENCES usuario (id_usuario) ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE cita (
  id_cita BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_cliente BIGINT UNSIGNED NOT NULL,
  id_barbero BIGINT UNSIGNED NOT NULL,
  id_servicio BIGINT UNSIGNED NOT NULL,
  fecha_hora_inicio DATETIME NOT NULL,
  duracion_minutos SMALLINT UNSIGNED NOT NULL,
  precio_acordado DECIMAL(10,2) NOT NULL,
  estado ENUM('PROGRAMADA', 'CONFIRMADA', 'COMPLETADA', 'CANCELADA', 'INASISTENCIA') NOT NULL DEFAULT 'PROGRAMADA',
  notas TEXT NULL,
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  actualizado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id_cita),
  KEY ix_cita_barbero_inicio (id_barbero, fecha_hora_inicio),
  KEY ix_cita_cliente_inicio (id_cliente, fecha_hora_inicio),
  KEY ix_cita_estado_inicio (estado, fecha_hora_inicio),
  CONSTRAINT chk_cita_duracion CHECK (duracion_minutos > 0),
  CONSTRAINT chk_cita_precio CHECK (precio_acordado >= 0),
  CONSTRAINT fk_cita_cliente FOREIGN KEY (id_cliente)
    REFERENCES cliente (id_cliente) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_cita_barbero FOREIGN KEY (id_barbero)
    REFERENCES barbero (id_barbero) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_cita_servicio FOREIGN KEY (id_servicio)
    REFERENCES servicio (id_servicio) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE multa (
  id_multa BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_cita BIGINT UNSIGNED NOT NULL,
  monto DECIMAL(10,2) NOT NULL,
  motivo ENUM('CANCELACION', 'INASISTENCIA') NOT NULL,
  estado ENUM('PENDIENTE', 'PAGADA', 'ANULADA') NOT NULL DEFAULT 'PENDIENTE',
  fecha_aplicacion TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  id_usuario BIGINT UNSIGNED NULL,
  PRIMARY KEY (id_multa),
  UNIQUE KEY uq_multa_id_cita (id_cita),
  KEY ix_multa_estado_fecha (estado, fecha_aplicacion),
  CONSTRAINT chk_multa_monto CHECK (monto >= 0),
  CONSTRAINT fk_multa_cita FOREIGN KEY (id_cita)
    REFERENCES cita (id_cita) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_multa_usuario FOREIGN KEY (id_usuario)
    REFERENCES usuario (id_usuario) ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

-- Un pago puede aplicarse al saldo de una cita o al de una multa.
-- La API debe enviar exactamente uno de id_cita o id_multa (nunca ambos ni ninguno).
-- Para pagos mixtos se registran dos filas, una por cada concepto.
CREATE TABLE pago (
  id_pago BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_cita BIGINT UNSIGNED NULL,
  id_multa BIGINT UNSIGNED NULL,
  monto DECIMAL(10,2) NOT NULL,
  metodo_pago ENUM('EFECTIVO', 'TARJETA', 'SINPE', 'TRANSFERENCIA', 'OTRO') NOT NULL,
  estado ENUM('PENDIENTE', 'COMPLETADO', 'ANULADO') NOT NULL DEFAULT 'COMPLETADO',
  referencia VARCHAR(120) NULL,
  fecha_pago DATETIME NULL DEFAULT CURRENT_TIMESTAMP,
  id_usuario BIGINT UNSIGNED NULL,
  creado_en TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_pago),
  KEY ix_pago_cita_fecha (id_cita, fecha_pago),
  KEY ix_pago_multa_fecha (id_multa, fecha_pago),
  CONSTRAINT chk_pago_monto CHECK (monto > 0),
  CONSTRAINT fk_pago_cita FOREIGN KEY (id_cita)
    REFERENCES cita (id_cita) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_pago_multa FOREIGN KEY (id_multa)
    REFERENCES multa (id_multa) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_pago_usuario FOREIGN KEY (id_usuario)
    REFERENCES usuario (id_usuario) ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

-- Datos iniciales sugeridos; el administrador puede cambiar los precios y multas.
INSERT INTO rol (nombre, descripcion) VALUES
  ('ADMIN', 'Administración del sistema'),
  ('BARBERO', 'Gestión de citas asignadas');

INSERT INTO parametro (clave, valor_decimal, descripcion) VALUES
  ('MULTA_CANCELACION', 0.00, 'Multa configurable por cancelación'),
  ('MULTA_INASISTENCIA', 0.00, 'Multa configurable por inasistencia');

