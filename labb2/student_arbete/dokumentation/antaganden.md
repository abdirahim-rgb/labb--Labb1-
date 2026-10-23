# Antaganden och designbeslut

## Butik, medlem och historik

En medlem hyr och reserverar endast i sin medlemsbutik. Byte av medlemsbutik
ingår inte i modellen. Därför kan butiken för en uthyrning eller reservation
härledas genom Medlem.butiksnummer. En trigger stoppar butiksbyten så att
tidigare uthyrningar inte flyttas till en annan butik i beräkningarna.

Detta är ett avgränsande designval. Om butiksbyten eller lån i andra butiker
ska stödjas behöver butik registreras på själva uthyrningen/reservationen.

Varje anställd hör till en butik. Flera filmer vid samma besök registreras
som separata uthyrningsrader. Återkommande lån av samma film får nya uthyrningsID.

ID, medlem och film i en registrerad uthyrning/reservation byts inte i efterhand.
Datum och andra tillåtna uppgifter kan ändras. En rättelse som gäller en annan
film eller medlem behöver hanteras som en separat registrering med bevarad historik.

## Datum och tillgänglighet

Återlämningsdatum är det överenskomna datumet. Faktiskt_återlämningsdatum är NULL
tills filmen verkligen har lämnats tillbaka. Ett passerat överenskommet datum
betyder alltså inte att en kopia är ledig.

Tillgänglighet = antal_kopior − antal pågående uthyrningar i butiken.
Beräkningen ligger i v_filmstatus. Inga individuella kopior behöver identifieras
enligt verksamhetsbeskrivningen. Pris och hyllnamn gäller också butik–film-paret.

Vid nya pågående uthyrningar och vid återöppning kontrolleras att filmen erbjuds
i medlemsbutiken och att kapacitet finns. Lagerantal får inte sänkas under antalet
pågående lån. En lagerpost med uthyrningshistorik eller reservationer får inte tas bort.

Redan avslutade historiska lån kan läggas in med ett faktiskt återlämningsdatum.
De belastar inte dagens lager. Modellen kontrollerar inte överlappning mellan alla
historiska datumintervall; den räknar dagens pågående lån. Framtida tidsbokning
av individuella kopior ingår inte.

## Film, genre och medverkan

Filmnummer identifierar filmen, inte filmpersonalen. Olika personer kan ha
samma namn och identifieras därför med filmpersonalID.

FilmGenre löser M:N mellan film och genre. Parets båda kolumner bildar PK.
Minst en genre ska registreras för varje film. Film och dess FilmGenre-rader
läggs in som ett sammanhängande registreringsarbete. Slutkontrollen i
rule_tests.sql upptäcker filmer utan genre. En vanlig FK garanterar inte
detta minimikrav, och det finns ingen trigger som gör det omöjligt att
tillfälligt sakna en genre medan en ny film registreras.

Medverkan har PK (filmnummer, filmpersonalID, filmroll). En person kan därför
vara både regissör och skådespelare i samma film. Filmroll är ett flervärdigt
attribut på medverkan i den konceptuella modellen och blir en del av nyckeln
i den valda relationsmodellen.

## Betyg

Ett betyg hör till en specifik uthyrning. UNIQUE på uthyrningsID tillåter högst
ett betyg per uthyrning, medan en ny uthyrning av samma film kan få ett nytt betyg.
Skalan är 1–5. Betygsdatum är valfritt; ett angivet datum får inte ligga före
faktisk återlämning. Betyg kräver en återlämnad uthyrning.

Medelbetyg beräknas per film och butik genom uthyrningens medlem. Utan betyg
är medelbetyget NULL. Ett saknat betyg räknas inte som noll.

## Reservationer och automatisk rensning

En ny reservation kräver att filmen erbjuds i medlemsbutiken och att ingen
kopia är ledig vid registreringen. ReservationsID skiljer olika tillfällen.

Senast önskat datum gäller hela kalenderdagen. Ett dagligt MariaDB-event
anropar rensningsproceduren efter att datumet passerat. Proceduren tar bort
reservationer vars film då fortfarande saknar lediga kopior. En reservation
för en tillgänglig film lämnas kvar för hantering i butiken. När den är
hanterad kan personalen ta bort reservationen.

En köordning, automatisk tilldelning och historik över varje ändring av
tillgänglighet ingår inte. Rensningen bedömer läget när jobbet körs.
Servern och dess event_scheduler måste vara igång; vid avstängd server körs
inget jobb. Rensningsproceduren kan även anropas manuellt vid uppstart om
servern varit avstängd under schemalagd tid.

## Vad diagrammet visar

ER-filmuthyrning.drawio är en kopia för labb 2. Följande har förtydligats:

- Filmnummer kopplas till Film och filmpersonalID till Filmpersonal.
- Fria linjeändar har kopplats till avsedda entiteter. Sambandet gör kopplas till Uthyrning.
- Status markeras som beräknat attribut, liksom medelbetyg.
- Filmroll markeras som flervärdigt attribut på medverkan.
- En uthyrning kan ha 0..1 betyg; varje betyg hör till en uthyrning.
- Faktiskt återlämningsdatum har lagts till för att motsvara SQL-modellen.

Butiksfilm, FilmGenre och Medverkan motsvarar samband i det konceptuella
diagrammet. Reservationer får ett eget ID när modellen omvandlas till tabeller.
