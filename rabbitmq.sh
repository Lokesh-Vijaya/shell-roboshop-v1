#!/bin/bash
user_id=$(id -u)
logs_folder="/var/log/roboshop"
logs_file="$logs_folder/${0}.log"
R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"

if [ $user_id -ne 0 ]; then 
    echo " Please try to execute with sudo access"
    exit 1
fi

mkdir -p $logs_folder
echo "Script started execution at $(date +"%F%T")"

validate(){
    if [ $1 -ne 0 ]; then 
        echo -e "${2}...${R}FAILED${N}" &>>$logs_file
    else
        echo -e "${2}...${G}SUCCESS${N}" &>>$logs_file
    fi
}

cp rabbitmq.repo /etc/yum.repos.d/rabbitmq.repo
validate $? "Setting up the rabbitmq repo"

dnf install erlang rabbitmq-server -y &>>$logs_file
validate $? "Installing the rabbitmq-server"

systemctl enable rabbitmq-server
systemctl start rabbitmq-server
validate $? "Start & Enable the rabbitmq-server"

rabbitmqctl list_users | grep -qw "roboshop"
if [ $? -ne 0 ]; then 
    rabbitmqctl add_user roboshop roboshop123
    validate $? "Adding the guest user is"
else
    echo "roboshop user is already existed"
fi 

rabbitmqctl set_permissions -p / roboshop ".*" ".*" ".*"
validate $? "Setting permission for roboshop user"

rabbitmq-plugins enable rabbitmq_management
rabbitmqctl set_user_tags roboshop administrator
validate $? "Enabling and setting user tags is " 

echo "Script Ended execution at $(date +"%F%T")"
