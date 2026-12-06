# Decisões de modelagem — Museu Matrioska

Base: requisitos RF01–RF10 e regras RN01–RN11 da Etapa 1.

## Modelo ER

**Notação:** Chen, com o par (mín, máx) de Elmasri & Navathe. O par ao lado de cada entidade indica de quantas ocorrências do relacionamento cada instância dela participa. A linha dupla marca participação total (mínimo ≥ 1).

**Entidades (8):** USUARIO, LOCAL, PANORAMA, ROTEIRO, AUTOR, OBRA, MIDIA e RELATO.

1. **Visitante não é entidade.** O visitante não se cadastra (RN05) e não gera nenhum dado. Por isso, só os usuários cadastrados viram USUARIO, com `perfil` ∈ {colaborador, curador, administrador}.
2. **LOCAL possui PANORAMA (1:N).** Cada panorama pertence a exatamente um local (RN01). A participação de PANORAMA é total, (1,1). Já LOCAL é (0,N), porque um local pode existir sem fotos, como um lugar que não existe mais (RN03).
3. **Por que PANORAMA não é entidade fraca.** PANORAMA depende de LOCAL, e `ordem_exibicao` é única dentro do local, o que poderia servir de chave parcial. Mesmo assim, optamos por uma entidade forte com identificador próprio por três motivos:
   - PANORAMA é referenciado por ROTEIRO;
   - a ordem de exibição pode mudar;
   - o RF01 proíbe excluir um local que tenha panoramas, quando o comportamento típico de uma entidade fraca seria a exclusão em cascata.

   A dependência fica garantida pela FK NOT NULL e pela restrição UNIQUE (id_local, ordem_exibicao).
4. **ROTEIRO compõe PANORAMA (N:N) com atributo `ordem`.** Um roteiro tem no mínimo 2 panoramas, (2,N) (RN02). O mesmo panorama pode aparecer em vários roteiros.
5. **AUTOR cria OBRA (1:N).** Uma obra tem no máximo um autor, que é opcional, (0,1) (RN07).
6. **LOCAL possui OBRA (1:N).** Toda obra está em exatamente um local, (1,1), com participação total. Um local pode não ter obras, (0,N), como uma praça ou um prédio que não existe mais. Um local com obras não pode ser excluído.
7. **OBRA recebe RELATO (1:N).** Todo relato da comunidade é sobre exatamente uma obra, (1,1). Uma obra pode ter vários relatos ou nenhum, (0,N). Quando uma obra é excluída, os relatos dela deixam de fazer sentido e são excluídos junto.
8. **MIDIA com vínculo exclusivo.** Cada mídia (RN08) ilustra uma obra **ou** um local, e nunca os dois ao mesmo tempo. No ER, isso é representado por dois relacionamentos (ilustra_obra e ilustra_local) com restrição de exclusividade.
9. **Moderação como relacionamento USUARIO (curador) modera RELATO.** É um relacionamento 1:N com os atributos `data_moderacao` e `justificativa`. Como cada relato é moderado uma única vez, o relacionamento não virou tabela própria.

## Mapeamento para o relacional

- **Entidades fortes:** cada uma virou uma tabela, com chave substituta SERIAL. As chaves naturais viraram chaves candidatas com UNIQUE:
  - `local.nome`
  - `obra.tombo`
  - `usuario.email`
  - `roteiro.titulo`
  - `panorama.arquivo`
- **Relacionamentos 1:N** (possui panorama, possui obra, cria, recebe, envia, modera): FK no lado N. Quando a participação do lado N é total, a FK é `NOT NULL` (`panorama.id_local`, `obra.id_local`, `relato.id_obra`, `relato.id_colaborador`).
- **Relacionamento N:N** (compõe): virou a tabela `roteiro_panorama`, com PK composta pelas duas FKs. A PK composta garante que um panorama não se repete no roteiro.
- **Vínculo exclusivo da mídia** (ilustra_obra/ilustra_local): duas FKs anuláveis na mesma tabela, com `CHECK (num_nonnulls(id_obra, id_local) = 1)`.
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
| Toda obra pertence a um local | `obra.id_local NOT NULL` + FK `fk_obra_local` |
| Local com panoramas não pode ser excluído (RF01) | FK `fk_panorama_local ON DELETE RESTRICT` |
| Local com obras não pode ser excluído | FK `fk_obra_local ON DELETE RESTRICT` |
| Autor com obras não pode ser excluído (RF07) | FK `fk_obra_autor ON DELETE RESTRICT` |
| Todo relato é sobre uma obra (RN09) | `relato.id_obra NOT NULL` + FK `fk_relato_obra` |
| Excluir uma obra apaga os relatos e as mídias dela | FKs `fk_relato_obra` e `fk_midia_obra ON DELETE CASCADE` |
| Mídia ligada a exatamente uma obra ou um local (RN08) | `CHECK num_nonnulls(id_obra, id_local) = 1` |
| Rejeição exige justificativa (RN11) | `CHECK` |
| Pendente sem dados de moderação; moderado com curador e data | `CHECK` |
| Roteiro com pelo menos 2 panoramas (RN02) | Trigger de restrição **adiada** (checada no COMMIT) |
| Só curadores moderam (RF10) | Trigger `BEFORE INSERT/UPDATE` |
| Relato só pode ser editado enquanto pendente (RF09) | Trigger |
| Usuário bloqueado não envia relatos | Trigger |
| Só relatos aprovados são públicos (RN10) | View `vw_relatos_publicos` |

O script `sql/03_testes_restricoes.sql` tenta violar cada uma dessas regras e mostra o erro que o banco retorna.

**Regras que ficaram na aplicação**, porque dependem de quem está logado: "só o administrador altera perfis" (RN04) e "todo usuário novo começa como colaborador". Esta última está garantida pelo `DEFAULT 'colaborador'`.

## Ajustes em relação à Etapa 1

Na versão final, simplificamos o modelo para que a navegação ficasse direta: **Local → Obra → Relato**.

- **Obra agora pertence a um local** (`obra.id_local NOT NULL`). Antes, a obra só se ligava à visita virtual por uma tabela N:N com os panoramas. Na prática, o que interessa é saber onde a obra está. Com a FK, cada local lista as suas obras, e um local com obras fica protegido contra exclusão.
- **Relato agora é sempre sobre uma obra** (`relato.id_obra NOT NULL`). Antes, o relato podia ser sobre uma obra **ou** um local, o que exigia duas FKs anuláveis e um `CHECK` de exclusividade. Concentrar os relatos nas obras deixou o modelo e a interface mais simples (um único campo "Obra"). A FK usa `ON DELETE CASCADE` para que uma obra possa ser excluída mesmo tendo relatos.
- **Removida a tabela `exibicao_obra`** (relacionamento OBRA exibida_em PANORAMA). Ela ficou redundante com `obra.id_local`, já que os panoramas também pertencem a um local.

A mídia continua com o vínculo exclusivo obra **ou** local, porque um local também pode ter fotos e vídeos próprios.
