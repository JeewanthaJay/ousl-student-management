# STAGE 1 - BUILD APPLICATION

FROM eclipse-temurin:17-jdk-jammy AS build

WORKDIR /app

# Copy Maven configuration
COPY .mvn/ .mvn/
COPY mvnw pom.xml ./

# Give permission to Maven wrapper
RUN chmod +x mvnw

# Download dependencies
RUN ./mvnw dependency:go-offline

# Copy source code
COPY src/ src/

# Build Spring Boot JAR
RUN ./mvnw clean package -DskipTests


# STAGE 2 - RUNTIME APPLICATION

FROM eclipse-temurin:17-jre-jammy AS runtime

WORKDIR /app

# Create non-root user
RUN groupadd --system spring && \
    useradd --system --gid spring spring

# Copy JAR from build stage
COPY --from=build /app/target/*.jar app.jar

# Set file ownership
RUN chown spring:spring app.jar

# Run as non-root user
USER spring:spring

# Application port
EXPOSE 8080

# Start application
ENTRYPOINT ["java", "-jar", "app.jar"]