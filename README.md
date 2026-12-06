# Museu Matrioska — Banco de Dados

Projeto da disciplina **Fundamentos de Bancos de Dados 2026.1** (UFC Quixadá · Prof.ª Lívia Almada) · Turma T04
**Equipe:** Adriel Roque e Raul Ycaro

O Museu Matrioska é um acervo digital da memória de Quixadá. Ele reúne a visita virtual 360° do Museu Jacinto de Souza, as obras do acervo, os locais de memória da cidade e relatos da comunidade.

> **Primeira vez?** Veja o [PASSO-A-PASSO.md](PASSO-A-PASSO.md).

## Estrutura

```
sql/
  01_criacao.sql            tabelas, chaves, restrições, triggers e view
  02_povoamento.sql         dados de exemplo
  03_testes_restricoes.sql  tenta violar cada regra (para a demonstração)
docs/
  er.png / er.dot           modelo ER
  relacional.png / .dot     esquema relacional
  decisoes-modelagem.md     decisões de modelagem e restrições
python/
  CRUD-local-adriel.ipynb   interface individual — Adriel (tabela local)
  CRUD-obra-raul.ipynb      interface individual — Raul (tabela obra)
  CRUD-midia-raul.ipynb     interface individual — Raul (tabela midia)
  CRUD-relato-raul.ipynb    interface individual — Raul (tabela relato)
  requirements.txt
  .env.example
```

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
source venv/bin/activate        # Windows: venv\Scripts\activate
pip install -r requirements.txt
cp .env.example .env            # coloque a senha do seu PostgreSQL
panel serve CRUD-local-adriel.ipynb --autoreload --show
```

O navegador abre a interface com listagem, inserção, edição e exclusão. Para editar ou excluir, clique numa linha da tabela.

## Tecnologias

PostgreSQL 16 · Python · psycopg2 (escritas, com transação e rollback) · SQLAlchemy (consultas) · Panel (interface)
