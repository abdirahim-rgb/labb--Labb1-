```
Butik (butiksnummer,namn,telefonnummer,gata,stad,postnummer,husnummer)
// butiksnummer är PK

Medlem (medlemsnummer,namn,adress,medlemskapets_startdatum, butiksnummer)
// medlemsnummer är PK
// butiksnummer är FK från Butik

Anställd (anställningsnummer,namn,roll,lön, butiksnummer)
// anställningsnummer är PK
// butiksnummer är FK från Butik 

Film (filmnummer,titel,filmlängd)
// filmnummer är PK

medverkar_i (filmroll,filmpersonalID,filmnummer)
// filmroll,filmpersonalID,filmnummer är PK
// filmpersonalID är FK från Filmpersonal 
// filmnummer är FK från Film

Genre (genreID,namn)
//genreID är PK

tillhör (genreID,filmnummer)
//genreID,filmnummer är PK
// genreID är FK från Genre
// filmnummer är FK från Film

Filmpersonal (filmpersonalID,namn)
//filmpersonalID är PK

erbjuder (filmnummer,butiksnummer,hyllnamn,hyrpris,antal_kopior)
// filmnummer,butiksnummer är PK 
// filmnummer är FK från Film
// butiksnummer är FK från Butik

Uthyrning (uthyrningsID,uthyrningsdatum,återlämningsdatum,faktiskt_återlämningsdatum,filmnummer,medlemsnummer)
// uthyrningsID är PK
// filmnummer är FK från Film
// medlemsnummer är FK från Medlem

Betyg (betygsvärde,betygsdatum,uthyrningsID,betygsID)
// betygsID är PK
// uthyrningsID är FK från Uthyrning, UNIQUE

reserverar (medlemsnummer,filmnummer,registreringsdatum,senast_önskat_datum)
// registreringsdatum,medlemsnummer,filmnummer är PK
// medlemsnummer är FK från Medlem 
// filmnummer är FK från Film
```