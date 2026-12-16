#!/bin/bash
# Löscht alles, was deploy.sh angelegt hat. Mehrfach ausführbar.
# Das Key Pair vockey wird nicht gelöscht.

export AWS_DEFAULT_REGION=us-east-1
PROJECT=m346-nextcloud

cd "$(dirname "${BASH_SOURCE[0]}")"

if ! aws sts get-caller-identity >/dev/null 2>&1
then
    echo "Keine gültigen AWS-Credentials (Learner Lab neu starten?)."
    exit 1
fi

# 1. Instanzen beenden
IDS=$(aws ec2 describe-instances \
  --filters "Name=tag:Project,Values=$PROJECT" \
            "Name=instance-state-name,Values=pending,running,stopping,stopped" \
  --query 'Reservations[].Instances[].InstanceId' --output text)

if [ -n "$IDS" ]; then
  echo "Beende Instanzen: $IDS"
  aws ec2 terminate-instances --instance-ids $IDS >/dev/null
  aws ec2 wait instance-terminated --instance-ids $IDS
fi

# 2. Security Groups löschen: zuerst db-sg, dann web-sg
for NAME in db-sg web-sg; do
  ID=$(aws ec2 describe-security-groups --filters Name=group-name,Values=$NAME \
    --query 'SecurityGroups[0].GroupId' --output text 2>/dev/null)
  if [ -n "$ID" ] && [ "$ID" != "None" ]; then
    for i in $(seq 1 12); do
      if aws ec2 delete-security-group --group-id $ID 2>/dev/null; then
        echo "$NAME gelöscht"
        break
      fi
      sleep 5
    done
  fi
done

# 3. Lokale Dateien
rm -f zugangsdaten.txt db-rendered.yaml
echo "Fertig"