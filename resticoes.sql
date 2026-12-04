DELIMITER $$

-- 1. Todo jogo tenha exatamente dois jogadores
-- (A inserção inicial de 2 jogadores depende da aplicação/procedure; as triggers impedem ultrapassar 2 ou reduzir abaixo de 2)
CREATE TRIGGER trg_joga_max_2_ins
BEFORE INSERT ON Joga
FOR EACH ROW
BEGIN
    IF (SELECT COUNT(*) FROM Joga WHERE CodJogo = NEW.CodJogo) >= 2 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Um jogo pode ter no máximo 2 jogadores.';
    END IF;
END$$

CREATE TRIGGER trg_joga_min_2_del
BEFORE DELETE ON Joga
FOR EACH ROW
BEGIN
    IF (SELECT COUNT(*) FROM Joga WHERE CodJogo = OLD.CodJogo) <= 2 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Um jogo deve ter exatamente 2 jogadores.';
    END IF;
END$$

CREATE TRIGGER trg_joga_2_upd
BEFORE UPDATE ON Joga
FOR EACH ROW
BEGIN
    IF OLD.CodJogo <> NEW.CodJogo THEN
        IF (SELECT COUNT(*) FROM Joga WHERE CodJogo = NEW.CodJogo) >= 2 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'O jogo de destino já possui 2 jogadores.';
        END IF;
        IF (SELECT COUNT(*) FROM Joga WHERE CodJogo = OLD.CodJogo) <= 2 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'O jogo de origem não pode ficar com menos de 2 jogadores.';
        END IF;
    END IF;
END$$


-- 2. Árbitro não pode arbitrar jogos de jogadores do mesmo país
CREATE TRIGGER trg_arb_pais_joga_ins
BEFORE INSERT ON Joga
FOR EACH ROW
BEGIN
    DECLARE pais_jog INT;
    DECLARE pais_arb INT;

    SELECT CodPais INTO pais_jog FROM Participante WHERE NumAssoc = NEW.NumJogador;
    SELECT p.CodPais INTO pais_arb
    FROM Jogo j
    JOIN Participante p ON j.NumArb = p.NumAssoc
    WHERE j.CodJogo = NEW.CodJogo;

    IF pais_jog = pais_arb THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Árbitro não pode arbitrar jogador do mesmo país.';
    END IF;
END$$

CREATE TRIGGER trg_arb_pais_joga_upd
BEFORE UPDATE ON Joga
FOR EACH ROW
BEGIN
    DECLARE pais_jog INT;
    DECLARE pais_arb INT;

    SELECT CodPais INTO pais_jog FROM Participante WHERE NumAssoc = NEW.NumJogador;
    SELECT p.CodPais INTO pais_arb
    FROM Jogo j
    JOIN Participante p ON j.NumArb = p.NumAssoc
    WHERE j.CodJogo = NEW.CodJogo;

    IF pais_jog = pais_arb THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Árbitro não pode arbitrar jogador do mesmo país.';
    END IF;
END$$

CREATE TRIGGER trg_arb_pais_jogo_upd
BEFORE UPDATE ON Jogo
FOR EACH ROW
BEGIN
    IF NEW.NumArb <> OLD.NumArb THEN
        IF EXISTS (
            SELECT 1
            FROM Joga jg
            JOIN Participante pj ON jg.NumJogador = pj.NumAssoc
            JOIN Participante pa ON pa.NumAssoc = NEW.NumArb
            WHERE jg.CodJogo = NEW.CodJogo AND pj.CodPais = pa.CodPais
        ) THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Árbitro não pode arbitrar jogador do mesmo país.';
        END IF;
    END IF;
END$$


