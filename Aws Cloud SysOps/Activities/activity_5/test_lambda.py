import boto3
import json

lambda_client = boto3.client('lambda', region_name='us-east-1')
ssm_client = boto3.client('ssm', region_name='us-east-1')

def get_ssm_param(name):
    return ssm_client.get_parameter(Name=name, WithDecryption=True)['Parameter']['Value']

# Automatically fetch the values from Task 3.1
event_payload = {
    "dbUrl": get_ssm_param("/mompopcafe/dbUrl"),
    "dbName": get_ssm_param("/mompopcafe/dbName"),
    "dbUser": get_ssm_param("/mompopcafe/dbUser"),
    "dbPassword": get_ssm_param("/mompopcafe/dbPassword")
}

# Invoke the function
print("Triggering Sales Analysis Data Extractor...")
response = lambda_client.invoke(
    FunctionName='salesAnalysisReportDataExtractor',
    InvocationType='RequestResponse',
    Payload=json.dumps(event_payload)
)

print("Result:", response['Payload'].read().decode("utf-8"))