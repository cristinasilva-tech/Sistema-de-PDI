-- =====================================================================
-- Dados mockados realistas (mesmos personagens do protótipo)
-- Datas relativas a current_date para que atrasos e marcos façam sentido.
-- Rodar após schema.sql, com um usuário que ignore RLS (dono das tabelas).
-- =====================================================================
BEGIN;

INSERT INTO area (id, nome) VALUES
 ('10000000-0000-0000-0000-000000000001','Tecnologia'),
 ('10000000-0000-0000-0000-000000000002','Comercial'),
 ('10000000-0000-0000-0000-000000000003','Operações'),
 ('10000000-0000-0000-0000-000000000004','Pessoas');

-- Liderança e RH
INSERT INTO usuario (id, sso_subject, nome, email, cargo, area_id, gestor_id, papel) VALUES
 ('20000000-0000-0000-0000-000000000101','sso|g1','Carlos Mendes','carlos.mendes@empresa.exemplo','Gerente de Engenharia','10000000-0000-0000-0000-000000000001',NULL,'gestor'),
 ('20000000-0000-0000-0000-000000000102','sso|g2','Patrícia Alves','patricia.alves@empresa.exemplo','Gerente Comercial','10000000-0000-0000-0000-000000000002',NULL,'gestor'),
 ('20000000-0000-0000-0000-000000000103','sso|g3','Rafael Costa','rafael.costa@empresa.exemplo','Gerente de Operações','10000000-0000-0000-0000-000000000003',NULL,'gestor'),
 ('20000000-0000-0000-0000-000000000201','sso|r1','Renata Oliveira','renata.oliveira@empresa.exemplo','Business Partner de RH','10000000-0000-0000-0000-000000000004',NULL,'rh');

-- Colaboradores
INSERT INTO usuario (id, sso_subject, nome, email, cargo, area_id, gestor_id, papel) VALUES
 ('20000000-0000-0000-0000-000000000001','sso|u1','Ana Beatriz Souza','ana.souza@empresa.exemplo','Analista de Dados Pleno','10000000-0000-0000-0000-000000000001','20000000-0000-0000-0000-000000000101','colaborador'),
 ('20000000-0000-0000-0000-000000000002','sso|u2','Bruno Lima','bruno.lima@empresa.exemplo','Desenvolvedor Back-end Sênior','10000000-0000-0000-0000-000000000001','20000000-0000-0000-0000-000000000101','colaborador'),
 ('20000000-0000-0000-0000-000000000003','sso|u3','Camila Rocha','camila.rocha@empresa.exemplo','Designer de Produto Pleno','10000000-0000-0000-0000-000000000001','20000000-0000-0000-0000-000000000101','colaborador'),
 ('20000000-0000-0000-0000-000000000004','sso|u4','Diego Martins','diego.martins@empresa.exemplo','Executivo de Contas','10000000-0000-0000-0000-000000000002','20000000-0000-0000-0000-000000000102','colaborador'),
 ('20000000-0000-0000-0000-000000000005','sso|u5','Eduarda Nunes','eduarda.nunes@empresa.exemplo','Analista de Customer Success','10000000-0000-0000-0000-000000000002','20000000-0000-0000-0000-000000000102','colaborador'),
 ('20000000-0000-0000-0000-000000000006','sso|u6','Felipe Araújo','felipe.araujo@empresa.exemplo','Coordenador de Logística','10000000-0000-0000-0000-000000000003','20000000-0000-0000-0000-000000000103','colaborador'),
 ('20000000-0000-0000-0000-000000000007','sso|u7','Gabriela Torres','gabriela.torres@empresa.exemplo','Analista de Processos Júnior','10000000-0000-0000-0000-000000000003','20000000-0000-0000-0000-000000000103','colaborador'),
 ('20000000-0000-0000-0000-000000000008','sso|u8','Henrique Prado','henrique.prado@empresa.exemplo','Analista de Qualidade','10000000-0000-0000-0000-000000000003','20000000-0000-0000-0000-000000000103','colaborador'),
 ('20000000-0000-0000-0000-000000000009','sso|u9','Isabela Freitas','isabela.freitas@empresa.exemplo','Analista de Inteligência Comercial','10000000-0000-0000-0000-000000000002','20000000-0000-0000-0000-000000000102','colaborador'),
 ('20000000-0000-0000-0000-000000000010','sso|u10','Júlia Campos','julia.campos@empresa.exemplo','Analista de Recrutamento','10000000-0000-0000-0000-000000000004','20000000-0000-0000-0000-000000000201','colaborador');

INSERT INTO ciclo (id, nome, inicio, fim) VALUES
 ('30000000-0000-0000-0000-000000000001','Ciclo anterior', current_date - 530, current_date - 166),
 ('30000000-0000-0000-0000-000000000002','Ciclo atual',    current_date - 165, current_date + 200);

