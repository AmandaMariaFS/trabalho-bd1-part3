-- Trabalho Semestral 2026 - Campeonato de Xadrez - Parte 3
-- Amanda Maria Ferreira da Silva (15437864)
-- Ana Marina Cosendey Garcia (15648608)
-- Isabella De Sousa Santana (16941052)
-- Lucas Correa Meira (15685588)
-- Insercao dos dados de teste
--
-- Tudo em uma transacao so, porque as restricoes R1, R3 e R5 so sao
-- verificadas no commit.
--
-- Resultados esperados:
--   C1: Hotel Paulista Plaza, 4 jogos
--   C2 (Brasil): Javier Ruiz, Klaus Weber, Mary Johnson
--   C3: 101, 103, 105, 107, 108, 110
--       (102 chegou no hotel depois do jogo 9; 104, 106 e 109 jogaram
--        em hotel onde nao estavam hospedados)
--   C4: Javier Ruiz, Klaus Weber
--   Portugal nao enviou participantes

begin;

-- Paises numerados pela ordem alfabetica
insert into Pais (numPais, nomePais, numClubes) values
 (1, 'Alemanha',       850),
 (2, 'Argentina',      310),
 (3, 'Brasil',         420),
 (4, 'Espanha',        560),
 (5, 'Estados Unidos', 900),
 (6, 'Franca',         610),
 (7, 'India',          730),
 (8, 'Noruega',        120),
 (9, 'Portugal',        95);

insert into Hotel (nomeHotel, telefone, logradouro, numero, cep) values
 ('Hotel Paulista Plaza', 1131112222, 'Av. Paulista',        1000, 01310100),
 ('Ibirapuera Palace',    1135553333, 'Av. Ibirapuera',      2500, 04029200),
 ('Hotel Jardins',        1130884444, 'Rua Oscar Freire',     700, 01426001);

insert into Salao (idSalao, nomeSalao, capacidade, nomeHotel) values
 (1, 'Salao Capablanca', 200, 'Hotel Paulista Plaza'),
 (2, 'Salao Alekhine',   150, 'Hotel Paulista Plaza'),
 (3, 'Salao Botvinnik',  300, 'Ibirapuera Palace'),
 (4, 'Salao Tal',        120, 'Ibirapuera Palace'),
 (5, 'Salao Mecking',    100, 'Hotel Jardins');

insert into Salao_Meios (idSalao, meio_transmissao) values
 (1, 'Televisao'), (1, 'Radio'), (1, 'Video'),
 (2, 'Video'),
 (3, 'Televisao'), (3, 'Internet'),
 (4, 'Radio'),
 (5, 'Internet'), (5, 'Video');

-- Participantes
insert into Participante (numAssoc, nomeAssoc, logradouro, numero, cep, telContato, numPais) values
 (101, 'Joao Silva',       'Rua das Flores',   10, 01001000, 11987650001, 3),
 (102, 'Pedro Costa',      'Rua Augusta',      55, 01305000, 11987650002, 3),
 (103, 'Hans Muller',      'Berliner Str.',    12, 10115000, 4930123456,  1),
 (104, 'Carlos Gomez',     'Av. de Mayo',     300, 10840000, 541143210000,2),
 (105, 'Miguel Torres',    'Calle Mayor',      21, 28013000, 34911234567, 4),
 (106, 'John Smith',       '5th Avenue',      120, 10001000, 12125550106, 5),
 (107, 'Pierre Dubois',    'Rue de Rivoli',    45, 75001000, 33140000107, 6),
 (108, 'Arjun Patel',      'MG Road',          88, 56000100, 91800000108, 7),
 (109, 'Lars Hansen',      'Karl Johans gate',  9, 15400000, 4722000109,  8),
 (110, 'Lucia Fernandez',  'Gran Via',         70, 28013000, 34911234110, 4),
 (201, 'Ana Souza',        'Rua Vergueiro',   900, 04101000, 11987650201, 3),
 (202, 'Klaus Weber',      'Hauptstrasse',      3, 80331000, 4989000202,  1),
 (203, 'Mary Johnson',     'Main Street',      15, 60601000, 13125550203, 5),
 (204, 'Javier Ruiz',      'Calle Florida',   410, 10050000, 541143210204,2);

insert into Jogador (numAssoc, nivel) values
 (101, 8), (102, 7), (103, 9), (104, 6), (105, 7),
 (106, 8), (107, 9), (108, 8), (109, 10), (110, 6);

insert into Arbitro (numAssoc) values (201), (202), (203), (204);

-- Campeonatos (atual e anteriores, para a consulta 4)
insert into Participante_campeonato (numAssoc, nomeCampeonato, tipoParticipacao) values
 (101, 'Mundial Sao Paulo 2026', 'Jogador'),
 (102, 'Mundial Sao Paulo 2026', 'Jogador'),
 (103, 'Mundial Sao Paulo 2026', 'Jogador'),
 (104, 'Mundial Sao Paulo 2026', 'Jogador'),
 (105, 'Mundial Sao Paulo 2026', 'Jogador'),
 (106, 'Mundial Sao Paulo 2026', 'Jogador'),
 (107, 'Mundial Sao Paulo 2026', 'Jogador'),
 (108, 'Mundial Sao Paulo 2026', 'Jogador'),
 (109, 'Mundial Sao Paulo 2026', 'Jogador'),
 (110, 'Mundial Sao Paulo 2026', 'Jogador'),
 (201, 'Mundial Sao Paulo 2026', 'Arbitro'),
 (202, 'Mundial Sao Paulo 2026', 'Arbitro'),
 (203, 'Mundial Sao Paulo 2026', 'Arbitro'),
 (204, 'Mundial Sao Paulo 2026', 'Arbitro'),
 (101, 'Mundial Berlim 2018',        'Jogador'),
 (202, 'Mundial Berlim 2018',        'Jogador'),
 (203, 'Mundial Berlim 2018',        'Arbitro'),
 (204, 'Mundial Buenos Aires 2022',  'Jogador'),
 (201, 'Mundial Buenos Aires 2022',  'Arbitro');

