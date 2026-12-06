-- =====================================================================
-- Museu Matrioska — Script 02: povoamento
-- Executar depois do 01_criacao.sql. Não depende de dados prévios.
-- Obs.: as obras e autores abaixo são dados ilustrativos para teste.
-- =====================================================================

BEGIN;

-- ---------------------------------------------------------------------
-- USUARIOS (senhas guardadas como hash; aqui, hashes fictícios)
-- ---------------------------------------------------------------------
INSERT INTO usuario (nome, email, senha_hash, perfil, situacao) VALUES
('Adriel Roque',        'adriel@matrioska.org',      '$2b$12$hashficticio01', 'administrador', 'ativo'),
('Raul Ycaro',          'raul@matrioska.org',        '$2b$12$hashficticio02', 'administrador', 'ativo'),
('Francisca Holanda',   'francisca.curadoria@matrioska.org', '$2b$12$hashficticio03', 'curador', 'ativo'),
('José Airton Pinheiro','airton.curadoria@matrioska.org',    '$2b$12$hashficticio04', 'curador', 'ativo'),
('Maria do Socorro Lima','socorro.lima@email.com',   '$2b$12$hashficticio05', 'colaborador', 'ativo'),
('Antônio Carlos Bezerra','antonio.bezerra@email.com','$2b$12$hashficticio06', 'colaborador', 'ativo'),
('Luana Queiroz',       'luana.queiroz@email.com',   '$2b$12$hashficticio07', 'colaborador', 'ativo'),
('Pedro Henrique Sousa','pedro.sousa@email.com',     '$2b$12$hashficticio08', 'colaborador', 'ativo'),
('Raimunda Nonata',     'raimunda.nonata@email.com', '$2b$12$hashficticio09', 'colaborador', 'ativo'),
('Gabriel Maia',        'gabriel.maia@email.com',    '$2b$12$hashficticio10', 'colaborador', 'bloqueado'),
('Juliana Freitas',     'juliana.freitas@email.com', '$2b$12$hashficticio11', 'colaborador', 'ativo'),
('Francisco Evandro',   'evandro.f@email.com',       '$2b$12$hashficticio12', 'colaborador', 'ativo');

-- ---------------------------------------------------------------------
-- LOCAIS DE MEMÓRIA
-- ---------------------------------------------------------------------
INSERT INTO local (nome, tipo, endereco, latitude, longitude, situacao) VALUES
('Museu Jacinto de Souza',         'museu',          'Centro, Quixadá - CE',               -4.970900, -39.015400, 'aberto'),
('Açude do Cedro',                 'patrimônio natural', 'Distrito do Cedro, Quixadá - CE', -4.995000, -38.996000, 'aberto'),
('Pedra da Galinha Choca',         'monumento natural',  'Zona rural, Quixadá - CE',       -4.978000, -39.035000, 'aberto'),
('Estação Ferroviária de Quixadá', 'prédio histórico',   'Centro, Quixadá - CE',           -4.969800, -39.014200, 'fechado'),
('Praça José de Barros',           'praça',          'Centro, Quixadá - CE',               -4.971500, -39.016100, 'aberto'),
('Igreja Matriz de Quixadá',       'templo religioso', 'Centro, Quixadá - CE',             -4.972300, -39.015800, 'aberto'),
('Santuário Rainha do Sertão',     'templo religioso', 'Serra do Urucum, Quixadá - CE',    -4.955000, -39.030000, 'aberto'),
('Antigo Cine Quixadá',            'prédio histórico',   'Centro, Quixadá - CE',           NULL,       NULL,       'inexistente'),
('Mercado Público Municipal',      'prédio histórico',   'Centro, Quixadá - CE',           -4.970200, -39.017000, 'aberto'),
('Antiga Usina de Algodão',        'prédio histórico',   'Bairro Campo Velho, Quixadá - CE', NULL,     NULL,       'inexistente');

