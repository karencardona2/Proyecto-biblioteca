/* ===========================================================
   BD: BibliotecaDB  (SQL Server)
   ===========================================================*/
IF DB_ID(N'BibliotecaDB') IS NULL
    CREATE DATABASE BibliotecaDB;
GO
USE BibliotecaDB;
GO

/* Limpieza segura si re-ejecutas el script */
DROP TABLE IF EXISTS dbo.Publicacion_Descriptor;
DROP TABLE IF EXISTS dbo.Publicacion_Autor;
DROP TABLE IF EXISTS dbo.Publicacion;
DROP TABLE IF EXISTS dbo.NumeroSeriado;
DROP TABLE IF EXISTS dbo.TituloSeriado;
DROP TABLE IF EXISTS dbo.Descriptor;
DROP TABLE IF EXISTS dbo.Autor;
DROP TABLE IF EXISTS dbo.Editorial;
DROP TABLE IF EXISTS dbo.Ubicacion;
GO

/* UBICACION */
CREATE TABLE dbo.Ubicacion (
  id_ubicacion INT IDENTITY(1,1) PRIMARY KEY,
  pais   NVARCHAR(80) NOT NULL,
  region NVARCHAR(80) NULL,
  ciudad NVARCHAR(80) NOT NULL
);

/* EDITORIAL */
CREATE TABLE dbo.Editorial (
  id_editorial INT IDENTITY(1,1) PRIMARY KEY,
  nombre       NVARCHAR(150) NOT NULL UNIQUE,
  sitio_web    NVARCHAR(200) NULL,
  id_ubicacion INT NOT NULL,
  CONSTRAINT fk_editorial_ubicacion
    FOREIGN KEY (id_ubicacion) REFERENCES dbo.Ubicacion(id_ubicacion)
      ON UPDATE NO ACTION ON DELETE NO ACTION
);

/* AUTOR */
CREATE TABLE dbo.Autor (
  id_autor INT IDENTITY(1,1) PRIMARY KEY,
  tipo_autor NVARCHAR(12) NOT NULL,
  nombres   NVARCHAR(80) NULL,
  apellidos NVARCHAR(80) NULL,
  nombre_corporativo NVARCHAR(160) NULL,
  CONSTRAINT chk_autor_tipo
    CHECK (tipo_autor IN (N'PERSONA',N'CORPORATIVO')),
  CONSTRAINT chk_autor_nombre
    CHECK (
      (tipo_autor = N'PERSONA' AND nombres IS NOT NULL AND apellidos IS NOT NULL AND nombre_corporativo IS NULL)
      OR
      (tipo_autor = N'CORPORATIVO' AND nombre_corporativo IS NOT NULL AND nombres IS NULL AND apellidos IS NULL)
    )
);

/* TITULO SERIADO (revista/colección) */
CREATE TABLE dbo.TituloSeriado (
  id_titulo_seriado INT IDENTITY(1,1) PRIMARY KEY,
  titulo_seriado NVARCHAR(200) NOT NULL,
  issn NVARCHAR(20) NULL UNIQUE
);

/* NUMERO SERIADO (Volumen/Número/Año) */
CREATE TABLE dbo.NumeroSeriado (
  id_numero_seriado INT IDENTITY(1,1) PRIMARY KEY,
  id_titulo_seriado INT NOT NULL,
  volumen NVARCHAR(20) NULL,
  numero  NVARCHAR(20) NULL,
  mes     NVARCHAR(15) NULL,
  anio    INT NOT NULL,
  CONSTRAINT fk_issue_serial
    FOREIGN KEY (id_titulo_seriado) REFERENCES dbo.TituloSeriado(id_titulo_seriado)
      ON UPDATE NO ACTION ON DELETE NO ACTION,
  CONSTRAINT uq_issue UNIQUE (id_titulo_seriado, volumen, numero, anio)
);

/* PUBLICACION */
CREATE TABLE dbo.Publicacion (
  id_publicacion INT IDENTITY(1,1) PRIMARY KEY,
  titulo NVARCHAR(300) NOT NULL,
  anio   INT NOT NULL,
  tipo   NVARCHAR(12) NOT NULL,
  isbn   NVARCHAR(30) NULL UNIQUE,
  issn   NVARCHAR(30) NULL UNIQUE,
  id_editorial INT NOT NULL,
  id_numero_seriado INT NULL,
  CONSTRAINT chk_publicacion_tipo
    CHECK (tipo IN (N'LIBRO',N'REVISTA',N'PERIODICO',N'TESIS',N'ARTICULO',N'OTRO')),
  CONSTRAINT fk_pub_editorial
    FOREIGN KEY (id_editorial) REFERENCES dbo.Editorial(id_editorial)
      ON UPDATE NO ACTION ON DELETE NO ACTION,
  CONSTRAINT fk_pub_issue
    FOREIGN KEY (id_numero_seriado) REFERENCES dbo.NumeroSeriado(id_numero_seriado)
      ON UPDATE NO ACTION ON DELETE SET NULL
);

