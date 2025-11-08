/*Objekti baze podataka: PoslovanjeUgostiteljskogObjekta*/


/*Pogled(View) ViewPorudzbineDetaljno. 
Prikazuje detalje porudžbina: ime gosta, sto, zaposleni koji je poslužio, ukupan iznos i način plaćanja.*/

CREATE VIEW ViewPorudzbineDetaljno AS
SELECT 
    p.Porudzbina_Id,
    g.Ime + ' ' + g.Prezime AS Gost,
    s.Broj AS Sto_Broj,
    z.Ime + ' ' + z.Prezime AS Zaposleni,
    SUM(a.Cena * ps.Kolicina) AS Ukupan_Iznos,
    r.Nacin_Placanja
FROM Porudzbina p
JOIN Gost g ON p.Gost_Id = g.Gost_Id
JOIN Sto s ON p.Sto_Id = s.Sto_Id
JOIN Zaposleni z ON p.Zaposleni_Id = z.Zaposleni_Id
JOIN PorudzbinaStavka ps ON p.Porudzbina_Id = ps.Porudzbina_Id
JOIN Artikal a ON ps.Artikal_Id = a.Artikal_Id
JOIN Racun r ON p.Porudzbina_Id = r.Porudzbina_Id
GROUP BY p.Porudzbina_Id, g.Ime, g.Prezime, s.Broj, z.Ime, z.Prezime, r.Nacin_Placanja;

--Porudzbine koje je uslužio konobar Viktor Radulović
select * 
from dbo.ViewPorudzbineDetaljno
where Zaposleni = N'Viktor Radulović'

--Ukupan iznos svih računa koji su plaćeni karticom
select sum(Ukupan_Iznos)
from dbo.ViewPorudzbineDetaljno
where Nacin_Placanja = N'Kartica'


/*Pogled(View) ViewArtikliPoTipu. 
Prikazuje koliko je puta naručen svaki artikal, po tipu (Hrana/Piće), i ukupan prihod od njega.*/

CREATE VIEW ViewArtikliPoTipu AS
SELECT
    a.Naziv,
    a.Tip,
    SUM(ps.Kolicina) AS Ukupno_Kolicina,
    SUM(a.Cena * ps.Kolicina) AS Ukupan_Prihod
FROM Artikal a
JOIN PorudzbinaStavka ps ON a.Artikal_Id = ps.Artikal_Id
GROUP BY a.Naziv, a.Tip;

SELECT * 
FROM dbo.ViewArtikliPoTipu
ORDER BY Tip, Naziv;

--Prikazuje se koliki je ukupan prihod bio od pića
select sum(Ukupan_Prihod) as Ukupno_Pića
from dbo.ViewArtikliPoTipu
where tip = N'Piće'

--Prikazuje se koliko je ukupno kafa prodato
select SUM(Ukupno_Kolicina) as Broj_Prodatih_Kafa
from dbo.ViewArtikliPoTipu
WHERE Naziv LIKE '%Kafa%' 

/*Skalarna funkcija – vraća broj porudžbina datog gosta*/

CREATE FUNCTION dbo.FnBrojPorudzbinaGosta(@GostId INT)
RETURNS INT
AS
BEGIN
    DECLARE @Broj INT;
    SELECT @Broj = COUNT(*)
    FROM Porudzbina
    WHERE Gost_Id = @GostId;
    RETURN @Broj;
END;

--Poziv funkcije:
SELECT dbo.FnBrojPorudzbinaGosta(5);


/*Inline Table-Valued Function – vraća artikle i ukupnu količinu za određeni tip*/

CREATE FUNCTION dbo.FnArtikliPoTipu(@Tip NVARCHAR(20))
RETURNS TABLE
AS
RETURN
(
    SELECT 
        a.Artikal_Id,
        a.Naziv,
        SUM(ps.Kolicina) AS Ukupno_Kolicina
    FROM PorudzbinaStavka ps
    JOIN Artikal a ON ps.Artikal_Id = a.Artikal_Id
    WHERE a.Tip = @Tip
    GROUP BY a.Artikal_Id, a.Naziv
);

--Poziv funkcije:
SELECT * FROM dbo.FnArtikliPoTipu(N'Piće');

/*Multistatement Table-Valued Function – vraća sve porudžbine gosta sa izračunatim iznosom*/

CREATE FUNCTION dbo.FnPorudzbineGostaDetalji(@GostId INT)
RETURNS @Porudzbine TABLE
(
    Porudzbina_Id INT,
    Datum DATETIME,
    Iznos DECIMAL(10,2),
    Nacin_Placanja NVARCHAR(20)
)
AS
BEGIN
    INSERT INTO @Porudzbine(Porudzbina_Id, Datum, Iznos, Nacin_Placanja)
    SELECT 
        r.Porudzbina_Id,
        p.Datum,
        r.Iznos,
        r.Nacin_Placanja
    FROM Racun r
    JOIN Porudzbina p ON r.Porudzbina_Id = p.Porudzbina_Id
    WHERE p.Gost_Id = @GostId;

    RETURN;
END;

--Poziv funkcije:
SELECT * FROM dbo.FnPorudzbineGostaDetalji(11);

/*PROCEDURE*/

/*Procedure bez transakcionog bloka – sa ulaznim parametrima*/
--Procedura koja vraća sve porudžbine datog gosta:

CREATE PROCEDURE dbo.SpPorudzbineGosta
    @GostId INT
