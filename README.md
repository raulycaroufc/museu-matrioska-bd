# Museu Matrioska — Banco de Dados

Projeto da disciplina **Fundamentos de Bancos de Dados 2026.1** (UFC Quixadá · Prof.ª Lívia Almada) · Turma T04
**Equipe:** Adriel Roque e Raul Ycaro

O Museu Matrioska é um acervo digital da memória de Quixadá. Ele reúne a visita virtual 360° do Museu Jacinto de Souza, as obras do acervo, os locais de memória da cidade e relatos da comunidade.

O modelo segue a navegação **Local → Obra → Relato**: cada obra está em um local, e cada relato é sobre uma obra.

> **Primeira vez?** Veja o [PASSO-A-PASSO.md](PASSO-A-PASSO.md).

## Estrutura

```
sql/
  01_criacao.sql            tabelas, chaves, restrições, triggers e view
  02_povoamento.sql         dados de exemplo
  03_testes_restricoes.sql  tenta violar cada regra (para a demonstração)
docs/
  er.png / er.dot           modelo ER
  relacional.png / .dot     esquema relacional (gerado por gerar_relacional.py)
  decisoes-modelagem.md     decisões de modelagem, restrições e ajustes da Etapa 1
python/
  menu.ipynb                menu principal (abre as 4 interfaces)
  CRUD-local-adriel.ipynb   interface individual — Adriel (tabela local)
  CRUD-relato-adriel.ipynb  interface individual — Adriel (tabela relato, com moderação)
  CRUD-obra-raul.ipynb      interface individual — Raul (tabela obra)
  CRUD-midia-raul.ipynb     interface individual — Raul (tabela midia)
  requirements.txt
  .env.example
```

## Divisão do trabalho

| Integrante | Interfaces | Requisitos |
|---|---|---|
| Adriel Roque | `CRUD-local-adriel` (locais, com as obras de cada local) e `CRUD-relato-adriel` (relatos e moderação) | RF01, RF09, RF10 |
| Raul Ycaro | `CRUD-obra-raul` (obras, com os relatos de cada obra) e `CRUD-midia-raul` (mídias) | RF06, RF08 |

## 1. Criar o banco

**Opção A: PostgreSQL instalado na máquina**

```bash
createdb -U postgres matrioska
psql -U postgres -d matrioska -f sql/01_criacao.sql
psql -U postgres -d matrioska -f sql/02_povoamento.sql
```

Os scripts funcionam a partir de uma instalação limpa e podem ser reexecutados, porque o `01` apaga e recria tudo.

**Opção B: Docker**

```bash
cp python/.env.example .env     # ajuste a senha
docker compose up -d            # cria e povoa o banco automaticamente
```

## 2. Rodar as interfaces

```bash
cd python
python -m venv venv
source venv/bin/activate        # Windows (PowerShell): .\venv\Scripts\Activate.ps1
pip install -r requirements.txt
cp .env.example .env            # coloque a senha do seu PostgreSQL
panel serve menu.ipynb CRUD-local-adriel.ipynb CRUD-relato-adriel.ipynb CRUD-obra-raul.ipynb CRUD-midia-raul.ipynb --index menu --show
```

O navegador abre o **menu** em `http://localhost:5006/`, com um card para cada tabela e o número de registros. Cada card abre a interface correspondente, e o link **← Voltar ao menu** volta para o início.

Todas as interfaces têm o mesmo layout: o formulário fica à esquerda e a tabela à direita. Para editar ou excluir, clique numa linha da tabela. O ID é preenchido automaticamente. Em **Locais**, aparecem embaixo as obras do local selecionado. Em **Obras**, aparecem os relatos da obra.

## Tecnologias

PostgreSQL 16 · Python · psycopg2 (escritas, com transação e rollback) · SQLAlchemy (consultas) · Panel (interface)
