# --- HEAD COMMENT: LAB 4 - WORKING WITH AMAZON EBS ---
# This script automates the lifecycle of EBS volumes: creation, 
# attachment, snapshotting, and restoration to a new volume.

provider "aws" {
  region = "us-east-1"
}

# --- TASK 1: DATA SOURCES ---
# Fetching the existing Lab instance to identify its Availability Zone (AZ).
# EBS volumes MUST be in the same AZ as the instance they attach to.
data "aws_instance" "lab_instance" {
  filter {
    name   = "tag:Name"
    values = ["Lab"]
  }
}

# --- TASK 1: CREATE NEW EBS VOLUME ---
# Creates a 1 GiB General Purpose SSD (gp2) volume.
resource "aws_ebs_volume" "my_volume" {
  availability_zone = data.aws_instance.lab_instance.availability_zone
  size              = 1
  type              = "gp2"

  tags = {
    Name = "My Volume"
  }
}

# --- TASK 2: ATTACH VOLUME ---
# Attaches "My Volume" to the Lab instance as /dev/sdf.
resource "aws_volume_attachment" "ebs_att" {
  device_name = "/dev/sdf"
  volume_id   = aws_ebs_volume.my_volume.id
  instance_id = data.aws_instance.lab_instance.id
}

# --- TASK 5: CREATE SNAPSHOT ---
# Takes a point-in-time backup of the volume.
resource "aws_ebs_snapshot" "my_snapshot" {
  volume_id = aws_ebs_volume.my_volume.id

  tags = {
    Name = "My Snapshot"
  }
}

# --- TASK 6: RESTORE FROM SNAPSHOT ---
# Step 1: Create a new volume using the snapshot data.
resource "aws_ebs_volume" "restored_volume" {
  availability_zone = data.aws_instance.lab_instance.availability_zone
  snapshot_id       = aws_ebs_snapshot.my_snapshot.id
  size              = 1
  type              = "gp2"

  tags = {
    Name = "Restored Volume"
  }
}

# Step 2: Attach the restored volume to the same instance as /dev/sdg.
resource "aws_volume_attachment" "restored_att" {
  device_name = "/dev/sdg"
  volume_id   = aws_ebs_volume.restored_volume.id
  instance_id = data.aws_instance.lab_instance.id
}

# --- OUTPUTS ---
output "original_volume_id" {
  value = aws_ebs_volume.my_volume.id
}

output "restored_volume_id" {
  value = aws_ebs_volume.restored_volume.id
}