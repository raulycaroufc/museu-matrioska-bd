# Passo a passo — do zero até a entrega (prazo: 08/12)

## O que vai para o Moodle

1. **Relatório em PDF.** Leva os diagramas, as decisões de modelagem, o mapeamento, as restrições e as contribuições.
2. **Scripts SQL:** `sql/01_criacao.sql` e `sql/02_povoamento.sql`.
3. **Link do GitHub,** com o repositório inteiro.
4. **Vídeo de até 10 minutos,** com a participação de cada integrante.

---

## Passo 1 — Instalar o PostgreSQL

**Windows**
1. Baixe o instalador em https://www.postgresql.org/download/windows/ (botão *Download the installer*, versão 16 ou mais nova).
2. Clique em Next em tudo. Deixe marcados **PostgreSQL Server**, **pgAdmin 4** e **Command Line Tools**.
3. Quando ele pedir uma senha para o usuário `postgres`, **anote essa senha**. Você vai precisar dela no `.env`.
4. Deixe a porta 5432.

**Linux (Ubuntu)**
```bash
sudo apt install postgresql
sudo -u postgres psql -c "ALTER USER postgres PASSWORD 'sua_senha';"
```

> **Alternativa: Docker.** Com o Docker Desktop aberto, rode na raiz do projeto `cp python/.env.example .env`, ajuste a senha e rode `docker compose up -d`. O banco já sobe criado e povoado. Atenção: se houver um PostgreSQL instalado no Windows usando a porta 5432, pare o serviço antes (veja "Problemas comuns").

## Passo 2 — Criar o banco e rodar os scripts

**Pelo pgAdmin (mais visual):**
1. Abra o pgAdmin e expanda *Servers → PostgreSQL*. Ele vai pedir a senha.
2. Clique com o botão direito em *Databases* → *Create → Database…*, coloque o nome `matrioska` e salve.
3. Clique no banco `matrioska` e abra *Tools → Query Tool*.
4. Clique no ícone de pasta (*Open File*), abra `sql/01_criacao.sql` e aperte **F5**. A mensagem esperada é "Query returned successfully".
5. Faça o mesmo com `sql/02_povoamento.sql`.
6. Para conferir, rode `SELECT * FROM obra;` no Query Tool. Devem aparecer 12 obras, cada uma com o seu `id_local`.

**Pelo terminal (alternativa):**
```bash
createdb -U postgres matrioska
psql -U postgres -d matrioska -f sql/01_criacao.sql
psql -U postgres -d matrioska -f sql/02_povoamento.sql
```

> Para **resetar o banco** (antes de gravar o vídeo, por exemplo), basta rodar o 01 e o 02 de novo. O 01 apaga e recria tudo.

## Passo 3 — Preparar o Python

1. Instale o **Python 3.11 ou mais novo** (python.org). No Windows, marque **"Add Python to PATH"** durante a instalação.
2. Instale o **VS Code** e, dentro dele, as extensões **Python** e **Jupyter** (da Microsoft).
3. No VS Code, abra a pasta `museu-matrioska-bd` (*File → Open Folder*).
4. Abra o terminal (*Terminal → New Terminal*) e rode:

```bash
cd python
python -m venv venv
```

Para ativar o ambiente virtual:
- **Windows (PowerShell):** `.\venv\Scripts\Activate.ps1`
  - Se aparecer o erro "execução de scripts foi desabilitada", rode uma vez `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` e tente de novo.
- **Linux/Mac:** `source venv/bin/activate`

Quando o ambiente estiver ativo, aparece `(venv)` no começo da linha do terminal. Então instale as bibliotecas:

```bash
pip install -r requirements.txt
```

## Passo 4 — Configurar a conexão (.env)

1. Dentro da pasta `python/`, copie o arquivo `.env.example` e renomeie a cópia para `.env`.
2. Abra o `.env` e troque `sua_senha_aqui` pela senha que você anotou no Passo 1.

```
DB_HOST=localhost
DB_PORT=5432
DB_NAME=matrioska
DB_USER=postgres
DB_PASS=a_senha_que_voce_anotou
```

O `.env` **não vai para o GitHub**, porque o `.gitignore` bloqueia. Quem for testar cria o próprio a partir do `.env.example`.

## Passo 5 — Rodar as interfaces

Com o `(venv)` ativo e dentro da pasta `python/`, um comando sobe o menu e as quatro interfaces:

```bash
panel serve menu.ipynb CRUD-local-adriel.ipynb CRUD-relato-adriel.ipynb CRUD-obra-raul.ipynb CRUD-midia-raul.ipynb --index menu --show
```

O navegador abre o **menu** em `http://localhost:5006/`. Cada card leva a uma interface:

| Card | Endereço | Responsável |
|---|---|---|
| Locais | `/CRUD-local-adriel` | Adriel |
| Relatos | `/CRUD-relato-adriel` | Adriel |
| Obras | `/CRUD-obra-raul` | Raul |
| Mídias | `/CRUD-midia-raul` | Raul |

