

IF DB_ID(N'HavaKalitesiDB') IS NULL
    CREATE DATABASE HavaKalitesiDB;
GO

USE HavaKalitesiDB;
GO

CREATE TABLE Istasyon (
    IstasyonID  INT IDENTITY(1,1) PRIMARY KEY,
    IstasyonAdi NVARCHAR(100) NOT NULL,
    Sehir       NVARCHAR(50)  NOT NULL,
    Enlem       DECIMAL(9,6)  NOT NULL,
    Boylam      DECIMAL(9,6)  NOT NULL
);

CREATE TABLE HavaKirliligi (
    OlcumID     INT IDENTITY(1,1) PRIMARY KEY,
    IstasyonID  INT NOT NULL,
    TarihSaat   DATETIME2(0) NOT NULL,
    PM10        DECIMAL(7,2) NULL,
    CONSTRAINT FK_HavaKirliligi_Istasyon
        FOREIGN KEY (IstasyonID) REFERENCES Istasyon(IstasyonID)
);

CREATE TABLE HavaDurumu (
    HavaID      INT IDENTITY(1,1) PRIMARY KEY,
    IstasyonID  INT NOT NULL,
    TarihSaat   DATETIME2(0) NOT NULL,
    Sicaklik    DECIMAL(5,1) NULL,
    Nem         INT NULL,
    Yagis       DECIMAL(6,2) NULL,
    Basinc      DECIMAL(6,1) NULL,
    RuzgarHizi  DECIMAL(6,2) NULL,
    RuzgarYonu  INT NULL,
    RuzgarU     DECIMAL(8,4) NULL,
    RuzgarV     DECIMAL(8,4) NULL,
    CONSTRAINT FK_HavaDurumu_Istasyon
        FOREIGN KEY (IstasyonID) REFERENCES Istasyon(IstasyonID)
);
GO

-- Her istasyon için her tarih-saat yalnızca bir kez bulunabilir
CREATE UNIQUE INDEX UX_HavaKirliligi_Istasyon_Tarih
    ON HavaKirliligi (IstasyonID, TarihSaat);

CREATE UNIQUE INDEX UX_HavaDurumu_Istasyon_Tarih
    ON HavaDurumu (IstasyonID, TarihSaat);
GO

INSERT INTO Istasyon (IstasyonAdi, Sehir, Enlem, Boylam)
VALUES (N'Karaman İstasyonu', N'Karaman', 37.18, 33.22);
GO