INSERT INTO competencia (id, nome, categoria, descricao, ativa, criado_por) VALUES
 ('40000000-0000-0000-0000-000000000001','Comunicação executiva','comportamental','Sintetizar e apresentar informações para a liderança com clareza e foco em decisão.',true,'20000000-0000-0000-0000-000000000201'),
 ('40000000-0000-0000-0000-000000000002','Gestão de stakeholders','comportamental','Mapear interesses, negociar escopo e manter alinhamento com áreas parceiras.',true,'20000000-0000-0000-0000-000000000201'),
 ('40000000-0000-0000-0000-000000000003','Engenharia e modelagem de dados','tecnica','Projetar modelos de dados confiáveis, versionados e documentados.',true,'20000000-0000-0000-0000-000000000201'),
 ('40000000-0000-0000-0000-000000000004','Liderança de pessoas','lideranca','Dar direção, delegar, acompanhar e desenvolver pessoas do time.',true,'20000000-0000-0000-0000-000000000201'),
 ('40000000-0000-0000-0000-000000000005','Arquitetura de software','tecnica','Tomar decisões de arquitetura com análise de trade-offs registrada em ADRs.',true,'20000000-0000-0000-0000-000000000201'),
 ('40000000-0000-0000-0000-000000000006','Visão de produto','negocio','Conectar problemas de usuários a resultados de negócio e priorizar com evidências.',true,'20000000-0000-0000-0000-000000000201'),
 ('40000000-0000-0000-0000-000000000007','Negociação','negocio','Conduzir negociações complexas preservando margem e relacionamento.',true,'20000000-0000-0000-0000-000000000201'),
 ('40000000-0000-0000-0000-000000000008','Orientação a dados','tecnica','Usar dados para diagnosticar problemas e embasar decisões.',true,'20000000-0000-0000-0000-000000000201'),
 ('40000000-0000-0000-0000-000000000009','Gestão do tempo e priorização','comportamental','Organizar agenda e entregas com base em impacto e urgência.',true,'20000000-0000-0000-0000-000000000201'),
 ('40000000-0000-0000-0000-000000000010','Resolução de problemas complexos','comportamental','Estruturar problemas, levantar hipóteses e testar soluções.',true,'20000000-0000-0000-0000-000000000201'),
 ('40000000-0000-0000-0000-000000000011','Feedback e desenvolvimento de pessoas','lideranca','Dar e receber feedback específico, frequente e acionável.',true,'20000000-0000-0000-0000-000000000201'),
 ('40000000-0000-0000-0000-000000000012','Inglês para negócios','tecnica','Conduzir reuniões e escrever documentos em inglês.',false,'20000000-0000-0000-0000-000000000201');

INSERT INTO pergunta_reflexao (texto, ordem) VALUES
 ('O que você consegue fazer hoje que não conseguia no início do ciclo?',1),
 ('Qual é a evidência mais forte do seu progresso até aqui?',2),
 ('O que está travando e que apoio você precisa?',3),
 ('O que vamos ajustar até o próximo marco?',4);

-- ---------- PDI da Ana (ativo, com 1 ação atrasada e 1 marco registrado) ----------
INSERT INTO pdi (id, colaborador_id, gestor_id, ciclo_id, cargo, area_id, objetivo_carreira, status, enviado_em, aprovado_em, aprovado_por) VALUES
 ('50000000-0000-0000-0000-000000000001','20000000-0000-0000-0000-000000000001','20000000-0000-0000-0000-000000000101','30000000-0000-0000-0000-000000000002',
  'Analista de Dados Pleno','10000000-0000-0000-0000-000000000001',
  'Evoluir para Analista de Dados Sênior em até 18 meses, liderando análises de ponta a ponta para a área Comercial.',
  'ativo', now() - interval '167 days', now() - interval '163 days','20000000-0000-0000-0000-000000000101');

INSERT INTO pdi_competencia (id, pdi_id, competencia_id, justificativa, ordem) VALUES
 ('60000000-0000-0000-0000-000000000001','50000000-0000-0000-0000-000000000001','40000000-0000-0000-0000-000000000001','No último ciclo, 2 apresentações para a diretoria precisaram ser refeitas por excesso de detalhe técnico.',1),
 ('60000000-0000-0000-0000-000000000002','50000000-0000-0000-0000-000000000001','40000000-0000-0000-0000-000000000002','As demandas de dados chegam sem priorização de 3 áreas clientes e o lead time passou de 18 dias úteis.',2),
 ('60000000-0000-0000-0000-000000000003','50000000-0000-0000-0000-000000000001','40000000-0000-0000-0000-000000000003','A receita ainda é calculada em 4 planilhas manuais; modelar essa camada é requisito para a posição sênior.',3);

