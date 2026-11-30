# Passo a passo — do zero até a entrega (prazo: 08/12)

## O que vai para o Moodle

1. **Relatório em PDF.** Leva os diagramas, as decisões de modelagem, o mapeamento, as restrições e as contribuições.
2. **Scripts SQL:** `sql/01_criacao.sql` e `sql/02_povoamento.sql`.
3. **Link do GitHub,** com o repositório inteiro.
4. **Vídeo de até 10 minutos,** com a participação de cada integrante.

---

## Passo 1 — Instalar o PostgreSQL

**Windows**
1. Baixe o instalador em https://www.postgresql.org/download/windows/ (botão *Download the installer*, versão 16 ou 17).
2. Clique em Next em tudo. Deixe marcados **PostgreSQL Server**, **pgAdmin 4** e **Command Line Tools**.
3. Quando ele pedir uma senha para o usuário `postgres`, **anote essa senha**. Você vai precisar dela no `.env`.
4. Deixe a porta 5432.

**Linux (Ubuntu)**
```bash
sudo apt install postgresql
sudo -u postgres psql -c "ALTER USER postgres PASSWORD 'sua_senha';"
```

## Passo 2 — Criar o banco e rodar os scripts

**Pelo pgAdmin (mais visual):**
1. Abra o pgAdmin e expanda *Servers → PostgreSQL*. Ele vai pedir a senha.
2. Clique com o botão direito em *Databases* → *Create → Database…*, coloque o nome `matrioska` e salve.
3. Clique no banco `matrioska` e abra *Tools → Query Tool*.
4. Clique no ícone de pasta (*Open File*), abra `sql/01_criacao.sql` e aperte **F5**. A mensagem esperada é "Query returned successfully".
5. Faça o mesmo com `sql/02_povoamento.sql`.
6. Para conferir, rode `SELECT * FROM obra;` no Query Tool. Devem aparecer 12 obras.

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
- **Windows (PowerShell):** `venv\Scripts\activate`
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

Com o `(venv)` ativo e dentro da pasta `python/`:

```bash
panel serve CRUD-local-adriel.ipynb --show
```

O navegador abre em `http://localhost:5006/CRUD-local-adriel`. Para parar, aperte **Ctrl+C** no terminal. Para a interface de obras:

```bash
panel serve CRUD-obra-raul.ipynb --show
```

Também dá para abrir as duas juntas: `panel serve CRUD-local-adriel.ipynb CRUD-obra-raul.ipynb --show`.

### Notebook ou interface: qual é qual

- **Abrir o `.ipynb` no VS Code** mostra o código, dividido em células com explicações. Serve para estudar e mostrar o código no vídeo. Dá para rodar célula por célula com Shift+Enter, mas a interface completa aparece mesmo é com o `panel serve`.
- **`panel serve`** transforma o notebook num site local. É assim que a professora vai testar, e é o que você mostra rodando no vídeo.

## Passo 6 — Testar antes de gravar (roteiro)

**Interface de locais (Adriel)**

| Ação | Resultado esperado |
|---|---|
| Abrir a interface | 10 locais na tabela |
| Inserir "Coreto da Praça", tipo "monumento", situação "inexistente" | ✅ inserido com ID 11 |
| Inserir de novo com o mesmo nome | ❌ "Já existe um local com esse nome" |
| Inserir só com o nome preenchido | ⚠️ "Preencha os campos obrigatórios" |
| Clicar no Coreto, mudar o endereço, clicar em Atualizar | ✅ atualizado |
| Clicar no **Museu Jacinto de Souza** e clicar em Excluir | ❌ "tem panoramas cadastrados e não pode ser excluído" |
| Clicar no Coreto e clicar em Excluir | ✅ excluído |

**Interface de obras (Raul)**

| Ação | Resultado esperado |
|---|---|
| Inserir tombo `MJS-0013`, título "Sanfona", tipo "instrumento", estado "bom" | ✅ inserida |
| Inserir de novo o tombo `MJS-0013` | ❌ "Já existe uma obra com esse número de tombo" |
| Clicar na sanfona, trocar o autor, clicar em Atualizar | ✅ a coluna autor muda |
| Clicar em **Ferro de engomar** (MJS-0004) e clicar em Excluir | ❌ "tem relatos da comunidade vinculados" |
| Clicar na sanfona e clicar em Excluir | ✅ excluída |

Depois dos testes, rode o 01 e o 02 de novo para o banco voltar ao estado original.

## Passo 7 — Subir para o GitHub