-- 3. Todo participante deve participar de pelo menos um jogo
-- (No INSERT em Participante não é possível validar via trigger devido à FK; as triggers impedem que fique sem jogos após remoção/alteração)
CREATE TRIGGER trg_part_min_jogo_joga_del
BEFORE DELETE ON Joga
FOR EACH ROW
BEGIN
    IF NOT EXISTS (SELECT * FROM Joga WHERE NumJogador = OLD.NumJogador AND CodJogo <> OLD.CodJogo)
       AND NOT EXISTS (SELECT * FROM Jogo WHERE NumArb = OLD.NumJogador) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Todo participante deve participar de pelo menos um jogo.';
    END IF;
END$$

CREATE TRIGGER trg_part_min_jogo_del
BEFORE DELETE ON Jogo
FOR EACH ROW
BEGIN
    IF OLD.NumArb IS NOT NULL
       AND NOT EXISTS (SELECT * FROM Jogo WHERE NumArb = OLD.NumArb AND CodJogo <> OLD.CodJogo)
       AND NOT EXISTS (SELECT * FROM Joga WHERE NumJogador = OLD.NumArb) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Todo participante deve participar de pelo menos um jogo.';
    END IF;
END$$

CREATE TRIGGER trg_part_min_jogo_upd
BEFORE UPDATE ON Jogo
FOR EACH ROW
BEGIN
    IF OLD.NumArb IS NOT NULL AND OLD.NumArb <> NEW.NumArb
       AND NOT EXISTS (SELECT * FROM Jogo WHERE NumArb = OLD.NumArb AND CodJogo <> OLD.CodJogo)
       AND NOT EXISTS (SELECT * FROM Joga WHERE NumJogador = OLD.NumArb) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Todo participante deve participar de pelo menos um jogo.';
    END IF;
END$$


-- 4. Entradas vendidas não podem extrapolar a capacidade do salão
CREATE TRIGGER trg_jogo_cap_ins
BEFORE INSERT ON Jogo
FOR EACH ROW
BEGIN
    DECLARE cap INT;
    SELECT capacidade INTO cap FROM Salao WHERE IdSal = NEW.IdSal;
    IF NEW.EntrVend > cap THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Entradas vendidas excedem a capacidade do salão.';
    END IF;
END$$

CREATE TRIGGER trg_jogo_cap_upd
BEFORE UPDATE ON Jogo
FOR EACH ROW
BEGIN
    DECLARE cap INT;
    SELECT capacidade INTO cap FROM Salao WHERE IdSal = NEW.IdSal;
    IF NEW.EntrVend > cap THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Entradas vendidas excedem a capacidade do salão.';
    END IF;
END$$

CREATE TRIGGER trg_salao_cap_upd
BEFORE UPDATE ON Salao
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT 1 FROM Jogo WHERE IdSal = NEW.IdSal AND EntrVend > NEW.capacidade) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Capacidade menor que o número de entradas já vendidas.';
    END IF;
END$$


-- 5. Todo jogo deve ter pelo menos um movimento
-- (No INSERT em Jogo não é possível validar via trigger devido à FK; as triggers impedem remover o último movimento)
CREATE TRIGGER trg_mov_min_1_del
BEFORE DELETE ON Movimento
FOR EACH ROW
BEGIN
    IF (SELECT COUNT(*) FROM Movimento WHERE CodJogo = OLD.CodJogo) <= 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Todo jogo deve ter pelo menos um movimento.';
    END IF;
END$$

CREATE TRIGGER trg_mov_min_1_upd
BEFORE UPDATE ON Movimento
FOR EACH ROW
BEGIN
    IF OLD.CodJogo <> NEW.CodJogo
       AND (SELECT COUNT(*) FROM Movimento WHERE CodJogo = OLD.CodJogo) <= 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Todo jogo deve ter pelo menos um movimento.';
    END IF;
END$$


-- 6. Um jogador não pode jogar contra si mesmo
-- Não requer trigger: já é garantido pela PRIMARY KEY (CodJogo, NumJogador) na tabela Joga.


-- 7. Em uma sala seja feito apenas um jogo por dia
-- Garantido com UNIQUE (IdSal, DiaJorn, MesJorn, AnoJorn) na tabela Jogo

DELIMITER ;