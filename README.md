# Trabalho Semestral 2026 - Campeonato de Xadrez - Parte 3

Amanda Maria Ferreira da Silva (15437864)
Ana Marina Cosendey Garcia (15648608)
Isabella De Sousa Santana (16941052)
Lucas Correa Meira (15695588)

Video de apresentacao: https://drive.google.com/drive/folders/164axIAYV01joFSaH1MS1hW5z1UXssgtv?usp=sharing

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

### 1. Criar e povoar o banco

No Windows, abrir o SQL Shell (psql) pelo menu Iniciar, dar Enter nas
perguntas e digitar a senha do usuario postgres. Depois rodar, trocando o
caminho pelo da pasta onde estao os arquivos (com barra normal):

    create database xadrez;
    \c xadrez
    \i 'C:/caminho/da/pasta/01_schema.sql'
    \i 'C:/caminho/da/pasta/02_restricoes.sql'
    \i 'C:/caminho/da/pasta/03_dados.sql'
    \i 'C:/caminho/da/pasta/04_consultas.sql'

Obs: no Windows o psql e o createdb nao ficam no PATH, por isso o caminho
mais facil e pelo SQL Shell.

No Linux ou Mac:

    createdb -U postgres xadrez
    psql -U postgres -d xadrez -f 01_schema.sql -f 02_restricoes.sql -f 03_dados.sql -f 04_consultas.sql

### 2. Rodar o programa

Precisa do Python 3:

    pip install psycopg2-binary
    python menu.py

O programa usa o usuario postgres e a senha postgres. Se a senha for outra,
definir antes de rodar:

- cmd do Windows: set PGPASSWORD=suasenha
- PowerShell: $env:PGPASSWORD="suasenha"
- Git Bash, Linux ou Mac: export PGPASSWORD=suasenha

A opcao 7 do menu recria e povoa o banco usando os scripts, mas o banco
xadrez precisa existir antes (mesmo vazio).
