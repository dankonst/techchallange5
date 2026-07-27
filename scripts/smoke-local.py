#!/usr/bin/env python3
"""Smoke test do ambiente local SolidaryTech.

O script usa apenas HTTP e pode ser executado dentro do cluster, por exemplo:

  Get-Content scripts/smoke-local.py -Raw |
    kubectl -n solidarytech exec -i deployment/volunteer-service -- python -
"""

import json
import os
import time
import urllib.error
import urllib.parse
import urllib.request
import uuid


NGO_URL = os.getenv("NGO_URL", "http://ngo-service:8081")
DONATION_URL = os.getenv("DONATION_URL", "http://donation-service:8082")
VOLUNTEER_URL = os.getenv("VOLUNTEER_URL", "http://volunteer-service:8083")
SQS_QUEUE_URL = os.getenv(
    "SQS_QUEUE_URL",
    "http://localstack:4566/queue/us-east-1/000000000000/"
    "solidarytech-donations-local",
)


def request_json(method, url, payload=None):
    body = None
    headers = {"Accept": "application/json"}
    if payload is not None:
        body = json.dumps(payload).encode()
        headers["Content-Type"] = "application/json"

    request = urllib.request.Request(url, data=body, headers=headers, method=method)
    try:
        with urllib.request.urlopen(request, timeout=15) as response:
            result = json.loads(response.read().decode())
            return response.status, result
    except urllib.error.HTTPError as error:
        detail = error.read().decode(errors="replace")
        raise RuntimeError(f"{method} {url}: HTTP {error.code}: {detail}") from error


def assert_status(label, actual, expected):
    if actual != expected:
        raise AssertionError(f"{label}: esperado HTTP {expected}, recebido {actual}")
    print(f"PASS {label}: HTTP {actual}")


def receive_sqs_message(expected_donor):
    params = urllib.parse.urlencode(
        {
            "Action": "ReceiveMessage",
            "Version": "2012-11-05",
            "MaxNumberOfMessages": "10",
            "WaitTimeSeconds": "2",
            "VisibilityTimeout": "0",
        }
    ).encode()
    request = urllib.request.Request(
        SQS_QUEUE_URL,
        data=params,
        headers={"Content-Type": "application/x-www-form-urlencoded"},
        method="POST",
    )

    for _ in range(10):
        with urllib.request.urlopen(request, timeout=15) as response:
            body = response.read().decode()
        if expected_donor in body:
            print("PASS publicação SQS: evento da doação recebido na fila local")
            return
        time.sleep(1)
    raise AssertionError("evento da doação não foi encontrado na fila SQS local")


def main():
    run_id = uuid.uuid4().hex[:10]
    email = f"smoke-{run_id}@solidarytech.local"
    donor = f"Doador Smoke {run_id}"

    for service, base_url in (
        ("NGO health", NGO_URL),
        ("Donation health", DONATION_URL),
        ("Volunteer health", VOLUNTEER_URL),
    ):
        status, payload = request_json("GET", f"{base_url}/health")
        assert_status(service, status, 200)
        if payload.get("status") != "ok":
            raise AssertionError(f"{service}: resposta inesperada {payload}")

    status, ngo = request_json(
        "POST",
        f"{NGO_URL}/ngos",
        {
            "name": f"ONG Smoke {run_id}",
            "email": email,
            "cause": "Validação local",
            "city": "São Paulo",
        },
    )
    assert_status("NGO criação", status, 201)
    ngo_id = int(ngo["id"])

    status, ngos = request_json("GET", f"{NGO_URL}/ngos")
    assert_status("NGO consulta", status, 200)
    if not any(int(item["id"]) == ngo_id for item in ngos):
        raise AssertionError("ONG criada não foi encontrada na consulta")
    print(f"PASS NGO persistência: id={ngo_id}")

    status, donation = request_json(
        "POST",
        f"{DONATION_URL}/donations",
        {"ngo_id": ngo_id, "amount": 25.50, "donor_name": donor},
    )
    assert_status("Donation criação", status, 201)
    donation_id = int(donation["id"])

    status, donations = request_json("GET", f"{DONATION_URL}/donations")
    assert_status("Donation consulta", status, 200)
    if not any(int(item["id"]) == donation_id for item in donations):
        raise AssertionError("doação criada não foi encontrada na consulta")
    print(f"PASS Donation persistência: id={donation_id}")

    receive_sqs_message(donor)

    status, volunteer = request_json(
        "POST",
        f"{VOLUNTEER_URL}/volunteers",
        {
            "name": f"Voluntário Smoke {run_id}",
            "email": f"volunteer-{email}",
            "ngo_id": ngo_id,
        },
    )
    assert_status("Volunteer criação", status, 201)
    volunteer_id = volunteer["volunteer_id"]

    status, volunteers = request_json(
        "GET", f"{VOLUNTEER_URL}/volunteers/{ngo_id}"
    )
    assert_status("Volunteer consulta", status, 200)
    if not any(item["volunteer_id"] == volunteer_id for item in volunteers):
        raise AssertionError("voluntário criado não foi encontrado na consulta")
    print(f"PASS Volunteer persistência: id={volunteer_id}")
    print("RESULTADO: smoke test local concluído com sucesso")


if __name__ == "__main__":
    main()
