import boto3

client = boto3.client("secretsmanager")

secret_name = "cafe/dbPassword"

response = client.create_secret(
    Name=secret_name,
    SecretString="CHANGE_ME"
)

print("Secret created:", response["ARN"])