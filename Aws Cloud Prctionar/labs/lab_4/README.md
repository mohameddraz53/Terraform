## Objective: Implement persistent block storage for EC2 instances and establish a data recovery workflow using snapshots.

# Block Storage Provisioning: Created a 1 GiB EBS volume and ensured Availability Zone alignment to allow attachment to a running EC2 instance.

# Linux Storage Administration:

       Initialized the raw block device with an ext3 file system.

       Configured persistent mounting via /etc/fstab to ensure storage availability across reboots.

       Data Durability & Backup:

       Generated a point-in-time EBS Snapshot stored in Amazon S3.

       Demonstrated data recovery by creating a Restored Volume from the snapshot.

       Volume Management: Managed multiple concurrent volume attachments (/dev/sdf and /dev/sdg) to verify data integrity after a simulated deletion.


# ⚠️ Important Note on Automation

       While Terraform handles the AWS Infrastructure (creating and attaching the volumes), the OS-level commands (Tasks 18-25: mkfs, mkdir, mount) must still be run inside the Linux terminal or automated via a configuration management tool like Ansible or a User Data script during the initial instance boot.