AS
BEGIN
    SELECT 
        p.Porudzbina_Id,
        p.Datum,
        s.Broj AS Sto_Broj,
        z.Ime AS Zaposleni_Ime,
        z.Prezime AS Zaposleni_Prezime
    FROM Porudzbina p
    JOIN Sto s ON p.Sto_Id = s.Sto_Id
    JOIN Zaposleni z ON p.Zaposleni_Id = z.Zaposleni_Id
    WHERE p.Gost_Id = @GostId
    ORDER BY p.Datum;
END;

--Poziv
EXEC dbo.SpPorudzbineGosta @GostId = 5;

/*Procedure bez transakcionog bloka – sa ulaznim i izlaznim parametrima*/
--Procedura koja računa ukupan iznos svih računa datog gosta:

CREATE PROCEDURE dbo.SpUkupanIznosGosta
    @GostId INT,
    @UkupanIznos DECIMAL(10,2) OUTPUT
AS
BEGIN
    SELECT @UkupanIznos = SUM(r.Iznos)
    FROM Racun r
    JOIN Porudzbina p ON r.Porudzbina_Id = p.Porudzbina_Id
    WHERE p.Gost_Id = @GostId;
END;

--Poziv:

DECLARE @Iznos DECIMAL(10,2);
EXEC dbo.SpUkupanIznosGosta @GostId = 5, @UkupanIznos = @Iznos OUTPUT;
SELECT @Iznos AS UkupanIznos;

/*Procedure sa transakcionim blokom i ulaznim parametrima*/
--Procedura koja dodaje novu porudžbinu sa stavkama i računa iznos u transakcionom bloku:

CREATE PROCEDURE dbo.SpDodajPorudzbinu
    @GostId INT,
    @StoId INT,
    @ZaposleniId INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Dodavanje porudžbine
        INSERT INTO Porudzbina (Gost_Id, Sto_Id, Zaposleni_Id, Datum)
        VALUES (@GostId, @StoId, @ZaposleniId, GETDATE());

        DECLARE @PorudzbinaId INT = SCOPE_IDENTITY();

        -- Primer dodavanja stavki
        INSERT INTO PorudzbinaStavka (Porudzbina_Id, Artikal_Id, Kolicina)
        VALUES 
            (@PorudzbinaId, 4, 1),  -- Coca Cola
            (@PorudzbinaId, 13, 2); -- Pizza Margarita

        -- Izračunavanje i unos računa
        INSERT INTO Racun (Porudzbina_Id, Iznos, Nacin_Placanja)
        SELECT 
            @PorudzbinaId,
            SUM(a.Cena * ps.Kolicina) AS Iznos,
            N'Gotovina'
        FROM PorudzbinaStavka ps
        JOIN Artikal a ON ps.Artikal_Id = a.Artikal_Id
        WHERE ps.Porudzbina_Id = @PorudzbinaId
        GROUP BY ps.Porudzbina_Id;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;

--Dodavanje porudzbine:
EXEC dbo.SpDodajPorudzbinu @GostId = 5, @StoId = 2, @ZaposleniId = 3;

/*OKIDAČI*/

/*Trigger za INSERT u PorudzbinaStavka*/
--Automatski dodaje/računa iznos u Racun kada se doda nova stavka porudžbine.

CREATE TRIGGER trg_InsertPorudzbinaStavka
ON PorudzbinaStavka
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @PorudzbinaId INT;

    -- Uzimamo ID porudžbine iz ubačenih redova
    SELECT @PorudzbinaId = Porudzbina_Id FROM INSERTED;

    -- Ako već postoji račun za tu porudžbinu, ažuriramo iznos
    IF EXISTS (SELECT 1 FROM Racun WHERE Porudzbina_Id = @PorudzbinaId)
    BEGIN
        UPDATE Racun
        SET Iznos = (
            SELECT SUM(a.Cena * ps.Kolicina)
            FROM PorudzbinaStavka ps
            JOIN Artikal a ON ps.Artikal_Id = a.Artikal_Id
            WHERE ps.Porudzbina_Id = @PorudzbinaId
        )
        WHERE Porudzbina_Id = @PorudzbinaId;
    END
    ELSE
    BEGIN
        -- Ako računa nema, kreiramo novi
        INSERT INTO Racun (Porudzbina_Id, Iznos, Nacin_Placanja)
        SELECT i.Porudzbina_Id,
               SUM(a.Cena * i.Kolicina),
               N'Gotovina'  -- default
        FROM INSERTED i
        JOIN Artikal a ON i.Artikal_Id = a.Artikal_Id
        GROUP BY i.Porudzbina_Id;
    END
END;

/*Trigger za UPDATE i DELETE u PorudzbinaStavka*/
--Automatski ažurira iznos u Racun kada se promeni količina ili obriše stavka.

CREATE TRIGGER trg_UpdateDeletePorudzbinaStavka
ON PorudzbinaStavka
AFTER UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @PorudzbinaId INT;

    
    SELECT DISTINCT @PorudzbinaId = Porudzbina_Id FROM DELETED;

   
    UPDATE Racun
    SET Iznos = (
        SELECT SUM(a.Cena * ps.Kolicina)
        FROM PorudzbinaStavka ps
        JOIN Artikal a ON ps.Artikal_Id = a.Artikal_Id
        WHERE ps.Porudzbina_Id = @PorudzbinaId
    )
    WHERE Porudzbina_Id = @PorudzbinaId;
END;
