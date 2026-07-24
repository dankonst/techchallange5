# Diretrizes para agentes e colaboradores

O prazo deste hackathon é extremamente curto, inferior a três dias. Toda
atividade deve priorizar um MVP funcional, demonstrável e documentado.

## Princípios obrigatórios

- Priorizar entregas que contribuam diretamente para os critérios de avaliação.
- Evitar complexidade que não gere pontos na avaliação.
- Não criar infraestrutura manualmente pelo console da AWS.
- Criar e alterar infraestrutura exclusivamente por Terraform.
- Realizar o deploy final por GitOps com ArgoCD.
- Não armazenar credenciais, tokens, chaves, segredos ou dados sensíveis no
  repositório.
- Não executar `terraform apply` ou `terraform destroy` sem autorização
  explícita.
- Não executar comandos destrutivos sem autorização explícita.
- Testar e validar cada etapa antes de avançar.
- Registrar evidências durante a execução, no diretório temático correspondente
  em `docs/evidence/`.
- Atualizar a documentação sempre que uma decisão arquitetural mudar.
- Manter o `donation-service`, Hot Path da plataforma, como prioridade de SRE.

## Forma de trabalho

Antes de qualquer mudança, confirme o escopo da fase atual. Registre decisões
relevantes em `docs/DECISIONS.md`, atualize os checklists aplicáveis e mantenha
as instruções de execução reproduzíveis. A ausência de autorização deve ser
tratada como proibição para provisionamentos e operações destrutivas.