INSERT INTO acao (id, pdi_competencia_id, tipo, descricao, indicador_evidencia, apoio_necessario, responsavel_id, prazo, percentual, progresso_atualizado_em) VALUES
 ('70000000-0000-0000-0000-000000000001','60000000-0000-0000-0000-000000000001','pratica_70','Apresentar o resultado mensal de churn no comitê comercial, em até 10 minutos e 5 slides','3 apresentações realizadas com nota ≥ 4/5 no formulário de feedback do comitê','Revisão do roteiro com o gestor 2 dias antes','20000000-0000-0000-0000-000000000101', current_date + 45, 34, now() - interval '6 days'),
 ('70000000-0000-0000-0000-000000000002','60000000-0000-0000-0000-000000000001','mentoria_20','Fazer 4 sessões quinzenais de mentoria sobre storytelling com dados com a gerente comercial','4 sessões registradas, cada uma com 1 aprendizado aplicado em uma entrega real','Agenda reservada da mentora','20000000-0000-0000-0000-000000000102', current_date - 10, 50, now() - interval '40 days'),
 ('70000000-0000-0000-0000-000000000003','60000000-0000-0000-0000-000000000001','estudo_10','Concluir o curso Storytelling com Dados (12h) e publicar um resumo de 1 página no wiki do time','Certificado emitido e link do resumo publicado','Licença do curso paga pela empresa','20000000-0000-0000-0000-000000000001', current_date - 60, 100, now() - interval '62 days'),
 ('70000000-0000-0000-0000-000000000004','60000000-0000-0000-0000-000000000002','pratica_70','Conduzir o ritual quinzenal de priorização de demandas de dados com Comercial, Operações e CS','Backlog priorizado publicado a cada 15 dias e lead time médio abaixo de 10 dias úteis','Patrocínio do gestor para convocar as áreas','20000000-0000-0000-0000-000000000101', current_date + 90, 40, now() - interval '12 days'),
 ('70000000-0000-0000-0000-000000000005','60000000-0000-0000-0000-000000000003','pratica_70','Modelar a camada de métricas de receita no dbt, substituindo as 4 planilhas manuais','Pull request aprovado em produção e 4 planilhas descontinuadas','Pareamento com Bruno Lima (2h por semana)','20000000-0000-0000-0000-000000000002', current_date + 120, 20, now() - interval '9 days');

INSERT INTO evidencia (acao_id, tipo, descricao, url, validada, validada_por, validada_em, criado_por) VALUES
 ('70000000-0000-0000-0000-000000000003','link','Resumo no wiki do time','https://wiki.empresa.exemplo/dados/storytelling',true,'20000000-0000-0000-0000-000000000101',now() - interval '60 days','20000000-0000-0000-0000-000000000001'),
 ('70000000-0000-0000-0000-000000000001','link','Formulário de feedback do comitê','https://forms.empresa.exemplo/comite-nov',false,NULL,NULL,'20000000-0000-0000-0000-000000000001');
INSERT INTO evidencia (acao_id, tipo, descricao, arquivo_chave, arquivo_nome, arquivo_bytes, validada, validada_por, validada_em, criado_por) VALUES
 ('70000000-0000-0000-0000-000000000003','anexo','Certificado do curso','pdi/50000000/certificado.pdf','certificado.pdf',182044,true,'20000000-0000-0000-0000-000000000101',now() - interval '60 days','20000000-0000-0000-0000-000000000001');

INSERT INTO marco (id, pdi_id, titulo, data_prevista, validado, validado_por, validado_em) VALUES
 ('80000000-0000-0000-0000-000000000001','50000000-0000-0000-0000-000000000001','Checkpoint trimestral 1', current_date - 74, true,'20000000-0000-0000-0000-000000000101', now() - interval '74 days'),
 ('80000000-0000-0000-0000-000000000002','50000000-0000-0000-0000-000000000001','Checkpoint trimestral 2', current_date + 17, false,NULL,NULL),
 ('80000000-0000-0000-0000-000000000003','50000000-0000-0000-0000-000000000001','Checkpoint trimestral 3', current_date + 108,false,NULL,NULL),
 ('80000000-0000-0000-0000-000000000004','50000000-0000-0000-0000-000000000001','Revisão final do ciclo',  current_date + 200,false,NULL,NULL);

