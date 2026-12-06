-- Trabalho Semestral 2026 - Campeonato de Xadrez - Parte 3
-- Amanda Maria Ferreira da Silva (15437864)
-- Ana Marina Cosendey Garcia (15648608)
-- Isabella De Sousa Santana (16941052)
-- Lucas Correa Meira (15685588)
-- Restricoes 1 a 7
--
-- Obs: as restricoes 1, 3 e 5 usam constraint triggers adiadas
-- (deferrable initially deferred), que so sao verificadas no commit.
-- Por isso os inserts de um jogo, seus jogadores e movimentos devem
-- estar na mesma transacao.


-- R1 - Todo jogo deve ter exatamente dois jogadores
-- Maximo de 2: cor so pode ser Branca ou Preta e (CodJogo, cor) e unico.
-- Minimo de 2: trigger adiada em Jogo e em jogador_joga.

alter table jogador_joga add constraint UQ_JOGADOR_JOGA_COR
    unique (CodJogo, cor);

create or replace function fn_r1_dois_jogadores() returns trigger as $$
declare
    v_jogo  numeric;
    v_qtd   integer;
begin
    if TG_TABLE_NAME = 'jogo' then
        v_jogo := NEW.CodJogo;
    else
        v_jogo := OLD.CodJogo;
    end if;

    -- jogo apagado (delete em cascata), nao precisa verificar
    if not exists (select 1 from Jogo where CodJogo = v_jogo) then
        return null;
    end if;

    select count(*) into v_qtd from jogador_joga where CodJogo = v_jogo;
    if v_qtd <> 2 then
        raise exception 'R1: o jogo % deve ter exatamente 2 jogadores (tem %).',
                        v_jogo, v_qtd;
    end if;
    return null;
end;
$$ language plpgsql;

create constraint trigger tg_r1_jogo
    after insert or update on Jogo
    deferrable initially deferred
    for each row execute function fn_r1_dois_jogadores();

create constraint trigger tg_r1_jogador_joga
    after delete or update on jogador_joga
    deferrable initially deferred
    for each row execute function fn_r1_dois_jogadores();


-- R2 - Um arbitro nao pode arbitrar jogos de jogadores do mesmo pais
-- Verificado ao incluir jogador no jogo, ao trocar o arbitro do jogo
-- e ao trocar o pais de um participante.

create or replace function fn_r2_jogador_joga() returns trigger as $$
begin
    if exists (
        select 1
          from Jogo j
          join Participante pa on pa.numAssoc = j.arbitro
          join Participante pj on pj.numAssoc = NEW.numAssoc
         where j.CodJogo = NEW.CodJogo
           and pa.numPais = pj.numPais
    ) then
        raise exception 'R2: o jogador % e do mesmo pais do arbitro do jogo %.',
                        NEW.numAssoc, NEW.CodJogo;
    end if;
    return NEW;
end;
$$ language plpgsql;

create trigger tg_r2_jogador_joga
    before insert or update on jogador_joga
    for each row execute function fn_r2_jogador_joga();

create or replace function fn_r2_jogo() returns trigger as $$
begin
    if exists (
        select 1
          from jogador_joga jj
          join Participante pj on pj.numAssoc = jj.numAssoc
          join Participante pa on pa.numAssoc = NEW.arbitro
         where jj.CodJogo = NEW.CodJogo
           and pj.numPais = pa.numPais
    ) then
        raise exception 'R2: o arbitro % e do mesmo pais de um jogador do jogo %.',
                        NEW.arbitro, NEW.CodJogo;
    end if;
    return NEW;
end;
$$ language plpgsql;

create trigger tg_r2_jogo
    before insert or update of arbitro on Jogo
    for each row execute function fn_r2_jogo();