-- ---------------------------------------------------------------------
-- PANORAMAS 360° (ordem única dentro de cada local)
-- ---------------------------------------------------------------------
INSERT INTO panorama (id_local, titulo, arquivo, resolucao, data_captura, ordem_exibicao) VALUES
(1, 'Fachada do museu',              'panoramas/museu_01_fachada.jpg',     '8192x4096', '2026-03-14', 1),
(1, 'Hall de entrada',               'panoramas/museu_02_hall.jpg',        '8192x4096', '2026-03-14', 2),
(1, 'Sala de arte sacra',            'panoramas/museu_03_sacra.jpg',       '8192x4096', '2026-03-14', 3),
(1, 'Sala de objetos do cotidiano',  'panoramas/museu_04_cotidiano.jpg',   '8192x4096', '2026-03-15', 4),
(1, 'Sala da ferrovia',              'panoramas/museu_05_ferrovia.jpg',    '8192x4096', '2026-03-15', 5),
(1, 'Galeria de fotografias',        'panoramas/museu_06_galeria.jpg',     '8192x4096', '2026-03-15', 6),
(2, 'Parede do açude',               'panoramas/cedro_01_parede.jpg',      '6080x3040', '2026-04-02', 1),
(2, 'Vista do sangradouro',          'panoramas/cedro_02_sangradouro.jpg', '6080x3040', '2026-04-02', 2),
(3, 'Mirante da Galinha Choca',      'panoramas/galinha_01_mirante.jpg',   '6080x3040', '2026-04-10', 1),
(4, 'Plataforma da estação',         'panoramas/estacao_01_plataforma.jpg','6080x3040', '2026-05-05', 1),
(5, 'Centro da praça',               'panoramas/praca_01_centro.jpg',      '6080x3040', '2026-05-05', 1),
(6, 'Nave central da Matriz',        'panoramas/matriz_01_nave.jpg',       '8192x4096', '2026-05-06', 1),
(7, 'Pátio do santuário',            'panoramas/santuario_01_patio.jpg',   '8192x4096', '2026-06-20', 1),
(7, 'Vista do sertão central',       'panoramas/santuario_02_vista.jpg',   '8192x4096', '2026-06-20', 2);

-- ---------------------------------------------------------------------
-- ROTEIROS (cada um com pelo menos 2 panoramas — conferido no COMMIT)
-- ---------------------------------------------------------------------
INSERT INTO roteiro (titulo, descricao) VALUES
('Visita completa ao museu',  'Percurso por todas as salas do Museu Jacinto de Souza.'),
('Quixadá e a ferrovia',      'A chegada do trem e o crescimento da cidade.'),
('Fé no sertão central',      'Templos e devoção popular em Quixadá.'),
('Águas e pedras',            'O Açude do Cedro e os monólitos da cidade.');

INSERT INTO roteiro_panorama (id_roteiro, id_panorama, ordem) VALUES
(1, 1, 1), (1, 2, 2), (1, 3, 3), (1, 4, 4), (1, 5, 5), (1, 6, 6),
(2, 10, 1), (2, 5, 2), (2, 11, 3),
(3, 12, 1), (3, 3, 2), (3, 13, 3), (3, 14, 4),
(4, 7, 1), (4, 8, 2), (4, 9, 3);

