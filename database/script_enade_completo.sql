-- ============================================================================
-- PROJETO ENADE ANALYTICS - SCRIPT COMPLETO (MYSQL 8.0)
-- Arquitetura: OLTP (3FN) + Data Warehouse (Star Schema) + ETL SQL
-- ============================================================================

DROP DATABASE IF EXISTS enade_oltp;
DROP DATABASE IF EXISTS enade_dw;

-- ============================================================================
-- 1. BANCO TRANSACIONAL (OLTP - 3ª FORMA NORMAL)
-- ============================================================================
CREATE DATABASE enade_oltp CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE enade_oltp;

CREATE TABLE curso (
    id_curso INT AUTO_INCREMENT PRIMARY KEY,
    nome_curso VARCHAR(100) NOT NULL,
    modalidade VARCHAR(30) NOT NULL
);

CREATE TABLE aluno (
    id_aluno INT AUTO_INCREMENT PRIMARY KEY,
    ra_anonimizado VARCHAR(20) NOT NULL UNIQUE,
    genero VARCHAR(20) NOT NULL,
    faixa_etaria VARCHAR(20) NOT NULL,
    turno VARCHAR(20) NOT NULL,
    id_curso INT NOT NULL,
    FOREIGN KEY (id_curso) REFERENCES curso(id_curso)
);

CREATE TABLE tema (
    id_tema INT AUTO_INCREMENT PRIMARY KEY,
    nome_tema VARCHAR(100) NOT NULL,
    area_conhecimento VARCHAR(50) NOT NULL
);

CREATE TABLE questao (
    id_questao INT PRIMARY KEY,
    enunciado_resumido VARCHAR(150) NOT NULL,
    gabarito CHAR(1) NOT NULL,
    nivel_dificuldade VARCHAR(20) NOT NULL,
    id_tema INT NOT NULL,
    FOREIGN KEY (id_tema) REFERENCES tema(id_tema)
);

CREATE TABLE aplicacao_simulado (
    id_aplicacao INT AUTO_INCREMENT PRIMARY KEY,
    id_aluno INT NOT NULL,
    data_aplicacao DATE NOT NULL,
    tempo_total_minutos INT NOT NULL,
    FOREIGN KEY (id_aluno) REFERENCES aluno(id_aluno)
);

CREATE TABLE resposta_aluno (
    id_resposta INT AUTO_INCREMENT PRIMARY KEY,
    id_aplicacao INT NOT NULL,
    id_questao INT NOT NULL,
    alternativa_marcada CHAR(1) NOT NULL,
    acertou TINYINT(1) NOT NULL,
    tempo_segundos INT NOT NULL,
    FOREIGN KEY (id_aplicacao) REFERENCES aplicacao_simulado(id_aplicacao),
    FOREIGN KEY (id_questao) REFERENCES questao(id_questao)
);

-- ============================================================================
-- 2. POPULANDO DADOS MESTRES (CURSOS, 12 TEMAS, 24 QUESTÕES E 35 ALUNOS)
-- ============================================================================
INSERT INTO curso (nome_curso, modalidade) VALUES
('Sistemas de Informação', 'Presencial'),
('Análise e Desenvolvimento de Sistemas', 'EAD'),
('Ciência da Computação', 'Presencial');

INSERT INTO tema (nome_tema, area_conhecimento) VALUES
('Ética, Cidadania e Sociedade', 'Formação Geral'),
('Sustentabilidade e Meio Ambiente', 'Formação Geral'),
('Interpretação e Lógica', 'Formação Geral'),
('Engenharia de Software e Ágil', 'Componente Específico'),
('Banco de Dados e SQL', 'Componente Específico'),
('Business Intelligence e DW', 'Componente Específico'),
('Redes de Computadores', 'Componente Específico'),
('Segurança da Informação', 'Componente Específico'),
('Estruturas de Dados e Algoritmos', 'Componente Específico'),
('Programação Orientada a Objetos', 'Componente Específico'),
('Sistemas Operacionais', 'Componente Específico'),
('Governança de TI e Gestão', 'Componente Específico');

