############################################
# Steps That Cannot Be Done Automatically
############################################
#!/bin/bash
# Step 1
# Download the website ZIP file from the lab

# Step 2
# Extract files locally:
# index.html
# css/
# images/

# Step 3
# Upload files manually or via CLI
#
aws s3 cp index.html s3://<cafe-source-bucket-name>/
aws s3 cp images/ s3://<cafe-source-bucket-name>/images/ --recursive
aws s3 cp css/ s3://<cafe-source-bucket-name>/css/ --recursive
# 
# Step 4
# Test website endpoint
#
# http://<cafe-source-bucket-name>.s3-website-us-east-1.amazonaws.com

# Step 5
# Edit index.html locally and upload again
# to create multiple versions