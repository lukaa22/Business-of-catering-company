/*Skript za kreiranje Baze PoslovanjeUgostiteljskogObjekta*/

/*Kreiranje tabela:*/

--Tabela Gost:
CREATE TABLE Gost (
Gost_Id INT IDENTITY(1,1),
Ime nvarchar(50) NOT NULL,
Prezime nvarchar(50) NOT NULL,
Kontakt  NCHAR (50) NOT NULL,
PRIMARY KEY (Gost_Id)
)
ALTER TABLE Gost
ALTER COLUMN Kontakt NVARCHAR(100) NULL;

--Tabela Sto:
CREATE TABLE Sto (
Sto_Id INT IDENTITY(1,1),
Broj TINYINT NOT NULL,           -- broj stola (1–255)
Kapacitet TINYINT NOT NULL,
PRIMARY KEY (Sto_Id)
) 

--Tabela Zaposleni:
CREATE TABLE Zaposleni (
Zaposleni_Id INT IDENTITY(1,1),
Ime NVARCHAR(50) NOT NULL,
Prezime NVARCHAR(50) NOT NULL,
Pozicija NVARCHAR(50) NOT NULL,   -- npr. Konobar, Menadžer...
Plata DECIMAL(10,2) NOT NULL   
PRIMARY KEY (Zaposleni_Id)
) 

--Tabela Artikal:
CREATE TABLE Artikal (
Artikal_Id INT IDENTITY(1,1),
Naziv NVARCHAR(100) NOT NULL,
Cena DECIMAL(10,2) NOT NULL,
Tip NVARCHAR(20) NOT NULL         -- npr. 'Hrana' ili 'Piće'
PRIMARY KEY (Artikal_Id)
)

--Tabela Porudzbina:
CREATE TABLE Porudzbina (
Porudzbina_Id INT IDENTITY(1,1),
Datum DATETIME NOT NULL DEFAULT GETDATE(),
Gost_Id INT NOT NULL FOREIGN KEY REFERENCES Gost(Gost_Id),
Sto_Id INT NOT NULL FOREIGN KEY REFERENCES Sto(Sto_Id),
Zaposleni_Id INT NOT NULL FOREIGN KEY REFERENCES Zaposleni(Zaposleni_Id)
PRIMARY KEY (Porudzbina_Id)
)

--Tabela PorudzbinaStavka:
CREATE TABLE PorudzbinaStavka (
Stavka_Id INT IDENTITY(1,1),
Porudzbina_Id INT NOT NULL FOREIGN KEY REFERENCES Porudzbina(Porudzbina_Id),
Artikal_Id INT NOT NULL FOREIGN KEY REFERENCES Artikal(Artikal_Id),
Kolicina SMALLINT NOT NULL
PRIMARY KEY (Stavka_Id)
)

--Tabela Racun:
CREATE TABLE Racun (
Racun_Id INT IDENTITY(1,1),
Porudzbina_Id INT NOT NULL FOREIGN KEY REFERENCES Porudzbina(Porudzbina_Id),
Iznos DECIMAL(10,2) NOT NULL,
Nacin_Placanja NVARCHAR(20) NOT NULL  -- npr. 'Gotovina', 'Kartica'
PRIMARY KEY (Racun_Id)
)

INSERT INTO Gost (Ime, Prezime, Kontakt)
VALUES
(N'Filip', N'Radovanović', N'filip.radovanovic@gmail.com'),
(N'Katarina', N'Zdravković', N'katarina.z@hotmail.com'),
(N'Andrej', N'Milićević', NULL),
(N'Vanja', N'Damjanović', N'064/123-456'),
(N'Tamara', N'Simić', N'tamaraas@yahoo.com'),
(N'Bojan', N'Lazarević', N'bojan.lazz@gmail.com'),
(N'Isidora', N'Mihajlović', NULL),
(N'Ognjen', N'Ristić', N'ognjen.ristic@gmail.com'),
(N'Dunja', N'Živković', N'dunjazivkovic@gmail.com'),
(N'Nenad', N'Đorđević', N'nenaddjdj@gmail.com'),