-- ---------------------------------------------------------------------
-- AUTORES / PESSOAS LIGADAS AO ACERVO
-- ---------------------------------------------------------------------
INSERT INTO autor (nome, data_nascimento, data_falecimento, papel, biografia, autoriza_imagem) VALUES
('Jacinto de Souza',        '1912-05-20', '1990-08-11', 'colecionador', 'Colecionador que deu nome ao museu e reuniu boa parte do acervo.', TRUE),
('Mestre Expedito Holanda', '1935-02-02', '2011-10-30', 'artesão',      'Santeiro e entalhador conhecido na região do sertão central.', TRUE),
('Dona Mocinha Rabelo',     '1928-07-16', '2004-03-09', 'artesã',       'Rendeira e bordadeira, ensinou o ofício a várias gerações.', FALSE),
('Raimundo Cavalcante',     '1950-11-03', NULL,         'fotógrafo',    'Registrou a cidade entre as décadas de 1970 e 1990.', TRUE),
('Antônia Benevides',       '1961-04-25', NULL,         'artista plástica', 'Pinta paisagens dos monólitos de Quixadá.', TRUE),
('Família Queiroz',         NULL,         NULL,         'doador',       'Família que doou objetos do cotidiano ao museu.', FALSE),
('Autor desconhecido',      NULL,         NULL,         'desconhecido', 'Usado quando a autoria não foi identificada, mas há registro de origem.', FALSE);

-- ---------------------------------------------------------------------
-- OBRAS DO ACERVO (tombo único; autor opcional; todas pertencem a um local)
--   Museu Jacinto de Souza (1) ........ 7 obras
--   Estação Ferroviária (4) ........... 2 obras
--   Igreja Matriz (6) ................. 1 obra
--   Mercado Público Municipal (9) ..... 2 obras  (local com obras e SEM panoramas)
--   Antigo Cine Quixadá (8) e Antiga Usina de Algodão (10): sem obras e sem
--   panoramas -> podem ser excluídos (demonstração do CRUD de local)
-- ---------------------------------------------------------------------
INSERT INTO obra (tombo, titulo, tipo, material, dimensoes, estado_conservacao, forma_aquisicao, descricao, id_local, id_autor) VALUES
('MJS-0001', 'Imagem de São José',            'escultura',  'madeira policromada', '45 x 15 x 12 cm', 'regular', 'doação',  'Imagem sacra entalhada à mão.', 1, 2),
('MJS-0002', 'Oratório doméstico',            'mobiliário', 'madeira e vidro',     '60 x 40 x 20 cm', 'bom',     'doação',  'Oratório usado em residência do início do séc. XX.', 1, 1),
('MJS-0003', 'Toalha de renda de bilro',      'têxtil',     'algodão',             '120 x 80 cm',     'bom',     'doação',  'Renda de bilro feita para festa de casamento.', 1, 3),
('MJS-0004', 'Ferro de engomar a brasa',      'utensílio',  'ferro fundido',       '20 x 10 x 15 cm', 'regular', 'doação',  'Ferro aquecido com brasas, comum no sertão. Exposto na mostra de ofícios do Mercado.', 9, 6),
('MJS-0005', 'Lampião da estação',            'utensílio',  'metal e vidro',       '35 x 18 cm',      'ruim',    'transferência', 'Lampião usado na antiga estação ferroviária.', 4, NULL),
('MJS-0006', 'Fotografia da Praça José de Barros', 'fotografia', 'papel fotográfico', '30 x 20 cm',   'regular', 'doação',  'A praça na década de 1980.', 1, 4),
('MJS-0007', 'Fotografia da cheia do Cedro',  'fotografia', 'papel fotográfico',   '30 x 20 cm',      'bom',     'doação',  'O açude sangrando em ano de inverno forte.', 1, 4),
('MJS-0008', 'Paisagem com a Galinha Choca',  'pintura',    'óleo sobre tela',     '80 x 60 cm',      'bom',     'compra',  'Pintura do monólito ao entardecer.', 1, 5),
('MJS-0009', 'Moedas do Império',             'numismática','metal',               'diversos',        'regular', 'doação',  'Conjunto de moedas do período imperial.', 1, 1),
('MJS-0010', 'Máquina de costura Singer',     'utensílio',  'ferro e madeira',     '90 x 50 x 80 cm', 'bom',     'doação',  'Máquina de costura de pedal. Exposta na mostra de ofícios do Mercado.', 9, 6),
('MJS-0011', 'Crucifixo de altar',            'escultura',  'madeira',             '70 x 35 cm',      'ruim',    'doação',  'Crucifixo que pertenceu a uma capela rural.', 6, 7),
('MJS-0012', 'Bilhete de passagem RVC',       'documento',  'papel',               '6 x 3 cm',        'regular', 'doação',  'Bilhete da Rede de Viação Cearense.', 4, NULL);

