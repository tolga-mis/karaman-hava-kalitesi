-- Karaman Hava Kalitesi Projesi
-- 06: Özel sorgular (stored procedure olarak)

USE HavaKalitesiDB;
GO

-- En yüksek günlük PM10 ortalamasına sahip günler
-- (en az 18 saatlik ölçümü olan günler değerlendirilir)
CREATE OR ALTER PROCEDURE sp_PM10_EnYuksekGunler
    @Adet INT = 5
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (@Adet)
           CAST(TarihSaat AS DATE)        AS Gun,
           CAST(AVG(PM10) AS DECIMAL(7,2)) AS GunlukOrtalama,
           MAX(PM10)                       AS EnYuksekSaatlik,
           COUNT(PM10)                     AS OlcumSayisi
    FROM HavaKirliligi
    WHERE PM10 IS NOT NULL
    GROUP BY CAST(TarihSaat AS DATE)
    HAVING COUNT(PM10) >= 18
    ORDER BY AVG(PM10) DESC;
END;
GO

-- En düşük günlük PM10 ortalamasına sahip günler
CREATE OR ALTER PROCEDURE sp_PM10_EnDusukGunler
    @Adet INT = 5
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (@Adet)
           CAST(TarihSaat AS DATE)        AS Gun,
           CAST(AVG(PM10) AS DECIMAL(7,2)) AS GunlukOrtalama,
           MIN(PM10)                       AS EnDusukSaatlik,
           COUNT(PM10)                     AS OlcumSayisi
    FROM HavaKirliligi
    WHERE PM10 IS NOT NULL
    GROUP BY CAST(TarihSaat AS DATE)
    HAVING COUNT(PM10) >= 18
    ORDER BY AVG(PM10) ASC;
END;
GO

-- Aylık PM10 özeti
CREATE OR ALTER PROCEDURE sp_PM10_AylikOzet
AS
BEGIN
    SET NOCOUNT ON;
    SELECT YEAR(TarihSaat)                 AS Yil,
           MONTH(TarihSaat)                AS Ay,
           CAST(AVG(PM10) AS DECIMAL(7,2)) AS Ortalama,
           MIN(PM10)                       AS EnDusuk,
           MAX(PM10)                       AS EnYuksek,
           COUNT(PM10)                     AS OlcumSayisi
    FROM HavaKirliligi
    WHERE PM10 IS NOT NULL
    GROUP BY YEAR(TarihSaat), MONTH(TarihSaat)
    ORDER BY Yil, Ay;
END;
GO

-- Rüzgârın estiği yöne göre ortalama PM10
-- (HavaKirliligi ve HavaDurumu tabloları istasyon ve tarih-saat üzerinden birleştirilir)
CREATE OR ALTER PROCEDURE sp_PM10_RuzgarYonuOrtalamasi
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Yon,
           CAST(AVG(PM10) AS DECIMAL(7,2)) AS OrtalamaPM10,
           COUNT(PM10)                     AS OlcumSayisi
    FROM (
        SELECT k.PM10,
               CASE
                   WHEN h.RuzgarYonu >= 338 OR h.RuzgarYonu < 23  THEN N'Kuzey'
                   WHEN h.RuzgarYonu < 68                          THEN N'Kuzeydoğu'
                   WHEN h.RuzgarYonu < 113                         THEN N'Doğu'
                   WHEN h.RuzgarYonu < 158                         THEN N'Güneydoğu'
                   WHEN h.RuzgarYonu < 203                         THEN N'Güney'
                   WHEN h.RuzgarYonu < 248                         THEN N'Güneybatı'
                   WHEN h.RuzgarYonu < 293                         THEN N'Batı'
                   ELSE N'Kuzeybatı'
               END AS Yon
        FROM HavaKirliligi k
        JOIN HavaDurumu h
          ON h.IstasyonID = k.IstasyonID
         AND h.TarihSaat  = k.TarihSaat
        WHERE k.PM10 IS NOT NULL
          AND h.RuzgarYonu IS NOT NULL
    ) x
    GROUP BY Yon
    ORDER BY AVG(PM10) DESC;
END;
GO