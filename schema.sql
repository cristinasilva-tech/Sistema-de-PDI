-- =====================================================================
-- Sistema de PDI (Plano de Desenvolvimento Individual)
-- Banco: PostgreSQL 16
-- Convenções: snake_case, UUID como PK, timestamps em timestamptz (UTC)
-- LGPD: nenhum dado sensível (art. 5º, II) é modelado; acesso via RLS
-- =====================================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- ---------- Tipos enumerados ----------
CREATE TYPE papel_usuario   AS ENUM ('colaborador', 'gestor', 'rh');
CREATE TYPE status_pdi      AS ENUM ('rascunho', 'em_aprovacao', 'ativo', 'em_revisao', 'concluido');
CREATE TYPE tipo_acao       AS ENUM ('pratica_70', 'mentoria_20', 'estudo_10');
CREATE TYPE tipo_evidencia  AS ENUM ('link', 'anexo');
CREATE TYPE categoria_comp  AS ENUM ('comportamental', 'tecnica', 'lideranca', 'negocio');

-- ---------- Estrutura organizacional ----------
CREATE TABLE area (
  id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  nome        text NOT NULL UNIQUE,
  ativa       boolean NOT NULL DEFAULT true
);

CREATE TABLE usuario (
  id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  sso_subject text NOT NULL UNIQUE,              -- id do provedor de identidade (Entra ID, Google...)
  nome        text NOT NULL,
  email       text NOT NULL UNIQUE,              -- corporativo; nada de CPF, nascimento ou endereço
  cargo       text NOT NULL,
  area_id     uuid NOT NULL REFERENCES area(id),
  gestor_id   uuid REFERENCES usuario(id),
  papel       papel_usuario NOT NULL DEFAULT 'colaborador',
  ativo       boolean NOT NULL DEFAULT true,
  anonimizado_em timestamptz,                    -- política de retenção
  criado_em   timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ix_usuario_gestor ON usuario(gestor_id);
CREATE INDEX ix_usuario_area   ON usuario(area_id);

-- ---------- Configuração ----------
CREATE TABLE ciclo (
  id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  nome        text NOT NULL,
  inicio      date NOT NULL,
  fim         date NOT NULL,
  limite_competencias smallint NOT NULL DEFAULT 3 CHECK (limite_competencias BETWEEN 1 AND 5),
  intervalo_marcos_dias smallint NOT NULL DEFAULT 91,
  CHECK (fim > inicio)
);

CREATE TABLE competencia (
  id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  nome        text NOT NULL UNIQUE,
  categoria   categoria_comp NOT NULL,
  descricao   text NOT NULL CHECK (length(descricao) >= 20),
  ativa       boolean NOT NULL DEFAULT true,
  criado_por  uuid NOT NULL REFERENCES usuario(id),
  criado_em   timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE pergunta_reflexao (
  id          uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  texto       text NOT NULL,
  ordem       smallint NOT NULL,
  ativa       boolean NOT NULL DEFAULT true
);

-- ---------- PDI ----------
CREATE TABLE pdi (
  id               uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  colaborador_id   uuid NOT NULL REFERENCES usuario(id),
  gestor_id        uuid NOT NULL REFERENCES usuario(id),
  ciclo_id         uuid NOT NULL REFERENCES ciclo(id),
  cargo            text NOT NULL,                -- foto do cargo no momento do cadastro
  area_id          uuid NOT NULL REFERENCES area(id),
  objetivo_carreira text NOT NULL CHECK (length(objetivo_carreira) >= 30),
  status           status_pdi NOT NULL DEFAULT 'rascunho',
  versao           integer NOT NULL DEFAULT 1,   -- controle otimista
  enviado_em       timestamptz,
  aprovado_em      timestamptz,
  aprovado_por     uuid REFERENCES usuario(id),
  concluido_em     timestamptz,
  criado_em        timestamptz NOT NULL DEFAULT now(),
  atualizado_em    timestamptz NOT NULL DEFAULT now(),
  UNIQUE (colaborador_id, ciclo_id)              -- um PDI por pessoa por ciclo
);
CREATE INDEX ix_pdi_gestor_status ON pdi(gestor_id, status);
CREATE INDEX ix_pdi_ciclo_area    ON pdi(ciclo_id, area_id);

CREATE TABLE pdi_competencia (
  id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  pdi_id          uuid NOT NULL REFERENCES pdi(id) ON DELETE CASCADE,
  competencia_id  uuid NOT NULL REFERENCES competencia(id),
  justificativa   text NOT NULL CHECK (length(justificativa) >= 30),
  ordem           smallint NOT NULL DEFAULT 1,
  UNIQUE (pdi_id, competencia_id)
);

-- Limite de competências por ciclo (padrão 3), garantido no banco
CREATE FUNCTION fn_limite_competencias() RETURNS trigger AS $$
DECLARE lim smallint; qtd integer;
BEGIN
  SELECT c.limite_competencias INTO lim FROM pdi p JOIN ciclo c ON c.id = p.ciclo_id WHERE p.id = NEW.pdi_id;
  SELECT count(*) INTO qtd FROM pdi_competencia WHERE pdi_id = NEW.pdi_id;
  IF qtd >= lim THEN
    RAISE EXCEPTION 'Limite de % competências por ciclo atingido', lim USING ERRCODE = 'check_violation';
  END IF;
  RETURN NEW;
END $$ LANGUAGE plpgsql;
CREATE TRIGGER tg_limite_competencias BEFORE INSERT ON pdi_competencia
  FOR EACH ROW EXECUTE FUNCTION fn_limite_competencias();

CREATE TABLE acao (
  id                uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  pdi_competencia_id uuid NOT NULL REFERENCES pdi_competencia(id) ON DELETE CASCADE,
  tipo              tipo_acao NOT NULL,
  descricao         text NOT NULL CHECK (length(descricao) >= 25),
  indicador_evidencia text NOT NULL CHECK (length(indicador_evidencia) >= 10),
  apoio_necessario  text,
  responsavel_id    uuid REFERENCES usuario(id), -- mentor interno
  responsavel_nome  text,                        -- mentor externo (texto livre)
  prazo             date NOT NULL,
  percentual        smallint NOT NULL DEFAULT 0 CHECK (percentual BETWEEN 0 AND 100),
  progresso_atualizado_em timestamptz NOT NULL DEFAULT now(),
  criado_em         timestamptz NOT NULL DEFAULT now(),
  CHECK (responsavel_id IS NOT NULL OR responsavel_nome IS NOT NULL)
);
CREATE INDEX ix_acao_prazo ON acao(prazo) WHERE percentual < 100;

-- Status da ação é derivado (não armazenado) para nunca ficar inconsistente
CREATE VIEW vw_acao_status AS
SELECT a.*,
  CASE WHEN a.percentual = 100 THEN 'concluida'
       WHEN a.prazo < current_date THEN 'atrasada'
       WHEN a.percentual > 0 THEN 'em_andamento'
       ELSE 'nao_iniciada' END AS status
FROM acao a;

CREATE TABLE evidencia (
  id             uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  acao_id        uuid NOT NULL REFERENCES acao(id) ON DELETE CASCADE,
  tipo           tipo_evidencia NOT NULL,
  descricao      text NOT NULL,
  url            text CHECK (url IS NULL OR url ~ '^https://'),
  arquivo_chave  text,                           -- chave no storage (S3/GCS), nunca o binário
  arquivo_nome   text,
  arquivo_bytes  integer CHECK (arquivo_bytes <= 10485760),
  validada       boolean NOT NULL DEFAULT false,
  validada_por   uuid REFERENCES usuario(id),
  validada_em    timestamptz,
  criado_por     uuid NOT NULL REFERENCES usuario(id),
  criado_em      timestamptz NOT NULL DEFAULT now(),
  CHECK ((tipo = 'link' AND url IS NOT NULL) OR (tipo = 'anexo' AND arquivo_chave IS NOT NULL))
);

-- ---------- Marcos e 1:1 ----------
CREATE TABLE marco (
  id         uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  pdi_id     uuid NOT NULL REFERENCES pdi(id) ON DELETE CASCADE,
  titulo     text NOT NULL,
  data_prevista date NOT NULL,
  avulso     boolean NOT NULL DEFAULT false,     -- 1:1 fora do calendário trimestral
  validado   boolean NOT NULL DEFAULT false,
  validado_por uuid REFERENCES usuario(id),
  validado_em  timestamptz
);
CREATE INDEX ix_marco_data ON marco(data_prevista);

-- Ata de 1:1: IMUTÁVEL (sem UPDATE/DELETE); correções via adendo
CREATE TABLE ata_one_on_one (
  id           uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  marco_id     uuid NOT NULL UNIQUE REFERENCES marco(id),
  registrada_por uuid NOT NULL REFERENCES usuario(id),
  registrada_em  timestamptz NOT NULL DEFAULT now(),
  ata          text NOT NULL CHECK (length(ata) >= 20),
  encaminhamentos text,
  respostas    jsonb NOT NULL DEFAULT '[]',      -- [{pergunta_id, pergunta, resposta}]
  hash_conteudo text NOT NULL                    -- sha256 do conteúdo, para auditoria
);

CREATE TABLE adendo_ata (
  id         uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  ata_id     uuid NOT NULL REFERENCES ata_one_on_one(id),
  autor_id   uuid NOT NULL REFERENCES usuario(id),
  texto      text NOT NULL CHECK (length(texto) >= 10),
  criado_em  timestamptz NOT NULL DEFAULT now()
);

CREATE FUNCTION fn_bloqueia_alteracao() RETURNS trigger AS $$
BEGIN
  RAISE EXCEPTION 'Registro imutável: use um adendo para correções' USING ERRCODE = 'insufficient_privilege';
END $$ LANGUAGE plpgsql;
CREATE TRIGGER tg_ata_imutavel    BEFORE UPDATE OR DELETE ON ata_one_on_one FOR EACH ROW EXECUTE FUNCTION fn_bloqueia_alteracao();
CREATE TRIGGER tg_adendo_imutavel BEFORE UPDATE OR DELETE ON adendo_ata     FOR EACH ROW EXECUTE FUNCTION fn_bloqueia_alteracao();

-- ---------- Histórico e auditoria ----------
CREATE TABLE historico_pdi (               -- linha do tempo funcional (append-only)
  id         bigserial PRIMARY KEY,
  pdi_id     uuid NOT NULL REFERENCES pdi(id),
  autor_id   uuid NOT NULL REFERENCES usuario(id),
  evento     text NOT NULL,                -- 'criado','enviado','aprovado','devolvido','progresso','evidencia', ...
  status_de  status_pdi,
  status_para status_pdi,
  comentario text,
  dados      jsonb,                        -- diff resumido: {"acao_id":..., "de":0, "para":34}
  criado_em  timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ix_hist_pdi ON historico_pdi(pdi_id, criado_em DESC);
CREATE TRIGGER tg_hist_imutavel BEFORE UPDATE OR DELETE ON historico_pdi FOR EACH ROW EXECUTE FUNCTION fn_bloqueia_alteracao();

CREATE TABLE log_acesso (                  -- LGPD: quem viu/exportou dados de terceiros
  id         bigserial PRIMARY KEY,
  usuario_id uuid NOT NULL REFERENCES usuario(id),
  acao       text NOT NULL,                -- 'visualizou_pdi','exportou_csv','exportou_pdf', ...
  recurso    text NOT NULL,                -- 'pdi:<uuid>' ou 'relatorio:acompanhamento'
  filtros    jsonb,
  mascarado  boolean NOT NULL DEFAULT false,
  ip         inet,
  criado_em  timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX ix_log_acesso_data ON log_acesso(criado_em DESC);

-- ---------- Visões para dashboards ----------
CREATE VIEW vw_pdi_resumo AS
SELECT p.id, p.colaborador_id, p.gestor_id, p.ciclo_id, p.area_id, p.status,
       coalesce(round(avg(a.percentual)), 0)::int                    AS progresso,
       count(a.id)                                                   AS total_acoes,
       count(a.id) FILTER (WHERE a.percentual < 100 AND a.prazo < current_date
                           AND p.status IN ('ativo','em_revisao'))  AS acoes_atrasadas,
       max(a.progresso_atualizado_em)                                AS ultima_atualizacao,
       (p.status = 'ativo' AND max(a.progresso_atualizado_em) < now() - interval '30 days') AS estagnado,
       (SELECT min(m.data_prevista) FROM marco m
         LEFT JOIN ata_one_on_one o ON o.marco_id = m.id
        WHERE m.pdi_id = p.id AND o.id IS NULL)                       AS proximo_marco
FROM pdi p
LEFT JOIN pdi_competencia pc ON pc.pdi_id = p.id
LEFT JOIN acao a ON a.pdi_competencia_id = pc.id
GROUP BY p.id;

CREATE VIEW vw_adesao_area AS
SELECT ar.nome AS area, c.id AS ciclo_id,
       count(u.id)                                                     AS colaboradores,
       count(p.id) FILTER (WHERE p.status IN ('ativo','em_revisao','concluido')) AS com_pdi_ativo,
       count(p.id) FILTER (WHERE p.status IN ('rascunho','em_aprovacao'))        AS em_elaboracao
FROM area ar
CROSS JOIN ciclo c
JOIN usuario u ON u.area_id = ar.id AND u.papel = 'colaborador' AND u.ativo
LEFT JOIN pdi p ON p.colaborador_id = u.id AND p.ciclo_id = c.id
GROUP BY ar.nome, c.id;

-- ---------- Controle de acesso (Row Level Security) ----------
-- A API abre a transação com: SET LOCAL app.usuario_id = '<uuid>'; SET LOCAL app.papel = '<papel>';
ALTER TABLE pdi ENABLE ROW LEVEL SECURITY;
CREATE POLICY pdi_colaborador ON pdi FOR SELECT
  USING (colaborador_id = current_setting('app.usuario_id')::uuid);
CREATE POLICY pdi_gestor ON pdi FOR SELECT
  USING (gestor_id = current_setting('app.usuario_id')::uuid);
CREATE POLICY pdi_rh ON pdi FOR SELECT
  USING (current_setting('app.papel') = 'rh');
CREATE POLICY pdi_edita_rascunho ON pdi FOR UPDATE
  USING (colaborador_id = current_setting('app.usuario_id')::uuid AND status = 'rascunho'
         OR gestor_id = current_setting('app.usuario_id')::uuid);
CREATE POLICY pdi_cria ON pdi FOR INSERT
  WITH CHECK (colaborador_id = current_setting('app.usuario_id')::uuid);
-- Repetir políticas equivalentes em pdi_competencia, acao, evidencia, marco e ata via EXISTS no pdi.
