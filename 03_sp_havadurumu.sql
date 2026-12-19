-- Karaman Hava Kalitesi Projesi
-- 03: HavaDurumu tablosu için CRUD stored procedure'leri
-- RuzgarU ve RuzgarV, hız ve yönden otomatik hesaplanır

USE HavaKalitesiDB;
GO

-- EKLE
CREATE OR ALTER PROCEDURE sp_HavaDurumu_Ekle
    @IstasyonID INT,
    @TarihSaat  DATETIME2(0),
    @Sicaklik   DECIMAL(5,1) = NULL,
    @Nem        INT = NULL,
    @Yagis      DECIMAL(6,2) = NULL,
    @Basinc     DECIMAL(6,1) = NULL,
    @RuzgarHizi DECIMAL(6,2) = NULL,
    @RuzgarYonu INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO HavaDurumu (IstasyonID, TarihSaat, Sicaklik, Nem, Yagis, Basinc,
                            RuzgarHizi, RuzgarYonu, RuzgarU, RuzgarV)
    VALUES (@IstasyonID, @TarihSaat, @Sicaklik, @Nem, @Yagis, @Basinc,
            @RuzgarHizi, @RuzgarYonu,
            CAST(-@RuzgarHizi * SIN(RADIANS(CAST(@RuzgarYonu AS FLOAT))) AS DECIMAL(8,4)),
            CAST(-@RuzgarHizi * COS(RADIANS(CAST(@RuzgarYonu AS FLOAT))) AS DECIMAL(8,4)));

    SELECT SCOPE_IDENTITY() AS YeniHavaID;
END;
GO

-- LISTELE (istasyon ve tarih aralığına göre filtrelenebilir)
CREATE OR ALTER PROCEDURE sp_HavaDurumu_Listele
    @IstasyonID INT = NULL,
    @Baslangic  DATETIME2(0) = NULL,
    @Bitis      DATETIME2(0) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT HavaID, IstasyonID, TarihSaat, Sicaklik, Nem, Yagis, Basinc,
           RuzgarHizi, RuzgarYonu, RuzgarU, RuzgarV
    FROM HavaDurumu
    WHERE (@IstasyonID IS NULL OR IstasyonID = @IstasyonID)
      AND (@Baslangic  IS NULL OR TarihSaat >= @Baslangic)
      AND (@Bitis      IS NULL OR TarihSaat <= @Bitis)
    ORDER BY TarihSaat;
END;
GO

-- GUNCELLE
CREATE OR ALTER PROCEDURE sp_HavaDurumu_Guncelle
    @HavaID     INT,
    @TarihSaat  DATETIME2(0),
    @Sicaklik   DECIMAL(5,1) = NULL,
    @Nem        INT = NULL,
    @Yagis      DECIMAL(6,2) = NULL,
    @Basinc     DECIMAL(6,1) = NULL,
    @RuzgarHizi DECIMAL(6,2) = NULL,
    @RuzgarYonu INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE HavaDurumu
    SET TarihSaat  = @TarihSaat,
        Sicaklik   = @Sicaklik,
        Nem        = @Nem,
        Yagis      = @Yagis,
        Basinc     = @Basinc,
        RuzgarHizi = @RuzgarHizi,
        RuzgarYonu = @RuzgarYonu,
        RuzgarU    = CAST(-@RuzgarHizi * SIN(RADIANS(CAST(@RuzgarYonu AS FLOAT))) AS DECIMAL(8,4)),
        RuzgarV    = CAST(-@RuzgarHizi * COS(RADIANS(CAST(@RuzgarYonu AS FLOAT))) AS DECIMAL(8,4))
    WHERE HavaID = @HavaID;

    SELECT @@ROWCOUNT AS EtkilenenSatir;
END;
GO

-- SIL
CREATE OR ALTER PROCEDURE sp_HavaDurumu_Sil
    @HavaID INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM HavaDurumu
    WHERE HavaID = @HavaID;

    SELECT @@ROWCOUNT AS EtkilenenSatir;
END;
GO