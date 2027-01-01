SET NAMES utf8mb4;

CREATE DATABASE filmuthyrning;
USE filmuthyrning;
CREATE TABLE Butik (
    butiksnummer INTEGER NOT NULL,
    namn VARCHAR(50) NOT NULL,
    telefonnummer VARCHAR(50) NOT NULL,
    gata VARCHAR(50) NOT NULL,
    stad VARCHAR (50) NOT NULL,
    postnummer VARCHAR(6) NOT NULL,
    husnummer VARCHAR(50) NOT NULL,
    PRIMARY KEY (butiksnummer)
);

CREATE TABLE Medlem (
    medlemsnummer INTEGER NOT NULL,
    namn VARCHAR(50) NOT NULL,
    adress VARCHAR(50) NOT NULL,
    medlemskapets_startdatum DATE NOT NULL,
    butiksnummer INTEGER NOT NULL,
    PRIMARY KEY (medlemsnummer),
    FOREIGN KEY (butiksnummer) REFERENCES Butik(butiksnummer)
);

CREATE TABLE Anställd (
    anställningsnummer INTEGER NOT NULL,
    namn VARCHAR(50) NOT NULL,
    roll VARCHAR(50) NOT NULL,
    lön INTEGER NOT NULL,
    butiksnummer INTEGER NOT NULL,
    PRIMARY KEY (anställningsnummer),
    FOREIGN KEY (butiksnummer) REFERENCES Butik(butiksnummer)
);

CREATE TABLE Film (
    filmnummer INTEGER NOT NULL,
    titel VARCHAR(100) NOT NULL,
    filmlängd INTEGER NOT NULL,
    PRIMARY KEY (filmnummer)
);

CREATE TABLE Genre (
    genreID INTEGER NOT NULL,
    namn VARCHAR(50) NOT NULL,
    PRIMARY KEY (genreID)
);

CREATE TABLE Filmpersonal (
    filmpersonalID INTEGER NOT NULL,
    namn VARCHAR(50) NOT NULL,
    PRIMARY KEY (filmpersonalID)
);

CREATE TABLE Uthyrning (
    uthyrningsID INTEGER NOT NULL,
    uthyrningsdatum DATE NOT NULL,
    återlämningsdatum DATE NOT NULL,
    faktiskt_återlämningsdatum DATE NULL,
    filmnummer INTEGER NOT NULL,
    medlemsnummer INTEGER NOT NULL,
    PRIMARY KEY (uthyrningsID),
    FOREIGN KEY (filmnummer) REFERENCES Film (filmnummer),
    FOREIGN KEY (medlemsnummer) REFERENCES Medlem (medlemsnummer)

);

CREATE TABLE Betyg (
    betygsID INTEGER NOT NULL,
    betygsvärde INTEGER NOT NULL CHECK (betygsvärde >= 1 AND betygsvärde <=5),
    betygsdatum DATE NOT NULL,
    uthyrningsID INTEGER NOT NULL UNIQUE ,
    PRIMARY KEY (betygsID),
    FOREIGN KEY (uthyrningsID) REFERENCES Uthyrning (uthyrningsID) 
);

CREATE TABLE erbjuder (
    filmnummer INTEGER NOT NULL,
    butiksnummer INTEGER NOT NULL,
    hyllnamn VARCHAR(50) NOT NULL,
    hyrpris INTEGER NOT NULL,
    antal_kopior INTEGER NOT NULL,
    PRIMARY KEY (filmnummer, butiksnummer),
    FOREIGN KEY (filmnummer) REFERENCES Film (filmnummer),
    FOREIGN KEY (butiksnummer) REFERENCES Butik (butiksnummer)

);

CREATE TABLE tillhör (
    genreID INTEGER NOT NULL,
    filmnummer INTEGER NOT NULL,
    PRIMARY KEY (genreID,filmnummer),
    FOREIGN KEY (genreID) REFERENCES Genre (genreID),
    FOREIGN KEY (filmnummer) REFERENCES Film (filmnummer)

);

CREATE TABLE medverkar_i (
    filmroll VARCHAR(50) NOT NULL,
    filmpersonalID INTEGER NOT NULL,
    filmnummer INTEGER NOT NULL,
    PRIMARY KEY (filmroll, filmpersonalID, filmnummer),
    FOREIGN KEY (filmpersonalID) REFERENCES Filmpersonal (filmpersonalID),
    FOREIGN KEY (filmnummer) REFERENCES Film (filmnummer)

);

CREATE TABLE reserverar (
    medlemsnummer INTEGER NOT NULL,
    filmnummer INTEGER NOT NULL,
    registreringsdatum DATE NOT NULL,
    senast_önskat_datum DATE NOT NULL,
    PRIMARY KEY (medlemsnummer, filmnummer, registreringsdatum),
    FOREIGN KEY (medlemsnummer ) REFERENCES Medlem (medlemsnummer ),
    FOREIGN KEY (filmnummer) REFERENCES Film (filmnummer)

    
);