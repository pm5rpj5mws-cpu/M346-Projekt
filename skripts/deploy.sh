#!/bin/bash

export AWS_DEFAULT_REGION=us-east-1
CANONICAL_ACCOUNT=099720109477

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Verbindung AWS CLI -- early return
if ! command -v aws >/dev/null 2>&1
then
    echo "aws CLI ist nicht Installiert oder nicht im PATH"
    exit 1
fi

if ! aws sts get-caller-identity >/dev/null 2>&1
then
    echo "In deiner aws CLI ist keine Umgebung konfiguriert. Führe den Befehl 'aws configure' aus."
    exit 1
fi

# Variable Virtual Private Cloud
VPC=$(aws ec2 describe-vpcs --filters Name=isDefault,Values=true \
  --query 'Vpcs[0].VpcId' --output text)

# Launchpad für Ubuntu 24
AMI=$(aws ec2 describe-images \
  --owners $CANONICAL_ACCOUNT \
  --filters "Name=name,Values=ubuntu/images/*/ubuntu-noble-24.04-amd64-server-*" \
            "Name=state,Values=available" \
  --query 'sort_by(Images,&CreationDate)[-1].ImageId' \
  --output text)

echo $VPC $AMI

# Seurity Groups
# Webserver P80/ P22
WEB_SG=$(aws ec2 create-security-group --group-name web-sg \
  --description "Nextcloud web server" --vpc-id $VPC \
  --query GroupId --output text)

aws ec2 authorize-security-group-ingress --group-id $WEB_SG \
  --protocol tcp --port 80 --cidr 0.0.0.0/0
aws ec2 authorize-security-group-ingress --group-id $WEB_SG \
  --protocol tcp --port 22 --cidr 0.0.0.0/0

# Datenbankserver P3306/ P22 Privat
DB_SG=$(aws ec2 create-security-group --group-name db-sg \
  --description "MariaDB server" --vpc-id $VPC \
  --query GroupId --output text)

aws ec2 authorize-security-group-ingress --group-id $DB_SG \
  --protocol tcp --port 3306 --source-group $WEB_SG
aws ec2 authorize-security-group-ingress --group-id $DB_SG \
  --protocol tcp --port 22 --source-group $WEB_SG

# Verifizierung der Gruppen
aws ec2 describe-security-groups --group-ids $WEB_SG $DB_SG \
  --query 'SecurityGroups[].[GroupName,IpPermissions[].[FromPort,UserIdGroupPairs[].GroupId,IpRanges[].CidrIp]]' \
  --output json

# Launch DB -- vockey für learning environment
DB_ID=$(aws ec2 run-instances \
  --image-id $AMI \
  --instance-type t3.micro \
  --key-name vockey \
  --security-group-ids $DB_SG \
  --user-data file://<<TODO: DB-file>>.yaml \
  --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=db}]' \
  --query 'Instances[0].InstanceId' --output text)

aws ec2 wait instance-running --instance-ids $DB_ID

DB_IP=$(aws ec2 describe-instances --instance-ids $DB_ID \
  --query 'Reservations[0].Instances[0].PrivateIpAddress' --output text)
echo $DB_IP      # Nextcloud will need this later

# IP-Adresse notieren
aws ec2 wait instance-status-ok --instance-ids $DB_ID

# Webserver 
WEB_ID=$(aws ec2 run-instances \
  --image-id $AMI \
  --instance-type t3.small \
  --key-name vockey \
  --security-group-ids $WEB_SG \
  --user-data file://web.yaml \
  --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=web}]' \
  --query 'Instances[0].InstanceId' --output text)

aws ec2 wait instance-running --instance-ids $WEB_ID
WEB_IP=$(aws ec2 describe-instances --instance-ids $WEB_ID \
  --query 'Reservations[0].Instances[0].PublicIpAddress' --output text)
echo $WEB_IP

echo "Warte auf den Start von Nextcloud"
for i in $(seq 1 60); do
  if curl -fs --max-time 5 "http://$WEB_IP/status.php" | grep -q '"installed"'; then
    
    cat "$SCRIPT_DIR/util/gestartet-text"
    echo "Klicke hier: http://10.10.10.10.10"

    break
  fi
  sleep 10
done