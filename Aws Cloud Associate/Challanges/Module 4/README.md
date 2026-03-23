# Café Static Website Challenge Lab (Terraform Version)

This project converts the AWS Challenge Lab:

**Creating a Static Website for the Café**

into **Infrastructure as Code using Terraform**.

The architecture demonstrates several AWS best practices.

---

# Architecture

User Browser
|
v
Amazon S3 (Static Website Hosting)
|
v
Versioning + Lifecycle Policies
|
v
Cross-Region Replication
|
v
Disaster Recovery S3 Bucket

---

# Features Implemented

### 1 Static Website Hosting

The website is hosted using Amazon S3 static website hosting.

The bucket serves:

- index.html
- images
- css files

---

### 2 Public Access via Bucket Policy

Public read access is granted using a bucket policy.

This allows visitors to access the website from the internet.

---

### 3 Data Protection with Versioning

S3 Versioning protects data by:

- preserving previous versions
- preventing accidental overwrites
- enabling recovery of deleted objects

---

### 4 Lifecycle Management

Lifecycle rules optimize storage costs.

Rule 1

Move previous object versions to:

S3 Standard-IA after 30 days

Rule 2

Delete previous versions after:

365 days

---

### 5 Disaster Recovery

Cross-Region Replication copies objects to a second bucket in another region.

Benefits:

- protects against regional failures
- provides backup copy of website data

---

# Deployment Steps

Initialize Terraform

```
terraform init
```

Preview infrastructure

```
terraform plan
```

Create infrastructure

```
terraform apply
```

Destroy infrastructure

```
terraform destroy
```

---

# Upload Website Files

After deployment upload the site content.

Example:

```
aws s3 cp index.html s3://<source-bucket>/
aws s3 cp images/ s3://<source-bucket>/images/ --recursive
aws s3 cp css/ s3://<source-bucket>/css/ --recursive
```

---

# Test the Website

Open the S3 website endpoint:

```
http://<source-bucket>.s3-website-us-east-1.amazonaws.com
```

---

# Learning Objectives

This project demonstrates:

- Static website hosting with S3
- Public bucket policies
- S3 Versioning
- Lifecycle management
- Cross-Region Replication
- Disaster recovery architecture

---

# Author

Mohamed Ibrahim Lotfy Draz
Junior DevOps Engineer / AWS Architect
