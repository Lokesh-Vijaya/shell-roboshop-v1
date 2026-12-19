#!/bin/bash
user_id=$(id -u)
logs_folder="/var/log/roboshop"
logs_file="$logs_folder/${0}.log"
scripts_dir=$(dirname "$(realpath "$0")")
domain_name="loki98s.online"
R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"

if [ $user_id -ne 0 ]; then 
    echo "please run the the sudo access"
    exit 1
fi 

mkdir -p $logs_folder
echo "Script started execution at $(date +"%F%T")"

validate(){
    if [ $1 -ne 0 ]; then 
        echo -e "${2}....${R}FAILED${N}"
    else
        echo -e "${2}....${G}SUCCESS${N}"
    fi 
}

dnf module disable nodejs -y
dnf module enable nodejs:24 -y
dnf install nodejs -y
validate $?  "Installing and enabling nodejs:24 is"

id roboshop 
if [ $? -ne 0 ]; then 
    useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop
    validate $? "Adding the roboshop user"
else
    echo "roboshop user is already existed so ....${Y}SKIPPING"
fi 

rm -rf /app
validate $? "Removing the default code"

mkdir -p /app
validate $? "creating the app folder"

curl -L -o /tmp/catalogue.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/catalogue-v4.zip
validate $? "Downloading the catalogue"

cd /app
unzip /tmp/catalogue.zip
validate $? "unzipping the catalogue"

npm install
validate $? "Installing the npm dependencies"

sed -i 's/DOMAIN_NAME/$domain_name/g' "$scripts_dir/catalogue.service"
cp "$scripts_dir/catalogue.service" /etc/systemd/system/catalogue.service

systemctl daemon-reload
systemctl enable catalogue
systemctl start catalogue
validate $? "Loading & Starting the service"

cp $scripts_dir/mongo.repo /etc/yum.repos.d/mongo.repo

dnf install mongodb-mongosh -y
validte $? "installing the mongodb client"

product_count=$(mongosh --host <MONGODB-SERVER-IPADDRESS> --quiet --eval 'db.getSiblingDB("catalogue").products.countDocuments()' 2>>$logs_file)
validate $? "Connecting to mongodb"

if [ $product_count -eq 0 ]; then 
    mongosh --host mongodb.$domain_name </app/db/master-data.js
    validate $? "Lodaing the data"
else 
    echo -e "Already data got Loaded so ...${Y} SKIPPING${N}"
fi 

systemctl restart catalogue
validate $? "Restarting the catalogue"

echo "Script ended execution at $(date +"%F%T")"


