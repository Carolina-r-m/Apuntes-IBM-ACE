-- BASE DE DATOS INVENTADA para el ejercicio 02 (cine). Todos los datos son ficticios.
-- Ejecutar entero (F5) en SQL Server Management Studio.

USE master;
GO

DROP DATABASE IF EXISTS CINE_DEMO;
GO

CREATE DATABASE CINE_DEMO;
GO

USE CINE_DEMO;
GO

CREATE TABLE dbo.CINES(
	ID INT PRIMARY KEY,
	NOMBRE VARCHAR(50) NOT NULL,
	CIUDAD VARCHAR(50) NOT NULL
	);

CREATE TABLE dbo.PELICULAS(
	ID INT PRIMARY KEY,
	TITULO VARCHAR(80) NOT NULL,
	DURACION_MIN INT NOT NULL
	);

CREATE TABLE dbo.SESIONES(
	ID INT IDENTITY(1,1) PRIMARY KEY,
	CINE_ID INT NOT NULL REFERENCES dbo.CINES(ID),
	PELICULA_ID INT NOT NULL REFERENCES dbo.PELICULAS(ID),
	FECHA DATE NOT NULL,
	HORA VARCHAR(5) NOT NULL,
	SALA INT NOT NULL,
	PRECIO DECIMAL(5,2) NOT NULL
	);
GO

INSERT INTO dbo.CINES (ID, NOMBRE, CIUDAD) VALUES
  (1, 'Cine Luna',    'Valdelago'),
  (2, 'Cine Sol',     'Montealto'),
  (3, 'Cine Estrella','Riosecas');

INSERT INTO dbo.PELICULAS (ID, TITULO, DURACION_MIN) VALUES
  (1, 'El faro dormido',        102),
  (2, 'Aventuras en el desvan',  88),
  (3, 'La ultima estacion',     125),
  (4, 'Cocina de medianoche',    95);

INSERT INTO dbo.SESIONES (CINE_ID, PELICULA_ID, FECHA, HORA, SALA, PRECIO) VALUES
  (1, 1, '2027-01-15', '16:30', 1, 7.50),
  (1, 2, '2027-01-15', '18:00', 2, 6.00),
  (1, 3, '2027-01-15', '20:15', 1, 8.50),
  (1, 4, '2027-01-16', '21:00', 3, 8.50),
  (2, 1, '2027-01-15', '17:00', 1, 7.00),
  (2, 3, '2027-01-16', '19:30', 2, 8.00),
  (3, 2, '2027-01-15', '16:00', 1, 5.50),
  (3, 4, '2027-01-15', '22:00', 2, 8.50);
GO

-- Comprobacion: 3 cines, 4 peliculas y 8 sesiones
SELECT (SELECT COUNT(*) FROM dbo.CINES) AS CINES,
       (SELECT COUNT(*) FROM dbo.PELICULAS) AS PELICULAS,
       (SELECT COUNT(*) FROM dbo.SESIONES) AS SESIONES;
GO
