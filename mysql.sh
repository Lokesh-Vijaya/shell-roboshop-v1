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
echo "Script started execution at $(date +"%F%T")"

validate(){
    if [ $1 -ne 0 ]; then
        echo -e "${2}...${R}FAILED${N}"
    else
        echo -e "${2}...${G}SUCCESS${N}"
    fi 
}

dnf module enable mysql:8.4 -y
dnf install mysql-server -y
validate $? "Installing and enabling of mysql:8.4 is"

systemctl enable mysqld
systemctl start mysqld
validate $? "Enabling and starting of mysql is"

mysql_secure_installation --set-root-pass RoboShop@1
validate $? "Setting root password to mysqld is"

echo "Script Ended Execution at $(date +"%F%T")"