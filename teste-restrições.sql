-- 1. Restrição: exatamente 2 jogadores por jogo (devem falhar)
INSERT INTO Joga (CodJogo, NumJogador, Cor) VALUES (1, 3, 'Brancas');
DELETE FROM Joga WHERE CodJogo = 1 AND NumJogador = 3;

-- 2. Restrição: árbitro não pode arbitrar jogador do mesmo país
-- Setup: cria jogo 7 com árbitro 9 (Brasil)
INSERT INTO Jogo (CodJogo, NumArb, IdSal, EntrVend, DiaJorn, MesJorn, AnoJorn) VALUES (7, 9, 1, 50, 15, 10, 2026);
-- Deve falhar: jogador 8 também é do Brasil
INSERT INTO Joga (CodJogo, NumJogador, Cor) VALUES (7, 8, 'Brancas');

-- 3. Restrição: todo participante deve participar de pelo menos um jogo (deve falhar)
-- Árbitro 12 só arbitra o jogo 4 e não joga nenhum
UPDATE Jogo SET NumArb = 10 WHERE CodJogo = 4;

-- 4. Restrição: entradas vendidas não podem extrapolar a capacidade do salão (deve falhar)
-- Salão 2 tem capacidade 100
INSERT INTO Jogo (CodJogo, NumArb, IdSal, EntrVend, DiaJorn, MesJorn, AnoJorn) VALUES (8, 10, 2, 150, 16, 10, 2026);

-- 5. Restrição: todo jogo deve ter pelo menos um movimento
-- Setup: insere 1 movimento no jogo 7
INSERT INTO Movimento (CodJogo, IdMov, Jogada, Comentario) VALUES (7, 1, 'e4', 'Abertura');
-- Deve falhar: tenta remover o único movimento do jogo 7
DELETE FROM Movimento WHERE CodJogo = 7 AND IdMov = 1;

-- 6. Restrição: um jogador não pode jogar contra si mesmo
-- Setup: insere jogador 1 no jogo 7
INSERT INTO Joga (CodJogo, NumJogador, Cor) VALUES (7, 1, 'Brancas');
-- Deve falhar: tenta inserir o mesmo jogador 1 novamente no jogo 7
INSERT INTO Joga (CodJogo, NumJogador, Cor) VALUES (7, 1, 'Pretas');

-- 7. Restrição: apenas um jogo por dia na mesma sala (deve falhar)
-- Salão 1 já tem o jogo 1 em 11/10/2026
INSERT INTO Jogo (CodJogo, NumArb, IdSal, EntrVend, DiaJorn, MesJorn, AnoJorn) VALUES (9, 10, 1, 100, 11, 10, 2026);