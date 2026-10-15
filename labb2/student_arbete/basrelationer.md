# Butik och Anställd
Butik(butiksnummer [PK], namn, telefonnummer, gata, husnummer, postnummer, stad)

Anställd(anställningsnummer [PK], namn, lön, roll, butiksnummer [FK])

Motivering: Butiksnummer är FK i Anställd och visar vilken butik varje anställd arbetar i. Flera anställda kan ha samma butiksnummer, men varje anställd har ett unikt anställningsnummer.

# Medlem och Uthyrning
Medlem(medlemsnummer [PK], namn, adress, medlemskapets_startdatum, butiksnummer [FK])

Uthyrning(uthyrningsID [PK], uthyrningsdatum, återlämningsdatum, faktiskt_återlämningsdatum, medlemsnummer [FK], filmnummer [FK])

Motivering: Varje medlem tillhör en butik. Varje uthyrning hör till en medlem och avser en film. UthyrningsID identifierar uthyrningstillfället, så att samma medlem kan hyra samma film igen.

# Film, genre och filmpersonal
Film(filmnummer [PK], titel, filmlängd)

Genre(genreID [PK], namn)

Filmpersonal(filmpersonalID [PK], namn)

Filmnummer identifierar en film. FilmpersonalID identifierar en person, även när flera personer har samma namn.

# Kopplingstabeller för M:N
FilmGenre(filmnummer [PK, FK], genreID [PK, FK])

Medverkan(filmnummer [PK, FK], filmpersonalID [PK, FK], filmroll [PK])

Butiksfilm(butiksnummer [PK, FK], filmnummer [PK, FK], hyrpris, antal_kopior, hyllnamn)

I FilmGenre bildar filmnummer och genreID tillsammans primärnyckeln.

I Medverkan bildar filmnummer, filmpersonalID och filmroll tillsammans primärnyckeln. En person kan därför ha flera olika roller i samma film, men samma kombination av film, person och roll får inte registreras flera gånger.

I Butiksfilm bildar butiksnummer och filmnummer tillsammans primärnyckeln. Hyrpris, antal kopior och hyllnamn gäller en viss film i en viss butik och kan skilja sig mellan butiker.

Markeringen [PK, FK] betyder att kolumnen både ingår i den sammansatta primärnyckeln och är en främmande nyckel. Den är inte ensam primärnyckel.

# Reservation och Betyg
Reservation(reservationsID [PK], registreringsdatum, senast_önskat_datum, medlemsnummer [FK], filmnummer [FK])

Betyg(betygsID [PK], betygsvärde, betygsdatum, uthyrningsID [FK, UNIQUE])

ReservationsID identifierar ett reservationstillfälle. Samma medlem kan därför reservera samma film igen vid ett senare tillfälle.

Betyg hör till en specifik uthyrning. UthyrningsID ska vara obligatoriskt och unikt i Betyg. Därmed kan en uthyrning ha högst ett betyg. En uthyrning utan betyg saknar en motsvarande rad i Betyg.

# Främmande  nycklar 

| Tabell och FK | Hänvisar till |
|---|---|
| Anställd.butiksnummer | Butik.butiksnummer |
| Medlem.butiksnummer | Butik.butiksnummer |
| Uthyrning.medlemsnummer | Medlem.medlemsnummer |
| Uthyrning.filmnummer | Film.filmnummer |
| FilmGenre.filmnummer | Film.filmnummer |
| FilmGenre.genreID | Genre.genreID |
| Medverkan.filmnummer | Film.filmnummer |
| Medverkan.filmpersonalID | Filmpersonal.filmpersonalID |
| Butiksfilm.butiksnummer | Butik.butiksnummer |
| Butiksfilm.filmnummer | Film.filmnummer |
| Reservation.medlemsnummer | Medlem.medlemsnummer |
| Reservation.filmnummer | Film.filmnummer |
| Betyg.uthyrningsID | Uthyrning.uthyrningsID |

# Antaganden och designval

- Vi antar att en medlem hyr och reserverar endast i sin medlemsbutik. Byte av medlemsbutik ingår inte i modellen. Butiken för en uthyrning eller reservation bestäms därför via Medlem.
- Varje uthyrningsrad avser en film. Flera filmer vid samma besök registreras som separata uthyrningar.
- Återlämningsdatum används som det överenskomna återlämningsdatumet.
- Faktiskt_återlämningsdatum läggs till för att visa när filmen verkligen lämnades tillbaka. Värdet är NULL så länge uthyrningen pågår. Ett passerat överenskommet datum innebär alltså inte att filmen är återlämnad.
- Vi använder en egen primärnyckel, reservationsID, för att skilja olika reservationstillfällen.
- En uthyrning kan ha noll eller ett betyg. Betyg får registreras efter faktisk återlämning.
- Filmroll beskriver en persons medverkan i en viss film. En person kan ha flera olika roller i samma film.

# Beräknade uppgifter och verksamhetsregler

Tillgänglighet och medelbetyg beräknas per film och butik och lagras inte som vanliga kolumner i Butiksfilm.

Tillgängligheten beror på antal kopior minus pågående uthyrningar. En pågående uthyrning har NULL i faktiskt_återlämningsdatum. Filmen är tillgänglig när minst en kopia finns kvar.

Medelbetyget beräknas från betygen för filmens uthyrningar i butiken. Om betyg saknas finns inget medelbetyg.

Vid registrering behöver följande verksamhetsregler kontrolleras:

- Filmen ska erbjudas i medlemmens butik.
- En uthyrning kräver att en kopia är tillgänglig.
- En reservation gäller en film som inte är tillgänglig.
- Betyg får registreras först efter faktisk återlämning.
- Reservationer som inte kan uppfyllas senast önskat datum ska tas bort automatiskt.
