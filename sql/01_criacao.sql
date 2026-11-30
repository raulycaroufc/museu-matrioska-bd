-- =====================================================================
-- Museu Matrioska — acervo digital da memória de Quixadá
-- Fundamentos de Bancos de Dados 2026.1 — Etapa 2
-- Script 01: criação das estruturas
-- Pode ser executado em um banco vazio (instalação limpa) e reexecutado:
-- ele apaga e recria tudo.
-- =====================================================================

DROP TABLE IF EXISTS exibicao_obra     CASCADE;
DROP TABLE IF EXISTS roteiro_panorama  CASCADE;
DROP TABLE IF EXISTS relato            CASCADE;
DROP TABLE IF EXISTS midia             CASCADE;
DROP TABLE IF EXISTS obra              CASCADE;
DROP TABLE IF EXISTS autor             CASCADE;
DROP TABLE IF EXISTS roteiro           CASCADE;
DROP TABLE IF EXISTS panorama          CASCADE;
DROP TABLE IF EXISTS local             CASCADE;
DROP TABLE IF EXISTS usuario           CASCADE;

DROP FUNCTION IF EXISTS fn_roteiro_minimo_panoramas() CASCADE;
DROP FUNCTION IF EXISTS fn_relato_moderacao()         CASCADE;

-- ---------------------------------------------------------------------
-- USUARIO (RF04, RN04)
-- Visitantes não são cadastrados; só colaboradores, curadores e admins.
-- ---------------------------------------------------------------------
CREATE TABLE usuario (
    id_usuario     SERIAL       PRIMARY KEY,
    nome           VARCHAR(100) NOT NULL,
    email          VARCHAR(120) NOT NULL,
    senha_hash     VARCHAR(255) NOT NULL,
    perfil         VARCHAR(15)  NOT NULL DEFAULT 'colaborador',
    situacao       VARCHAR(10)  NOT NULL DEFAULT 'ativo',
    data_cadastro  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT uq_usuario_email   UNIQUE (email),
    CONSTRAINT ck_usuario_email   CHECK (email LIKE '%_@_%._%'),
    CONSTRAINT ck_usuario_perfil  CHECK (perfil IN ('colaborador', 'curador', 'administrador')),
    CONSTRAINT ck_usuario_situacao CHECK (situacao IN ('ativo', 'bloqueado'))
);

-- ---------------------------------------------------------------------
-- LOCAL (RF01, RN03)
-- ---------------------------------------------------------------------
CREATE TABLE local (
    id_local   SERIAL        PRIMARY KEY,
    nome       VARCHAR(120)  NOT NULL,
    tipo       VARCHAR(40)   NOT NULL,
    endereco   VARCHAR(200),
    latitude   NUMERIC(9,6),
    longitude  NUMERIC(9,6),
    situacao   VARCHAR(12)   NOT NULL,

    CONSTRAINT uq_local_nome      UNIQUE (nome),
    CONSTRAINT ck_local_situacao  CHECK (situacao IN ('aberto', 'fechado', 'inexistente')),
    CONSTRAINT ck_local_latitude  CHECK (latitude  BETWEEN -90  AND 90),
    CONSTRAINT ck_local_longitude CHECK (longitude BETWEEN -180 AND 180),
    -- coordenadas vêm em par: ou as duas, ou nenhuma
    CONSTRAINT ck_local_coordenadas CHECK ((latitude IS NULL) = (longitude IS NULL))
);

-- ---------------------------------------------------------------------
-- PANORAMA 360° (RF02, RN01)
-- Um local com panoramas não pode ser excluído -> ON DELETE RESTRICT.
-- ---------------------------------------------------------------------
CREATE TABLE panorama (
    id_panorama     SERIAL       PRIMARY KEY,
    id_local        INTEGER      NOT NULL,
    titulo          VARCHAR(120) NOT NULL,
    arquivo         VARCHAR(255) NOT NULL,
    resolucao       VARCHAR(20),
    data_captura    DATE,
    ordem_exibicao  INTEGER      NOT NULL,

    CONSTRAINT fk_panorama_local FOREIGN KEY (id_local)
        REFERENCES local (id_local) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT uq_panorama_ordem   UNIQUE (id_local, ordem_exibicao),
    CONSTRAINT uq_panorama_arquivo UNIQUE (arquivo),
    CONSTRAINT ck_panorama_ordem   CHECK (ordem_exibicao > 0),
    CONSTRAINT ck_panorama_data    CHECK (data_captura <= CURRENT_DATE)
);

