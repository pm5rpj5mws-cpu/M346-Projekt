#!/bin/bash
set -e   # bei einem Fehler sofort abbrechen
 
export AWS_DEFAULT_REGION=us-east-1
CANONICAL_ACCOUNT=099720109477
 
# in den Ordner des Skripts wechseln, damit web.yaml und db.yaml gefunden werden
cd "$(dirname "$0")"
 
# Verbindung AWS CLI -- early return
if ! command -v aws >/dev/null 2>&1
then
    echo "aws CLI ist nicht installiert oder nicht im PATH"
    exit 1
fi
 
if ! aws sts get-caller-identity >/dev/null 2>&1
then
    echo "In deiner aws CLI ist keine Umgebung konfiguriert. Führe den Befehl 'aws configure' aus."
    exit 1
fi
 
# Virtual Private Cloud (Standard-VPC)
VPC=$(aws ec2 describe-vpcs --filters Name=isDefault,Values=true \
  --query 'Vpcs[0].VpcId' --output text)
 
# festes Subnetz in us-east-1a (t3 gibt es nicht in jeder Zone)
SUBNET=$(aws ec2 describe-subnets \
  --filters Name=vpc-id,Values=$VPC Name=availability-zone,Values=us-east-1a \
  --query 'Subnets[0].SubnetId' --output text)
 
# Image für Ubuntu 24.04
AMI=$(aws ec2 describe-images \
  --owners $CANONICAL_ACCOUNT \
  --filters "Name=name,Values=ubuntu/images/*/ubuntu-noble-24.04-amd64-server-*" \
            "Name=state,Values=available" \
  --query 'sort_by(Images,&CreationDate)[-1].ImageId' \
  --output text)
 
# Security Groups
# Webserver P80/ P22
WEB_SG=$(aws ec2 create-security-group --group-name web-sg \
  --description "Nextcloud web server" --vpc-id $VPC \
  --query GroupId --output text)
 
aws ec2 authorize-security-group-ingress --group-id $WEB_SG \
  --protocol tcp --port 80 --cidr 0.0.0.0/0 >/dev/null
aws ec2 authorize-security-group-ingress --group-id $WEB_SG \
  --protocol tcp --port 22 --cidr 0.0.0.0/0 >/dev/null
 
# Datenbankserver P3306/ P22 nur vom Webserver
DB_SG=$(aws ec2 create-security-group --group-name db-sg \
  --description "MariaDB server" --vpc-id $VPC \
  --query GroupId --output text)
 
aws ec2 authorize-security-group-ingress --group-id $DB_SG \
  --protocol tcp --port 3306 --source-group $WEB_SG >/dev/null
aws ec2 authorize-security-group-ingress --group-id $DB_SG \
  --protocol tcp --port 22 --source-group $WEB_SG >/dev/null
 
# Launch DB -- vockey für learning environment
DB_ID=$(aws ec2 run-instances \
  --image-id $AMI \
  --instance-type t3.micro \
  --key-name vockey \
  --subnet-id $SUBNET \
  --security-group-ids $DB_SG \
  --user-data file://db.yaml \
  --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=db}]' \
  --query 'Instances[0].InstanceId' --output text)
 
aws ec2 wait instance-running --instance-ids $DB_ID
 
# private IP der DB, braucht Nextcloud im Installationsassistenten
DB_IP=$(aws ec2 describe-instances --instance-ids $DB_ID \
  --query 'Reservations[0].Instances[0].PrivateIpAddress' --output text)
 
# Webserver
WEB_ID=$(aws ec2 run-instances \
  --image-id $AMI \
  --instance-type t3.small \
  --key-name vockey \
  --subnet-id $SUBNET \
  --security-group-ids $WEB_SG \
  --user-data file://web.yaml \
  --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=web}]' \
  --query 'Instances[0].InstanceId' --output text)
 
aws ec2 wait instance-running --instance-ids $WEB_ID
 
WEB_IP=$(aws ec2 describe-instances --instance-ids $WEB_ID \
  --query 'Reservations[0].Instances[0].PublicIpAddress' --output text)
 
echo "Warte auf den Start von Nextcloud (max. 10 Minuten)"
for i in $(seq 1 60); do
  if curl -fs --max-time 5 "http://$WEB_IP/status.php" | grep -q '"installed"'; then
    cat util/gestartet-text
    break
  fi
  sleep 10
done
 
# Angaben für den Nextcloud-Installationsassistenten (Werte aus db.yaml)
echo "Klicke hier:         http://$WEB_IP"
echo "Security Groups:     $WEB_SG, $DB_SG"
echo "Datenbank-Host:      $DB_IP"
echo "Datenbank-Name:      nextcloud"
echo "Datenbank-Benutzer:  nextcloud"
echo "Datenbank-Passwort:  Nc-4fW9zL3hs-2026"
echo "SSH Webserver:       ssh -i labsuser.pem ubuntu@$WEB_IP"