#############################################
# NOTES (Mapping to Lab Steps)
#############################################


# Task 1 (SSH):
# terraform replaces manual SSH setup → use:
# ssh -i your-key.pem ec2-user@<public_ip>


# Task 2 (aws configure):
# NOT needed → Terraform uses provider config


# Task 3 (create instance):
# Done via aws_instance resource


# Issue #1 (Subnet error):
# Fixed using data.aws_subnet_ids


# Issue #2 (KeyPair issue):
# Fixed using correct "key_name" variable


# Issue #3 (Website not loading):
# Fixed by:
# - opening port 80 in security group
# - installing + starting Apache in user_data


# Testing:
# Open browser:
# http://<public_ip>


# Optional:
# Replace echo with full website deployment if needed