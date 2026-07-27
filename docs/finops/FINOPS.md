# FinOps

## Princípio

Como não provisionamos recursos AWS, não geramos nem medimos custos de nuvem
nesta contingência. Usamos o plan para identificar direcionadores, sem
tratá-lo como fatura ou estimativa comercial.

## Principais direcionadores

| Prioridade | Componente | Controle proposto |
|---|---|---|
| Alta | EKS control plane e nodes | ambientes efêmeros, rightsizing e requests/limits medidos |
| Alta | dois RDS | revisar consolidação em dev, retenção e Multi-AZ por criticidade |
| Alta | NAT Gateway | comparar endpoints privados e volume processado |
| Média | logs/métricas/traces | retenção curta em dev, sampling de traces e filtros |
| Média | backup cross-region | alinhar retenção ao RPO e testar restore antes de ampliar |
| Baixa inicial | SQS, DynamoDB e ECR | on-demand, lifecycle e remoção de imagens antigas |

Detalhes por recurso estão em `TERRAFORM_COST_DRIVERS.md`.

## Controles

- tags obrigatórias: Project, Environment, CostCenter, ManagedBy, Owner e
  Workload;
- budget e alertas antes do primeiro apply;
- plan revisado por custo e destruição;
- ECR sem tags mutáveis e com lifecycle;
- retenções distintas em development e production;
- desligamento de ambientes demonstrativos após a gravação;
- produção somente com aprovação financeira/executiva.

## Contingência local

Na contingência usamos kind, ArgoCD, Prometheus e Grafana sobre a capacidade
disponível no Docker Desktop. Esse ambiente não representa sizing de EKS. As
métricas de CPU e memória orientam uma medição futura, mas não dimensionam
instâncias sem carga representativa.

## Próximos passos

1. Executar Infracost ou calculadora oficial com data e região registradas.
2. Medir tráfego, armazenamento, logs e duração do ambiente.
3. Definir budget mensal e responsáveis.
4. Comparar RDS separados com uma instância compartilhada em development.
5. Comparar NAT com VPC Endpoints.
6. Revisar o custo da região passiva em relação ao RTO/RPO.