Em todas elas, o link **← Voltar ao menu** fica no topo. Para parar o servidor, aperte **Ctrl+C** no terminal.

Para abrir uma interface sozinha: `panel serve CRUD-local-adriel.ipynb --show`.

### Notebook ou interface: qual é qual

- **Abrir o `.ipynb` no VS Code** mostra o código, dividido em células com explicações. Serve para estudar e mostrar o código no vídeo.
- **`panel serve`** transforma os notebooks num site local. É assim que a professora vai testar, e é o que você mostra rodando no vídeo.

## Passo 6 — Testar antes de gravar (roteiro)

Comece com o banco resetado (Passo 2). Todos os resultados abaixo foram conferidos.

**Locais (Adriel)**

| Ação | Resultado esperado |
|---|---|
| Abrir a interface | 10 locais, com as colunas `obras` e `panoramas` |
| Clicar no **Mercado Público Municipal** | Formulário preenchido; embaixo, "Obras deste local" com 2 obras |
| Clicar em Excluir (com o Mercado selecionado) | ❌ "Este local tem obras cadastradas e não pode ser excluído" |
| Clicar no **Museu Jacinto de Souza** e em Excluir | ❌ "tem panoramas 360° cadastrados e não pode ser excluído" |
| Limpar, digitar só o nome "Coreto da Praça" e Inserir | ⚠️ "Preencha os campos obrigatórios: tipo, situação" |
| Completar: tipo "monumento", situação "inexistente", Inserir | ✅ inserido com ID 11 |
| Limpar e inserir de novo "Coreto da Praça" | ❌ "Já existe um local com esse nome" |
| Clicar no Coreto, preencher o endereço, Atualizar | ✅ atualizado |
| Clicar no Coreto e Excluir | ✅ excluído |
| Clicar na **Antiga Usina de Algodão** e Excluir | ✅ excluído (não tem obras nem panoramas) |

**Relatos (Adriel)**

| Ação | Resultado esperado |
|---|---|
| Abrir a interface | 14 relatos; filtro de status funcionando |
| Inserir sem escolher a obra | ⚠️ "Preencha os campos obrigatórios: obra" |
| Inserir título, texto, tipo, colaborador e obra | ✅ inserido como **pendente** |
| Clicar no relato novo, mudar o texto, Atualizar | ✅ atualizado (ainda está pendente) |
| Escolher um curador e clicar em ✖ Rejeitar sem justificativa | ⚠️ "Para rejeitar, escreva a justificativa" |
| Clicar em ✔ Aprovar | ✅ status vira aprovado |
| Mudar o texto do relato aprovado e Atualizar | ❌ "já foi moderado e não pode mais ser editado" (trigger) |
| Inserir um relato com o colaborador **Gabriel Maia (bloqueado)** | ❌ "Usuário bloqueado não pode enviar relatos" (trigger) |
| Clicar no relato novo e Excluir | ✅ excluído |

**Obras (Raul)**

| Ação | Resultado esperado |
|---|---|
| Abrir a interface | 12 obras, com a coluna `local` |
| Clicar em **Paisagem com a Galinha Choca** | Formulário preenchido; embaixo, "Relatos desta obra" com 2 relatos |
| Inserir tombo `MJS-0013`, título "Sanfona", tipo "instrumento", estado "bom", sem local | ⚠️ "Preencha os campos obrigatórios: local" |
| Escolher o local "Mercado Público Municipal" e Inserir | ✅ inserida |
| Limpar e inserir de novo o tombo `MJS-0013` | ❌ "Já existe uma obra com esse número de tombo" |
| Clicar na Sanfona, trocar o local, Atualizar | ✅ a coluna `local` muda |
| Clicar na Sanfona e Excluir | ✅ excluída |

**Mídias (Raul)**

| Ação | Resultado esperado |
|---|---|
| Inserir sem arquivo | ⚠️ "Preencha os campos obrigatórios" |
| Inserir uma foto ligada a um **Local** | ✅ inserida |
| Clicar nela, mudar a licença, Atualizar | ✅ atualizada |
| Clicar nela e Excluir | ✅ excluída |

**Menu:** os contadores mudam depois das inserções e exclusões (recarregue a página do menu).

Depois dos testes, rode o 01 e o 02 de novo para o banco voltar ao estado original.

## Passo 7 — Subir para o GitHub

O repositório já existe: https://github.com/raulycaroufc/museu-matrioska-bd. Cada mudança é feita numa branch e entra na `main` por um Pull Request:

```bash
git switch -c minha-branch        # cria a branch e muda para ela
git add <arquivos>                # escolhe o que vai no commit
git commit -m "mensagem clara"    # grava o commit com o seu nome
git push -u origin minha-branch   # envia a branch para o GitHub
```