INSERT INTO questao (id_questao, enunciado_resumido, gabarito, nivel_dificuldade, id_tema) VALUES
(1,  'Direitos humanos e inclusão digital', 'A', 'Fácil', 1),
(2,  'Responsabilidade social corporativa', 'C', 'Médio', 1),
(3,  'TI Verde e descarte eletrônico', 'B', 'Fácil', 2),
(4,  'Impactos ambientais de Data Centers', 'D', 'Médio', 2),
(5,  'Lógica proposicional e inferência', 'E', 'Médio', 3),
(6,  'Análise crítica de indicadores sociais', 'A', 'Difícil', 3),
(7,  'Cerimônias e papéis no Scrum', 'B', 'Fácil', 4),
(8,  'Requisitos funcionais e testes unitários', 'C', 'Médio', 4),
(9,  'Normalização até a 3ª Forma Normal', 'D', 'Médio', 5),
(10, 'Consultas SQL com JOIN e GROUP BY', 'A', 'Difícil', 5),
(11, 'Modelagem Dimensional Star Schema', 'E', 'Médio', 6),
(12, 'Processos de ETL e granularidade', 'B', 'Difícil', 6),
(13, 'Modelo OSI e protocolos TCP/IP', 'C', 'Fácil', 7),
(14, 'Endereçamento IPv4 e sub-redes', 'D', 'Difícil', 7),
(15, 'Criptografia simétrica e assimétrica', 'A', 'Médio', 8),
(16, 'Conformidade com a LGPD', 'E', 'Fácil', 8),
(17, 'Complexidade assintótica Big-O', 'B', 'Difícil', 9),
(18, 'Árvores binárias e tabelas hash', 'C', 'Médio', 9),
(19, 'Herança, polimorfismo e encapsulamento', 'D', 'Fácil', 10),
(20, 'Padrões de projeto GoF', 'A', 'Difícil', 10),
(21, 'Gerenciamento de processos e threads', 'E', 'Médio', 11),
(22, 'Paginação e memória virtual', 'B', 'Difícil', 11),
(23, 'Frameworks COBIT e ITIL v4', 'C', 'Médio', 12),
(24, 'Gestão de riscos e continuidade de negócios', 'D', 'Médio', 12);

-- Geração automatizada dos 35 alunos, 35 aplicações e 840 respostas (35 x 24)
DELIMITER $$
CREATE PROCEDURE sp_gerar_dados_enade()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE q INT DEFAULT 1;
    DECLARE v_genero VARCHAR(20);
    DECLARE v_faixa VARCHAR(20);
    DECLARE v_turno VARCHAR(20);
    DECLARE v_curso INT;
    DECLARE v_data DATE;
    DECLARE v_gabarito CHAR(1);
    DECLARE v_marcada CHAR(1);
    DECLARE v_acertou TINYINT(1);
    DECLARE v_tempo INT;
    DECLARE v_prob_acerto DECIMAL(3,2);

    WHILE i <= 35 DO
        SET v_genero = ELT((i % 2) + 1, 'Feminino', 'Masculino');
        SET v_faixa  = ELT((i % 3) + 1, '18 a 22 anos', '23 a 27 anos', '28 anos ou mais');
        SET v_turno  = ELT((i % 2) + 1, 'Noturno', 'Matutino');
        SET v_curso  = (i % 3) + 1;
        SET v_data   = DATE_ADD('2026-10-01', INTERVAL (i % 15) DAY);

        INSERT INTO aluno (ra_anonimizado, genero, faixa_etaria, turno, id_curso)
        VALUES (CONCAT('RA2026', LPAD(i, 3, '0')), v_genero, v_faixa, v_turno, v_curso);

        INSERT INTO aplicacao_simulado (id_aluno, data_aplicacao, tempo_total_minutos)
        VALUES (i, v_data, 95 + (i % 45));

        SET q = 1;
        WHILE q <= 24 DO
            SELECT gabarito,
                   CASE nivel_dificuldade
                       WHEN 'Fácil'   THEN 0.78
                       WHEN 'Médio'   THEN 0.58
                       WHEN 'Difícil' THEN 0.38
                   END
            INTO v_gabarito, v_prob_acerto
            FROM questao WHERE id_questao = q;

            IF RAND() <= v_prob_acerto THEN
                SET v_marcada = v_gabarito;
                SET v_acertou = 1;
            ELSE
                SET v_marcada = CASE v_gabarito
                    WHEN 'A' THEN 'B'
                    WHEN 'B' THEN 'C'
                    WHEN 'C' THEN 'D'
                    WHEN 'D' THEN 'E'
                    ELSE 'A'
                END;
                SET v_acertou = 0;
            END IF;

            SET v_tempo = 90 + FLOOR(RAND() * 180);

            INSERT INTO resposta_aluno (id_aplicacao, id_questao, alternativa_marcada, acertou, tempo_segundos)
            VALUES (i, q, v_marcada, v_acertou, v_tempo);

            SET q = q + 1;
        END WHILE;

        SET i = i + 1;
    END WHILE;
END$$
DELIMITER ;

CALL sp_gerar_dados_enade();
DROP PROCEDURE sp_gerar_dados_enade;

-- ============================================================================
-- 3. DATA WAREHOUSE (DW - MODELAGEM DIMENSIONAL STAR SCHEMA)
-- ============================================================================
CREATE DATABASE enade_dw CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE enade_dw;