/* DESCRIPTOR (palabras clave) */
CREATE TABLE dbo.Descriptor (
  id_descriptor INT IDENTITY(1,1) PRIMARY KEY,
  texto NVARCHAR(120) NOT NULL UNIQUE
);

/* PUBLICACION_AUTOR (N:M + orden) */
CREATE TABLE dbo.Publicacion_Autor (
  id_publicacion INT NOT NULL,
  id_autor       INT NOT NULL,
  orden_autoria  SMALLINT NOT NULL,
  CONSTRAINT pk_pa PRIMARY KEY (id_publicacion, id_autor),
  CONSTRAINT fk_pa_pub  FOREIGN KEY (id_publicacion) REFERENCES dbo.Publicacion(id_publicacion)
    ON UPDATE NO ACTION ON DELETE CASCADE,
  CONSTRAINT fk_pa_aut  FOREIGN KEY (id_autor) REFERENCES dbo.Autor(id_autor)
    ON UPDATE NO ACTION ON DELETE NO ACTION,
  CONSTRAINT uq_pa_orden UNIQUE (id_publicacion, orden_autoria)
);

/* PUBLICACION_DESCRIPTOR (N:M) */
CREATE TABLE dbo.Publicacion_Descriptor (
  id_publicacion INT NOT NULL,
  id_descriptor  INT NOT NULL,
  CONSTRAINT pk_pd PRIMARY KEY (id_publicacion, id_descriptor),
  CONSTRAINT fk_pd_pub  FOREIGN KEY (id_publicacion) REFERENCES dbo.Publicacion(id_publicacion)
    ON UPDATE NO ACTION ON DELETE CASCADE,
  CONSTRAINT fk_pd_desc FOREIGN KEY (id_descriptor)  REFERENCES dbo.Descriptor(id_descriptor)
    ON UPDATE NO ACTION ON DELETE NO ACTION
);

/* INDICES */
CREATE INDEX idx_pub_titulo    ON dbo.Publicacion(titulo);
CREATE INDEX idx_pub_anio_tipo ON dbo.Publicacion(anio, tipo);
CREATE INDEX idx_pub_editorial ON dbo.Publicacion(id_editorial);
CREATE INDEX idx_pub_issue     ON dbo.Publicacion(id_numero_seriado);
CREATE INDEX idx_pa_autor_pub  ON dbo.Publicacion_Autor(id_autor, id_publicacion);
CREATE INDEX idx_pd_desc_pub   ON dbo.Publicacion_Descriptor(id_descriptor, id_publicacion);
CREATE INDEX idx_issue_keys    ON dbo.NumeroSeriado(id_titulo_seriado, anio, volumen, numero);

/* ===== Datos de prueba ===== */
INSERT INTO dbo.Ubicacion (pais,region,ciudad) VALUES (N'México',N'Jalisco',N'Guadalajara');
INSERT INTO dbo.Editorial (nombre,sitio_web,id_ubicacion)
VALUES (N'Editorial Horizonte',N'http://horizonte.mx',1);

INSERT INTO dbo.TituloSeriado (titulo_seriado, issn)
VALUES (N'Cuadernos de Tecnología',N'9876-5432');

INSERT INTO dbo.NumeroSeriado (id_titulo_seriado, volumen, numero, mes, anio)
VALUES (1,N'15',N'2',N'Marzo',2024);

INSERT INTO dbo.Publicacion (titulo,anio,tipo,isbn,issn,id_editorial,id_numero_seriado)
VALUES (N'Introducción a la Robótica',2024,N'LIBRO',N'978-607-555-123-4',NULL,1,1);

INSERT INTO dbo.Autor (tipo_autor,nombres,apellidos,nombre_corporativo)
VALUES (N'PERSONA',N'Luis',N'Hernández',NULL);

INSERT INTO dbo.Descriptor (texto) VALUES (N'Inteligencia Artificial');

INSERT INTO dbo.Publicacion_Autor (id_publicacion,id_autor,orden_autoria) VALUES (1,1,1);
INSERT INTO dbo.Publicacion_Descriptor (id_publicacion,id_descriptor)     VALUES (1,1);

/* Consulta de verificación */
SELECT  p.id_publicacion, p.titulo, p.anio, p.tipo,
        e.nombre AS editorial,
        CONCAT(ISNULL(a.nombres,''),' ',ISNULL(a.apellidos,'')) AS autor,
        d.texto AS descriptor
FROM dbo.Publicacion p
LEFT JOIN dbo.Editorial e              ON e.id_editorial = p.id_editorial
LEFT JOIN dbo.Publicacion_Autor pa     ON pa.id_publicacion = p.id_publicacion
LEFT JOIN dbo.Autor a                  ON a.id_autor = pa.id_autor
LEFT JOIN dbo.Publicacion_Descriptor pd ON pd.id_publicacion = p.id_publicacion
LEFT JOIN dbo.Descriptor d             ON d.id_descriptor = pd.id_descriptor;