-- ---------------------------------------------------------------------
-- ROTEIRO (RF03) e ROTEIRO_PANORAMA (relacionamento N:N com atributo "ordem")
-- ---------------------------------------------------------------------
CREATE TABLE roteiro (
    id_roteiro  SERIAL       PRIMARY KEY,
    titulo      VARCHAR(120) NOT NULL,
    descricao   TEXT,

    CONSTRAINT uq_roteiro_titulo UNIQUE (titulo)
);

CREATE TABLE roteiro_panorama (
    id_roteiro   INTEGER NOT NULL,
    id_panorama  INTEGER NOT NULL,
    ordem        INTEGER NOT NULL,

    -- PK composta: o mesmo panorama não se repete no roteiro (RN02)
    CONSTRAINT pk_roteiro_panorama PRIMARY KEY (id_roteiro, id_panorama),
    CONSTRAINT uq_roteiro_ordem    UNIQUE (id_roteiro, ordem),
    CONSTRAINT ck_roteiro_ordem    CHECK (ordem > 0),
    CONSTRAINT fk_rp_roteiro  FOREIGN KEY (id_roteiro)
        REFERENCES roteiro (id_roteiro) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_rp_panorama FOREIGN KEY (id_panorama)
        REFERENCES panorama (id_panorama) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- ---------------------------------------------------------------------
-- AUTOR (RF07)
-- Autor com obras cadastradas não pode ser excluído -> RESTRICT em OBRA.
-- ---------------------------------------------------------------------
CREATE TABLE autor (
    id_autor          SERIAL       PRIMARY KEY,
    nome              VARCHAR(120) NOT NULL,
    data_nascimento   DATE,
    data_falecimento  DATE,
    papel             VARCHAR(40)  NOT NULL,
    biografia         TEXT,
    autoriza_imagem   BOOLEAN      NOT NULL DEFAULT FALSE,

    CONSTRAINT ck_autor_datas CHECK (
        data_falecimento IS NULL OR data_nascimento IS NULL
        OR data_falecimento > data_nascimento
    )
);

-- ---------------------------------------------------------------------
-- OBRA (RF06, RN06, RN07)
-- ---------------------------------------------------------------------
CREATE TABLE obra (
    id_obra             SERIAL       PRIMARY KEY,
    tombo               VARCHAR(20)  NOT NULL,
    titulo              VARCHAR(150) NOT NULL,
    tipo                VARCHAR(40)  NOT NULL,
    material            VARCHAR(80),
    dimensoes           VARCHAR(60),
    estado_conservacao  VARCHAR(10)  NOT NULL,
    forma_aquisicao     VARCHAR(40),
    descricao           TEXT,
    id_autor            INTEGER,      -- opcional: no máximo um autor (RN07)

    CONSTRAINT uq_obra_tombo  UNIQUE (tombo),
    CONSTRAINT ck_obra_estado CHECK (estado_conservacao IN ('bom', 'regular', 'ruim')),
    CONSTRAINT fk_obra_autor  FOREIGN KEY (id_autor)
        REFERENCES autor (id_autor) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- ---------------------------------------------------------------------
-- EXIBICAO_OBRA: em quais panoramas cada obra aparece (N:N)
-- Liga o acervo à visita virtual.
-- ---------------------------------------------------------------------
CREATE TABLE exibicao_obra (
    id_obra      INTEGER NOT NULL,
    id_panorama  INTEGER NOT NULL,

    CONSTRAINT pk_exibicao_obra PRIMARY KEY (id_obra, id_panorama),
    CONSTRAINT fk_exibicao_obra FOREIGN KEY (id_obra)
        REFERENCES obra (id_obra) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_exibicao_panorama FOREIGN KEY (id_panorama)
        REFERENCES panorama (id_panorama) ON UPDATE CASCADE ON DELETE CASCADE
);

-- ---------------------------------------------------------------------
-- MIDIA (RF08, RN08)
-- Ligada a exatamente uma obra OU um local (relacionamento exclusivo).
-- ---------------------------------------------------------------------
CREATE TABLE midia (
    id_midia  SERIAL       PRIMARY KEY,
    tipo      VARCHAR(5)   NOT NULL,
    arquivo   VARCHAR(255) NOT NULL,
    creditos  VARCHAR(150) NOT NULL,
    licenca   VARCHAR(40),
    id_obra   INTEGER,
    id_local  INTEGER,

    CONSTRAINT ck_midia_tipo    CHECK (tipo IN ('foto', 'audio', 'video')),
    CONSTRAINT ck_midia_vinculo CHECK (num_nonnulls(id_obra, id_local) = 1),
    CONSTRAINT fk_midia_obra  FOREIGN KEY (id_obra)
        REFERENCES obra (id_obra) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_midia_local FOREIGN KEY (id_local)
        REFERENCES local (id_local) ON UPDATE CASCADE ON DELETE CASCADE
);

-- ---------------------------------------------------------------------
-- RELATO (RF09, RF10, RN09, RN10, RN11)
-- A moderação é 1:1 com o relato, então fica no próprio relato
-- (curador, data e justificativa), em vez de uma tabela separada.
-- ---------------------------------------------------------------------
CREATE TABLE relato (
    id_relato       SERIAL       PRIMARY KEY,
    titulo          VARCHAR(120) NOT NULL,
    texto           TEXT         NOT NULL,
    tipo            VARCHAR(20)  NOT NULL DEFAULT 'memoria',
    id_colaborador  INTEGER      NOT NULL,
    id_obra         INTEGER,
    id_local        INTEGER,
    data_envio      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status          VARCHAR(10)  NOT NULL DEFAULT 'pendente',
    id_curador      INTEGER,
    data_moderacao  TIMESTAMP,
    justificativa   TEXT,

    CONSTRAINT ck_relato_tipo    CHECK (tipo IN ('memoria', 'historia', 'curiosidade', 'correcao')),
    CONSTRAINT ck_relato_status  CHECK (status IN ('pendente', 'aprovado', 'rejeitado')),
    CONSTRAINT ck_relato_texto   CHECK (length(trim(texto)) > 0),
    CONSTRAINT ck_relato_vinculo CHECK (num_nonnulls(id_obra, id_local) = 1),
    -- pendente => sem dados de moderação; aprovado/rejeitado => com curador e data
    CONSTRAINT ck_relato_moderacao CHECK (
        (status = 'pendente'  AND id_curador IS NULL     AND data_moderacao IS NULL)
     OR (status <> 'pendente' AND id_curador IS NOT NULL AND data_moderacao IS NOT NULL)
    ),
    -- rejeição exige justificativa (RN11)
    CONSTRAINT ck_relato_justificativa CHECK (
        status <> 'rejeitado' OR length(trim(coalesce(justificativa, ''))) > 0
    ),
    CONSTRAINT ck_relato_data_moderacao CHECK (data_moderacao IS NULL OR data_moderacao >= data_envio),
    CONSTRAINT fk_relato_colaborador FOREIGN KEY (id_colaborador)
        REFERENCES usuario (id_usuario) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_relato_curador FOREIGN KEY (id_curador)
        REFERENCES usuario (id_usuario) ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_relato_obra  FOREIGN KEY (id_obra)
        REFERENCES obra (id_obra) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_relato_local FOREIGN KEY (id_local)
        REFERENCES local (id_local) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- =====================================================================
-- TRIGGERS — regras que CHECK e FK sozinhos não garantem
-- =====================================================================

-- RN02 / RF03: todo roteiro tem pelo menos 2 panoramas.
-- Trigger de restrição ADIADA: a checagem acontece no COMMIT, então dá para
-- inserir o roteiro e os panoramas dele na mesma transação.
CREATE FUNCTION fn_roteiro_minimo_panoramas() RETURNS TRIGGER AS $$
DECLARE
    v_roteiro INTEGER;
    v_qtd     INTEGER;
BEGIN
    IF TG_TABLE_NAME = 'roteiro' THEN
        v_roteiro := NEW.id_roteiro;
    ELSIF TG_OP = 'DELETE' THEN
        v_roteiro := OLD.id_roteiro;
    ELSE
        v_roteiro := NEW.id_roteiro;
    END IF;

    -- se o roteiro inteiro foi excluído, não há o que checar
    IF NOT EXISTS (SELECT 1 FROM roteiro WHERE id_roteiro = v_roteiro) THEN
        RETURN NULL;
    END IF;

    SELECT count(*) INTO v_qtd FROM roteiro_panorama WHERE id_roteiro = v_roteiro;
    IF v_qtd < 2 THEN
        RAISE EXCEPTION 'O roteiro % precisa ter pelo menos 2 panoramas (tem %).', v_roteiro, v_qtd
            USING ERRCODE = 'check_violation';
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE CONSTRAINT TRIGGER tg_roteiro_minimo
    AFTER INSERT ON roteiro
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW EXECUTE FUNCTION fn_roteiro_minimo_panoramas();

CREATE CONSTRAINT TRIGGER tg_roteiro_panorama_minimo
    AFTER DELETE OR UPDATE ON roteiro_panorama
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW EXECUTE FUNCTION fn_roteiro_minimo_panoramas();

-- RF09 / RF10: regras de envio e moderação de relatos.
CREATE FUNCTION fn_relato_moderacao() RETURNS TRIGGER AS $$
DECLARE
    v_perfil   VARCHAR(15);
    v_situacao VARCHAR(10);
BEGIN
    -- quem envia precisa estar ativo
    IF TG_OP = 'INSERT' THEN
        SELECT situacao INTO v_situacao FROM usuario WHERE id_usuario = NEW.id_colaborador;
        IF v_situacao = 'bloqueado' THEN
            RAISE EXCEPTION 'Usuário bloqueado não pode enviar relatos.'
                USING ERRCODE = 'check_violation';
        END IF;
        IF NEW.status <> 'pendente' AND NEW.id_curador IS NULL THEN
            RAISE EXCEPTION 'Todo relato começa como pendente.'
                USING ERRCODE = 'check_violation';
        END IF;
    END IF;

    -- só pode ser editado (título, texto, tipo, vínculo) enquanto pendente
    IF TG_OP = 'UPDATE' AND OLD.status <> 'pendente' AND (
           NEW.titulo   IS DISTINCT FROM OLD.titulo
        OR NEW.texto    IS DISTINCT FROM OLD.texto
        OR NEW.tipo     IS DISTINCT FROM OLD.tipo
        OR NEW.id_obra  IS DISTINCT FROM OLD.id_obra
        OR NEW.id_local IS DISTINCT FROM OLD.id_local) THEN
        RAISE EXCEPTION 'O relato % já foi moderado e não pode mais ser editado.', OLD.id_relato
            USING ERRCODE = 'check_violation';
    END IF;

    -- só curadores moderam
    IF NEW.id_curador IS NOT NULL THEN
        SELECT perfil INTO v_perfil FROM usuario WHERE id_usuario = NEW.id_curador;
        IF v_perfil IS DISTINCT FROM 'curador' THEN
            RAISE EXCEPTION 'Só usuários com perfil curador podem moderar relatos.'
                USING ERRCODE = 'check_violation';
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_relato_moderacao
    BEFORE INSERT OR UPDATE ON relato
    FOR EACH ROW EXECUTE FUNCTION fn_relato_moderacao();

-- =====================================================================
-- VIEW de apoio ao RF05 (Consultar Acervo): só relatos aprovados (RN10)
-- =====================================================================
CREATE OR REPLACE VIEW vw_relatos_publicos AS
SELECT r.id_relato, r.titulo, r.texto, r.tipo, u.nome AS colaborador,
       r.id_obra, r.id_local, r.data_envio
FROM relato r
JOIN usuario u ON u.id_usuario = r.id_colaborador
WHERE r.status = 'aprovado';
