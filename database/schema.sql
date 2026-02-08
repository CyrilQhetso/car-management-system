-- Car Management System Database Schema
CREATE DATABASE IF NOT EXISTS car_management_db;
USE car_management_db;

CREATE TABLE IF NOT EXISTS users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS vehicles (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    make VARCHAR(100) NOT NULL,
    model VARCHAR(100) NOT NULL,
    year_of_manufacture INT NOT NULL,
    entered_by VARCHAR(50) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (entered_by) REFERENCES users(username) ON DELETE CASCADE
);

-- Insert default users (passwords are BCrypt hashed for "1234")
-- Note: The application will create these users automatically on first run

-- Sample data for testing
INSERT INTO users (username, password, role) VALUES 
    ('data', '$2a$10$XYZ...', 'DATA_ENTRY'),
    ('admin', '$2a$10$ABC...', 'ADMIN')
ON DUPLICATE KEY UPDATE username=username;

-- Create indexes for better performance
CREATE INDEX idx_vehicles_entered_by ON vehicles(entered_by);
CREATE INDEX idx_vehicles_year ON vehicles(year_of_manufacture);
CREATE INDEX idx_users_username ON users(username);

-- View to get all vehicles with user information
CREATE OR REPLACE VIEW vehicle_details AS
SELECT 
    v.id,
    v.make,
    v.model,
    v.year_of_manufacture,
    v.entered_by,
    u.role as user_role,
    v.created_at
FROM vehicles v
JOIN users u ON v.entered_by = u.username
ORDER BY v.created_at DESC;

-- Stored procedure to get vehicles by user
DELIMITER //
CREATE PROCEDURE GetVehiclesByUser(IN username VARCHAR(50))
BEGIN
    SELECT * FROM vehicles WHERE entered_by = username ORDER BY created_at DESC;
END //
DELIMITER ;

-- Stored procedure to get all vehicles
DELIMITER //
CREATE PROCEDURE GetAllVehicles()
BEGIN
    SELECT * FROM vehicles ORDER BY created_at DESC;
END //
DELIMITER ;

COMMIT;