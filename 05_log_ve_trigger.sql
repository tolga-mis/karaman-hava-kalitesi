-- Karaman Hava Kalitesi Projesi
-- 05: PM10 değişiklik logu ve trigger

USE HavaKalitesiDB;
GO

IF OBJECT_ID(N'HavaKirliligiLog') IS NULL
CREATE TABLE HavaKirliligiLog (
    LogID       INT IDENTITY(1,1) PRIMARY KEY,
    IstasyonID  INT NOT NULL,
    OlcumID     INT NOT NULL,
    Islem       NVARCHAR(12) NOT NULL,
    EskiPM10    DECIMAL(7,2) NULL,
    YeniPM10    DECIMAL(7,2) NULL,
    IslemZamani DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
    Kullanici   NVARCHAR(128) NOT NULL DEFAULT SUSER_SNAME(),
    CONSTRAINT FK_HavaKirliligiLog_Istasyon
        FOREIGN KEY (IstasyonID) REFERENCES Istasyon(IstasyonID)
);
GO

CREATE OR ALTER TRIGGER trg_HavaKirliligi_Log
ON HavaKirliligi
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    -- Ekleme
    INSERT INTO HavaKirliligiLog (IstasyonID, OlcumID, Islem, EskiPM10, YeniPM10)
    SELECT i.IstasyonID, i.OlcumID, N'EKLEME', NULL, i.PM10
    FROM inserted i
    LEFT JOIN deleted d ON d.OlcumID = i.OlcumID
    WHERE d.OlcumID IS NULL;

    -- Güncelleme
    INSERT INTO HavaKirliligiLog (IstasyonID, OlcumID, Islem, EskiPM10, YeniPM10)
    SELECT i.IstasyonID, i.OlcumID, N'GUNCELLEME', d.PM10, i.PM10
    FROM inserted i
    JOIN deleted d ON d.OlcumID = i.OlcumID;

    -- Silme
    INSERT INTO HavaKirliligiLog (IstasyonID, OlcumID, Islem, EskiPM10, YeniPM10)
    SELECT d.IstasyonID, d.OlcumID, N'SILME', d.PM10, NULL
    FROM deleted d
    LEFT JOIN inserted i ON i.OlcumID = d.OlcumID
    WHERE i.OlcumID IS NULL;
END;
GO

-- LOG LISTELE (en yeni kayıtlar önce)
CREATE OR ALTER PROCEDURE sp_HavaKirliligiLog_Listele
    @IstasyonID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT LogID, IstasyonID, OlcumID, Islem, EskiPM10, YeniPM10,
           IslemZamani, Kullanici
    FROM HavaKirliligiLog
    WHERE @IstasyonID IS NULL OR IstasyonID = @IstasyonID
    ORDER BY LogID DESC;
END;
GO