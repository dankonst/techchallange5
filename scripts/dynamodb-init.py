import os
import sys
import time

import boto3
from botocore.exceptions import BotoCoreError, ClientError


REGION = os.getenv("AWS_REGION", "us-east-1")
TABLE_NAME = os.getenv("AWS_DYNAMODB_TABLE", "SolidaryTechVolunteers")
ENDPOINT_URL = os.getenv("AWS_DYNAMODB_ENDPOINT_URL")
MAX_ATTEMPTS = 30
INTERVAL_SECONDS = 2


if not ENDPOINT_URL:
    print("AWS_DYNAMODB_ENDPOINT_URL não definida para a inicialização local.", file=sys.stderr)
    sys.exit(1)

client = boto3.client("dynamodb", region_name=REGION, endpoint_url=ENDPOINT_URL)

for attempt in range(1, MAX_ATTEMPTS + 1):
    try:
        client.list_tables(Limit=1)
        break
    except (BotoCoreError, ClientError) as error:
        if attempt == MAX_ATTEMPTS:
            print(
                f"DynamoDB Local indisponível após {MAX_ATTEMPTS} tentativas: {error}",
                file=sys.stderr,
            )
            sys.exit(1)
        print(f"Aguardando DynamoDB Local ({attempt}/{MAX_ATTEMPTS})...")
        time.sleep(INTERVAL_SECONDS)

try:
    client.describe_table(TableName=TABLE_NAME)
    print(f"Tabela DynamoDB local já existe: {TABLE_NAME}")
except client.exceptions.ResourceNotFoundException:
    client.create_table(
        TableName=TABLE_NAME,
        AttributeDefinitions=[
            {"AttributeName": "volunteer_id", "AttributeType": "S"},
        ],
        KeySchema=[
            {"AttributeName": "volunteer_id", "KeyType": "HASH"},
        ],
        BillingMode="PAY_PER_REQUEST",
    )
    client.get_waiter("table_exists").wait(
        TableName=TABLE_NAME,
        WaiterConfig={"Delay": 1, "MaxAttempts": 30},
    )
    print(f"Tabela DynamoDB local criada: {TABLE_NAME}")
