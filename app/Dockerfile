FROM gradle:8.10.2-jdk17 AS build
WORKDIR /workspace
COPY build.gradle settings.gradle ./
COPY src ./src
RUN gradle --no-daemon bootJar

FROM eclipse-temurin:17-jdk-alpine AS runtime-build
# Include the Java modules for Spring, JDBC, management, and TLS.
RUN jlink \
    --add-modules java.compiler,java.desktop,java.instrument,java.management,java.naming,java.net.http,java.security.jgss,java.security.sasl,java.sql,java.xml,jdk.charsets,jdk.crypto.ec,jdk.management,jdk.unsupported,jdk.zipfs \
    --strip-debug --no-header-files --no-man-pages --compress=2 \
    --output /runtime

FROM alpine:3.22
RUN apk add --no-cache libgcc libstdc++ zlib \
    && addgroup -S -g 1001 shoplite \
    && adduser -S -D -H -u 1001 -G shoplite shoplite
COPY --from=runtime-build /runtime /opt/java
ENV JAVA_HOME=/opt/java
ENV PATH="/opt/java/bin:${PATH}"
WORKDIR /app
COPY --from=build /workspace/build/libs/shoplite.jar /app/shoplite.jar
USER 1001:1001
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/shoplite.jar"]