INSERT INTO ata_one_on_one (marco_id, registrada_por, registrada_em, ata, encaminhamentos, respostas, hash_conteudo) VALUES
 ('80000000-0000-0000-0000-000000000001','20000000-0000-0000-0000-000000000101', now() - interval '74 days',
  'Ana concluiu o curso antes do prazo e publicou o resumo. Mentoria com Patrícia atrasou por agenda. Combinamos ensaio da primeira apresentação no comitê 2 dias antes.',
  'Carlos envia convite do ensaio; Ana remarca mentorias até 15/12.',
  '[{"ordem":1,"resposta":"Consigo montar a narrativa da análise antes de abrir o notebook."},{"ordem":2,"resposta":"O curso concluído e o resumo publicado no wiki."},{"ordem":3,"resposta":"A agenda da mentoria atrasou por conflito de calendário."},{"ordem":4,"resposta":"Remarcar 2 sessões de mentoria e começar o comitê em novembro."}]',
  encode(digest('ata-ana-marco-1','sha256'),'hex'));

-- ---------- PDI da Camila (em aprovação) ----------
INSERT INTO pdi (id, colaborador_id, gestor_id, ciclo_id, cargo, area_id, objetivo_carreira, status, enviado_em) VALUES
 ('50000000-0000-0000-0000-000000000003','20000000-0000-0000-0000-000000000003','20000000-0000-0000-0000-000000000101','30000000-0000-0000-0000-000000000002',
  'Designer de Produto Pleno','10000000-0000-0000-0000-000000000001',
  'Tornar-me Designer de Produto Sênior em 12 meses, liderando a descoberta de uma nova jornada de ponta a ponta.','em_aprovacao', now() - interval '3 days');
INSERT INTO pdi_competencia (id, pdi_id, competencia_id, justificativa) VALUES
 ('60000000-0000-0000-0000-000000000031','50000000-0000-0000-0000-000000000003','40000000-0000-0000-0000-000000000006','Hoje recebo problemas já definidos; preciso participar da descoberta e conectar design a métricas de negócio.');
INSERT INTO acao (pdi_competencia_id, tipo, descricao, indicador_evidencia, apoio_necessario, responsavel_id, prazo) VALUES
 ('60000000-0000-0000-0000-000000000031','pratica_70','Conduzir a descoberta da jornada de renegociação de dívidas com 8 entrevistas e 1 teste de usabilidade','Relatório de descoberta com 3 oportunidades priorizadas e aprovado pelo PM','Acesso à base de clientes via CS','20000000-0000-0000-0000-000000000101', current_date + 70);

-- ---------- PDI do Bruno (ativo e estagnado: sem atualização há 48+ dias) ----------
INSERT INTO pdi (id, colaborador_id, gestor_id, ciclo_id, cargo, area_id, objetivo_carreira, status, aprovado_em, aprovado_por) VALUES
 ('50000000-0000-0000-0000-000000000002','20000000-0000-0000-0000-000000000002','20000000-0000-0000-0000-000000000101','30000000-0000-0000-0000-000000000002',
  'Desenvolvedor Back-end Sênior','10000000-0000-0000-0000-000000000001',
  'Assumir a posição de Tech Lead do squad de Pagamentos no próximo ciclo, com até 5 pessoas no time.','ativo', now() - interval '150 days','20000000-0000-0000-0000-000000000101');
INSERT INTO pdi_competencia (id, pdi_id, competencia_id, justificativa) VALUES
 ('60000000-0000-0000-0000-000000000021','50000000-0000-0000-0000-000000000002','40000000-0000-0000-0000-000000000004','Vou assumir a liderança técnica do squad e ainda não conduzi 1:1s nem delegação formal.');
INSERT INTO acao (pdi_competencia_id, tipo, descricao, indicador_evidencia, responsavel_id, prazo, percentual, progresso_atualizado_em) VALUES
 ('60000000-0000-0000-0000-000000000021','pratica_70','Conduzir 1:1 quinzenais com 2 desenvolvedores júnior do squad durante 3 meses','12 1:1s registradas e um plano de desenvolvimento criado para cada júnior','20000000-0000-0000-0000-000000000101', current_date - 20, 40, now() - interval '48 days');

-- ---------- Histórico ----------
INSERT INTO historico_pdi (pdi_id, autor_id, evento, status_de, status_para, comentario, criado_em) VALUES
 ('50000000-0000-0000-0000-000000000001','20000000-0000-0000-0000-000000000001','enviado','rascunho','em_aprovacao',NULL, now() - interval '167 days'),
 ('50000000-0000-0000-0000-000000000001','20000000-0000-0000-0000-000000000101','aprovado','em_aprovacao','ativo','Boa escolha de competências; vamos priorizar o comitê comercial.', now() - interval '163 days'),
 ('50000000-0000-0000-0000-000000000003','20000000-0000-0000-0000-000000000003','enviado','rascunho','em_aprovacao',NULL, now() - interval '3 days');

COMMIT;
