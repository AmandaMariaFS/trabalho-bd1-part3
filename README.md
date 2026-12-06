# Trabalho Semestral 2026 - Campeonato de Xadrez - Parte 3

Amanda Maria Ferreira da Silva (15437864)
Ana Marina Cosendey Garcia (15648608)
Isabella De Sousa Santana (16941052)
Lucas Correa Meira (15685588)

Video de apresentacao: (colocar o link aqui)

SGBD: PostgreSQL 16
Programa: Python 3 (biblioteca psycopg2)

## Arquivos

- 01_schema.sql: criacao das tabelas, PKs, FKs e checks (esquema da Parte 2, com nomeSalao em Salao)
- 02_restricoes.sql: restricoes 1 a 7
- 03_dados.sql: insercao dos dados de teste
- 04_consultas.sql: consultas 1 a 5
- menu.py: programa com menu para rodar as consultas e testar as restricoes
- Relatorio_Parte3.pdf: relatorio com as consultas, as restricoes e os testes

## Como executar

    createdb xadrez
    psql -d xadrez -f 01_schema.sql -f 02_restricoes.sql -f 03_dados.sql
    pip install psycopg2-binary
    python menu.py

Tambem da para criar e povoar o banco pela opcao 7 do menu. Se o usuario ou
a senha do PostgreSQL forem diferentes de postgres/postgres, mudar em
DB_CONFIG no menu.py ou usar as variaveis PGUSER e PGPASSWORD.
