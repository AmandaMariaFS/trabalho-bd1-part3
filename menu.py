#!/usr/bin/env python3
# Trabalho Semestral 2026 - Campeonato de Xadrez - Parte 3
# Amanda Maria Ferreira da Silva (15437864)
# Ana Marina Cosendey Garcia (15648608)
# Isabella De Sousa Santana (16941052)
# Lucas Correa Meira (15685588)
#
# Menu para rodar as consultas e testar as restricoes.
# Precisa do psycopg2:  pip install psycopg2-binary
# Os dados de conexao podem ser mudados em DB_CONFIG ou pelas variaveis
# PGHOST, PGPORT, PGDATABASE, PGUSER e PGPASSWORD.
import os
import sys
from pathlib import Path

try:
    import psycopg2
except ImportError:
    sys.exit("Instale o driver primeiro:  pip install psycopg2-binary")

DB_CONFIG = {
    "host": os.getenv("PGHOST", "localhost"),
    "port": int(os.getenv("PGPORT", "5432")),
    "dbname": os.getenv("PGDATABASE", "xadrez"),
    "user": os.getenv("PGUSER", "postgres"),
    "password": os.getenv("PGPASSWORD", "postgres"),
}

PASTA = Path(__file__).resolve().parent
SCRIPTS = ["01_schema.sql", "02_restricoes.sql", "03_dados.sql"]

# Consultas (as mesmas do 04_consultas.sql)
C1 = """
with jogos_por_hotel as (
    select s.nomeHotel, count(*) as qtd_jogos
      from Jogo j
      join Salao s on s.idSalao = j.idSalao
     group by s.nomeHotel
)
select nomeHotel as hotel, qtd_jogos
  from jogos_por_hotel
 where qtd_jogos = (select max(qtd_jogos) from jogos_por_hotel);
"""

C2 = """
select distinct pa.nomeAssoc as arbitro,
                ppa.nomePais as pais_arbitro
  from Jogo j
  join Participante pa  on pa.numAssoc = j.arbitro
  join Pais         ppa on ppa.numPais = pa.numPais
 where exists (
        select 1
          from jogador_joga jj
          join Participante pj  on pj.numAssoc = jj.numAssoc
          join Pais         ppj on ppj.numPais = pj.numPais
         where jj.CodJogo = j.CodJogo
           and ppj.nomePais = %s
       )
 order by pa.nomeAssoc;
"""

C3 = """
select p.numAssoc as num, p.nomeAssoc as jogador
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
"""

C4 = """
select p.nomeAssoc as participante
  from Participante_campeonato pc
  join Participante p on p.numAssoc = pc.numAssoc
 group by p.numAssoc, p.nomeAssoc
having count(distinct pc.tipoParticipacao) = 2
 order by p.nomeAssoc;
"""

C5 = """
select s.nomeHotel                                     as hotel,
       make_date(j.ano::int, j.mes::int, j.dia::int)   as data,
       s.nomeSalao                                     as salao,
       j.CodJogo                                       as jogo,
       pb.nomeAssoc || ' (' || cb.nomePais || ')'      as brancas,
       pp.nomeAssoc || ' (' || cp.nomePais || ')'      as pretas,
       pa.nomeAssoc || ' (' || ca.nomePais || ')'      as arbitro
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
 where (%s::varchar is null or s.nomeHotel = %s::varchar)
 order by s.nomeHotel, data, s.nomeSalao;
"""

# Testes das restricoes
# Cada teste tenta violar uma restricao. O "set constraints all immediate"
# faz as triggers adiadas rodarem na hora, e no final sempre tem rollback
# para nao alterar os dados.
NOVO_JOGO = ("insert into Jogo values (10, 2026, 12, 5, 50, 1, 201)",)  # salao 1, arbitro 201 (Brasil)
UM_MOV = ("insert into movimento_jogo values (10, 1, 'e4', 'teste')",)

TESTES = [
    ("R1a - terceiro jogador no jogo 1",
     ["insert into jogador_joga values (1, 105, 'Preta')"]),
    ("R1b - jogo novo com um so jogador",
     [*NOVO_JOGO, *UM_MOV, "insert into jogador_joga values (10, 103, 'Branca')"]),
    ("R2 - jogo 1 (tem Joao Silva, BR): trocar o arbitro por Ana Souza (BR)",
     ["update Jogo set arbitro = 201 where CodJogo = 1"]),
    ("R2 - colocar jogador brasileiro em jogo apitado por Ana Souza (BR)",
     [*NOVO_JOGO, *UM_MOV,
      "insert into jogador_joga values (10, 103, 'Branca')",
      "insert into jogador_joga values (10, 101, 'Preta')"]),
    ("R3 - jogador novo sem nenhum jogo",
     ["insert into Participante values (111, 'Teste Jogador', null, null, null, null, 3)",
      "insert into Jogador values (111, 5)"]),
    ("R3 - arbitro novo sem nenhum jogo",
     ["insert into Participante values (205, 'Teste Arbitro', null, null, null, null, 9)",
      "insert into Arbitro values (205)"]),
    ("R4 - vender 500 entradas no jogo 1 (salao com 200 lugares)",
     ["update Jogo set entradasVendidas = 500 where CodJogo = 1"]),
    ("R4 - reduzir a capacidade do salao 1 para 100",
     ["update Salao set capacidade = 100 where idSalao = 1"]),
    ("R5 - jogo novo sem movimentos",
     [*NOVO_JOGO,
      "insert into jogador_joga values (10, 103, 'Branca')",
      "insert into jogador_joga values (10, 106, 'Preta')"]),
    ("R5 - apagar o unico movimento do jogo 4",
     ["delete from movimento_jogo where codJogo = 4"]),
    ("R6 - jogador 103 jogando contra si mesmo",
     [*NOVO_JOGO, *UM_MOV,
      "insert into jogador_joga values (10, 103, 'Branca')",
      "insert into jogador_joga values (10, 103, 'Preta')"]),
    ("R7 - segundo jogo no salao 1 em 01/12/2026",
     ["insert into Jogo values (10, 2026, 12, 1, 50, 1, 202)"]),
    ("Disjuncao - arbitro 201 cadastrado tambem como jogador",
     ["insert into Jogador values (201, 5)"]),
    ("Controle - jogo novo VALIDO (deve ser aceito)",
     [*NOVO_JOGO, *UM_MOV,
      "insert into jogador_joga values (10, 103, 'Branca')",
      "insert into jogador_joga values (10, 106, 'Preta')"]),
]


