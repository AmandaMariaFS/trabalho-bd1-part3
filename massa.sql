INSERT INTO Hotel (NomeHotel, EndHotel, Telefone) VALUES
('Hotel Central', 'Av. Paulista, 1000', '1130001000'),
('Grand Palace', 'Rua Augusta, 500', '1130002000'),
('Royal Plaza', 'Av. Rebouças, 1200', '1130003000'),
('Hotel Paulista', 'Rua da Consolação, 800', '1130004000');

INSERT INTO Pais (NumPais, NomePais, NumClubes) VALUES
(1, 'Brasil', 50),
(2, 'Noruega', 20),
(3, 'Estados Unidos', 80),
(4, 'Índia', 60),
(5, 'França', 45),
(6, 'China', 70),
(7, 'Espanha', 55),
(8, 'Argentina', 35);

INSERT INTO Participante (NumAssoc, NomeAssoc, Endereco, TelContato, CodPais, TipoPart) VALUES
(1, 'Magnus Carlsen', 'Rua A, 10', '47999990001', 2, 'Jogador'),
(2, 'Hikaru Nakamura', 'Rua B, 20', '1999990002', 3, 'Jogador'),
(3, 'Viswanathan Anand', 'Rua C, 30', '91999990003', 4, 'Jogador'),
(4, 'Alireza Firouzja', 'Rua D, 40', '33999990004', 5, 'Jogador'),
(5, 'Ding Liren', 'Rua E, 50', '86999990005', 6, 'Jogador'),
(6, 'Fabiano Caruana', 'Rua F, 60', '1999990006', 3, 'Jogador'),
(7, 'Gukesh Dommaraju', 'Rua G, 70', '91999990007', 4, 'Jogador'),
(8, 'Luis Paulo Supi', 'Rua H, 80', '11999990008', 1, 'Jogador'),
(9, 'Carlos Silva', 'Rua I, 90', '11999990009', 1, 'Arbitro'),
(10, 'Ana Souza', 'Rua J, 100', '34999990010', 7, 'Arbitro'),
(11, 'Roberto Gómez', 'Rua K, 110', '54999990011', 8, 'Arbitro'),
(12, 'Claire Laurent', 'Rua L, 120', '33999990012', 5, 'Arbitro');

INSERT INTO Salao (IdSal, NomeHotel, capacidade) VALUES
(1, 'Hotel Central', 200),
(2, 'Hotel Central', 100),
(3, 'Grand Palace', 150),
(4, 'Royal Plaza', 300),
(5, 'Hotel Paulista', 120);

INSERT INTO Acomoda (NomeHotel, NumAssoc, DataSaida, DataEntrada) VALUES
('Hotel Central', 1, '2026-10-16', '2026-10-10'),
('Hotel Central', 2, '2026-10-16', '2026-10-10'),
('Hotel Central', 9, '2026-10-16', '2026-10-10'),
('Grand Palace', 3, '2026-10-16', '2026-10-10'),
('Grand Palace', 4, '2026-10-16', '2026-10-10'),
('Grand Palace', 10, '2026-10-16', '2026-10-10'),
('Royal Plaza', 5, '2026-10-16', '2026-10-10'),
('Royal Plaza', 6, '2026-10-16', '2026-10-10'),
('Royal Plaza', 11, '2026-10-16', '2026-10-10'),
('Hotel Paulista', 7, '2026-10-16', '2026-10-10'),
('Hotel Paulista', 8, '2026-10-16', '2026-10-10'),
('Hotel Paulista', 12, '2026-10-16', '2026-10-10');

INSERT INTO Jogador (NumAssoc, Nivel) VALUES
(1, 2830),
(2, 2790),
(3, 2750),
(4, 2765),
(5, 2780),
(6, 2800),
(7, 2775),
(8, 2610);

INSERT INTO CampPart (NumAssoc, NomeCamp, TipoParticip) VALUES
(1, 'Mundial 2026', 'Jogador'),
(2, 'Mundial 2026', 'Jogador'),
(3, 'Mundial 2026', 'Jogador'),
(4, 'Mundial 2026', 'Jogador'),
(5, 'Mundial 2026', 'Jogador'),
(6, 'Mundial 2026', 'Jogador'),
(7, 'Mundial 2026', 'Jogador'),
(8, 'Mundial 2026', 'Jogador'),
(9, 'Mundial 2026', 'Arbitro'),
(10, 'Mundial 2026', 'Arbitro'),
(11, 'Mundial 2026', 'Arbitro'),
(12, 'Mundial 2026', 'Arbitro'),
(1, 'Aberto Internacional 2026', 'Jogador'),
(8, 'Aberto Internacional 2026', 'Jogador');

INSERT INTO MedioSal (IdSal, Medio) VALUES
(1, 'TV'),
(1, 'Internet'),
(2, 'Internet'),
(3, 'TV'),
(3, 'Radio'),
(4, 'TV'),
(4, 'Internet'),
(5, 'Radio');

INSERT INTO Jogo (CodJogo, NumArb, IdSal, EntrVend, DiaJorn, MesJorn, AnoJorn) VALUES
(1, 9, 1, 180, 11, 10, 2026),
(2, 10, 3, 140, 11, 10, 2026),
(3, 11, 4, 250, 12, 10, 2026),
(4, 12, 2, 90, 12, 10, 2026),
(5, 10, 5, 110, 13, 10, 2026),
(6, 11, 1, 200, 14, 10, 2026);

INSERT INTO Movimento (CodJogo, IdMov, Jogada, Comentario) VALUES
(1, 1, 'e4', 'Abertura do peão do rei'),
(1, 2, 'e5', 'Resposta simétrica'),
(1, 3, 'Cf3', 'Desenvolvimento do cavalo'),
(1, 4, 'Cc6', 'Defesa do peão em e5'),
(2, 1, 'd4', 'Abertura do peão da dama'),
(2, 2, 'Cf6', 'Defesa indiana'),
(2, 3, 'c4', 'Controle do centro'),
(3, 1, 'c4', 'Abertura inglesa'),
(3, 2, 'e5', 'Avanço central das pretas'),
(3, 3, 'Cc3', 'Desenvolvimento'),
(4, 1, 'e4', 'Abertura do peão do rei'),
(4, 2, 'c5', 'Defesa siciliana'),
(4, 3, 'Cf3', 'Linha principal'),
(5, 1, 'd4', 'Abertura da dama'),
(5, 2, 'd5', 'Resposta simétrica'),
(5, 3, 'c4', 'Gambito da dama'),
(6, 1, 'Cf3', 'Abertura Réti'),
(6, 2, 'd5', 'Ocupação do centro'),
(6, 3, 'g3', 'Preparação para fianqueto');

INSERT INTO Joga (CodJogo, NumJogador, Cor) VALUES
(1, 1, 'Brancas'),
(1, 2, 'Pretas'),
(2, 3, 'Brancas'),
(2, 4, 'Pretas'),
(3, 5, 'Brancas'),
(3, 6, 'Pretas'),
(4, 7, 'Brancas'),
(4, 8, 'Pretas'),
(5, 8, 'Brancas'),
(5, 1, 'Pretas'),
(6, 4, 'Brancas'),
(6, 5, 'Pretas');