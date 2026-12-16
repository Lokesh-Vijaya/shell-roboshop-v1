#! /bin/bash

user_id=$(id -u)
logs_folder="/var/log/roboshop"
logs_file="$logs_folder/${0}.log"
R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"

if [ $user_id -ne 0 ]; then
   echo "Please try to access with sudo access...."
   exit 1
fi

mkdir -p $logs_folder

echo -e "Script started execution at $(date +"%F %T")" &>>$logs_file 

validate() {
    if [ $1 -ne 0 ]; then
       echo -e "${2}....${R}FAILED${N}" | tee -a &>>$logs_file
    else
       echo -e "${2}...${G}SUCCESS${N}" | tee -a &>>$logs_file 
    fi    
}

cp mongo.repo /etc/yum.repos.d/mongo.repo
validate $? "Adding mongo repo"

dnf install mongodb-org -y &>>$logs_file
validate $? "Installing mongodb-org"

systemctl enable mongod
systemctl start mongod
validate $? "Enablement & Starting of Mongodb"

sed -i 's/127.0.0.1/0.0.0.0/g' /etc/mongod.conf
validate $? "Updating bind ports"

systemctl restart mongod
validate $? "Restart Mongodb"
