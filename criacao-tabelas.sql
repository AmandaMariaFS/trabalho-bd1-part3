CREATE SCHEMA IF NOT EXISTS campeonato_xadrez;
USE campeonato_xadrez;

CREATE TABLE Hotel (
    NomeHotel VARCHAR(100),
    EndHotel VARCHAR(200),
    Telefone VARCHAR(20),
    PRIMARY KEY (NomeHotel)
);

CREATE TABLE Pais (
    NumPais INT,
    NomePais VARCHAR(100),
    NumClubes INT,
    PRIMARY KEY (NumPais)
);

CREATE TABLE Participante (
    NumAssoc INT,
    NomeAssoc VARCHAR(100),
    Endereco VARCHAR(200),
    TelContato VARCHAR(20),
    CodPais INT,
    TipoPart VARCHAR(50),
    PRIMARY KEY (NumAssoc),
    FOREIGN KEY (CodPais) REFERENCES Pais(NumPais)
);

CREATE TABLE Salao (
    IdSal INT,
    NomeHotel VARCHAR(100),
    capacidade INT,
    PRIMARY KEY (IdSal),
    FOREIGN KEY (NomeHotel) REFERENCES Hotel(NomeHotel)
);

CREATE TABLE Acomoda (
    NomeHotel VARCHAR(100),
    NumAssoc INT,
    DataSaida DATE,
    DataEntrada DATE,
    PRIMARY KEY (NomeHotel, NumAssoc),
    FOREIGN KEY (NomeHotel) REFERENCES Hotel(NomeHotel),
    FOREIGN KEY (NumAssoc) REFERENCES Participante(NumAssoc)
);

CREATE TABLE Jogador (
    NumAssoc INT,
    Nivel INT,
    PRIMARY KEY (NumAssoc),
    FOREIGN KEY (NumAssoc) REFERENCES Participante(NumAssoc)
);

CREATE TABLE CampPart (
    NumAssoc INT,
    NomeCamp VARCHAR(100),
    TipoParticip VARCHAR(50),
    PRIMARY KEY (NumAssoc, NomeCamp),
    FOREIGN KEY (NumAssoc) REFERENCES Participante(NumAssoc)
);

CREATE TABLE MedioSal (
    IdSal INT,
    Medio VARCHAR(100),
    PRIMARY KEY (IdSal, Medio),
    FOREIGN KEY (IdSal) REFERENCES Salao(IdSal)
);

CREATE TABLE Jogo (
    CodJogo INT,
    NumArb INT,
    IdSal INT,
    EntrVend INT,
    DiaJorn INT,
    MesJorn INT,
    AnoJorn INT,
    PRIMARY KEY (CodJogo),
    FOREIGN KEY (NumArb) REFERENCES Participante(NumAssoc),
    FOREIGN KEY (IdSal) REFERENCES Salao(IdSal),
    CONSTRAINT uq_salao_data UNIQUE (IdSal, DiaJorn, MesJorn, AnoJorn)
);

CREATE TABLE Movimento (
    CodJogo INT,
    IdMov INT,
    Jogada VARCHAR(50),
    Comentario TEXT,
    PRIMARY KEY (CodJogo, IdMov),
    FOREIGN KEY (CodJogo) REFERENCES Jogo(CodJogo)
);

CREATE TABLE Joga (
    CodJogo INT,
    NumJogador INT,
    Cor VARCHAR(7),
    PRIMARY KEY (CodJogo, NumJogador),
    FOREIGN KEY (CodJogo) REFERENCES Jogo(CodJogo),
    FOREIGN KEY (NumJogador) REFERENCES Jogador(NumAssoc)
);