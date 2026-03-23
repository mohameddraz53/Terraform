# AWS IAM Security Infrastructure (IaC)

## Project Overview

This project automates the creation of a tiered identity access management system. It demonstrates the **Principle of Least Privilege** by organizing users into functional groups with specific managed and inline policies to control access to S3 and EC2 resources.

## Architecture

- **Users:** user-1, user-2, user-3.
- **Groups:** S3-Support, EC2-Support, EC2-Admin.
- **Policies:** Managed ReadOnly access and custom Inline permissions for instance lifecycle management.

## Technologies Used

- **Terraform** (HCL)
- **AWS IAM** (Identity & Access Management)

## Manual Verification (Task 3)

To verify the security boundaries:

1. **User-1:** Confirm S3 browsing is allowed, but EC2 access is denied.
2. **User-2:** Confirm EC2 "Describe" (view) is allowed, but "Stop Instance" results in an Authorization error.
3. **User-3:** Confirm the ability to "Stop" a running instance via the custom inline policy.
