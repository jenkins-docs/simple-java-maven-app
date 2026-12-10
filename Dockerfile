FROM maven:3.9.11-eclipse-temurin-21 AS build
WORKDIR /app

COPY pom.xml .
COPY src/ src/

ARG VERSION=1.0.0

RUN mvn -B versions:set -DnewVersion=${VERSION} -DgenerateBackupPoms=false && \
    mvn -B package

FROM eclipse-temurin:21-jre
WORKDIR /app

COPY --from=build /app/target/my-app-*.jar app.jar

ENTRYPOINT ["java", "-jar", "app.jar"]
