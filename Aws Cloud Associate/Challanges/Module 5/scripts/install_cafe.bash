#!/bin/bash

yum update -y

yum install -y httpd mariadb-server php unzip wget

systemctl start httpd
systemctl enable httpd

systemctl start mariadb
systemctl enable mariadb

cd /var/www/html

wget https://aws-tc-largeobjects.s3.us-west-2.amazonaws.com/.../cafe.zip

unzip cafe.zip

chmod -R 755 /var/www/html