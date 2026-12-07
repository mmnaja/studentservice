# Stage 1: Build the Spring Boot application
FROM maven:3.9-eclipse-temurin-17 AS builder

WORKDIR /app

# Copy Maven configuration and download dependencies
COPY pom.xml .
RUN mvn dependency:go-offline -B

# Copy source code and package the application
COPY src ./src
RUN mvn clean package -DskipTests -B

# Stage 2: Run the application using a lightweight Java runtime
FROM eclipse-temurin:17-jre-jammy

WORKDIR /app

# Create an unprivileged user
RUN groupadd --system spring && \
    useradd --system --gid spring --create-home spring

# Copy the application JAR from the build stage
COPY --from=builder --chown=spring:spring /app/target/*.jar app.jar

# Run as a non-root user
USER spring:spring

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]
