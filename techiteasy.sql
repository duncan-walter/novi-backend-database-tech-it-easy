-- Huiswerkopdracht
-- https://github.com/hogeschoolnovi/backend-database-tech-it-easy/blob/main/assets/teachItEasyKlassendiagram.jpg
-- Nederlands en Engels worden door elkaar gebruikt maar ik hou de klassendiagram aan.
-- CREATE queries:
DROP TABLE IF EXISTS public."User";
CREATE TABLE public."User"
(
	"Username" VARCHAR(50) PRIMARY KEY,
	"Password" VARCHAR(255) NOT NULL,
	"Adres" VARCHAR(255) NOT NULL,
	"Functie" VARCHAR(255) NOT NULL,
	"Loonschaal" INT, 
	"Vakantiedagen" INT 
);

DROP TABLE IF EXISTS public."Television_WallBracket";
DROP TABLE IF EXISTS public."Television";
DROP TABLE IF EXISTS public."RemoteController";
DROP TABLE IF EXISTS public."CiModule";
DROP TABLE IF EXISTS public."WallBracket";
DROP TABLE IF EXISTS public."ProductDetails";
CREATE TABLE public."ProductDetails"
(
	"ProductDetailsId" SERIAL PRIMARY KEY,
	"Name" VARCHAR(255) NOT NULL,
	"Brand" VARCHAR(255) NOT NULL,
	"Price" MONEY NOT NULL,
	"CurrentStock" INT NOT NULL DEFAULT 0,
	"Sold" INT NOT NULL DEFAULT 0,
	"DateSold" DATE NOT NULL, -- Dit attribuut klopt na mijn idee niet op een product (wel op een verkoop), maar ik maak de database direct na o.b.v. de klassendiagram
	"Type" VARCHAR(50) NOT NULL
);

CREATE TABLE public."RemoteController"
(
	"RemoteControllerId" SERIAL PRIMARY KEY,
	"ProductDetailsId" INT NOT NULL,
	"Smart" BOOLEAN NOT NULL DEFAULT FALSE,
	"BatteryType" VARCHAR(50),
	FOREIGN KEY ("ProductDetailsId") REFERENCES public."ProductDetails"("ProductDetailsId")
);

CREATE TABLE public."CiModule"
(
	"CiModuleId" SERIAL PRIMARY KEY,
	"ProductDetailsId" INT NOT NULL,
	"Provider" VARCHAR(50),
	"Encoding" VARCHAR(50),
	FOREIGN KEY ("ProductDetailsId") REFERENCES public."ProductDetails"("ProductDetailsId")
);

CREATE TABLE public."Television"
(
	"TelevisionId" SERIAL PRIMARY KEY,
	"ProductDetailsId" INT NOT NULL,
	"RemoteControllerId" INT UNIQUE, -- Ik gebruik UNIQUE omdat de klassendiagram de volgende relatie aangeeft RemoteController > 0..1 Television
	"CiModuleId" INT, -- Ik gebruik UNIQUE niet omdat de klassendiagram de volgende relatie aangeeft CIModule > 0..* Television
	"Height" DOUBLE PRECISION NOT NULL DEFAULT 0,
	"Width" DOUBLE PRECISION NOT NULL DEFAULT 0,
	"SchermKwaliteit" VARCHAR(50),
	"Wifi" BOOLEAN NOT NULL DEFAULT FALSE,
	"SmartTv" BOOLEAN NOT NULL DEFAULT FALSE,
	"VoiceControl" BOOLEAN NOT NULL DEFAULT FALSE,
	"Hdr" BOOLEAN NOT NULL DEFAULT FALSE,
	FOREIGN KEY ("ProductDetailsId") REFERENCES public."ProductDetails"("ProductDetailsId"),
	FOREIGN KEY ("RemoteControllerId") REFERENCES public."RemoteController"("RemoteControllerId") ON DELETE SET NULL,
	FOREIGN KEY ("CiModuleId") REFERENCES public."CiModule"("CiModuleId") ON DELETE SET NULL
);

CREATE TABLE public."WallBracket"
(
	"WallBracketId" SERIAL PRIMARY KEY,
	"ProductDetailsId" INT NOT NULL,
	"Adjustable" BOOLEAN NOT NULL DEFAULT FALSE,
	"BevestigingsMethode" VARCHAR(50), -- Deze is ook apart, het type van de class komt in de klassediagram voor als "BevestigingsMethode", voor nu gebruik ik een VARCHAR
	"Height" DOUBLE PRECISION NOT NULL DEFAULT 0,
	"Width" DOUBLE PRECISION NOT NULL DEFAULT 0,
	FOREIGN KEY ("ProductDetailsId") REFERENCES public."ProductDetails"("ProductDetailsId")
);