create or replace function fn_r2_participante() returns trigger as $$
begin
    if exists (
        select 1
          from Jogo j
          join jogador_joga jj on jj.CodJogo = j.CodJogo
          join Participante pa on pa.numAssoc = j.arbitro
          join Participante pj on pj.numAssoc = jj.numAssoc
         where (j.arbitro = NEW.numAssoc or jj.numAssoc = NEW.numAssoc)
           and (case when j.arbitro = NEW.numAssoc then NEW.numPais else pa.numPais end)
             = (case when jj.numAssoc = NEW.numAssoc then NEW.numPais else pj.numPais end)
    ) then
        raise exception 'R2: mudar o pais do participante % deixaria arbitro e jogador do mesmo pais em um jogo.',
                        NEW.numAssoc;
    end if;
    return NEW;
end;
$$ language plpgsql;

create trigger tg_r2_participante
    before update of numPais on Participante
    for each row execute function fn_r2_participante();


-- R3 - Todo participante (arbitro ou jogador) participa de pelo menos um jogo
-- Jogador precisa estar em jogador_joga e arbitro precisa estar em Jogo.arbitro.
-- Trigger adiada ao cadastrar e ao desfazer o vinculo com o jogo.

create or replace function fn_r3_verifica(p_num numeric) returns void as $$
begin
    if exists (select 1 from Jogador where numAssoc = p_num)
       and not exists (select 1 from jogador_joga where numAssoc = p_num) then
        raise exception 'R3: o jogador % nao participa de nenhum jogo.', p_num;
    end if;

    if exists (select 1 from Arbitro where numAssoc = p_num)
       and not exists (select 1 from Jogo where arbitro = p_num) then
        raise exception 'R3: o arbitro % nao arbitra nenhum jogo.', p_num;
    end if;
end;
$$ language plpgsql;

create or replace function fn_r3_novo() returns trigger as $$
begin
    perform fn_r3_verifica(NEW.numAssoc);
    return null;
end;
$$ language plpgsql;

create constraint trigger tg_r3_jogador
    after insert on Jogador
    deferrable initially deferred
    for each row execute function fn_r3_novo();

create constraint trigger tg_r3_arbitro
    after insert on Arbitro
    deferrable initially deferred
    for each row execute function fn_r3_novo();

create or replace function fn_r3_jogador_joga() returns trigger as $$
begin
    perform fn_r3_verifica(OLD.numAssoc);
    return null;
end;
$$ language plpgsql;

create constraint trigger tg_r3_jogador_joga
    after delete or update on jogador_joga
    deferrable initially deferred
    for each row execute function fn_r3_jogador_joga();

create or replace function fn_r3_jogo() returns trigger as $$
begin
    perform fn_r3_verifica(OLD.arbitro);
    return null;
end;
$$ language plpgsql;

create constraint trigger tg_r3_jogo
    after delete or update of arbitro on Jogo
    deferrable initially deferred
    for each row execute function fn_r3_jogo();


-- R4 - Entradas vendidas nao podem passar da capacidade do salao

create or replace function fn_r4_jogo() returns trigger as $$
declare
    v_cap numeric;
begin
    select capacidade into v_cap from Salao where idSalao = NEW.idSalao;
    if NEW.entradasVendidas > v_cap then
        raise exception 'R4: jogo % vendeu % entradas, mas o salao % comporta apenas %.',
                        NEW.CodJogo, NEW.entradasVendidas, NEW.idSalao, v_cap;
    end if;
    return NEW;
end;
$$ language plpgsql;

create trigger tg_r4_jogo
    before insert or update of entradasVendidas, idSalao on Jogo
    for each row execute function fn_r4_jogo();

-- tambem nao deixa diminuir a capacidade de um salao abaixo das entradas ja vendidas
create or replace function fn_r4_salao() returns trigger as $$
begin
    if exists (select 1 from Jogo
                where idSalao = NEW.idSalao
                  and entradasVendidas > NEW.capacidade) then
        raise exception 'R4: a nova capacidade (%) do salao % e menor que as entradas ja vendidas para um jogo.',
                        NEW.capacidade, NEW.idSalao;
    end if;
    return NEW;
