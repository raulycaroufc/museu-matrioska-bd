# Decisões de modelagem — Museu Matrioska

Base: requisitos RF01–RF10 e regras RN01–RN11 da Etapa 1.

## Modelo ER

**Notação:** Chen, com o par (mín, máx) de Elmasri & Navathe. O par ao lado de cada entidade indica de quantas ocorrências do relacionamento cada instância dela participa. A linha dupla marca participação total (mínimo ≥ 1).

**Entidades (8):** USUARIO, LOCAL, PANORAMA, ROTEIRO, AUTOR, OBRA, MIDIA e RELATO.

1. **Visitante não é entidade.** O visitante não se cadastra (RN05) e não gera nenhum dado. Por isso, só os usuários cadastrados viram USUARIO, com `perfil` ∈ {colaborador, curador, administrador}.
2. **LOCAL possui PANORAMA (1:N).** Cada panorama pertence a exatamente um local (RN01). A participação de PANORAMA é total, (1,1). Já LOCAL é (0,N), porque um local pode existir sem fotos, como um lugar que não existe mais (RN03).
3. **Por que PANORAMA não é entidade fraca.** PANORAMA depende de LOCAL, e `ordem_exibicao` é única dentro do local, o que poderia servir de chave parcial. Mesmo assim, optamos por uma entidade forte com identificador próprio por três motivos:
   - PANORAMA é referenciado por ROTEIRO e por OBRA;
   - a ordem de exibição pode mudar;
   - o RF01 proíbe excluir um local que tenha panoramas, quando o comportamento típico de uma entidade fraca seria a exclusão em cascata.

   A dependência fica garantida pela FK NOT NULL e pela restrição UNIQUE (id_local, ordem_exibicao).
4. **ROTEIRO compõe PANORAMA (N:N) com atributo `ordem`.** Um roteiro tem no mínimo 2 panoramas, (2,N) (RN02). O mesmo panorama pode aparecer em vários roteiros.
5. **AUTOR cria OBRA (1:N).** Uma obra tem no máximo um autor, que é opcional, (0,1) (RN07).
6. **OBRA exibida_em PANORAMA (N:N).** É uma decisão nova desta etapa: ela liga o acervo à visita virtual 360°, registrando em quais ambientes cada obra aparece. Sem esse relacionamento, as obras ficariam isoladas da visita.
7. **MIDIA e RELATO com vínculo exclusivo.** Cada mídia (RN08) e cada relato (RN09) se refere a uma obra **ou** a um local, e nunca aos dois ao mesmo tempo. No ER, isso é representado por dois relacionamentos com restrição de exclusividade.
8. **Moderação como relacionamento USUARIO (curador) modera RELATO.** É um relacionamento 1:N com os atributos `data_moderacao` e `justificativa`. Como cada relato é moderado uma única vez, o relacionamento não virou tabela própria.

## Mapeamento para o relacional

- **Entidades fortes:** cada uma virou uma tabela, com chave substituta SERIAL. As chaves naturais viraram chaves candidatas com UNIQUE:
  - `local.nome`
  - `obra.tombo`
  - `usuario.email`
  - `roteiro.titulo`
  - `panorama.arquivo`
- **Relacionamentos 1:N** (possui, cria, envia, modera): FK no lado N.
- **Relacionamentos N:N** (compõe, exibida_em): viraram as tabelas `roteiro_panorama` e `exibicao_obra`, com PK composta pelas duas FKs. A PK composta garante que um panorama não se repete no roteiro.
- **Vínculo exclusivo** (ilustra_obra/ilustra_local e sobre_obra/sobre_local): duas FKs anuláveis na mesma tabela, com `CHECK (num_nonnulls(id_obra, id_local) = 1)`.
- **Modera:** FK `id_curador` mais os atributos do relacionamento, todos dentro de `relato`.

## Restrições de integridade implementadas

| Regra | Como foi implementada |
|---|---|
| Campos obrigatórios (RF01–RF10) | `NOT NULL` |
| Nome de local, tombo, e-mail e título de roteiro únicos | `UNIQUE` |
| Ordem do panorama não se repete no local (RF02) | `UNIQUE (id_local, ordem_exibicao)` |
| Situação, perfil, estado de conservação, tipo de mídia e status do relato | `CHECK (... IN (...))` |
| Coordenadas válidas e sempre em par | `CHECK` de faixa + `CHECK ((latitude IS NULL) = (longitude IS NULL))` |
| Falecimento posterior ao nascimento (RF07) | `CHECK` |
| Local com panoramas não pode ser excluído (RF01) | FK `ON DELETE RESTRICT` |
| Autor com obras não pode ser excluído (RF07) | FK `ON DELETE RESTRICT` |
| Mídia/relato ligados a exatamente uma obra ou um local (RN08, RN09) | `CHECK num_nonnulls(...) = 1` |
| Rejeição exige justificativa (RN11) | `CHECK` |
| Pendente sem dados de moderação; moderado com curador e data | `CHECK` |
| Roteiro com pelo menos 2 panoramas (RN02) | Trigger de restrição **adiada** (checada no COMMIT) |
| Só curadores moderam (RF10) | Trigger `BEFORE INSERT/UPDATE` |
| Relato só pode ser editado enquanto pendente (RF09) | Trigger |
| Usuário bloqueado não envia relatos | Trigger |
| Só relatos aprovados são públicos (RN10) | View `vw_relatos_publicos` |

O script `sql/03_testes_restricoes.sql` tenta violar cada uma dessas regras e mostra o erro que o banco retorna.

**Regras que ficaram na aplicação**, porque dependem de quem está logado: "só o administrador altera perfis" (RN04) e "todo usuário novo começa como colaborador". Esta última está garantida pelo `DEFAULT 'colaborador'`.