CREATE TABLE public."Television_WallBracket"
(
	"TelevisionId" INT NOT NULL,
	"WallBracketId" INT NOT NULL,
    PRIMARY KEY ("TelevisionId", "WallBracketId"),
	FOREIGN KEY ("TelevisionId") REFERENCES public."Television"("TelevisionId"),
    FOREIGN KEY ("WallBracketId") REFERENCES public."WallBracket"("WallBracketId")
);





-- INSERT INTO queries:
INSERT INTO public."User" ("Username", "Password", "Adres", "Functie", "Loonschaal", "Vakantiedagen")
VALUES
('henksgebruikersnaam', 'henkieee', 'Dorpsstraat 1', 'Opper Henk', 2000, 50),
('nogeengebruikersnaam', 'niethenk', 'Dorpsstraat 2', 'Henk in de gaten houden', 3000, 25);

INSERT INTO public."ProductDetails" ("ProductDetailsId", "Name", "Brand", "Price", "DateSold", "Type")
VALUES
(1, 'SAMSUNG QLED', 'SAMSUNG', 1000.12, NOW(), 'TV'),
(2, 'SAMSUNG REMOTE', 'SAMSUNG', 50, NOW(), 'Remote'),
(3, 'CI-Module', 'Een merk', 200, NOW(), 'CI-Modole'),
(4, 'Skere Wall Bracket', 'Nog een ander merk', 10, NOW(), 'Wall Bracket'),
(5, 'Luxe Wall Bracket', 'Een beter merk dan nog een ander merk', 500, NOW(), 'Wall Bracket');

INSERT INTO public."Television" ("TelevisionId", "ProductDetailsId", "Height", "Width")
VALUES (1, 1, 90, 180);

INSERT INTO public."RemoteController" ("RemoteControllerId", "ProductDetailsId", "BatteryType")
VALUES (1, 2, 'Huge');

INSERT INTO public."CiModule" ("CiModuleId", "ProductDetailsId", "Provider")
VALUES (1, 3, 'Ziggo');

INSERT INTO public."WallBracket" ("WallBracketId", "ProductDetailsId", "BevestigingsMethode")
VALUES
(1, 4, 'Handmatig'),
(2, 5, 'Automatisch');

INSERT INTO public."Television_WallBracket" ("TelevisionId", "WallBracketId")
VALUES
(1, 1),
(1, 2);

UPDATE public."Television" AS Television
SET "RemoteControllerId" = 1, "CiModuleId" = 1
WHERE Television."TelevisionId" = 1;





-- SELECT queries:
SELECT * FROM public."User";

SELECT
	Television."TelevisionId",
	TelevisionDetails."Name",
	TelevisionDetails."Brand",
	TelevisionDetails."Price",
	Television."Height",
	Television."Width",
	TelevisionDetails."CurrentStock",
	RemoteControllerDetails."Name" AS "RemoteControllerName",
	CiModuleDetails."Name" AS "CiModuleName",
	STRING_AGG(WallBracketDetails."Name", ', ') AS "WallBracketNames"
FROM public."Television" AS Television
JOIN public."ProductDetails" AS TelevisionDetails ON Television."ProductDetailsId" = TelevisionDetails."ProductDetailsId"
LEFT JOIN public."RemoteController" AS RemoteController ON Television."RemoteControllerId" = RemoteController."RemoteControllerId"
	LEFT JOIN public."ProductDetails" AS RemoteControllerDetails ON RemoteController."ProductDetailsId" = RemoteControllerDetails."ProductDetailsId"
LEFT JOIN public."CiModule" AS CiModule ON Television."CiModuleId" = CiModule."CiModuleId"
	LEFT JOIN public."ProductDetails" AS CiModuleDetails ON CiModule."ProductDetailsId" = CiModuleDetails."ProductDetailsId"
LEFT JOIN public."Television_WallBracket" AS Television_WallBracket ON Television_WallBracket."TelevisionId" = Television."TelevisionId"
	JOIN public."WallBracket" AS WallBracket ON WallBracket."WallBracketId" = Television_WallBracket."WallBracketId"
		JOIN public."ProductDetails" AS WallBracketDetails ON WallBracket."ProductDetailsId" = WallBracketDetails."ProductDetailsId"	
WHERE Television."TelevisionId" = 1
GROUP BY -- Doordat een televisie meerdere wall brackets kan hebben, en ik deze in één kolom wou tonen, gebruikt ik hier een GROUP BY (met een STRING_AGG in de SELECT)
	Television."TelevisionId",
	TelevisionDetails."Name",
	TelevisionDetails."Brand",
	TelevisionDetails."Price",
	Television."Height",
	Television."Width",
	TelevisionDetails."CurrentStock",
	RemoteControllerDetails."Name",
	CiModuleDetails."Name";