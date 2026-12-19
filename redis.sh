#!/bin/bash
user_id=$(id -u)
logs_folder="/var/log/roboshop"
logs_file="$logs_folder/${0}.log"
R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"

if [ $user_id -ne 0 ]; then
    echo "Please try to execute with sudo access"
    exit 1
fi 

mkdir -p $logs_folder
echo "Started Execution at $(date +"%F%T")"

validate(){
    if [ $1 -ne 0 ]; then
        echo -e "${2}...${R}FAILED${N}"
    else 
        echo -e "${2}...${G}SUCCESS${N}"
    fi
}

dnf module disable redis -y
dnf module enable redis:7 -y
dnf install redis -y &>> $logs_file 
validate $? "installing and enabling of redis:7 is"

sed -i -e  's/^bind 127.0.0.1/bind 0.0.0.0/' -e 's/^protected-mode yes/protected-mode no/' /etc/redis/redis.conf

validate $? "bind and protected modes updatation is"

systemctl enable redis
systemctl start redis
validate $? "Start and enabling of redis"