-- ---------------------------------------------------------------------
-- MIDIAS (cada uma ligada a uma obra OU a um local)
-- ---------------------------------------------------------------------
INSERT INTO midia (tipo, arquivo, creditos, licenca, id_obra, id_local) VALUES
('foto',  'midias/obra_0001_frente.jpg',      'Adriel Roque',       'CC BY 4.0',    1,    NULL),
('foto',  'midias/obra_0003_detalhe.jpg',     'Adriel Roque',       'CC BY 4.0',    3,    NULL),
('audio', 'midias/obra_0004_relato.mp3',      'Museu Jacinto de Souza', 'CC BY-NC 4.0', 4, NULL),
('foto',  'midias/obra_0008.jpg',             'Antônia Benevides',  'Todos os direitos reservados', 8, NULL),
('video', 'midias/obra_0010_funcionamento.mp4','Raul Ycaro',        'CC BY 4.0',    10,   NULL),
('foto',  'midias/local_cedro_1932.jpg',      'Acervo DNOCS',       'domínio público', NULL, 2),
('foto',  'midias/local_estacao_1960.jpg',    'Raimundo Cavalcante','CC BY-NC 4.0', NULL, 4),
('audio', 'midias/local_cine_lembrancas.mp3', 'Maria do Socorro Lima', 'CC BY 4.0', NULL, 8),
('foto',  'midias/local_cine_fachada.jpg',    'Raimundo Cavalcante','CC BY-NC 4.0', NULL, 8),
('video', 'midias/local_santuario_drone.mp4', 'Adriel Roque',       'CC BY 4.0',    NULL, 7);

-- ---------------------------------------------------------------------
-- RELATOS (todo relato é sobre uma obra; toda obra tem pelo menos 1)
-- Todos entram pendentes; depois parte é moderada.
-- ---------------------------------------------------------------------
INSERT INTO relato (titulo, texto, tipo, id_colaborador, id_obra, data_envio) VALUES
('Sobre o ferro de brasa',      'Na casa da minha avó ainda tem um igual a esse, ela usava até os anos 70.', 'memoria', 7, 4, '2026-09-05 09:02'),
('Data errada na legenda',      'Acho que a foto da praça é do fim dos anos 70, não dos 80. Dá para ver o coreto antigo.', 'correcao', 8, 6, '2026-09-12 14:00'),
('A renda da Dona Mocinha',     'Aprendi a fazer renda de bilro com a Dona Mocinha quando era menina.', 'memoria', 9, 3, '2026-10-01 08:30'),
('O trem das cinco',            'Meu avô trabalhou na estação e acendia lampiões como esse quando o trem das cinco chegava.', 'memoria', 6, 5, '2026-09-03 18:40'),
('Cheia de 1974',               'Lembro do açude sangrando e de todo mundo indo ver a água passar, igual na foto.', 'historia', 9, 7, '2026-09-10 16:20'),
('Viagem para Fortaleza',       'Meu pai guardava um bilhete desses da primeira viagem que fez de trem para Fortaleza.', 'memoria', 5, 12, '2026-10-05 07:50'),
('A capela do Sítio Riacho',    'Esse crucifixo ficava na capela do Sítio Riacho, onde rezavam o terço todo sábado.', 'historia', 12, 11, '2026-09-20 17:30'),
('Novena de São José',          'Na novena de março a imagem de São José saía em procissão pela rua da Matriz.', 'memoria', 5, 1, '2026-09-01 10:15'),
('O oratório da bisavó',        'Minha bisavó tinha um oratório assim no quarto, sempre com uma vela acesa.', 'memoria', 11, 2, '2026-10-12 21:05'),
('Propaganda',                  'Visite minha loja!!!', 'curiosidade', 11, 8, '2026-09-15 11:11'),
('Moeda de 1868',               'Uma dessas moedas é igual à que meu tio achou cavando o quintal no Campo Velho.', 'curiosidade', 6, 9, '2026-09-18 15:40'),
('A costureira da rua',         'Dona Zefinha costurava os vestidos de festa do bairro inteiro numa Singer dessas.', 'memoria', 7, 10, '2026-10-20 19:45'),
('Entardecer no monólito',      'A pintura lembra o pôr do sol visto da estrada do Cedro, quando a pedra fica laranja.', 'memoria', 12, 8, '2026-09-25 18:10'),
('teste',                       'asdf', 'curiosidade', 8, 1, '2026-09-26 09:00');

