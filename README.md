# Museu Matrioska — Banco de Dados

Projeto da disciplina **Fundamentos de Bancos de Dados 2026.1** (UFC Quixadá · Prof.ª Lívia Almada) · Turma T04  
**Equipe:** Adriel Roque e Raul Ycaro

O Museu Matrioska é um acervo digital da memória de Quixadá. Ele reúne a visita virtual 360° do Museu Jacinto de Souza, as obras do acervo, os locais de memória da cidade, mídias e relatos da comunidade.

> **Primeira vez?** Veja o [PASSO-A-PASSO.md](PASSO-A-PASSO.md).

## Estrutura

```text
sql/
  01_criacao.sql                                tabelas, chaves, restrições, triggers e view
  02_povoamento.sql                             dados de exemplo
  03_testes_restricoes.sql                      testa violações de cada regra de integridade
docs/
  Modelo_Conceitual_ER_Matrioska_Corrigido.png  modelo ER (notação de Chen)
  relacional.png                                esquema relacional
  decisoes-modelagem.md                         decisões de modelagem e restrições
python/
  CRUD-local-adriel.ipynb                       interface CRUD — tabela local (com obras e relatos do local)
  CRUD-relato-raul.ipynb                        interface CRUD — tabela relato
  CRUD-obra-raul.ipynb                          interface CRUD — tabela obra
  CRUD-midia-raul.ipynb                         interface CRUD — tabela midia
  requirements.txt                              dependências Python
docker-compose.yml                              sobe o PostgreSQL 16 já criado e povoado
```

## Divisão do trabalho

| Integrante | Interfaces | Requisitos |
|---|---|---|
| Adriel Roque | `CRUD-local-adriel` (locais, com obras e relatos vinculados) e `CRUD-relato-raul`\* (relatos da comunidade) | RF01, RF09 |
| Raul Ycaro | `CRUD-obra-raul` (obras do acervo) e `CRUD-midia-raul` (mídias de obras e locais) | RF06, RF08 |

\* *Observação:* o requisito de Relatos (RF09) estava originalmente associado a Raul, mas foi desenvolvido por Adriel em alinhamento com a professora para equilibrar as entregas da equipe.

## 1. Criar o banco

**Opção A: PostgreSQL instalado na máquina**

```bash
createdb -U postgres matrioska
psql -U postgres -d matrioska -f sql/01_criacao.sql
psql -U postgres -d matrioska -f sql/02_povoamento.sql
```

Os scripts funcionam a partir de uma instalação limpa e podem ser reexecutados, porque o `01_criacao.sql` apaga e recria tudo.

**Opção B: Docker**

Crie um arquivo `.env` na raiz do projeto com as credenciais do banco:

```env
DB_HOST=localhost
DB_PORT=5432
DB_NAME=matrioska
DB_USER=postgres
DB_PASS=sua_senha_aqui
```

E suba o container:

```bash
docker compose up -d
```

O container já cria o banco `matrioska` e executa automaticamente os scripts `01_criacao.sql` e `02_povoamento.sql`.

## 2. Rodar as interfaces

```bash
cd python
python -m venv venv
source venv/bin/activate        # Windows (PowerShell): .\venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

Crie também o arquivo `python/.env` com as mesmas credenciais configuradas no banco (`DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASS`) e execute todas as interfaces juntas:

```bash
panel serve CRUD-local-adriel.ipynb CRUD-obra-raul.ipynb CRUD-midia-raul.ipynb CRUD-relato-raul.ipynb --autoreload --show
```

As interfaces ficam disponíveis em:
- `http://localhost:5006/CRUD-local-adriel`
- `http://localhost:5006/CRUD-obra-raul`
- `http://localhost:5006/CRUD-midia-raul`
- `http://localhost:5006/CRUD-relato-raul`

Todas as telas seguem o mesmo padrão: formulário à esquerda, filtros e tabela à direita, e uma aba **Menu** com os contadores de registros para navegar entre os 4 CRUDs. Para editar ou excluir um registro, clique na linha desejada na tabela. Em **Locais**, ao selecionar um local são exibidas abaixo todas as **obras** (com seus relatos) e os **relatos** vinculados diretamente àquele local.

## Tecnologias

PostgreSQL 16 · Python · psycopg2 (escritas com transação e rollback) · SQLAlchemy (consultas) · Panel (interface) · Docker