(N'Saša', N'Milovanović', N'063/111-222'),
(N'Anđela', N'Vasić', NULL),
(N'Luka', N'Jakovljević', N'luka.jakovljevic@gmail.com'),
(N'Slobodan', N'Antić', N'slobodannna@gmail.com'),
(N'Milena', N'Krstić', N'milena.k@gmail.com'),
(N'Teodora', N'Pavić', NULL),
(N'Vladimir', N'Đokić', N'vladimir.djokic@gmail.com'),
(N'Marina', N'Obradović', N'marindaa@gmail.com'),
(N'Ilija', N'Savić', NULL),
(N'Dorotea', N'Tomović', N'doroteaaaaaa@gmail.com'),

(N'Nikolina', N'Djordjević', N'nikolina.djordjevic@gmail.com'),
(N'Vuk', N'Marković', NULL),
(N'Helena', N'Bošković', N'helena.boskovic@gmail.com'),
(N'Miloš', N'Dabić', N'milosabic@gmail.com'),
(N'Jelena', N'Vukanović', N'jelenavu@gmail.com'),
(N'Bogdan', N'Sekulić', NULL),
(N'Lea', N'Radulović', N'lea.r@gmail.com'),
(N'Stefan', N'Petronijević', N'stefan.petronijevic@gmail.com'),
(N'Ivan', N'Todorović', N'ivantodorovic@gmail.com'),
(N'Marta', N'Petković', NULL)

INSERT INTO Sto (Broj, Kapacitet)
VALUES
(1, 4),(2, 4),(3, 4),(4, 4),(5, 4),
(6, 3),(7, 3),(8, 3),(9, 4),(10, 4),
(11, 6),(12, 6),(13, 4),(14, 4),(15, 3)

INSERT INTO Zaposleni (Ime, Prezime, Pozicija, Plata)
VALUES
(N'Ksenija', N'Todorov', N'Menadžer', 100000.00),
(N'Viktor', N'Radulović', N'Konobar', 57000.00),
(N'Lazar', N'Knežević', N'Konobar', 57000.00),
(N'Dorijan', N'Obrenović', N'Konobar', 70000.00),
(N'Anastasija', N'Milutinović', N'Kuvar', 75000.00),
(N'Jovana', N'Marković', N'Kuvar', 75000.00),
(N'Ivan', N'Tomić', N'Kuvar', 90000.00),
(N'Radmila', N'Savićević', N'Čistačica', 60000.00)

