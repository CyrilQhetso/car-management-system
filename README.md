# Car Management System

A Spring Boot web application for managing car details with role-based access control.

## Features

- User authentication with two roles: Data Entry and Admin
- Add and view car details (Make, Model, Year of Manufacture)
- Role-based data visibility:
  - Data Entry users see only their own entries
  - Admin users see all entries
- Bootstrap-styled responsive UI
- RESTful API endpoint for retrieving all vehicles in JSON format
- MySQL database integration
- Automated deployment script

## Tech Stack

- **Backend**: Spring Boot 3.2.0
- **Frontend**: Thymeleaf, Bootstrap 5.3.0, JavaScript
- **Database**: MySQL 8.0
- **Security**: Spring Security
- **Build Tool**: Maven
- **Java Version**: 17

## Prerequisites

Before running this application, ensure you have:

- JDK 17 or higher
- Maven 3.6+
- MySQL 8.0+
- Git

## Installation & Setup

### 1. Clone the Repository

```bash
git clone https://github.com/CyrilQhetso/car-management-system.git
cd car-management-system
```

### 2. Configure Database

Create a MySQL database:

```bash
mysql -u root -p
```

```sql
CREATE DATABASE car_management_db;
EXIT;
```

Or run the provided schema:

```bash
mysql -u root -p < database/schema.sql
```

### 3. Update Database Configuration

Edit `src/main/resources/application.properties.example`:

```properties
spring.datasource.url=jdbc:mysql://localhost:3306/car_management_db
spring.datasource.username=YOUR_MYSQL_USERNAME
spring.datasource.password=YOUR_MYSQL_PASSWORD
```

### 4. Build the Application

```bash
mvn clean package
```

### 5. Run the Application

```bash
mvn spring-boot:run
```

The application will start on `http://localhost:8080`

## Default Users

| Username | Password | Role        |
|----------|----------|-------------|
| data     | 1234     | Data Entry  |
| admin    | 1234     | Admin       |

## API Endpoints

### Get All Vehicles (JSON)

```
GET http://localhost:8080/vehicles/all
```

**Response Example:**
```json
[
  {
    "id": 1,
    "make": "Honda",
    "model": "Vezel",
    "yearOfManufacture": 2014,
    "enteredBy": "data"
  },
  {
    "id": 2,
    "make": "Mkokoteni",
    "model": "Dandora Hybrid",
    "yearOfManufacture": 2021,
    "enteredBy": "admin"
  }
]
```

## Deployment

### Manual Deployment

1. Build the project:
```bash
mvn clean package
```

2. Run the deployment script:
```bash
sudo chmod +x deployment/deploy.sh
sudo ./deployment/deploy.sh
```

This script will:
- Create a user named `openlink`
- Move the JAR file to `/srv/car-management-system/`
- Change ownership to `openlink`
- Create a systemd service
- Start the application

## Project Structure

```
car-management-system/
├── src/
│   ├── main/
│   │   ├── java/com/carmanagement/
│   │   │   ├── CarManagementApplication.java
│   │   │   ├── config/
│   │   │   │   └── SecurityConfig.java
│   │   │   ├── controller/
│   │   │   │   └── VehicleController.java
│   │   │   ├── model/
│   │   │   │   ├── User.java
│   │   │   │   └── Vehicle.java
│   │   │   ├── repository/
│   │   │   │   ├── UserRepository.java
│   │   │   │   └── VehicleRepository.java
│   │   │   └── service/
│   │   │       ├── UserService.java
│   │   │       └── VehicleService.java
│   │   └── resources/
│   │       ├── application.properties.example
│   │       ├── static/
│   │       │   ├── css/styles.css
│   │       │   └── js/app.js
│   │       └── templates/
│   │           ├── login.html
│   │           ├── data-user.html
│   │           └── admin.html
├── database/
│   └── schema.sql
├── deployment/
│   └── deploy.sh
├── pom.xml
└── README.md
```
