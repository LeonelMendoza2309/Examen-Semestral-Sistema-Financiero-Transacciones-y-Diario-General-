

DROP DATABASE IF EXISTS sistema_financiero;

CREATE DATABASE sistema_financiero
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE sistema_financiero;

-- ============================================================
-- 1. TABLAS DE SEGURIDAD Y PERMISOS
-- ============================================================

CREATE TABLE modulos (
    id      INT AUTO_INCREMENT PRIMARY KEY,
    nombre  VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE roles (
    id             INT AUTO_INCREMENT PRIMARY KEY,
    nombre         VARCHAR(50) NOT NULL UNIQUE,
    descripcion    VARCHAR(150) NULL,
    control_total  TINYINT(1) NOT NULL DEFAULT 0,
    estado         TINYINT(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB;

CREATE TABLE rol_modulo (
    id_rol     INT NOT NULL,
    id_modulo  INT NOT NULL,
    PRIMARY KEY (id_rol, id_modulo),
    CONSTRAINT fk_rol_modulo_rol
        FOREIGN KEY (id_rol) REFERENCES roles(id),
    CONSTRAINT fk_rol_modulo_modulo
        FOREIGN KEY (id_modulo) REFERENCES modulos(id)
) ENGINE=InnoDB;

CREATE TABLE usuarios (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    usuario         VARCHAR(50) NOT NULL UNIQUE,
    nombre          VARCHAR(100) NOT NULL,
    correo          VARCHAR(100) NULL UNIQUE,
    password        VARBINARY(64) NOT NULL COMMENT 'Hash SHA-512 de 64 bytes',
    estado          TINYINT(1) NOT NULL DEFAULT 1,
    fecha_creacion  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    creado_por      INT NULL,
    CONSTRAINT fk_usuarios_creado_por
        FOREIGN KEY (creado_por) REFERENCES usuarios(id)
) ENGINE=InnoDB;

CREATE TABLE usuario_rol (
    id_usuario  INT NOT NULL,
    id_rol      INT NOT NULL,
    PRIMARY KEY (id_usuario, id_rol),
    CONSTRAINT fk_usuario_rol_usuario
        FOREIGN KEY (id_usuario) REFERENCES usuarios(id),
    CONSTRAINT fk_usuario_rol_rol
        FOREIGN KEY (id_rol) REFERENCES roles(id)
) ENGINE=InnoDB;

-- ============================================================
-- 2. CATALOGO DE CUENTAS
-- ============================================================

CREATE TABLE cuentas (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    codigo          VARCHAR(20) NOT NULL UNIQUE,
    nombre          VARCHAR(100) NOT NULL,
    clase           TINYINT NOT NULL,
    naturaleza      ENUM('Deudora', 'Acreedora') NOT NULL,
    estado          TINYINT(1) NOT NULL DEFAULT 1,
    registrado_por  INT NOT NULL,
    fecha_registro  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_cuentas_clase CHECK (clase BETWEEN 1 AND 7),
    CONSTRAINT fk_cuentas_registrado_por
        FOREIGN KEY (registrado_por) REFERENCES usuarios(id)
) ENGINE=InnoDB;

-- ============================================================
-- 3. DIARIO GENERAL
-- ============================================================

CREATE TABLE transacciones (
    id                INT AUTO_INCREMENT PRIMARY KEY,
    fecha             DATE NOT NULL,
    descripcion       VARCHAR(200) NOT NULL,
    estado            ENUM('Activa', 'Anulada') NOT NULL DEFAULT 'Activa',
    registrado_por    INT NOT NULL,
    fecha_registro    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    anulado_por       INT NULL,
    fecha_anulacion   DATETIME NULL,
    motivo_anulacion  VARCHAR(200) NULL,
    CONSTRAINT fk_transacciones_registrado_por
        FOREIGN KEY (registrado_por) REFERENCES usuarios(id),
    CONSTRAINT fk_transacciones_anulado_por
        FOREIGN KEY (anulado_por) REFERENCES usuarios(id)
) ENGINE=InnoDB;

CREATE TABLE detalle_transaccion (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    id_transaccion  INT NOT NULL,
    id_cuenta       INT NOT NULL,
    debe            DECIMAL(14,2) NOT NULL DEFAULT 0.00,
    haber           DECIMAL(14,2) NOT NULL DEFAULT 0.00,
    CONSTRAINT chk_detalle_valores CHECK (
        debe >= 0 AND haber >= 0 AND
        NOT (debe = 0 AND haber = 0) AND
        NOT (debe > 0 AND haber > 0)
    ),
    CONSTRAINT fk_detalle_transaccion
        FOREIGN KEY (id_transaccion) REFERENCES transacciones(id),
    CONSTRAINT fk_detalle_cuenta
        FOREIGN KEY (id_cuenta) REFERENCES cuentas(id)
) ENGINE=InnoDB;

-- ============================================================
-- 4. INFORMES Y AUTORIZACION
-- ============================================================

CREATE TABLE informes (
    id                  INT AUTO_INCREMENT PRIMARY KEY,
    tipo                ENUM(
                            'Diario general',
                            'Estado de resultados',
                            'Balance general'
                        ) NOT NULL,
    fecha_desde         DATE NOT NULL,
    fecha_hasta         DATE NOT NULL,
    generado_por        INT NOT NULL,
    fecha_generacion    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    contenido_json      LONGTEXT NOT NULL,
    hash_contenido      CHAR(128) NOT NULL,
    estado              ENUM('Pendiente', 'Autorizado') NOT NULL DEFAULT 'Pendiente',
    firma               VARBINARY(1024) NULL,
    huella_certificado  VARCHAR(64) NULL,
    autorizado_por      INT NULL,
    fecha_autorizacion  DATETIME NULL,
    CONSTRAINT chk_informe_fechas CHECK (fecha_hasta >= fecha_desde),
    CONSTRAINT fk_informes_generado_por
        FOREIGN KEY (generado_por) REFERENCES usuarios(id),
    CONSTRAINT fk_informes_autorizado_por
        FOREIGN KEY (autorizado_por) REFERENCES usuarios(id)
) ENGINE=InnoDB;

-- ============================================================
-- 5. AUDITORIA
-- ============================================================

CREATE TABLE audit_logs (
    id                  BIGINT AUTO_INCREMENT PRIMARY KEY,
    table_name          VARCHAR(50) NOT NULL,
    record_id           INT NOT NULL,
    action              ENUM(
                            'INSERT',
                            'UPDATE',
                            'DELETE',
                            'AUTHORIZE',
                            'ANULAR'
                        ) NOT NULL,
    user_id             INT NULL,
    created_at          TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ip_address          VARCHAR(45) NULL,
    valores_anteriores  JSON NULL,
    valores_nuevos      JSON NULL,
    CONSTRAINT fk_audit_user
        FOREIGN KEY (user_id) REFERENCES usuarios(id)
) ENGINE=InnoDB;

-- ============================================================
-- 6. TRIGGERS DE PROTECCION
-- ============================================================

DELIMITER $$

CREATE TRIGGER trg_usuarios_no_delete
BEFORE DELETE ON usuarios
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se pueden eliminar usuarios; solo desactivarlos';
END$$

-- NUEVO: las cuentas no se borran, solo se desactivan
CREATE TRIGGER trg_cuentas_no_delete
BEFORE DELETE ON cuentas
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se pueden eliminar cuentas; solo desactivarlas';
END$$

CREATE TRIGGER trg_transacciones_no_delete
BEFORE DELETE ON transacciones
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se pueden eliminar transacciones; solo anularlas';
END$$

CREATE TRIGGER trg_detalle_no_delete
BEFORE DELETE ON detalle_transaccion
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se pueden eliminar lineas de una transaccion';
END$$

CREATE TRIGGER trg_audit_no_update
BEFORE UPDATE ON audit_logs
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La bitacora de auditoria no se puede modificar';
END$$

CREATE TRIGGER trg_audit_no_delete
BEFORE DELETE ON audit_logs
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La bitacora de auditoria no se puede eliminar';
END$$

DELIMITER ;

-- ============================================================
-- 7. PROCEDIMIENTOS ALMACENADOS
-- ============================================================

DELIMITER $$

CREATE PROCEDURE sp_login_usuario(IN p_usuario VARCHAR(50))
BEGIN
    SELECT id, usuario, nombre, password, estado
    FROM usuarios
    WHERE usuario = p_usuario
    LIMIT 1;
END$$

CREATE PROCEDURE sp_login_correo(IN p_correo VARCHAR(100))
BEGIN
    SELECT id, usuario, nombre, correo, password, estado
    FROM usuarios
    WHERE LOWER(correo) = LOWER(TRIM(p_correo))
    LIMIT 1;
END$$

CREATE PROCEDURE sp_permisos_usuario(IN p_id_usuario INT)
BEGIN
    SELECT DISTINCT m.id, m.nombre
    FROM modulos m
    WHERE EXISTS (
        SELECT 1
        FROM usuario_rol ur
        INNER JOIN roles r
            ON r.id = ur.id_rol
           AND r.estado = 1
        WHERE ur.id_usuario = p_id_usuario
          AND (
                r.control_total = 1
                OR EXISTS (
                    SELECT 1
                    FROM rol_modulo rm
                    WHERE rm.id_rol = r.id
                      AND rm.id_modulo = m.id
                )
          )
    )
    ORDER BY m.id;
END$$

CREATE PROCEDURE sp_registrar_auditoria(
    IN p_tabla VARCHAR(50),
    IN p_registro INT,
    IN p_accion VARCHAR(20),
    IN p_usuario INT,
    IN p_ip VARCHAR(45),
    IN p_anterior JSON,
    IN p_nuevo JSON
)
BEGIN
    INSERT INTO audit_logs (
        table_name,
        record_id,
        action,
        user_id,
        ip_address,
        valores_anteriores,
        valores_nuevos
    )
    VALUES (
        p_tabla,
        p_registro,
        p_accion,
        p_usuario,
        p_ip,
        p_anterior,
        p_nuevo
    );
END$$

DELIMITER ;

-- ============================================================
-- 8. DATOS INICIALES: MODULOS
-- ============================================================

INSERT INTO modulos (nombre) VALUES
    ('Usuarios'),
    ('Roles y permisos'),
    ('Catálogo de cuentas'),
    ('Diario general'),
    ('Informes'),
    ('Autorización y firma'),
    ('Auditoría');

-- ============================================================
-- 9. DATOS INICIALES: ROLES
-- ============================================================

INSERT INTO roles (nombre, descripcion, control_total) VALUES
    ('Administrador', 'Control total del sistema', 1),
    ('Gerente Financiero', 'Revisa y autoriza informes', 0),
    ('Contador', 'Registra cuentas y transacciones', 0);

-- Permisos del Gerente Financiero.
INSERT INTO rol_modulo (id_rol, id_modulo)
SELECT r.id, m.id
FROM roles r
INNER JOIN modulos m
WHERE r.nombre = 'Gerente Financiero'
  AND m.nombre IN (
      'Catálogo de cuentas',
      'Diario general',
      'Informes',
      'Autorización y firma',
      'Auditoría'
  );

-- Permisos del Contador.
INSERT INTO rol_modulo (id_rol, id_modulo)
SELECT r.id, m.id
FROM roles r
INNER JOIN modulos m
WHERE r.nombre = 'Contador'
  AND m.nombre IN (
      'Catálogo de cuentas',
      'Diario general',
      'Informes'
  );

-- El Administrador tiene control_total = 1, por lo que
-- sp_permisos_usuario le devuelve todos los módulos.

-- ============================================================
-- 10. USUARIOS INICIALES DE PRUEBA
-- ============================================================

-- Los tres usuarios utilizan la clave inicial 123456.
-- El hash se genera con SHA-512 para mantener compatibilidad
-- con el código actual de la aplicación.

INSERT INTO usuarios (usuario, nombre, correo, password) VALUES
    ('admin',    'Administrador',      'admin@sistemafinanciero.com',    UNHEX(SHA2('123456', 512))),
    ('contador', 'Contador de prueba', 'contador@sistemafinanciero.com', UNHEX(SHA2('123456', 512))),
    ('gerente',  'Gerente Financiero', 'gerente@sistemafinanciero.com',  UNHEX(SHA2('123456', 512)));

-- Asignar el rol Administrador.
INSERT INTO usuario_rol (id_usuario, id_rol)
SELECT u.id, r.id
FROM usuarios u
CROSS JOIN roles r
WHERE u.usuario = 'admin'
  AND r.nombre = 'Administrador';

-- Asignar el rol Contador.
INSERT INTO usuario_rol (id_usuario, id_rol)
SELECT u.id, r.id
FROM usuarios u
CROSS JOIN roles r
WHERE u.usuario = 'contador'
  AND r.nombre = 'Contador';

-- Asignar el rol Gerente Financiero.
INSERT INTO usuario_rol (id_usuario, id_rol)
SELECT u.id, r.id
FROM usuarios u
CROSS JOIN roles r
WHERE u.usuario = 'gerente'
  AND r.nombre = 'Gerente Financiero';

-- ============================================================
-- 11. CUENTAS DE EJEMPLO
-- ============================================================

INSERT INTO cuentas (
    codigo,
    nombre,
    clase,
    naturaleza,
    registrado_por
)
SELECT
    c.codigo,
    c.nombre,
    c.clase,
    c.naturaleza,
    u.id
FROM usuarios u
CROSS JOIN (
    SELECT '1101' AS codigo, 'Caja' AS nombre,
           1 AS clase, 'Deudora' AS naturaleza
    UNION ALL
    SELECT '2101', 'Cuentas por pagar', 2, 'Acreedora'
    UNION ALL
    SELECT '3101', 'Capital social', 3, 'Acreedora'
    UNION ALL
    SELECT '4101', 'Ventas', 4, 'Acreedora'
    UNION ALL
    SELECT '5101', 'Costo de ventas', 5, 'Deudora'
    UNION ALL
    SELECT '6101', 'Gastos administrativos', 6, 'Deudora'
) AS c
WHERE u.usuario = 'admin';

-- ============================================================
-- 12. CUENTAS ADICIONALES
-- ============================================================

INSERT INTO cuentas (codigo, nombre, clase, naturaleza, registrado_por)
SELECT c.codigo, c.nombre, c.clase, c.naturaleza, u.id
FROM usuarios u
CROSS JOIN (
    SELECT '1102' AS codigo, 'Bancos' AS nombre, 1 AS clase, 'Deudora' AS naturaleza
    UNION ALL SELECT '1103', 'Cuentas por cobrar', 1, 'Deudora'
    UNION ALL SELECT '1104', 'Inventario de mercancía', 1, 'Deudora'
    UNION ALL SELECT '1201', 'Equipo de oficina', 1, 'Deudora'
    UNION ALL SELECT '2102', 'Préstamos por pagar', 2, 'Acreedora'
    UNION ALL SELECT '4102', 'Ingresos por servicios', 4, 'Acreedora'
    UNION ALL SELECT '6102', 'Salarios', 6, 'Deudora'
    UNION ALL SELECT '6103', 'Alquiler', 6, 'Deudora'
    UNION ALL SELECT '6104', 'Servicios públicos', 6, 'Deudora'
    UNION ALL SELECT '6105', 'Papelería y útiles', 6, 'Deudora'
) AS c
WHERE u.usuario = 'admin';

-- ============================================================
-- 13. MOVIMIENTOS DE PRUEBA (enero a noviembre 2026)
-- Cada fila = un asiento: una linea al debe y otra al haber
-- ============================================================

CREATE TEMPORARY TABLE tmp_datos (
    fecha DATE NOT NULL,
    descripcion VARCHAR(200) NOT NULL,
    cod_debe VARCHAR(20) NOT NULL,
    cod_haber VARCHAR(20) NOT NULL,
    monto DECIMAL(14,2) NOT NULL,
    usuario VARCHAR(50) NOT NULL,
    estado VARCHAR(10) NOT NULL DEFAULT 'Activa',
    motivo VARCHAR(200) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO tmp_datos (fecha, descripcion, cod_debe, cod_haber, monto, usuario, estado, motivo) VALUES
-- Enero
('2026-01-05', 'Aporte inicial de capital en efectivo',        '1101', '3101', 50000.00, 'admin',    'Activa', NULL),
('2026-01-06', 'Aporte de capital depositado en banco',        '1102', '3101', 30000.00, 'admin',    'Activa', NULL),
('2026-01-08', 'Compra de equipo de oficina pagada por banco', '1201', '1102',  4500.00, 'contador', 'Activa', NULL),
('2026-01-12', 'Compra de mercancía a crédito',                '1104', '2101',  8000.00, 'contador', 'Activa', NULL),
('2026-01-15', 'Venta de mercancía al contado',                '1101', '4101',  3200.00, 'contador', 'Activa', NULL),
('2026-01-15', 'Costo de ventas de la venta al contado',       '5101', '1104',  1900.00, 'contador', 'Activa', NULL),
('2026-01-20', 'Pago de alquiler de enero',                    '6103', '1102',  1200.00, 'contador', 'Activa', NULL),
('2026-01-25', 'Pago de salarios de enero',                    '6102', '1102',  3500.00, 'contador', 'Activa', NULL),
('2026-01-28', 'Pago de servicios públicos de enero',          '6104', '1101',   320.00, 'contador', 'Activa', NULL),
-- Febrero
('2026-02-02', 'Depósito de efectivo en el banco',             '1102', '1101',  5000.00, 'contador', 'Activa', NULL),
('2026-02-05', 'Venta de mercancía a crédito',                 '1103', '4101',  4800.00, 'contador', 'Activa', NULL),
('2026-02-05', 'Costo de ventas de la venta a crédito',        '5101', '1104',  2900.00, 'contador', 'Activa', NULL),
('2026-02-10', 'Pago a proveedor por transferencia',           '2101', '1102',  4000.00, 'contador', 'Activa', NULL),
('2026-02-14', 'Ingreso por servicio de consultoría',          '1101', '4102',  1500.00, 'admin',    'Activa', NULL),
('2026-02-20', 'Pago de alquiler de febrero',                  '6103', '1102',  1200.00, 'contador', 'Activa', NULL),
('2026-02-25', 'Pago de salarios de febrero',                  '6102', '1102',  3500.00, 'contador', 'Activa', NULL),
('2026-02-27', 'Compra de papelería y útiles',                 '6105', '1101',   450.00, 'contador', 'Anulada', 'Monto registrado por error'),
-- Marzo
('2026-03-03', 'Cobro a cliente por transferencia',            '1102', '1103',  2500.00, 'contador', 'Activa', NULL),
('2026-03-07', 'Venta de mercancía al contado',                '1101', '4101',  5600.00, 'contador', 'Activa', NULL),
('2026-03-07', 'Costo de ventas de la venta de marzo',         '5101', '1104',  3400.00, 'contador', 'Activa', NULL),
('2026-03-12', 'Préstamo bancario recibido',                   '1102', '2102', 20000.00, 'admin',    'Activa', NULL),
('2026-03-18', 'Compra de mercancía a crédito',                '1104', '2101',  9500.00, 'contador', 'Activa', NULL),
('2026-03-20', 'Pago de alquiler de marzo',                    '6103', '1102',  1200.00, 'contador', 'Activa', NULL),
('2026-03-25', 'Pago de salarios de marzo',                    '6102', '1102',  3500.00, 'contador', 'Activa', NULL),
('2026-03-29', 'Pago de servicios públicos (duplicado)',       '6104', '1101',   345.00, 'contador', 'Anulada', 'Transacción duplicada'),
-- Abril
('2026-04-04', 'Venta de mercancía a crédito',                 '1103', '4101',  6200.00, 'contador', 'Activa', NULL),
('2026-04-04', 'Costo de ventas de la venta a crédito',        '5101', '1104',  3700.00, 'contador', 'Activa', NULL),
('2026-04-10', 'Pago de cuota del préstamo bancario',          '2102', '1102',  1500.00, 'contador', 'Activa', NULL),
('2026-04-15', 'Ingreso por servicios de asesoría',            '1102', '4102',  2200.00, 'admin',    'Activa', NULL),
('2026-04-20', 'Pago de alquiler de abril',                    '6103', '1102',  1200.00, 'contador', 'Activa', NULL),
('2026-04-25', 'Pago de salarios de abril',                    '6102', '1102',  3500.00, 'contador', 'Activa', NULL),
-- Mayo
('2026-05-02', 'Cobro a cliente por transferencia',            '1102', '1103',  3000.00, 'contador', 'Activa', NULL),
('2026-05-09', 'Venta de mercancía al contado',                '1101', '4101',  4100.00, 'contador', 'Activa', NULL),
('2026-05-09', 'Costo de ventas de la venta de mayo',          '5101', '1104',  2500.00, 'contador', 'Activa', NULL),
('2026-05-14', 'Compra de mercancía pagada por banco',         '1104', '1102',  5200.00, 'contador', 'Activa', NULL),
('2026-05-20', 'Pago de alquiler de mayo',                     '6103', '1102',  1200.00, 'contador', 'Activa', NULL),
('2026-05-25', 'Pago de salarios de mayo',                     '6102', '1102',  3500.00, 'contador', 'Activa', NULL),
('2026-05-30', 'Compra de papelería y útiles',                 '6105', '1101',    98.50, 'contador', 'Activa', NULL),
-- Junio
('2026-06-05', 'Venta de mercancía a crédito',                 '1103', '4101',  7300.00, 'contador', 'Activa', NULL),
('2026-06-05', 'Costo de ventas de la venta a crédito',        '5101', '1104',  4400.00, 'contador', 'Activa', NULL),
('2026-06-12', 'Pago a proveedor por transferencia',           '2101', '1102',  5000.00, 'contador', 'Activa', NULL),
('2026-06-18', 'Depósito de efectivo en el banco (duplicado)', '1102', '1101',  6000.00, 'contador', 'Anulada', 'Depósito registrado dos veces'),
('2026-06-20', 'Pago de alquiler de junio',                    '6103', '1102',  1200.00, 'contador', 'Activa', NULL),
('2026-06-25', 'Pago de salarios de junio',                    '6102', '1102',  3500.00, 'contador', 'Activa', NULL),
-- Julio
('2026-07-03', 'Venta de mercancía al contado',                '1101', '4101',  3900.00, 'contador', 'Activa', NULL),
('2026-07-03', 'Costo de ventas de la venta de julio',         '5101', '1104',  2300.00, 'contador', 'Activa', NULL),
('2026-07-10', 'Pago de cuota del préstamo bancario',          '2102', '1102',  1500.00, 'contador', 'Activa', NULL),
('2026-07-20', 'Pago de alquiler de julio',                    '6103', '1102',  1200.00, 'contador', 'Activa', NULL),
('2026-07-25', 'Pago de salarios de julio',                    '6102', '1102',  3500.00, 'contador', 'Activa', NULL),
-- Agosto
('2026-08-06', 'Ingreso por servicios de consultoría',         '1102', '4102',  2800.00, 'admin',    'Activa', NULL),
('2026-08-10', 'Compra de mercancía a crédito',                '1104', '2101',  6000.00, 'contador', 'Activa', NULL),
('2026-08-20', 'Pago de alquiler de agosto',                   '6103', '1102',  1200.00, 'contador', 'Activa', NULL),
('2026-08-25', 'Pago de salarios de agosto',                   '6102', '1102',  3500.00, 'contador', 'Activa', NULL),
-- Septiembre
('2026-09-02', 'Venta de mercancía a crédito',                 '1103', '4101',  5400.00, 'contador', 'Activa', NULL),
('2026-09-02', 'Costo de ventas de la venta a crédito',        '5101', '1104',  3200.00, 'contador', 'Activa', NULL),
('2026-09-15', 'Cobro a cliente por transferencia',            '1102', '1103',  4500.00, 'contador', 'Activa', NULL),
('2026-09-20', 'Pago de alquiler de septiembre',               '6103', '1102',  1200.00, 'contador', 'Activa', NULL),
('2026-09-25', 'Pago de salarios de septiembre',               '6102', '1102',  3500.00, 'contador', 'Activa', NULL),
-- Octubre
('2026-10-05', 'Venta de mercancía al contado',                '1101', '4101',  6800.00, 'contador', 'Activa', NULL),
('2026-10-05', 'Costo de ventas de la venta de octubre',       '5101', '1104',  4100.00, 'contador', 'Activa', NULL),
('2026-10-12', 'Compra de mercancía a crédito',                '1104', '2101',  7000.00, 'contador', 'Activa', NULL),
('2026-10-20', 'Pago de alquiler de octubre',                  '6103', '1102',  1200.00, 'contador', 'Activa', NULL),
('2026-10-25', 'Pago de salarios de octubre',                  '6102', '1102',  3500.00, 'contador', 'Activa', NULL),
-- Noviembre
('2026-11-04', 'Pago de cuota del préstamo bancario',          '2102', '1102',  1500.00, 'contador', 'Activa', NULL),
('2026-11-10', 'Venta de mercancía a crédito',                 '1103', '4101',  8200.00, 'contador', 'Activa', NULL),
('2026-11-10', 'Costo de ventas de la venta a crédito',        '5101', '1104',  4800.00, 'contador', 'Activa', NULL),
('2026-11-18', 'Pago a proveedor por transferencia',           '2101', '1102',  6000.00, 'contador', 'Activa', NULL),
('2026-11-27', 'Cobro a cliente por transferencia',            '1102', '1103',  6000.00, 'contador', 'Activa', NULL);

INSERT INTO transacciones (
    fecha, descripcion, estado, registrado_por, fecha_registro,
    anulado_por, fecha_anulacion, motivo_anulacion
)
SELECT d.fecha, d.descripcion, d.estado, ur.id,
       TIMESTAMP(d.fecha, '09:00:00'),
       IF(d.estado = 'Anulada', g.id, NULL),
       IF(d.estado = 'Anulada', TIMESTAMP(DATE_ADD(d.fecha, INTERVAL 1 DAY), '10:00:00'), NULL),
       d.motivo
FROM tmp_datos d
INNER JOIN usuarios ur ON ur.usuario = d.usuario
INNER JOIN usuarios g  ON g.usuario = 'gerente'
ORDER BY d.fecha;

INSERT INTO detalle_transaccion (id_transaccion, id_cuenta, debe, haber)
SELECT t.id,
       IF(l.lado = 1, cd.id, ch.id),
       IF(l.lado = 1, d.monto, 0),
       IF(l.lado = 1, 0, d.monto)
FROM tmp_datos d
INNER JOIN transacciones t ON t.fecha = d.fecha AND t.descripcion = d.descripcion
INNER JOIN cuentas cd ON cd.codigo = d.cod_debe
INNER JOIN cuentas ch ON ch.codigo = d.cod_haber
CROSS JOIN (SELECT 1 AS lado UNION ALL SELECT 2) l
ORDER BY t.id, l.lado;

DROP TEMPORARY TABLE tmp_datos;

-- ============================================================
-- 14. VERIFICACION (una sola tabla; comparar con "esperado")
-- ============================================================

SELECT 'Usuarios' AS revision, COUNT(*) AS resultado, 3 AS esperado FROM usuarios
UNION ALL SELECT 'Cuentas', COUNT(*), 16 FROM cuentas
UNION ALL SELECT 'Asientos', COUNT(*), 68 FROM transacciones
UNION ALL SELECT 'Asientos anulados', COUNT(*), 3 FROM transacciones WHERE estado = 'Anulada'
UNION ALL SELECT 'Lineas de detalle', COUNT(*), 136 FROM detalle_transaccion
UNION ALL SELECT 'Asientos descuadrados', COUNT(*), 0 FROM (
    SELECT id_transaccion FROM detalle_transaccion
    GROUP BY id_transaccion HAVING SUM(debe) <> SUM(haber)
) x;


-- FIN DEL SCRIPT
