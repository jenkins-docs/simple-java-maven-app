FROM maven:3.9.12-eclipse-temurin-25 AS build
#ARG APP_VERSION
WORKDIR /app
COPY . .
#RUN mvn -B versions:set -DnewVersion=${APP_VERSION}
#RUN mvn clean package
FROM eclipse-temurin:25-jre
WORKDIR /app
COPY --from=build /app/target/*.jar /app/app.jar
CMD ["java", "-jar", "/app/app.jar"]

