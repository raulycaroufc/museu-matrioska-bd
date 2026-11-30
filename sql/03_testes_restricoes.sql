-- Script 03: testes das restrições de integridade (cada comando abaixo DEVE falhar,
-- exceto os do bloco 18). Depois de rodar, reexecute 01 e 02 para voltar ao estado inicial.
\set ON_ERROR_STOP 0
\echo '1 local nome duplicado'
INSERT INTO local(nome,tipo,situacao) VALUES ('Açude do Cedro','x','aberto');
\echo '2 situacao invalida'
INSERT INTO local(nome,tipo,situacao) VALUES ('X','x','demolido');
\echo '3 excluir local com panoramas'
DELETE FROM local WHERE id_local=1;
\echo '4 ordem repetida no mesmo local'
INSERT INTO panorama(id_local,titulo,arquivo,ordem_exibicao) VALUES (1,'t','a.jpg',1);
\echo '5 roteiro com 1 panorama'
BEGIN; INSERT INTO roteiro(titulo) VALUES ('Curto'); INSERT INTO roteiro_panorama VALUES (currval('roteiro_id_roteiro_seq'),1,1); COMMIT;
\echo '6 remover panorama deixando roteiro com 1 (roteiro 4 tem 3 -> remove 2)'
BEGIN; DELETE FROM roteiro_panorama WHERE id_roteiro=4 AND ordem IN (2,3); COMMIT;
\echo '7 excluir roteiro inteiro (deve funcionar)'
BEGIN; DELETE FROM roteiro WHERE id_roteiro=4; ROLLBACK;
\echo '8 panorama repetido no roteiro'
INSERT INTO roteiro_panorama VALUES (1,1,9);
\echo '9 tombo duplicado'
INSERT INTO obra(tombo,titulo,tipo,estado_conservacao) VALUES ('MJS-0001','t','x','bom');
\echo '10 autor com obras'
DELETE FROM autor WHERE id_autor=4;
\echo '11 datas autor'
INSERT INTO autor(nome,papel,data_nascimento,data_falecimento) VALUES ('x','x','2000-01-01','1990-01-01');
\echo '12 midia sem vinculo / com os dois'
INSERT INTO midia(tipo,arquivo,creditos) VALUES ('foto','a','b');
INSERT INTO midia(tipo,arquivo,creditos,id_obra,id_local) VALUES ('foto','a','b',1,1);
\echo '13 email duplicado'
INSERT INTO usuario(nome,email,senha_hash) VALUES ('x','raul@matrioska.org','h');
\echo '14 rejeitar sem justificativa'
UPDATE relato SET status='rejeitado', id_curador=3, data_moderacao=now() WHERE id_relato=7;
\echo '15 colaborador moderando'
UPDATE relato SET status='aprovado', id_curador=5, data_moderacao=now() WHERE id_relato=7;
\echo '16 editar relato aprovado'
UPDATE relato SET texto='novo' WHERE id_relato=1;
\echo '17 usuario bloqueado envia relato'
INSERT INTO relato(titulo,texto,id_colaborador,id_local) VALUES ('t','t',10,1);
\echo '18 casos validos: aprovar 7 e editar 8 pendente'
UPDATE relato SET status='aprovado', id_curador=3, data_moderacao=now() WHERE id_relato=7;
UPDATE relato SET texto='editado' WHERE id_relato=8;
\echo '19 lat sem long'
INSERT INTO local(nome,tipo,situacao,latitude) VALUES ('Y','x','aberto',-4.9);
