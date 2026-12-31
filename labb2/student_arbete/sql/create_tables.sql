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