Depois, abra o link que o `git push` mostra, crie o Pull Request e faça o merge.

Confira no site que o `.env` **não** subiu. Só o `.env.example` deve aparecer.

## Passo 8 — Relatório em PDF

Seções pedidas, em ordem:
1. Identificação da equipe e do projeto
2. Diagrama ER (`docs/er.png`)
3. Decisões de modelagem (`docs/decisoes-modelagem.md`, primeira parte)
4. Mapeamento para o modelo relacional (mesmo arquivo, seção "Mapeamento")
5. Diagrama do esquema relacional (`docs/relacional.png`)
6. Restrições de integridade implementadas (a tabela do mesmo arquivo)
7. Ajustes em relação à Etapa 1 (última seção do mesmo arquivo)
8. Contribuições individuais (Adriel: local e relato; Raul: obra e mídia)

## Passo 9 — Vídeo (até 10 min, cada integrante fala)

| Tempo | Quem | O quê |
|---|---|---|
| 0:00–1:00 | Adriel | Apresenta o projeto e o problema (acervo disperso, memória de Quixadá) |
| 1:00–2:30 | Raul | Modelo ER: Local → Obra → Relato, roteiro N:N com ordem, mídia com vínculo exclusivo |
| 2:30–3:30 | Raul | Esquema relacional: FKs, chaves candidatas (tombo, e-mail) e os ajustes da Etapa 1 |
| 3:30–4:30 | Adriel | Roda o 01 e o 02; mostra o `03_testes_restricoes.sql` barrando violações |
| 4:30–5:00 | Adriel | Sobe tudo com `panel serve` e mostra o menu com os contadores |
| 5:00–7:00 | Adriel | Locais (4 operações, obras do local, exclusão bloqueada) e Relatos (inserir, moderar, trigger) |
| 7:00–9:00 | Raul | Obras (4 operações, campo Local, relatos da obra, tombo duplicado) e Mídias |
| 9:00–10:00 | Raul | Mostra o código de um notebook: `traduzir_erro`, commit/rollback e parâmetros `%s` |

Dá para gravar com o OBS ou com a gravação de reunião do Google Meet.

## Como explicar o código (se a professora perguntar)

Os quatro notebooks têm a mesma estrutura:

1. **Conexão.** São duas conexões. O `psycopg2.connect` é usado nas escritas (INSERT, UPDATE, DELETE) porque permite controlar a transação: dá `commit` se deu certo e `rollback` se deu erro. O `create_engine` do SQLAlchemy é usado nas leituras, via `pd.read_sql_query`, que devolve um DataFrame direto para a tabela da tela.
2. **`traduzir_erro`.** Quando o banco recusa algo, o psycopg2 lança uma exceção que traz o **nome da restrição** violada (`e.diag.constraint_name`). A função olha esse nome e mostra uma mensagem em português. Por isso os nomes das constraints no SQL são descritivos, como `uq_obra_tombo` e `fk_obra_local`.
3. **Parâmetros `%s` / `%(nome)s`.** Os valores nunca são colados direto no texto do SQL. O psycopg2 é quem os insere, e isso evita SQL injection.
4. **Validação dupla.** A interface checa os campos obrigatórios antes de enviar, e o banco checa de novo com NOT NULL, CHECK, UNIQUE e FK. Mesmo que alguém pule a interface, o banco continua protegido.
5. **`acao(...)`.** É um "embrulho" em volta de cada botão: executa a operação, captura o erro, mostra a mensagem e recarrega a tabela.
6. **Seleção na tabela.** O `tabela.param.watch(ao_selecionar, 'selection')` dispara quando o usuário clica numa linha, preenche o formulário (inclusive o ID, que fica travado) e, em Locais e Obras, carrega a tabela de detalhe.

## Problemas comuns

| Erro | Solução |
|---|---|
| `password authentication failed` | A senha do `python/.env` está errada |
| `fe_sendauth: no password supplied` | Falta o arquivo `python/.env` (copie do `.env.example`) |
| `Connection refused` | O PostgreSQL não está rodando (Windows: *Serviços → postgresql-x64-NN → Iniciar*; Docker: abra o Docker Desktop e rode `docker compose up -d`) |
| `docker compose up` falha com a porta 5432 ocupada | Um PostgreSQL instalado no Windows já usa a porta. Num PowerShell **como administrador**: `Stop-Service postgresql-x64-NN` |
| `pip` ou `panel` não é reconhecido | O venv não está ativo (falta o `(venv)` na linha do terminal) |
| `requires nbconvert to be installed` | Rode de novo `pip install -r requirements.txt` |
| `database "matrioska" does not exist` | Falta criar o banco (Passo 2) |
| `relation "local" does not exist` | Falta rodar o `01_criacao.sql` |
| Tabela vazia na interface | Falta rodar o `02_povoamento.sql` |
