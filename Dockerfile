# Stage 1: Build
FROM maven:3.9.9-eclipse-temurin-21 AS build
WORKDIR /app

# Copy the Maven project descriptor and download dependencies
COPY pom.xml .
RUN mvn -B dependency:go-offline

# Copy source code and build the executable JAR
COPY src ./src
RUN mvn -B clean package -DskipTests

# Stage 2: Runtime
FROM eclipse-temurin:21-jre
WORKDIR /app
ARG JAR_VERSION=1.0.0
# Create a non-root user
RUN groupadd --system appgroup && useradd --system --gid appgroup appuser

# Copy the executable JAR from the build stage
COPY --from=build --chown=appuser:appgroup /app/target/my-app-${JAR_VERSION}.jar /app/app.jar

USER appuser

ENTRYPOINT ["java", "-jar", "/app/app.jar"]
