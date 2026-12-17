-- Karaman Hava Kalitesi Projesi
-- 02: HavaKirliligi tablosu için CRUD stored procedure'leri

USE HavaKalitesiDB;
GO

-- EKLE
CREATE OR ALTER PROCEDURE sp_HavaKirliligi_Ekle
    @IstasyonID INT,
    @TarihSaat  DATETIME2(0),
    @PM10       DECIMAL(7,2) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO HavaKirliligi (IstasyonID, TarihSaat, PM10)
    VALUES (@IstasyonID, @TarihSaat, @PM10);

    SELECT SCOPE_IDENTITY() AS YeniOlcumID;
END;
GO

-- LISTELE (istasyon ve tarih aralığına göre filtrelenebilir)
CREATE OR ALTER PROCEDURE sp_HavaKirliligi_Listele
    @IstasyonID  INT = NULL,
    @Baslangic   DATETIME2(0) = NULL,
    @Bitis       DATETIME2(0) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT OlcumID, IstasyonID, TarihSaat, PM10
    FROM HavaKirliligi
    WHERE (@IstasyonID IS NULL OR IstasyonID = @IstasyonID)
      AND (@Baslangic  IS NULL OR TarihSaat >= @Baslangic)
      AND (@Bitis      IS NULL OR TarihSaat <= @Bitis)
    ORDER BY TarihSaat;
END;
GO

-- GUNCELLE
CREATE OR ALTER PROCEDURE sp_HavaKirliligi_Guncelle
    @OlcumID    INT,
    @TarihSaat  DATETIME2(0),
    @PM10       DECIMAL(7,2) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE HavaKirliligi
    SET TarihSaat = @TarihSaat,
        PM10      = @PM10
    WHERE OlcumID = @OlcumID;

    SELECT @@ROWCOUNT AS EtkilenenSatir;
END;
GO

-- SIL
CREATE OR ALTER PROCEDURE sp_HavaKirliligi_Sil
    @OlcumID INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM HavaKirliligi
    WHERE OlcumID = @OlcumID;

    SELECT @@ROWCOUNT AS EtkilenenSatir;
END;
GO