-- =====================================================================
-- Museu Matrioska — Script 03: testes das restrições de integridade
-- Cada teste diz o que é esperado: ERRO (o banco deve recusar) ou OK.
-- Os testes OK que alteram dados usam BEGIN ... ROLLBACK, exceto o bloco
-- final (moderação válida). Depois de rodar, reexecute 01 e 02 para voltar
-- ao estado inicial.
-- =====================================================================
\set ON_ERROR_STOP 0

-- ------------------------------- LOCAL -------------------------------
\echo '1 local com nome duplicado -- espera: ERRO uq_local_nome'
INSERT INTO local(nome,tipo,situacao) VALUES ('Açude do Cedro','x','aberto');
\echo '2 situacao invalida -- espera: ERRO ck_local_situacao'
INSERT INTO local(nome,tipo,situacao) VALUES ('X','x','demolido');
\echo '3 latitude sem longitude -- espera: ERRO ck_local_coordenadas'
INSERT INTO local(nome,tipo,situacao,latitude) VALUES ('Y','x','aberto',-4.9);
\echo '4 excluir local com panoramas (Santuario, id 7) -- espera: ERRO fk_panorama_local'
DELETE FROM local WHERE id_local=7;
\echo '5 excluir local com obras (Mercado Publico, id 9) -- espera: ERRO fk_obra_local'
DELETE FROM local WHERE id_local=9;
\echo '6 excluir local sem obras e sem panoramas (Antiga Usina, id 10) -- espera: OK (DELETE 1)'
BEGIN; DELETE FROM local WHERE id_local=10; ROLLBACK;

-- ----------------------------- PANORAMA ------------------------------
\echo '7 ordem repetida no mesmo local -- espera: ERRO uq_panorama_ordem'
INSERT INTO panorama(id_local,titulo,arquivo,ordem_exibicao) VALUES (1,'t','a.jpg',1);

-- ------------------------------ ROTEIRO ------------------------------
\echo '8 roteiro com 1 panorama -- espera: ERRO no COMMIT (trigger tg_roteiro_minimo)'
BEGIN; INSERT INTO roteiro(titulo) VALUES ('Curto'); INSERT INTO roteiro_panorama VALUES (currval('roteiro_id_roteiro_seq'),1,1); COMMIT;
\echo '9 remover panoramas deixando roteiro 4 com 1 -- espera: ERRO no COMMIT (trigger)'
BEGIN; DELETE FROM roteiro_panorama WHERE id_roteiro=4 AND ordem IN (2,3); COMMIT;
\echo '10 excluir roteiro inteiro -- espera: OK (DELETE 1)'
BEGIN; DELETE FROM roteiro WHERE id_roteiro=4; ROLLBACK;
\echo '11 panorama repetido no roteiro -- espera: ERRO pk_roteiro_panorama'
INSERT INTO roteiro_panorama VALUES (1,1,9);

-- ------------------------------- OBRA --------------------------------
\echo '12 tombo duplicado -- espera: ERRO uq_obra_tombo'
INSERT INTO obra(tombo,titulo,tipo,estado_conservacao,id_local) VALUES ('MJS-0001','t','x','bom',1);
\echo '13 obra sem local -- espera: ERRO not-null em id_local'
INSERT INTO obra(tombo,titulo,tipo,estado_conservacao) VALUES ('MJS-9999','t','x','bom');
\echo '14 obra com local inexistente -- espera: ERRO fk_obra_local'
INSERT INTO obra(tombo,titulo,tipo,estado_conservacao,id_local) VALUES ('MJS-9999','t','x','bom',999);
\echo '15 estado de conservacao invalido -- espera: ERRO ck_obra_estado'
INSERT INTO obra(tombo,titulo,tipo,estado_conservacao,id_local) VALUES ('MJS-9999','t','x','otimo',1);
\echo '16 excluir obra apaga os relatos dela (obra 4) -- espera: OK, relatos da obra 4 passam de 1 para 0'
BEGIN;
SELECT count(*) AS relatos_antes FROM relato WHERE id_obra=4;
DELETE FROM obra WHERE id_obra=4;
SELECT count(*) AS relatos_depois FROM relato WHERE id_obra=4;
ROLLBACK;

-- ------------------------------- AUTOR -------------------------------
\echo '17 excluir autor com obras -- espera: ERRO fk_obra_autor'
DELETE FROM autor WHERE id_autor=4;
\echo '18 falecimento antes do nascimento -- espera: ERRO ck_autor_datas'
INSERT INTO autor(nome,papel,data_nascimento,data_falecimento) VALUES ('x','x','2000-01-01','1990-01-01');

-- ------------------------------- MIDIA -------------------------------
\echo '19 midia sem vinculo -- espera: ERRO ck_midia_vinculo'
INSERT INTO midia(tipo,arquivo,creditos) VALUES ('foto','a','b');
\echo '20 midia com obra E local -- espera: ERRO ck_midia_vinculo'
INSERT INTO midia(tipo,arquivo,creditos,id_obra,id_local) VALUES ('foto','a','b',1,1);

-- ------------------------------ USUARIO ------------------------------
\echo '21 email duplicado -- espera: ERRO uq_usuario_email'
INSERT INTO usuario(nome,email,senha_hash) VALUES ('x','raul@matrioska.org','h');

-- ------------------------------- RELATO ------------------------------
\echo '22 relato sem obra -- espera: ERRO not-null em id_obra'
INSERT INTO relato(titulo,texto,id_colaborador) VALUES ('t','t',5);
\echo '23 usuario bloqueado envia relato -- espera: ERRO (trigger)'
INSERT INTO relato(titulo,texto,id_colaborador,id_obra) VALUES ('t','t',10,1);
\echo '24 rejeitar sem justificativa -- espera: ERRO ck_relato_justificativa'
UPDATE relato SET status='rejeitado', id_curador=3, data_moderacao=now() WHERE id_relato=3;
\echo '25 colaborador moderando -- espera: ERRO (trigger: so curador modera)'
UPDATE relato SET status='aprovado', id_curador=5, data_moderacao=now() WHERE id_relato=3;
\echo '26 editar relato ja aprovado -- espera: ERRO (trigger)'
UPDATE relato SET texto='novo' WHERE id_relato=1;
\echo '27 casos validos: aprovar o 3 e editar o 6 (pendente) -- espera: OK (UPDATE 1 e UPDATE 1)'
UPDATE relato SET status='aprovado', id_curador=3, data_moderacao=now() WHERE id_relato=3;
UPDATE relato SET texto='editado' WHERE id_relato=6;