def conectar():
    # No Windows, quando a conexao falha, a mensagem do servidor pode vir com
    # acento e o psycopg2 da UnicodeDecodeError. Nos dois casos o problema e a
    # conexao (banco nao criado ou senha errada).
    try:
        return psycopg2.connect(**DB_CONFIG)
    except (psycopg2.OperationalError, UnicodeDecodeError) as e:
        sys.exit(
            f"Nao foi possivel conectar ao banco '{DB_CONFIG['dbname']}' "
            f"com o usuario '{DB_CONFIG['user']}'.\n"
            "Confira se:\n"
            "  - o PostgreSQL esta instalado e rodando\n"
            "  - o banco xadrez foi criado (create database xadrez;)\n"
            "  - a senha esta certa (PGPASSWORD ou DB_CONFIG no menu.py)\n"
            f"Detalhe: {e!r}"
        )


def imprimir(cur):
    linhas = cur.fetchall()
    cols = [d[0] for d in cur.description]
    dados = [[("" if v is None else str(v)) for v in l] for l in linhas]
    larg = [max(len(c), *(len(l[i]) for l in dados)) if dados else len(c)
            for i, c in enumerate(cols)]
    sep = "-+-".join("-" * w for w in larg)
    print("\n" + " | ".join(c.ljust(w) for c, w in zip(cols, larg)))
    print(sep)
    for l in dados:
        print(" | ".join(v.ljust(w) for v, w in zip(l, larg)))
    print(f"({len(dados)} linha{'s' if len(dados) != 1 else ''})\n")


def consultar(conn, sql, params=None):
    with conn.cursor() as cur:
        cur.execute(sql, params)
        imprimir(cur)
    conn.rollback()


def testar_restricoes(conn):
    print()
    for nome, comandos in TESTES:
        try:
            with conn.cursor() as cur:
                for c in comandos:
                    cur.execute(c)
                cur.execute("set constraints all immediate")
            resultado = "ACEITO"
        except psycopg2.Error as e:
            msg = (e.diag.message_primary or str(e)).strip()
            resultado = f"BLOQUEADO -> {msg}"
        finally:
            conn.rollback()
        print(f"[{nome}]\n    {resultado}\n")


def recriar_banco(conn):
    with conn.cursor() as cur:
        for arq in SCRIPTS:
            cur.execute((PASTA / arq).read_text(encoding="utf-8"))
            print(f"  executado: {arq}")
    conn.commit()
    print("Banco recriado e povoado.\n")


def ler(prompt, padrao=None):
    v = input(prompt).strip()
    return v if v else padrao


MENU = """
========== CAMPEONATO DE XADREZ ==========
 1. Hotel com mais jogos
 2. Arbitros que apitaram jogos de jogadores do pais X
 3. Jogadores que so jogaram em hoteis onde estavam hospedados
 4. Participantes que ja foram jogadores e arbitros
 5. Programacao dos jogos por hotel (filtro opcional: hotel X)
 6. Testar as restricoes (tentativas de violacao, com rollback)
 7. (Re)criar e povoar o banco
 0. Sair
==========================================
"""


def main():
    conn = conectar()
    while True:
        print(MENU)
        op = input("Opcao: ").strip()
        try:
            if op == "1":
                consultar(conn, C1)
            elif op == "2":
                x = ler("Pais X [Brasil]: ", "Brasil")
                consultar(conn, C2, (x,))
            elif op == "3":
                consultar(conn, C3)
            elif op == "4":
                consultar(conn, C4)
            elif op == "5":
                x = ler("Hotel X (Enter = todos): ")
                consultar(conn, C5, (x, x))
            elif op == "6":
                testar_restricoes(conn)
            elif op == "7":
                recriar_banco(conn)
            elif op == "0":
                break
            else:
                print("Opcao invalida.")
        except psycopg2.Error as e:
            conn.rollback()
            print(f"Erro no banco: {e}")
    conn.close()


if __name__ == "__main__":
    main()
