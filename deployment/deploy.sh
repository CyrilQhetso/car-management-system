#!/bin/bash

###############################################################################
# Car Management System Deployment Script
# This script handles the deployment of the Spring Boot application
# It changes ownership of the JAR file and moves it to the /srv directory
###############################################################################

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

APP_NAME="car-management-system"
JAR_FILE="${APP_NAME}-1.0.0.jar"
SOURCE_DIR="$(pwd)/target"
DEST_DIR="/srv/${APP_NAME}"
NEW_OWNER="openlink"
LOG_FILE="/var/log/${APP_NAME}-deployment.log"

print_message() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | sudo tee -a "$LOG_FILE"
}

# Check if script is run with sudo
if [ "$EUID" -ne 0 ]; then 
    print_error "Please run this script with sudo or as root"
    exit 1
fi

print_message "Starting deployment of ${APP_NAME}..."
log "Deployment started"

if [ ! -f "${SOURCE_DIR}/${JAR_FILE}" ]; then
    print_error "JAR file not found at ${SOURCE_DIR}/${JAR_FILE}"
    print_message "Please build the project first using: mvn clean package"
    exit 1
fi

print_message "JAR file found: ${SOURCE_DIR}/${JAR_FILE}"
log "JAR file found at ${SOURCE_DIR}/${JAR_FILE}"

# Check if user 'openlink' exists, create if not
if ! id -u "$NEW_OWNER" >/dev/null 2>&1; then
    print_warning "User '$NEW_OWNER' does not exist. Creating user..."
    useradd -r -s /bin/false "$NEW_OWNER"
    print_message "User '$NEW_OWNER' created successfully"
    log "Created user $NEW_OWNER"
else
    print_message "User '$NEW_OWNER' already exists"
fi

if [ ! -d "$DEST_DIR" ]; then
    print_message "Creating destination directory: $DEST_DIR"
    mkdir -p "$DEST_DIR"
    log "Created directory $DEST_DIR"
else
    print_message "Destination directory already exists: $DEST_DIR"
fi

if systemctl is-active --quiet "${APP_NAME}"; then
    print_message "Stopping existing application..."
    systemctl stop "${APP_NAME}"
    log "Stopped existing application"
fi

print_message "Copying JAR file to ${DEST_DIR}..."
cp "${SOURCE_DIR}/${JAR_FILE}" "${DEST_DIR}/"
log "Copied JAR file to ${DEST_DIR}"

print_message "Changing ownership of JAR file to ${NEW_OWNER}..."
chown ${NEW_OWNER}:${NEW_OWNER} "${DEST_DIR}/${JAR_FILE}"
log "Changed ownership to ${NEW_OWNER}:${NEW_OWNER}"

print_message "Setting file permissions..."
chmod 750 "${DEST_DIR}/${JAR_FILE}"
log "Set permissions to 750"

chown -R ${NEW_OWNER}:${NEW_OWNER} "${DEST_DIR}"
log "Changed ownership of directory to ${NEW_OWNER}:${NEW_OWNER}"

LOGS_DIR="${DEST_DIR}/logs"
mkdir -p "$LOGS_DIR"
chown ${NEW_OWNER}:${NEW_OWNER} "$LOGS_DIR"
log "Created logs directory"

SERVICE_FILE="/etc/systemd/system/${APP_NAME}.service"
print_message "Creating systemd service file..."

cat > "$SERVICE_FILE" << EOF
[Unit]
Description=Car Management System Spring Boot Application
After=network.target mysql.service

[Service]
Type=simple
User=${NEW_OWNER}
Group=${NEW_OWNER}
WorkingDirectory=${DEST_DIR}
ExecStart=/usr/bin/java -jar ${DEST_DIR}/${JAR_FILE}
ExecStop=/bin/kill -15 \$MAINPID
Restart=on-failure
RestartSec=10
StandardOutput=append:${LOGS_DIR}/application.log
StandardError=append:${LOGS_DIR}/error.log

# Environment variables
Environment="JAVA_OPTS=-Xmx512m -Xms256m"
Environment="SPRING_PROFILES_ACTIVE=prod"

[Install]
WantedBy=multi-user.target
EOF

log "Created systemd service file"

print_message "Reloading systemd daemon..."
systemctl daemon-reload
log "Reloaded systemd daemon"

print_message "Enabling service to start on boot..."
systemctl enable "${APP_NAME}"
log "Enabled service"

# Start the application
print_message "Starting the application..."
systemctl start "${APP_NAME}"
log "Started application"

sleep 5

if systemctl is-active --quiet "${APP_NAME}"; then
    print_message "Application started successfully!"
    print_message "Service status:"
    systemctl status "${APP_NAME}" --no-pager
    log "Application started successfully"
else
    print_error "Failed to start application. Check logs at ${LOGS_DIR}/"
    systemctl status "${APP_NAME}" --no-pager
    log "Failed to start application"
    exit 1
fi

# Display deployment summary
echo ""
print_message "=========================================="
print_message "Deployment Summary"
print_message "=========================================="
print_message "Application Name: ${APP_NAME}"
print_message "JAR Location: ${DEST_DIR}/${JAR_FILE}"
print_message "Owner: ${NEW_OWNER}"
print_message "Service File: ${SERVICE_FILE}"
print_message "Logs Directory: ${LOGS_DIR}"
print_message "=========================================="
echo ""
print_message "Useful commands:"
print_message "  Start:   sudo systemctl start ${APP_NAME}"
print_message "  Stop:    sudo systemctl stop ${APP_NAME}"
print_message "  Restart: sudo systemctl restart ${APP_NAME}"
print_message "  Status:  sudo systemctl status ${APP_NAME}"
print_message "  Logs:    sudo journalctl -u ${APP_NAME} -f"
print_message "=========================================="
echo ""

log "Deployment completed successfully"
print_message "Deployment completed successfully!"

exit 0