#!/bin/bash
user_id=$(id -u)
logs_folder="/var/log/roboshop"
logs_file="${logs_folder}/${0}.log"
domain_name="loki98s.online"
scripts_dir=$(dirname "$(realpath "$0")")
R="\e[31m"
G="\e[32m"
Y="\e[33m"
N="\e[0m"

if [ $user_id -ne 0 ]; then 
    echo "please run with sudo access"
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

dnf module disable nodejs -y
dnf module enable nodejs:24 -y
dnf install nodejs -y
validate $? "Installing and enabling nodejs:24 is"

id roboshop
if [ $? -ne 0 ]; then 
    useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop
    validate $? "Adding the roboshop user"
else
    echo "roboshop user is already created ....${Y}SKIPPING"
fi 

rm -rf /app
validate $? "removing the existed code"

mkdir -p /app
validate $? "Adding app repo"

curl -L -o /tmp/cart.zip https://raw.githubusercontent.com/daws-92s/roboshop-documentation/refs/heads/main/artifacts/cart-v4.zip
validate $? "Downloading the user"

cd /app
unzip /tmp/cart.zip
validate $? "unzipping the cart"

npm install
validate $? "Installing the dependencies"

sed -i "s/DOMAIN_NAME/$domain_name/g" "$scripts_dir/cart.service"
cp "$scripts_dir/cart.service" /etc/systemd/system/cart.service

systemctl daemon-reload
systemctl enable cart
systemctl start cart
validate $? "enable and start the cart"

echo "Script ended execution at $(date +"%F%T")"