INSERT INTO Artikal (Naziv, Cena, Tip)
VALUES
(N'Pizza Margarita', 650.00, N'Hrana'),
(N'Pizza Capricciosa', 650.00, N'Hrana'),
(N'Ćevapi (10 kom)', 750.00, N'Hrana'),
(N'Coca Cola 0.25l', 180.00, N'Piće'),
(N'Fanta 0.25l', 190.00, N'Piće'),
(N'Sprite 0.25l', 190.00, N'Piće'),
(N'Zaječarsko 0.33l', 250.00, N'Piće'),
(N'Hainiken 0.25l', 280.00, N'Piće'),
(N'Nikšićko 0.25l', 270.00, N'Piće'),
(N'Nikšićko 0.5l', 230.00, N'Piće'),
(N'Carlsberg 0.25l', 270.00, N'Piće'),
(N'Zaječarsko točeno 0.33l', 220.00, N'Piće'),
(N'Zaječarsko točeno 0.5l', 250.00, N'Piće'),
(N'Pljeskavica 350g', 490.00, N'Hrana'),
(N'Gurmanska Pljeskavica 350g', 520.00, N'Hrana'),
(N'Mešano meso 600g', 700.00, N'Hrana'),
(N'Mešano meso 1kg', 700.00, N'Hrana'),
(N'Pasta Bolonjeze', 750.00, N'Hrana'),
(N'Next narandža 0.25l', 200.00, N'Piće'),
(N'Sok jabuka 0.25l', 200.00, N'Piće'),
(N'Sok šumsko voće 0.25l', 200.00, N'Piće'),
(N'Čaj kamilica', 150.00, N'Piće'),
(N'Čaj nana', 150.00, N'Piće'),
(N'Salata šopska', 150.00, N'Hrana'),
(N'Salata srpska', 180.00, N'Hrana'),
(N'Kafa espresso', 140.00, N'Piće'),
(N'Kafa espresso sa mlekom', 150.00, N'Piće'),
(N'Kafa domaća', 120.00, N'Piće'),
(N'Čorba teleća', 230.00, N'Hrana'),
(N'Palačinke sa nutelom', 320.00, N'Hrana'),
(N'Palačinke sa džemom', 320.00, N'Hrana'),
(N'Dimljena  vešalica', 950.00, N'Hrana'),
(N'Bečka šnicla', 1100.00, N'Hrana'),
(N'Karadjordjeva šnicla', 1300.00, N'Hrana'),
(N'Kolač Tiramisu', 450.00, N'Hrana'),
(N'Voćna salata', 300.00, N'Hrana'),
(N'Rosa voda 0.25l', 120.00, N'Piće'),
(N'Rosa Gazirana voda 0.25l', 130.00, N'Piće'),
(N'Omlet sa sirom', 380.00, N'Hrana'),
(N'Ceđena pomorandža', 210.00, N'Piće'),
(N'Sladoled kugla čokolada', 100.00, N'Hrana'),
(N'Sladoled kugla jagoda', 100.00, N'Hrana'),
(N'Ultra 0.25l', 160.00, N'Piće'),
(N'Red bull 0.25l', 250.00, N'Piće')

INSERT INTO Porudzbina (Gost_Id, Sto_Id, Zaposleni_Id, Datum) VALUES
(5, 3, 2, '2025-09-01 10:03:00'),
(12, 7, 2, '2025-09-01 10:15:00'),
(3, 1, 2, '2025-09-01 10:48:00'),
(18, 9, 2, '2025-09-01 11:10:00'),
(7, 12, 2, '2025-09-01 11:35:00'),
(21, 2, 2, '2025-09-01 12:05:00'),
(1, 5, 3, '2025-09-01 12:12:00'),
(14, 14, 3, '2025-09-01 12:50:00'),
(9, 6, 3, '2025-09-01 13:03:00'),
(25, 10, 2, '2025-09-01 13:45:00'),
(4, 11, 2, '2025-09-01 14:05:00'),
(16, 7, 3, '2025-09-01 14:30:00'),
(11, 1, 2, '2025-09-01 14:42:00'),
(28, 8, 3, '2025-09-01 15:20:00'),
(2, 3, 3, '2025-09-01 15:38:00'),
(19, 15, 2, '2025-09-01 16:10:00'),
(6, 12, 3, '2025-09-01 16:27:00'),
(23, 2, 4, '2025-09-01 16:55:00'),
(10, 9, 3, '2025-09-01 17:20:00'),
(30, 5, 3, '2025-09-01 17:35:00'),
(13, 14, 4, '2025-09-01 18:10:00'),
(8, 6, 4, '2025-09-01 18:28:00'),
(26, 11, 3, '2025-09-01 18:55:00'),
(17, 1, 4, '2025-09-01 19:12:00'),
(20, 7, 3, '2025-09-01 19:45:00'),
(15, 3, 3, '2025-09-01 20:02:00'),
(29, 12, 4, '2025-09-01 20:40:00'),
(22, 8, 4, '2025-09-01 20:57:00'),
(27, 2, 3, '2025-09-01 21:25:00'),
(23, 15, 4, '2025-09-01 21:42:00'),
(24, 5, 3, '2025-09-01 22:05:00'),
(18, 14, 3, '2025-09-01 22:18:00'),
(5, 9, 3, '2025-09-01 22:40:00'),
(7, 6, 4, '2025-09-01 22:52:00'),
(12, 11, 4, '2025-09-01 23:10:00'),
(2, 1, 4, '2025-09-01 23:25:00'),
(19, 7, 4, '2025-09-01 23:35:00'),
(3, 3, 4, '2025-09-01 23:50:00')




