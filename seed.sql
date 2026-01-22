-- ============================================
-- Script de Datos de Prueba (Seed) para Tabla Empleados
-- ============================================

INSERT INTO empleados (nombre, apellidos, correo, numero_empleado, cargo, fecha_contrato) VALUES
('Juan', 'Pérez García', 'juan.perez@empresa.com', 'EMP001', 'Desarrollador Full Stack', '2023-01-15'),
('Ana', 'López Martínez', 'ana.lopez@empresa.com', 'EMP002', 'Diseñadora UX/UI', '2023-02-10'),
('Carlos', 'Ramírez Sánchez', 'carlos.ramirez@empresa.com', 'EMP003', 'DevOps Engineer', '2023-03-05'),
('Sofía', 'Fernández Ruiz', 'sofia.fernandez@empresa.com', 'EMP004', 'Product Owner', '2023-01-20'),
('Miguel', 'Torres Jiménez', 'miguel.torres@empresa.com', 'EMP005', 'QA Tester', '2023-04-12'),
('Lucía', 'Gómez Díaz', 'lucia.gomez@empresa.com', 'EMP006', 'Data Scientist', '2023-05-01'),
('David', 'Vargas Romero', 'david.vargas@empresa.com', 'EMP007', 'Backend Developer', '2023-02-28'),
('Elena', 'Castro Morales', 'elena.castro@empresa.com', 'EMP008', 'Frontend Developer', '2023-06-15'),
('Javier', 'Ortega Mendoza', 'javier.ortega@empresa.com', 'EMP009', 'System Administrator', '2023-03-22'),
('Marina', 'Soto Gil', 'marina.soto@empresa.com', 'EMP010', 'HR Manager', '2023-01-10'),
('Roberto', 'Nuñez Vidal', 'roberto.nunez@empresa.com', 'EMP011', 'Marketing Specialist', '2023-07-01'),
('Carmen', 'Iglesias Vega', 'carmen.iglesias@empresa.com', 'EMP012', 'Sales Representative', '2023-08-11'),
('Pablo', 'Rubio Marin', 'pablo.rubio@empresa.com', 'EMP013', 'Customer Support', '2023-04-05'),
('Laura', 'Molina Cruz', 'laura.molina@empresa.com', 'EMP014', 'Content Creator', '2023-09-01'),
('Daniel', 'Herrera Cano', 'daniel.herrera@empresa.com', 'EMP015', 'Security Analyst', '2023-05-18'),
('Patricia', 'Garrido Flores', 'patricia.garrido@empresa.com', 'EMP016', 'Database Administrator', '2023-10-10'),
('Alejandro', 'Medina Leon', 'alejandro.medina@empresa.com', 'EMP017', 'Mobile Developer', '2023-06-30'),
('Beatriz', 'Cortes Silva', 'beatriz.cortes@empresa.com', 'EMP018', 'Business Analyst', '2023-11-05'),
('Fernando', 'Rios Aguilar', 'fernando.rios@empresa.com', 'EMP019', 'Network Engineer', '2023-07-20'),
('Gloria', 'Paredes Solis', 'gloria.paredes@empresa.com', 'EMP020', 'Scrum Master', '2023-12-01')
ON CONFLICT (numero_empleado) DO NOTHING;
