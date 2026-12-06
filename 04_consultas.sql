-- Trabalho Semestral 2026 - Campeonato de Xadrez - Parte 3
-- Amanda Maria Ferreira da Silva (15437864)
-- Ana Marina Cosendey Garcia (15648608)
-- Isabella De Sousa Santana (16941052)
-- Lucas Correa Meira (15685588)
-- Consultas 1 a 5
-- Onde tem parametro X foi deixado um valor de exemplo; no menu.py o
-- valor e digitado pelo usuario.


-- C1 - Qual foi o hotel onde mais jogos foram realizados e quantos foram?
-- (se houver empate aparecem todos)
with jogos_por_hotel as (
    select s.nomeHotel, count(*) as qtd_jogos
      from Jogo j
      join Salao s on s.idSalao = j.idSalao
     group by s.nomeHotel
)
select nomeHotel, qtd_jogos
  from jogos_por_hotel
 where qtd_jogos = (select max(qtd_jogos) from jogos_por_hotel);


-- C2 - Quais arbitros (nome e pais) arbitraram jogos para jogadores do pais X?
select distinct pa.nomeAssoc as arbitro,
                ppa.nomePais as pais_arbitro
  from Jogo j
  join Participante pa  on pa.numAssoc  = j.arbitro
  join Pais         ppa on ppa.numPais  = pa.numPais
 where exists (
        select 1
          from jogador_joga jj
          join Participante pj  on pj.numAssoc = jj.numAssoc
          join Pais         ppj on ppj.numPais = pj.numPais
         where jj.CodJogo = j.CodJogo
           and ppj.nomePais = 'Brasil'          -- parametro X
       )
 order by pa.nomeAssoc;


-- C3 - Quais jogadores jogaram somente em jogos localizados em hoteis onde
-- estavam acomodados?
-- Consideramos que o jogador tem que estar hospedado no hotel na data do jogo.
-- Divisao feita com not exists / not exists.
select p.numAssoc, p.nomeAssoc
  from Jogador jo
  join Participante p on p.numAssoc = jo.numAssoc
 where exists (select 1 from jogador_joga x where x.numAssoc = jo.numAssoc)
   and not exists (
        select 1
          from jogador_joga jj
          join Jogo  j on j.CodJogo = jj.CodJogo
          join Salao s on s.idSalao = j.idSalao
         where jj.numAssoc = jo.numAssoc
           and not exists (
                select 1
                  from Hotel_participante h
                 where h.numAssoc  = jj.numAssoc
                   and h.nomeHotel = s.nomeHotel
                   and make_date(j.ano::int, j.mes::int, j.dia::int)
                       between h.dataEntrada
                           and coalesce(h.dataSaida, 'infinity'::date)
               )
       )
 order by p.nomeAssoc;


-- C4 - Participantes que foram jogadores e arbitros, analisando todos os campeonatos
select p.nomeAssoc
  from Participante_campeonato pc
  join Participante p on p.numAssoc = pc.numAssoc
 group by p.numAssoc, p.nomeAssoc
having count(distinct pc.tipoParticipacao) = 2
 order by p.nomeAssoc;

-- Tambem daria com intersect:
-- select numAssoc from Participante_campeonato where tipoParticipacao = 'Jogador'
-- intersect
-- select numAssoc from Participante_campeonato where tipoParticipacao = 'Arbitro';


-- C5 - Programacao dos jogos por hotel, ordenada por data e nome do salao,
-- com nome, pais e cor dos jogadores e nome e pais do arbitro.
-- Parametro X opcional: nome do hotel
select s.nomeHotel                                     as hotel,
       make_date(j.ano::int, j.mes::int, j.dia::int)   as data,
       s.nomeSalao                                     as salao,
       j.CodJogo                                       as jogo,
       pb.nomeAssoc  as jogador_brancas,  cb.nomePais as pais_brancas,
       pp.nomeAssoc  as jogador_pretas,   cp.nomePais as pais_pretas,
       pa.nomeAssoc  as arbitro,          ca.nomePais as pais_arbitro
  from Jogo j
  join Salao s         on s.idSalao   = j.idSalao
  join jogador_joga jb on jb.CodJogo  = j.CodJogo and jb.cor = 'Branca'
  join Participante pb on pb.numAssoc = jb.numAssoc
  join Pais cb         on cb.numPais  = pb.numPais
  join jogador_joga jp on jp.CodJogo  = j.CodJogo and jp.cor = 'Preta'
  join Participante pp on pp.numAssoc = jp.numAssoc
  join Pais cp         on cp.numPais  = pp.numPais
  join Participante pa on pa.numAssoc = j.arbitro
  join Pais ca         on ca.numPais  = pa.numPais
 -- where s.nomeHotel = 'Hotel Jardins'   -- parametro X (opcional)
 order by s.nomeHotel, data, s.nomeSalao;
