-- Karaman Hava Kalitesi Projesi
-- 04: Istasyon tablosu için CRUD stored procedure'leri

USE HavaKalitesiDB;
GO

-- EKLE
CREATE OR ALTER PROCEDURE sp_Istasyon_Ekle
    @IstasyonAdi NVARCHAR(100),
    @Sehir       NVARCHAR(50),
    @Enlem       DECIMAL(9,6),
    @Boylam      DECIMAL(9,6)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Istasyon (IstasyonAdi, Sehir, Enlem, Boylam)
    VALUES (@IstasyonAdi, @Sehir, @Enlem, @Boylam);

    SELECT SCOPE_IDENTITY() AS YeniIstasyonID;
END;
GO

-- LISTELE
CREATE OR ALTER PROCEDURE sp_Istasyon_Listele
AS
BEGIN
    SET NOCOUNT ON;
    SELECT IstasyonID, IstasyonAdi, Sehir, Enlem, Boylam
    FROM Istasyon
    ORDER BY IstasyonAdi;
END;
GO

-- GUNCELLE
CREATE OR ALTER PROCEDURE sp_Istasyon_Guncelle
    @IstasyonID  INT,
    @IstasyonAdi NVARCHAR(100),
    @Sehir       NVARCHAR(50),
    @Enlem       DECIMAL(9,6),
    @Boylam      DECIMAL(9,6)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Istasyon
    SET IstasyonAdi = @IstasyonAdi,
        Sehir       = @Sehir,
        Enlem       = @Enlem,
        Boylam      = @Boylam
    WHERE IstasyonID = @IstasyonID;

    SELECT @@ROWCOUNT AS EtkilenenSatir;
END;
GO

-- SIL (bağlı hava kirliliği veya hava durumu kaydı olan istasyon silinemez)
CREATE OR ALTER PROCEDURE sp_Istasyon_Sil
    @IstasyonID INT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM HavaKirliligi WHERE IstasyonID = @IstasyonID)
       OR EXISTS (SELECT 1 FROM HavaDurumu WHERE IstasyonID = @IstasyonID)
    BEGIN
        RAISERROR (N'Bu istasyona bağlı ölçüm kayıtları olduğu için silinemez.', 16, 1);
        RETURN;
    END;

    DELETE FROM Istasyon
    WHERE IstasyonID = @IstasyonID;

    SELECT @@ROWCOUNT AS EtkilenenSatir;
END;
GO