INSERT INTO PorudzbinaStavka (Porudzbina_Id, Artikal_Id, Kolicina) VALUES

-- Porudzbina 1
(1, 4, 1),
(1, 4, 1),
(1, 7, 1),
-- Porudzbina 2
(2, 5, 2),
(2, 10, 1),
-- Porudzbina 3
(3, 13, 3),
(3, 13, 3),
-- Porudzbina 4
(4, 23, 1),
-- Porudzbina 5
(5, 15, 2),
(5, 4, 2),
-- Porudzbina 6
(6, 26, 2),
-- Porudzbina 7
(7, 26, 1),
-- Porudzbina 8
(8, 26, 3),
(8, 27, 2),
-- Porudzbina 9
(9, 4, 2),
(9, 17, 1),
(9, 29, 1),
-- Porudzbina 10
(10, 4, 1),
-- Porudzbina 11
(11, 6, 2),
-- Porudzbina 12
(12, 22, 1),
(12, 9, 1),
-- Porudzbina 13
(13, 10, 1),
(13, 41, 2),
-- Porudzbina 14
(14, 22, 1),
-- Porudzbina 15
(15, 33, 2),
(15, 12, 1),
-- Porudzbina 16
(16, 27, 1),
(16, 5, 1),
(16, 8, 2),
-- Porudzbina 17
(17, 23, 3),
-- Porudzbina 18
(18, 37, 2),
(18, 2, 1),
-- Porudzbina 19
(19, 12, 2),
-- Porudzbina 20
(20, 19, 1),
(20, 41, 1),
-- Porudzbina 21
(21, 7, 2),
(21, 1, 1),
-- Porudzbina 22
(22, 10, 1),
(22, 23, 3),
-- Porudzbina 23
(23, 3, 2),
(23, 24, 1),
-- Porudzbina 24
(24, 6, 2),
-- Porudzbina 25
(25, 30, 1),
(25, 8, 2),
(25, 11, 1),
-- Porudzbina 26
(26, 14, 2),
-- Porudzbina 27
(27, 5, 1),
(27, 27, 1),
-- Porudzbina 28
(28, 41, 3),
-- Porudzbina 29
(29, 4, 1),
(29, 35, 2),
-- Porudzbina 30
(30, 12, 2),
(30, 41, 1),
-- Porudzbina 31
(31, 8, 1),
-- Porudzbina 32
(32, 2, 1),
(32, 42, 2),
-- Porudzbina 33
(33, 15, 2),
(33, 36, 1),
-- Porudzbina 34
(34, 44, 2),
(34, 26, 2),
-- Porudzbina 35
(35, 7, 1),
(35, 9, 2),
-- Porudzbina 36
(36, 8, 1),
-- Porudzbina 37
(37, 8, 2)



INSERT INTO Racun (Porudzbina_Id, Iznos, Nacin_Placanja)
SELECT 
p.Porudzbina_Id,
SUM(a.Cena * ps.Kolicina) AS Iznos,
CASE
WHEN p.Porudzbina_Id IN (3,4,7,13,15,22,28) THEN N'Kartica'
 ELSE N'Gotovina'
 END AS Nacin_Placanja
FROM PorudzbinaStavka ps
JOIN Artikal a ON ps.Artikal_Id = a.Artikal_Id
JOIN Porudzbina p ON ps.Porudzbina_Id = p.Porudzbina_Id
GROUP BY p.Porudzbina_Id
ORDER BY p.Porudzbina_Id;

