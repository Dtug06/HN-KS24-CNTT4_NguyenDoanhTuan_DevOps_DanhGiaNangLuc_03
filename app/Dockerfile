FROM gradle:8.10.2-jdk17 AS build
WORKDIR /workspace
COPY build.gradle settings.gradle ./
COPY src ./src
RUN gradle --no-daemon bootJar

FROM alpine:3.22
RUN apk add --no-cache openjdk17-jre-headless && addgroup -S -g 1001 shoplite && adduser -S -D -H -u 1001 -G shoplite shoplite
WORKDIR /app
COPY --from=build /workspace/build/libs/shoplite.jar /app/shoplite.jar
USER 1001:1001
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/shoplite.jar"]