CREATE TABLE dim_aluno (
    sk_aluno INT AUTO_INCREMENT PRIMARY KEY,
    id_aluno_origem INT NOT NULL,
    ra_anonimizado VARCHAR(20) NOT NULL,
    genero VARCHAR(20) NOT NULL,
    faixa_etaria VARCHAR(20) NOT NULL,
    turno VARCHAR(20) NOT NULL
);

CREATE TABLE dim_curso (
    sk_curso INT AUTO_INCREMENT PRIMARY KEY,
    id_curso_origem INT NOT NULL,
    nome_curso VARCHAR(100) NOT NULL,
    modalidade VARCHAR(30) NOT NULL
);

CREATE TABLE dim_questao (
    sk_questao INT AUTO_INCREMENT PRIMARY KEY,
    id_questao_origem INT NOT NULL,
    numero_questao INT NOT NULL,
    enunciado_resumido VARCHAR(150) NOT NULL,
    nivel_dificuldade VARCHAR(20) NOT NULL,
    nome_tema VARCHAR(100) NOT NULL,
    area_conhecimento VARCHAR(50) NOT NULL
);

CREATE TABLE dim_tempo (
    sk_tempo INT PRIMARY KEY,
    data_completa DATE NOT NULL,
    dia INT NOT NULL,
    mes INT NOT NULL,
    nome_mes VARCHAR(20) NOT NULL,
    trimestre INT NOT NULL,
    ano INT NOT NULL
);

CREATE TABLE fato_desempenho_simulado (
    sk_fato BIGINT AUTO_INCREMENT PRIMARY KEY,
    sk_aluno INT NOT NULL,
    sk_curso INT NOT NULL,
    sk_questao INT NOT NULL,
    sk_tempo INT NOT NULL,
    qtd_respondida INT NOT NULL DEFAULT 1,
    qtd_acerto INT NOT NULL,
    tempo_resposta_segundos INT NOT NULL,
    FOREIGN KEY (sk_aluno) REFERENCES dim_aluno(sk_aluno),
    FOREIGN KEY (sk_curso) REFERENCES dim_curso(sk_curso),
    FOREIGN KEY (sk_questao) REFERENCES dim_questao(sk_questao),
    FOREIGN KEY (sk_tempo) REFERENCES dim_tempo(sk_tempo)
);

-- ============================================================================
-- 4. CARGA ETL (DO AMBIENTE OLTP PARA O DATA WAREHOUSE)
-- ============================================================================
INSERT INTO dim_aluno (id_aluno_origem, ra_anonimizado, genero, faixa_etaria, turno)
SELECT id_aluno, ra_anonimizado, genero, faixa_etaria, turno
FROM enade_oltp.aluno;

INSERT INTO dim_curso (id_curso_origem, nome_curso, modalidade)
SELECT id_curso, nome_curso, modalidade
FROM enade_oltp.curso;

INSERT INTO dim_questao (id_questao_origem, numero_questao, enunciado_resumido, nivel_dificuldade, nome_tema, area_conhecimento)
SELECT q.id_questao, q.id_questao, q.enunciado_resumido, q.nivel_dificuldade, t.nome_tema, t.area_conhecimento
FROM enade_oltp.questao q
JOIN enade_oltp.tema t ON q.id_tema = t.id_tema;

INSERT INTO dim_tempo (sk_tempo, data_completa, dia, mes, nome_mes, trimestre, ano)
SELECT DISTINCT
    DATE_FORMAT(data_aplicacao, '%Y%m%d') + 0,
    data_aplicacao,
    DAY(data_aplicacao),
    MONTH(data_aplicacao),
    CASE MONTH(data_aplicacao)
        WHEN 10 THEN 'Outubro'
        WHEN 11 THEN 'Novembro'
        ELSE 'Outros'
    END,
    QUARTER(data_aplicacao),
    YEAR(data_aplicacao)
FROM enade_oltp.aplicacao_simulado;

INSERT INTO fato_desempenho_simulado (sk_aluno, sk_curso, sk_questao, sk_tempo, qtd_respondida, qtd_acerto, tempo_resposta_segundos)
SELECT
    da.sk_aluno,
    dc.sk_curso,
    dq.sk_questao,
    DATE_FORMAT(ap.data_aplicacao, '%Y%m%d') + 0,
    1,
    r.acertou,
    r.tempo_segundos
FROM enade_oltp.resposta_aluno r
JOIN enade_oltp.aplicacao_simulado ap ON r.id_aplicacao = ap.id_aplicacao
JOIN enade_oltp.aluno al ON ap.id_aluno = al.id_aluno
JOIN dim_aluno da ON al.id_aluno = da.id_aluno_origem
JOIN dim_curso dc ON al.id_curso = dc.id_curso_origem
JOIN dim_questao dq ON r.id_questao = dq.id_questao_origem;

-- Validação rápida (deve retornar 840 registros na tabela fato)
SELECT COUNT(*) AS total_respostas_dw FROM fato_desempenho_simulado;