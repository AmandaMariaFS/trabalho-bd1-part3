-- Trabalho Semestral 2026 - Campeonato de Xadrez - Parte 3
-- Amanda Maria Ferreira da Silva (15437864)
-- Ana Marina Cosendey Garcia (15648608)
-- Isabella De Sousa Santana (16941052)
-- Lucas Correa Meira (15685588)
-- SGBD: PostgreSQL 16
--
-- Script de criacao (mesmo esquema da Parte 2)
-- Obs: foi incluido o atributo nomeSalao em Salao, usado na consulta 5

drop table if exists movimento_jogo, Hotel_participante, jogador_joga, Jogo,
                     Arbitro, Jogador, Participante_campeonato, Participante,
                     Salao_Meios, Salao, Hotel, Pais cascade;

-- Criacao das tabelas com as PKs
create table Pais (
    numPais     numeric(10) not null,
    nomePais    varchar(50) not null,
    numClubes   numeric(5),
    constraint ID_PAIS primary key (numPais),
    constraint UQ_PAIS_NOME unique (nomePais)
);

create table Hotel (
    nomeHotel   varchar(50) not null,
    telefone    numeric(14),
    logradouro  varchar(80),
    numero      numeric(5),
    cep         numeric(8),
    constraint ID_HOTEL primary key (nomeHotel)
);

create table Salao (
    idSalao     numeric(10) not null,
    nomeSalao   varchar(50) not null,
    capacidade  numeric(10) not null,
    nomeHotel   varchar(50) not null,
    constraint ID_SALAO primary key (idSalao)
);

create table Salao_Meios (
    idSalao           numeric(10) not null,
    meio_transmissao  varchar(30) not null,
    constraint ID_SALAO_MEIOS primary key (idSalao, meio_transmissao)
);

create table Participante (
    numAssoc    numeric(10) not null,
    nomeAssoc   varchar(50) not null,
    logradouro  varchar(80),
    numero      numeric(5),
    cep         numeric(8),
    telContato  numeric(14),
    numPais     numeric(10) not null,
    constraint ID_PARTICIPANTE primary key (numAssoc)
);

create table Participante_campeonato (
    numAssoc          numeric(10) not null,
    nomeCampeonato    varchar(50) not null,
    tipoParticipacao  varchar(25) not null,
    constraint ID_PARTICIPANTE_CAMPEONATO primary key (numAssoc, nomeCampeonato)
);

create table Jogador (
    numAssoc  numeric(10) not null,
    nivel     numeric(2)  not null,
    constraint ID_JOGADOR primary key (numAssoc)
);

create table Arbitro (
    numAssoc  numeric(10) not null,
    constraint ID_ARBITRO primary key (numAssoc)
);

create table Jogo (
    CodJogo           numeric(10) not null,
    ano               numeric(4)  not null,
    mes               numeric(2)  not null,
    dia               numeric(2)  not null,
    entradasVendidas  numeric(5),
    idSalao           numeric(10) not null,
    arbitro           numeric(10) not null,
    constraint ID_JOGO primary key (CodJogo)
);

create table jogador_joga (
    CodJogo   numeric(10) not null,
    numAssoc  numeric(10) not null,
    cor       varchar(20) not null,
    constraint ID_JOGADOR_JOGA primary key (CodJogo, numAssoc)
);

create table Hotel_participante (
    dataEntrada  date not null,
    dataSaida    date,
    nomeHotel    varchar(50) not null,
    numAssoc     numeric(10) not null,
    constraint ID_HOTEL_PARTICIPANTE primary key (nomeHotel, numAssoc, dataEntrada)
);

create table movimento_jogo (
    codJogo     numeric(10) not null,
    idmov       numeric(5)  not null,
    jogada      varchar(80),
    comentario  varchar(200),
    constraint ID_MOVIMENTO_JOGO primary key (idmov, codJogo)
);

-- Inclusao das FKs
-- ___________________
alter table Participante add constraint REF_PARTI_PAIS_FK
    foreign key (numPais) references Pais;

alter table Participante_campeonato add constraint REF_PARTI_CAMP_PARTI_FK
    foreign key (numAssoc) references Participante on delete cascade;

alter table Jogador add constraint ID_JOGAD_PARTI_FK
    foreign key (numAssoc) references Participante on delete cascade;

alter table Arbitro add constraint ID_ARBIT_PARTI_FK
    foreign key (numAssoc) references Participante on delete cascade;

alter table Jogo add constraint REF_JOGO_SALAO_FK
    foreign key (idSalao) references Salao;

alter table Jogo add constraint REF_JOGO_ARBIT_FK
    foreign key (arbitro) references Arbitro;

alter table jogador_joga add constraint REF_JOGAD_JOGO_FK
    foreign key (CodJogo) references Jogo on delete cascade;

alter table jogador_joga add constraint REF_JOGAD_JOGAD_FK
    foreign key (numAssoc) references Jogador on delete cascade;

alter table Salao add constraint REF_SALAO_HOTEL_FK
    foreign key (nomeHotel) references Hotel;

alter table Salao_Meios add constraint REF_SALAO_MEIOS_SALAO_FK
    foreign key (idSalao) references Salao on delete cascade;

alter table Hotel_participante add constraint REF_HOTEL_PARTI_HOTEL_FK
    foreign key (nomeHotel) references Hotel;

alter table Hotel_participante add constraint REF_HOTEL_PARTI_PARTI_FK
    foreign key (numAssoc) references Participante on delete cascade;

alter table movimento_jogo add constraint REF_MOVIM_JOGO_FK
    foreign key (codJogo) references Jogo on delete cascade;

-- Restricoes de dominio
alter table Jogador add constraint CK_JOGADOR_NIVEL
    check (nivel between 1 and 10);

alter table jogador_joga add constraint CK_JOGADOR_JOGA_COR
    check (cor in ('Branca', 'Preta'));

alter table Jogo add constraint CK_JOGO_MES
    check (mes between 1 and 12);

alter table Jogo add constraint CK_JOGO_DIA
    check (dia between 1 and 31);

alter table Jogo add constraint CK_JOGO_ENTRADAS
    check (entradasVendidas >= 0);

alter table Salao add constraint CK_SALAO_CAPACIDADE
    check (capacidade > 0);

alter table Participante_campeonato add constraint CK_TIPO_PARTICIPACAO
    check (tipoParticipacao in ('Jogador', 'Arbitro'));

alter table Hotel_participante add constraint CK_DATAS_HOSPEDAGEM
    check (dataSaida is null or dataSaida >= dataEntrada);