-- Jogos (dezembro de 2026)
insert into Jogo (CodJogo, ano, mes, dia, entradasVendidas, idSalao, arbitro) values
 (1, 2026, 12, 1, 180, 1, 203),   -- Paulista   | Mary (EUA)
 (2, 2026, 12, 1, 250, 3, 201),   -- Ibirapuera | Ana (BR)
 (3, 2026, 12, 2, 190, 1, 202),   -- Paulista   | Klaus (ALE)
 (4, 2026, 12, 2,  90, 5, 204),   -- Jardins    | Javier (ARG)
 (5, 2026, 12, 3, 140, 2, 202),   -- Paulista   | Klaus (ALE)
 (6, 2026, 12, 3, 110, 4, 204),   -- Ibirapuera | Javier (ARG)
 (7, 2026, 12, 4, 200, 1, 201),   -- Paulista   | Ana (BR)
 (8, 2026, 12, 4, 280, 3, 201),   -- Ibirapuera | Ana (BR)
 (9, 2026, 12, 5,  95, 5, 203);   -- Jardins    | Mary (EUA)

insert into jogador_joga (CodJogo, numAssoc, cor) values
 (1, 101, 'Branca'), (1, 103, 'Preta'),   -- BR  x ALE
 (2, 104, 'Branca'), (2, 105, 'Preta'),   -- ARG x ESP
 (3, 106, 'Branca'), (3, 107, 'Preta'),   -- EUA x FRA
 (4, 108, 'Branca'), (4, 109, 'Preta'),   -- IND x NOR
 (5, 102, 'Branca'), (5, 110, 'Preta'),   -- BR  x ESP
 (6, 107, 'Branca'), (6, 101, 'Preta'),   -- FRA x BR
 (7, 109, 'Branca'), (7, 103, 'Preta'),   -- NOR x ALE
 (8, 105, 'Branca'), (8, 106, 'Preta'),   -- ESP x EUA
 (9, 110, 'Branca'), (9, 102, 'Preta');   -- ESP x BR

insert into movimento_jogo (codJogo, idmov, jogada, comentario) values
 (1, 1, 'e4',   'Abertura classica de peao do rei.'),
 (1, 2, 'c5',   'Defesa Siciliana.'),
 (1, 3, 'Cf3',  'Desenvolvimento natural.'),
 (2, 1, 'd4',   'Peao da dama.'),
 (2, 2, 'Cf6',  'Defesa indiana.'),
 (3, 1, 'e4',   'Jogo aberto.'),
 (3, 2, 'e5',   'Resposta simetrica.'),
 (3, 3, 'Bc4',  'Abertura Italiana.'),
 (4, 1, 'c4',   'Abertura Inglesa.'),
 (5, 1, 'e4',   'Peao do rei.'),
 (5, 2, 'e6',   'Defesa Francesa.'),
 (6, 1, 'd4',   'Peao da dama.'),
 (6, 2, 'd5',   'Gambito da Dama a vista.'),
 (6, 3, 'c4',   'Gambito da Dama.'),
 (7, 1, 'Cf3',  'Abertura Reti.'),
 (8, 1, 'e4',   'Peao do rei.'),
 (8, 2, 'c6',   'Defesa Caro-Kann.'),
 (9, 1, 'd4',   'Peao da dama.');

-- Hospedagens
insert into Hotel_participante (nomeHotel, numAssoc, dataEntrada, dataSaida) values
 ('Hotel Paulista Plaza', 101, '2026-11-30', '2026-12-02'),
 ('Ibirapuera Palace',    101, '2026-12-03', '2026-12-04'),
 ('Hotel Paulista Plaza', 102, '2026-12-02', '2026-12-04'),
 ('Hotel Jardins',        102, '2026-12-06', '2026-12-07'),  -- chegou DEPOIS do jogo 9
 ('Hotel Paulista Plaza', 103, '2026-11-30', '2026-12-05'),
 ('Hotel Jardins',        104, '2026-11-30', '2026-12-02'),  -- jogou no Ibirapuera
 ('Ibirapuera Palace',    105, '2026-11-30', '2026-12-05'),
 ('Hotel Paulista Plaza', 106, '2026-12-01', '2026-12-03'),
 ('Hotel Jardins',        106, '2026-12-03', '2026-12-05'),  -- jogo 8 foi no Ibirapuera
 ('Hotel Paulista Plaza', 107, '2026-12-01', '2026-12-02'),
 ('Ibirapuera Palace',    107, '2026-12-02', '2026-12-04'),
 ('Hotel Jardins',        108, '2026-12-01', '2026-12-03'),
 ('Hotel Jardins',        109, '2026-12-01', '2026-12-05'),  -- jogo 7 foi no Paulista
 ('Hotel Paulista Plaza', 110, '2026-12-02', '2026-12-04'),
 ('Hotel Jardins',        110, '2026-12-04', '2026-12-06'),
 ('Ibirapuera Palace',    201, '2026-11-30', '2026-12-05'),
 ('Hotel Paulista Plaza', 202, '2026-12-01', '2026-12-04'),
 ('Hotel Jardins',        203, '2026-11-30', '2026-12-06'),
 ('Hotel Jardins',        204, '2026-12-01', '2026-12-04');

commit;
