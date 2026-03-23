#!/bin/bash


yum update -y
yum install httpd -y
systemctl start httpd
systemctl enable httpd


echo "Monitoring Lab Server" > /var/www/html/index.html


yum install amazon-cloudwatch-agent -y


cat <<CONFIG > /opt/aws/amazon-cloudwatch-agent/bin/config.json
{
 "logs": {
   "logs_collected": {
     "files": {
       "collect_list": [
         {
           "file_path": "/var/log/httpd/access_log",
           "log_group_name": "HttpAccessLog",
           "log_stream_name": "{instance_id}"
         },
         {
           "file_path": "/var/log/httpd/error_log",
           "log_group_name": "HttpErrorLog",
           "log_stream_name": "{instance_id}"
         }
       ]
     }
   }
 },
 "metrics": {
   "metrics_collected": {
     "cpu": {
       "measurement": [
         "cpu_usage_idle",
         "cpu_usage_system"
       ],
       "metrics_collection_interval": 60
     },
     "mem": {
       "measurement": [
         "mem_used_percent"
       ],
       "metrics_collection_interval": 60
     }
   }
 }
}
CONFIG


/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
-a fetch-config \
-m ec2 \
-c file:/opt/aws/amazon-cloudwatch-agent/bin/config.json \
-s