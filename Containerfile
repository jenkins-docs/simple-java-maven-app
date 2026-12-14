FROM docker.io/library/eclipse-temurin:21-jre
WORKDIR /app

COPY target/my-app-1.0-SNAPSHOT.jar /app/my-javaapp.jar

ENTRYPOINT ["java", "-jar", "/app/my-javaapp.jar"]
