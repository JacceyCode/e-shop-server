# Stage 1: Build the application with the official Maven image for Java 21
FROM maven:3.9.6-eclipse-temurin-21 AS build

# Set up working directory
WORKDIR /app

# Copy Maven pom.xml file and install dependencies
COPY pom.xml .
RUN mvn dependency:go-offline

# Copy the source code and build the application
COPY src ./src
RUN mvn clean package -DskipTests

# Stage 2: Create the final lightweight runtime image
# Use Eclipse Temurin's JRE image for security and currency
FROM eclipse-temurin:21-jre-jammy
WORKDIR /app

# Copy the executable JAR from the builder stage
COPY --from=build /app/target/*.jar app.jar

# Expose the port your Spring Boot app runs on
EXPOSE 8080

# Command to run the application
ENTRYPOINT ["java", "-jar", "app.jar"]