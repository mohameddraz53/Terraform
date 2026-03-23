import * as cdk from 'aws-cdk-lib';
import * as ec2 from 'aws-cdk-lib/aws-ec2';
import * as route53 from 'aws-cdk-lib/aws-route53';
import { Construct } from 'constructs';

export class CafeStack extends cdk.Stack {
  constructor(scope: cdk.App, id: string, props?: cdk.StackProps) {
    super(scope, id, props);

    // 1. Create VPC
    const vpc = new ec2.Vpc(this, 'CafeVpc', { maxAzs: 2 });

    // 2. Create EC2 Instance (Amazon Linux 2 is required for the Café App)
    const instance = new ec2.Instance(this, 'CafeInstance', {
      vpc: vpc,
      instanceType: new ec2.InstanceType('t2.micro'),
      machineImage: ec2.MachineImage.latestAmazonLinux2(),
    });

    // 3. Enable Web Traffic (Port 80)
    instance.connections.allowFromAnyIpv4(ec2.Port.tcp(80));

    // 4. Route 53 Configuration
    const zone = new route53.PublicHostedZone(this, 'CafeZone', {
      zoneName: 'cafe.example.com', // Replace with your lab domain if provided
    });

    // 5. THE FIX: Define the record without failover first
    const record = new route53.ARecord(this, 'CafeRecord', {
      zone: zone,
      recordName: 'www',
      target: route53.RecordTarget.fromIpAddresses(instance.instancePublicIp),
    });

    // 6. SOLVING THE ERROR: Manually override the low-level CloudFormation resource
    // This bypasses the "Unexpected attribute" error by telling CDK these are Raw Attributes
    const cfnRecord = record.node.defaultChild as route53.CfnRecordSet;
    
    // You MUST have both of these for the error to disappear
    cfnRecord.failover = 'PRIMARY';
    cfnRecord.setIdentifier = 'CafePrimaryRegion';
  }
}