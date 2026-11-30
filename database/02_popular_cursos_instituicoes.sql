USE enade_dw;

SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE fato_desempenho_simulado;
TRUNCATE TABLE dim_aluno;
SET FOREIGN_KEY_CHECKS = 1;

DROP PROCEDURE IF EXISTS sp_popular_enade_cursos;

DELIMITER $$
CREATE PROCEDURE sp_popular_enade_cursos()
BEGIN
    DECLARE v_curso INT DEFAULT 1;
    DECLARE v_qtd_alunos INT DEFAULT 0;
    DECLARE v_i INT DEFAULT 1;
    DECLARE v_id_origem INT DEFAULT 1000;
    DECLARE v_sk_aluno INT;
    DECLARE v_genero VARCHAR(20);
    DECLARE v_faixa VARCHAR(30);
    DECLARE v_turno VARCHAR(20);
    DECLARE v_prob_acerto DECIMAL(4,2);
    DECLARE v_q INT;
    DECLARE v_total_q INT;
    DECLARE v_sk_questao INT;
    DECLARE v_sk_tempo INT;
    DECLARE v_acerto INT;
    DECLARE v_tempo_seg INT;

    -- Loop pelos 8 cursos cadastrados em dim_curso
    WHILE v_curso <= 8 DO
        -- Define quantidade de alunos e taxa base de acerto por curso
        CASE v_curso
            WHEN 2 THEN SET v_qtd_alunos = 50; SET v_prob_acerto = 0.64; -- IFPR Pinhais: GTI
            WHEN 1 THEN SET v_qtd_alunos = 26; SET v_prob_acerto = 0.61; -- IFPR Pinhais: Ciência da Computação
            WHEN 3 THEN SET v_qtd_alunos = 22; SET v_prob_acerto = 0.68; -- UFPR: Ciência da Computação
            WHEN 4 THEN SET v_qtd_alunos = 18; SET v_prob_acerto = 0.62; -- UFPR: TADS
            WHEN 5 THEN SET v_qtd_alunos = 14; SET v_prob_acerto = 0.66; -- UFPR: Informática Biomédica
            WHEN 6 THEN SET v_qtd_alunos = 20; SET v_prob_acerto = 0.65; -- UTFPR: Sistemas de Informação
            WHEN 7 THEN SET v_qtd_alunos = 15; SET v_prob_acerto = 0.59; -- PUCPR: Sistemas de Informação
            WHEN 8 THEN SET v_qtd_alunos = 11; SET v_prob_acerto = 0.60; -- PUCPR: Ciência da Computação
        END CASE;

        SET v_i = 1;
        WHILE v_i <= v_qtd_alunos DO
            SET v_id_origem = v_id_origem + 1;

            -- Distribuição realista de gênero
            SET v_genero = ELT(1 + FLOOR(RAND() * 3), 'Masculino', 'Feminino', 'Outro');
            IF RAND() < 0.94 THEN
                SET v_genero = ELT(1 + FLOOR(RAND() * 2), 'Masculino', 'Feminino');
            END IF;

            -- Distribuição de faixa etária
            SET v_faixa = ELT(1 + FLOOR(RAND() * 4), '18 a 21 anos', '22 a 25 anos', '26 a 30 anos', 'Acima de 30 anos');

            -- Turno predominante por tipo de curso
            IF v_curso IN (2, 4, 6, 7) THEN
                SET v_turno = IF(RAND() < 0.75, 'Noturno', 'Matutino');
            ELSE
                SET v_turno = ELT(1 + FLOOR(RAND() * 3), 'Matutino', 'Integral', 'Noturno');
            END IF;

            INSERT INTO dim_aluno (id_aluno_origem, ra_anonimizado, genero, faixa_etaria, turno)
            VALUES (
                v_id_origem,
                CONCAT('RA', LPAD(v_id_origem, 6, '0')),
                v_genero,
                v_faixa,
                v_turno
            );

            SET v_sk_aluno = LAST_INSERT_ID();

            -- Cada aluno responde entre 15 e 24 questões das 24 existentes
            SET v_total_q = 15 + FLOOR(RAND() * 10);
            SET v_q = 1;

            -- Sorteia uma data do simulado entre os 15 registros de dim_tempo
            SELECT sk_tempo INTO v_sk_tempo FROM dim_tempo ORDER BY RAND() LIMIT 1;

            WHILE v_q <= v_total_q DO
                SELECT sk_questao INTO v_sk_questao FROM dim_questao ORDER BY RAND() LIMIT 1;

                -- Calcula acerto com pequena variação individual por aluno
                SET v_acerto = IF(RAND() < (v_prob_acerto + (RAND() * 0.16 - 0.08)), 1, 0);

                -- Tempo de resposta entre 60s e 300s (1 a 5 min)
                SET v_tempo_seg = 60 + FLOOR(RAND() * 241);

                INSERT INTO fato_desempenho_simulado (
                    sk_aluno, sk_curso, sk_questao, sk_tempo,
                    qtd_respondida, qtd_acerto, tempo_resposta_segundos
                ) VALUES (
                    v_sk_aluno, v_curso, v_sk_questao, v_sk_tempo,
                    1, v_acerto, v_tempo_seg
                );

                SET v_q = v_q + 1;
            END WHILE;

            SET v_i = v_i + 1;
        END WHILE;

        SET v_curso = v_curso + 1;
    END WHILE;
END$$
DELIMITER ;

CALL sp_popular_enade_cursos();
DROP PROCEDURE IF EXISTS sp_popular_enade_cursos;

-- Conferência da distribuição de alunos e questões por Instituição e Curso
SELECT 
    c.instituicao,
    c.nome_curso,
    COUNT(DISTINCT f.sk_aluno) AS qtd_alunos,
    COUNT(f.sk_fato) AS total_questoes,
    ROUND(SUM(f.qtd_acerto) / SUM(f.qtd_respondida) * 100, 2) AS taxa_acerto_pct
FROM fato_desempenho_simulado f
JOIN dim_curso c ON f.sk_curso = c.sk_curso
GROUP BY c.instituicao, c.nome_curso
ORDER BY c.instituicao, qtd_alunos DESC;