**Opção mais fácil: GitHub Desktop**
1. No site do GitHub, clique em *New repository* → nome `museu-matrioska-bd` → **Public** → *Create* (sem README).
2. No GitHub Desktop: *File → Add local repository* → escolha a pasta → *Publish repository*.

**Opção pelo terminal**
```bash
cd museu-matrioska-bd
git init
git add .
git commit -m "Etapa 2: modelagem, scripts SQL e interfaces CRUD"
git branch -M main
git remote add origin https://github.com/SEU_USUARIO/museu-matrioska-bd.git
git push -u origin main
```

Confira no site que o `.env` **não** subiu. Só o `.env.example` deve aparecer.

O enunciado pede que dê para identificar a contribuição de cada um. Os notebooks já têm o nome no arquivo e no cabeçalho. Se o Raul conseguir, o ideal é que ele mesmo faça um commit do `CRUD-obra-raul.ipynb`, nem que seja pelo site (*Add file → Upload files*).

## Passo 8 — Relatório em PDF

Seções pedidas, em ordem:
1. Identificação da equipe e do projeto
2. Diagrama ER (`docs/er.png`)
3. Decisões de modelagem (`docs/decisoes-modelagem.md`, primeira parte)
4. Mapeamento para o modelo relacional (mesmo arquivo, seção "Mapeamento")
5. Diagrama do esquema relacional (`docs/relacional.png`)
6. Restrições de integridade implementadas (a tabela do mesmo arquivo)
7. Contribuições individuais

## Passo 9 — Vídeo (até 10 min, cada integrante fala)

| Tempo | Quem | O quê |
|---|---|---|
| 0:00–1:00 | Adriel | Apresenta o projeto e o problema (acervo disperso, memória de Quixadá) |
| 1:00–3:00 | Adriel | Modelo ER: entidades, cardinalidades, roteiro N:N com ordem, vínculo exclusivo obra/local |
| 3:00–4:30 | Raul | Esquema relacional: como cada relacionamento virou tabela/FK, chaves candidatas (tombo, e-mail) |
| 4:30–6:00 | Adriel | Roda o 01 e o 02 no pgAdmin; mostra o `03_testes_restricoes.sql` barrando violações |
| 6:00–8:00 | Adriel | Interface de locais: as 4 operações + exclusão bloqueada |
| 8:00–10:00 | Raul | Interface de obras: as 4 operações + tombo duplicado + exclusão bloqueada |

Dá para gravar com o OBS ou com a gravação de reunião do Google Meet.

## Como explicar o código (se a professora perguntar)

Os dois notebooks têm a mesma estrutura:

1. **Conexão.** São duas conexões. O `psycopg2.connect` é usado nas escritas (INSERT, UPDATE, DELETE) porque permite controlar a transação: dá `commit` se deu certo e `rollback` se deu erro. O `create_engine` do SQLAlchemy é usado nas leituras, via `pd.read_sql_query`, que devolve um DataFrame direto para a tabela da tela.
2. **`traduzir_erro`.** Quando o banco recusa algo, o psycopg2 lança uma exceção que traz o **nome da restrição** violada (`e.diag.constraint_name`). A função olha esse nome e mostra uma mensagem em português. Por isso os nomes das constraints no SQL são descritivos, como `uq_obra_tombo`.
3. **Parâmetros `%s` / `%(nome)s`.** Os valores nunca são colados direto no texto do SQL. O psycopg2 é quem os insere, e isso evita SQL injection. O exemplo da professora usa f-string no consultar; nós melhoramos isso.
4. **Validação dupla.** A interface checa os campos obrigatórios antes de enviar, e o banco checa de novo com NOT NULL, CHECK e UNIQUE. Mesmo que alguém pule a interface, o banco continua protegido.
5. **`acao(...)`.** É um "embrulho" em volta de cada botão: executa a operação, captura o erro, mostra a mensagem e recarrega a tabela.
6. **Seleção na tabela.** O `tabela.param.watch(ao_selecionar, 'selection')` dispara quando o usuário clica numa linha e preenche o formulário com os dados dela.

## Problemas comuns

| Erro | Solução |
|---|---|
| `password authentication failed` | A senha do `.env` está errada |
| `Connection refused` | O PostgreSQL não está rodando (Windows: *Serviços → postgresql-x64-16 → Iniciar*) |
| `panel não é reconhecido` | O venv não está ativo (falta o `(venv)` na linha do terminal) |
| `database "matrioska" does not exist` | Falta criar o banco (Passo 2) |
| `relation "local" does not exist` | Falta rodar o `01_criacao.sql` |
| Tabela vazia na interface | Falta rodar o `02_povoamento.sql` |
