-- ============================================
-- Script de creación de tablas para sistema de Registro de Empleados
-- La base de datos empleados_db se crea vía variables de entorno en Docker
-- ============================================

-- ============================================
-- Tabla: empleados
-- ============================================
CREATE TABLE IF NOT EXISTS empleados (
    id SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    apellidos VARCHAR(150) NOT NULL,
    correo VARCHAR(255) NOT NULL UNIQUE,
    numero_empleado VARCHAR(50) NOT NULL UNIQUE,
    cargo VARCHAR(100) NOT NULL,
    fecha_contrato DATE NOT NULL,
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    activo BOOLEAN DEFAULT TRUE,
    
    -- Constraints
    CONSTRAINT correo_formato_valido CHECK (correo ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'),
    CONSTRAINT fecha_contrato_valida CHECK (fecha_contrato <= CURRENT_DATE)
);

-- ============================================
-- Índices para optimizar consultas
-- ============================================
CREATE INDEX idx_empleados_correo ON empleados(correo);
CREATE INDEX idx_empleados_numero_empleado ON empleados(numero_empleado);
CREATE INDEX idx_empleados_activo ON empleados(activo);
CREATE INDEX idx_empleados_fecha_contrato ON empleados(fecha_contrato);

-- ============================================
-- Comentarios en la tabla y columnas
-- ============================================
COMMENT ON TABLE empleados IS 'Tabla principal de empleados registrados en el sistema';
COMMENT ON COLUMN empleados.id IS 'Identificador único autoincrementable';
COMMENT ON COLUMN empleados.nombre IS 'Nombre(s) del empleado';
COMMENT ON COLUMN empleados.apellidos IS 'Apellidos del empleado';
COMMENT ON COLUMN empleados.correo IS 'Correo electrónico único del empleado';
COMMENT ON COLUMN empleados.numero_empleado IS 'Número de empleado único asignado';
COMMENT ON COLUMN empleados.cargo IS 'Cargo o puesto del empleado';
COMMENT ON COLUMN empleados.fecha_contrato IS 'Fecha de inicio del contrato';
COMMENT ON COLUMN empleados.fecha_registro IS 'Timestamp de cuando se creó el registro';
COMMENT ON COLUMN empleados.activo IS 'Indica si el empleado está activo en el sistema';

-- ============================================
-- Datos de ejemplo (opcional - comentado)
-- ============================================
/*
INSERT INTO empleados (nombre, apellidos, correo, numero_empleado, cargo, fecha_contrato) 
VALUES 
    ('Juan', 'Pérez García', 'juan.perez@empresa.com', 'EMP001', 'Desarrollador Senior', '2024-01-15'),
    ('María', 'López Rodríguez', 'maria.lopez@empresa.com', 'EMP002', 'Diseñadora UX/UI', '2024-02-01'),
    ('Carlos', 'Sánchez Martínez', 'carlos.sanchez@empresa.com', 'EMP003', 'Project Manager', '2024-03-10');
*/

-- ============================================
-- Función para validar y registrar empleados
-- ============================================
CREATE OR REPLACE FUNCTION registrar_empleado(
    p_nombre VARCHAR,
    p_apellidos VARCHAR,
    p_correo VARCHAR,
    p_numero_empleado VARCHAR,
    p_cargo VARCHAR,
    p_fecha_contrato DATE
)
RETURNS TABLE(
    success BOOLEAN,
    message TEXT,
    empleado_id INTEGER
) 
LANGUAGE plpgsql
AS $$
DECLARE
    v_empleado_id INTEGER;
BEGIN
    -- Intentar insertar el nuevo empleado
    INSERT INTO empleados (nombre, apellidos, correo, numero_empleado, cargo, fecha_contrato)
    VALUES (p_nombre, p_apellidos, p_correo, p_numero_empleado, p_cargo, p_fecha_contrato)
    RETURNING id INTO v_empleado_id;
    
    -- Retornar éxito
    RETURN QUERY SELECT TRUE, 'Empleado registrado exitosamente'::TEXT, v_empleado_id;
    
EXCEPTION
    WHEN unique_violation THEN
        -- Manejar violación de unicidad
        IF SQLERRM LIKE '%correo%' THEN
            RETURN QUERY SELECT FALSE, 'El correo electrónico ya está registrado'::TEXT, NULL::INTEGER;
        ELSIF SQLERRM LIKE '%numero_empleado%' THEN
            RETURN QUERY SELECT FALSE, 'El número de empleado ya está registrado'::TEXT, NULL::INTEGER;
        ELSE
            RETURN QUERY SELECT FALSE, 'Registro duplicado'::TEXT, NULL::INTEGER;
        END IF;
    WHEN check_violation THEN
        -- Manejar violación de constraints
        RETURN QUERY SELECT FALSE, 'Datos inválidos: ' || SQLERRM::TEXT, NULL::INTEGER;
    WHEN OTHERS THEN
        -- Manejar otros errores
        RETURN QUERY SELECT FALSE, 'Error al registrar empleado: ' || SQLERRM::TEXT, NULL::INTEGER;
END;
$$;

-- ============================================
-- Vista para consultar empleados activos
-- ============================================
CREATE OR REPLACE VIEW empleados_activos AS
SELECT 
    id,
    nombre,
    apellidos,
    nombre || ' ' || apellidos AS nombre_completo,
    correo,
    numero_empleado,
    cargo,
    fecha_contrato,
    fecha_registro,
    EXTRACT(YEAR FROM AGE(CURRENT_DATE, fecha_contrato)) AS anios_servicio
FROM empleados
WHERE activo = TRUE
ORDER BY fecha_contrato DESC;

-- ============================================
-- Permisos (ajustar según necesidades)
-- ============================================
-- GRANT SELECT, INSERT, UPDATE ON empleados TO app_user;
-- GRANT USAGE, SELECT ON SEQUENCE empleados_id_seq TO app_user;
-- GRANT EXECUTE ON FUNCTION registrar_empleado TO app_user;

-- ============================================
-- Verificación
-- ============================================
SELECT 'Base de datos y tabla creadas exitosamente' AS status;
