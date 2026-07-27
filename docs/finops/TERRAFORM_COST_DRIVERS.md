# Direcionadores de custo da infraestrutura Terraform

Este documento identifica direcionadores, sem estimar valores monetários.
Preços dependem de região, período, volume, contratos e data da implantação.
Infracost não estava instalado durante a Fase 3A e não foi instalado
automaticamente.

| Recurso | Motivo | Principal direcionador de custo | Development | Production | Pode desligar? | Recomendação |
|---|---|---|---|---|---|---|
| EKS control plane | Kubernetes gerenciado | Horas do cluster e eventual suporte estendido da versão | Um cluster | Um cluster | Sim, fora da demonstração, se o ambiente puder ser recriado | Manter somente ambientes necessários e revisar a versão antes do apply |
| Node group | Executar workloads e stack operacional | Quantidade, família, tamanho e tempo das instâncias | 2–3 `t3.medium`, On-Demand; Spot opcional | 3–6 `t3.large`, On-Demand | Reduzir, não zerar durante operação | Medir requests/limits; usar Spot apenas para capacidade tolerante a interrupção |
| NAT Gateway | Saída das sub-redes privadas | Horas por gateway e dados processados | Um gateway compartilhado | Um por zona | Sim, após VPC Endpoints ou outra saída | Avaliar endpoints para ECR/S3/STS/CloudWatch e tráfego real |
| RDS NGO | Persistência relacional | Classe, horas, armazenamento, I/O, backups e Multi-AZ | Single-AZ `db.t4g.micro`, 20–50 GiB | Multi-AZ `db.t4g.small`, 50–200 GiB | Sim no ambiente efêmero, preservando dados | Medir CPU/conexões; pausar development quando aplicável |
| RDS Donation | Hot Path transacional | Classe, horas, armazenamento, I/O, backups e Multi-AZ | Single-AZ `db.t4g.micro`, 20–50 GiB | Multi-AZ `db.t4g.small`, 50–200 GiB | Com maior cautela | Priorizar métricas, retenção e resiliência conforme SLO |
| EBS dos nodes | Sistema e dados efêmeros | GiB provisionados, tipo e snapshots | 40 GiB por node, gp3 | 80 GiB por node, gp3 | Reduz com os nodes | Ajustar após observar uso; evitar volumes órfãos |
| DynamoDB | Cadastro de voluntários | Requests, armazenamento, PITR e backup | On-demand, PITR desligado | On-demand, PITR ligado | Tabela não durante uso; PITR é configurável | Confirmar padrão de tráfego antes de provisioned capacity ou GSI |
| SQS e DLQ | Desacoplamento do Hot Path | Requests, payload e retenção | Retenção principal de 4 dias | Retenção principal de 14 dias | Não enquanto Donation publicar | Monitorar mensagens, retries e DLQ; evitar payload grande |
| ECR | Registro de imagens | Armazenamento, scans e transferência | 15 imagens por repositório | Compartilhado; política pode manter 30 se ownership migrar | Repositórios não; imagens antigas sim | Manter tags imutáveis e lifecycle |
| S3 Velero | Backups Kubernetes | Volume, versões, requests, retenção e restauração | Versões antigas por 30 dias | Versões antigas por 90 dias | Módulo é configurável | Definir RPO/RTO antes de ampliar retenção ou classe |
| CloudWatch Logs | Diagnóstico | Ingestão, retenção e consultas | Aplicações 7 dias; control plane opcional | Aplicações e control plane 30 dias | Sim por módulo/tipo de log | Filtrar ruído, estruturar logs e revisar retenção |
| Transferência de dados | Comunicação entre AZs/serviços/internet | GB por direção e topologia | Duas AZs | Três AZs | Não integralmente | Manter tráfego local à AZ quando possível e medir cross-AZ |
| Load balancer futuro | Exposição HTTP | Horas, capacidade e dados | Não criado nesta fase | Não criado nesta fase | Sim antes da exposição | Compartilhar ALB com regras quando compatível e medir LCUs |
| APM externo futuro | Traces, métricas e análise | Volume ingerido, retenção e hosts | Não criado nesta fase | Não criado nesta fase | Sim | Aplicar sampling e limites após definir SLOs |

## Operação do ambiente acadêmico

Development mantém somente um NAT Gateway. Ele cobra enquanto existir, assim
como EKS, nodes e RDS. Após a demonstração, o ambiente deve ser destruído no
mesmo diretório que contém o state local. Desabilitar NAT antes de implementar
VPC Endpoints pode impedir nodes privados de baixar imagens ou acessar APIs.

Os dois RDS permanecem separados nesta etapa para evitar mudanças no código.
Uma otimização futura pode consolidá-los em uma instância PostgreSQL com bancos
ou schemas isolados logicamente, depois de medir custo, risco e impacto.

## Tags e governança

`Project`, `Environment`, `CostCenter`, `ManagedBy`, `Owner` e `Workload` são
obrigatórias e aplicadas pelo provider. Antes de qualquer `apply`, a equipe
deve revisar budgets, alertas de custo, ownership dos ECR, região, capacidade,
retenções e o impacto do NAT.

Production não possui aprovação financeira ou executiva nesta fase.

## Validação pelo primeiro plano

O plano autenticado de development em 2026-07-26 contém 70 recursos para criar,
zero para alterar e zero para destruir. Os custos recorrentes mais relevantes
continuam sendo um EKS control plane, dois nodes On-Demand `t3.medium`, um NAT
Gateway e dois RDS Single-AZ `db.t4g.micro`.

Antes de um apply autorizado, confirmar:

- tempo suficiente na sessão acadêmica para EKS, RDS e posterior destroy;
- permissões `iam:CreateRole` e `iam:PassRole`;
- orçamento e ownership do ambiente;
- preservação e backup seguro do state local;
- remoção de objetos S3 e imagens ECR antes do destroy, pois
  `force_destroy`/`force_delete` estão desabilitados.

O plano não cria recursos e não representa aprovação financeira para o apply.