-- Moderação feita por curadores (ids 3 e 4)
UPDATE relato SET status = 'aprovado', id_curador = 4, data_moderacao = '2026-09-06 15:30' WHERE id_relato = 1;
UPDATE relato SET status = 'aprovado', id_curador = 3, data_moderacao = '2026-09-13 17:00',
       justificativa = 'Correção encaminhada para revisão da legenda.' WHERE id_relato = 2;
UPDATE relato SET status = 'aprovado', id_curador = 3, data_moderacao = '2026-09-04 10:00' WHERE id_relato = 4;
UPDATE relato SET status = 'aprovado', id_curador = 4, data_moderacao = '2026-09-11 08:00' WHERE id_relato = 5;
UPDATE relato SET status = 'aprovado', id_curador = 4, data_moderacao = '2026-09-21 09:00' WHERE id_relato = 7;
UPDATE relato SET status = 'aprovado', id_curador = 3, data_moderacao = '2026-09-02 09:00' WHERE id_relato = 8;
UPDATE relato SET status = 'rejeitado', id_curador = 4, data_moderacao = '2026-09-15 13:00',
       justificativa = 'Conteúdo publicitário, fora do objetivo do acervo.' WHERE id_relato = 10;
UPDATE relato SET status = 'aprovado', id_curador = 3, data_moderacao = '2026-09-19 10:30' WHERE id_relato = 11;
UPDATE relato SET status = 'aprovado', id_curador = 4, data_moderacao = '2026-09-26 08:15' WHERE id_relato = 13;
UPDATE relato SET status = 'rejeitado', id_curador = 3, data_moderacao = '2026-09-26 11:00',
       justificativa = 'Texto sem conteúdo relacionado à obra.' WHERE id_relato = 14;
-- relatos 3, 6, 9 e 12 continuam pendentes

COMMIT;

-- Ajusta as sequências (caso algum id tenha sido informado manualmente)
SELECT setval(pg_get_serial_sequence('usuario',  'id_usuario'),  (SELECT max(id_usuario)  FROM usuario));
SELECT setval(pg_get_serial_sequence('local',    'id_local'),    (SELECT max(id_local)    FROM local));
SELECT setval(pg_get_serial_sequence('panorama', 'id_panorama'), (SELECT max(id_panorama) FROM panorama));
SELECT setval(pg_get_serial_sequence('roteiro',  'id_roteiro'),  (SELECT max(id_roteiro)  FROM roteiro));
SELECT setval(pg_get_serial_sequence('autor',    'id_autor'),    (SELECT max(id_autor)    FROM autor));
SELECT setval(pg_get_serial_sequence('obra',     'id_obra'),     (SELECT max(id_obra)     FROM obra));
SELECT setval(pg_get_serial_sequence('midia',    'id_midia'),    (SELECT max(id_midia)    FROM midia));
SELECT setval(pg_get_serial_sequence('relato',   'id_relato'),   (SELECT max(id_relato)   FROM relato));
