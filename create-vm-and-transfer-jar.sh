
#Execute the main function
#main# Constants for Google Cloud this works rowkrsknf werjbfkwejfbklwjefbl;wjkhe4rf
PROJECT_ID="integration4-team5"
INSTANCE_NAME="gitlab-runner"
ZONE="europe-west1-d"
MACHINE_TYPE="e2-small"
TAGS="http-server,https-server,tcp"
SCOPES="https://www.googleapis.com/auth/compute"
IMAGE_FAMILY="rocky-linux-9"
IMAGE_PROJECT="rocky-linux-cloud"
JAR_FILE="my-phygital-boot-app.jar" 

# Set your GitLab private token here
GITLAB_PRIVATE_TOKEN="glpat-7FvCpB_vcpznxwzTmnFB"

# Variables for firewall rule
FIREWALL_RULE_NAME="http-https-firewall"
ALLOWED_PORTS="tcp:80,tcp:443,tcp:22"
DESCRIPTION="Allow HTTP (port 80) and HTTPS (port 443) traffic"
PRIORITY=1000

# Function to create a firewall rule if it doesn't already exist
create_firewall_rule() {
    echo "Checking for existing firewall rule..."
    if ! gcloud compute firewall-rules list --format="value(name)" --filter="name=$FIREWALL_RULE_NAME" | grep -q "$FIREWALL_RULE_NAME"; then
        echo "Firewall rule does not exist. Creating new rule..."
        gcloud compute firewall-rules create "$FIREWALL_RULE_NAME" \
            --project="$PROJECT_ID" \
            --allow="$ALLOWED_PORTS" \
            --direction=INGRESS \
            --target-tags="$TAGS" \
            --description="$DESCRIPTION" \
            --priority=$PRIORITY \
            --quiet
        echo "Firewall rule created."
    else
        echo "Firewall rule '$FIREWALL_RULE_NAME' already exists. Using existing rule."
    fi
}

# Function to create VM instance and transfer the JAR file
# Function to create VM instance and transfer the JAR file
create_gitlab_runner() {
    echo "Creating VM instance..."

    STARTUP_SCRIPT=$(cat <<EOF
#!/bin/bash

sudo dnf install java-17-openjdk-devel -y 
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk
export PATH=\$JAVA_HOME/bin:\$PATH

sudo dnf config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo
sudo dnf install docker-ce docker-ce-cli containerd.io -y
sudo systemctl start docker
sudo systemctl enable docker

sudo curl -L "https://github.com/docker/compose/releases/download/1.29.2/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

sudo rm /usr/local/bin/docker-compose
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

docker-compose up

sudo firewall-cmd --permanent --add-service={http,https}
sudo firewall-cmd --reload

sudo dnf install epel-release -y 
sudo dnf install certbot python3-certbot-nginx -y 
sudo dnf install tar 
sudo dnf install wget -y 
wget https://dlcdn.apache.org/tomcat/tomcat-10/v10.1.23/bin/apache-tomcat-10.1.23.zip
sudo dnf install unzip

docker login --username=zamlamb --password=W!ll!am123

docker pull errorride/integration 
EOF
)

    # Create the VM instance with the specified startup script
    gcloud compute instances create $INSTANCE_NAME \
        --project=$PROJECT_ID \
        --zone=$ZONE \
        --machine-type=$MACHINE_TYPE \
        --tags=$TAGS \
        --image-family=$IMAGE_FAMILY \
        --image-project=$IMAGE_PROJECT \
        --scopes=$SCOPES \
        --metadata-from-file startup-script=<(echo "$STARTUP_SCRIPT")

    echo "VM instance created."
}

# Main function to orchestrate steps
main() {
    create_firewall_rule
    create_gitlab_runner
}

# Execute the main function
main