end;
$$ language plpgsql;

create trigger tg_r4_salao
    before update of capacidade on Salao
    for each row execute function fn_r4_salao();

-- Alternativa com rule (como no material "Exemplos de Regras").
-- Nao foi usada porque a rule descarta a operacao sem mostrar erro.
--
-- create rule rl_r4_entradas_ins as on insert to Jogo
--   where NEW.entradasVendidas >
--         (select capacidade from Salao where idSalao = NEW.idSalao)
--   do instead nothing;
--
-- create rule rl_r4_entradas_upd as on update to Jogo
--   where NEW.entradasVendidas >
--         (select capacidade from Salao where idSalao = NEW.idSalao)
--   do instead nothing;


-- R5 - Todo jogo deve ter pelo menos um movimento
-- Trigger adiada ao criar o jogo e ao apagar movimentos.

create or replace function fn_r5_movimento() returns trigger as $$
declare
    v_jogo numeric;
begin
    if TG_TABLE_NAME = 'jogo' then
        v_jogo := NEW.CodJogo;
    else
        v_jogo := OLD.codJogo;
    end if;

    if exists (select 1 from Jogo where CodJogo = v_jogo)
       and not exists (select 1 from movimento_jogo where codJogo = v_jogo) then
        raise exception 'R5: o jogo % deve ter pelo menos um movimento.', v_jogo;
    end if;
    return null;
end;
$$ language plpgsql;

create constraint trigger tg_r5_jogo
    after insert on Jogo
    deferrable initially deferred
    for each row execute function fn_r5_movimento();

create constraint trigger tg_r5_movimento
    after delete or update of codJogo on movimento_jogo
    deferrable initially deferred
    for each row execute function fn_r5_movimento();


-- R6 - Um jogador nao pode jogar contra si mesmo
-- Ja garantido pela PK (CodJogo, numAssoc) de jogador_joga: o mesmo
-- jogador nao aparece duas vezes no mesmo jogo. Junto com a R1, os dois
-- jogadores do jogo sao sempre diferentes.


-- R7 - Em um salao so pode haver um jogo por dia

alter table Jogo add constraint UQ_JOGO_SALAO_DIA
    unique (idSalao, ano, mes, dia);


-- Restricoes do minimundo usadas pela R3
-- (a) nenhum arbitro pode participar como jogador (disjuncao)
-- (b) todo participante e jogador ou arbitro (especializacao total)

create or replace function fn_disjuncao() returns trigger as $$
begin
    if TG_TABLE_NAME = 'jogador'
       and exists (select 1 from Arbitro where numAssoc = NEW.numAssoc) then
        raise exception 'Disjuncao: o participante % ja e arbitro e nao pode ser jogador.', NEW.numAssoc;
    elsif TG_TABLE_NAME = 'arbitro'
       and exists (select 1 from Jogador where numAssoc = NEW.numAssoc) then
        raise exception 'Disjuncao: o participante % ja e jogador e nao pode ser arbitro.', NEW.numAssoc;
    end if;
    return NEW;
end;
$$ language plpgsql;

create trigger tg_disjuncao_jogador
    before insert or update on Jogador
    for each row execute function fn_disjuncao();

create trigger tg_disjuncao_arbitro
    before insert or update on Arbitro
    for each row execute function fn_disjuncao();

create or replace function fn_especializacao_total() returns trigger as $$
begin
    if exists (select 1 from Participante where numAssoc = NEW.numAssoc)
       and not exists (select 1 from Jogador where numAssoc = NEW.numAssoc)
       and not exists (select 1 from Arbitro where numAssoc = NEW.numAssoc) then
        raise exception 'Especializacao total: o participante % precisa ser jogador ou arbitro.', NEW.numAssoc;
    end if;
    return null;
end;
$$ language plpgsql;

create constraint trigger tg_especializacao_total
    after insert on Participante
    deferrable initially deferred
    for each row execute function fn_especializacao_total();
