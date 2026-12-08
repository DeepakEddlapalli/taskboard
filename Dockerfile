#dokcerfile for the taskboard application

# ==========================================
# STAGE 1: BUILD APPLICATION
# ==========================================
FROM maven:3.9.9-eclipse-temurin-21 AS build

WORKDIR /app

# Copy Maven configuration
COPY pom.xml .

# Download dependencies
RUN mvn dependency:go-offline

# Copy application source code
COPY src ./src

# Build Spring Boot JAR
RUN mvn clean package -DskipTests


# ==========================================
# STAGE 2: RUN APPLICATION
# ==========================================
FROM eclipse-temurin:21-jre

WORKDIR /app

# Copy only the generated JAR from build stage
COPY --from=build /app/target/*.jar app.jar

# Expose Spring Boot port
EXPOSE 8080

# Start application
ENTRYPOINT ["java", "-jar", "app.jar"]

