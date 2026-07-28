# Warm Standby ativo-passivo

## Desenho adotado

Adotamos os seguintes parâmetros:

- Região primária: `us-east-1`.
- Região secundária: configurável e escolhida após confirmar serviços, quotas,
  latência, residência de dados e custo.
- Operação: somente a primária recebe escrita.
- Passiva: infraestrutura reduzida ou recriável, promovida manualmente.

Reutilizamos os módulos em `infrastructure/terraform/modules/` nos roots de
ambiente, e `aws_region` é parametrizável. Ainda não temos um root secundário
independente nem replicação cross-region. Mantivemos o Terraform validado sem
alterações e documentamos o procedimento de recuperação.

## Preparação necessária antes de considerar o standby pronto

1. Definir a região secundária e CIDRs sem sobreposição.
2. Criar um root/state independente derivado de production.
3. Garantir nomes globais únicos, providers e backend da região passiva.
4. Configurar cópia cross-region de backups RDS e S3.
5. Definir estratégia DynamoDB (global table ou restore controlado).
6. Definir filas na região passiva e como tratar backlog da primária.
7. Replicar imagens em registry disponível na região secundária.
8. Disponibilizar secrets por processo seguro, nunca pelo Git.
9. Criar endpoint GitOps e observabilidade sem receber tráfego produtivo.
10. Testar restauração e promoção, medindo RTO/RPO.

## Procedimento de promoção

Exemplo conceitual; não executar sem sessão válida, revisão e autorização:

1. bloquear novas escritas no primário;
2. selecionar backups consistentes e registrar timestamps;
3. configurar no root secundário `aws_region`, AZs, CIDRs e capacidade mínima;
4. executar init com o backend correto e um `terraform plan` revisável;
5. interromper se o plan contiver destruição não esperada;
6. após aprovação, criar/promover infraestrutura;
7. restaurar dados e validar contagens/checks de integridade;
8. reconciliar workloads pelo ArgoCD;
9. rodar health, CRUD, SQS e consultas Prometheus;
10. apontar tráfego para a região passiva;
11. registrar início/fim para calcular RTO e idade do backup para calcular RPO.

## Capacidade passiva

O Hot Path recebe prioridade. Em um warm standby real, Donation e suas
dependências devem estar disponíveis em capacidade mínima, enquanto NGO e
Volunteer podem ser escalados durante a promoção. Capacidade e custo só podem
ser definidos após medição.

## Lacunas atuais

Ainda não comprovamos:

- nenhum ambiente secundário AWS provisionado;
- nenhum root/state secundário;
- nenhuma replicação cross-region;
- nenhum DNS/failover implementado;
- nenhuma restauração ou promoção testada;
- Velero não instalado.

Portanto, tratamos warm standby como estratégia de evolução, não como ambiente
operacional comprovado.
